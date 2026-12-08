import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/state/app_state.dart';

class PastServiceScreen extends StatefulWidget {
  const PastServiceScreen({super.key, required this.carId});

  final String carId;

  @override
  State<PastServiceScreen> createState() => _PastServiceScreenState();
}

class _PastServiceScreenState extends State<PastServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedItemId;
  DateTime _selectedDate = DateTime.now();
  late final TextEditingController _kmCtrl;
  final _costCtrl = TextEditingController();
  int _shakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final car = state.cars.where((c) => c.id == widget.carId).firstOrNull;
    final items = state.maintenanceForCar(widget.carId);
    _selectedItemId = items.isNotEmpty ? items.first.id : null;
    _kmCtrl = TextEditingController(text: '${car?.odometerKm ?? 0}');
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false) || _selectedItemId == null) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeTrigger++);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final km = AppFormatters.parseInt(_kmCtrl.text) ?? 0;
    final cost = AppFormatters.parseInt(_costCtrl.text) ?? 0;

    context.read<AppState>().addPastService(
          carId: widget.carId,
          maintenanceItemId: _selectedItemId!,
          date: _selectedDate,
          km: km,
          cost: cost,
        );
    AppToast.show(context, l10n.garagePastServiceSaved, tone: AppToastTone.success);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final items = context.watch<AppState>().maintenanceForCar(widget.carId);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppTopBar(
        variant: AppTopBarVariant.flow,
        title: l10n.garagePastServiceTitle,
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
                        Text(l10n.garagePastServiceType, style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: AppSpacing.elementGap),
                        Wrap(
                          spacing: AppSpacing.elementGap,
                          runSpacing: AppSpacing.elementGap,
                          children: items.map((item) {
                            final selected = item.id == _selectedItemId;
                            return ChoiceChip(
                              label: Text(item.title.of(lang)),
                              selected: selected,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedItemId = item.id);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.garagePastServiceDate,
                              suffixIcon: const Icon(Icons.calendar_today_rounded, size: AppIconSize.sm),
                            ),
                            child: Text(AppFormatters.dateShort(_selectedDate, lang)),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _kmCtrl,
                          label: l10n.garagePastServiceKm,
                          suffixText: l10n.commonKm,
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              AppFormatters.parseInt(v ?? '') == null ? l10n.garageOdometerInvalidError : null,
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _costCtrl,
                          label: l10n.garagePastServiceCost,
                          suffixText: l10n.currency,
                          keyboardType: TextInputType.number,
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
