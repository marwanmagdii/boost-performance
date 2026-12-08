import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  String _typeLabel(AppLocalizations l10n, DocumentType type) {
    return switch (type) {
      DocumentType.nationalId => l10n.documentsTypeNationalId,
      DocumentType.drivingLicense => l10n.documentsTypeDrivingLicense,
      DocumentType.carLicense => l10n.documentsTypeCarLicense,
      DocumentType.insurance => l10n.documentsTypeInsurance,
      DocumentType.other => l10n.documentsTypeOther,
    };
  }

  IconData _typeIcon(DocumentType type) {
    return switch (type) {
      DocumentType.nationalId => Icons.badge_outlined,
      DocumentType.drivingLicense => Icons.credit_card_outlined,
      DocumentType.carLicense => Icons.directions_car_outlined,
      DocumentType.insurance => Icons.verified_user_outlined,
      DocumentType.other => Icons.description_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final docs = state.documents;
    final now = DateTime.now();

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.documentsTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
        actions: [
          AppTopBarAction(
            icon: Icons.add_rounded,
            semanticLabel: l10n.documentsAdd,
            onTap: () => context.push('/documents/new'),
          ),
        ],
      ),
      body: docs.isEmpty
          ? EmptyStateView(
              icon: Icons.description_outlined,
              message: l10n.documentsEmptyTitle,
              actionLabel: l10n.documentsEmptyAction,
              onAction: () => context.push('/documents/new'),
            )
          : ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.headingToContent),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: AppIconSize.sm, color: AppColors.textMuted),
                      const SizedBox(width: AppSpacing.elementGap),
                      Expanded(
                        child: Text(l10n.documentsPrivacyNote, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.cardPadding),

                for (int i = 0; i < docs.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final doc = docs[i];
                      final st = doc.status(now);
                      final days = doc.daysUntilExpiry(now);
                      final linkedCar = doc.carId != null
                          ? state.cars.where((c) => c.id == doc.carId).firstOrNull
                          : null;

                      final (statusLabel, tone, cardBg, cardBorder) = switch (st) {
                        DocumentStatus.valid => (
                            l10n.documentsStatusValid,
                            StatusTone.success,
                            AppColors.surface,
                            AppColors.border,
                          ),
                        DocumentStatus.expiringSoon => (
                            l10n.documentsStatusExpiringSoon,
                            StatusTone.warning,
                            AppColors.surface,
                            AppColors.border,
                          ),
                        DocumentStatus.expired => (
                            l10n.documentsStatusExpired,
                            StatusTone.danger,
                            AppColors.dangerTint,
                            AppColors.danger.withOpacity(0.35),
                          ),
                      };

                      final expirySummary = days < 0
                          ? l10n.garageDaysOver(-days)
                          : l10n.garageDaysLeft(days);

                      return Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
                        child: StaggeredEntrance(
                          index: i,
                          child: Dismissible(
                            key: ValueKey(doc.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) {
                              final undo = state.deleteDocument(doc.id);
                              AppToast.show(
                                context,
                                l10n.commonDeletedUndo(_typeLabel(l10n, doc.type)),
                                actionLabel: l10n.commonUndo,
                                onAction: undo,
                              );
                            },
                            background: Container(
                              alignment: AlignmentDirectional.centerEnd,
                              padding: const EdgeInsetsDirectional.only(end: AppSpacing.outerPadding),
                              decoration: BoxDecoration(
                                color: AppColors.dangerTint,
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                              ),
                              child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                            ),
                            child: AppCard(
                              backgroundColor: cardBg,
                              borderColor: cardBorder,
                              onTap: () => context.push('/documents/${doc.id}'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(_typeIcon(doc.type), size: AppIconSize.md, color: AppColors.ink),
                                      const SizedBox(width: AppSpacing.elementGap),
                                      Expanded(
                                        child: Text(
                                          _typeLabel(l10n, doc.type),
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                      StatusChip(label: statusLabel, tone: tone),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.elementGap),
                                  Text(
                                    '${doc.number}${linkedCar != null ? ' • ${linkedCar.displayName}' : ''}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.tinyGap),
                                  Wrap(
                                    spacing: AppSpacing.cardPadding,
                                    runSpacing: AppSpacing.microGap,
                                    children: [
                                      Text(
                                        '${l10n.documentsExpiryDate}: ${AppFormatters.dateShort(doc.expiryDate, lang)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      Text(
                                        expirySummary,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: st == DocumentStatus.expired ? AppColors.danger : AppColors.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }
}
