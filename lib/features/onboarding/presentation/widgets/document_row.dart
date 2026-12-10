import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/domain/instructor_profile.dart';

/// One row of the document list: name, state, and its action.
class DocumentRow extends StatelessWidget {
  const DocumentRow({
    super.key,
    required this.label,
    required this.document,
    required this.busy,
    required this.onUpload,
    required this.onDelete,
    this.required = false,
    this.hint,
    this.error = false,
  });

  /// Draws the red asterisk (client, 10-12-2026: all compulsory but police).
  final bool required;

  /// Small instruction under the status — the bank row's passbook / cheque.
  final String? hint;

  /// Set by SAVE & CONTINUE on a compulsory row still empty.
  final bool error;

  final String label;
  final InstructorDocument? document;
  final bool busy;

  /// Null on a certificate row (01-12-2026): a multi-upload type grows, so
  /// the action is ADD at the foot of the list rather than REPLACE on a row.
  final VoidCallback? onUpload;

  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final uploaded = document != null;
    final verified = document?.verified ?? false;

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: error
                ? Colors.red
                : uploaded
                ? HFColors.primary
                : const Color(0xFFE8DCCF),
            width: error ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              verified
                  ? Icons.verified_rounded
                  : uploaded
                  ? Icons.description_rounded
                  : Icons.upload_file_rounded,
              size: 20,
              color: uploaded ? HFColors.primary : const Color(0xFF9A8C7E),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      text: label,
                      children: [
                        if (required)
                          const TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    verified
                        ? 'Verified'
                        : uploaded
                        ? 'Awaiting verification'
                        : error
                        ? 'Please upload this document'
                        : 'Not uploaded',
                    style: TextStyle(
                      fontSize: 10,
                      color: error && !uploaded
                          ? Colors.red
                          : const Color(0xFF75695E),
                    ),
                  ),
                  if (hint != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        hint!,
                        style: const TextStyle(
                          fontSize: 9.5,
                          height: 1.4,
                          color: HFColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (busy)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else ...[
              if (onDelete != null && !verified)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  color: const Color(0xFF9A8C7E),
                ),
              if (onUpload != null)
                TextButton(
                  onPressed: onUpload,
                  child: Text(
                    uploaded ? 'REPLACE' : 'UPLOAD',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: HFColors.primary,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
