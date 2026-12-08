import 'package:flutter/material.dart';

/// Three-layer token architecture (Primitive -> Semantic -> Component).
/// All colors, spacing (8px base), radii, icon sizes, durations, curves, and shadows
/// live in this single source of truth.
abstract final class AppPrimitives {
  // Brand Performance Cobalt Blue (calibrated from Boost Performance logo for WCAG AA ≥ 5.8:1 on light surfaces)
  static const Color cobalt500 = Color(0xFF1466B8);
  static const Color cobalt700 = Color(0xFF0D4A8A);
  static const Color cobalt50 = Color(0xFFEBF4FC);

  // Brand Turbo Red (signature turbo-snail accent from Boost Performance logo)
  static const Color turboRed500 = Color(0xFFD81E18);
  static const Color turboRed50 = Color(0xFFFDF0EF);

  // Backward-compatible aliases
  static const Color crimson500 = cobalt500;
  static const Color crimson700 = cobalt700;
  static const Color crimson50 = cobalt50;

  // Cool Machined Motorsport Neutrals (60% surfaces + 30% structural; never pure #000000 by default)
  static const Color pureBlack = Color(0xFF000000);
  static const Color charcoal950 = Color(0xFF0C192C);
  static const Color charcoal900 = Color(0xFF101B2D);
  static const Color charcoal800 = Color(0xFF1A2B45);
  static const Color slate600 = Color(0xFF4F6078);
  static const Color warmGray100 = Color(0xFFE8EEF5);
  static const Color warmGray50 = Color(0xFFF3F6FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color warmBorder = Color(0xFFD8E1EC);

  // Semantic Status (distinct from brand blue so status never conflates with brand CTAs)
  static const Color green600 = Color(0xFF15803D);
  static const Color green50 = Color(0xFFECFDF3);
  static const Color amber600 = Color(0xFFB45309);
  static const Color amber50 = Color(0xFFFEF7EC);
  static const Color dangerRed600 = Color(0xFFC81E1E);
  static const Color dangerRed50 = Color(0xFFFDECEC);
  static const Color blue600 = Color(0xFF1466B8);
  static const Color blue50 = Color(0xFFEBF4FC);

  // Dark Mode Neutrals (composed cool dark slate palette, never inverted light mode)
  static const Color darkBg = Color(0xFF0B121E);
  static const Color darkSurface = Color(0xFF131D2E);
  static const Color darkSurfaceElevated = Color(0xFF1B2940);
  static const Color darkBorder = Color(0xFF283A54);
  static const Color darkText = Color(0xFFEDF2F7);
  static const Color darkTextMuted = Color(0xFF94A6BE);

  // Strict 8px base scale (4px micro, 6px tight element floor)
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
}

/// Light-mode semantic color roles (60-30-10 + semantic status).
abstract final class AppColors {
  // 10% Interactive Primary Accent (reserved strictly for main CTAs)
  static const Color primary = AppPrimitives.crimson500;
  static const Color primaryDark = AppPrimitives.crimson700;
  static const Color primaryTint = AppPrimitives.crimson50;

  // 30% Secondary & Structural Tones
  static const Color ink = AppPrimitives.charcoal950;
  static const Color inkElevated = AppPrimitives.charcoal800;
  static const Color text = AppPrimitives.charcoal900;
  static const Color textMuted = AppPrimitives.slate600;

  /// Resolves active dark surface tone (Top Bar / Bottom Dock — switches on #141518/#000000 and Red/Black reverse).
  static Color inkOf(BuildContext context) => Theme.of(context).colorScheme.secondary;

  /// Resolves active primary CTA accent (switches on Black/Red vs Red/Black reverse).
  static Color primaryOf(BuildContext context) => Theme.of(context).colorScheme.primary;

  // 60% Calm Neutral Surfaces
  static const Color background = AppPrimitives.warmGray50;
  static const Color surface = AppPrimitives.white;
  static const Color surfaceSubtle = AppPrimitives.warmGray100;
  static const Color border = AppPrimitives.warmBorder;

