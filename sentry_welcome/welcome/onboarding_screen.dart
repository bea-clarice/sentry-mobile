import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'onboarding_art.dart';
import 'sentry_bridge.dart';

class _Slide {
  const _Slide(this.badge, this.title, this.body, this.art);

  final String badge;
  final String title;
  final String body;
  final Widget art;
}

const _slides = [
  _Slide(
    '3-WAY AI GATE ACCESS',
    'Drive in. Get verified.',
    'UHF RFID, license plate OCR and ArcFace driver verification work '
        'together at the gate. Approved visitors scan a QR pass.',
    GateArt(),
  ),
  _Slide(
    'LIVE AI LOT BLUEPRINTS',
    'Stop circling campus.',
    'Overhead cameras track 127 bays across Lots B1–B4, including cars, '
        'motorcycles and PWD bay B3 L10, plus B5 overflow. Updates arrive live.',
    LotArt(),
  ),
  _Slide(
    'SMART BAYS & DIGITAL PASSES',
    'Your spot, ready for you.',
    'Members get the nearest bay near landmarks like the CEAFA Building, '
        'held on a live timer. Guests register online for a BSUAL-XXXX pass.',
    PassArt(),
  ),
];

/// Route: /tour (starts at slide 1) and /welcome (starts at the last slide).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});

  final int initialPage;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pages =
      PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  bool get _isLast => _page == _slides.length - 1;

  void _goTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _enter(AppRole role, String route) {
    selectRole(ref, role);
    context.push(route);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SentryPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // The Android back button goes to the previous slide first.
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                    child: Row(
                      children: [
                        sentryLogo(28),
                        const SizedBox(width: 8),
                        const SentryWordmark(),
                        const Spacer(),
                        IconButton(
                          tooltip: isDark
                              ? 'Switch to light theme'
                              : 'Switch to dark theme',
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            color: p.text,
                          ),
                          onPressed: () => setThemeMode(
                              ref, isDark ? ThemeMode.light : ThemeMode.dark),
                        ),
                        // Kept in the layout so the header does not shift.
                        Visibility(
                          visible: !_isLast,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: TextButton(
                            onPressed: () => _goTo(_slides.length - 1),
                            child: Text('Skip',
                                style: inter(14, p.muted,
                                    weight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) => _SlideView(_slides[i]),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                    child: Column(
                      children: [
                        _Progress(page: _page, count: _slides.length),
                        const SizedBox(height: 16),
                        AnimatedSize(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 250),
                          alignment: Alignment.bottomCenter,
                          child: _isLast ? _finalActions(p) : _stepActions(p),
                        ),
                        const SizedBox(height: 12),
                        const ComplianceFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepActions(SentryPalette p) {
    return Row(
      children: [
        if (_page > 0) ...[
          Expanded(
            child: OutlinedButton(
              style: _outlined(p),
              onPressed: () => _goTo(_page - 1),
              child: const Text('Back'),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: FilledButton(
            style: _filled(),
            onPressed: () => _goTo(_page + 1),
            child: const Text('Next'),
          ),
        ),
      ],
    );
  }

  Widget _finalActions(SentryPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          style: _filled(),
          onPressed: () => _enter(AppRole.student, '/login'),
          child: const Text('Sign In'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: _outlined(p),
          onPressed: () => _enter(AppRole.guest, '/guest-register'),
          child: const Text('Create Guest Account'),
        ),
        TextButton(
          onPressed: () => _goTo(_page - 1),
          child: Text('Back',
              style: inter(13, p.muted, weight: FontWeight.w700)),
        ),
      ],
    );
  }

  // WIRE (optional): swap these buttons for your SentryButton.
  ButtonStyle _filled() => FilledButton.styleFrom(
        backgroundColor: SentryPalette.crimson,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: inter(15, Colors.white, weight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );

  ButtonStyle _outlined(SentryPalette p) => OutlinedButton.styleFrom(
        foregroundColor: p.text,
        side: BorderSide(color: p.border, width: 1.5),
        minimumSize: const Size.fromHeight(52),
        textStyle: inter(15, p.text, weight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );
}

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide);

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final p = SentryPalette.of(context);
    // Scrolls on short screens or with large text.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          slide.art,
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: p.tint,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(slide.badge,
                style: inter(10.5, p.accent,
                    weight: FontWeight.w800, spacing: 0.8)),
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(slide.title,
                style: inter(28, p.text,
                    weight: FontWeight.w800, spacing: -0.7, height: 1.15)),
          ),
          const SizedBox(height: 10),
          Text(slide.body, style: inter(15, p.muted, height: 1.5)),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = SentryPalette.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Step ${page + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration:
                  still ? Duration.zero : const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == page ? 36 : 10,
              height: 6,
              decoration: BoxDecoration(
                color: i <= page ? p.accent : p.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
