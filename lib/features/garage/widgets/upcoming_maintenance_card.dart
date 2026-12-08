import 'package:flutter/material.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_progress_bar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/app_models.dart';

/// Grouped "Upcoming Maintenance" card with:
/// - 3-state color indicator summary (Red = Overdue, Yellow = Due Soon, Green = Good)
/// - Per-item status badge, progress bar, and RTL-accurate chevron (always faces left in Arabic)
class UpcomingMaintenanceCard extends StatelessWidget {
  const UpcomingMaintenanceCard({
    super.key,
    required this.car,
    required this.items,
    required this.onItemTap,
    this.onAddTap,
  });

  final CarModel car;
  final List<MaintenanceItem> items;
  final ValueChanged<MaintenanceItem> onItemTap;
  final VoidCallback? onAddTap;

  static const Color _yellowStatus = Color(0xFFD99A00);
  static const Color _yellowTint = Color(0xFFFFF8E1);

  IconData _iconFor(MaintenanceItem item) {
    if (item.isEngineOil) return Icons.water_drop_outlined;
    final en = item.title.en.toLowerCase();
    if (en.contains('brake')) return Icons.adjust_rounded;
    if (en.contains('filter') || en.contains('cabin') || en.contains('ac')) return Icons.air_rounded;
    if (en.contains('tire') || en.contains('wheel')) return Icons.tire_repair_rounded;
    return Icons.build_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final now = DateTime.now();

    int redCount = 0;
    int yellowCount = 0;
    int greenCount = 0;
    for (final item in items) {
      final ratio = item.effectiveRatio(car.odometerKm, now);
      if (ratio > 1.0) {
        redCount++;
      } else if (ratio >= 0.60) {
        yellowCount++;
      } else {
        greenCount++;
      }
    }

    final countLabel = lang == 'ar' ? '${items.length} بنود' : '${items.length} items';

    return AppCard(
      padding: EdgeInsets.zero,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.cardPadding,
              AppSpacing.headingToContent,
              AppSpacing.headingToContent,
              AppSpacing.elementGap,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    lang == 'ar' ? 'الصيانة القادمة' : 'Upcoming Maintenance',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  countLabel,
                  style: AppTheme.tabular(theme.textTheme.bodySmall),
                ),
                if (onAddTap != null) ...[
                  const SizedBox(width: AppSpacing.elementGap),
                  Semantics(
                    button: true,
                    label: l10n.garageAddMaintenanceItem,
                    child: PressableScale(
                      onTap: onAddTap,
                      haptic: true,
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(Icons.add_rounded, size: AppIconSize.md, color: AppColors.ink),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 3-State Status Strip: Red (Overdue) · Yellow (Due Soon) · Green (OK)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.cardPadding,
              0,
              AppSpacing.cardPadding,
              AppSpacing.headingToContent,
            ),
            child: Wrap(
              spacing: AppSpacing.elementGap,
              runSpacing: AppSpacing.tinyGap,
              children: [
                _StatePill(
                  color: AppColors.danger,
                  bg: AppColors.dangerTint,
                  label: '${l10n.garageStatusOverdue} ($redCount)',
                ),
                _StatePill(
                  color: _yellowStatus,
                  bg: _yellowTint,
                  label: '${l10n.garageStatusDueSoon} ($yellowCount)',
                ),
                _StatePill(
                  color: AppColors.success,
                  bg: AppColors.successTint,
                  label: '${l10n.garageStatusOk} ($greenCount)',
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.cardPadding),
                child: Divider(height: 1),
              ),
            _UpcomingRow(
              item: items[i],
              car: car,
              now: now,
              icon: _iconFor(items[i]),
              onTap: () => onItemTap(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({
    required this.color,
    required this.bg,
    required this.label,
  });

  final Color color;
  final Color bg;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.elementGap,
        vertical: AppSpacing.microGap,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.tinyGap),
          Text(
            label,
            style: AppTheme.tabular(
              Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.car,
    required this.now,
    required this.icon,
    required this.onTap,
  });

  final MaintenanceItem item;
  final CarModel car;
  final DateTime now;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);

    final ratio = item.effectiveRatio(car.odometerKm, now);
    final pct = (ratio.clamp(0.0, 1.0) * 100).round();
    final remKm = item.remainingKm(car.odometerKm);
    final remDays = item.remainingDays(now);
    final isOverdue = ratio > 1.0;
    final isDueSoon = !isOverdue && ratio >= 0.60;

    final Color barColor = isOverdue
        ? AppColors.danger
        : (isDueSoon ? UpcomingMaintenanceCard._yellowStatus : AppColors.success);

    final String rightMetric = remKm < 0
        ? l10n.garageKmOver(AppFormatters.number(-remKm))
        : l10n.garageKmLeft(AppFormatters.number(remKm));

    final String leftMetric = remDays < 0
        ? l10n.garageDaysOver(-remDays)
        : (remDays <= 30
            ? l10n.garageDaysLeft(remDays)
            : l10n.garageDueDate(AppFormatters.dateShort(item.dueDate, lang)));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: barColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: AppIconSize.md, color: barColor),
            ),
            const SizedBox(width: AppSpacing.headingToContent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title.of(lang),
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.elementGap),
                      Text(
                        '$pct%',
                        style: AppTheme.tabular(
                          theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: barColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.microGap),
                      // Explicitly force visual direction: LEFT (<) in Arabic RTL, RIGHT (>) in English LTR
                      Icon(
                        isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                        textDirection: TextDirection.ltr,
                        size: AppIconSize.sm,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.elementGap),
                  AnimatedProgressBar(
                    value: ratio,
                    color: barColor,
                    height: 6,
                  ),
                  const SizedBox(height: AppSpacing.elementGap),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          leftMetric,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.elementGap),
                      Text(
                        rightMetric,
                        style: AppTheme.tabular(
                          theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isOverdue ? AppColors.danger : AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
