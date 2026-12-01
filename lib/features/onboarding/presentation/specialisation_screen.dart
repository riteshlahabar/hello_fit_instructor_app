import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../catalog/data/catalog_providers.dart';
import '../../catalog/domain/service_category.dart';
import '../../offerings/data/offerings_providers.dart';
import '../../offerings/domain/instructor_offering.dart';
import '../../profile/data/profile_providers.dart';
import '../data/specialisation_submitter.dart';
import 'widgets/category_pick_list.dart';
import 'widgets/service_pick_list.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 15 — Fitness Specialization. Step 4 of 6.
///
/// Two writes: `PATCH /app/instructor/profile { specialisations }` and
/// `PUT /app/instructor/services` — see [SpecialisationSubmitter].
///
/// The tiles are the live `ServiceCategory` master since 19-11-2026 (client),
/// not the ten hard-coded rows the HTML drew. What the profile stores is the
/// category **name**, because `specialisations` is a `String[]`; the services
/// underneath are stored by id as `instructor_services` rows, and are added
/// **pending** — ops approves them (spec 6.3, client 26-11-2026).
class SpecialisationScreen extends ConsumerStatefulWidget {
  const SpecialisationScreen({super.key});

  @override
  ConsumerState<SpecialisationScreen> createState() => _State();
}

class _State extends ConsumerState<SpecialisationScreen> {
  final _selected = <String>{};
  final _services = <String>{};
  String _status = '';
  bool _busy = false;
  bool _loaded = false;
  bool _servicesLoaded = false;

  /// Categories come off the profile, services off `instructor_services` —
  /// two reads, so two latches rather than one.
  void _prefill() {
    final profile = ref.read(profileControllerProvider).value;
    if (!_loaded && profile != null) {
      _loaded = true;
      _selected.addAll(profile.specialisations);
    }

    final offerings = ref.read(offeringsControllerProvider).value;
    if (!_servicesLoaded && offerings != null) {
      _servicesLoaded = true;
      _services.addAll(offerings.map((o) => o.serviceId));
    }
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      setState(() => _status = 'Choose at least one category');
      return;
    }

    setState(() {
      _busy = true;
      _status = '';
    });
    final error = await SpecialisationSubmitter(
      ref.read(profileControllerProvider.notifier),
      ref.read(offeringsControllerProvider.notifier),
    ).submit(
      categoryNames: _selected.toList(),
      serviceIds: _services.toList(),
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (error == null) {
      context.push('/onboarding/documents');
      return;
    }
    setState(() => _status = error);
  }

  /// Unticking a category withdraws its services too, or the save would claim
  /// services in a category the trainer is not listed under. They are
  /// re-tickable the moment the category goes back on.
  void _toggleCategory(ServiceCategory category) => setState(() {
    if (_selected.remove(category.name)) {
      final known = ref.read(categoryServicesProvider(category.id)).value;
      if (known != null) _services.removeAll(known.map((s) => s.id));
    } else {
      _selected.add(category.name);
    }
  });

  @override
  Widget build(BuildContext context) {
    ref.watch(profileControllerProvider);
    final offerings = ref.watch(offeringsControllerProvider);
    _prefill();
    final categories = ref.watch(serviceCategoriesProvider);

    return WizardScaffold(
      stepLabel: 'STEP 4 OF 6',
      progress: 4 / 6,
      title: 'Fitness\nSpecialization',
      sub:
          'Select the training areas you specialise in. This helps us match '
          'you with clients who share your fitness goals.',
      onBack: context.canPop() ? context.pop : null,
      // The masters, not the profile: `_selected` and `_services` are drafts.
      onRefresh: () => ref.refresh(serviceCategoriesProvider.future),
      children: [
        const WizardSectionLabel('CHOOSE YOUR CATEGORIES'),
        CategoryPickList(selectedNames: _selected, onToggle: _toggleCategory),
        const SizedBox(height: 4),
        const WizardSectionLabel('CHOOSE THE SERVICES YOU OFFER'),
        ServicePickList(
          categories: _chosen(categories.value ?? const []),
          selectedServiceIds: _services,
          pendingServiceIds: _pending(offerings.value ?? const []),
          onToggle: (service) => setState(() {
            if (!_services.remove(service.id)) _services.add(service.id);
          }),
        ),
        const SizedBox(height: 6),
        Text(
          _tally,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF75695E),
          ),
        ),
        const SizedBox(height: 16),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        ConstrainedBox(
          // A minimum rather than a fixed height: envelopeMessage joins the
          // backend's field errors with newlines, and 22px clipped all but one.
          constraints: const BoxConstraints(minHeight: 22),
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  String get _tally {
    final c = _selected.length;
    final s = _services.length;
    return 'Selected: $c ${c == 1 ? "category" : "categories"} · '
        '$s ${s == 1 ? "service" : "services"}';
  }

  /// Service ids already saved but not yet approved, so the tile can say so.
  Set<String> _pending(List<InstructorOffering> offerings) => offerings
      .where((o) => !o.approved)
      .map((o) => o.serviceId)
      .toSet();

  /// The ticked categories, by name — `specialisations` stores names, so a
  /// renamed category simply stops matching and its services stop showing.
  List<ServiceCategory> _chosen(List<ServiceCategory> all) =>
      all.where((c) => _selected.contains(c.name)).toList();
}
