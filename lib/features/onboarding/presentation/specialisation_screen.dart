import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/forms/form_anchors.dart';
import '../../../core/forms/form_errors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../catalog/data/catalog_providers.dart';
import '../../catalog/domain/service_category.dart';
import '../../profile/data/profile_providers.dart';
import '../data/specialisation_submitter.dart';
import 'widgets/category_pick_list.dart';
import 'widgets/wizard_field_error.dart';
import 'widgets/wizard_scaffold.dart';
import 'widgets/wizard_status.dart';

/// Page 15 — Fitness Specialization. Step 4 of 6.
///
/// **Categories only** (client, 01-12-2026): "only show the category, remove
/// the service — it will be the choice of admin which service provided."
/// Which services a trainer may deliver is now entirely ops's call, set in the
/// admin panel's assign dialog, so the screen no longer offers the service
/// picker and no longer writes `PUT /app/instructor/services`. One write
/// remains: `PATCH /app/instructor/profile { specialisations }`.
///
/// The tiles are the live `ServiceCategory` master since 19-11-2026 (client),
/// not the ten hard-coded rows the HTML drew. What the profile stores is the
/// category **name**, because `specialisations` is a `String[]`.
class SpecialisationScreen extends ConsumerStatefulWidget {
  const SpecialisationScreen({super.key});

  @override
  ConsumerState<SpecialisationScreen> createState() => _State();
}

class _State extends ConsumerState<SpecialisationScreen> {
  final _selected = <String>{};
  final _errors = FormErrors(const {'categories': 'Your categories'});
  final _anchors = FormAnchors();
  String _status = '';
  bool _busy = false;
  bool _loaded = false;

  @override
  void dispose() {
    _anchors.dispose();
    super.dispose();
  }

  void _prefill() {
    if (_loaded) return;
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;
    _loaded = true;
    _selected.addAll(profile.specialisations);
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      setState(() {
        _errors['categories'] = 'Choose at least one category';
        _status = '';
      });
      return showFormErrors(context, _errors, _anchors);
    }

    setState(() {
      _busy = true;
      _status = '';
    });
    final error = await SpecialisationSubmitter(
      ref.read(profileControllerProvider.notifier),
    ).submit(categoryNames: _selected.toList());
    if (!mounted) return;
    setState(() => _busy = false);

    if (error == null) {
      context.push('/onboarding/documents');
      return;
    }
    setState(() => _status = error);
  }

  void _toggleCategory(ServiceCategory category) => setState(() {
    if (!_selected.remove(category.name)) _selected.add(category.name);
    _errors.clear();
  });

  @override
  Widget build(BuildContext context) {
    ref.watch(profileControllerProvider);
    _prefill();

    return WizardScaffold(
      stepLabel: 'STEP 4 OF 6',
      progress: 4 / 6,
      title: 'Fitness\nSpecialization',
      sub:
          'Select the training areas you specialise in. This helps us match '
          'you with clients who share your fitness goals.',
      onBack: context.canPop() ? context.pop : null,
      // The master, not the profile: `_selected` is a draft.
      onRefresh: () => ref.refresh(serviceCategoriesProvider.future),
      children: [
        const WizardSectionLabel('CHOOSE YOUR CATEGORIES *'),
        FieldAnchor(
          node: _anchors['categories'],
          child: CategoryPickList(
            selectedNames: _selected,
            onToggle: _toggleCategory,
          ),
        ),
        WizardFieldError(_errors['categories']),
        const SizedBox(height: 6),
        Text(
          _tally,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF75695E),
          ),
        ),
        const SizedBox(height: 6),
        // Said plainly, because the screen used to ask and no longer does:
        // a trainer who looked for the service list should know where it went.
        const Text(
          'The services you deliver inside these categories are set by the '
          'HelloFit team after your profile is approved.',
          style: TextStyle(fontSize: 10, height: 1.5, color: HFColors.muted),
        ),
        const SizedBox(height: 16),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        WizardStatus(_status),
      ],
    );
  }

  String get _tally {
    final c = _selected.length;
    return 'Selected: $c ${c == 1 ? "category" : "categories"}';
  }
}
