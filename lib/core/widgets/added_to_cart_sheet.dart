import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/models/app_models.dart';
import '../../data/state/app_state.dart';
import '../../features/shop/widgets/product_artwork.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_tokens.dart';
import '../utils/formatters.dart';
import 'app_bottom_sheet.dart';
import 'app_buttons.dart';

/// Persistent slide-in bottom sheet shown whenever a product is added to cart.
/// Never forces a page jump — offers "Go to checkout / cart" or "Keep shopping".
Future<void> showAddedToCartSheet({
  required BuildContext context,
  required ProductModel product,
  required ProductVariant variant,
  bool orderAnyway = false,
}) {
  final state = context.read<AppState>();
  HapticFeedback.lightImpact();
  state.addToCart(product.id, variant.id, qty: 1, orderAnyway: orderAnyway);

  return showAppBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return Consumer<AppState>(
        builder: (ctx, appState, _) {
          final l10n = AppLocalizations.of(ctx);
          final lang = Localizations.localeOf(ctx).languageCode;
          final theme = Theme.of(ctx);
          final cartEntry = appState.cart
              .where((c) => c.productId == product.id && c.variantId == variant.id)
              .firstOrNull;
          final qty = cartEntry?.quantity ?? 1;
          final maxQty = appState.maxQtyFor(product.id, variant.id, orderAnyway: orderAnyway);
          final unitPrice = product.price + variant.priceDelta;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: AppIconSize.lg),
                  const SizedBox(width: AppSpacing.elementGap),
                  Expanded(
                    child: Text(l10n.shopAddedToCartTitle, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: ProductArtwork(product: product, height: 64, radius: AppRadius.md),
                  ),
                  const SizedBox(width: AppSpacing.headingToContent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name.of(lang), style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.microGap),
                        Text(variant.label.of(lang), style: theme.textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.microGap),
                        Text(
                          AppFormatters.price(unitPrice * qty, lang),
                          style: AppTheme.tabular(
                            theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      qty >= maxQty ? l10n.shopQtyLimitMessage(maxQty) : l10n.shopVatIncluded,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: qty >= maxQty ? AppColors.warning : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.elementGap),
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
                            if (qty - 1 <= 0) {
                              appState.updateCartQty(product.id, variant.id, 0);
                              Navigator.of(ctx).pop();
                            } else {
                              appState.updateCartQty(product.id, variant.id, qty - 1);
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.elementGap),
                          child: Text(
                            '$qty',
                            style: AppTheme.tabular(theme.textTheme.titleSmall),
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          icon: Icon(
                            Icons.add_rounded,
                            size: AppIconSize.sm,
                            color: qty >= maxQty ? AppColors.textMuted : AppColors.text,
                          ),
                          onPressed: qty >= maxQty
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  appState.updateCartQty(product.id, variant.id, qty + 1);
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.outerPadding),
              AppPrimaryButton(
                label: '${l10n.shopGoToCheckout} · ${AppFormatters.price(appState.cartTotal, lang)}',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.push('/shop/cart');
                },
              ),
              const SizedBox(height: AppSpacing.buttonGap),
              AppSecondaryButton(
                label: l10n.shopKeepShopping,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          );
        },
      );
    },
  );
}
