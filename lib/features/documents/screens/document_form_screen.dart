import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class DocumentFormScreen extends StatefulWidget {
  const DocumentFormScreen({super.key, this.docId});

  final String? docId;

  @override
  State<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends State<DocumentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();

  DocumentType _type = DocumentType.carLicense;
  DateTime _issueDate = DateTime.now().subtract(const Duration(days: 340));
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 20));
  String? _carId;
  bool _hasPhoto = false;
  bool _remind30 = true;
  bool _remind14 = true;
  bool _remind7 = true;
  String? _dateError;
  int _shakeTrigger = 0;
  DocumentModel? _editing;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _carId = state.activeCarId;
    if (widget.docId != null) {
      final doc = state.documents.where((d) => d.id == widget.docId).firstOrNull;
      if (doc != null) {
        _editing = doc;
        _type = doc.type;
        _numberCtrl.text = doc.number;
        _issueDate = doc.issueDate;
        _expiryDate = doc.expiryDate;
        _carId = doc.carId;
        _hasPhoto = doc.hasPhoto;
        _remind30 = doc.remind30;
        _remind14 = doc.remind14;
        _remind7 = doc.remind7;
      }
    }
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    super.dispose();
  }

  String _typeLabel(AppLocalizations l10n, DocumentType type) {
    return switch (type) {
      DocumentType.nationalId => l10n.documentsTypeNationalId,
      DocumentType.drivingLicense => l10n.documentsTypeDrivingLicense,
      DocumentType.carLicense => l10n.documentsTypeCarLicense,
      DocumentType.insurance => l10n.documentsTypeInsurance,
      DocumentType.other => l10n.documentsTypeOther,
    };
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final initial = isExpiry ? _expiryDate : _issueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2036),
    );
    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _issueDate = picked;
        }
        _dateError = null;
      });
    }
  }

  Future<void> _togglePhoto() async {
    if (_hasPhoto) {
      setState(() => _hasPhoto = false);
      return;
    }
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final allowed = await showPermissionPrimerSheet(
      context: context,
      icon: Icons.photo_camera_outlined,
      title: isAr ? 'تصوير وحفظ المستند بأمان' : 'Scan & save your document safely',
      rationale: isAr
          ? 'نحتاج إذن الكاميرا لحفظ نسخة واضحة من الرخصة أو التأمين على جهازك فقط للرجوع إليها عند الحاجة.'
          : 'We use your camera only to store a clear copy of your license or insurance locally on your device.',
      allowLabel: isAr ? 'السماح وإرفاق الصورة' : 'Allow & attach photo',
      laterLabel: isAr ? 'لاحقاً' : 'Later',
    );
    if (allowed && mounted) {
      HapticFeedback.lightImpact();
      setState(() => _hasPhoto = true);
    }
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final validForm = _formKey.currentState?.validate() ?? false;
    if (!validForm || !_expiryDate.isAfter(_issueDate)) {
      HapticFeedback.mediumImpact();
      setState(() {
        if (!_expiryDate.isAfter(_issueDate)) {
          _dateError = l10n.documentsExpiryBeforeIssue;
        }
        _shakeTrigger++;
      });
      return;
    }

    final doc = DocumentModel(
      id: _editing?.id ?? 'doc_${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      number: _numberCtrl.text.trim(),
      issueDate: _issueDate,
      expiryDate: _expiryDate,
      carId: _carId,
      hasPhoto: _hasPhoto,
      remind30: _remind30,
      remind14: _remind14,
      remind7: _remind7,
    );

    context.read<AppState>().saveDocument(doc);
    HapticFeedback.lightImpact();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppTopBar(
        variant: AppTopBarVariant.flow,
        title: _editing != null ? l10n.documentsEdit : l10n.documentsAdd,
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
                        Wrap(
                          spacing: AppSpacing.elementGap,
                          runSpacing: AppSpacing.elementGap,
                          children: DocumentType.values.map((t) {
                            final selected = _type == t;
                            return ChoiceChip(
                              label: Text(_typeLabel(l10n, t)),
                              selected: selected,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => _type = t);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppInput(
                          controller: _numberCtrl,
                          label: l10n.documentsNumber,
                          hint: 'LIC-CA-55012',
                          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _pickDate(isExpiry: false),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: l10n.documentsIssueDate,
                                    suffixIcon: const Icon(Icons.calendar_today_rounded, size: AppIconSize.sm),
                                  ),
                                  child: Text(AppFormatters.dateShort(_issueDate, lang)),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: InkWell(
                                onTap: () => _pickDate(isExpiry: true),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: l10n.documentsExpiryDate,
                                    suffixIcon: const Icon(Icons.calendar_today_rounded, size: AppIconSize.sm),
                                    errorText: _dateError,
                                  ),
                                  child: Text(AppFormatters.dateShort(_expiryDate, lang)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (state.cars.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.cardPadding),
                          Text(l10n.documentsLinkedCar, style: theme.textTheme.labelMedium),
                          const SizedBox(height: AppSpacing.elementGap),
                          Wrap(
                            spacing: AppSpacing.elementGap,
                            runSpacing: AppSpacing.elementGap,
                            children: [
                              for (final car in state.cars)
                                ChoiceChip(
                                  label: Text(car.displayName),
                                  selected: _carId == car.id,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setState(() => _carId = car.id);
                                  },
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppCard(
                          onTap: _togglePhoto,
                          child: Row(
                            children: [
                              Icon(
                                _hasPhoto ? Icons.check_circle_rounded : Icons.add_a_photo_outlined,
                                color: _hasPhoto ? AppColors.success : AppColors.ink,
                              ),
                              const SizedBox(width: AppSpacing.headingToContent),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.documentsPhoto, style: theme.textTheme.titleSmall),
                                    Text(
                                      _hasPhoto ? l10n.documentsPhotoAttached : l10n.documentsPhotoAttach,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.documentsReminders, style: theme.textTheme.titleSmall),
                              const SizedBox(height: AppSpacing.elementGap),
                              SwitchListTile(
                                value: _remind30,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _remind30 = v);
                                },
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.documentsRemindDays(30)),
                              ),
                              SwitchListTile(
                                value: _remind14,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _remind14 = v);
                                },
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.documentsRemindDays(14)),
                              ),
                              SwitchListTile(
                                value: _remind7,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _remind7 = v);
                                },
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.documentsRemindDays(7)),
                              ),
                            ],
                          ),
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
