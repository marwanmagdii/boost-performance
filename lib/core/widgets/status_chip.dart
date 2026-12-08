import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

enum StatusTone { success, warning, danger, info, neutral }

/// Unified semantic status chip: tinted background + icon + text (never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, defaultIcon) = switch (tone) {
      StatusTone.success => (AppColors.successTint, AppColors.success, Icons.check_circle_rounded),
      StatusTone.warning => (AppColors.warningTint, AppColors.warning, Icons.schedule_rounded),
      StatusTone.danger => (AppColors.dangerTint, AppColors.danger, Icons.warning_amber_rounded),
      StatusTone.info => (AppColors.infoTint, AppColors.info, Icons.info_outline_rounded),
      StatusTone.neutral => (AppColors.surfaceSubtle, AppColors.textMuted, Icons.info_outline_rounded),
    };

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: label,
      child: AnimatedContainer(
        duration: disableAnimations ? Duration.zero : AppDurations.small,
        curve: AppCurves.enter,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.elementGap,
          vertical: AppSpacing.microGap,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? defaultIcon, size: AppIconSize.xs, color: fg),
            const SizedBox(width: AppSpacing.microGap),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
