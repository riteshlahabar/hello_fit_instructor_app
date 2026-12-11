import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/domain/upload_rules.dart';
import 'photo_sample_tile.dart';

/// "What your photo should look like" — the sample the client asked for on
/// 01-12-2026, so a trainer knows what to upload before they upload it.
///
/// Three framed examples, then the rules. The frames are **drawn**, not
/// photographs: shipping stock pictures of people into the app would invent
/// content nobody supplied, and a silhouette makes the framing point just as
/// well. The real sample images drop into [PhotoSampleTile] when the client
/// sends them.
///
/// The size cap and the accepted types come from [UploadRules], which the API
/// publishes — a number typed in here would be a number the server could
/// refuse.
class PhotoSampleSheet extends StatelessWidget {
  const PhotoSampleSheet({super.key, required this.rules});

  final UploadRules rules;

  static Future<void> show(BuildContext context, UploadRules rules) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: HFColors.ivory,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => PhotoSampleSheet(rules: rules),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: HFColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'HOW YOUR PHOTO SHOULD LOOK',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Photo visible till waist with arms interlocked or a notepad in '
              'hand, slightly cross position.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: HFColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: PhotoSampleTile(
                    kind: PhotoSampleKind.good,
                    caption: 'Till waist,\narms crossed',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: PhotoSampleTile(
                    kind: PhotoSampleKind.tooFar,
                    caption: 'Too far away,\nfull body',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: PhotoSampleTile(
                    kind: PhotoSampleKind.group,
                    caption: 'More than\none person',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _RuleList(
              title: 'DO',
              tone: HFColors.okTitle,
              icon: Icons.check_rounded,
              lines: const [
                'Only you in the frame, looking at the camera',
                'Visible till waist, arms interlocked or a notepad in hand',
                'Even daylight and a plain background',
                'Recent — taken within the last year',
              ],
            ),
            const SizedBox(height: 12),
            _RuleList(
              title: 'DO NOT',
              tone: HFColors.primary,
              icon: Icons.close_rounded,
              lines: const [
                'Group photos, or anyone else in the frame',
                'Sunglasses, caps or a covered face',
                'Blurred, dark or heavily filtered pictures',
                'Logos, text, screenshots or a gym poster',
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: HFColors.soft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${rules.photoTypeLabel} only, up to '
                '${rules.photoMaxFileSizeMb} MB. A square picture of at least '
                '600 x 600 shows best — the card crops to a circle.',
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.5,
                  color: HFColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One DO / DO NOT block. Two of them, so the rows live in a loop rather than
/// eight hand-written [Row]s.
class _RuleList extends StatelessWidget {
  const _RuleList({
    required this.title,
    required this.tone,
    required this.icon,
    required this.lines,
  });

  final String title;
  final Color tone;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: tone,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 7),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 13, color: tone),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    line,
                    style: const TextStyle(fontSize: 11, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
