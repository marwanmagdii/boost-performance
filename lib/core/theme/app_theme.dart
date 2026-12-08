import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../tokens/app_tokens.dart';

/// Builds Boost Performance Material 3 ThemeData paired for English (IBM Plex Sans)
/// and Arabic (IBM Plex Sans Arabic) with strict mobile typography,
/// 60-30-10 color roles, and 8px spacing geometry.
abstract final class AppTheme {
  static TextStyle _baseFont(
    Locale locale, {
    required double size,
    required FontWeight weight,
    required double height,
    Color color = AppColors.text,
    bool tabular = false,
    double? letterSpacing,
  }) {
    final isAr = locale.languageCode == 'ar';
    final fallback = isAr
        ? const ['IBM Plex Sans Arabic', 'Cairo', 'Tahoma', 'Arial', 'sans-serif']
        : const ['IBM Plex Sans', 'Roboto', 'sans-serif'];
    final features = tabular ? const [FontFeature.tabularFigures()] : null;
    try {
      final style = isAr
          ? GoogleFonts.ibmPlexSansArabic(
              fontSize: size,
              fontWeight: weight,
              height: height,
              color: color,
              letterSpacing: 0,
              fontFeatures: features,
            )
          : GoogleFonts.ibmPlexSans(
              fontSize: size,
              fontWeight: weight,
              height: height,
              color: color,
              letterSpacing: letterSpacing,
              fontFeatures: features,
            );
      return style.copyWith(fontFamilyFallback: fallback);
    } catch (_) {
      return TextStyle(
        fontFamily: fallback.first,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        letterSpacing: isAr ? 0 : letterSpacing,
        fontFeatures: features,
      );
    }
  }

  /// Tabular figures helper for prices, odometer km, dates, and points.
  static TextStyle tabular(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData build(
    Locale locale, {
    bool pureBlack = false,
    bool reversed = false,
  }) {
    final isAr = locale.languageCode == 'ar';
    final baseBlack = pureBlack ? AppPrimitives.pureBlack : AppColors.ink;
    final activePrimary = reversed ? baseBlack : AppColors.primary;
    final activeInk = reversed ? AppColors.primary : baseBlack;

    // Tight mobile type scale: large headings use -2.5% tracking and 115% line-height.
    final display = _baseFont(
      locale,
      size: 26,
      weight: FontWeight.w700,
      height: isAr ? 1.25 : 1.15,
      letterSpacing: -0.65,
    );
    final headline = _baseFont(
      locale,
      size: 22,
      weight: FontWeight.w700,
      height: isAr ? 1.28 : 1.18,
      letterSpacing: -0.5,
    );
    final title = _baseFont(
      locale,
      size: 18,
      weight: FontWeight.w700,
      height: isAr ? 1.3 : 1.22,
      letterSpacing: -0.35,
    );
    final subtitle = _baseFont(
      locale,
      size: 16,
      weight: FontWeight.w600,
      height: 1.35,
      letterSpacing: -0.15,
    );
    final body = _baseFont(
      locale,
      size: 14,
      weight: FontWeight.w400,
      height: 1.5,
    );
    final caption = _baseFont(
      locale,
      size: 12,
      weight: FontWeight.w500,
      height: 1.4,
      color: AppColors.textMuted,
      letterSpacing: 0.1,
    );

    final textTheme = TextTheme(
      displaySmall: display,
      headlineMedium: display,
      headlineSmall: headline,
      titleLarge: title,
      titleMedium: subtitle,
      titleSmall: subtitle.copyWith(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0),
      bodyLarge: body.copyWith(fontSize: 15),
      bodyMedium: body,
      bodySmall: caption,
      labelLarge: subtitle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0),
      labelMedium: caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
      labelSmall: caption.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: activePrimary,
      brightness: Brightness.light,
      primary: activePrimary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryTint,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: activeInk,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.surfaceSubtle,
      onSecondaryContainer: activeInk,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textMuted,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      dividerColor: AppColors.border,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.text,
        size: AppIconSize.md,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: activeInk,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: title.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: isAr ? 0 : -0.35,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: activePrimary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.outerPadding,
            vertical: AppSpacing.listRowVertical,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.surface,
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.listRowVertical,
          ),
          side: const BorderSide(color: AppColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: activePrimary,
          minimumSize: const Size(AppSpacing.minTapTarget, 44),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: activeInk,
        secondarySelectedColor: activeInk,
        showCheckmark: false,
        elevation: 0,
        pressElevation: 0,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        labelStyle: caption.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
        secondaryLabelStyle: caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.headingToContent, vertical: AppSpacing.elementGap),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: MaterialStateProperty.all(AppColors.surface),
        surfaceTintColor: MaterialStateProperty.all(Colors.transparent),
        elevation: MaterialStateProperty.all(0),
        side: MaterialStateProperty.all(const BorderSide(color: AppColors.border)),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget, maxHeight: AppSpacing.minTapTarget),
        hintStyle: MaterialStateProperty.all(body.copyWith(color: AppColors.textMuted)),
        textStyle: MaterialStateProperty.all(body.copyWith(color: AppColors.text)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) return Colors.white;
          return Colors.white;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) return activePrimary;
          return const Color(0xFFC8D4E3);
        }),
        trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: AppSpacing.listRowVertical + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
        labelStyle: caption.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600),
        floatingLabelStyle: caption.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
        hintStyle: body.copyWith(color: AppColors.textMuted),
        errorStyle: caption.copyWith(color: AppColors.danger),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: activeInk,
        contentTextStyle: body.copyWith(color: Colors.white),
        actionTextColor: AppColors.primaryTint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
    );
  }
}
