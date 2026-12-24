import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../domain/intro_slide.dart';
import 'widgets/intro_chrome.dart';
import 'widgets/intro_slide_view.dart';

/// Pages 02–05 — one carousel, four slides, four pagination dots.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == IntroSlide.all.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _finish() => context.go('/login');

  @override
  Widget build(BuildContext context) {
    final slides = IntroSlide.all;
    final screen = MediaQuery.of(context);
    // A short phone gives up some empty margin so the slide's words fit.
    final compact = screen.size.height - screen.padding.vertical < 620;

    return Scaffold(
      backgroundColor: HFColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(25, 12, 25, 12)
              : const EdgeInsets.fromLTRB(25, 24, 25, 25),
          child: Column(
            children: [
              IntroTopLine(onSkip: _finish),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => IntroSlideView(slide: slides[i]),
                ),
              ),
              IntroDots(count: slides.length, active: _index, compact: compact),
              HFPrimaryButton(label: 'GET STARTED', onPressed: _next),
              const SizedBox(height: 13),
              const Text(
                'YOUR TIME, YOUR PLACE',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: .4,
                  color: Color(0xFF9B8E81),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
