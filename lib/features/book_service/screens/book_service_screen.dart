import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/boost_contact_card.dart';
import '../../../core/widgets/brand_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

enum _ServiceCategory {
  all,
  calipers,
  ppfWrap,
  ambientLed,
  screens,
  bodyKits,
  batteriesAccessories,
  other,
}

class _BookingServiceItem {
  const _BookingServiceItem({
    required this.id,
    required this.category,
    required this.title,
    required this.duration,
    this.price,
    this.note,
  });

  final String id;
  final _ServiceCategory category;
  final LocalizedText title;
  final LocalizedText duration;
  /// Null means custom quote on inspection (car-dependent pricing).
  final int? price;
  final LocalizedText? note;
}

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  int _step = 0; // 0: Services, 1: Date/Time, 2: Branch, 3: Confirmed
  _ServiceCategory _selectedCategory = _ServiceCategory.all;
  final Set<String> _selectedServices = {'calipers_3m'};
  bool _otherSelected = false;
  final TextEditingController _otherController = TextEditingController();
  String? _customCarName;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = '01:00 PM';
  int _selectedBranchIndex = 0;
  bool _addedToReminders = false;
  bool _dismissedGuestPrompt = false;

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  static const List<_BookingServiceItem> _services = [
    // 1. 3M Reflective Brake Calipers
    _BookingServiceItem(
      id: 'calipers_3m',
      category: _ServiceCategory.calipers,
      title: LocalizedText(
        ar: 'كاليبرات 3M العاكسة الأمريكية (AMG / Brembo / M / RS)',
        en: '3M American Reflective Calipers (AMG / Brembo / M / RS)',
      ),
      duration: LocalizedText(ar: '45 دقيقة • 6 ألوان عاكسة', en: '45 min • 6 reflective colors'),
      note: LocalizedText(ar: 'بديل آمن للرش ومقاوم للحرارة', en: 'Heat-resistant, zero paint'),
    ),
    _BookingServiceItem(
      id: 'calipers_bundle',
      category: _ServiceCategory.calipers,
      title: LocalizedText(
        ar: 'باقة Boost Friday كاليبرات + غسيل وسيشن تصوير ومعطر',
        en: 'Boost Friday Caliper Bundle + Free Wash & Photoshoot',
      ),
      duration: LocalizedText(ar: '60 دقيقة • 4 عجلات', en: '60 min • Full 4 wheels'),
      note: LocalizedText(ar: 'الأكثر طلباً', en: 'Most popular'),
    ),
    _BookingServiceItem(
      id: 'calipers_logo',
      category: _ServiceCategory.calipers,
      title: LocalizedText(
        ar: 'تنظيف كاليبرات وتخصيص لوجو مخصص حسب السيارة',
        en: 'Caliper Prep & Custom Brand Logo Finish',
      ),
      duration: LocalizedText(ar: '45 دقيقة', en: '45 min'),
    ),

    // 2. Paint Protection & Wrapping
    _BookingServiceItem(
      id: 'ppf_front',
      category: _ServiceCategory.ppfWrap,
      title: LocalizedText(
        ar: 'فيلم حماية XPEL PPF أصلي – باقة أمامية',
        en: 'XPEL Genuine PPF – Front Package',
      ),
      duration: LocalizedText(ar: '3 ساعات • معالجة ذاتية', en: '3 hrs • Self-healing'),
      note: LocalizedText(ar: 'ضد الاصفرار والخدوش', en: 'Anti-yellowing warranty'),
    ),
    _BookingServiceItem(
      id: 'ppf_full',
      category: _ServiceCategory.ppfWrap,
      title: LocalizedText(
        ar: 'فيلم حماية XPEL PPF كامل للسيارة (لامع أو مطفي)',
        en: 'XPEL Full Body PPF (Gloss or Matte)',
      ),
      duration: LocalizedText(ar: 'يوم – يومين عمل', en: '1–2 days'),
    ),
    _BookingServiceItem(
      id: 'wrap_roof',
      category: _ServiceCategory.ppfWrap,
      title: LocalizedText(
        ar: 'رابينج سقف أسود بانوراما لامع',
        en: 'Gloss Black Panoramic Roof Wrap',
      ),
      duration: LocalizedText(ar: '90 دقيقة', en: '90 min'),
    ),
    _BookingServiceItem(
      id: 'wrap_full',
      category: _ServiceCategory.ppfWrap,
      title: LocalizedText(
        ar: 'رابينج تغيير لون كامل للسيارة (فينيل أصلي)',
        en: 'Full Color-Change Vinyl Wrap',
      ),
      duration: LocalizedText(ar: '2–3 أيام عمل', en: '2–3 days'),
    ),
    _BookingServiceItem(
      id: 'tint_3m',
      category: _ServiceCategory.ppfWrap,
      title: LocalizedText(
        ar: 'عازل حراري 3M أصلي وفاميه زجاج',
        en: '3M Thermal Insulation & Window Tint',
      ),
      duration: LocalizedText(ar: '60 دقيقة', en: '60 min'),
    ),

    // 3. Ambient Lighting & LEDs
    _BookingServiceItem(
      id: 'led_130w',
      category: _ServiceCategory.ambientLed,
      title: LocalizedText(
        ar: 'طقم ليدات 130W فائق الإضاءة (ضمان سنة)',
        en: '130W High-Output LED Headlights Kit (1-Yr Warranty)',
      ),
      duration: LocalizedText(ar: '30 دقيقة • فيشة بفيشة', en: '30 min • Plug & play'),
      price: 2550,
    ),
    _BookingServiceItem(
      id: 'ambient_gpne_dynamic',
      category: _ServiceCategory.ambientLed,
      title: LocalizedText(
        ar: 'إضاءة محيطية GPNE Dynamic 64 لون (تطبيق + موسيقى)',
        en: 'GPNE Dynamic 64-Color Ambient Lighting (App + Music Sync)',
      ),
      duration: LocalizedText(ar: '90 دقيقة • بدون تقطيع ضفيرة', en: '90 min • Zero wire cutting'),
    ),
    _BookingServiceItem(
      id: 'ambient_gpne_crystal',
      category: _ServiceCategory.ambientLed,
      title: LocalizedText(
        ar: 'إضاءة GPNE Crystal + فتحات تكييف تيربين مضيئة',
        en: 'GPNE Crystal Ambient + Illuminated Turbine Air Vents',
      ),
      duration: LocalizedText(ar: 'ساعتان', en: '2 hrs'),
    ),
    _BookingServiceItem(
      id: 'custom_headlights',
      category: _ServiceCategory.ambientLed,
      title: LocalizedText(
        ar: 'تعديل فوانيس أمامية وإضاءة نهارية DRL',
        en: 'Custom Headlights & DRL Upgrade',
      ),
      duration: LocalizedText(ar: 'ساعتان', en: '2 hrs'),
    ),

    // 4. Screens & Wireless CarPlay
    _BookingServiceItem(
      id: 'screen_xmax_3000',
      category: _ServiceCategory.screens,
      title: LocalizedText(
        ar: 'شاشة XMAX أندرويد + فريم مخصص للسيارة (Standard)',
        en: 'XMAX Android Screen + Custom Frame (Standard)',
      ),
      duration: LocalizedText(ar: '60 دقيقة • شامل الفريم', en: '60 min • Frame included'),
      price: 3000,
    ),
    _BookingServiceItem(
      id: 'screen_xmax_5000',
      category: _ServiceCategory.screens,
      title: LocalizedText(
        ar: 'شاشة XMAX أندرويد Pro QLED + فريم وكاميرا',
        en: 'XMAX Android Screen Pro QLED + Frame & Camera',
      ),
      duration: LocalizedText(ar: '60 دقيقة • شامل الفريم', en: '60 min • Frame included'),
      price: 5000,
    ),
    _BookingServiceItem(
      id: 'carplay_1350',
      category: _ServiceCategory.screens,
      title: LocalizedText(
        ar: 'بوكس Apple CarPlay / Android Auto لاسلكي',
        en: 'Wireless Apple CarPlay / Android Auto Adapter Box',
      ),
      duration: LocalizedText(ar: '15 دقيقة • تحويل لاسلكي فوري', en: '15 min • Cable-to-wireless'),
      price: 1350,
    ),
    _BookingServiceItem(
      id: 'carplay_1850',
      category: _ServiceCategory.screens,
      title: LocalizedText(
        ar: 'بوكس CarPlay لاسلكي نسخة Screen Mirroring Pro',
        en: 'Wireless CarPlay Box – Screen Mirroring Pro',
      ),
      duration: LocalizedText(ar: '15 دقيقة • يوتيوب ونتفلكس', en: '15 min • Screen mirroring'),
      price: 1850,
    ),
    _BookingServiceItem(
      id: 'screen_sk_winca',
      category: _ServiceCategory.screens,
      title: LocalizedText(
        ar: 'شاشات SK Vision / Winca أو كاميرا 360 درجة',
        en: 'SK Vision / Winca Head Unit or 360° Camera System',
      ),
      duration: LocalizedText(ar: '90 دقيقة', en: '90 min'),
    ),

    // 5. Body Kits & Exterior Styling
    _BookingServiceItem(
      id: 'bodykit_full',
      category: _ServiceCategory.bodyKits,
      title: LocalizedText(
        ar: 'قسم البودي كيت (خصم 30%) – Golf MK5/6/7 ومرسيدس وBMW',
        en: 'Body Kits Dept (30% Off) – Bumpers, Grilles & Conversions',
      ),
      duration: LocalizedText(ar: '2–4 ساعات', en: '2–4 hrs'),
      note: LocalizedText(ar: 'خصم 30% بمناسبة الافتتاح', en: '30% launch discount'),
    ),
    _BookingServiceItem(
      id: 'exhaust_valvetronic',
      category: _ServiceCategory.bodyKits,
      title: LocalizedText(
        ar: 'سيستم شكمان Valve-Tronic ومخارج كاربون فايبر',
        en: 'Valve-Tronic Exhaust System & Carbon Fiber Tips',
      ),
      duration: LocalizedText(ar: 'ساعتان', en: '2 hrs'),
    ),
    _BookingServiceItem(
      id: 'carbon_steering',
      category: _ServiceCategory.bodyKits,
      title: LocalizedText(
        ar: 'طارة كاربون فايبر هاند ميد (Batman Carbon Wheel)',
        en: 'Handmade Carbon-Fiber Batman Steering Wheel',
      ),
      duration: LocalizedText(ar: '60 دقيقة • متوافق مع الإيرباج', en: '60 min • OEM airbag fit'),
    ),
    _BookingServiceItem(
      id: 'spoilers_lips',
      category: _ServiceCategory.bodyKits,
      title: LocalizedText(
        ar: 'سبويلر، دفيوزر، كساحات أمامية، وشبكات رياضية',
        en: 'Sport Spoiler, Front Lip, Diffuser & Grille',
      ),
      duration: LocalizedText(ar: '60 دقيقة', en: '60 min'),
    ),

    // 6. Batteries & Everyday Accessories
    _BookingServiceItem(
      id: 'battery_mutlu',
      category: _ServiceCategory.batteriesAccessories,
      title: LocalizedText(
        ar: 'بطارية Mutlu تركي أصلية (ضمان استبدال 12 شهر)',
        en: 'Mutlu Turkish Battery (12-Month Replacement Warranty)',
      ),
      duration: LocalizedText(ar: '20 دقيقة • تركيب وفحص دينامو', en: '20 min • Free install'),
      price: 2450,
    ),
    _BookingServiceItem(
      id: 'battery_varta',
      category: _ServiceCategory.batteriesAccessories,
      title: LocalizedText(
        ar: 'بطارية Varta Dynamic SLI D43 الألمانية',
        en: 'Varta Dynamic SLI D43 German Battery',
      ),
      duration: LocalizedText(ar: '20 دقيقة • تركيب وفحص دينامو', en: '20 min • Free install'),
      price: 2999,
    ),
    _BookingServiceItem(
      id: 'battery_other',
      category: _ServiceCategory.batteriesAccessories,
      title: LocalizedText(
        ar: 'بطاريات Bosch / GM / ACDelco حسب مقاس العربية',
        en: 'Bosch / GM / ACDelco Batteries (By Car Spec)',
      ),
      duration: LocalizedText(ar: '20 دقيقة', en: '20 min'),
    ),
    _BookingServiceItem(
      id: 'dashcam_accessories',
      category: _ServiceCategory.batteriesAccessories,
      title: LocalizedText(
        ar: 'داش كام أمامي وخلفي، فرش كراسي، وريموت طارة',
        en: 'Dash Cam Install, Seat Covers & Steering Wheel Remote',
      ),
      duration: LocalizedText(ar: '45 دقيقة', en: '45 min'),
    ),
  ];

  static const _slots = ['11:00 AM', '01:00 PM', '03:00 PM', '05:00 PM', '07:00 PM', '09:00 PM'];
  static const _unavailableSlots = {'11:00 AM', '03:00 PM'};

  static const _branches = [
    (
      name: LocalizedText(ar: 'فرع مصر الجديدة – المقريزي', en: 'Heliopolis – Al-Maqrizi Branch'),
      address: LocalizedText(
        ar: '17 شارع المقريزي، موازي للخليفة المأمون، مصر الجديدة • 01101179922',
        en: '17 Al-Maqrizi St., parallel to Khalifa Al-Maamoun, Heliopolis • 01101179922',
      ),
      distance: LocalizedText(ar: 'مصر الجديدة • مفتوح الآن', en: 'Heliopolis • Open now'),
    ),
    (
      name: LocalizedText(ar: 'نقطة مدينة نصر – عباس العقاد', en: 'Nasr City – Abbas El-Akkad Point'),
      address: LocalizedText(
        ar: 'منطقة عباس العقاد، مدينة نصر (تأكد من اللوكيشن على Maps) • 01101189922',
        en: 'Abbas El-Akkad, Nasr City (confirm pin on Maps) • 01101189922',
      ),
      distance: LocalizedText(ar: 'مدينة نصر • مفتوح الآن', en: 'Nasr City • Open now'),
    ),
  ];

  String _categoryLabel(_ServiceCategory cat, bool isAr) {
    return switch (cat) {
      _ServiceCategory.all => isAr ? 'الكل (${_services.length + 1})' : 'All (${_services.length + 1})',
      _ServiceCategory.calipers => isAr ? 'كاليبرات 3M' : '3M Calipers',
      _ServiceCategory.ppfWrap => isAr ? 'حماية ورابينج' : 'PPF & Wrap',
      _ServiceCategory.ambientLed => isAr ? 'إضاءة وليدات' : 'Ambient & LED',
      _ServiceCategory.screens => isAr ? 'شاشات وكاربلاي' : 'Screens & CarPlay',
      _ServiceCategory.bodyKits => isAr ? 'بودي كيت' : 'Body Kits',
      _ServiceCategory.batteriesAccessories => isAr ? 'بطاريات وإكسسوارات' : 'Batteries & More',
      _ServiceCategory.other => isAr ? 'أخرى' : 'Other',
    };
  }

  int get _fixedTotal {
    int sum = 0;
    for (final s in _services) {
      if (_selectedServices.contains(s.id) && s.price != null) {
        sum += s.price!;
      }
    }
    return sum;
  }

  bool get _hasQuoteItems {
    if (_otherSelected) return true;
    for (final s in _services) {
      if (_selectedServices.contains(s.id) && s.price == null) {
        return true;
      }
    }
    return false;
  }

  int get _totalSelectedCount => _selectedServices.length + (_otherSelected ? 1 : 0);

  String _priceSummaryText(String lang) {
    final isAr = lang == 'ar';
    final fixed = _fixedTotal;
    final hasQuote = _hasQuoteItems;
    if (fixed > 0 && hasQuote) {
      return isAr
          ? '${AppFormatters.price(fixed, lang)} + تسعير بالمعاينة'
          : '${AppFormatters.price(fixed, lang)} + Quote';
    }
    if (fixed > 0) {
      return AppFormatters.price(fixed, lang);
    }
    if (hasQuote) {
      return isAr ? 'تسعير عند المعاينة' : 'Quote on inspection';
    }
    return '';
  }

  List<_BookingServiceItem> get _filteredServices {
    if (_selectedCategory == _ServiceCategory.all) return _services;
    if (_selectedCategory == _ServiceCategory.other) return const [];
    return _services.where((s) => s.category == _selectedCategory).toList();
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (_step == 0) {
      if (_totalSelectedCount == 0) {
        AppToast.show(context, l10n.bookSelectAtLeastOne, tone: AppToastTone.warning);
        return;
      }
      if (_otherSelected && _otherController.text.trim().isEmpty) {
        AppToast.show(
          context,
          isAr ? 'اكتب تفاصيل الخدمة المطلوبة في خانة "أخرى"' : 'Please describe your custom service in "Other"',
          tone: AppToastTone.warning,
        );
        return;
      }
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

  Future<void> _openCarPickerSheet(AppState state, bool isAr) async {
    final customController = TextEditingController(text: _customCarName ?? '');
    await showAppBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isAr ? 'اختيار أو تغيير السيارة' : 'Select or Change Car',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              if (state.cars.isNotEmpty) ...[
                Text(
                  isAr ? 'سياراتك في الجراج' : 'Your Garage Cars',
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.elementGap),
                for (final car in state.cars) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.elementGap),
                    child: AppCard(
                      haptic: true,
                      borderColor: _customCarName == null && state.activeCar?.id == car.id
                          ? AppColors.primary
                          : AppColors.border,
                      backgroundColor: _customCarName == null && state.activeCar?.id == car.id
                          ? AppColors.primaryTint
                          : AppColors.surface,
                      onTap: () {
                        state.selectCar(car.id);
                        setState(() => _customCarName = null);
                        Navigator.of(ctx).pop();
                      },
                      child: Row(
                        children: [
                          Icon(
                            _customCarName == null && state.activeCar?.id == car.id
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: _customCarName == null && state.activeCar?.id == car.id
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.headingToContent),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(car.displayName, style: theme.textTheme.titleSmall),
                                Text(car.plate, style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Divider(height: AppSpacing.sectionGap),
              ],
              Text(
                isAr ? 'أو احجز لسيارة أخرى' : 'Or reserve for another car',
                style: theme.textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: AppSpacing.elementGap),
              TextField(
                controller: customController,
                decoration: InputDecoration(
                  hintText: isAr ? 'مثال: Audi A3 2024 أو BMW 320i' : 'e.g. Audi A3 2024 or BMW 320i',
                ),
              ),
              const SizedBox(height: AppSpacing.headingToContent),
              Row(
                children: [
                  Expanded(
                    child: AppPrimaryButton(
                      label: isAr ? 'استخدام هذه السيارة' : 'Use this car',
                      onPressed: () {
                        final text = customController.text.trim();
                        if (text.isEmpty) {
                          AppToast.show(
                            ctx,
                            isAr ? 'اكتب نوع وموديل السيارة' : 'Enter car make & model',
                            tone: AppToastTone.warning,
                          );
                          return;
                        }
                        setState(() => _customCarName = text);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.elementGap),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.push('/garage/add-car');
                },
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: Text(isAr ? 'إضافة سيارة جديدة للجراج' : 'Add new car to Garage'),
              ),
            ],
          );
        },
      ),
    );
    customController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final activeCar = state.activeCar;
    final carLabel = _customCarName ?? activeCar?.displayName ?? 'Boost Performance';
    final priceSummary = _priceSummaryText(lang);

    if (_step == 3) {
      final branch = _branches[_selectedBranchIndex];
      final slotSummary = '${AppFormatters.dateShort(_selectedDate, lang)} • $_selectedSlot';
      final chosenTitles = [
        for (final s in _services)
          if (_selectedServices.contains(s.id)) s.title.of(lang),
        if (_otherSelected && _otherController.text.trim().isNotEmpty)
          '${isAr ? 'أخرى: ' : 'Other: '}${_otherController.text.trim()}',
      ];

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

            // Live Booking Status Tracker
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
                        priceSummary,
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
                  if (chosenTitles.isNotEmpty) ...[
                    const Divider(height: AppSpacing.sectionGap),
                    Text(
                      isAr ? 'الخدمات المحجوزة (${chosenTitles.length})' : 'Reserved Services (${chosenTitles.length})',
                      style: theme.textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: AppSpacing.tinyGap),
                    for (final t in chosenTitles)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_rounded, size: 15, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Expanded(child: Text(t, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.text))),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.cardPadding),
                  Row(
                    children: [
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.garageContactCall,
                          icon: Icons.phone_outlined,
                          onPressed: () => showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: false),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.buttonGap),
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.garageContactWhatsapp,
                          icon: Icons.chat_bubble_outline_rounded,
                          onPressed: () => showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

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
                          ? 'نحفظ سيارتك وفرعك المفضل لتتبع التجهيزات والصيانة تلقائياً.'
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
                        title: isAr ? 'تذكير قبل موعد الزيارة' : 'Get reminded before your visit',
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
    final visibleServices = _filteredServices;
    final showOtherCard =
        _selectedCategory == _ServiceCategory.all || _selectedCategory == _ServiceCategory.other;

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
                // Interactive Car Switcher Strip
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => _openCarPickerSheet(state, isAr),
                  child: Container(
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
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTint,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Center(
                            child: BrandIcon(
                              brand: _customCarName ?? activeCar?.brand ?? '',
                              size: AppIconSize.sm,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.headingToContent),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr ? 'السيارة المحجوز لها' : 'Car for this visit',
                                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                              ),
                              Text(
                                carLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isAr ? 'تغيير' : 'Change',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.swap_horiz_rounded, size: 14, color: AppColors.ink),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.cardPadding),

                if (_step == 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.bookStepServices, style: theme.textTheme.titleLarge),
                      ),
                      if (_totalSelectedCount > 0)
                        StatusChip(
                          label: isAr ? '$_totalSelectedCount محدد' : '$_totalSelectedCount selected',
                          tone: StatusTone.neutral,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.headingToContent),

                  // Full Category Filter Bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in _ServiceCategory.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                            child: ChoiceChip(
                              label: Text(_categoryLabel(cat, isAr)),
                              selected: _selectedCategory == cat,
                              selectedColor: AppColors.inkOf(context),
                              labelStyle: theme.textTheme.labelMedium?.copyWith(
                                color: _selectedCategory == cat ? Colors.white : AppColors.text,
                              ),
                              side: BorderSide(
                                color: _selectedCategory == cat
                                    ? AppColors.inkOf(context)
                                    : AppColors.border,
                              ),
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedCategory = cat);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.cardPadding),

                  // Filtered Services List (mix of fixed EGP prices & "Quote on inspection")
                  for (final service in visibleServices) ...[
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: AnimatedSwitcher(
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
                                  const SizedBox(height: 3),
                                  Text(service.duration.of(lang), style: theme.textTheme.bodySmall),
                                  if (service.note != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      service.note!.of(lang),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.elementGap),
                            if (service.price != null)
                              Text(
                                AppFormatters.price(service.price!, lang),
                                style: AppTheme.tabular(
                                  theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  isAr ? 'حسب المعاينة' : 'Quote',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // "Other / Custom Request" Card
                  if (showOtherCard) ...[
                    const SizedBox(height: AppSpacing.tinyGap),
                    AppCard(
                      haptic: true,
                      borderColor: _otherSelected ? AppColors.primary : AppColors.border,
                      backgroundColor: _otherSelected ? AppColors.primaryTint : AppColors.surface,
                      onTap: () => setState(() => _otherSelected = !_otherSelected),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _otherSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: _otherSelected ? AppColors.primary : AppColors.textMuted,
                              ),
                              const SizedBox(width: AppSpacing.headingToContent),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isAr ? 'أخرى / طلب تعديل مخصص' : 'Other / Custom Request',
                                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isAr
                                          ? 'اكتب أي خدمة أو تعديل غير موجود في القائمة'
                                          : 'Describe any custom mod, accessory, or install',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  isAr ? 'حسب الطلب' : 'Custom',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_otherSelected) ...[
                            const SizedBox(height: AppSpacing.headingToContent),
                            TextField(
                              controller: _otherController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: isAr
                                    ? 'مثال: كروم ديليت + تعديل فوانيس + تركيب كاميرا خلفية...'
                                    : 'e.g. Chrome delete + custom headlights + rear camera...',
                              ),
                            ),
                          ],
                        ],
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
                        selectedColor: AppColors.inkOf(context),
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: selected ? Colors.white : AppColors.text,
                        ),
                        side: BorderSide(
                          color: selected ? AppColors.inkOf(context) : AppColors.border,
                        ),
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

          // Sticky bottom CTA with smart fixed/quote summary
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
                    ? (priceSummary.isNotEmpty
                        ? '${l10n.bookConfirm} · $priceSummary'
                        : l10n.bookConfirm)
                    : (priceSummary.isNotEmpty
                        ? '${l10n.commonNext} · $priceSummary'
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
        ? const ['تم التأكيد', 'تجهيز الباي', 'قيد التجهيز', 'جاهزة']
        : const ['Confirmed', 'Bay Ready', 'In Progress', 'Ready'];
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
