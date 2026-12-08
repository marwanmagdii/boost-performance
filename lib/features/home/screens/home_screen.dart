import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/added_to_cart_sheet.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/social_links_row.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';
import '../../garage/widgets/maintenance_detail_sheet.dart';
import '../../garage/widgets/odometer_sheet.dart';
import '../../garage/widgets/upcoming_maintenance_card.dart';
import '../../shop/widgets/product_artwork.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _userRating = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final activeCar = state.activeCar;
    final bestSellers = state.products.where((p) => !p.isSoldOut).take(6).toList();
    final offersAndNews = state.news.take(4).toList();
    final greetingText = isAr ? 'أهلاً، ${state.userNameAr}' : 'Hello, ${state.userName}';

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        isScrolled: isScrolled,
        leadingWidget: const Rw2haLogo(size: 36),
        title: 'Boost Performance',
        subtitle: greetingText,
        actions: [
          AppTopBarAction(
            icon: Icons.notifications_outlined,
            semanticLabel: l10n.notificationsTitle,
            badgeCount: state.unreadNotificationsCount,
            onTap: () => context.push('/notifications'),
          ),
          AppTopBarAction(
            icon: Icons.shopping_bag_outlined,
            semanticLabel: l10n.cartTitle,
            badgeCount: state.cartCount,
            onTap: () => context.push('/shop/cart'),
          ),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.outerPadding,
          AppSpacing.cardPadding,
          AppSpacing.outerPadding,
          AppSpacing.sectionGap,
        ),
        children: [
          // 1. Horizontal Promo Banner with gradient scrim
          const _HorizontalAdsBanner(),

          if (state.hasUnfinishedCheckout) ...[
            const SizedBox(height: AppSpacing.cardPadding),
            AppCard(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.listRowVertical,
              ),
              onTap: () => context.push('/shop/checkout'),
              child: Row(
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: AppIconSize.md, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.headingToContent),
                  Expanded(child: Text(l10n.homeUnfinishedCheckout, style: theme.textTheme.bodyMedium)),
                  Text(
                    l10n.homeResumeCheckout,
                    style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],

          // 2. Active Car Maintenance (Red / Yellow / Green states) & Odometer
          const SizedBox(height: AppSpacing.sectionGap),
          if (activeCar == null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.homeNoCarTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.cardPadding),
                  AppPrimaryButton(
                    label: l10n.homeNoCarAction,
                    icon: Icons.add_rounded,
                    onPressed: () => context.push('/garage/car/new'),
                  ),
                ],
              ),
            )
          else ...[
            UpcomingMaintenanceCard(
              car: activeCar,
              items: state.maintenanceForCar(activeCar.id),
              onAddTap: () => context.go('/garage'),
              onItemTap: (item) {
                showAppBottomSheet<void>(
                  context: context,
                  builder: (_) => MaintenanceDetailSheet(item: item, car: activeCar),
                );
              },
            ),
            const SizedBox(height: AppSpacing.headingToContent),
            AppCard(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.listRowVertical,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(Icons.speed_rounded, color: AppColors.ink, size: AppIconSize.md),
                  ),
                  const SizedBox(width: AppSpacing.headingToContent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? 'إجمالي العداد' : 'Total Odometer',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          l10n.commonKmValue(AppFormatters.number(activeCar.odometerKm)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.tabular(
                            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.headingToContent),
                  AppPrimaryButton(
                    label: isAr ? 'تحديث' : 'Update',
                    icon: Icons.edit_road_rounded,
                    expand: false,
                    onPressed: () {
                      showAppBottomSheet<bool>(
                        context: context,
                        builder: (_) => OdometerUpdateSheet(car: activeCar),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],

          // 3. Categories Horizontal Strip
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(
            title: isAr ? 'التصنيفات' : 'Categories',
            actionLabel: isAr ? 'الكل' : 'See all',
            onActionTap: () => context.go('/shop'),
          ),
          const SizedBox(height: AppSpacing.elementGap),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ProductCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.elementGap),
              itemBuilder: (context, index) {
                final cat = ProductCategory.values[index];
                final meta = _categoryMeta(cat, l10n);
                return AppCard(
                  onTap: () => context.go('/shop'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.headingToContent,
                    vertical: AppSpacing.elementGap,
                  ),
                  child: SizedBox(
                    width: 76,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Icon(meta.icon, color: AppColors.ink, size: AppIconSize.md),
                        ),
                        const SizedBox(height: AppSpacing.tinyGap),
                        Text(
                          meta.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(color: AppColors.text),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 4. Best Sellers Horizontal Strip
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(
            title: isAr ? 'الأكثر مبيعاً' : 'Best Sellers',
            actionLabel: isAr ? 'تسوق' : 'Shop',
            onActionTap: () => context.go('/shop'),
          ),
          const SizedBox(height: AppSpacing.elementGap),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: bestSellers.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.headingToContent),
              itemBuilder: (context, index) {
                final product = bestSellers[index];
                final variant = product.variants.first;
                return SizedBox(
                  width: 164,
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    onTap: () => context.push('/shop/product/${product.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ProductArtwork(
                              product: product,
                              height: 112,
                              radius: 0,
                            ),
                            PositionedDirectional(
                              top: AppSpacing.elementGap,
                              end: AppSpacing.elementGap,
                              child: PressableScale(
                                haptic: true,
                                onTap: () => state.toggleFavorite(product.id),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface.withOpacity(0.92),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    state.isFavorite(product.id)
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: AppIconSize.sm,
                                    color: state.isFavorite(product.id)
                                        ? AppPrimitives.turboRed500
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(AppSpacing.headingToContent),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name.of(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(height: 1.25),
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        AppFormatters.price(product.price, lang),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.tabular(
                                          theme.textTheme.titleSmall?.copyWith(
                                            color: AppColors.text,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    PressableScale(
                                      haptic: true,
                                      onTap: () => showAddedToCartSheet(
                                        context: context,
                                        product: product,
                                        variant: variant,
                                      ),
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: AppColors.ink,
                                          borderRadius: BorderRadius.circular(AppRadius.sm),
                                        ),
                                        child: const Icon(
                                          Icons.add_rounded,
                                          color: Colors.white,
                                          size: AppIconSize.sm,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 5. Quick Services & Records
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(title: isAr ? 'خدمات سريعة' : 'Quick Access'),
          const SizedBox(height: AppSpacing.elementGap),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _QuickServiceRow(
                  icon: Icons.calendar_month_rounded,
                  title: l10n.bookTitle,
                  subtitle: isAr
                      ? 'احجز صيانة دورية في أقرب فرع Boost Performance'
                      : 'Schedule service at your nearest Boost Performance branch',
                  isRtl: isRtl,
                  onTap: () => context.push('/book-service'),
                ),
                const Divider(height: 1),
                _QuickServiceRow(
                  icon: Icons.receipt_long_rounded,
                  title: l10n.invoicesTitle,
                  subtitle: isAr ? 'فواتير الصيانة والمتجر بالتفصيل' : 'View all service & shop invoices',
                  isRtl: isRtl,
                  onTap: () => context.push('/invoices'),
                ),
                const Divider(height: 1),
                _QuickServiceRow(
                  icon: Icons.description_rounded,
                  title: l10n.documentsTitle,
                  subtitle: isAr
                      ? 'تذكيرات الرخصة والتأمين والفحص الفني'
                      : 'License, insurance & inspection reminders',
                  isRtl: isRtl,
                  onTap: () => context.push('/documents'),
                ),
              ],
            ),
          ),

          // 6. Boost Performance Service Rating Card (interactive stars + verified score)
          const SizedBox(height: AppSpacing.sectionGap),
          _HomeRatingCard(
            isAr: isAr,
            userRating: _userRating,
            onRate: (stars) {
              HapticFeedback.lightImpact();
              setState(() => _userRating = stars);
              AppToast.show(
                context,
                isAr ? 'شكراً لتقييمك ($stars/5) لمركز Boost Performance' : 'Thanks for rating Boost Performance ($stars/5)',
                tone: AppToastTone.success,
              );
            },
          ),

          // 7. Boost Performance Service Center Contact Card (Address, Hours, WhatsApp, Call)
          const SizedBox(height: AppSpacing.cardPadding),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.garageContactTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.headingToContent),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, size: AppIconSize.sm, color: AppColors.textMuted),
                    const SizedBox(width: AppSpacing.elementGap),
                    Expanded(child: Text(l10n.garageContactAddress, style: theme.textTheme.bodyMedium)),
                  ],
                ),
                const SizedBox(height: AppSpacing.tinyGap),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.access_time_rounded, size: AppIconSize.sm, color: AppColors.textMuted),
                    const SizedBox(width: AppSpacing.elementGap),
                    Expanded(child: Text(l10n.garageContactHours, style: theme.textTheme.bodySmall)),
                  ],
                ),
                const SizedBox(height: AppSpacing.cardPadding),
                Row(
                  children: [
                    Expanded(
                      child: PressableScale(
                        haptic: true,
                        onTap: () => AppToast.show(
                          context,
                          l10n.garageContactWhatsappToast,
                          tone: AppToastTone.success,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.cardPadding,
                            vertical: AppSpacing.listRowVertical,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/social/whatsapp_green.png',
                                width: 20,
                                height: 20,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: AppSpacing.elementGap),
                              Text(
                                l10n.garageContactWhatsapp,
                                style: theme.textTheme.labelLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.buttonGap),
                    Expanded(
                      child: AppSecondaryButton(
                        label: l10n.garageContactCall,
                        icon: Icons.phone_outlined,
                        onPressed: () => AppToast.show(context, l10n.garageContactCallToast),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 8. Social Media Strip
          const SizedBox(height: AppSpacing.cardPadding),
          const SocialLinksRow(),

          // 8. Offers & News Horizontal Strip
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(
            title: l10n.homeOffersAndNews,
            actionLabel: l10n.homeSeeAll,
            onActionTap: () => context.push('/news'),
          ),
          const SizedBox(height: AppSpacing.elementGap),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: offersAndNews.map((article) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.headingToContent),
                  child: SizedBox(
                    width: 248,
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      onTap: () => context.push('/news/${article.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 112,
                            width: double.infinity,
                            child: NetworkPhoto(
                              url: AppPhotos.forNewsId(article.id),
                              height: 112,
                              width: double.infinity,
                              fallbackIcon: article.icon,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.all(AppSpacing.headingToContent),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article.title.of(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.microGap),
                                Text(
                                  article.summary.of(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  ({IconData icon, String label}) _categoryMeta(
    ProductCategory cat,
    AppLocalizations l10n,
  ) {
    return switch (cat) {
      ProductCategory.oil => (icon: Icons.oil_barrel_rounded, label: l10n.shopCatOil),
      ProductCategory.filters => (icon: Icons.air_rounded, label: l10n.shopCatFilters),
      ProductCategory.brakes => (icon: Icons.album_rounded, label: l10n.shopCatBrakes),
      ProductCategory.tires => (icon: Icons.tire_repair_rounded, label: l10n.shopCatTires),
      ProductCategory.accessories => (icon: Icons.build_circle_outlined, label: l10n.shopCatAccessories),
    };
  }
}

class _HomeRatingCard extends StatelessWidget {
  const _HomeRatingCard({
    required this.isAr,
    required this.userRating,
    required this.onRate,
  });

  final bool isAr;
  final int userRating;
  final ValueChanged<int> onRate;

  static const _reviews = [
    (
      nameAr: 'أحمد سامي',
      nameEn: 'Ahmed Samy',
      carAr: 'كيا سبورتاج · غيار زيت وفحص',
      carEn: 'Kia Sportage · Oil & Check',
      stars: 5,
      dateAr: 'منذ يومين',
      dateEn: '2 days ago',
      commentAr: 'الخدمة سريعة جداً والمكان نظيف والفني شرحلي حالة الفرامل والزيت بالتفصيل.',
      commentEn: 'Fast service, spotless workshop, and the technician walked me through brake & oil health clearly.',
    ),
    (
      nameAr: 'سارة محمود',
      nameEn: 'Sara Mahmoud',
      carAr: 'هيونداي إلنترا · تيل فرامل',
      carEn: 'Hyundai Elantra · Brake Pads',
      stars: 5,
      dateAr: 'منذ 5 أيام',
      dateEn: '5 days ago',
      commentAr: 'الأسعار واضحة من البداية بدون أي مصاريف مخفية والتسليم في الموعد بالضبط.',
      commentEn: 'Upfront pricing with zero surprises and the car was ready right on time.',
    ),
    (
      nameAr: 'طارق عادل',
      nameEn: 'Tarek Adel',
      carAr: 'تويوتا كورولا · صيانة دورية',
      carEn: 'Toyota Corolla · Periodic Service',
      stars: 4,
      dateAr: 'منذ أسبوع',
      dateEn: '1 week ago',
      commentAr: 'قطع غيار أصلية وفاتورة إلكترونية على التطبيق فوراً. ممتازين في فرع التجمع.',
      commentEn: 'Genuine parts and instant digital invoice in the app. Great team at New Cairo branch.',
    ),
  ];

  void _openAllReviewsSheet(BuildContext context) {
    final theme = Theme.of(context);
    showAppBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isAr ? 'آراء عملاء Boost Performance' : 'Boost Performance Customer Reviews',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const Icon(Icons.star_rounded, size: AppIconSize.sm, color: Color(0xFFD99A00)),
                const SizedBox(width: AppSpacing.microGap),
                Text(
                  '4.9 (1,248)',
                  style: AppTheme.tabular(theme.textTheme.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardPadding),
            for (int i = 0; i < _reviews.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.sectionGap),
              _ReviewItemTile(review: _reviews[i], isAr: isAr),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'تقييم عملاء Boost Performance' : 'Boost Performance Customer Rating',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAr ? 'بناءً على 1,248 زيارة صيانة موثقة' : 'Based on 1,248 verified service visits',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.headingToContent,
                  vertical: AppSpacing.tinyGap,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: AppIconSize.sm, color: Color(0xFFD99A00)),
                    const SizedBox(width: AppSpacing.microGap),
                    Text(
                      '4.9',
                      style: AppTheme.tabular(
                        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.sectionGap),
          // Recent customer reviews & comments preview
          _ReviewItemTile(review: _reviews[0], isAr: isAr),
          const Divider(height: AppSpacing.cardPadding),
          _ReviewItemTile(review: _reviews[1], isAr: isAr),
          const SizedBox(height: AppSpacing.headingToContent),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => _openAllReviewsSheet(context),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 36)),
              child: Text(isAr ? 'عرض كل التقييمات والتعليقات' : 'See all reviews & comments'),
            ),
          ),
          const Divider(height: AppSpacing.cardPadding),
          // Interactive user rating row
          Row(
            children: [
              Expanded(
                child: Text(
                  userRating > 0
                      ? (isAr ? 'تقييمك لآخر زيارة:' : 'Your rating:')
                      : (isAr ? 'قيّم آخر زيارة صيانة:' : 'Rate your last visit:'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final starNum = i + 1;
                  final filled = starNum <= userRating;
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () => onRate(starNum),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        filled ? Icons.star_rounded : Icons.star_border_rounded,
                        size: AppIconSize.lg,
                        color: filled ? const Color(0xFFD99A00) : AppColors.textMuted,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewItemTile extends StatelessWidget {
  const _ReviewItemTile({required this.review, required this.isAr});

  final ({
    String nameAr,
    String nameEn,
    String carAr,
    String carEn,
    int stars,
    String dateAr,
    String dateEn,
    String commentAr,
    String commentEn,
  }) review;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = isAr ? review.nameAr : review.nameEn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: Text(
                  name.characters.first,
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.ink),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.elementGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.labelMedium),
                  Text(
                    isAr ? review.carAr : review.carEn,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < review.stars ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 13,
                      color: const Color(0xFFD99A00),
                    ),
                  ),
                ),
                Text(
                  isAr ? review.dateAr : review.dateEn,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.tinyGap),
        Text(
          isAr ? review.commentAr : review.commentEn,
          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.text),
        ),
      ],
    );
  }
}

class _QuickServiceRow extends StatelessWidget {
  const _QuickServiceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isRtl,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isRtl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: AppColors.ink, size: AppIconSize.md),
            ),
            const SizedBox(width: AppSpacing.headingToContent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.elementGap),
            // Explicitly force visual direction: LEFT (<) in Arabic RTL, RIGHT (>) in English LTR
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              textDirection: TextDirection.ltr,
              color: AppColors.textMuted,
              size: AppIconSize.md,
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalAdsBanner extends StatefulWidget {
  const _HorizontalAdsBanner();

  @override
  State<_HorizontalAdsBanner> createState() => _HorizontalAdsBannerState();
}

class _HorizontalAdsBannerState extends State<_HorizontalAdsBanner> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  int _page = 0;

  static const _ads = [
    (
      tag: LocalizedText(ar: 'بوست فرايداي', en: 'Boost Friday'),
      title: LocalizedText(ar: 'كاليبرات 3M العاكسة 6 ألوان + غسيل وسيشن تصوير مجاني', en: '3M Reflective Brembo & AMG Calipers + Free Wash & Photoshoot'),
      subtitle: LocalizedText(ar: 'بديل آمن ومقاوم للحرارة للرش • 01101179922', en: 'Heat-resistant 3M American reflective finish • 01101179922'),
      photoUrl: AppPhotos.bannerService,
      route: '/book-service',
      isPrimaryTag: true,
    ),
    (
      tag: LocalizedText(ar: 'خصم 30% بودي كيت', en: '30% Off Body Kits'),
      title: LocalizedText(ar: 'قسم البودي كيت + ليدات 130W بـ 2,550 ج.م وشاشات XMAX', en: 'Body Kits 30% Off • 130W LEDs 2,550 EGP • XMAX Screens'),
      subtitle: LocalizedText(ar: 'شحن لجميع محافظات مصر • ضمان سنة', en: 'Nationwide shipping across Egypt • 1-year warranty'),
      photoUrl: AppPhotos.bannerParts,
      route: '/shop',
      isPrimaryTag: false,
    ),
    (
      tag: LocalizedText(ar: 'مكافآت Boost Club', en: 'Boost Club VIP'),
      title: LocalizedText(ar: 'أفلام حماية XPEL وإضاءة GPNE 64 لون مع نقاط فورية', en: 'XPEL PPF & GPNE 64-Color Ambient Lighting + VIP Rewards'),
      subtitle: LocalizedText(ar: '4 زيارات والخامسة غسيل وسيشن تصوير مجاناً', en: '4 styling visits → 5th free wash & pro photoshoot'),
      photoUrl: AppPhotos.bannerRewards,
      route: '/rewards',
      isPrimaryTag: false,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: _ads.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final ad = _ads[index];
              return Padding(
                padding: EdgeInsetsDirectional.only(
                  end: index == _ads.length - 1 ? 0 : AppSpacing.headingToContent,
                ),
                child: PressableScale(
                  onTap: () {
                    if (ad.route == '/book-service') {
                      context.push(ad.route);
                    } else {
                      context.go(ad.route);
                    }
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NetworkPhoto(url: ad.photoUrl, fit: BoxFit.cover),
                        DecoratedBox(
                          decoration: BoxDecoration(gradient: AppScrims.photoStartToEnd),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 0.78,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.elementGap,
                                    vertical: AppSpacing.microGap,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ad.isPrimaryTag
                                        ? AppColors.primary
                                        : AppColors.ink.withOpacity(0.85),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    ad.tag.of(lang),
                                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.elementGap),
                                Text(
                                  ad.title.of(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.microGap),
                                Text(
                                  ad.subtitle.of(lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.elementGap),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_ads.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: disableAnimations ? Duration.zero : AppDurations.small,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.microGap),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.ink : AppColors.border,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            );
          }),
        ),
      ],
    );
  }
}
