import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/brand_icon.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class _CarColorPreset {
  const _CarColorPreset({
    required this.ar,
    required this.en,
    required this.swatch,
  });

  final String ar;
  final String en;
  final Color swatch;
}

class CarFormScreen extends StatefulWidget {
  const CarFormScreen({super.key, this.carId});

  final String? carId;

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  static const String _otherKey = '__OTHER__';

  static const Map<String, List<String>> _brandModels = {
    'Volkswagen': ['Golf MK7', 'Golf MK8', 'Golf MK6', 'Passat', 'Tiguan', 'Jetta', 'Polo', 'T-Roc'],
    'Mercedes-Benz': ['C180 AMG', 'C200', 'E200', 'CLA 180', 'GLA 200', 'GLC 200', 'A200'],
    'BMW': ['320i', '330i', '520i', '118i', 'X1', 'X3', 'X5'],
    'Audi': ['A3', 'A4', 'A5', 'Q3', 'Q5', 'Q7'],
    'Skoda': ['Octavia A8', 'Octavia A7', 'Superb', 'Kodiaq', 'Kamiq', 'Scala'],
    'Peugeot': ['3008', '5008', '508', '2008', '301'],
    'Hyundai': ['Elantra CN7', 'Elantra MD', 'Tucson', 'Accent RB', 'i10', 'Creta'],
    'Kia': ['Sportage', 'Cerato', 'K5', 'Sorento', 'Picanto', 'Xceed'],
    'Toyota': ['Corolla', 'C-HR', 'RAV4', 'Camry', 'Yaris', 'Fortuner'],
    'Honda': ['Civic', 'CR-V', 'Accord', 'HR-V'],
    'MG': ['MG5', 'MG6', 'ZS', 'HS', 'RX5'],
    'Nissan': ['Sunny', 'Qashqai', 'Juke', 'Sentra', 'X-Trail'],
    'Renault': ['Megane', 'Duster', 'Logan', 'Captur', 'Austral'],
    'Opel': ['Astra', 'Corsa', 'Crossland', 'Grandland', 'Insignia'],
    'Seat': ['Leon', 'Ibiza', 'Ateca', 'Arona', 'Tarraco'],
    'Chevrolet': ['Optra', 'Cruze', 'Captiva', 'Malibu'],
    'Ford': ['Focus', 'Kuga', 'Fiesta', 'EcoSport'],
    'Mitsubishi': ['Lancer', 'Eclipse Cross', 'Xpander', 'Outlander'],
    'Suzuki': ['Swift', 'Vitara', 'Dzire', 'Ciaz'],
    'Jeep': ['Renegade', 'Compass', 'Grand Cherokee', 'Wrangler'],
  };

  static const List<_CarColorPreset> _colors = [
    _CarColorPreset(ar: 'أبيض لؤلؤي', en: 'Pearl White', swatch: Color(0xFFF8FAFC)),
    _CarColorPreset(ar: 'أسود ميتاليك', en: 'Obsidian Black', swatch: Color(0xFF0F172A)),
    _CarColorPreset(ar: 'رمادي ميتاليك', en: 'Selenite Gray', swatch: Color(0xFF475569)),
    _CarColorPreset(ar: 'فضي ميتاليك', en: 'Metallic Silver', swatch: Color(0xFFCBD5E1)),
    _CarColorPreset(ar: 'أزرق كحلي', en: 'Cobalt Blue', swatch: Color(0xFF1466B8)),
    _CarColorPreset(ar: 'أحمر رياضي', en: 'Racing Red', swatch: Color(0xFFD81E18)),
    _CarColorPreset(ar: 'شامبين ذهبي', en: 'Champagne Gold', swatch: Color(0xFFC2A36B)),
  ];

  final _formKey = GlobalKey<FormState>();
  final _customBrandCtrl = TextEditingController();
  final _customModelCtrl = TextEditingController();
  final _plateLettersCtrl = TextEditingController(text: 'س ج ط');
  final _plateDigitsCtrl = TextEditingController(text: '2594');
  final _odoCtrl = TextEditingController(text: '45000');

  String _selectedBrand = 'Volkswagen';
  String _selectedModel = 'Golf MK7';
  int _selectedYear = 2023;
  _CarColorPreset _selectedColor = _colors.first;
  int _shakeTrigger = 0;
  CarModel? _editing;

