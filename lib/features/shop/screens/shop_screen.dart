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
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';
import '../widgets/product_artwork.dart';

enum _ShopSort { featured, priceLowHigh, priceHighLow }

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const int _pageSize = 6;

  final TextEditingController _searchController = TextEditingController();
  ProductCategory? _selectedCategory;
  String _query = '';
  _ShopSort _sort = _ShopSort.featured;
  bool _onlyFitsCar = false;
  bool _onlyInStock = false;
  bool _onlyFavorites = false;
  int _visibleLimit = _pageSize;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, ProductCategory? cat) {
    return switch (cat) {
      null => l10n.shopCatAll,
      ProductCategory.oil => l10n.shopCatOil,
      ProductCategory.filters => l10n.shopCatFilters,
      ProductCategory.brakes => l10n.shopCatBrakes,
      ProductCategory.tires => l10n.shopCatTires,
      ProductCategory.accessories => l10n.shopCatAccessories,
    };
  }

  List<ProductModel> _applyFilters(
    AppState state, {
    required ProductCategory? category,
    required String query,
    required _ShopSort sort,
    required bool onlyFitsCar,
    required bool onlyInStock,
    required bool onlyFavorites,
  }) {
    final activeCar = state.activeCar;
    final list = state.products.where((p) {
      if (category != null && p.category != category) return false;
      if (onlyFitsCar && !p.fitsCar(activeCar)) return false;
      if (onlyInStock && p.isSoldOut) return false;
      if (onlyFavorites && !state.isFavorite(p.id)) return false;
      if (query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        return p.name.en.toLowerCase().contains(q) ||
            p.name.ar.contains(q) ||
            p.benefit.en.toLowerCase().contains(q) ||
            p.benefit.ar.contains(q);
      }
      return true;
    }).toList();

    if (sort == _ShopSort.priceLowHigh) {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (sort == _ShopSort.priceHighLow) {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  void _openFilterSheet(BuildContext context, AppState state) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    var tempSort = _sort;
    var tempFits = _onlyFitsCar;
    var tempStock = _onlyInStock;

    showAppBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = Theme.of(ctx);
            final previewCount = _applyFilters(
              state,
              category: _selectedCategory,
              query: _query,
              sort: tempSort,
              onlyFitsCar: tempFits,
              onlyInStock: tempStock,
              onlyFavorites: _onlyFavorites,
            ).length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isAr ? 'تصفية وترتيب' : 'Filter & Sort',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setModalState(() {
                        tempSort = _ShopSort.featured;
                        tempFits = false;
                        tempStock = false;
                      }),
                      child: Text(isAr ? 'إعادة ضبط' : 'Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.headingToContent),
                Text(isAr ? 'الترتيب' : 'Sort by', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.elementGap),
                Wrap(
                  spacing: AppSpacing.elementGap,
                  runSpacing: AppSpacing.elementGap,
                  children: [
                    ChoiceChip(
                      label: Text(isAr ? 'المميزة' : 'Featured'),
                      selected: tempSort == _ShopSort.featured,
                      onSelected: (_) => setModalState(() => tempSort = _ShopSort.featured),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'الأقل سعراً' : 'Price: Low to High'),
                      selected: tempSort == _ShopSort.priceLowHigh,
                      onSelected: (_) => setModalState(() => tempSort = _ShopSort.priceLowHigh),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'الأعلى سعراً' : 'Price: High to Low'),
                      selected: tempSort == _ShopSort.priceHighLow,
                      onSelected: (_) => setModalState(() => tempSort = _ShopSort.priceHighLow),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.sectionGap),
                SwitchListTile(
                  value: tempFits,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setModalState(() => tempFits = v);
                  },
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'مناسب لعربيتي فقط' : 'Fits my car only'),
                ),
                SwitchListTile(
                  value: tempStock,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setModalState(() => tempStock = v);
                  },
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'المتوفر فقط' : 'In stock only'),
                ),
                const SizedBox(height: AppSpacing.cardPadding),
                // Live result count on Apply button
                AppPrimaryButton(
                  label: isAr ? 'عرض $previewCount منتج' : 'Show $previewCount items',
                  onPressed: () {
                    setState(() {
                      _sort = tempSort;
                      _onlyFitsCar = tempFits;
                      _onlyInStock = tempStock;
                      _visibleLimit = _pageSize;
                    });
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final state = context.watch<AppState>();
    final activeCar = state.activeCar;

    final filtered = _applyFilters(
      state,
      category: _selectedCategory,
      query: _query,
      sort: _sort,
      onlyFitsCar: _onlyFitsCar,
      onlyInStock: _onlyInStock,
      onlyFavorites: _onlyFavorites,
    );
    final visibleItems = filtered.take(_visibleLimit).toList();
    final remainingCount = filtered.length - visibleItems.length;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        title: l10n.shopTitle,
        subtitle: isAr ? '${filtered.length} منتج متاح' : '${filtered.length} curated items',
        isScrolled: isScrolled,
        actions: [
          AppTopBarAction(
            icon: Icons.tune_rounded,
            semanticLabel: isAr ? 'تصفية وترتيب' : 'Filter & Sort',
            active: _sort != _ShopSort.featured || _onlyFitsCar || _onlyInStock,
            onTap: () => _openFilterSheet(context, state),
          ),
          AppTopBarAction(
            icon: Icons.shopping_bag_outlined,
            semanticLabel: l10n.cartTitle,
            badgeCount: state.cartCount,
            onTap: () => context.push('/shop/cart'),
          ),
        ],
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          // Single obvious SearchBar + 3 quick filter chips underneath
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.outerPadding,
                AppSpacing.cardPadding,
                AppSpacing.outerPadding,
                AppSpacing.headingToContent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchBar(
                    controller: _searchController,
                    hintText: l10n.shopSearchHint,
                    leading: const Padding(
                      padding: EdgeInsetsDirectional.only(start: AppSpacing.microGap),
                      child: Icon(Icons.search_rounded, size: AppIconSize.md, color: AppColors.textMuted),
                    ),
                    trailing: _query.isNotEmpty
                        ? [
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: AppIconSize.md),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                  _visibleLimit = _pageSize;
                                });
                              },
                            ),
                          ]
                        : null,
                    onChanged: (v) => setState(() {
                      _query = v;
                      _visibleLimit = _pageSize;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.elementGap),
                  // 3 Quick Filter Chips directly under search bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: Text(isAr ? 'مناسب لعربيتي' : 'Fits my car'),
                          selected: _onlyFitsCar,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _onlyFitsCar = v;
                              _visibleLimit = _pageSize;
                            });
                          },
                        ),
                        const SizedBox(width: AppSpacing.elementGap),
                        FilterChip(
                          label: Text(isAr ? 'متوفر الآن' : 'In stock'),
                          selected: _onlyInStock,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _onlyInStock = v;
                              _visibleLimit = _pageSize;
                            });
                          },
                        ),
                        const SizedBox(width: AppSpacing.elementGap),
                        FilterChip(
                          label: Text(isAr ? 'المفضلة' : 'Saved'),
                          selected: _onlyFavorites,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _onlyFavorites = v;
                              _visibleLimit = _pageSize;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.elementGap),
                  // Category Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in [null, ...ProductCategory.values])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                            child: ChoiceChip(
                              label: Text(_categoryLabel(l10n, cat)),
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
                ],
              ),
            ),
          ),

          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                message: l10n.shopEmptySearch,
                actionLabel: l10n.shopClearFilters,
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                    _selectedCategory = null;
                    _sort = _ShopSort.featured;
                    _onlyFitsCar = false;
                    _onlyInStock = false;
                    _onlyFavorites = false;
                    _visibleLimit = _pageSize;
                  });
                },
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.outerPadding,
                AppSpacing.microGap,
                AppSpacing.outerPadding,
                AppSpacing.cardPadding,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  mainAxisSpacing: AppSpacing.headingToContent,
                  crossAxisSpacing: AppSpacing.headingToContent,
                  mainAxisExtent: 304,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = visibleItems[index];
                    final variant = product.variants.first;
                    final qtyInCart = state.cart
                        .where((c) => c.productId == product.id && c.variantId == variant.id)
                        .fold<int>(0, (sum, c) => sum + c.quantity);
                    return _ProductGridCard(
                      product: product,
                      fitsCar: product.fitsCar(activeCar),
                      isFavorite: state.isFavorite(product.id),
                      qtyInCart: qtyInCart,
                      onFavoriteTap: () => state.toggleFavorite(product.id),
                      onAdd: () => showAddedToCartSheet(
                        context: context,
                        product: product,
                        variant: variant,
                      ),
                      onIncrement: () {
                        HapticFeedback.selectionClick();
                        state.updateCartQty(product.id, variant.id, qtyInCart + 1);
                      },
                      onDecrement: () {
                        HapticFeedback.selectionClick();
                        state.updateCartQty(product.id, variant.id, qtyInCart - 1);
                      },
                      onTap: () => context.push('/shop/product/${product.id}'),
                    );
                  },
                  childCount: visibleItems.length,
                ),
              ),
            ),

            // "Load more" button instead of endless infinite scroll
            if (remainingCount > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.outerPadding,
                    0,
                    AppSpacing.outerPadding,
                    AppSpacing.sectionGap,
                  ),
                  child: AppSecondaryButton(
                    label: isAr
                        ? 'عرض المزيد ($remainingCount متبقي)'
                        : 'Load more ($remainingCount left)',
                    icon: Icons.expand_more_rounded,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _visibleLimit += _pageSize);
                    },
                  ),
                ),
              )
            else
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sectionGap)),
          ],
        ],
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({
    required this.product,
    required this.fitsCar,
    required this.isFavorite,
    required this.qtyInCart,
    required this.onFavoriteTap,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTap,
  });

  final ProductModel product;
  final bool fitsCar;
  final bool isFavorite;
  final int qtyInCart;
  final VoidCallback onFavoriteTap;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: qtyInCart > 0 ? AppColors.primary.withOpacity(0.55) : AppColors.border,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ProductArtwork(
                product: product,
                height: 120,
                radius: 0,
                heroTag: 'product_${product.id}',
              ),
              if (product.isSoldOut)
                PositionedDirectional(
                  bottom: AppSpacing.elementGap,
                  start: AppSpacing.elementGap,
                  child: StatusChip(
                    label: l10n.shopSoldOut,
                    tone: StatusTone.danger,
                    icon: Icons.block_rounded,
                  ),
                )
              else if (fitsCar)
                PositionedDirectional(
                  bottom: AppSpacing.elementGap,
                  start: AppSpacing.elementGap,
                  child: StatusChip(
                    label: l10n.shopFitsMyCar,
                    tone: StatusTone.success,
                  ),
                ),
              PositionedDirectional(
                top: AppSpacing.elementGap,
                end: AppSpacing.elementGap,
                child: PressableScale(
                  haptic: true,
                  onTap: onFavoriteTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withOpacity(0.92),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: AppIconSize.sm,
                      color: isFavorite ? AppPrimitives.turboRed500 : AppColors.ink,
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
                    style: theme.textTheme.titleSmall?.copyWith(height: 1.2),
                  ),
                  const SizedBox(height: AppSpacing.microGap),
                  Text(
                    product.variants.first.label.of(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        AppFormatters.price(product.price, lang),
                        style: AppTheme.tabular(
                          theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (product.oldPrice != null) ...[
                        const SizedBox(width: AppSpacing.tinyGap),
                        Flexible(
                          child: Text(
                            AppFormatters.number(product.oldPrice!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.tabular(
                              theme.textTheme.bodySmall?.copyWith(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.elementGap),
                  if (product.isSoldOut)
                    Container(
                      height: 44,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        l10n.shopSoldOut,
                        style: theme.textTheme.labelSmall?.copyWith(color: AppColors.textMuted),
                      ),
                    )
                  else if (qtyInCart == 0)
                    PressableScale(
                      onTap: onAdd,
                      haptic: true,
                      child: Container(
                        height: 44,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_shopping_cart_rounded, size: AppIconSize.sm, color: Colors.white),
                            const SizedBox(width: AppSpacing.tinyGap),
                            Text(
                              isAr ? 'أضف للسلة' : 'Add',
                              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.primary.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: onDecrement,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                            icon: const Icon(Icons.remove_rounded, size: AppIconSize.sm, color: AppColors.primary),
                          ),
                          Text(
                            '$qtyInCart',
                            style: AppTheme.tabular(
                              theme.textTheme.titleSmall?.copyWith(color: AppColors.primary),
                            ),
                          ),
                          IconButton(
                            onPressed: onIncrement,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                            icon: const Icon(Icons.add_rounded, size: AppIconSize.sm, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
