import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class CarFormScreen extends StatefulWidget {
  const CarFormScreen({super.key, this.carId});

  final String? carId;

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _odoCtrl = TextEditingController();
  int _shakeTrigger = 0;
  CarModel? _editing;

  @override
  void initState() {
    super.initState();
    if (widget.carId != null) {
      final car = context.read<AppState>().cars.where((c) => c.id == widget.carId).firstOrNull;
      if (car != null) {
        _editing = car;
        _brandCtrl.text = car.brand;
        _modelCtrl.text = car.model;
        _yearCtrl.text = '${car.year}';
        _plateCtrl.text = car.plate;
        _colorCtrl.text = car.color.en;
        _odoCtrl.text = '${car.odometerKm}';
      }
    }
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    _colorCtrl.dispose();
    _odoCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeTrigger++);
      return;
    }
    final year = AppFormatters.parseInt(_yearCtrl.text) ?? DateTime.now().year;
    final odo = AppFormatters.parseInt(_odoCtrl.text) ?? 0;
    final state = context.read<AppState>();
    final colorText = _colorCtrl.text.trim();

    if (_editing != null) {
      state.updateCar(
        _editing!.copyWith(
          brand: _brandCtrl.text.trim(),
          model: _modelCtrl.text.trim(),
          year: year,
          plate: _plateCtrl.text.trim(),
          color: LocalizedText(ar: colorText, en: colorText),
          odometerKm: odo,
        ),
      );
    } else {
      state.addCar(
        brand: _brandCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        year: year,
        plate: _plateCtrl.text.trim(),
        color: LocalizedText(ar: colorText, en: colorText),
        odometerKm: odo,
      );
    }
    HapticFeedback.lightImpact();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = _editing != null;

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
                        AppInput(
                          controller: _brandCtrl,
                          label: l10n.garageCarBrand,
                          hint: 'Kia, Hyundai, Toyota',
                          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _modelCtrl,
                          label: l10n.garageCarModel,
                          hint: 'Sportage, Elantra',
                          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        Row(
                          children: [
                            Expanded(
                              child: AppInput(
                                controller: _yearCtrl,
                                label: l10n.garageCarYear,
                                hint: '2023',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final y = AppFormatters.parseInt(v ?? '');
                                  if (y == null || y < 1980 || y > 2030) return l10n.commonRequired;
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: AppInput(
                                controller: _colorCtrl,
                                label: l10n.garageCarColor,
                                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _plateCtrl,
                          label: l10n.garageCarPlate,
                          hint: 'س أ ر 4821',
                          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _odoCtrl,
                          label: l10n.garageCarOdometer,
                          suffixText: l10n.commonKm,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = AppFormatters.parseInt(v ?? '');
                            if (n == null || n < 0) return l10n.garageOdometerInvalidError;
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: AppPrimaryButton(label: l10n.commonSave, onPressed: _save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
