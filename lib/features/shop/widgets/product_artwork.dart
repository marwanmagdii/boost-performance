import 'package:flutter/material.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/app_models.dart';

/// Product visual using real automotive photography mapped by category & product ID.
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

  String _photoUrlFor(ProductModel p, int offset) {
    final pool = switch (p.category) {
      ProductCategory.oil => AppPhotos.oil,
      ProductCategory.filters => AppPhotos.filters,
      ProductCategory.brakes => AppPhotos.brakes,
      ProductCategory.tires => AppPhotos.tires,
      ProductCategory.accessories => AppPhotos.accessories,
    };
    final hash = p.id.codeUnits.fold<int>(0, (a, b) => a + b);
    return pool[(hash + offset) % pool.length];
  }

  @override
  Widget build(BuildContext context) {
    final url = _photoUrlFor(product, galleryIndex);

    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: NetworkPhoto(
          url: url,
          height: height,
          width: double.infinity,
          fallbackColor: AppColors.inkElevated,
          fallbackIcon: product.icon,
        ),
      ),
    );

    if (heroTag == null) return tile;
    return Hero(tag: heroTag!, child: tile);
  }
}
