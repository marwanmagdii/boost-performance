import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../data/models/app_models.dart';

/// 100% local product artwork mapped 1:1 to each Boost Performance product ID
/// (studio photos + bespoke local SVGs, zero backend or external network dependency).
class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    super.key,
    required this.product,
    this.height = 128,
    this.radius = AppRadius.md,
    this.galleryIndex = 0,
    this.heroTag,
  });

  final ProductModel product;
  final double height;
  final double radius;
  final int galleryIndex;
  final String? heroTag;

  static const Map<String, String> _localAssetByProductId = {
    'p_1': 'assets/images/products/p_1.svg',
    'p_2': 'assets/images/products/p_2.svg',
    'p_5': 'assets/images/products/p_5.jpg',
    'p_6': 'assets/images/products/p_6.jpg',
    'p_9': 'assets/images/products/p_9.jpg',
    'p_10': 'assets/images/products/p_10.jpg',
    'p_13': 'assets/images/products/p_13.svg',
    'p_14': 'assets/images/products/p_14.svg',
    'p_17': 'assets/images/products/p_17.jpg',
    'p_18': 'assets/images/products/p_18.svg',
    'p_19': 'assets/images/products/p_19.svg',
    'p_20': 'assets/images/products/p_20.svg',
  };

  @override
  Widget build(BuildContext context) {
    final assetPath = _localAssetByProductId[product.id] ?? 'assets/images/products/p_9.jpg';
    final isSvg = assetPath.endsWith('.svg');

    final Widget media = isSvg
        ? SvgPicture.asset(
            assetPath,
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
          )
        : Image.asset(
            assetPath,
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => Container(
              width: double.infinity,
              height: height,
              color: AppColors.inkElevated,
              child: Center(
                child: Icon(product.icon, color: Colors.white54, size: AppIconSize.xl),
              ),
            ),
          );

    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: media,
      ),
    );

    if (heroTag == null) return tile;
    return Hero(tag: heroTag!, child: tile);
  }
}
