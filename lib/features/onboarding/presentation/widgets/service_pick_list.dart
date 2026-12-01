import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/catalog_service.dart';
import '../../../catalog/domain/service_category.dart';
import 'service_pick_tile.dart';

/// Page 15's second half: for each category the trainer ticked, the services
/// inside it, each one tickable (client, 26-11-2026).
///
/// One `categoryServicesProvider` read per chosen category, so unticking a
/// category simply stops rendering its group and never refetches on return.
class ServicePickList extends ConsumerWidget {
  const ServicePickList({
    super.key,
    required this.categories,
    required this.selectedServiceIds,
    required this.pendingServiceIds,
    required this.onToggle,
  });

  /// The chosen categories, in the order the master lists them.
  final List<ServiceCategory> categories;
  final Set<String> selectedServiceIds;

  /// Service ids the backend holds but has not approved — shown as waiting.
  final Set<String> pendingServiceIds;
  final ValueChanged<CatalogService> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 4),
        child: Text(
          'Tick a category above to see the services in it.',
          style: TextStyle(fontSize: 11, color: Color(0xFF75695E)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final category in categories)
          _Group(
            category: category,
            selectedServiceIds: selectedServiceIds,
            pendingServiceIds: pendingServiceIds,
            onToggle: onToggle,
          ),
      ],
    );
  }
}

class _Group extends ConsumerWidget {
  const _Group({
    required this.category,
    required this.selectedServiceIds,
    required this.pendingServiceIds,
    required this.onToggle,
  });

  final ServiceCategory category;
  final Set<String> selectedServiceIds;
  final Set<String> pendingServiceIds;
  final ValueChanged<CatalogService> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(categoryServicesProvider(category.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 7),
          child: Text(
            category.name.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Color(0xFF75695E),
            ),
          ),
        ),
        ...switch (services) {
          AsyncData(:final value) => _tiles(value),
          AsyncError(:final error) => [
            _Message(
              text: '$error'.replaceFirst('Exception: ', ''),
              colour: HFColors.primary,
            ),
          ],
          _ => const [
            Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _tiles(List<CatalogService> services) {
    if (services.isEmpty) {
      return const [
        _Message(
          text: 'No services are published in this category yet.',
          colour: Color(0xFF75695E),
        ),
      ];
    }

    return [
      for (final service in services)
        ServicePickTile(
          service: service,
          selected: selectedServiceIds.contains(service.id),
          pending: pendingServiceIds.contains(service.id),
          onTap: () => onToggle(service),
        ),
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.colour});

  final String text;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: TextStyle(fontSize: 11, color: colour)),
    );
  }
}
