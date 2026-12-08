import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_progress_bar.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/state/app_state.dart';
import '../widgets/product_artwork.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController = TextEditingController();
  String? _couponError;
  int _shakeTrigger = 0;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon(AppState state) {
    final l10n = AppLocalizations.of(context);
    final check = state.applyCouponCode(_couponController.text);
    setState(() {
      switch (check.result) {
        case CouponValidationResult.valid:
          _couponError = null;
          _couponController.clear();
          AppToast.show(
            context,
            l10n.cartCouponApplied(check.coupon!.code),
            tone: AppToastTone.success,
          );
        case CouponValidationResult.notFound:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrNotFound;
          _shakeTrigger++;
        case CouponValidationResult.expired:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrExpired;
          _shakeTrigger++;
        case CouponValidationResult.alreadyUsed:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrUsed;
          _shakeTrigger++;
        case CouponValidationResult.belowMinimum:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrMin(AppFormatters.number(check.missingAmount));
          _shakeTrigger++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    final subtotal = state.cartSubtotal;
    final remainingForFree = (AppState.freeShippingThreshold - subtotal).clamp(0, AppState.freeShippingThreshold);
    final shippingRatio = (subtotal / AppState.freeShippingThreshold).clamp(0.0, 1.0);

    final suggestedAddon = state.products.where((p) {
      return !p.isSoldOut &&
          p.price <= 500 &&
          !state.cart.any((c) => c.productId == p.id);
    }).firstOrNull;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.cartTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
      ),
      body: state.cart.isEmpty
          ? EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              message: l10n.cartEmptyTitle,
              actionLabel: l10n.cartEmptyAction,
              onAction: () => context.go('/shop'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                    children: [
                      // Free-shipping progress card + 1 suggested add-on
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  remainingForFree == 0
                                      ? Icons.check_circle_rounded
                                      : Icons.local_shipping_outlined,
                                  size: AppIconSize.md,
                                  color: remainingForFree == 0 ? AppColors.success : AppColors.text,
                                ),
                                const SizedBox(width: AppSpacing.elementGap),
                                Expanded(
                                  child: Text(
                                    remainingForFree == 0
                                        ? l10n.cartFreeShippingUnlocked
                                        : l10n.cartFreeShippingProgress(AppFormatters.number(remainingForFree)),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: remainingForFree == 0 ? AppColors.success : AppColors.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.elementGap),
                            AnimatedProgressBar(
                              value: shippingRatio,
                              color: remainingForFree == 0 ? AppColors.success : AppColors.primary,
                            ),
                            if (remainingForFree > 0 && suggestedAddon != null) ...[
                              const Divider(height: AppSpacing.sectionGap),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 44,
                                    child: ProductArtwork(product: suggestedAddon, height: 44, radius: AppRadius.sm),
                                  ),
                                  const SizedBox(width: AppSpacing.headingToContent),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(l10n.cartSuggestedAddon, style: theme.textTheme.bodySmall),
                                        Text(
                                          suggestedAddon.name.of(lang),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.elementGap),
                                  AppSecondaryButton(
                                    label: '+ ${AppFormatters.price(suggestedAddon.price, lang)}',
                                    expand: false,
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      state.addToCart(suggestedAddon.id, suggestedAddon.variants.first.id);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.cardPadding),

                      // Cart items list with qty limit & Undo delete
                      for (final item in state.cart) ...[
                        Builder(
                          builder: (context) {
                            final product = state.productById(item.productId)!;
                            final variant = state.variantById(product, item.variantId)!;
                            final unitPrice = state.unitPriceFor(item);
                            final maxQty = state.maxQtyFor(
                              item.productId,
                              item.variantId,
                              orderAnyway: item.orderAnyway,
                            );

                            return Padding(
                              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
                              child: AppCard(
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 64,
                                          child: ProductArtwork(
                                            product: product,
                                            height: 64,
                                            radius: AppRadius.md,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.headingToContent),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(product.name.of(lang), style: theme.textTheme.titleSmall),
                                              const SizedBox(height: AppSpacing.microGap),
                                              Text(variant.label.of(lang), style: theme.textTheme.bodySmall),
                                              const SizedBox(height: AppSpacing.tinyGap),
                                              Text(
                                                AppFormatters.price(unitPrice * item.quantity, lang),
                                                style: AppTheme.tabular(
                                                  theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: l10n.commonDelete,
                                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textMuted),
                                          onPressed: () {
                                            final undo = state.removeCartItem(item.productId, item.variantId);
                                            AppToast.show(
                                              context,
                                              l10n.commonDeletedUndo(product.name.of(lang)),
                                              actionLabel: l10n.commonUndo,
                                              onAction: undo,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.headingToContent),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: item.quantity >= maxQty
                                              ? Text(
                                                  l10n.shopQtyLimitMessage(maxQty),
                                                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius: BorderRadius.circular(AppRadius.md),
                                            border: Border.all(color: AppColors.border),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                                icon: const Icon(Icons.remove_rounded, size: AppIconSize.sm),
                                                onPressed: () {
                                                  HapticFeedback.selectionClick();
                                                  state.updateCartQty(item.productId, item.variantId, item.quantity - 1);
                                                },
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.elementGap),
                                                child: Text(
                                                  '${item.quantity}',
                                                  style: AppTheme.tabular(theme.textTheme.titleSmall),
                                                ),
                                              ),
                                              IconButton(
                                                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                                icon: Icon(
                                                  Icons.add_rounded,
                                                  size: AppIconSize.sm,
                                                  color: item.quantity >= maxQty
                                                      ? AppColors.textMuted
                                                      : AppColors.text,
                                                ),
                                                onPressed: item.quantity >= maxQty
                                                    ? null
                                                    : () {
                                                        HapticFeedback.selectionClick();
                                                        state.updateCartQty(
                                                          item.productId,
                                                          item.variantId,
                                                          item.quantity + 1,
                                                        );
                                                      },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],

                      const SizedBox(height: AppSpacing.elementGap),

                      // Promo code & points card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.activeCouponCode != null) ...[
                              Row(
                                children: [
                                  StatusChip(
                                    label: state.activeCouponCode!,
                                    tone: StatusTone.success,
                                    icon: Icons.local_offer_rounded,
                                  ),
                                  const SizedBox(width: AppSpacing.elementGap),
                                  Expanded(
                                    child: Text(
                                      state.cartCouponDiscount > 0
                                          ? '-${AppFormatters.price(state.cartCouponDiscount, lang)}'
                                          : l10n.rewardsCouponActive,
                                      style: AppTheme.tabular(
                                        theme.textTheme.labelMedium?.copyWith(color: AppColors.success),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded, size: AppIconSize.md),
                                    tooltip: l10n.commonDelete,
                                    onPressed: state.clearActiveCoupon,
                                  ),
                                ],
                              ),
                            ] else ...[
                              ShakeWidget(
                                shakeTrigger: _shakeTrigger,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _couponController,
                                        textCapitalization: TextCapitalization.characters,
                                        onChanged: (_) {
                                          if (_couponError != null) setState(() => _couponError = null);
                                        },
                                        decoration: InputDecoration(
                                          hintText: l10n.cartPromoHint,
                                          errorText: _couponError,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.elementGap),
                                    AppSecondaryButton(
                                      label: l10n.commonApply,
                                      expand: false,
                                      onPressed: () => _applyCoupon(state),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const Divider(height: AppSpacing.sectionGap),
                            SwitchListTile(
                              value: state.usePointsInCart,
                              onChanged: state.pointsBalance >= 10
                                  ? (v) {
                                      HapticFeedback.selectionClick();
                                      state.toggleUsePoints(v);
                                    }
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.cartUsePoints, style: theme.textTheme.titleSmall),
                              subtitle: Text(
                                state.usePointsInCart
                                    ? l10n.cartPointsDiscount(
                                        state.cartPointsUsed,
                                        AppFormatters.number(state.cartPointsDiscountEgp),
                                      )
                                    : '${AppFormatters.number(state.pointsBalance)} ${l10n.commonPts} (${AppFormatters.price(state.pointsCashValueEgp, lang)})',
                                style: AppTheme.tabular(theme.textTheme.bodySmall),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.cardPadding),

                      // Transparent Order Summary (VAT included)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SummaryRow(
                              label: l10n.cartSubtotal,
                              value: AppFormatters.price(state.cartSubtotal, lang),
                            ),
                            if (state.cartCouponDiscount > 0) ...[
                              const SizedBox(height: AppSpacing.elementGap),
                              _SummaryRow(
                                label: l10n.cartDiscount,
                                value: '-${AppFormatters.price(state.cartCouponDiscount, lang)}',
                                valueColor: AppColors.success,
                              ),
                            ],
                            if (state.cartPointsDiscountEgp > 0) ...[
                              const SizedBox(height: AppSpacing.elementGap),
                              _SummaryRow(
                                label: l10n.cartPointsUsed,
                                value: '-${AppFormatters.price(state.cartPointsDiscountEgp, lang)}',
                                valueColor: AppColors.success,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.elementGap),
                            _SummaryRow(
                              label: l10n.cartShipping,
                              value: state.cartShipping == 0
                                  ? l10n.cartShippingFree
                                  : AppFormatters.price(state.cartShipping, lang),
                              valueColor: state.cartShipping == 0 ? AppColors.success : null,
                            ),
                            const Divider(height: AppSpacing.sectionGap),
                            Row(
                              children: [
                                Expanded(child: Text(l10n.cartTotal, style: theme.textTheme.titleMedium)),
                                AnimatedCountText(
                                  value: state.cartTotal,
                                  formatter: (v) => AppFormatters.price(v, lang),
                                  style: AppTheme.tabular(theme.textTheme.titleLarge),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.microGap),
                            Text(
                              l10n.cartVatIncludedNote(AppFormatters.number(state.cartVatIncluded)),
                              style: AppTheme.tabular(theme.textTheme.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Sticky bottom Checkout CTA with exact total
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: AppPrimaryButton(
                      label: '${l10n.cartCheckout} · ${AppFormatters.price(state.cartTotal, lang)}',
                      onPressed: () => context.push('/shop/checkout'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textMuted))),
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
