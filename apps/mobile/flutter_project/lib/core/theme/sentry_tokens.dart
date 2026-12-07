import 'package:flutter/material.dart';

@immutable
class SentryTokens extends ThemeExtension<SentryTokens> {
  const SentryTokens({
    required this.bg,
    required this.card,
    required this.subtle,
    required this.line,
    required this.text,
    required this.slate,
    required this.muted,
    required this.crimson,
    required this.maroon,
    required this.crimsonAccent,
    required this.crimsonTint,
    required this.ok,
    required this.okTint,
    required this.okText,
    required this.warn,
    required this.warnTint,
    required this.warnText,
    required this.err,
    required this.errTint,
    required this.errText,
    required this.info,
    required this.infoTint,
    required this.ground,
    required this.paint,
    required this.bayFreeBg,
    required this.bayFreeText,
    required this.bayHeldBg,
    required this.bayHeldText,
    required this.bayMeBg,
    required this.navBarBg,
    required this.navBarMuted,
    required this.navBarActive,
    required this.navWaveColor,
    required this.radiusXs,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.radiusCard,
    required this.radiusPill,
    required this.sp1,
    required this.sp2,
    required this.sp3,
    required this.sp4,
    required this.sp5,
    required this.sp6,
    required this.cardShadow,
    required this.primaryShadow,
    required this.isDark,
  });

  final Color bg;
  final Color card;
  final Color subtle;
  final Color line;
  final Color text;
  final Color slate;
  final Color muted;
  final Color crimson;
  final Color maroon;
  final Color crimsonAccent;
  final Color crimsonTint;
  final Color ok;
  final Color okTint;
  final Color okText;
  final Color warn;
  final Color warnTint;
  final Color warnText;
  final Color err;
  final Color errTint;
  final Color errText;
  final Color info;
  final Color infoTint;
  final Color ground;
  final Color paint;
  final Color bayFreeBg;
  final Color bayFreeText;
  final Color bayHeldBg;
  final Color bayHeldText;
  final Color bayMeBg;
  final Color navBarBg;
  final Color navBarMuted;
  final Color navBarActive;
  final Color navWaveColor;

  final double radiusXs;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double radiusCard;
  final double radiusPill;

  final double sp1;
  final double sp2;
  final double sp3;
  final double sp4;
  final double sp5;
  final double sp6;

  final List<BoxShadow> cardShadow;
  final List<BoxShadow> primaryShadow;
  final bool isDark;

