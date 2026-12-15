import 'package:material_ui/material_ui.dart';

/// Warm celebratory Material 3 color palette for GiftMind (light + dark).
class AppColors {
  AppColors._();

  /// Primary rose/crimson ribbon accent.
  static const Color primary = Color(0xFFD64550);
  static const Color primaryDark = Color(0xFFB3323C);
  static const Color primaryContainer = Color(0xFFFFE6E8);
  static const Color onPrimaryContainer = Color(0xFF5C1018);

  /// Secondary warm amber/marigold gift-tag accent.
  static const Color secondary = Color(0xFFD9822B);
  static const Color secondaryContainer = Color(0xFFFFF1DC);
  static const Color onSecondaryContainer = Color(0xFF5C3200);

  /// Tertiary celebratory sage/emerald accent for given/completed states.
  static const Color tertiary = Color(0xFF2E7D63);
  static const Color tertiaryContainer = Color(0xFFD5F3E8);
  static const Color onTertiaryContainer = Color(0xFF002117);

  /// Warm cream-blush light surfaces (Stitch Warm Celebratory tokens).
  static const Color background = Color(0xFFFFF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8F2EF);
  static const Color surfaceVariant = Color(0xFFF2EDE9);
  static const Color cardBorder = Color(0xFFEEDAD3);

  /// Warm dark theme surfaces (deep plum-espresso, matching rose/amber).
  static const Color darkBackground = Color(0xFF1A1212);
  static const Color darkSurface = Color(0xFF251A1A);
  static const Color darkSurfaceVariant = Color(0xFF332525);
  static const Color darkCardBorder = Color(0xFF4A3636);
  static const Color darkPrimaryContainer = Color(0xFF5D1B22);
  static const Color darkOnPrimaryContainer = Color(0xFFFFDAD9);
  static const Color darkSecondaryContainer = Color(0xFF543008);
  static const Color darkOnSecondaryContainer = Color(0xFFFFE0BE);
  static const Color darkTertiaryContainer = Color(0xFF154435);
  static const Color darkOnTertiaryContainer = Color(0xFFC9F2E2);
  static const Color darkTextPrimary = Color(0xFFF9EFEA);
  static const Color darkTextSecondary = Color(0xFFCBB6B2);
  static const Color darkTextMuted = Color(0xFF9C8582);

  /// Semantic status colors aligned with the 3-step Idea -> Bought -> Given journey.
  static const Color ideaBadge = Color(0xFFD9822B);
  static const Color ideaContainer = Color(0xFFFFF1DC);
  static const Color boughtBadge = Color(0xFFD64550);
  static const Color boughtContainer = Color(0xFFFFE6E8);
  static const Color givenBadge = Color(0xFF2E7D63);
  static const Color givenContainer = Color(0xFFD5F3E8);

  /// Warning / over-budget colors.
  static const Color warning = Color(0xFFC62828);
  static const Color warningContainer = Color(0xFFFFE4E4);

  /// Text hierarchy (light).
  static const Color textPrimary = Color(0xFF2A1819);
  static const Color textSecondary = Color(0xFF6B5652);
  static const Color textMuted = Color(0xFF8D7470);

  /// Adaptive avatar tint pairs for initials circles.
  static const List<(Color bg, Color fg)> avatarTints = [
    (primaryContainer, primaryDark),
    (secondaryContainer, onSecondaryContainer),
    (tertiaryContainer, onTertiaryContainer),
    (Color(0xFFF2EDE9), textPrimary),
  ];

  static (Color bg, Color fg) avatarTintFor(String seed) {
    if (seed.isEmpty) return avatarTints.first;
    final index = seed.codeUnitAt(0) % avatarTints.length;
    return avatarTints[index];
  }

  /// Brightness-aware helpers for custom painted/decorated widgets.
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color adaptiveSurface(BuildContext context) =>
      isDark(context) ? darkSurface : surface;

  static Color adaptiveSurfaceLow(BuildContext context) =>
      isDark(context) ? darkSurfaceVariant : surfaceContainerLow;

  static Color adaptiveBorder(BuildContext context) =>
      isDark(context) ? darkCardBorder : cardBorder;

  static Color adaptiveTextPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : textPrimary;

  static Color adaptiveTextSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : textSecondary;

  static Color adaptiveTextMuted(BuildContext context) =>
      isDark(context) ? darkTextMuted : textMuted;
}
