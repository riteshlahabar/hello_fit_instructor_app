import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/hf_refresh.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../profile/domain/instructor_profile.dart';
import '../../domain/wizard_resume.dart';
import 'load_retry.dart';

/// A form filled from the trainer's own profile, which opens only once that
/// profile is read: a blank one would be saved over the real details.
///
/// "Read" includes the answer that there is no profile yet — a new applicant
/// gets the empty form. Once open it stays open, so a later failed re-read
/// never takes away what is typed.
mixin ProfileForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _open = false;

  /// Copies the profile into the fields. Called once, as the form opens, and
  /// never for a form that opened empty: the first profile to follow is then
  /// the reply to its own first save, which lacks what is still being saved.
  void prefill(InstructorProfile profile);

  /// True on step 1, where a launch lands when the profile could not be read:
  /// a good "Try again" then goes where [landingRouteProvider] says.
  bool get isLandingStep => false;

  Future<void> _retry() async {
    ref.invalidate(profileControllerProvider);
    if (!isLandingStep) return;
    final route = await ref.read(landingRouteProvider.future);
    if (mounted && route != wizardOrder.first) context.go(route);
  }

  /// [fields], or what stands in their place until the profile is read. Call
  /// it from `build`.
  List<Widget> profileForm(List<Widget> Function() fields) {
    final state = ref.watch(profileControllerProvider);
    final profile = state.value;
    if (!_open && (profile != null || state is AsyncData)) {
      _open = true;
      if (profile != null) prefill(profile);
    }

    return switch (state) {
      _ when _open => fields(),
      AsyncError(:final error) => [LoadRetry(error: error, onRetry: _retry)],
      _ => const [HFLoadingRow()],
    };
  }
}
