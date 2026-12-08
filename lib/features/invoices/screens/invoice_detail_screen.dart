import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/dynamic_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/receipt_printer.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class InvoiceDetailScreen extends StatefulWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  ReceiptPrinterStage _printerStage = ReceiptPrinterStage.processing;
  Timer? _t1;
  Timer? _t2;

  @override
  void initState() {
    super.initState();
    _triggerPrint();
  }

  @override
  void dispose() {
    _t1?.cancel();
    _t2?.cancel();
    super.dispose();
  }

  void _triggerPrint() {
    _t1?.cancel();
    _t2?.cancel();
    setState(() => _printerStage = ReceiptPrinterStage.processing);
    _t1 = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() => _printerStage = ReceiptPrinterStage.printing);
    });
    _t2 = Timer(const Duration(milliseconds: 2300), () {
      if (!mounted) return;
      setState(() => _printerStage = ReceiptPrinterStage.complete);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final inv = context.watch<AppState>().invoiceById(widget.invoiceId);

    if (inv == null) {
      return Scaffold(
        appBar: AppTopBar(variant: AppTopBarVariant.detail, title: l10n.invoicesDetailTitle),
        body: EmptyStateView(
          icon: Icons.receipt_long_outlined,
          message: l10n.invoicesEmptyTitle,
          actionLabel: l10n.commonBack,
          onAction: () => context.pop(),
        ),
      );
    }

    final (statusLabel, tone) = switch (inv.status) {
      InvoiceStatus.paid => (l10n.invoicesStatusPaid, StatusTone.success),
      InvoiceStatus.unpaid => (l10n.invoicesStatusUnpaid, StatusTone.warning),
      InvoiceStatus.refunded => (l10n.invoicesStatusRefunded, StatusTone.neutral),
    };

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: inv.number,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
        actions: [
          AppTopBarAction(
            icon: Icons.share_outlined,
            semanticLabel: l10n.commonShare,
            onTap: () => AppToast.show(context, l10n.invoicesShareToast, tone: AppToastTone.success),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
        children: [
          Row(
            children: [
              StatusChip(label: statusLabel, tone: tone),
              const Spacer(),
              Text(
                inv.carLabel,
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          ReceiptPrinter(
            stage: _printerStage,
            header: Row(
              children: [
                Expanded(
                  child: Text(
                    isAr ? 'طابعة إيصالات Boost' : 'BOOST THERMAL RECEIPT',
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
                        ? Icons.check_rounded
                        : Icons.sync_rounded,
                  ),
                  label: switch (_printerStage) {
                    ReceiptPrinterStage.processing => isAr ? 'جاري التجهيز' : 'Preparing',
                    ReceiptPrinterStage.printing => isAr ? 'جاري الطباعة' : 'Printing',
                    ReceiptPrinterStage.complete => isAr ? 'تمت الطباعة' : 'Printed',
                  },
                  onPressed: _printerStage == ReceiptPrinterStage.complete ? _triggerPrint : null,
                ),
              ],
            ),
            paper: BoostReceiptPaper(invoice: inv, lang: lang),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppPrimaryButton(
            label: l10n.invoicesDownloadPdf,
            icon: Icons.download_rounded,
            onPressed: () => AppToast.show(context, l10n.invoicesPdfToast, tone: AppToastTone.success),
          ),
          const SizedBox(height: AppSpacing.buttonGap),
          AppSecondaryButton(
            label: l10n.commonShare,
            icon: Icons.share_outlined,
            onPressed: () => AppToast.show(context, l10n.invoicesShareToast, tone: AppToastTone.success),
          ),
        ],
      ),
    );
  }
}
