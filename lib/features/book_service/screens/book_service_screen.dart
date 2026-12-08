import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  int _step = 0; // 0: Services, 1: Date/Time, 2: Branch, 3: Confirmed
  final Set<String> _selectedServices = {'calipers'};
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = '01:00 PM';
  int _selectedBranchIndex = 0;
  bool _addedToReminders = false;
  bool _dismissedGuestPrompt = false;

  static const _services = [
    (
      id: 'calipers',
      title: LocalizedText(ar: 'كاليبرات 3M العاكسة (AMG / Brembo / M / RS)', en: '3M Reflective Brake Calipers (AMG / Brembo / M / RS)'),
      duration: LocalizedText(ar: '45 دقيقة', en: '45 min'),
      price: 1200,
    ),
    (
      id: 'ppf',
      title: LocalizedText(ar: 'أفلام حماية XPEL PPF ورابينج كامل أو سقف أسود', en: 'XPEL PPF Protection & Vinyl / Black Roof Wrap'),
      duration: LocalizedText(ar: '3 ساعات', en: '3 hrs'),
      price: 8500,
    ),
    (
      id: 'ambient',
      title: LocalizedText(ar: 'إضاءة محيطية GPNE Dynamic 64 لون + فتحات تيربين', en: 'GPNE 64-Color Ambient Lighting + Turbine Vents'),
      duration: LocalizedText(ar: '90 دقيقة', en: '90 min'),
      price: 4200,
    ),
    (
      id: 'screens',
      title: LocalizedText(ar: 'تركيب شاشة XMAX Android أو بوكس CarPlay لاسلكي', en: 'XMAX Android Screen or Wireless CarPlay Install'),
      duration: LocalizedText(ar: '60 دقيقة', en: '60 min'),
      price: 3000,
    ),
    (
      id: 'bodykit',
      title: LocalizedText(ar: 'قسم البودي كيت (خصم 30%) + شكمانات Valve-Tronic', en: 'Body Kits (30% Off) & Valve-Tronic Carbon Exhaust'),
      duration: LocalizedText(ar: 'ساعتان', en: '2 hrs'),
      price: 6500,
    ),
    (
      id: 'led',
      title: LocalizedText(ar: 'تركيب ليدات 130W (ضمان سنة) أو بطارية Mutlu / Varta', en: '130W LED Headlights (1-Yr Warranty) or Mutlu / Varta Battery'),
      duration: LocalizedText(ar: '30 دقيقة', en: '30 min'),
      price: 2550,
    ),
  ];

  static const _slots = ['11:00 AM', '01:00 PM', '03:00 PM', '05:00 PM', '07:00 PM', '09:00 PM'];
  static const _unavailableSlots = {'11:00 AM', '03:00 PM'};

  static const _branches = [
    (
      name: LocalizedText(ar: 'فرع مصر الجديدة – المقريزي', en: 'Heliopolis – Al-Maqrizi Branch'),
      address: LocalizedText(ar: '17 شارع المقريزي، موازي للخليفة المأمون، مصر الجديدة • 01101179922', en: '17 Al-Maqrizi St., parallel to Khalifa Al-Maamoun, Heliopolis • 01101179922'),
      distance: LocalizedText(ar: 'مصر الجديدة • مفتوح الآن', en: 'Heliopolis • Open now'),
    ),
    (
      name: LocalizedText(ar: 'نقطة مدينة نصر – عباس العقاد', en: 'Nasr City – Abbas El-Akkad Point'),
      address: LocalizedText(ar: 'منطقة عباس العقاد، مدينة نصر (تأكد من اللوكيشن على Maps) • 01101189922', en: 'Abbas El-Akkad, Nasr City (confirm pin on Maps) • 01101189922'),
      distance: LocalizedText(ar: 'مدينة نصر • مفتوح الآن', en: 'Nasr City • Open now'),
    ),
  ];

  int get _estimatedTotal {
    int sum = 0;
    for (final s in _services) {
      if (_selectedServices.contains(s.id)) sum += s.price;
    }
    return sum;
  }

  String _nextAvailableAfter(String unavailableSlot) {
    final idx = _slots.indexOf(unavailableSlot);
    for (int i = idx + 1; i < _slots.length; i++) {
      if (!_unavailableSlots.contains(_slots[i])) return _slots[i];
    }
    return _slots.firstWhere((s) => !_unavailableSlots.contains(s));
  }

  void _next() {
    final l10n = AppLocalizations.of(context);
    if (_step == 0 && _selectedServices.isEmpty) {
      AppToast.show(context, l10n.bookSelectAtLeastOne, tone: AppToastTone.warning);
      return;
    }
    if (_step == 2) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    setState(() => _step++);
  }

  void _back() {
    if (_step == 0 || _step == 3) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final activeCar = state.activeCar;
    final carLabel = activeCar?.displayName ?? 'Boost Performance';

    if (_step == 3) {
      final branch = _branches[_selectedBranchIndex];
      final slotSummary = '${AppFormatters.dateShort(_selectedDate, lang)} • $_selectedSlot';

      return Scaffold(
        appBar: AppTopBar(
          variant: AppTopBarVariant.flow,
          title: l10n.bookTitle,
          stepText: l10n.commonStepOf(3, 3),
          progress: 1.0,
          useCloseIcon: true,
          backSemanticLabel: l10n.commonClose,
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
          children: [
            const SizedBox(height: AppSpacing.elementGap),
            const Center(child: AnimatedCheckmark()),
            const SizedBox(height: AppSpacing.cardPadding),
            Text(
              l10n.bookConfirmedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.elementGap),
            Text(
              l10n.bookConfirmedSubtitle(carLabel, branch.name.of(lang)),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Live Booking Status Tracker (instant confirmation with next steps)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isAr ? 'حالة الحجز المباشرة' : 'Live Booking Tracker',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      StatusChip(
                        label: isAr ? 'مؤكد' : 'Confirmed',
                        tone: StatusTone.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardPadding),
                  _BookingTrackerSteps(isAr: isAr),
                  const Divider(height: AppSpacing.sectionGap),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: AppIconSize.sm, color: AppColors.textMuted),
                      const SizedBox(width: AppSpacing.elementGap),
                      Expanded(
                        child: Text(slotSummary, style: AppTheme.tabular(theme.textTheme.titleSmall)),
                      ),
                      Text(
                        AppFormatters.price(_estimatedTotal, lang),
                        style: AppTheme.tabular(
                          theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.tinyGap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined, size: AppIconSize.sm, color: AppColors.textMuted),
                      const SizedBox(width: AppSpacing.elementGap),
                      Expanded(child: Text(branch.address.of(lang), style: theme.textTheme.bodySmall)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardPadding),
                  // Direct Call & Message actions
                  Row(
                    children: [
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.garageContactCall,
                          icon: Icons.phone_outlined,
                          onPressed: () => AppToast.show(context, l10n.garageContactCallToast),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.buttonGap),
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.garageContactWhatsapp,
                          icon: Icons.chat_bubble_outline_rounded,
                          onPressed: () => AppToast.show(context, l10n.garageContactWhatsappToast),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Value-before-login guest prompt with clear "Later" option
            if (!state.profileCompleted && !_dismissedGuestPrompt) ...[
              const SizedBox(height: AppSpacing.cardPadding),
              AppCard(
                backgroundColor: AppColors.surfaceSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'احفظ بياناتك للحجز الأسرع' : 'Save details for 1-tap booking next time',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.microGap),
                    Text(
                      isAr
                          ? 'نحفظ سيارتك وفرعك المفضل لتتبع الصيانة تلقائياً.'
                          : 'Keep your car and preferred branch synced for automatic reminders.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.headingToContent),
                    Row(
                      children: [
                        Expanded(
                          child: AppSecondaryButton(
                            label: isAr ? 'حفظ البيانات' : 'Save details',
                            onPressed: () {
                              state.markProfileCompleted();
                              AppToast.show(
                                context,
                                isAr ? 'تم حفظ بياناتك بنجاح' : 'Details saved',
                                tone: AppToastTone.success,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.buttonGap),
                        TextButton(
                          onPressed: () => setState(() => _dismissedGuestPrompt = true),
                          child: Text(isAr ? 'لاحقاً' : 'Later'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.sectionGap),
            AppPrimaryButton(
              label: _addedToReminders ? l10n.bookAddedToReminders : l10n.bookAddToReminders,
              icon: _addedToReminders ? Icons.check_rounded : Icons.notifications_active_outlined,
              onPressed: _addedToReminders
                  ? null
                  : () async {
                      final allowed = await showPermissionPrimerSheet(
                        context: context,
                        icon: Icons.notifications_active_outlined,
                        title: isAr ? 'تذكير قبل موعد الصيانة' : 'Get reminded before your visit',
                        rationale: isAr
                            ? 'سنرسل لك إشعاراً واحداً قبل موعدك بساعة مع موقع الفرع، بدون رسائل مزعجة.'
                            : 'We send one helpful reminder an hour before your appointment with directions — never spam.',
                        allowLabel: isAr ? 'تفعيل التذكير' : 'Enable reminder',
                        laterLabel: isAr ? 'لاحقاً' : 'Later',
                      );
                      if (!allowed || !context.mounted) return;
                      state.addBookingReminder(
                        carName: carLabel,
                        branchAr: branch.name.ar,
                        branchEn: branch.name.en,
                        slotText: slotSummary,
                      );
                      setState(() => _addedToReminders = true);
                      AppToast.show(context, l10n.bookAddedToReminders, tone: AppToastTone.success);
                    },
            ),
            const SizedBox(height: AppSpacing.buttonGap),
            AppSecondaryButton(
              label: l10n.bookBackToGarage,
              onPressed: () => context.go('/garage'),
            ),
            const SizedBox(height: AppSpacing.elementGap),
            Center(
              child: TextButton(
                onPressed: () {
                  AppToast.show(context, l10n.bookCancelledToast, tone: AppToastTone.warning);
                  context.pop();
                },
                child: Text(l10n.bookCancelBooking, style: const TextStyle(color: AppColors.danger)),
              ),
            ),
          ],
        ),
      );
    }

    final stepTitles = [l10n.bookStepServices, l10n.bookStepDateTime, l10n.bookStepBranch];
    final nextDays = List.generate(7, (i) => DateTime.now().add(Duration(days: i + 1)));

    return Scaffold(
      appBar: AppTopBar(
        variant: AppTopBarVariant.flow,
        title: l10n.bookTitle,
        stepText: '${l10n.commonStepOf(_step + 1, 3)} · ${stepTitles[_step]}',
        progress: (_step + 1) / 3,
        useCloseIcon: _step == 0,
        onBack: _back,
        backSemanticLabel: _step == 0 ? l10n.commonClose : l10n.commonBack,
      ),
      body: Column(
        children: [
          // Tappable previous-steps progress bar
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.outerPadding,
              AppSpacing.headingToContent,
              AppSpacing.outerPadding,
              AppSpacing.elementGap,
            ),
            child: Row(
              children: List.generate(3, (index) {
                final finished = index < _step;
                final active = index == _step;
                return Expanded(
                  child: InkWell(
                    onTap: finished
                        ? () {
                            HapticFeedback.selectionClick();
                            setState(() => _step = index);
                          }
                        : null,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tinyGap, horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            finished
                                ? Icons.check_circle_rounded
                                : (active ? Icons.radio_button_checked_rounded : Icons.circle_outlined),
                            size: AppIconSize.xs + 2,
                            color: finished
                                ? AppColors.success
                                : (active ? AppColors.primary : AppColors.textMuted),
                          ),
                          const SizedBox(width: AppSpacing.microGap),
                          Flexible(
                            child: Text(
                              stepTitles[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: active || finished ? AppColors.text : AppColors.textMuted,
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.outerPadding,
                AppSpacing.elementGap,
                AppSpacing.outerPadding,
                AppSpacing.sectionGap,
              ),
              children: [
                // Active car context strip
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.headingToContent,
                    vertical: AppSpacing.listRowVertical,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_car_rounded, size: AppIconSize.sm, color: AppColors.ink),
                      const SizedBox(width: AppSpacing.elementGap),
                      Expanded(
                        child: Text(l10n.bookForCar(carLabel), style: theme.textTheme.labelMedium),
                      ),
                      Text(
                        l10n.shopVatIncluded,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                if (_step == 0) ...[
                  Text(l10n.bookStepServices, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.headingToContent),
                  for (final service in _services) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.elementGap),
                      child: AppCard(
                        haptic: true,
                        borderColor:
                            _selectedServices.contains(service.id) ? AppColors.primary : AppColors.border,
                        backgroundColor:
                            _selectedServices.contains(service.id) ? AppColors.primaryTint : AppColors.surface,
                        onTap: () {
                          setState(() {
                            if (_selectedServices.contains(service.id)) {
                              _selectedServices.remove(service.id);
                            } else {
                              _selectedServices.add(service.id);
                            }
                          });
                        },
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : AppDurations.small,
                              child: Icon(
                                _selectedServices.contains(service.id)
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                key: ValueKey(_selectedServices.contains(service.id)),
                                color: _selectedServices.contains(service.id)
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.title.of(lang),
                                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(service.duration.of(lang), style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.elementGap),
                            Text(
                              AppFormatters.price(service.price, lang),
                              style: AppTheme.tabular(theme.textTheme.titleSmall),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ] else if (_step == 1) ...[
                  Text(l10n.bookStepDateTime, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.headingToContent),
                  Wrap(
                    spacing: AppSpacing.elementGap,
                    runSpacing: AppSpacing.elementGap,
                    children: nextDays.map((day) {
                      final selected = _selectedDate.day == day.day && _selectedDate.month == day.month;
                      return ChoiceChip(
                        label: Text(AppFormatters.dateShort(day, lang)),
                        selected: selected,
                        selectedColor: AppColors.ink,
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: selected ? Colors.white : AppColors.text,
                        ),
                        side: BorderSide(color: selected ? AppColors.ink : AppColors.border),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedDate = day);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  Wrap(
                    spacing: AppSpacing.elementGap,
                    runSpacing: AppSpacing.elementGap,
                    children: _slots.map((slot) {
                      final unavailable = _unavailableSlots.contains(slot);
                      final selected = _selectedSlot == slot && !unavailable;
                      return PressableScale(
                        onTap: () {
                          if (unavailable) {
                            final nextSlot = _nextAvailableAfter(slot);
                            AppToast.show(
                              context,
                              isAr
                                  ? 'هذا الموعد محجوز — أقرب موعد متاح $nextSlot'
                                  : 'Slot full — next available is $nextSlot',
                              actionLabel: isAr ? 'اختيار $nextSlot' : 'Pick $nextSlot',
                              onAction: () => setState(() => _selectedSlot = nextSlot),
                            );
                            return;
                          }
                          HapticFeedback.selectionClick();
                          setState(() => _selectedSlot = slot);
                        },
                        child: AnimatedContainer(
                          duration: AppDurations.small,
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.cardPadding,
                            vertical: AppSpacing.elementGap,
                          ),
                          decoration: BoxDecoration(
                            color: unavailable
                                ? AppColors.surfaceSubtle
                                : (selected ? AppColors.primaryTint : AppColors.surface),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: unavailable
                                  ? AppColors.border
                                  : (selected ? AppColors.primary : AppColors.border),
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            slot,
                            style: AppTheme.tabular(
                              theme.textTheme.labelMedium?.copyWith(
                                color: unavailable
                                    ? AppColors.textMuted
                                    : (selected ? AppColors.primaryDark : AppColors.text),
                                decoration: unavailable ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ] else if (_step == 2) ...[
                  Text(l10n.bookStepBranch, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.headingToContent),
                  for (int i = 0; i < _branches.length; i++) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
                      child: AppCard(
                        haptic: true,
                        borderColor: _selectedBranchIndex == i ? AppColors.primary : AppColors.border,
                        backgroundColor: _selectedBranchIndex == i ? AppColors.primaryTint : AppColors.surface,
                        onTap: () => setState(() => _selectedBranchIndex = i),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _selectedBranchIndex == i
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: _selectedBranchIndex == i ? AppColors.primary : AppColors.textMuted,
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_branches[i].name.of(lang), style: theme.textTheme.titleMedium),
                                  const SizedBox(height: AppSpacing.microGap),
                                  Text(_branches[i].address.of(lang), style: theme.textTheme.bodySmall),
                                  const SizedBox(height: AppSpacing.tinyGap),
                                  Text(
                                    _branches[i].distance.of(lang),
                                    style: theme.textTheme.labelSmall?.copyWith(color: AppColors.success),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),

          // Sticky bottom CTA with upfront total price
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: AppPrimaryButton(
                label: _step == 2
                    ? '${l10n.bookConfirm} · ${AppFormatters.price(_estimatedTotal, lang)}'
                    : (_estimatedTotal > 0
                        ? '${l10n.commonNext} · ${AppFormatters.price(_estimatedTotal, lang)}'
                        : l10n.commonNext),
                onPressed: _next,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingTrackerSteps extends StatelessWidget {
  const _BookingTrackerSteps({required this.isAr});

  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final labels = isAr
        ? const ['تم التأكيد', 'تجهيز الباي', 'قيد الصيانة', 'جاهزة']
        : const ['Confirmed', 'Bay Ready', 'In Service', 'Ready'];
    final theme = Theme.of(context);

    return Row(
      children: List.generate(labels.length, (i) {
        final active = i == 0;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (i > 0)
                    Expanded(child: Container(height: 2, color: AppColors.border))
                  else
                    const Expanded(child: SizedBox.shrink()),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? AppColors.success : AppColors.surfaceSubtle,
                      border: Border.all(color: active ? AppColors.success : AppColors.border),
                    ),
                    child: Icon(
                      active ? Icons.check_rounded : Icons.circle,
                      size: active ? 14 : 6,
                      color: active ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                  if (i < labels.length - 1)
                    Expanded(child: Container(height: 2, color: AppColors.border))
                  else
                    const Expanded(child: SizedBox.shrink()),
                ],
              ),
              const SizedBox(height: AppSpacing.tinyGap),
              Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: active ? AppColors.text : AppColors.textMuted,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
