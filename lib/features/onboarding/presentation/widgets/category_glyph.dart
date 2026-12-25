import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/domain/service_category.dart';

/// The symbol of a category tile: the icon the admin's `icon` text names, that
/// text itself when it is an emoji, else the generic glyph — so a new category
/// is never a blank tile and an icon's name is never printed as a word
/// (client, 25-12-2026). Same names as the customer app's `CategoryGlyph`.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph({super.key, required this.category});

  final ServiceCategory category;

  static const _icons = {
    'yoga': Icons.self_improvement_rounded,
    'flame': Icons.local_fire_department_rounded,
    'lotus': Icons.spa_rounded,
    'heart': Icons.favorite_rounded,
    'stethoscope': Icons.medical_services_rounded,
    'child': Icons.child_care_rounded,
    'pilates': Icons.sports_gymnastics_rounded,
    'dumbbell': Icons.fitness_center_rounded,
  };

  static final _word = RegExp(r'^[A-Za-z0-9 _-]*$');

  @override
  Widget build(BuildContext context) {
    final text = category.icon?.trim() ?? '';
    final icon = _icons[text.toLowerCase()];
    if (icon != null) return Icon(icon, size: 22, color: HFColors.primary);

    return Text(
      _word.hasMatch(text) ? '🏋️' : text,
      style: const TextStyle(fontSize: 18),
    );
  }
}