  static const SentryTokens light = SentryTokens(
    bg: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    subtle: Color(0xFFF1F5F9),
    line: Color(0xFFE2E8F0),
    text: Color(0xFF0F172A),
    slate: Color(0xFF475569),
    muted: Color(0xFF64748B),
    crimson: Color(0xFFC8102E),
    maroon: Color(0xFF991B1B),
    crimsonAccent: Color(0xFFC8102E),
    crimsonTint: Color(0xFFFEF2F2),
    ok: Color(0xFF059669),
    okTint: Color(0xFFECFDF5),
    okText: Color(0xFF047857),
    warn: Color(0xFFD97706),
    warnTint: Color(0xFFFFFBEB),
    warnText: Color(0xFFB45309),
    err: Color(0xFFC8102E),
    errTint: Color(0xFFFEF2F2),
    errText: Color(0xFFB91C1C),
    info: Color(0xFF0284C7),
    infoTint: Color(0xFFF0F9FF),
    ground: Color(0xFFE3E9F1),
    paint: Color(0xFFFFFFFF),
    bayFreeBg: Color(0xFFD1FAE5),
    bayFreeText: Color(0xFF065F46),
    bayHeldBg: Color(0xFFFEF3C7),
    bayHeldText: Color(0xFF92400E),
    bayMeBg: Color(0xFFFEE2E2),
    navBarBg: Color(0xFFFFFFFF),
    navBarMuted: Color(0xFF8A8F9A),
    navBarActive: Color(0xFFC8102E),
    navWaveColor: Color(0xFFE01E3E),
    radiusXs: 4.0,
    radiusSm: 8.0,
    radiusMd: 12.0,
    radiusLg: 16.0,
    radiusXl: 20.0,
    radiusCard: 22.0,
    radiusPill: 999.0,
    sp1: 4.0,
    sp2: 8.0,
    sp3: 12.0,
    sp4: 16.0,
    sp5: 20.0,
    sp6: 24.0,
    cardShadow: [
      BoxShadow(
        color: Color(0x180F172A),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
    ],
    primaryShadow: [],
    isDark: false,
  );

  static const SentryTokens dark = SentryTokens(
    bg: Color(0xFF000000),
    card: Color(0xFF121215),
    subtle: Color(0xFF18181C),
    line: Color(0xFF24242A),
    text: Color(0xFFFFFFFF),
    slate: Color(0xFFCBD5E1),
    muted: Color(0xFF94A3B8),
    crimson: Color(0xFFC8102E),
    maroon: Color(0xFF991B1B),
    crimsonAccent: Color(0xFFF87171),
    crimsonTint: Color(0xFF2A0E14),
    ok: Color(0xFF10B981),
    okTint: Color(0x2610B981),
    okText: Color(0xFF34D399),
    warn: Color(0xFFF59E0B),
    warnTint: Color(0x26F59E0B),
    warnText: Color(0xFFFBBF24),
    err: Color(0xFFEF4444),
    errTint: Color(0x29EF4444),
    errText: Color(0xFFF87171),
    info: Color(0xFF38BDF8),
    infoTint: Color(0x2438BDF8),
    ground: Color(0xFF0A0A0D),
    paint: Color(0xFF262630),
    bayFreeBg: Color(0x3810B981),
    bayFreeText: Color(0xFF34D399),
    bayHeldBg: Color(0x38F59E0B),
    bayHeldText: Color(0xFFFCD34D),
    bayMeBg: Color(0x40C8102E),
    navBarBg: Color(0xFFC8102E),
    navBarMuted: Color(0xB8FFFFFF),
    navBarActive: Color(0xFFFFFFFF),
    navWaveColor: Color(0xFF0A0A0C),
    radiusXs: 4.0,
    radiusSm: 8.0,
    radiusMd: 12.0,
    radiusLg: 16.0,
    radiusXl: 20.0,
    radiusCard: 22.0,
    radiusPill: 999.0,
    sp1: 4.0,
    sp2: 8.0,
    sp3: 12.0,
    sp4: 16.0,
    sp5: 20.0,
    sp6: 24.0,
    cardShadow: [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
    ],
    primaryShadow: [],
    isDark: true,
  );

  @override
  SentryTokens copyWith({
    Color? bg,
    Color? card,
    Color? subtle,
    Color? line,
    Color? text,
    Color? slate,
    Color? muted,
    Color? crimson,
    Color? maroon,
    Color? crimsonAccent,
    Color? crimsonTint,
    Color? ok,
    Color? okTint,
    Color? okText,
    Color? warn,
    Color? warnTint,
    Color? warnText,
    Color? err,
    Color? errTint,
    Color? errText,
    Color? info,
    Color? infoTint,
    Color? ground,
    Color? paint,
    Color? bayFreeBg,
    Color? bayFreeText,
    Color? bayHeldBg,
    Color? bayHeldText,
    Color? bayMeBg,
    Color? navBarBg,
    Color? navBarMuted,
    Color? navBarActive,
    Color? navWaveColor,
    double? radiusXs,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? radiusCard,
    double? radiusPill,
    double? sp1,
    double? sp2,
    double? sp3,
    double? sp4,
    double? sp5,
    double? sp6,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? primaryShadow,
    bool? isDark,
  }) {
    return SentryTokens(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      subtle: subtle ?? this.subtle,
      line: line ?? this.line,
      text: text ?? this.text,
      slate: slate ?? this.slate,
      muted: muted ?? this.muted,
      crimson: crimson ?? this.crimson,
      maroon: maroon ?? this.maroon,
      crimsonAccent: crimsonAccent ?? this.crimsonAccent,
      crimsonTint: crimsonTint ?? this.crimsonTint,
      ok: ok ?? this.ok,
      okTint: okTint ?? this.okTint,
      okText: okText ?? this.okText,
      warn: warn ?? this.warn,
      warnTint: warnTint ?? this.warnTint,
      warnText: warnText ?? this.warnText,
      err: err ?? this.err,
      errTint: errTint ?? this.errTint,
      errText: errText ?? this.errText,
      info: info ?? this.info,
      infoTint: infoTint ?? this.infoTint,
      ground: ground ?? this.ground,
      paint: paint ?? this.paint,
      bayFreeBg: bayFreeBg ?? this.bayFreeBg,
      bayFreeText: bayFreeText ?? this.bayFreeText,
      bayHeldBg: bayHeldBg ?? this.bayHeldBg,
      bayHeldText: bayHeldText ?? this.bayHeldText,
      bayMeBg: bayMeBg ?? this.bayMeBg,
      navBarBg: navBarBg ?? this.navBarBg,
      navBarMuted: navBarMuted ?? this.navBarMuted,
      navBarActive: navBarActive ?? this.navBarActive,
      navWaveColor: navWaveColor ?? this.navWaveColor,
      radiusXs: radiusXs ?? this.radiusXs,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusXl: radiusXl ?? this.radiusXl,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusPill: radiusPill ?? this.radiusPill,
      sp1: sp1 ?? this.sp1,
      sp2: sp2 ?? this.sp2,
      sp3: sp3 ?? this.sp3,
      sp4: sp4 ?? this.sp4,
      sp5: sp5 ?? this.sp5,
      sp6: sp6 ?? this.sp6,
      cardShadow: cardShadow ?? this.cardShadow,
      primaryShadow: primaryShadow ?? this.primaryShadow,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  SentryTokens lerp(ThemeExtension<SentryTokens>? other, double t) {
    if (other is! SentryTokens) return this;
    return SentryTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      maroon: Color.lerp(maroon, other.maroon, t)!,
      crimsonAccent: Color.lerp(crimsonAccent, other.crimsonAccent, t)!,
      crimsonTint: Color.lerp(crimsonTint, other.crimsonTint, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      okTint: Color.lerp(okTint, other.okTint, t)!,
      okText: Color.lerp(okText, other.okText, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnTint: Color.lerp(warnTint, other.warnTint, t)!,
      warnText: Color.lerp(warnText, other.warnText, t)!,
      err: Color.lerp(err, other.err, t)!,
      errTint: Color.lerp(errTint, other.errTint, t)!,
      errText: Color.lerp(errText, other.errText, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      ground: Color.lerp(ground, other.ground, t)!,
      paint: Color.lerp(paint, other.paint, t)!,
      bayFreeBg: Color.lerp(bayFreeBg, other.bayFreeBg, t)!,
      bayFreeText: Color.lerp(bayFreeText, other.bayFreeText, t)!,
      bayHeldBg: Color.lerp(bayHeldBg, other.bayHeldBg, t)!,
      bayHeldText: Color.lerp(bayHeldText, other.bayHeldText, t)!,
      bayMeBg: Color.lerp(bayMeBg, other.bayMeBg, t)!,
      navBarBg: Color.lerp(navBarBg, other.navBarBg, t)!,
      navBarMuted: Color.lerp(navBarMuted, other.navBarMuted, t)!,
      navBarActive: Color.lerp(navBarActive, other.navBarActive, t)!,
      navWaveColor: Color.lerp(navWaveColor, other.navWaveColor, t)!,
      radiusXs: radiusXs,
      radiusSm: radiusSm,
      radiusMd: radiusMd,
      radiusLg: radiusLg,
      radiusXl: radiusXl,
      radiusCard: radiusCard,
      radiusPill: radiusPill,
      sp1: sp1,
      sp2: sp2,
      sp3: sp3,
      sp4: sp4,
      sp5: sp5,
      sp6: sp6,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      primaryShadow: t < 0.5 ? primaryShadow : other.primaryShadow,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension SentryTokensBuildContext on BuildContext {
  SentryTokens get tokens =>
      Theme.of(this).extension<SentryTokens>() ?? SentryTokens.light;
}

