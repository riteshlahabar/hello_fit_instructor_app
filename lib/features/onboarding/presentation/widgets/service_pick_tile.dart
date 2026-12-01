import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/domain/catalog_service.dart';

/// One service row under its category on page 15 — a tighter, indented cousin
/// of [SpecialtyTile], so the two levels read as a hierarchy rather than two
/// lists of equal weight.
class ServicePickTile extends StatelessWidget {
  const ServicePickTile({
    super.key,
    required this.service,
    required this.selected,
    required this.pending,
    required this.onTap,
  });

  final CatalogService service;
  final bool selected;

  /// Saved but not yet approved by ops (spec 6.3).
  final bool pending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? HFColors.statusBg : Colors.white,
            border: Border.all(
              color: selected ? HFColors.primary : const Color(0xFFE8DCCF),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 17,
                color: selected ? HFColors.primary : const Color(0xFFBFB0A0),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      service.meta,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF75695E),
                      ),
                    ),
                  ],
                ),
              ),
              // Only on a saved-but-unapproved row. A tick the trainer has just
              // made is not pending yet — it is not saved at all.
              if (pending && selected)
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Text(
                    'WAITING',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: HFColors.statusTag,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
