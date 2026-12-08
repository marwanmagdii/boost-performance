import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/boost_contact_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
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

    final (catLabel, catColor) = switch (article.category) {
      NewsCategory.offers => (l10n.newsCatOffers, AppPrimitives.turboRed500),
      NewsCategory.tips => (l10n.newsCatTips, AppColors.primary),
      NewsCategory.serviceCenter => (l10n.newsCatServiceCenter, AppColors.ink),
    };

    // Parse body into paragraphs & bullet highlights
    final lines = article.body
        .of(lang)
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final bullets = lines.where((l) => l.startsWith('•')).map((l) => l.substring(1).trim()).toList();
    final paragraphs = lines.where((l) => !l.startsWith('•')).toList();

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
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.outerPadding,
          AppSpacing.cardPadding,
          AppSpacing.outerPadding,
          AppSpacing.sectionGapLarge,
        ),
        children: [
          // 1. Editorial Hero Card with Category Pill & Scrim
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SizedBox(
              height: 236,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkPhoto(
                    url: AppPhotos.forNewsId(article.id),
                    height: 236,
                    width: double.infinity,
                    fallbackIcon: article.icon,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(gradient: AppScrims.photoBottomUp),
                  ),
                  PositionedDirectional(
                    start: 16,
                    end: 16,
                    bottom: 14,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: catColor,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            catLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            AppFormatters.dateShort(article.date, lang),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          // 2. Headline
          Text(
            article.title.of(lang),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.3,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: AppSpacing.headingToContent),

          // 3. Publisher Byline Strip
          Row(
            children: [
              const Rw2haLogo(size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Boost Performance',
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded, size: 15, color: AppColors.primary),
                      ],
                    ),
                    Text(
                      '@boost_performance11 • ${isAr ? 'مصر الجديدة' : 'Heliopolis, Cairo'}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.commonShare,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: article.title.of(lang)));
                  AppToast.show(context, l10n.commonCopied, tone: AppToastTone.success);
                },
                icon: const Icon(Icons.share_outlined, color: AppColors.textMuted),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          // 4. Lead Summary Callout
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.primary.withOpacity(0.18)),
            ),
            child: Text(
              article.summary.of(lang),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          // 5. Editorial Paragraphs
          for (final p in paragraphs) ...[
            Text(
              p,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.text,
                height: 1.65,
              ),
            ),
            const SizedBox(height: AppSpacing.headingToContent),
          ],

          // 6. Structured Offer / Key Highlights Card
          if (bullets.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'تفاصيل العرض والمزايا' : 'Offer & Key Highlights',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: AppSpacing.headingToContent),
                  for (int i = 0; i < bullets.length; i++) ...[
                    if (i > 0) const Divider(height: AppSpacing.cardPadding),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryTint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, size: 14, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            bullets[i],
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],

          // 7. Action CTAs (Book Now / Shop)
          Row(
            children: [
              Expanded(
                child: AppPrimaryButton(
                  label: isAr ? 'احجز العرض الآن' : 'Book This Offer',
                  icon: Icons.calendar_today_rounded,
                  onPressed: () => context.push('/book-service'),
                ),
              ),
              const SizedBox(width: AppSpacing.buttonGap),
              Expanded(
                child: AppSecondaryButton(
                  label: isAr ? 'تصفح المتجر' : 'Open Shop',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => context.go('/shop'),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // 8. Direct Branch Contact Card (Logo + Green WhatsApp + 2-Number Picker)
          const BoostContactCard(),
        ],
      ),
    );
  }
}
