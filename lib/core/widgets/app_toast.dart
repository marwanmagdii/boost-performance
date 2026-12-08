import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/app_tokens.dart';

enum AppToastTone { neutral, success, warning, error }

/// Unified floating toast primitive with semantic icons, haptics, auto-dismiss,
/// and optional Undo action for destructive operations.
abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    AppToastTone tone = AppToastTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    if (tone == AppToastTone.success) {
      HapticFeedback.lightImpact();
    } else if (tone == AppToastTone.error) {
      HapticFeedback.mediumImpact();
    }

    final (icon, iconColor) = switch (tone) {
      AppToastTone.success => (Icons.check_circle_rounded, AppColors.success),
      AppToastTone.warning => (Icons.info_rounded, AppColors.warning),
      AppToastTone.error => (Icons.error_outline_rounded, AppColors.danger),
      AppToastTone.neutral => (Icons.info_outline_rounded, Colors.white70),
    };

    final effectiveDuration = duration ??
        (actionLabel != null ? const Duration(seconds: 5) : const Duration(milliseconds: 2200));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: effectiveDuration,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.outerPadding,
            0,
            AppSpacing.outerPadding,
            AppSpacing.cardPadding,
          ),
          backgroundColor: AppColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          content: Row(
            children: [
              Icon(icon, size: AppIconSize.sm, color: iconColor),
              const SizedBox(width: AppSpacing.elementGap),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: AppColors.primaryTint,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
