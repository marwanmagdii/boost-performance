import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/state/app_state.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final article = state.news.where((a) => a.id == articleId).firstOrNull;

    if (article == null) {
      return Scaffold(
        appBar: AppTopBar(variant: AppTopBarVariant.detail, title: l10n.newsTitle),
        body: EmptyStateView(
          icon: Icons.article_outlined,
          message: l10n.newsEmptyTitle,
          actionLabel: l10n.commonBack,
          onAction: () => context.pop(),
        ),
      );
    }

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.newsTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
        actions: [
          AppTopBarAction(
            icon: article.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            semanticLabel: article.isBookmarked ? l10n.newsRemovedBookmark : l10n.newsBookmarked,
            active: article.isBookmarked,
            onTap: () {
              final nextBookmarked = !article.isBookmarked;
              state.toggleBookmark(article.id);
              AppToast.show(
                context,
                nextBookmarked ? l10n.newsBookmarked : l10n.newsRemovedBookmark,
                tone: AppToastTone.success,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(
              height: 216,
              width: double.infinity,
              child: NetworkPhoto(
                url: AppPhotos.forNewsId(article.id),
                height: 216,
                width: double.infinity,
                fallbackIcon: article.icon,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          Text(AppFormatters.dateShort(article.date, lang), style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.tinyGap),
          Text(article.title.of(lang), style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.cardPadding),
          Text(
            article.body.of(lang),
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