  @override
  void initState() {
    super.initState();
    if (widget.carId != null) {
      final car = context.read<AppState>().cars.where((c) => c.id == widget.carId).firstOrNull;
      if (car != null) {
        _editing = car;
        if (_brandModels.containsKey(car.brand)) {
          _selectedBrand = car.brand;
          final models = _brandModels[car.brand]!;
          if (models.contains(car.model)) {
            _selectedModel = car.model;
          } else {
            _selectedModel = _otherKey;
            _customModelCtrl.text = car.model;
          }
        } else {
          _selectedBrand = _otherKey;
          _customBrandCtrl.text = car.brand;
          _selectedModel = _otherKey;
          _customModelCtrl.text = car.model;
        }
        _selectedYear = car.year;
        _selectedColor = _colors.firstWhere(
          (c) => c.en.toLowerCase() == car.color.en.toLowerCase() || c.ar == car.color.ar,
          orElse: () => _colors.first,
        );
        final raw = car.plate.trim();
        final parts = raw.split(RegExp(r'\s+'));
        final digitTokens = parts.where((p) => RegExp(r'^[\d٠-٩]+$').hasMatch(p)).toList();
        final letterTokens = parts.where((p) => !RegExp(r'^[\d٠-٩]+$').hasMatch(p)).toList();
        _plateLettersCtrl.text = letterTokens.isNotEmpty ? letterTokens.join(' ') : 'س ج ط';
        _plateDigitsCtrl.text = digitTokens.isNotEmpty ? digitTokens.join() : '2594';
        _odoCtrl.text = '${car.odometerKm}';
      }
    }
  }

  @override
  void dispose() {
    _customBrandCtrl.dispose();
    _customModelCtrl.dispose();
    _plateLettersCtrl.dispose();
    _plateDigitsCtrl.dispose();
    _odoCtrl.dispose();
    super.dispose();
  }

  String get _effectiveBrand =>
      _selectedBrand == _otherKey ? _customBrandCtrl.text.trim() : _selectedBrand;

  String get _effectiveModel =>
      _selectedModel == _otherKey ? _customModelCtrl.text.trim() : _selectedModel;

