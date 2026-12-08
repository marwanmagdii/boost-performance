import 'package:flutter/material.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/app_models.dart';

/// Real product photography mapped 1:1 to each Boost Performance product ID
/// (combining local studio photos + verified CORS-enabled real product URLs — zero SVGs).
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

  static const Map<String, List<String>> _photosByProductId = {
    'p_1': [
      'https://brand.xpel.com/transform/1b66cc58-ca93-4e0c-8e00-219ac832898a/2020-Chevy-Corvette-C8-Full-Front-ULTIMATE-PLUS-PPF-4?io=transform:fill,width:1680,height:720&format=jpg&quality=80',
      'https://images.squarespace-cdn.com/content/v1/5b0031614611a08a4d375490/b33c4ba7-ab3d-4bd9-9dc2-ffc09e671815/186ddd47-02a7-453e-b70c-9749b323e67c.jpg',
    ],
    'p_2': [
      'https://metrorestyling.com/cdn/shop/files/3M-2080-G12-Gloss-Black_9b04e92c-5fe5-4871-8077-ec0c2c23839f.jpg?v=1759760031&width=1000',
    ],
    'p_5': [
      'assets/images/products/p_5.jpg',
    ],
    'p_6': [
      'assets/images/products/p_6.jpg',
    ],
    'p_9': [
      'assets/images/products/p_9.jpg',
    ],
    'p_10': [
      'assets/images/products/p_10.jpg',
    ],
    'p_13': [
      'https://www.dasaita.com/cdn/shop/files/Dasaita_car_stereo.jpg?crop=center&height=1200&v=1752287796&width=1200',
      'https://www.dasaita.com/cdn/shop/files/1_da4c4a5a-a628-40ce-95fa-48979cad842c.jpg?v=1785404634&width=1600',
    ],
    'p_14': [
      'https://assets.wuiltstore.com/cmf75nizi5dlu01ksf9j464fq_Wireless_Apple_Carplay.png',
    ],
    'p_17': [
      'assets/images/products/p_17.jpg',
    ],
    'p_18': [
      'https://cobrasport.com/cdn/shop/products/Quad-Exit-VW-Golf-GTI-Mk7-Rear-Diffuser-Panel.jpg?crop=center&height=640&v=1674829096&width=640',
    ],
    'p_19': [
      'https://ibrahim-salih.com/cdn/shop/products/BATTERYMUTLU60AH_800x.jpg?v=1665062604',
    ],
    'p_20': [
      'https://images.tayna.com/prod-images/1200/Varta_2025/Varta%20%20078-D43-2.png',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final pool = _photosByProductId[product.id] ?? const ['assets/images/products/p_9.jpg'];
    final source = pool[galleryIndex % pool.length];

    // Batteries & dongle on white product backgrounds look cleanest with a light surface behind them.
    final isStudioCutout = product.id == 'p_19' || product.id == 'p_20' || product.id == 'p_14';

    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        width: double.infinity,
        color: isStudioCutout ? Colors.white : AppColors.surfaceSubtle,
        child: NetworkPhoto(
          url: source,
          height: height,
          width: double.infinity,
          fit: isStudioCutout ? BoxFit.contain : BoxFit.cover,
          fallbackColor: AppColors.inkElevated,
          fallbackIcon: product.icon,
        ),
      ),
    );

    if (heroTag == null) return tile;
    return Hero(tag: heroTag!, child: tile);
  }
}
