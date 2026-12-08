import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/added_to_cart_sheet.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';
import '../widgets/product_artwork.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final PageController _galleryController = PageController();
  int _galleryIndex = 0;
  bool _showCartInTopBar = true;
  String? _selectedVariantId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final direction = _scrollController.position.userScrollDirection;
    if (direction == ScrollDirection.reverse && _showCartInTopBar) {
      setState(() => _showCartInTopBar = false);
    } else if (direction == ScrollDirection.forward && !_showCartInTopBar) {
      setState(() => _showCartInTopBar = true);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _galleryController.dispose();
    super.dispose();
  }

  String _categoryEyebrow(ProductCategory cat, bool isAr) {
    return switch (cat) {
      ProductCategory.oil => isAr ? 'أصلي · زيوت المحرك' : 'GENUINE · ENGINE OIL',
      ProductCategory.filters => isAr ? 'أصلي · فلاتر السيارة' : 'GENUINE · FILTERS',
      ProductCategory.brakes => isAr ? 'أصلي · نظام الفرامل' : 'GENUINE · BRAKES',
      ProductCategory.tires => isAr ? 'أصلي · إطارات' : 'GENUINE · TIRES',
      ProductCategory.accessories => isAr ? 'أصلي · إكسسوارات' : 'GENUINE · ACCESSORIES',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final product = state.productById(widget.productId);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (product == null) {
      return Scaffold(
        appBar: AppTopBar(variant: AppTopBarVariant.detail, title: l10n.shopTitle),
        body: EmptyStateView(
          icon: Icons.inventory_2_outlined,
          message: l10n.shopEmptySearch,
          actionLabel: l10n.cartEmptyAction,
          onAction: () => context.go('/shop'),
        ),
      );
    }

    final initialVariant = product.variants.firstWhere(
      (v) => !v.isSoldOut,
      orElse: () => product.variants.first,
    );
    _selectedVariantId ??= initialVariant.id;
    final selectedVariant = product.variants.firstWhere(
      (v) => v.id == _selectedVariantId,
      orElse: () => initialVariant,
    );

    final activePrice = product.price + selectedVariant.priceDelta;
    final activeOldPrice = product.oldPrice != null ? product.oldPrice! + selectedVariant.priceDelta : null;
    final fitsCar = product.fitsCar(state.activeCar);
    final isNotified = state.isNotifiedForProduct(product.id);
    final similarProducts = state.products
        .where((p) => p.category == product.category && p.id != product.id)
        .take(3)
        .toList();
    final topThreeSpecs = product.keySpecs.take(3).toList();
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
            padding: EdgeInsetsDirectional.only(top: topPadding + 56, bottom: 112),
            children: [
              // 1. Studio Hero Gallery with centered dots + crisp white "1 / 4" pill
              SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _galleryController,
                      itemCount: 4,
                      onPageChanged: (i) => setState(() => _galleryIndex = i),
                      itemBuilder: (context, index) {
                        return InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 2.5,
                          child: ProductArtwork(
                            product: product,
                            height: 300,
                            radius: 0,
                            galleryIndex: index,
                            heroTag: index == 0 ? 'product_${product.id}' : null,
                          ),
                        );
                      },
                    ),
                    // Centered high-contrast pill pagination dots (visible on dark & light photos)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: AppSpacing.headingToContent,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.elementGap,
                            vertical: AppSpacing.tinyGap,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ink.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(4, (i) {
                              final active = i == _galleryIndex;
                              return AnimatedContainer(
                                duration: disableAnimations ? Duration.zero : AppDurations.small,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: active ? 20 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: active ? Colors.white : Colors.white.withOpacity(0.45),
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                    // White "1 / 4" pill counter at bottom-end (LTR forced so it always reads 1 / 4)
                    PositionedDirectional(
                      bottom: AppSpacing.headingToContent,
                      end: AppSpacing.outerPadding,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.headingToContent,
                          vertical: AppSpacing.microGap,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          boxShadow: AppShadows.soft,
                        ),
                        child: Text(
                          '${_galleryIndex + 1} / 4',
                          textDirection: TextDirection.ltr,
                          style: AppTheme.tabular(
                            theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. 4-Column Equal-Width Rounded Thumbnail Strip
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.outerPadding,
                  AppSpacing.headingToContent,
                  AppSpacing.outerPadding,
                  0,
                ),
                child: Row(
                  children: List.generate(4, (index) {
                    final selected = index == _galleryIndex;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: index == 3 ? 0 : AppSpacing.elementGap,
                        ),
                        child: PressableScale(
                          haptic: true,
                          onTap: () => _galleryController.animateToPage(
                            index,
                            duration: AppDurations.small,
                            curve: AppCurves.enter,
                          ),
                          child: AnimatedContainer(
                            duration: disableAnimations ? Duration.zero : AppDurations.small,
                            height: 64,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: selected ? AppColors.ink : AppColors.border,
                                width: selected ? 1.8 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.md - 1.5),
                              child: ProductArtwork(
                                product: product,
                                height: 64,
                                radius: 0,
                                galleryIndex: index,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // 3. Editorial Product Body (Eyebrow -> 2-Col Title & Price -> Rating -> 3-Col KPIs -> Variants -> Shipping)
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Eyebrow + fit badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _categoryEyebrow(product.category, isAr),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.textMuted,
                              letterSpacing: isAr ? 0 : 1.1,
                            ),
                          ),
                        ),
                        if (fitsCar)
                          StatusChip(label: l10n.shopFitsMyCar, tone: StatusTone.success)
                        else if (product.isSoldOut)
                          StatusChip(
                            label: l10n.shopSoldOut,
                            tone: StatusTone.danger,
                            icon: Icons.block_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.elementGap),

                    // 2-Column Title + Price Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name.of(lang),
                                style: theme.textTheme.headlineSmall?.copyWith(height: 1.15),
                              ),
                              const SizedBox(height: AppSpacing.microGap),
                              Text(
                                product.benefit.of(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.headingToContent),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppFormatters.price(activePrice, lang),
                              style: AppTheme.tabular(
                                theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (activeOldPrice != null)
                              Text(
                                AppFormatters.price(activeOldPrice, lang),
                                style: AppTheme.tabular(
                                  theme.textTheme.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              )
                            else
                              Text(l10n.shopVatIncluded, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.cardPadding),

                    // 3-Column Horizontal KPI Spec Cards (matching reference)
                    if (topThreeSpecs.isNotEmpty)
                      Row(
                        children: List.generate(topThreeSpecs.length, (i) {
                          final spec = topThreeSpecs[i];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: i == topThreeSpecs.length - 1 ? 0 : AppSpacing.elementGap,
                              ),
                              child: AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.elementGap,
                                  vertical: AppSpacing.headingToContent,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      spec.value.of(lang),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: AppTheme.tabular(
                                        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.microGap),
                                    Text(
                                      spec.label.of(lang).toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                        letterSpacing: isAr ? 0 : 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

                    const SizedBox(height: AppSpacing.sectionGap),

                    // Variant Selector Header + Active Value + Pill Buttons
                    Row(
                      children: [
                        Text(l10n.shopSelectVariant, style: theme.textTheme.titleSmall),
                        const Spacer(),
                        Text(
                          selectedVariant.label.of(lang),
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.headingToContent),
                    Wrap(
                      spacing: AppSpacing.elementGap,
                      runSpacing: AppSpacing.elementGap,
                      children: product.variants.map((v) {
                        final selected = v.id == selectedVariant.id;
                        final soldOut = v.isSoldOut;
                        return PressableScale(
                          haptic: !soldOut,
                          onTap: soldOut
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedVariantId = v.id);
                                },
                          child: AnimatedContainer(
                            duration: AppDurations.small,
                            constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.cardPadding,
                              vertical: AppSpacing.listRowVertical,
                            ),
                            decoration: BoxDecoration(
                              color: soldOut
                                  ? AppColors.surfaceSubtle
                                  : (selected ? AppColors.ink : AppColors.surface),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: soldOut
                                    ? AppColors.border
                                    : (selected ? AppColors.ink : AppColors.border),
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Text(
                              v.label.of(lang),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: soldOut
                                    ? AppColors.textMuted
                                    : (selected ? Colors.white : AppColors.text),
                                decoration: soldOut ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.cardPadding),

                    // Shipping & Returns Trust Card (matching reference bottom strip)
                    AppCard(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined, size: AppIconSize.lg, color: AppColors.ink),
                          const SizedBox(width: AppSpacing.headingToContent),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr ? 'التوصيل خلال 1–2 يوم عمل' : 'Ships in 1–2 business days',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isAr
                                      ? 'شحن مجاني فوق 1,500 ج.م · استرجاع خلال 14 يوم'
                                      : 'Free shipping over 1,500 EGP · 14-day returns',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Sold-out conversion actions
                    if (product.isSoldOut) ...[
                      const SizedBox(height: AppSpacing.sectionGap),
                      AppPrimaryButton(
                        label: isNotified ? l10n.shopNotified : l10n.shopNotifyMe,
                        icon: isNotified ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                        onPressed: () {
                          state.toggleNotifyMe(product.id);
                          AppToast.show(
                            context,
                            !isNotified ? l10n.shopNotified : l10n.shopNotifyMe,
                            tone: AppToastTone.success,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.buttonGap),
                      AppSecondaryButton(
                        label: l10n.shopOrderAnyway,
                        icon: Icons.schedule_send_rounded,
                        onPressed: () => showAddedToCartSheet(
                          context: context,
                          product: product,
                          variant: selectedVariant,
                          orderAnyway: true,
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.cardPadding),

                    // Collapsible Full Technical Specs
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: ExpansionTile(
                        title: Text(l10n.shopFullSpecs, style: theme.textTheme.titleSmall),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.cardPadding,
                          0,
                          AppSpacing.cardPadding,
                          AppSpacing.cardPadding,
                        ),
                        children: product.fullSpecs.entries.map((e) {
                          return Padding(
                            padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.tinyGap),
                            child: Row(
                              children: [
                                Expanded(child: Text(e.key.of(lang), style: theme.textTheme.bodySmall)),
                                Expanded(
                                  child: Text(
                                    e.value.of(lang),
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    if (similarProducts.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sectionGap),
                      SectionHeader(title: l10n.shopSimilarProducts),
                      const SizedBox(height: AppSpacing.headingToContent),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: similarProducts.map((sim) {
                            return Padding(
                              padding: const EdgeInsetsDirectional.only(end: AppSpacing.headingToContent),
                              child: SizedBox(
                                width: 172,
                                child: AppCard(
                                  padding: const EdgeInsetsDirectional.all(AppSpacing.headingToContent),
                                  onTap: () => context.push('/shop/product/${sim.id}'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ProductArtwork(product: sim, height: 88),
                                      const SizedBox(height: AppSpacing.elementGap),
                                      Text(
                                        sim.name.of(lang),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.microGap),
                                      Text(
                                        AppFormatters.price(sim.price, lang),
                                        style: AppTheme.tabular(theme.textTheme.bodySmall?.copyWith(
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w700,
                                        )),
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
                  ],
                ),
              ),
            ],
          ),

          // Clean Light Header Bar (matching reference: Circular Back · Centered "R W 2 H A" · Circular Bag + Badge)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.dark,
              child: Container(
                height: topPadding + 56,
                padding: EdgeInsetsDirectional.only(
                  top: topPadding,
                  start: AppSpacing.outerPadding - 4,
                  end: AppSpacing.outerPadding - 4,
                ),
                color: AppColors.background.withOpacity(0.95),
                child: Row(
                  children: [
                    _LightHeaderCircleButton(
                      icon: isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                      forceLtr: true,
                      semanticLabel: l10n.commonBack,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const Expanded(
                      child: Text(
                        'R W 2 H A',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      duration: disableAnimations ? Duration.zero : AppDurations.headerShow,
                      opacity: _showCartInTopBar ? 1 : 0,
                      child: IgnorePointer(
                        ignoring: !_showCartInTopBar,
                        child: _LightHeaderCircleButton(
                          icon: Icons.shopping_bag_outlined,
                          semanticLabel: l10n.cartTitle,
                          badgeCount: state.cartCount,
                          onTap: () => context.push('/shop/cart'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Sticky Thumb-Zone Add-to-Cart CTA
          if (!product.isSoldOut)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: AppPrimaryButton(
                    label: '${l10n.shopAddToCart} · ${AppFormatters.price(activePrice, lang)}',
                    icon: Icons.add_shopping_cart_rounded,
                    onPressed: () => showAddedToCartSheet(
                      context: context,
                      product: product,
                      variant: selectedVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LightHeaderCircleButton extends StatelessWidget {
  const _LightHeaderCircleButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.badgeCount,
    this.forceLtr = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: PressableScale(
        haptic: true,
        onTap: onTap,
        child: SizedBox(
          width: AppSpacing.minTapTarget,
          height: AppSpacing.minTapTarget,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  icon,
                  textDirection: forceLtr ? TextDirection.ltr : null,
                  size: AppIconSize.md,
                  color: AppColors.ink,
                ),
              ),
              if (badgeCount != null && badgeCount! > 0)
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Center(
                      child: Text(
                        badgeCount! > 99 ? '99+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