  // Semantic Status Colors (used strictly for real meaning)
  static const Color success = AppPrimitives.green600;
  static const Color successTint = AppPrimitives.green50;
  static const Color warning = AppPrimitives.amber600;
  static const Color warningTint = AppPrimitives.amber50;
  static const Color danger = AppPrimitives.dangerRed600;
  static const Color dangerTint = AppPrimitives.dangerRed50;
  static const Color info = AppPrimitives.blue600;
  static const Color infoTint = AppPrimitives.blue50;
}

/// Separate dark-mode semantic color roles (lighter elevated cards, softer borders, dimmed accents).
abstract final class AppDarkColors {
  static const Color primary = Color(0xFF3B8CE6);
  static const Color primaryTint = Color(0xFF142840);
  static const Color background = AppPrimitives.darkBg;
  static const Color surface = AppPrimitives.darkSurface;
  static const Color surfaceElevated = AppPrimitives.darkSurfaceElevated;
  static const Color border = AppPrimitives.darkBorder;
  static const Color text = AppPrimitives.darkText;
  static const Color textMuted = AppPrimitives.darkTextMuted;
}

/// Purpose-named spacing tokens (outside-in hierarchy):
/// outerPadding (20) -> sectionGap (24) -> headingToContent (12) -> cardPadding (16) -> elementGap (8) -> tinyGap (6).
abstract final class AppSpacing {
  static const double outerPadding = AppPrimitives.s20;
  static const double sectionGap = AppPrimitives.s24;
  static const double sectionGapLarge = AppPrimitives.s32;
  static const double containerPadding = AppPrimitives.s16;
  static const double cardPadding = AppPrimitives.s16;
  static const double headingToContent = AppPrimitives.s12;
  static const double listRowVertical = AppPrimitives.s12;
  static const double buttonGap = AppPrimitives.s12;
  static const double elementGap = AppPrimitives.s8;
  static const double tinyGap = AppPrimitives.s6;
  static const double microGap = AppPrimitives.s4;
  static const double statusToCtaGap = AppPrimitives.s24;
  static const double minTapTarget = 48;
  static const double topBarHeight = 56;
}

abstract final class AppRadius {
  static const double sm = AppPrimitives.s8;
  static const double md = AppPrimitives.s12;
  static const double lg = AppPrimitives.s16;
  static const double xl = AppPrimitives.s24;
  static const double pill = 999;
}

/// Standardized icon sizes matched to mobile text line-heights.
abstract final class AppIconSize {
  static const double xs = 14;
  static const double sm = 18;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 28;
}

abstract final class AppDurations {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration small = Duration(milliseconds: 160);
  static const Duration headerShow = Duration(milliseconds: 220);
  static const Duration headerHide = Duration(milliseconds: 260);
  static const Duration sheet = Duration(milliseconds: 240);
  static const Duration page = Duration(milliseconds: 200);
  static const Duration shake = Duration(milliseconds: 220);
  static const Duration punchPop = Duration(milliseconds: 260);
  static const Duration progress = Duration(milliseconds: 380);
  static const Duration countUp = Duration(milliseconds: 420);
  static const Duration skeletonDelay = Duration.zero;
  static const Duration staggerStep = Duration(milliseconds: 16);
}

abstract final class AppCurves {
  static const Curve enter = Curves.easeOutCubic;
  static const Curve leave = Curves.easeInCubic;
}

abstract final class AppShadows {
  /// Ultra-subtle ambient shadow tinted with deep navy (4% opacity, high blur).
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A0C192C),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Slightly elevated shadow for floating bars and featured cards (6% opacity, high blur).
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x100C192C),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
  ];
}

abstract final class AppScrims {
  /// Directional gradient scrim for legible text over photography (never a flat dark layer).
  static LinearGradient photoStartToEnd = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [
      AppColors.ink.withOpacity(0.82),
      AppColors.ink.withOpacity(0.45),
      AppColors.ink.withOpacity(0.05),
    ],
    stops: const [0.0, 0.56, 1.0],
  );

  static LinearGradient photoBottomUp = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      AppColors.ink.withOpacity(0.72),
      AppColors.ink.withOpacity(0.22),
      Colors.transparent,
    ],
    stops: const [0.0, 0.45, 1.0],
  );
}
