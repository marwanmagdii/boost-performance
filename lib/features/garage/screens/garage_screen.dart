import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';
import '../widgets/maintenance_detail_sheet.dart';
import '../widgets/odometer_sheet.dart';
import '../widgets/upcoming_maintenance_card.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  void _openAddCar(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context);
    if (state.cars.length >= 5) {
      AppToast.show(context, l10n.garageMaxCarsReached, tone: AppToastTone.warning);
      return;
    }
    context.push('/garage/car/new');
  }

  void _showCustomItemSheet(BuildContext context, CarModel car) {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final kmCtrl = TextEditingController(text: '10000');
    final monthsCtrl = TextEditingController(text: '6');
    final formKey = GlobalKey<FormState>();

    showAppBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.garageCustomItemTitle, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.cardPadding),
              AppInput(
                controller: nameCtrl,
                label: l10n.garageCustomItemName,
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              Row(
                children: [
                  Expanded(
                    child: AppInput(
                      controller: kmCtrl,
                      label: l10n.garageCustomItemIntervalKm,
                      keyboardType: TextInputType.number,
                      validator: (v) => (AppFormatters.parseInt(v ?? '') ?? 0) <= 0 ? l10n.commonRequired : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.headingToContent),
                  Expanded(
                    child: AppInput(
                      controller: monthsCtrl,
                      label: l10n.garageCustomItemIntervalMonths,
                      keyboardType: TextInputType.number,
                      validator: (v) => (AppFormatters.parseInt(v ?? '') ?? 0) <= 0 ? l10n.commonRequired : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              AppPrimaryButton(
                label: l10n.commonSave,
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  context.read<AppState>().addCustomMaintenanceItem(
                        carId: car.id,
                        name: nameCtrl.text,
                        intervalKm: AppFormatters.parseInt(kmCtrl.text) ?? 10000,
                        intervalMonths: AppFormatters.parseInt(monthsCtrl.text) ?? 6,
                      );
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final activeCar = state.activeCar;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        title: l10n.garageTitle,
        isScrolled: isScrolled,
        actions: [
          if (activeCar != null)
            AppTopBarAction(
              icon: Icons.history_rounded,
              semanticLabel: l10n.garageAddPastService,
              onTap: () => context.push('/garage/past-service/${activeCar.id}'),
            ),
        ],
      ),
      body: activeCar == null
          ? EmptyStateView(
              icon: Icons.directions_car_outlined,
              message: l10n.garageEmptyTitle,
              actionLabel: l10n.garageEmptyAction,
              onAction: () => _openAddCar(context, state),
            )
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.outerPadding,
                AppSpacing.cardPadding,
                AppSpacing.outerPadding,
                AppSpacing.sectionGap,
              ),
              children: [
                // Horizontal Car Switcher Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final car in state.cars) ...[
                        _CarTabChip(
                          label: '${car.brand} ${car.model}',
                          selected: car.id == activeCar.id,
                          onTap: () => state.selectCar(car.id),
                        ),
                        const SizedBox(width: AppSpacing.elementGap),
                      ],
                      if (state.cars.length < 5)
                        _AddCarChip(
                          label: '+ ${l10n.garageAddCar}',
                          onTap: () => _openAddCar(context, state),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.cardPadding),

                // Active Car Overview Card (flat inline odometer row — no card-inside-card)
                AppCard(
                  elevated: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(
                              Icons.directions_car_rounded,
                              color: AppColors.ink,
                              size: AppIconSize.lg,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.headingToContent),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(activeCar.displayName, style: theme.textTheme.titleMedium),
                                const SizedBox(height: AppSpacing.microGap),
                                Text(
                                  '${activeCar.plate} • ${activeCar.color.of(lang)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: l10n.commonMore,
                            icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
                            onSelected: (value) {
                              if (value == 'edit') {
                                context.push('/garage/car/${activeCar.id}');
                              } else if (value == 'delete') {
                                final undo = state.deleteCar(activeCar.id);
                                AppToast.show(
                                  context,
                                  l10n.commonDeletedUndo(activeCar.displayName),
                                  actionLabel: l10n.commonUndo,
                                  onAction: undo,
                                );
                              }
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(l10n.garageDeleteCar, style: const TextStyle(color: AppColors.danger)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.sectionGap),
                      Row(
                        children: [
                          const Icon(Icons.speed_rounded, size: AppIconSize.md, color: AppColors.textMuted),
                          const SizedBox(width: AppSpacing.elementGap),
                          Expanded(
                            child: Text(l10n.garageOdometer, style: theme.textTheme.bodyMedium),
                          ),
                          AnimatedCountText(
                            value: activeCar.odometerKm,
                            formatter: (v) => l10n.commonKmValue(AppFormatters.number(v)),
                            style: AppTheme.tabular(theme.textTheme.titleMedium),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      // Sole primary CTA on Garage (Von Restorff)
                      AppPrimaryButton(
                        label: l10n.garageUpdateOdometer,
                        icon: Icons.edit_road_rounded,
                        onPressed: () {
                          showAppBottomSheet<bool>(
                            context: context,
                            builder: (_) => OdometerUpdateSheet(car: activeCar),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.buttonGap),
                      AppSecondaryButton(
                        label: l10n.garageBookService,
                        icon: Icons.calendar_month_rounded,
                        onPressed: () => context.push('/book-service'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sectionGap),

                // Upcoming Maintenance
                UpcomingMaintenanceCard(
                  car: activeCar,
                  items: state.maintenanceForCar(activeCar.id),
                  onAddTap: () => _showCustomItemSheet(context, activeCar),
                  onItemTap: (item) {
                    showAppBottomSheet<void>(
                      context: context,
                      builder: (_) => MaintenanceDetailSheet(item: item, car: activeCar),
                    );
                  },
                ),

                const SizedBox(height: AppSpacing.cardPadding),
                AppSecondaryButton(
                  label: l10n.garageAddPastService,
                  icon: Icons.post_add_rounded,
                  onPressed: () => context.push('/garage/past-service/${activeCar.id}'),
                ),

                const SizedBox(height: AppSpacing.sectionGap),

                // Service Center Contact Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.garageContactTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.headingToContent),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on_outlined, size: AppIconSize.sm, color: AppColors.textMuted),
                          const SizedBox(width: AppSpacing.elementGap),
                          Expanded(child: Text(l10n.garageContactAddress, style: theme.textTheme.bodyMedium)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.tinyGap),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.access_time_rounded, size: AppIconSize.sm, color: AppColors.textMuted),
                          const SizedBox(width: AppSpacing.elementGap),
                          Expanded(child: Text(l10n.garageContactHours, style: theme.textTheme.bodySmall)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.cardPadding),
                      Row(
                        children: [
                          Expanded(
                            child: AppSecondaryButton(
                              label: l10n.garageContactWhatsapp,
                              icon: Icons.chat_bubble_outline_rounded,
                              onPressed: () => AppToast.show(context, l10n.garageContactWhatsappToast),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.buttonGap),
                          Expanded(
                            child: AppSecondaryButton(
                              label: l10n.garageContactCall,
                              icon: Icons.phone_outlined,
                              onPressed: () => AppToast.show(context, l10n.garageContactCallToast),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _CarTabChip extends StatelessWidget {
  const _CarTabChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : AppDurations.small,
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.listRowVertical,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: selected ? AppColors.ink : AppColors.border),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.text,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCarChip extends StatelessWidget {
  const _AddCarChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.listRowVertical,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
