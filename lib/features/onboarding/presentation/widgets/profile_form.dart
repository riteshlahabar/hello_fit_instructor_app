import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/hf_refresh.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../profile/domain/instructor_profile.dart';
import 'load_retry.dart';

/// A form filled from the trainer's own profile, which opens only once that
/// profile is read: a blank one would be saved over the real details.
///
/// "Read" includes the answer that there is no profile yet — a new applicant
/// gets the empty form. Once open it stays open, so a later failed re-read
/// never takes away what is typed.
mixin ProfileForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _prefilled = false;
  bool _open = false;

  /// Copies the profile into the fields. Called once, with the first profile.
  void prefill(InstructorProfile profile);

  /// [fields], or what stands in their place until the profile is read. Call
  /// it from `build`.
  List<Widget> profileForm(List<Widget> Function() fields) {
    final state = ref.watch(profileControllerProvider);
    final profile = state.value;
    if (profile != null && !_prefilled) {
      _prefilled = true;
      prefill(profile);
    }
    if (profile != null || state is AsyncData) _open = true;

    return switch (state) {
      _ when _open => fields(),
      AsyncError(:final error) => [
        LoadRetry(
          error: error,
          onRetry: () => ref.invalidate(profileControllerProvider),
        ),
      ],
      _ => const [HFLoadingRow()],
    };
  }
}
