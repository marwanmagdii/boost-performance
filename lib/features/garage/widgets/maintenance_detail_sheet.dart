import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_progress_bar.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class MaintenanceDetailSheet extends StatelessWidget {
  const MaintenanceDetailSheet({
    super.key,
    required this.item,
    required this.car,
  });

  final MaintenanceItem item;
  final CarModel car;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final now = DateTime.now();

    final status = item.status(car.odometerKm, now);
    final ratio = item.effectiveRatio(car.odometerKm, now);
    final remKm = item.remainingKm(car.odometerKm);
    final remDays = item.remainingDays(now);
    final distanceCloser = item.isDistanceCloser(car.odometerKm, now);

    final (statusLabel, tone, barColor) = switch (status) {
      MaintenanceStatus.ok => (l10n.garageStatusOk, StatusTone.success, AppColors.success),
      MaintenanceStatus.dueSoon => (l10n.garageStatusDueSoon, StatusTone.warning, AppColors.warning),
      MaintenanceStatus.overdue => (l10n.garageStatusOverdue, StatusTone.danger, AppColors.danger),
    };

    final primaryMetric = distanceCloser
        ? (remKm < 0
            ? l10n.garageKmOver(AppFormatters.number(-remKm))
            : l10n.garageKmLeft(AppFormatters.number(remKm)))
        : (remDays < 0 ? l10n.garageDaysOver(-remDays) : l10n.garageDaysLeft(remDays));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(item.title.of(lang), style: theme.textTheme.titleLarge),
            ),
            const SizedBox(width: AppSpacing.elementGap),
            StatusChip(label: statusLabel, tone: tone),
          ],
        ),
        const SizedBox(height: AppSpacing.headingToContent),
        AnimatedProgressBar(value: ratio, color: barColor, height: 10),
        const SizedBox(height: AppSpacing.elementGap),
        Text(
          primaryMetric,
          style: AppTheme.tabular(
            theme.textTheme.titleMedium?.copyWith(
              color: status == MaintenanceStatus.overdue ? AppColors.danger : AppColors.text,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.cardPadding),
        _SpecRow(
          label: l10n.garageLastService,
          value:
              '${AppFormatters.dateShort(item.lastServiceDate, lang)} • ${l10n.commonKmValue(AppFormatters.number(item.lastServiceKm))}',
        ),
        const Divider(height: AppSpacing.sectionGap),
        _SpecRow(
          label: l10n.garageInterval,
          value: l10n.garageIntervalSpec(AppFormatters.number(item.intervalKm), item.intervalMonths),
        ),
        const Divider(height: AppSpacing.sectionGap),
        _SpecRow(
          label: l10n.garageDueDate(''),
          value: AppFormatters.dateShort(item.dueDate, lang),
        ),
        const SizedBox(height: AppSpacing.statusToCtaGap),
        AppPrimaryButton(
          label: l10n.garageMarkAsDone,
          icon: Icons.check_circle_outline_rounded,
          onPressed: () {
            final unlockedFree = context.read<AppState>().markMaintenanceDone(item.id);
            Navigator.of(context).pop();
            AppToast.show(
              context,
              unlockedFree
                  ? l10n.garageOilPunchUnlocked
                  : l10n.garageMarkedDoneToast(item.title.of(lang)),
              tone: AppToastTone.success,
            );
          },
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label.trim(), style: theme.textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.elementGap),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTheme.tabular(theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}
