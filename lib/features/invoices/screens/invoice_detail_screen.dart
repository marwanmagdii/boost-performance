import 'package:flutter/material.dart';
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
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final inv = context.watch<AppState>().invoiceById(invoiceId);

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
        title: l10n.invoicesDetailTitle,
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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(inv.number, style: AppTheme.tabular(theme.textTheme.titleLarge)),
                    ),
                    StatusChip(label: statusLabel, tone: tone),
                  ],
                ),
                const SizedBox(height: AppSpacing.headingToContent),
                _MetaLine(label: l10n.invoicesDate, value: AppFormatters.dateShort(inv.date, lang)),
                const SizedBox(height: AppSpacing.tinyGap),
                _MetaLine(label: l10n.invoicesCar, value: inv.carLabel),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.invoicesItems, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.headingToContent),
                for (int i = 0; i < inv.items.length; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.cardPadding),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${inv.items[i].title.of(lang)} × ${inv.items[i].qty}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.elementGap),
                      Text(
                        AppFormatters.price(inv.items[i].lineTotal, lang),
                        style: AppTheme.tabular(theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
                const Divider(height: AppSpacing.sectionGap),
                _MetaLine(label: l10n.cartSubtotal, value: AppFormatters.price(inv.subtotal, lang)),
                if (inv.discount > 0) ...[
                  const SizedBox(height: AppSpacing.tinyGap),
                  _MetaLine(
                    label: l10n.cartDiscount,
                    value: '-${AppFormatters.price(inv.discount, lang)}',
                    valueColor: AppColors.success,
                  ),
                ],
                if (inv.pointsDiscount > 0) ...[
                  const SizedBox(height: AppSpacing.tinyGap),
                  _MetaLine(
                    label: l10n.cartPointsUsed,
                    value: '-${AppFormatters.price(inv.pointsDiscount, lang)}',
                    valueColor: AppColors.success,
                  ),
                ],
                if (inv.shipping > 0) ...[
                  const SizedBox(height: AppSpacing.tinyGap),
                  _MetaLine(label: l10n.cartShipping, value: AppFormatters.price(inv.shipping, lang)),
                ],
                const SizedBox(height: AppSpacing.tinyGap),
                _MetaLine(
                  label: l10n.invoicesVatLine,
                  value: AppFormatters.price(inv.vatIncluded, lang),
                ),
                const Divider(height: AppSpacing.sectionGap),
                Row(
                  children: [
                    Expanded(child: Text(l10n.cartTotal, style: theme.textTheme.titleMedium)),
                    Text(
                      AppFormatters.price(inv.total, lang),
                      style: AppTheme.tabular(theme.textTheme.titleLarge),
                    ),
                  ],
                ),
              ],
            ),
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

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
        Text(
          value,
          style: AppTheme.tabular(
            theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.text,
            ),
          ),
        ),
      ],
    );
  }
}
