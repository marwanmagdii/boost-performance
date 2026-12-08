import 'dart:async';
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
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/dynamic_button.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/receipt_printer.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

/// 3-step guest checkout (Contact -> Delivery -> Payment) with persistent state in AppState
/// so switching Arabic <-> English mid-checkout preserves every field and step.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _billingCtrl;
  late final TextEditingController _cardNumCtrl;
  late final TextEditingController _cardExpCtrl;
  late final TextEditingController _cardCvvCtrl;
  late final TextEditingController _walletCtrl;

  int _shakeTrigger = 0;
  InvoiceModel? _confirmedInvoice;
  int _earnedPoints = 0;
  bool _dismissedGuestPrompt = false;
  ReceiptPrinterStage _printerStage = ReceiptPrinterStage.processing;
  Timer? _printTimer1;
  Timer? _printTimer2;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _nameCtrl = TextEditingController(text: state.checkoutName);
    _phoneCtrl = TextEditingController(text: state.checkoutPhone);
    _cityCtrl = TextEditingController(text: state.checkoutCity);
    _addressCtrl = TextEditingController(text: state.checkoutAddress);
    _billingCtrl = TextEditingController(text: state.checkoutBillingAddress);
    _cardNumCtrl = TextEditingController(text: state.checkoutCardNumber);
    _cardExpCtrl = TextEditingController(text: state.checkoutCardExpiry);
    _cardCvvCtrl = TextEditingController(text: state.checkoutCardCvv);
    _walletCtrl = TextEditingController(text: state.checkoutWalletPhone);
  }

  @override
  void dispose() {
    _printTimer1?.cancel();
    _printTimer2?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _billingCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardExpCtrl.dispose();
    _cardCvvCtrl.dispose();
    _walletCtrl.dispose();
    super.dispose();
  }

  void _syncDraft(AppState state) {
    state.checkoutName = _nameCtrl.text;
    state.checkoutPhone = _phoneCtrl.text;
    state.checkoutCity = _cityCtrl.text;
    state.checkoutAddress = _addressCtrl.text;
    state.checkoutBillingAddress = _billingCtrl.text;
    state.checkoutCardNumber = _cardNumCtrl.text;
    state.checkoutCardExpiry = _cardExpCtrl.text;
    state.checkoutCardCvv = _cardCvvCtrl.text;
    state.checkoutWalletPhone = _walletCtrl.text;
  }

  void _startReceiptPrintSequence() {
    _printTimer1?.cancel();
    _printTimer2?.cancel();
    setState(() => _printerStage = ReceiptPrinterStage.processing);
    _printTimer1 = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() => _printerStage = ReceiptPrinterStage.printing);
    });
    _printTimer2 = Timer(const Duration(milliseconds: 2450), () {
      if (!mounted) return;
      setState(() => _printerStage = ReceiptPrinterStage.complete);
    });
  }

  void _next(AppState state) {
    _syncDraft(state);
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeTrigger++);
      return;
    }
    if (state.checkoutStep < 2) {
      HapticFeedback.selectionClick();
      setState(() => state.checkoutStep++);
    } else {
      HapticFeedback.mediumImpact();
      final result = state.completeCheckout();
      setState(() {
        _confirmedInvoice = result.invoice;
        _earnedPoints = result.earnedPoints;
      });
      _startReceiptPrintSequence();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    // Instant order confirmation with points update + optional guest save prompt
    if (_confirmedInvoice != null) {
      final inv = _confirmedInvoice!;
      return Scaffold(
        appBar: AppTopBar(
          variant: AppTopBarVariant.flow,
          title: l10n.checkoutTitle,
          stepText: l10n.commonStepOf(3, 3),
          progress: 1.0,
          useCloseIcon: true,
          onBack: () => context.go('/home'),
          backSemanticLabel: l10n.commonClose,
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
          children: [
            const SizedBox(height: AppSpacing.sectionGap),
            const Center(child: AnimatedCheckmark()),
            const SizedBox(height: AppSpacing.outerPadding),
            Text(
              l10n.checkoutSuccessTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.elementGap),
            Text(
              l10n.checkoutSuccessSubtitle(inv.number, _earnedPoints),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.cardPadding),
            ReceiptPrinter(
              stage: _printerStage,
              header: Row(
                children: [
                  Expanded(
                    child: Text(
                      isAr ? 'إيصال Boost Performance' : 'BOOST POS PRINTER',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white70,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  DynamicButton(
                    height: 32,
                    variant: DynamicButtonVariant.secondary,
                    stateKey: _printerStage,
                    icon: Icon(
                      _printerStage == ReceiptPrinterStage.complete
                          ? Icons.print_rounded
                          : Icons.sync_rounded,
                    ),
                    label: switch (_printerStage) {
                      ReceiptPrinterStage.processing => isAr ? 'معالجة...' : 'Working',
                      ReceiptPrinterStage.printing => isAr ? 'طباعة...' : 'Printing',
                      ReceiptPrinterStage.complete => isAr ? 'إعادة طباعة' : 'Reprint',
                    },
                    onPressed: _printerStage == ReceiptPrinterStage.complete
                        ? _startReceiptPrintSequence
                        : null,
                  ),
                ],
              ),
              paper: BoostReceiptPaper(
                invoice: inv,
                lang: Localizations.localeOf(context).languageCode,
              ),
            ),
            const SizedBox(height: AppSpacing.cardPadding),
            AppCard(
              backgroundColor: AppColors.ink,
              borderColor: AppColors.ink,
              child: Column(
                children: [
                  Text(
                    l10n.rewardsPointsBalance,
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: AppSpacing.tinyGap),
                  AnimatedCountText(
                    value: state.pointsBalance,
                    formatter: (v) => '${AppFormatters.number(v)} ${l10n.commonPts}',
                    style: AppTheme.tabular(
                      theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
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
                      isAr ? 'احفظ عنوانك للطلبات القادمة' : 'Save delivery details for next time',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.microGap),
                    Text(
                      isAr
                          ? 'اطلب قطع الغيار لاحقاً بضغطة واحدة بدون إعادة إدخال العنوان.'
                          : 'Skip typing your address and phone on your next parts order.',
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
              label: l10n.checkoutViewInvoice,
              icon: Icons.receipt_long_rounded,
              onPressed: () => context.go('/invoices/${inv.id}'),
            ),
            const SizedBox(height: AppSpacing.buttonGap),
            AppSecondaryButton(
              label: l10n.checkoutBackHome,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      );
    }

    final stepNames = [
      l10n.checkoutStepContact,
      l10n.checkoutStepDelivery,
      l10n.checkoutStepPayment,
    ];
    final currentStep = state.checkoutStep.clamp(0, 2);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppTopBar(
        variant: AppTopBarVariant.flow,
        title: l10n.checkoutTitle,
        stepText: '${l10n.commonStepOf(currentStep + 1, 3)} · ${stepNames[currentStep]}',
        progress: (currentStep + 1) / 3,
        useCloseIcon: currentStep == 0,
        onBack: () {
          _syncDraft(state);
          if (currentStep == 0) {
            context.pop();
          } else {
            setState(() => state.checkoutStep--);
          }
        },
        backSemanticLabel: currentStep == 0 ? l10n.commonClose : l10n.commonBack,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Tappable previous steps bar
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.outerPadding,
                AppSpacing.headingToContent,
                AppSpacing.outerPadding,
                AppSpacing.elementGap,
              ),
              child: Row(
                children: List.generate(3, (index) {
                  final finished = index < currentStep;
                  final active = index == currentStep;
                  return Expanded(
                    child: InkWell(
                      onTap: finished
                          ? () {
                              HapticFeedback.selectionClick();
                              _syncDraft(state);
                              setState(() => state.checkoutStep = index);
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
                                stepNames[index],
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
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                children: [
                  ShakeWidget(
                    shakeTrigger: _shakeTrigger,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (currentStep == 0) ...[
                          AppInput(
                            controller: _nameCtrl,
                            label: l10n.checkoutName,
                            onChanged: (v) => state.checkoutName = v,
                            validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                          ),
                          const SizedBox(height: AppSpacing.cardPadding),
                          AppInput(
                            controller: _phoneCtrl,
                            label: l10n.checkoutPhone,
                            hint: '0100 123 4567',
                            keyboardType: TextInputType.phone,
                            onChanged: (v) => state.checkoutPhone = v,
                            validator: (v) =>
                                AppFormatters.isValidEgyptPhone(v ?? '') ? null : l10n.checkoutPhoneInvalid,
                          ),
                        ] else if (currentStep == 1) ...[
                          AppInput(
                            controller: _cityCtrl,
                            label: l10n.checkoutCity,
                            onChanged: (v) => state.checkoutCity = v,
                            validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                          ),
                          const SizedBox(height: AppSpacing.cardPadding),
                          AppInput(
                            controller: _addressCtrl,
                            label: l10n.checkoutAddress,
                            minLines: 2,
                            maxLines: 4,
                            onChanged: (v) => state.checkoutAddress = v,
                            validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                          ),
                          const SizedBox(height: AppSpacing.headingToContent),
                          CheckboxListTile(
                            value: state.checkoutBillingSame,
                            onChanged: (v) {
                              HapticFeedback.selectionClick();
                              setState(() => state.checkoutBillingSame = v ?? true);
                            },
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColors.primary,
                            title: Text(l10n.checkoutBillingSame, style: theme.textTheme.bodyMedium),
                          ),
                          if (!state.checkoutBillingSame) ...[
                            const SizedBox(height: AppSpacing.elementGap),
                            AppInput(
                              controller: _billingCtrl,
                              label: l10n.checkoutBillingAddress,
                              onChanged: (v) => state.checkoutBillingAddress = v,
                              validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                            ),
                          ],
                        ] else ...[
                          _PaymentOptionTile(
                            title: l10n.checkoutPayCod,
                            subtitle: l10n.checkoutPayCodSub,
                            icon: Icons.payments_outlined,
                            selected: state.checkoutPaymentMethod == 'cod',
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => state.checkoutPaymentMethod = 'cod');
                            },
                          ),
                          const SizedBox(height: AppSpacing.headingToContent),
                          _PaymentOptionTile(
                            title: l10n.checkoutPayCard,
                            subtitle: l10n.checkoutPayCardSub,
                            icon: Icons.credit_card_rounded,
                            selected: state.checkoutPaymentMethod == 'card',
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => state.checkoutPaymentMethod = 'card');
                            },
                          ),
                          if (state.checkoutPaymentMethod == 'card') ...[
                            const SizedBox(height: AppSpacing.cardPadding),
                            AppInput(
                              controller: _cardNumCtrl,
                              label: l10n.checkoutCardNumber,
                              hint: '4242 •••• •••• 4242',
                              keyboardType: TextInputType.number,
                              onChanged: (v) => state.checkoutCardNumber = v,
                              validator: (v) => (v == null || v.trim().length < 4) ? l10n.commonRequired : null,
                            ),
                            const SizedBox(height: AppSpacing.headingToContent),
                            Row(
                              children: [
                                Expanded(
                                  child: AppInput(
                                    controller: _cardExpCtrl,
                                    label: l10n.checkoutCardExpiry,
                                    hint: 'MM/YY',
                                    onChanged: (v) => state.checkoutCardExpiry = v,
                                    validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonRequired : null,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.headingToContent),
                                Expanded(
                                  child: AppInput(
                                    controller: _cardCvvCtrl,
                                    label: l10n.checkoutCardCvv,
                                    keyboardType: TextInputType.number,
                                    onChanged: (v) => state.checkoutCardCvv = v,
                                    validator: (v) => (v == null || v.trim().length < 3) ? l10n.commonRequired : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.headingToContent),
                          _PaymentOptionTile(
                            title: l10n.checkoutPayWallet,
                            subtitle: l10n.checkoutPayWalletSub,
                            icon: Icons.account_balance_wallet_outlined,
                            selected: state.checkoutPaymentMethod == 'wallet',
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => state.checkoutPaymentMethod = 'wallet');
                            },
                          ),
                          if (state.checkoutPaymentMethod == 'wallet') ...[
                            const SizedBox(height: AppSpacing.cardPadding),
                            AppInput(
                              controller: _walletCtrl,
                              label: l10n.checkoutWalletNumber,
                              keyboardType: TextInputType.phone,
                              onChanged: (v) => state.checkoutWalletPhone = v,
                              validator: (v) =>
                                  AppFormatters.isValidEgyptPhone(v ?? '') ? null : l10n.checkoutPhoneInvalid,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Sticky CTA above keyboard showing exact total on final step
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: AppPrimaryButton(
                  label: currentStep == 2
                      ? l10n.checkoutPayButton(AppFormatters.number(state.cartTotal))
                      : l10n.commonNext,
                  onPressed: () => _next(state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      backgroundColor: selected ? AppColors.primaryTint : AppColors.surface,
      borderColor: selected ? AppColors.primary : AppColors.border,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: selected ? AppColors.primary : AppColors.ink),
          const SizedBox(width: AppSpacing.headingToContent),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.primary : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
