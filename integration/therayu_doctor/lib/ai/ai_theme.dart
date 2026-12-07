import 'package:flutter/material.dart';

/// ============================================================================
/// AI OVERLAY THEME
/// ============================================================================
/// The colours, stroke weights and text styles the skeleton overlay and the
/// doctor's AI panel use. Copied from the therayutech app so the skeleton looks
/// the same everywhere, and kept under Ai* names so it can never clash with the
/// app's own theme classes.
/// ============================================================================
class AiPalette {
  const AiPalette._();

  static const Color surface = Color(0xFF0E3A46);
  static const Color surfaceRaised = Color(0xFF14495A);
  static const Color border = Color(0xFF1F5F70);

  static const Color textPrimary = Color(0xFFEAF4F5);
  static const Color textSecondary = Color(0xFF93B3BC);
  static const Color textMuted = Color(0xFF5D8590);

  static const Color accent = Color(0xFF34AFAF);
  static const Color success = Color(0xFF4FD1A5);
  static const Color warning = Color(0xFFD9A32B);
  static const Color danger = Color(0xFFE2664C);

  static const Color boneSpine = Color(0xFFF2E8D5);
  static const Color boneTorso = Color(0xFF4FD1A5);
  static const Color boneLeft = Color(0xFF46C2C1);
  static const Color boneRight = Color(0xFFE0A92E);
  static const Color handLeft = Color(0xFF7FD8D7);
  static const Color handRight = Color(0xFFF0C868);
  static const Color jointCore = Color(0xFF8FE8E7);
  static const Color jointGlow = accent;
  static const Color inactive = Color(0xFF547984);
  static const Color arc = accent;
  static const Color boneCasing = Color(0xE6041A20);
  static const Color arcCasing = Color(0xD9031419);
}

class AiRadii {
  const AiRadii._();
  static const double sm = 6;
  static const double md = 10;
}

class AiGaps {
  const AiGaps._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
}

class AiStrokes {
  const AiStrokes._();
  static const double bone = 3.2;
  static const double boneOutline = 5.6;
  static const double fingerBone = 1.6;
  static const double arc = 2.8;
  static const double jointCoreRadius = 4.2;
  static const double jointGlowRadius = 8.5;
}

class AiText {
  const AiText._();

  static const String monoFamily = 'monospace';

  static const TextStyle jointBadge = TextStyle(
    fontFamily: monoFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    color: AiPalette.textPrimary,
    height: 1.1,
  );

  static const TextStyle cardHeader = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AiPalette.accent,
    letterSpacing: 1.1,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: AiPalette.textSecondary,
  );

  static const TextStyle value = TextStyle(
    fontFamily: monoFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AiPalette.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AiPalette.textPrimary,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AiPalette.textSecondary,
    height: 1.3,
  );
}
