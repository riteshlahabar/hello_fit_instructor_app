import 'api_result.dart';

/// What the client should try before handing an error code back to a screen.
enum ApiRecovery {
  /// Nothing to do — return the failure as it is.
  none,

  /// Re-read the claims once and replay the request.
  refreshAndRetry,

  /// The session is gone; drop it.
  dropSession,
}

/// The recovery policy, kept out of the client so it reads as a rule.
///
/// `TOKEN_EXPIRED` is the obvious one. `FORBIDDEN` is the subtle one: claims
/// are minted at sign-in, so a role granted *since* is not in the token yet —
/// `POST /app/instructor/apply` adds INSTRUCTOR in the database while the token
/// in hand still says CUSTOMER, and every `@Roles('INSTRUCTOR')` route then
/// answers FORBIDDEN. Refreshing re-reads the roles and the replay succeeds. A
/// genuine refusal comes back FORBIDDEN a second time and is returned, because
/// [isRetry] allows exactly one attempt.
ApiRecovery recoveryFor(String code, {required bool isRetry}) {
  if (code == ApiErrorCode.tokenInvalid ||
      code == ApiErrorCode.unauthenticated) {
    return ApiRecovery.dropSession;
  }
  if (isRetry) return ApiRecovery.none;
  return switch (code) {
    ApiErrorCode.tokenExpired ||
    ApiErrorCode.forbidden => ApiRecovery.refreshAndRetry,
    _ => ApiRecovery.none,
  };
}
