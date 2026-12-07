import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/models/user_model.dart';
import '../theme/sentry_tokens.dart';

class NavTabSpec {
  const NavTabSpec({
    required this.id,
    required this.route,
    required this.label,
    required this.svgBody,
  });

  final String id;
  final String route;
  final String label;
  final String svgBody;
}

class FluidWaveBottomNav extends StatelessWidget {
  const FluidWaveBottomNav({
    super.key,
    required this.role,
    required this.activeId,
    required this.onSelectTab,
  });

  final AppRole role;
  final String activeId;
  final ValueChanged<NavTabSpec> onSelectTab;

  // Student Navigation: Home, Lot Maps, My Assignment, My Vehicles, Profile
  static const List<NavTabSpec> studentTabs = [
    NavTabSpec(
      id: 'dash',
      route: '/dashboard',
      label: 'Home',
      svgBody:
          '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
    ),
    NavTabSpec(
      id: 'avail',
      route: '/availability',
      label: 'Lot Maps',
      svgBody:
          '<rect x="3" y="3" width="18" height="18" rx="5"/><path d="M10 17V8h3.2a2.8 2.8 0 0 1 0 5.6H10"/>',
    ),
    NavTabSpec(
      id: 'park',
      route: '/my-parking',
      label: 'My Assignment',
      svgBody:
          '<path d="M5 16v-5l1.7-4.2A2 2 0 0 1 8.6 5.5h6.8a2 2 0 0 1 1.9 1.3L19 11v5"/><path d="M3.5 16h17v2.5a.5.5 0 0 1-.5.5h-2a.5.5 0 0 1-.5-.5V18h-11v.5a.5.5 0 0 1-.5.5H4a.5.5 0 0 1-.5-.5z"/><circle cx="7.5" cy="13" r=".9"/><circle cx="16.5" cy="13" r=".9"/>',
    ),
    NavTabSpec(
      id: 'vehicles',
      route: '/vehicles',
      label: 'My Vehicles',
      svgBody:
          '<path d="M5 17H3.5A1.5 1.5 0 0 1 2 15.5v-3A1.5 1.5 0 0 1 3.5 11h17a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5H19"/><path d="M9 17h6"/><path d="M6.5 11 8.5 6.5h7L17.5 11"/><path d="M12 6.5V11"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/>',
    ),
    NavTabSpec(
      id: 'profile',
      route: '/profile',
      label: 'Profile',
      svgBody:
          '<circle cx="12" cy="8" r="4"/><path d="M4 20.5c0-4 4-6.2 8-6.2s8 2.2 8 6.2"/>',
    ),
  ];

  // Guest Navigation: Pass, Parking Availability, Visit, Profile
  static const List<NavTabSpec> visitorTabs = [
    NavTabSpec(
      id: 'visPass',
      route: '/visitor-pass',
      label: 'Pass',
      svgBody:
          '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><path d="M14 14h3v3h-3zM20 14v.01M14 20h3M20 17v4"/>',
    ),
    NavTabSpec(
      id: 'avail',
      route: '/availability',
      label: 'Parking Availability',
      svgBody:
          '<rect x="3" y="3" width="18" height="18" rx="5"/><path d="M10 17V8h3.2a2.8 2.8 0 0 1 0 5.6H10"/>',
    ),
    NavTabSpec(
      id: 'visForm',
      route: '/visitor-form',
      label: 'Visit',
      svgBody:
          '<rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>',
    ),
    NavTabSpec(
      id: 'profile',
      route: '/profile',
      label: 'Profile',
      svgBody:
          '<circle cx="12" cy="8" r="4"/><path d="M4 20.5c0-4 4-6.2 8-6.2s8 2.2 8 6.2"/>',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tabs = role.isGuest ? visitorTabs : studentTabs;
    var activeIndex = tabs.indexWhere((t) => t.id == activeId);
    if (activeIndex < 0) activeIndex = 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(tokens.sp3, 0, tokens.sp3, 10),
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: tokens.navBarBg,
          borderRadius: BorderRadius.circular(30),
          boxShadow: tokens.isDark
              ? const [
                  BoxShadow(
                    color: Color(0x99000000),
                    blurRadius: 36,
                    offset: Offset(0, 14),
                  ),
                  BoxShadow(
                    color: Color(0x73C8102E),
                    blurRadius: 18,
                    offset: Offset(0, 4),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x24141428),
                    blurRadius: 30,
                    offset: Offset(0, 12),
                  ),
                  BoxShadow(
                    color: Color(0x14141428),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalW = constraints.maxWidth;
              final usableW = totalW - 16;
              final tabW = usableW / tabs.length;
              final targetCenter = 8 + (activeIndex + 0.5) * tabW;

              return Stack(
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: targetCenter),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (context, centerVal, _) {
                        return CustomPaint(
                          painter: _FluidWaveArchPainter(
                            centerX: centerVal,
                            isDark: tokens.isDark,
                            waveColor: tokens.navWaveColor,
                            crimson: tokens.crimson,
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++)
                          Expanded(
                            child: _NavTabButton(
                              spec: tabs[i],
                              isActive: i == activeIndex,
                              onTap: () => onSelectTab(tabs[i]),
                            ),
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
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.spec,
    required this.isActive,
    required this.onTap,
  });

  final NavTabSpec spec;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strokeColor = isActive ? tokens.navBarActive : tokens.navBarMuted;
    final hex =
        '#${strokeColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
    final svgXml =
        '<svg viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${spec.svgBody}</svg>';

    return Semantics(
      button: true,
      label: spec.label,
      selected: isActive,
      child: Tooltip(
        message: spec.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 66,
            child: Center(
              child: AnimatedScale(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                scale: isActive ? 1.12 : 1.0,
                child: SvgPicture.string(
                  svgXml,
                  width: 23,
                  height: 23,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FluidWaveArchPainter extends CustomPainter {
  const _FluidWaveArchPainter({
    required this.centerX,
    required this.isDark,
    required this.waveColor,
    required this.crimson,
  });

  final double centerX;
  final bool isDark;
  final Color waveColor;
  final Color crimson;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const halfW = 27.0;
    final x1 = centerX - halfW;
    final x2 = centerX + halfW;
    const topY = 8.0;
    const r = 24.0;
    const top = topY + r;

    final path = Path()
      ..moveTo(0, h - 2)
      ..lineTo(x1 - 20, h - 2)
      ..cubicTo(x1 - 8, h - 2, x1, h - 12, x1, top)
      ..arcToPoint(
        Offset(x1 + r, topY),
        radius: const Radius.circular(r),
        clockwise: true,
      )
      ..lineTo(x2 - r, topY)
      ..arcToPoint(
        Offset(x2, top),
        radius: const Radius.circular(r),
        clockwise: true,
      )
      ..cubicTo(x2, h - 12, x2 + 8, h - 2, x2 + 20, h - 2)
      ..lineTo(w, h - 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? 2.4 : 2.2
      ..strokeCap = StrokeCap.round;

    if (isDark) {
      paint.color = waveColor;
    } else {
      final pLeft = ((x1 - 20) / w).clamp(0.05, 0.90);
      final pRight = ((x2 + 20) / w).clamp(pLeft + 0.05, 0.95);
      paint.shader = LinearGradient(
        colors: [
          crimson.withValues(alpha: 0.25),
          waveColor,
          waveColor,
          crimson.withValues(alpha: 0.25),
        ],
        stops: [0.0, pLeft, pRight, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FluidWaveArchPainter oldDelegate) {
    return oldDelegate.centerX != centerX || oldDelegate.isDark != isDark;
  }
}
