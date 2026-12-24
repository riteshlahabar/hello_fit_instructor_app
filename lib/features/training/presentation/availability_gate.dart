import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/hf_list_pieces.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../availability/data/availability_providers.dart';
import '../../availability/presentation/availability_screen.dart';
import '../../shell/presentation/widgets/trainer_page.dart';
import '../data/training_providers.dart';

/// Stands in front of [AvailabilityScreen] (client, 24-12-2026): an approved
/// trainer who still owes the training sees that instead of the form.
///
/// Only a trainer who may edit is asked about training. Everyone else goes
/// straight to the availability screen, which explains its own closed state.
class AvailabilityGate extends ConsumerWidget {
  const AvailabilityGate({super.key, this.asTab = false});

  final bool asTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Questions can be added while the app is open, so a trainer who has not
    // completed is checked again whenever the availability is read again.
    ref.listen(availabilityControllerProvider, (_, next) {
      final training = ref.exists(trainingControllerProvider)
          ? ref.read(trainingControllerProvider).value
          : null;
      if (next is AsyncData && training != null && !training.required) {
        if (training.completedAt == null) {
          ref.invalidate(trainingControllerProvider);
        }
      }
    });

    final canEdit = ref.watch(
      availabilityControllerProvider.select((s) => s.value?.canEdit ?? false),
    );
    final screen = AvailabilityScreen(asTab: asTab);
    if (!canEdit) return screen;

    final training = ref.watch(trainingControllerProvider);
    if (training.value case final known? when !known.required) return screen;

    return _frame(ref, [
      if (training.value != null) ...[
        const HFEmptyPanel(
          message: 'Complete your training to add your availability.',
        ),
        const SizedBox(height: 14),
        HFPrimaryButton(
          label: 'START TRAINING',
          onPressed: () => context.push('/profile/training'),
        ),
      ] else if (training.hasError)
        HFEmptyPanel(
          message: '${training.error}'.replaceFirst('Exception: ', ''),
        )
      else
        const HFEmptyPanel(message: 'Loading your availability…'),
    ]);
  }

  Widget _frame(WidgetRef ref, List<Widget> rows) {
    final refresh = ref.read(trainingControllerProvider.notifier).refresh;

    return asTab
        ? TrainerPageBody(onRefresh: refresh, children: rows)
        : TrainerPage(
            heading: 'Availability',
            onRefresh: refresh,
            children: rows,
          );
  }
}
