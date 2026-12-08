import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

/// Bottom sheet for updating odometer with Postel's Law digit normalization,
/// lower-value blocking, and explicit "Correct a mistake" confirmation.
class OdometerUpdateSheet extends StatefulWidget {
  const OdometerUpdateSheet({super.key, required this.car});

  final CarModel car;

  @override
  State<OdometerUpdateSheet> createState() => _OdometerUpdateSheetState();
}

class _OdometerUpdateSheetState extends State<OdometerUpdateSheet> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _showMistakeOption = false;
  bool _confirmCorrection = false;
  int _shakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.car.odometerKm}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final parsed = AppFormatters.parseInt(_controller.text);
    if (parsed == null || parsed < 0 || parsed > 2000000) {
      HapticFeedback.mediumImpact();
      setState(() {
        _errorText = l10n.garageOdometerInvalidError;
        _showMistakeOption = false;
        _shakeTrigger++;
      });
      return;
    }

    if (parsed < widget.car.odometerKm && !_confirmCorrection) {
      HapticFeedback.mediumImpact();
      setState(() {
        _errorText = l10n.garageOdometerLowerError(AppFormatters.number(widget.car.odometerKm));
        _showMistakeOption = true;
        _shakeTrigger++;
      });
      return;
    }

    context.read<AppState>().updateOdometer(widget.car.id, parsed);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.garageUpdateOdometer, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.tinyGap),
        Text(
          '${widget.car.displayName} • ${l10n.garageOdometerCurrent(AppFormatters.number(widget.car.odometerKm))}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.cardPadding),
        ShakeWidget(
          shakeTrigger: _shakeTrigger,
          child: AppInput(
            controller: _controller,
            label: l10n.garageOdometer,
            hint: l10n.garageOdometerHint,
            suffixText: l10n.commonKm,
            errorText: _errorText,
            keyboardType: TextInputType.number,
            autofocus: true,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() {
                  _errorText = null;
                  _confirmCorrection = false;
                });
              }
            },
          ),
        ),
        if (_showMistakeOption) ...[
          const SizedBox(height: AppSpacing.headingToContent),
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.headingToContent),
            decoration: BoxDecoration(
              color: AppColors.warningTint,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: CheckboxListTile(
              value: _confirmCorrection,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _confirmCorrection = v ?? false);
              },
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              title: Text(
                l10n.garageCorrectMistake,
                style: theme.textTheme.labelMedium,
              ),
              subtitle: Text(
                l10n.garageConfirmCorrectionDesc,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.outerPadding),
        AppPrimaryButton(
          label: _confirmCorrection ? l10n.garageConfirmCorrection : l10n.commonSave,
          onPressed: _submit,
        ),
      ],
    );
  }
}
