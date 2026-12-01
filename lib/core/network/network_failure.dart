import 'package:dio/dio.dart';

import 'api_result.dart';

/// A transport failure in the trainer's words rather than Dio's.
///
/// Split out of [ApiClient] so that file stays about requests, tokens and the
/// envelope; nothing here needs the client's state.
ApiFailure<T> networkFailure<T>(DioException error) => ApiFailure<T>(
  code: ApiErrorCode.network,
  message: switch (error.type) {
    DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout =>
      'The server took too long to respond.',
    DioExceptionType.connectionError =>
      'No connection. Check your network and try again.',
    _ => 'Network error. Please try again.',
  },
);