  String get _combinedPlate {
    final letters = _plateLettersCtrl.text.trim();
    final digits = _plateDigitsCtrl.text.trim();
    return '$letters $digits'.trim();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeTrigger++);
      return;
    }
    final odo = AppFormatters.parseInt(_odoCtrl.text) ?? 0;
    final state = context.read<AppState>();
    final color = LocalizedText(ar: _selectedColor.ar, en: _selectedColor.en);

    if (_editing != null) {
      state.updateCar(
        _editing!.copyWith(
          brand: _effectiveBrand,
          model: _effectiveModel,
          year: _selectedYear,
          plate: _combinedPlate,
          color: color,
          odometerKm: odo,
        ),
      );
    } else {
      state.addCar(
        brand: _effectiveBrand,
        model: _effectiveModel,
        year: _selectedYear,
        plate: _combinedPlate,
        color: color,
        odometerKm: odo,
      );
    }
    HapticFeedback.lightImpact();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final isEdit = _editing != null;

    final availableModels = _brandModels[_selectedBrand] ?? const <String>[];
    final years = List.generate(27, (i) => 2026 - i);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppTopBar(
        variant: AppTopBarVariant.flow,
        title: isEdit ? l10n.garageEditCarTitle : l10n.garageAddCarTitle,
        stepText: l10n.commonStepOf(1, 1),
        progress: 1.0,
        useCloseIcon: true,
        backSemanticLabel: l10n.commonClose,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                children: [
                  ShakeWidget(
                    shakeTrigger: _shakeTrigger,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 2. Brand Dropdown with Simple Icons Logos
                        DropdownButtonFormField<String>(
                          value: _selectedBrand,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.garageCarBrand,
                          ),
                          items: [
                            for (final brand in _brandModels.keys)
                              DropdownMenuItem(
                                value: brand,
                                child: Row(
                                  children: [
                                    BrandIcon(brand: brand, size: 20, color: AppColors.ink),
                                    const SizedBox(width: 10),
                                    Text(brand, style: theme.textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                            DropdownMenuItem(
                              value: _otherKey,
                              child: Row(
                                children: [
                                  const Icon(Icons.add_circle_outline_rounded, size: 20, color: AppColors.primary),
                                  const SizedBox(width: 10),
                                  Text(
                                    isAr ? 'ماركة أخرى...' : 'Other brand...',
                                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              _selectedBrand = val;
                              final models = _brandModels[val];
                              _selectedModel = (models != null && models.isNotEmpty) ? models.first : _otherKey;
                            });
                          },
                        ),

                        if (_selectedBrand == _otherKey) ...[
                          const SizedBox(height: AppSpacing.headingToContent),
                          AppInput(
                            controller: _customBrandCtrl,
                            label: isAr ? 'اسم الماركة' : 'Custom Brand Name',
                            hint: 'Porsche, Land Rover...',
                            validator: (v) => (_selectedBrand == _otherKey && (v == null || v.trim().isEmpty))
                                ? l10n.commonRequired
                                : null,
                          ),
                        ],

                        const SizedBox(height: AppSpacing.cardPadding),

                        // 3. Model & Year Row (Dropdowns — zero manual typing needed)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<String>(
                                value: availableModels.contains(_selectedModel) || _selectedModel == _otherKey
                                    ? _selectedModel
                                    : _otherKey,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.garageCarModel,
                                ),
                                items: [
                                  for (final m in availableModels)
                                    DropdownMenuItem(
                                      value: m,
                                      child: Text(m, overflow: TextOverflow.ellipsis),
                                    ),
                                  DropdownMenuItem(
                                    value: _otherKey,
                                    child: Text(isAr ? 'موديل آخر...' : 'Other model...'),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val == null) return;
                                  setState(() => _selectedModel = val);
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<int>(
                                value: years.contains(_selectedYear) ? _selectedYear : 2023,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.garageCarYear,
                                ),
                                items: [
                                  for (final y in years)
                                    DropdownMenuItem(
                                      value: y,
                                      child: Text('$y', style: AppTheme.tabular(theme.textTheme.bodyMedium)),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedYear = val);
                                },
                              ),
                            ),
                          ],
                        ),

                        if (_selectedModel == _otherKey) ...[
                          const SizedBox(height: AppSpacing.headingToContent),
                          AppInput(
                            controller: _customModelCtrl,
                            label: isAr ? 'اسم الموديل' : 'Custom Model Name',
                            hint: 'e.g. Cayenne, Velar...',
                            validator: (v) => (_selectedModel == _otherKey && (v == null || v.trim().isEmpty))
                                ? l10n.commonRequired
                                : null,
                          ),
                        ],

                        const SizedBox(height: AppSpacing.cardPadding),

                        // 4. Visual Color Swatch Picker
                        Text(
                          '${l10n.garageCarColor}: ${isAr ? _selectedColor.ar : _selectedColor.en}',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: AppSpacing.elementGap),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _colors.map((preset) {
                            final selected = preset.en == _selectedColor.en;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedColor = preset);
                              },
                              child: AnimatedContainer(
                                duration: AppDurations.small,
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: preset.swatch,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected ? AppColors.primary : AppColors.border,
                                    width: selected ? 3 : 1.2,
                                  ),
                                  boxShadow: selected ? AppShadows.soft : null,
                                ),
                                child: selected
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: preset.swatch.computeLuminance() > 0.5
                                            ? AppColors.ink
                                            : Colors.white,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: AppSpacing.sectionGap),

                        // 5. Egyptian License Plate Builder (Letters + Digits)
                        Text(
                          isAr ? 'لوحة السيارة المصرية (مصر | EGYPT)' : 'Egyptian License Plate (EGYPT | مصر)',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: AppSpacing.elementGap),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _plateLettersCtrl,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: isAr ? 'الحروف (مثال: س ج ط)' : 'Letters (e.g. س ج ط)',
                                  hintText: 'س ج ط',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: TextFormField(
                                controller: _plateDigitsCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: isAr ? 'الأرقام (مثال: 2594)' : 'Numbers (e.g. 2594)',
                                  hintText: '2594',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.cardPadding),

                        // 6. Odometer
                        AppInput(
                          controller: _odoCtrl,
                          label: l10n.garageCarOdometer,
                          suffixText: l10n.commonKm,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = AppFormatters.parseInt(v ?? '');
                            if (n == null || n < 0) return l10n.commonRequired;
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Sticky Save Bar
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: AppPrimaryButton(
                  label: isEdit ? l10n.commonSave : l10n.garageAddCarTitle,
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
