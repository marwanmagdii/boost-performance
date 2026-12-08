import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const int _pageSize = 4;
  NewsCategory? _selectedCategory;
  int _visibleLimit = _pageSize;

  String _catLabel(AppLocalizations l10n, NewsCategory? cat) {
    return switch (cat) {
      null => l10n.newsCatAll,
      NewsCategory.offers => l10n.newsCatOffers,
      NewsCategory.tips => l10n.newsCatTips,
      NewsCategory.serviceCenter => l10n.newsCatServiceCenter,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    final articles = state.news
        .where((a) => _selectedCategory == null || a.category == _selectedCategory)
        .toList();
    final featured = articles.where((a) => a.isFeatured).firstOrNull;
    final rest = articles.where((a) => a.id != featured?.id).toList();
    final visibleRest = rest.take(_visibleLimit).toList();
    final remaining = rest.length - visibleRest.length;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.newsTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in [null, ...NewsCategory.values])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                    child: ChoiceChip(
                      label: Text(_catLabel(l10n, cat)),
                      selected: _selectedCategory == cat,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategory = cat;
                          _visibleLimit = _pageSize;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.cardPadding),

          if (articles.isEmpty)
            EmptyStateView(icon: Icons.article_outlined, message: l10n.newsEmptyTitle)
          else ...[
            if (featured != null) ...[
              AppCard(
                elevated: true,
                padding: EdgeInsets.zero,
                onTap: () => context.push('/news/${featured.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 168,
                      width: double.infinity,
                      child: NetworkPhoto(
                        url: AppPhotos.forNewsId(featured.id),
                        height: 168,
                        width: double.infinity,
                        fallbackIcon: featured.icon,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusChip(label: l10n.newsFeatured, tone: StatusTone.info, icon: Icons.star_rounded),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  featured.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  color: featured.isBookmarked ? AppColors.primary : AppColors.textMuted,
                                ),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  state.toggleBookmark(featured.id);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.tinyGap),
                          Text(featured.title.of(lang), style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.tinyGap),
                          Text(featured.summary.of(lang), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
            ],
            for (int i = 0; i < visibleRest.length; i++) ...[
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
                child: StaggeredEntrance(
                  index: i,
                  child: AppCard(
                    onTap: () => context.push('/news/${visibleRest[i].id}'),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SizedBox(
                            width: 72,
                            height: 72,
                            child: NetworkPhoto(
                              url: AppPhotos.forNewsId(visibleRest[i].id),
                              width: 72,
                              height: 72,
                              fallbackIcon: visibleRest[i].icon,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.headingToContent),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(visibleRest[i].title.of(lang), style: theme.textTheme.titleSmall),
                              const SizedBox(height: AppSpacing.microGap),
                              Text(
                                visibleRest[i].summary.of(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.tinyGap),
                              Text(
                                '${_catLabel(l10n, visibleRest[i].category)} • ${AppFormatters.dateShort(visibleRest[i].date, lang)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            visibleRest[i].isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: visibleRest[i].isBookmarked ? AppColors.primary : AppColors.textMuted,
                          ),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            state.toggleBookmark(visibleRest[i].id);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (remaining > 0) ...[
              const SizedBox(height: AppSpacing.elementGap),
              AppSecondaryButton(
                label: isAr ? 'عرض المزيد ($remaining متبقي)' : 'Load more ($remaining left)',
                icon: Icons.expand_more_rounded,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _visibleLimit += _pageSize);
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}
