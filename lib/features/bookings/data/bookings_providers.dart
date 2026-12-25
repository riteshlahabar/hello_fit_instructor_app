import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/state/ui_state.dart';
import '../../auth/data/auth_providers.dart';
import '../../dashboard/data/dashboard_providers.dart';
import '../../earnings/data/earnings_providers.dart';
import '../domain/booking_models.dart';
import '../domain/booking_request.dart';
import '../domain/bookings_repository.dart';
import '../domain/open_session.dart';
import 'api_bookings_repository.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>(
  (ref) => ApiBookingsRepository(ref.watch(apiClientProvider)),
);

/// Which chip is lit on page 30, and what is in its search box.
final bookingFilterProvider =
    NotifierProvider<UiState<BookingFilter>, BookingFilter>(
      () => UiState(BookingFilter.all),
    );

final bookingQueryProvider = NotifierProvider<UiState<String>, String>(
  () => UiState(''),
);

/// Page 30's list. Re-reads itself when the chip or the query changes, so the
/// filtering happens on the server where the `where` clause is.
final bookingPageProvider = FutureProvider<BookingPage>((ref) async {
  final result = await ref
      .watch(bookingsRepositoryProvider)
      .list(
        filter: ref.watch(bookingFilterProvider),
        query: ref.watch(bookingQueryProvider),
      );

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
  // A failed read shows its message at once and waits for a pull.
}, retry: (_, _) => null);

/// Page 32.
final bookingDetailProvider = FutureProvider.family<BookingDetail, String>((
  ref,
  sessionId,
) async {
  final result = await ref.watch(bookingsRepositoryProvider).detail(sessionId);

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
  // Riverpod's own retry stays on: a drop right after Start or End session
  // must not leave the old buttons up. Page 32 shows the error meanwhile.
});

/// The §4.7 request list. Page 31's inbox was deleted on 23-11-2026, so this
/// now feeds only [requestByIdProvider] for pages 33 and 34.
final bookingRequestsProvider = FutureProvider<List<BookingRequest>>((
  ref,
) async {
  final result = await ref.watch(bookingsRepositoryProvider).requests();

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});

/// The open sessions could not be read. [offline] is worth another try.
class OpenSessionsFailed implements Exception {
  const OpenSessionsFailed({required this.offline});

  final bool offline;
}

/// The sessions started and not ended; none while nobody is signed in. Read
/// again after Home or the bookings list is. No automatic retry: Riverpod's
/// own would ask many times a minute without a network.
final openSessionsProvider = FutureProvider<OpenSessions>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth is! AuthSignedIn) return OpenSessions.empty;

  void after<T>(AsyncValue<T>? before, AsyncValue<T> now) {
    final wasRefresh = before != null && before.isLoading && before.hasValue;
    if (wasRefresh && !now.isLoading && now.hasValue) ref.invalidateSelf();
  }

  ref.listen(dashboardSummaryProvider, after, weak: true);
  ref.listen(bookingPageProvider, after, weak: true);

  return switch (await ref.watch(bookingsRepositoryProvider).openSessions()) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final code) => throw OpenSessionsFailed(
      offline: code == ApiErrorCode.network,
    ),
  };
}, retry: (_, _) => null);

/// Owns the two writes, so no screen calls the repository itself.
///
/// Every answer invalidates the three readers an answer changes: the request
/// list, the bookings list whose buckets just moved, and the dashboard whose
/// request count is now stale. That is the whole point of routing the
/// writes through here.
class RequestController extends Notifier<void> {
  @override
  void build() {}

  Future<ApiResult<void>> accept(String requestId, {String? note}) =>
      _answer(() => _repo.accept(requestId, note: note));

  Future<ApiResult<void>> reject(
    String requestId, {
    required String reason,
    String? message,
  }) =>
      _answer(() => _repo.reject(requestId, reason: reason, message: message));

  BookingsRepository get _repo => ref.read(bookingsRepositoryProvider);

  Future<ApiResult<void>> _answer(
    Future<ApiResult<void>> Function() call,
  ) async {
    final result = await call();

    if (result.isSuccess) {
      ref.invalidate(bookingRequestsProvider);
      ref.invalidate(bookingPageProvider);
      ref.invalidate(dashboardSummaryProvider);
    }

    return result;
  }
}

final requestControllerProvider = NotifierProvider<RequestController, void>(
  RequestController.new,
);

/// Page 32's Start session, End session and Cancel. Separate from
/// [RequestController] because these move a session rather than answer an
/// offer, and they invalidate one reader more: the earnings tab, which the
/// completion has just added a row to.
class SessionCloseController extends Notifier<void> {
  @override
  void build() {}

  Future<ApiResult<void>> start(String sessionId, {required String otp}) =>
      _close(sessionId, () => _repo.start(sessionId, otp: otp));

  Future<ApiResult<void>> complete(String sessionId, {required String otp}) =>
      _close(sessionId, () => _repo.complete(sessionId, otp: otp));

  Future<ApiResult<void>> cancel(
    String sessionId, {
    required String reason,
    bool clientAbsent = false,
  }) => _close(
    sessionId,
    () => _repo.cancel(sessionId, reason: reason, clientAbsent: clientAbsent),
  );

  BookingsRepository get _repo => ref.read(bookingsRepositoryProvider);

  Future<ApiResult<void>> _close(
    String sessionId,
    Future<ApiResult<void>> Function() call,
  ) async {
    final result = await call();

    if (result.isSuccess) {
      ref.invalidate(bookingDetailProvider(sessionId));
      ref.invalidate(openSessionsProvider);
      ref.invalidate(bookingPageProvider);
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(earningsSummaryProvider);
    }

    return result;
  }
}

final sessionCloseControllerProvider =
    NotifierProvider<SessionCloseController, void>(SessionCloseController.new);
