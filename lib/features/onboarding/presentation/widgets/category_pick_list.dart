import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/service_category.dart';
import 'load_retry.dart';
import 'specialty_tile.dart';

/// Page 15's first half — the live `ServiceCategory` master as tickable tiles.
///
/// Owns its own loading, empty and failed states so the screen stays a layout.
/// A failed read is shown, not swallowed: with nothing to tick the trainer
/// cannot pass the submit gate and needs to know why.
class CategoryPickList extends ConsumerWidget {
  const CategoryPickList({
    super.key,
    required this.selectedNames,
    required this.onToggle,
  });

  /// Names, not ids — `InstructorProfile.specialisations` is a `String[]`.
  final Set<String> selectedNames;
  final ValueChanged<ServiceCategory> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(serviceCategoriesProvider);

    return switch (categories) {
      AsyncData(:final value) => _tiles(value),
      AsyncError(:final error) => LoadRetry(
        error: error,
        onRetry: () => ref.invalidate(serviceCategoriesProvider),
      ),
      _ => const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
  }

  Widget _tiles(List<ServiceCategory> categories) {
    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'No categories are published yet. Please try again later.',
          style: TextStyle(fontSize: 12, color: Color(0xFF75695E)),
        ),
      );
    }

    return Column(
      children: [
        for (final category in categories)
          SpecialtyTile(
            category: category,
            selected: selectedNames.contains(category.name),
            onTap: () => onToggle(category),
          ),
      ],
    );
  }
}
