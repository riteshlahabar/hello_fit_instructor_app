import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Which example a [PhotoSampleTile] draws.
enum PhotoSampleKind { good, tooFar, group }

/// One framed example in the sample-photo sheet: a square frame with a
/// silhouette, a tick or a cross in the corner, and a caption.
///
/// **Drawn, not photographed.** The client has not supplied sample pictures
/// and inventing stock faces would put content nobody approved in front of
/// every applicant. The three silhouettes make the only point the sheet needs
/// to make — how much of the frame a face should fill, and that it should be
/// one face. When real samples arrive, each tile swaps its [_Silhouette] for
/// an `Image.asset` and nothing else changes.
class PhotoSampleTile extends StatelessWidget {
  const PhotoSampleTile({super.key, required this.kind, required this.caption});

  final PhotoSampleKind kind;
  final String caption;

  bool get _ok => kind == PhotoSampleKind.good;

  @override
  Widget build(BuildContext context) {
    final tone = _ok ? HFColors.okTitle : HFColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: HFColors.avatarBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tone, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Silhouette(kind: kind),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: tone,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _ok ? Icons.check_rounded : Icons.close_rounded,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          caption,
          style: TextStyle(
            fontSize: 9,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: tone,
          ),
        ),
      ],
    );
  }
}

/// The figure inside the frame. Size and count are the whole lesson: a good
/// photo is one person filling the frame, the bad ones are one person lost in
/// it and two people in it.
class _Silhouette extends StatelessWidget {
  const _Silhouette({required this.kind});

  final PhotoSampleKind kind;

  @override
  Widget build(BuildContext context) {
    const ink = HFColors.avatarInk;

    return switch (kind) {
      // Overflowing the box on purpose: a head-and-shoulders photo is cropped
      // by the frame, which is exactly what it should look like.
      PhotoSampleKind.good => const OverflowBox(
        maxHeight: 150,
        alignment: Alignment.topCenter,
        child: Icon(Icons.person_rounded, size: 110, color: ink),
      ),
      PhotoSampleKind.tooFar => const Center(
        child: Icon(Icons.person_rounded, size: 34, color: ink),
      ),
      PhotoSampleKind.group => const Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 2,
            child: Icon(Icons.person_rounded, size: 54, color: ink),
          ),
          Positioned(
            right: 2,
            child: Icon(Icons.person_rounded, size: 54, color: ink),
          ),
        ],
      ),
    };
  }
}
