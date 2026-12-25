import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// A read that failed, in the place its data would be: why, and "Try again".
///
/// Moved out of `category_pick_list.dart` (25-12-2026) so every wizard screen
/// shows a failed read the same way instead of as an empty answer.
class LoadRetry extends StatelessWidget {
  const LoadRetry({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            Text(
              '$error'.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: HFColors.primary),
            ),
            const SizedBox(height: 10),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
