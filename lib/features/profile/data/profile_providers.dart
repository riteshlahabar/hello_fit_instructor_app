import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../../onboarding/domain/wizard_resume.dart';
import '../domain/instructor_profile.dart';
import '../domain/profile_repository.dart';
import 'api_profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);

/// The trainer's own profile. Every onboarding screen reads this and calls
/// [ProfileController.save] rather than touching the repository itself.
class ProfileController extends AsyncNotifier<InstructorProfile?> {
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  Future<InstructorProfile?> build() => _read();

  Future<InstructorProfile?> _read() async => switch (await _repo.load()) {
    ApiSuccess(:final data) => data,
    // A person who has not applied yet has no profile; that is not an error.
    // FORBIDDEN is the same person: only applying grants the trainer role.
    ApiFailure(code: ApiErrorCode.notAnApplicant || ApiErrorCode.forbidden) =>
      null,
    ApiFailure(:final message) => throw Exception(message),
  };

  /// Starts the application — and then re-mints the access token.
  ///
  /// `apply` is the one `/app/instructor/*` route a CUSTOMER token may touch,
  /// and it is what grants INSTRUCTOR. The token in hand was minted at OTP
  /// verify and still claims CUSTOMER only, so without this refresh the very
  /// next call — page 12's own date-of-birth PATCH, page 13's address PATCH,
  /// the photo upload — comes back FORBIDDEN and the wizard cannot advance.
  Future<ApiResult<InstructorProfile>> apply({
    required String name,
    String? gender,
    int? experienceYears,
  }) async {
    final result = await _run(
      () => _repo.apply(
        name: name,
        gender: gender,
        experienceYears: experienceYears,
      ),
    );
    if (result.isSuccess) {
      await ref.read(apiClientProvider).refreshSession();
    }
    return result;
  }

  Future<ApiResult<InstructorProfile>> save(Map<String, dynamic> changes) =>
      _run(() => _repo.update(changes), email: changes['email'] as String?);

  Future<ApiResult<InstructorProfile>> submitForReview() =>
      _run(_repo.submitForReview);

  Future<ApiResult<void>> acceptCodeOfConduct() async {
    final result = await _repo.acceptCodeOfConduct();
    if (result.isSuccess) await refresh();
    return result;
  }

  Future<ApiResult<InstructorDocument>> uploadDocument({
    required String filePath,
    required String docType,
    String? number,
    String? issueDate,
    String? expiryDate,
  }) async {
    final result = await _repo.uploadDocument(
      filePath: filePath,
      docType: docType,
      number: number,
      issueDate: issueDate,
      expiryDate: expiryDate,
    );
    if (result.isSuccess) await refresh();
    return result;
  }

  Future<ApiResult<void>> deleteDocument(String id) async {
    final result = await _repo.deleteDocument(id);
    if (result.isSuccess) await refresh();
    return result;
  }

  /// Never throws: a failure is in the state, beside the profile already held.
  Future<void> refresh() async {
    state = await AsyncValue.guard(_read);
  }

  /// Runs a write, then puts the returned profile straight into state so the
  /// next screen does not have to re-fetch. [email] is the one this write sent,
  /// when it sent one: the reply does not say it back.
  Future<ApiResult<InstructorProfile>> _run(
    Future<ApiResult<InstructorProfile>> Function() call, {
    String? email,
  }) async {
    final result = await call();
    if (result case ApiSuccess(:final data)) {
      // The write routes answer without the documents, the login number or the
      // email; keep the ones we hold.
      final held = state.value;
      state = AsyncData(
        data.withDocuments(
          held?.documents ?? const [],
          mobile: held?.mobile,
          email: email ?? held?.email,
          documentsError: held?.documentsError,
        ),
      );
    }
    return result;
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, InstructorProfile?>(
      ProfileController.new,
      // A failed read shows its message and "Try again", no silent loop. The
      // splash waits on this read, so it must fail at once too.
      retry: (_, _) => null,
    );

/// The trainer's own login number, or '' until it is known. The session has it
/// only right after an OTP; an app restarted with a stored token reads it off
/// the profile.
final ownMobileProvider = Provider<String>((ref) {
  final auth = ref.watch(authControllerProvider);
  final session = auth is AuthSignedIn ? auth.session : null;
  return session?.mobile ??
      ref.watch(profileControllerProvider).value?.mobile ??
      '';
});

/// Where a signed-in trainer belongs — the profile call, then
/// [landingRouteFor], which holds the rule and is tested on its own.
///
/// Read by the splash on launch and by the OTP screen after a sign-in; both
/// navigate to what it returns rather than assuming the shell.
///
/// Never throws. The splash waits on this before it navigates, so an error
/// here would leave the app on the splash screen for good; the wizard is the
/// safe answer, and it shows the real status once the profile call succeeds.
final landingRouteProvider = FutureProvider<String>((ref) async {
  try {
    return landingRouteFor(await ref.watch(profileControllerProvider.future));
  } catch (_) {
    return wizardOrder.first;
  }
});
