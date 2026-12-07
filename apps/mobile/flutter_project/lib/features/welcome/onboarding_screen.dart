import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'onboarding_art.dart';
import 'sentry_bridge.dart';

class _Slide {
  const _Slide({
    required this.badge,
    required this.titleLine1,
    required this.titleLine2,
    required this.body,
    required this.glowColor,
    required this.artBuilder,
  });

  final String badge;
  final String titleLine1;
  final String titleLine2;
  final String body;
  final Color glowColor;
  final Widget Function(double parallax, double stageHeight) artBuilder;
}

final List<_Slide> _slides = [
  _Slide(
    badge: '3-WAY AI GATE ACCESS',
    titleLine1: 'Drive in.',
    titleLine2: 'Get verified.',
    body:
        'RFID, plate OCR, and ArcFace verify members automatically; visitors scan a QR pass.',
    glowColor: SentryPalette.crimson,
    artBuilder: (parallax, h) => GateArt(parallax: parallax, height: h),
  ),
  _Slide(
    badge: 'LIVE AI LOT MAPS',
    titleLine1: 'Stop circling',
    titleLine2: 'the campus.',
    body:
        'Live camera maps track 127 bays across Lots B1–B4 plus B5 overflow.',
    glowColor: const Color(0xFF059669),
    artBuilder: (parallax, h) => LotArt(parallax: parallax, height: h),
  ),
  _Slide(
    badge: 'SMART BAYS & DIGITAL PASSES',
    titleLine1: 'Your bay,',
    titleLine2: 'ready for you.',
    body:
        'Nearest-bay holds near CEAFA for members, and BSUAL-XXXX QR passes for guests.',
    glowColor: const Color(0xFFD97706),
    artBuilder: (parallax, h) => PassArt(parallax: parallax, height: h),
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
  late double _pagePosition = widget.initialPage.toDouble();

  @override
  void initState() {
    super.initState();
    _pages.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_pages.hasClients) return;
    final nextPos = _pages.page;
    if (nextPos != null && mounted) {
      setState(() => _pagePosition = nextPos);
    }
  }

  bool get _isLast => _page == _slides.length - 1;

  void _goTo(int page) {
    final target = page.clamp(0, _slides.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 440),
        curve: const Cubic(0.16, 1, 0.3, 1),
      );
    }
  }

  void _enter(AppRole role, String route) {
    selectRole(ref, role);
    context.go(route);
  }

  @override
  void dispose() {
    _pages.removeListener(_onScroll);
    _pages.dispose();
    super.dispose();
  }

  Color _interpolatedGlow(double pos) {
    final floorIdx = pos.floor().clamp(0, _slides.length - 1);
    final ceilIdx = pos.ceil().clamp(0, _slides.length - 1);
    final t = (pos - floorIdx).clamp(0.0, 1.0);
    return Color.lerp(_slides[floorIdx].glowColor, _slides[ceilIdx].glowColor, t)!;
  }

  @override
  Widget build(BuildContext context) {
    final p = SentryPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ambientGlow = _interpolatedGlow(_pagePosition);

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Dynamic scroll-driven top ambient spotlight
            Positioned(
              top: -110,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment(
                    ((_pagePosition - 1.0) * 0.45).clamp(-0.7, 0.7),
                    0,
                  ),
                  child: Container(
                    width: 340,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          ambientGlow.withValues(alpha: isDark ? 0.24 : 0.12),
                          ambientGlow.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stageHeight =
                          (constraints.maxHeight * 0.42).clamp(220.0, 286.0);

                      return Column(
                        children: [
                          // Sleek Header
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 16, 4),
                            child: Row(
                              children: [
                                sentryLogo(28),
                                const SizedBox(width: 9),
                                const SentryWordmark(size: 17),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.tint,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: p.brandCrimson
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: Text(
                                    'BATSTATEU',
                                    style: inter(
                                      9.5,
                                      p.accent,
                                      weight: FontWeight.w800,
                                      spacing: 0.7,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _HeaderIconCircle(
                                  tooltip: isDark
                                      ? 'Switch to light theme'
                                      : 'Switch to dark theme',
                                  icon: isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                  p: p,
                                  onTap: () => setThemeMode(
                                    ref,
                                    isDark ? ThemeMode.light : ThemeMode.dark,
                                  ),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: _isLast
                                      ? const SizedBox(width: 4)
                                      : Padding(
                                          padding: const EdgeInsets.only(left: 6),
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              minimumSize: const Size(44, 36),
                                            ),
                                            onPressed: () =>
                                                _goTo(_slides.length - 1),
                                            child: Text(
                                              'Skip',
                                              style: inter(
                                                13,
                                                p.muted,
                                                weight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          // Scroll-Parallax Slide Stage + Editorial Copy
                          Expanded(
                            child: PageView.builder(
                              controller: _pages,
                              itemCount: _slides.length,
                              onPageChanged: (i) => setState(() => _page = i),
                              itemBuilder: (context, i) {
                                final delta = (_pagePosition - i).clamp(-1.0, 1.0);
                                return _ParallaxSlideView(
                                  slide: _slides[i],
                                  delta: delta,
                                  stageHeight: stageHeight,
                                );
                              },
                            ),
                          ),
                          // Bottom Action Dock
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 6, 22, 14),
                            child: Column(
                              children: [
                                _InteractiveProgress(
                                  page: _page,
                                  count: _slides.length,
                                  onSelect: _goTo,
                                ),
                                const SizedBox(height: 16),
                                AnimatedSize(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                          ? Duration.zero
                                          : const Duration(milliseconds: 280),
                                  curve: const Cubic(0.16, 1, 0.3, 1),
                                  alignment: Alignment.bottomCenter,
                                  child: _isLast
                                      ? _finalActions(p)
                                      : _stepActions(p),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepActions(SentryPalette p) {
    return Row(
      children: [
        if (_page > 0) ...[
          Expanded(
            flex: 2,
            child: _TactileButton(
              label: 'Back',
              variant: _BtnVariant.outline,
              p: p,
              onPressed: () => _goTo(_page - 1),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 3,
          child: _TactileButton(
            label: 'Next',
            trailingIcon: Icons.arrow_forward_rounded,
            variant: _BtnVariant.primary,
            p: p,
            onPressed: () => _goTo(_page + 1),
          ),
        ),
      ],
    );
  }

  Widget _finalActions(SentryPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TactileButton(
          label: 'Sign In',
          leadingIcon: Icons.login_rounded,
          variant: _BtnVariant.primary,
          p: p,
          onPressed: () => _enter(AppRole.student, '/login'),
        ),
        const SizedBox(height: 10),
        _TactileButton(
          label: 'Create Guest Account',
          leadingIcon: Icons.person_add_alt_1_outlined,
          variant: _BtnVariant.outline,
          p: p,
          onPressed: () => _enter(AppRole.guest, '/guest-register'),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => _goTo(_page - 1),
          child: Text(
            'Back',
            style: inter(13, p.muted, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ParallaxSlideView extends StatelessWidget {
  const _ParallaxSlideView({
    required this.slide,
    required this.delta,
    required this.stageHeight,
  });

  final _Slide slide;
  final double delta;
  final double stageHeight;

  @override
  Widget build(BuildContext context) {
    final p = SentryPalette.of(context);
    final absDelta = delta.abs().clamp(0.0, 1.0);
    final opacity = (1.0 - absDelta * 0.45).clamp(0.0, 1.0);
    final scale = 1.0 - absDelta * 0.06;
    final tiltY = delta * 0.09;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
      child: Opacity(
        opacity: opacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(tiltY)
                ..scaleByDouble(scale, scale, 1.0, 1.0),
              child: slide.artBuilder(delta, stageHeight),
            ),
            const SizedBox(height: 20),
            Transform.translate(
              offset: Offset(delta * -18, 0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: p.tint,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: p.brandCrimson.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: p.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      slide.badge,
                      style: inter(
                        10,
                        p.accent,
                        weight: FontWeight.w800,
                        spacing: 0.9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Transform.translate(
              offset: Offset(delta * -28, 0),
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.titleLine1,
                      style: inter(
                        30,
                        p.text,
                        weight: FontWeight.w800,
                        spacing: -0.9,
                        height: 1.08,
                      ),
                    ),
                    Text(
                      slide.titleLine2,
                      style: inter(
                        30,
                        p.accent,
                        weight: FontWeight.w800,
                        spacing: -0.9,
                        height: 1.12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Transform.translate(
              offset: Offset(delta * -14, 0),
              child: Text(
                slide.body,
                style: inter(14, p.muted, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InteractiveProgress extends StatelessWidget {
  const _InteractiveProgress({
    required this.page,
    required this.count,
    required this.onSelect,
  });

  final int page;
  final int count;
  final ValueChanged<int> onSelect;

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
            GestureDetector(
              onTap: () => onSelect(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: AnimatedContainer(
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  curve: const Cubic(0.16, 1, 0.3, 1),
                  width: i == page ? 38 : 10,
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: i <= page
                        ? LinearGradient(
                            colors: [p.brandCrimson, p.accent],
                          )
                        : null,
                    color: i <= page ? null : p.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderIconCircle extends StatelessWidget {
  const _HeaderIconCircle({
    required this.tooltip,
    required this.icon,
    required this.p,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final SentryPalette p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.card,
        shape: CircleBorder(side: BorderSide(color: p.border, width: 1)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 17, color: p.text),
          ),
        ),
      ),
    );
  }
}

enum _BtnVariant { primary, outline }

class _TactileButton extends StatefulWidget {
  const _TactileButton({
    required this.label,
    required this.variant,
    required this.p,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final _BtnVariant variant;
  final SentryPalette p;
  final VoidCallback onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  @override
  State<_TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<_TactileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.variant == _BtnVariant.primary;
    final fg = isPrimary ? Colors.white : widget.p.text;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: const Cubic(0.16, 1, 0.3, 1),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: isPrimary
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFE11D48),
                      widget.p.brandCrimson,
                      widget.p.brandMaroon,
                    ],
                  )
                : null,
            color: isPrimary ? null : widget.p.card,
            borderRadius: BorderRadius.circular(16),
            border: isPrimary
                ? null
                : Border.all(color: widget.p.border, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(widget.leadingIcon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: inter(
                    14.5,
                    fg,
                    weight: FontWeight.w700,
                    spacing: -0.2,
                  ),
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.trailingIcon, size: 18, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
