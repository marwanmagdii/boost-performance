import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/brand_icon.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

/// Car-dashboard inspired odometer sheet with a 1-km precision vertical scroll/drag
/// tick ruler on the right side, quick-bump pills, and exact-entry mode.
class OdometerUpdateSheet extends StatefulWidget {
  const OdometerUpdateSheet({super.key, required this.car});

  final CarModel car;

  @override
  State<OdometerUpdateSheet> createState() => _OdometerUpdateSheetState();
}

class _OdometerUpdateSheetState extends State<OdometerUpdateSheet> {
  late int _value;
  late final TextEditingController _controller;
  bool _manualInput = false;
  String? _errorText;
  bool _showMistakeOption = false;
  bool _confirmCorrection = false;
  int _shakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    _value = widget.car.odometerKm;
    _controller = TextEditingController(text: '$_value');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setValue(int next) {
    final clamped = next.clamp(0, 2000000);
    if (clamped == _value) return;
    setState(() {
      _value = clamped;
      _controller.text = '$clamped';
      if (_errorText != null) {
        _errorText = null;
        _confirmCorrection = false;
      }
      _showMistakeOption = clamped < widget.car.odometerKm;
    });
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final parsed = _manualInput ? AppFormatters.parseInt(_controller.text) : _value;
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final delta = _value - widget.car.odometerKm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sheet Header
        Row(
          children: [
            Expanded(
              child: Text(l10n.garageUpdateOdometer, style: theme.textTheme.titleLarge),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _manualInput = !_manualInput;
                  _controller.text = '$_value';
                });
              },
              icon: Icon(
                _manualInput ? Icons.tune_rounded : Icons.keyboard_outlined,
                size: 16,
              ),
              label: Text(
                _manualInput
                    ? (isAr ? 'العداد التفاعلي' : 'Dial')
                    : (isAr ? 'إدخال رقمي' : 'Type'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.elementGap),

        // Car Instrument Cluster Card (Readout on Left, 1-km Vertical Ruler on Physical Right)
        ShakeWidget(
          shakeTrigger: _shakeTrigger,
          child: Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A1322), Color(0xFF13294B)],
              ),
              border: Border.all(color: const Color(0xFF223C66)),
              boxShadow: AppShadows.elevated,
            ),
            child: Column(
              children: [
                // Car Identity Row
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Center(
                        child: BrandIcon(
                          brand: widget.car.brand,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.car.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.garageOdometerCurrent(AppFormatters.number(widget.car.odometerKm)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (delta != 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: delta > 0
                              ? const Color(0xFF22C55E).withOpacity(0.18)
                              : const Color(0xFFF59E0B).withOpacity(0.22),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: delta > 0 ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
                          ),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${delta > 0 ? '+' : ''}${AppFormatters.number(delta)} km',
                            style: AppTheme.tabular(
                              theme.textTheme.labelSmall?.copyWith(
                                color: delta > 0 ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: AppSpacing.cardPadding),

                if (_manualInput)
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    style: AppTheme.tabular(
                      theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onChanged: (v) {
                      final p = AppFormatters.parseInt(v);
                      if (p != null) {
                        setState(() {
                          _value = p.clamp(0, 2000000);
                          _errorText = null;
                          _confirmCorrection = false;
                          _showMistakeOption = _value < widget.car.odometerKm;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.08),
                      suffixText: l10n.commonKm,
                      suffixStyle: const TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: const BorderSide(color: Color(0xFF60A5FA), width: 1.6),
                      ),
                    ),
                  )
                else
                  // Force physical LTR layout so the vertical scroll ruler is always on the RIGHT side
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left: Big Digital KM Readout + Hint
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ODOMETER',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: const Color(0xFF60A5FA),
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      AppFormatters.number(_value),
                                      style: AppTheme.tabular(
                                        theme.textTheme.displaySmall?.copyWith(
                                          color: Colors.white,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'KM',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: const Color(0xFF60A5FA),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isAr
                                    ? 'اسحب المسطرة على اليمين لأعلى أو أسفل (1 كم)'
                                    : 'Scroll or drag ruler on right (1 km step)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Right: Vertical 1-km Scroll/Drag Ruler
                        _OdometerVerticalRuler(
                          value: _value,
                          onChanged: _setValue,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        if (_errorText != null) ...[
          const SizedBox(height: AppSpacing.elementGap),
          Text(
            _errorText!,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],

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
          icon: Icons.check_rounded,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Vertical 1-km precision tick ruler on the right side of the cluster card.
/// Dragging or scrolling up increases km; down decreases km.
class _OdometerVerticalRuler extends StatefulWidget {
  const _OdometerVerticalRuler({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_OdometerVerticalRuler> createState() => _OdometerVerticalRulerState();
}

class _OdometerVerticalRulerState extends State<_OdometerVerticalRuler> {
  static const double _pxPer1Km = 10.0;
  double _dragAccum = 0.0;

  void _applyDeltaPx(double dy) {
    // Dragging up (negative dy) increases km
    _dragAccum += -dy;
    final steps = (_dragAccum / _pxPer1Km).truncate();
    if (steps != 0) {
      _dragAccum -= steps * _pxPer1Km;
      HapticFeedback.selectionClick();
      widget.onChanged(widget.value + steps);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) {
          _applyDeltaPx(event.scrollDelta.dy * 0.45);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (details) => _applyDeltaPx(details.delta.dy),
        child: Container(
          width: 84,
          height: 164,
          decoration: BoxDecoration(
            color: const Color(0xFF070D17),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: CustomPaint(
              size: const Size(84, 164),
              painter: _VerticalRulerPainter(value: widget.value, pxPer1Km: _pxPer1Km),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerticalRulerPainter extends CustomPainter {
  const _VerticalRulerPainter({required this.value, required this.pxPer1Km});

  final int value;
  final double pxPer1Km;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final halfVisible = (centerY / pxPer1Km).ceil() + 2;

    final startKm = value - halfVisible;
    final endKm = value + halfVisible;

    final majorPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final minorPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    for (int km = startKm; km <= endKm; km++) {
      if (km < 0) continue;
      // Higher km appear above centerY when scrolling up
      final y = centerY - (km - value) * pxPer1Km;
      final isMajor = km % 10 == 0;
      final isMid = km % 5 == 0;
      final left = isMajor ? size.width - 28 : (isMid ? size.width - 20 : size.width - 13);
      final right = size.width - 6;

      canvas.drawLine(Offset(left, y), Offset(right, y), isMajor ? majorPaint : minorPaint);

      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(
            text: AppFormatters.number(km),
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(6, y - tp.height / 2));
      }
    }

    // Center Turbo Red horizontal indicator needle
    final needlePaint = Paint()
      ..color = AppPrimitives.turboRed500
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(4, centerY), Offset(size.width - 4, centerY), needlePaint);
  }

  @override
  bool shouldRepaint(covariant _VerticalRulerPainter oldDelegate) => oldDelegate.value != value;
}
