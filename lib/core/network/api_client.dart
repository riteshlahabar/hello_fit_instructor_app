import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'api_recovery.dart';
import 'api_result.dart';
import 'network_failure.dart';
import 'token_refresher.dart';

/// Single Dio instance with the interceptors every request needs: bearer
/// token, one-shot refresh rotation on 401, and envelope-aware error mapping.
class ApiClient {
  ApiClient(this._tokenStore, {String? baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl ?? defaultBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          contentType: Headers.jsonContentType,
          // The backend signals failures through the envelope, so let every
          // status through and map it here instead of throwing on 4xx.
          validateStatus: (_) => true,
        ),
      ) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: _attachToken));
  }

  /// The deployed API. Both web hosts proxy `/api/` to the same NestJS
  /// process (`deploy/nginx/hellofit.conf`), and there is no `api.` host, so
  /// one base URL serves every client.
  ///
  /// Override for local work:
  ///   emulator — `--dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1`
  ///   handset  — `--dart-define=API_BASE_URL=http://<LAN-IP>:3000/api/v1`
  static const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://hellofit.turnkeyinfotech.live/api/v1',
  );

  final Dio _dio;
  final TokenStore _tokenStore;

  /// Set by the auth layer so a failed refresh can drop the session.
  void Function()? onSessionExpired;

  /// Rotation lives in its own object; see [TokenRefresher].
  late final _refresher = TokenRefresher(_dio, _tokenStore);

  /// Mints a fresh access token on demand, re-reading the account's roles.
  ///
  /// For callers that have just *changed* those roles and so know the token in
  /// hand is stale — `POST /app/instructor/apply` grants INSTRUCTOR, and every
  /// other `/app/instructor/*` route requires it. Asking here is cheaper and
  /// clearer than letting the next call fail into [recoveryFor]'s net.
  Future<bool> refreshSession() => _refresher.refreshOnce();

  Future<void> _attachToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await _tokenStore.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic data)? parse,
    bool skipAuth = false,
  }) => _send(
    () => _dio.get(
      path,
      queryParameters: query,
      options: Options(extra: {'skipAuth': skipAuth}),
    ),
    parse,
  );

  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    T Function(dynamic data)? parse,
    bool skipAuth = false,
  }) => _send(
    () => _dio.post(
      path,
      data: body,
      options: Options(extra: {'skipAuth': skipAuth}),
    ),
    parse,
  );

  Future<ApiResult<T>> patch<T>(
    String path, {
    Object? body,
    T Function(dynamic data)? parse,
  }) => _send(() => _dio.patch(path, data: body), parse);

  Future<ApiResult<T>> put<T>(
    String path, {
    Object? body,
    T Function(dynamic data)? parse,
  }) => _send(() => _dio.put(path, data: body), parse);

  Future<ApiResult<T>> delete<T>(
    String path, {
    T Function(dynamic data)? parse,
  }) => _send(() => _dio.delete(path), parse);

  /// Multipart POST — the file rides as `file`, the rest as form fields.
  /// `POST /app/instructor/documents` is the only caller so far.
  Future<ApiResult<T>> upload<T>(
    String path, {
    required String filePath,
    required Map<String, dynamic> fields,
    T Function(dynamic data)? parse,
  }) {
    // Built per attempt on purpose: a FormData is single-use, and [_send] may
    // replay the request after a token refresh, which would otherwise post a
    // body that has already been consumed.
    Future<Response<dynamic>> post() async => _dio.post(
      path,
      data: FormData.fromMap({
        ...fields,
        'file': await MultipartFile.fromFile(filePath),
      }),
    );
    return _send(post, parse);
  }

  /// Runs the request, retries once after a successful token refresh, and
  /// converts whatever comes back into an ApiResult.
  Future<ApiResult<T>> _send<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic data)? parse, {
    bool isRetry = false,
  }) async {
    try {
      final response = await request();
      final body = response.data;

      if (body is! Map<String, dynamic>) {
        return ApiFailure<T>(
          code: ApiErrorCode.unknown,
          message: 'Unexpected response from server',
          statusCode: response.statusCode,
        );
      }

      if (body['success'] == true) {
        final data = body['data'];
        return ApiSuccess<T>(
          parse != null ? parse(data) : data as T,
          message: body['message'] as String?,
          meta: body['meta'] as Map<String, dynamic>?,
        );
      }

      final error = (body['error'] as Map<String, dynamic>?) ?? const {};
      final code = (error['code'] as String?) ?? ApiErrorCode.unknown;

      // A stale access token is recoverable exactly once per request — see
      // [recoveryFor] for which codes qualify and why FORBIDDEN is one of them.
      switch (recoveryFor(code, isRetry: isRetry)) {
        case ApiRecovery.refreshAndRetry:
          if (await _refresher.refreshOnce()) {
            return _send(request, parse, isRetry: true);
          }
          // A FORBIDDEN that cannot be refreshed away is a real refusal, not a
          // lost session, so only the token codes drop it.
          if (code == ApiErrorCode.tokenExpired) onSessionExpired?.call();
        case ApiRecovery.dropSession:
          onSessionExpired?.call();
        case ApiRecovery.none:
          break;
      }

      return ApiFailure<T>(
        code: code,
        message: envelopeMessage(
          code,
          (error['message'] as String?) ?? 'Something went wrong',
          error['details'],
        ),
        details: error['details'],
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return networkFailure<T>(e);
    }
  }
}
