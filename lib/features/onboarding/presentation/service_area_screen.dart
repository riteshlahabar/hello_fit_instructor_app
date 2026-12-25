import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/forms/form_anchors.dart';
import '../../../core/forms/form_errors.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../data/service_location_providers.dart';
import 'widgets/radius_slider.dart';
import 'widgets/service_areas_section.dart';
import 'widgets/wizard_field.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 18 — Service Areas & Training Locations.
///
/// One Google Places search box and a list of the areas picked from it
/// (client, 03-12-2026). It replaced three typed boxes — Area / Locality, City
/// and PIN code — which only ever held **one** area and made the provider type
/// a city and a PIN that Google already knows: one tap now fills all of them,
/// and a provider can serve as many areas as they travel to. The block itself
/// is [ServiceAreasSection], shared with page 66.
///
/// Session location went on 20-11-2026 (client): HelloFit is home-service
/// only, every trainer travels to the customer, so what is left is the areas
/// and the radius measured from the base one.
class ServiceAreaScreen extends ConsumerStatefulWidget {
  const ServiceAreaScreen({super.key});

  @override
  ConsumerState<ServiceAreaScreen> createState() => _State();
}

class _State extends ConsumerState<ServiceAreaScreen> {
  double _radius = 10;
  final _errors = FormErrors(const {'areas': 'Your service areas'});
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
    // Clamped because a profile saved under the old 1-30 slider may hold 1-4.
    _radius = (profile.travelRadiusKm ?? 10).toDouble().clamp(
      RadiusSlider.minKm,
      RadiusSlider.maxKm,
    );
  }

  /// Saves the radius and moves on. The areas are already saved — each one
  /// went up the moment it was tapped — so this screen has one rule left to
  /// check: that there is an area to travel from.
  Future<void> _save() async {
    final saved = ref.read(serviceLocationControllerProvider);
    final areas = saved.value ?? const [];

    // Not read is not "none added": the section shows why and "Try again".
    if (areas.isEmpty && saved.hasError) {
      return setState(() {
        _errors.clear();
        _status = 'Your service areas could not be loaded';
      });
    }

    if (areas.isEmpty) {
      setState(() {
        _errors['areas'] = 'Add at least one service area';
        _status = 'Check the highlighted field';
      });
      return showFormErrors(context, _errors, _anchors);
    }

    setState(() {
      _errors.clear();
      _busy = true;
      _status = '';
    });

    final result = await ref.read(profileControllerProvider.notifier).save({
      'travelRadiusKm': _radius.round(),
    });
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        context.push('/onboarding/bank');
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(profileControllerProvider);
    _prefill();

    return WizardScaffold(
      stepLabel: 'SERVICE SETUP',
      progress: 5 / 6,
      title: 'Service Areas &\nTraining Locations',
      sub:
          'Search for the areas you travel to and add as many as you serve. '
          'Your first area is your base — the travel distance is measured '
          'from it.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        const WizardSectionLabel('WHERE YOU WORK'),
        ServiceAreasSection(
          error: _errors['areas'],
          anchor: _anchors['areas'],
          enabled: !_busy,
          onStatus: (message) => setState(() => _status = message),
        ),
        const SizedBox(height: 14),
        WizardField(
          label: 'MAXIMUM TRAVEL DISTANCE FROM YOUR BASE AREA',
          child: RadiusSlider(
            value: _radius,
            onChanged: (v) => setState(() => _radius = v),
          ),
        ),
        const SizedBox(height: 8),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        SizedBox(
          height: 30,
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
