import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Data shown on the back ("Assigned bay") face of [AccessFlipCard].
class AssignedBayInfo {
  const AssignedBayInfo({
    required this.place,
    required this.lotLabel,
    required this.spaceCode,
    required this.vehicle,
    required this.timerLabel,
    required this.timerValue,
    required this.authMethod,
    this.timerWarning = false,
  });

  final String place; // e.g. "STEER Hub & CEAFA"
  final String lotLabel; // e.g. "Lot B3"
  final String spaceCode; // e.g. "B3-R2"
  final String vehicle;
  final String timerLabel;
  final String timerValue;
  final String authMethod;
  final bool timerWarning;
}

/// Real-time verification state for the three checks on [AccessFlipCard].
class GateChecksState {
  const GateChecksState({
    required this.vehiclePassed,
    required this.driverPassed,
    required this.rfidPassed,
    required this.rfidLinked,
  });

  final bool vehiclePassed;
  final bool driverPassed;
  final bool rfidPassed;
  final bool rfidLinked;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GateChecksState &&
          other.vehiclePassed == vehiclePassed &&
          other.driverPassed == driverPassed &&
          other.rfidPassed == rfidPassed &&
          other.rfidLinked == rfidLinked;

  @override
  int get hashCode =>
      Object.hash(vehiclePassed, driverPassed, rfidPassed, rfidLinked);
}

/// Front: the three gate checks. When [accessGranted] becomes true the passed
/// checks tick in one by one, then the card flips to reveal the assigned bay.
/// Tapping a granted card flips it back and forth.
class AccessFlipCard extends StatefulWidget {
  const AccessFlipCard({
    super.key,
    required this.accessGranted,
    required this.isMotorcycle,
    required this.checks,
    this.bay,
  });

  final bool accessGranted;
  final bool isMotorcycle;
  final GateChecksState checks;
  final AssignedBayInfo? bay;

  @visibleForTesting
  static void resetIntroForTest() {
    _AccessFlipCardState._introPlayed = false;
  }

  @override
  State<AccessFlipCard> createState() => _AccessFlipCardState();
}

