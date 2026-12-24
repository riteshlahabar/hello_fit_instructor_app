import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/intro_slide.dart';
import 'intro_art.dart';
import 'intro_fit.dart';

/// One slide: photo, eyebrow, heading, description — sized by [IntroFit] so
/// the whole description shows without scrolling.
class IntroSlideView extends StatefulWidget {
  const IntroSlideView({super.key, required this.slide});

  final IntroSlide slide;

  @override
  State<IntroSlideView> createState() => _IntroSlideViewState();
}

class _IntroSlideViewState extends State<IntroSlideView> {
  @override
  void initState() {
    super.initState();
    // google_fonts loads after the first frame, and the real letters measure
    // differently from the stand-in ones.
    PaintingBinding.instance.systemFonts.addListener(_remeasure);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_remeasure);
    super.dispose();
  }

  void _remeasure() {
    if (mounted) setState(() {});
  }

  TextSpan get _eyebrow => TextSpan(
    text: widget.slide.eyebrow,
    style: const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 2,
      color: HFColors.primary,
    ),
  );

  TextSpan _heading(IntroFit fit) => TextSpan(
    text: '${widget.slide.headline}\n',
    style: AppTheme.display(fit.heading),
    children: [
      TextSpan(
        text: widget.slide.headlineAccent,
        style: AppTheme.display(fit.heading, color: HFColors.primary),
      ),
    ],
  );

  TextSpan _description(IntroFit fit) => TextSpan(
    text: widget.slide.description,
    style: TextStyle(
      fontSize: 12,
      height: fit.leading,
      color: const Color(0xFF75695E),
    ),
  );

  /// Height [span] takes when a [Text] draws it at [width].
  double _textHeight(BuildContext context, TextSpan span, double width) {
    final inherited = DefaultTextStyle.of(context).style;
    final painter = TextPainter(
      text: TextSpan(
        style: MediaQuery.boldTextOf(context)
            ? inherited.copyWith(fontWeight: FontWeight.bold)
            : inherited,
        children: [span],
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  double _slideHeight(BuildContext context, IntroFit fit, double width) =>
      fit.above +
      IntroArt.height * fit.photo +
      fit.below +
      _textHeight(context, _eyebrow, width) +
      _textHeight(context, _heading(fit), width) +
      _textHeight(context, _description(fit), width) +
      fit.gap * 2 +
      1;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final fit = IntroFit.within(
          box.maxHeight,
          (fit) => _slideHeight(context, fit, box.maxWidth),
        );

        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: fit.above),
              IntroArt(
                image: widget.slide.image,
                tagLeft: widget.slide.tagLeft,
                tagRight: widget.slide.tagRight,
                scale: fit.photo,
              ),
              SizedBox(height: fit.below),
              Text.rich(_eyebrow, textAlign: TextAlign.center),
              SizedBox(height: fit.gap),
              Text.rich(_heading(fit), textAlign: TextAlign.center),
              SizedBox(height: fit.gap + 1),
              Text.rich(_description(fit), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }
}
