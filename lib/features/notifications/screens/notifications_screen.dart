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
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final state = context.watch<AppState>();
    final items = state.notifications;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.notificationsTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
        actions: [
          if (state.unreadNotificationsCount > 0)
            AppTopBarAction(
              icon: Icons.done_all_rounded,
              semanticLabel: l10n.notificationsMarkAllRead,
              onTap: () {
                state.markAllNotificationsRead();
                AppToast.show(context, l10n.notificationsMarkAllRead, tone: AppToastTone.success);
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyStateView(
              icon: Icons.notifications_none_rounded,
              message: l10n.notificationsEmptyTitle,
              actionLabel: l10n.notificationsEmptyAction,
              onAction: () => context.go('/home'),
            )
          : ListView.separated(
              padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.headingToContent),
              itemBuilder: (context, index) {
                final item = items[index];
                final (bg, fg) = switch (item.tone) {
                  NotificationTone.danger => (AppColors.dangerTint, AppColors.danger),
                  NotificationTone.warning => (AppColors.warningTint, AppColors.warning),
                  NotificationTone.success => (AppColors.successTint, AppColors.success),
                  NotificationTone.neutral => (AppColors.surfaceSubtle, AppColors.textMuted),
                };

                return StaggeredEntrance(
                  index: index,
                  child: Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) {
                      final undo = state.deleteNotification(item.id);
                      AppToast.show(
                        context,
                        l10n.commonDeletedUndo(item.title.of(lang)),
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
                      borderColor: item.isRead ? AppColors.border : fg.withOpacity(0.35),
                      onTap: () {
                        state.markNotificationRead(item.id);
                        context.go(item.targetRoute);
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(item.icon, size: AppIconSize.md, color: fg),
                          ),
                          const SizedBox(width: AppSpacing.headingToContent),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title.of(lang),
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (!item.isRead) ...[
                                      const SizedBox(width: AppSpacing.elementGap),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: fg,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.microGap),
                                Text(item.subtitle.of(lang), style: Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: AppSpacing.tinyGap),
                                Text(
                                  AppFormatters.dateShort(item.date, lang),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