class _AccessFlipCardState extends State<AccessFlipCard>
    with TickerProviderStateMixin {
  // Played once per app run so switching tabs doesn't replay the reveal.
  static bool _introPlayed = false;

  late final AnimationController _checks = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  int _revealSeq = 0;

  bool get _canFlip => widget.accessGranted && widget.bay != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncToState(initial: !_checks.isAnimating && _checks.value == 0);
  }

  @override
  void didUpdateWidget(covariant AccessFlipCard old) {
    super.didUpdateWidget(old);
    final oldCanFlip = old.accessGranted && old.bay != null;
    if (old.accessGranted != widget.accessGranted ||
        (old.bay == null) != (widget.bay == null) ||
        old.checks != widget.checks) {
      _syncToState(
        initial: false,
        forcePlay: !oldCanFlip && _canFlip,
      );
    }
  }

  void _syncToState({required bool initial, bool forcePlay = false}) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (!_canFlip) {
      _revealSeq++;
      _checks.value = 0;
      _flip.value = 0;
      if (!reduceMotion && !_scan.isAnimating) {
        _scan.repeat();
      } else if (reduceMotion) {
        _scan.stop();
      }
      return;
    }
    _scan.stop();
    if (!initial && !forcePlay) return;
    if (reduceMotion || (_introPlayed && !forcePlay)) {
      _revealSeq++;
      _checks.value = 1;
      _flip.value = 1;
      return;
    }
    _introPlayed = true;
    _playReveal();
  }

  Future<void> _playReveal() async {
    final seq = ++_revealSeq;
    _flip.value = 0;
    await _checks.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted || !_canFlip || seq != _revealSeq) return;
    HapticFeedback.mediumImpact();
    await _flip.forward(from: 0);
  }

  void _toggle() {
    if (!_canFlip) return;
    _revealSeq++;
    HapticFeedback.selectionClick();
    _checks.value = 1;
    if (_flip.value > 0.5) {
      _flip.reverse();
    } else {
      _flip.forward();
    }
  }

  @override
  void dispose() {
    _revealSeq++;
    _checks.dispose();
    _flip.dispose();
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 244),
        child: AnimatedBuilder(
          animation: _flip,
          builder: (context, _) {
            final t = Curves.easeInOutCubic.transform(_flip.value);
            final angle = t * math.pi;
            final back = angle > math.pi / 2 && widget.bay != null;
            // Slight lift mid-flip for depth.
            final lift = 1 - 0.06 * math.sin(angle);
            final showingBack = _canFlip && _flip.value > 0.5;
            return Semantics(
              button: _canFlip,
              label: showingBack
                  ? 'Assigned bay ${widget.bay?.spaceCode}, ${widget.bay?.place}. Tap to show gate checks.'
                  : (widget.accessGranted
                        ? 'Campus access granted. Tap to show assigned bay.'
                        : 'Campus access. Waiting for gate checks.'),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle)
                  ..scaleByDouble(lift, lift, 1, 1),
                child: back
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _BayFace(bay: widget.bay!),
                      )
                    : _AccessFace(
                        checksAnim: _checks,
                        scan: _scan,
                        granted: widget.accessGranted,
                        isMotorcycle: widget.isMotorcycle,
                        checks: widget.checks,
                        canFlip: _canFlip,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Shared card shell ───────────────────────────────────────────────────────

class _CardShell extends StatelessWidget {
  const _CardShell({required this.colors, required this.child});

  final List<Color> colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Soft diagonal light streaks.
            Positioned(
              right: -60,
              top: -40,
              child: Transform.rotate(
                angle: -0.5,
                child: Container(
                  width: 120,
                  height: 340,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.10),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 40,
              top: -60,
              child: Transform.rotate(
                angle: -0.5,
                child: Container(
                  width: 50,
                  height: 340,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 204),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Front: campus access checks ─────────────────────────────────────────────

class _StepDescriptor {
  const _StepDescriptor({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.passed,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final bool passed;
}

class _AccessFace extends StatelessWidget {
  const _AccessFace({
    required this.checksAnim,
    required this.scan,
    required this.granted,
    required this.isMotorcycle,
    required this.checks,
    required this.canFlip,
  });

  final Animation<double> checksAnim;
  final Animation<double> scan;
  final bool granted;
  final bool isMotorcycle;
  final GateChecksState checks;
  final bool canFlip;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepDescriptor(
        icon: isMotorcycle ? Icons.two_wheeler_rounded : Icons.pin_outlined,
        label: isMotorcycle ? 'Vehicle detected' : 'Plate recognized',
        enabled: true,
        passed: checks.vehiclePassed,
      ),
      _StepDescriptor(
        icon: Icons.face_retouching_natural_rounded,
        label: 'Driver verified',
        enabled: true,
        passed: checks.driverPassed,
      ),
      _StepDescriptor(
        icon: Icons.contactless_outlined,
        label: checks.rfidLinked ? 'RFID tag read' : 'No RFID tag',
        enabled: checks.rfidLinked,
        passed: checks.rfidLinked && checks.rfidPassed,
      ),
    ];

    final firstPending = steps.indexWhere((s) => s.enabled && !s.passed);

    return _CardShell(
      colors: const [Color(0xFFC8102E), Color(0xFFA00F1B), Color(0xFF6B0910)],
      child: AnimatedBuilder(
        animation: Listenable.merge([checksAnim, scan]),
        builder: (context, _) {
          final done = granted && checksAnim.value >= 1;
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'CAMPUS ACCESS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      !granted
                          ? 'Waiting at gate'
                          : (!done
                                ? 'Verifying…'
                                : (canFlip ? 'Tap to view bay' : 'Granted')),
                      key: ValueKey('$granted$done'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (int i = 0; i < steps.length; i++) ...[
                    Expanded(
                      child: _CheckStep(
                        icon: steps[i].icon,
                        label: steps[i].label,
                        enabled: steps[i].enabled,
                        progress: granted
                            ? ((steps[i].enabled && steps[i].passed)
                                  ? ((checksAnim.value * 3) - i).clamp(0.0, 1.0)
                                  : 0.0)
                            : ((steps[i].enabled && steps[i].passed)
                                  ? 1.0
                                  : 0.0),
                        scanning: !granted && i == firstPending,
                        scan: scan.value,
                      ),
                    ),
                    if (i < steps.length - 1)
                      _Connector(
                        enabled: steps[i].enabled && steps[i + 1].enabled,
                        progress: (steps[i].enabled &&
                                steps[i].passed &&
                                steps[i + 1].enabled &&
                                steps[i + 1].passed)
                            ? (granted
                                  ? ((checksAnim.value * 3) - i - 0.6)
                                            .clamp(0.0, 0.4) /
                                        0.4
                                  : 1.0)
                            : 0.0,
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
            ],
          );
        },
      ),
    );
  }
}

class _CheckStep extends StatelessWidget {
  const _CheckStep({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.progress,
    required this.scanning,
    required this.scan,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final double progress; // 0 pending → 1 checked
  final bool scanning;
  final double scan;

  @override
  Widget build(BuildContext context) {
    final checked = enabled && progress >= 1;
    final pop = enabled
        ? Curves.elasticOut.transform(progress.clamp(0.0, 1.0))
        : 0.0;
    final contentAlpha = !enabled ? 0.50 : (checked ? 1.0 : 0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: !enabled ? 0.58 : (checked ? 1.0 : 0.88)),
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 62,
          height: 54,
          child: CustomPaint(
            painter: _CornerFramePainter(
              color: Colors.white.withValues(alpha: enabled ? 0.92 : 0.40),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white.withValues(alpha: contentAlpha),
                  size: 30,
                ),
                if (scanning)
                  Positioned(
                    left: 6,
                    right: 6,
                    top: 5 + 42 * (0.5 - 0.5 * math.cos(scan * 2 * math.pi)),
                    child: Container(
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.85),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 28,
          height: 28,
          child: !enabled
              ? Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.40),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.remove_rounded,
                    size: 16,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: pop,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Color(0xFFA00F1B),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.enabled, required this.progress});

  final bool enabled;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        width: 16,
        height: 2.5,
        child: Stack(
          children: [
            Container(
              color: Colors.white.withValues(alpha: enabled ? 0.35 : 0.18),
            ),
            if (enabled)
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

class _CornerFramePainter extends CustomPainter {
  const _CornerFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 11.0;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, l)
      ..lineTo(0, 0)
      ..lineTo(l, 0)
      ..moveTo(w - l, 0)
      ..lineTo(w, 0)
      ..lineTo(w, l)
      ..moveTo(w, h - l)
      ..lineTo(w, h)
      ..lineTo(w - l, h)
      ..moveTo(l, h)
      ..lineTo(0, h)
      ..lineTo(0, h - l);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornerFramePainter old) => old.color != color;
}

// ─── Back: assigned bay ──────────────────────────────────────────────────────

class _BayFace extends StatelessWidget {
  const _BayFace({required this.bay});

  final AssignedBayInfo bay;

  @override
  Widget build(BuildContext context) {
    final dim = Colors.white.withValues(alpha: 0.78);
    return _CardShell(
      colors: const [Color(0xFF2A2A2E), Color(0xFF151517), Color(0xFF050506)],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ASSIGNED BAY · ${bay.lotLabel.toUpperCase()}',
                      style: TextStyle(
                        color: dim,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      bay.place.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 165),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topRight,
                  child: Text(
                    bay.spaceCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 58,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _BayField(label: 'Vehicle', value: bay.vehicle),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BayField(
                      label: bay.timerLabel,
                      value: bay.timerValue,
                      isTimer: true,
                      valueColor: bay.timerWarning
                          ? const Color(0xFFFFB74D)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _BayField(
                      label: 'Verified by',
                      value: bay.authMethod,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_outlined, size: 16, color: dim),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Tap to flip',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: dim,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BayField extends StatelessWidget {
  const _BayField({
    required this.label,
    required this.value,
    this.isTimer = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isTimer;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: isTimer ? 18 : 16,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
