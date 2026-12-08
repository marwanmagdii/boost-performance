import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../tokens/app_tokens.dart';
import 'skeleton_loader.dart';

/// 100% local Boost Performance asset paths (zero backend or external image dependencies).
abstract final class AppPhotos {
  // Home horizontal promo banners
  static const String bannerService = 'assets/images/products/p_9.jpg';
  static const String bannerParts = 'assets/images/products/p_5.jpg';
  static const String bannerRewards = 'assets/images/products/p_6.jpg';

  // Coupon & News local visuals
  static const List<String> coupons = [
    'assets/images/products/p_9.jpg',
    'assets/images/products/p_10.jpg',
    'assets/images/products/p_5.jpg',
    'assets/images/products/p_6.jpg',
  ];

  static const Map<String, String> newsById = {
    'n_1': 'assets/images/products/p_5.jpg',
    'n_2': 'https://brand.xpel.com/transform/1b66cc58-ca93-4e0c-8e00-219ac832898a/2020-Chevy-Corvette-C8-Full-Front-ULTIMATE-PLUS-PPF-4?io=transform:fill,width:1680,height:720&format=jpg&quality=80',
    'n_3': 'https://cobrasport.com/cdn/shop/products/Quad-Exit-VW-Golf-GTI-Mk7-Rear-Diffuser-Panel.jpg?crop=center&height=640&v=1674829096&width=640',
    'n_4': 'https://www.dasaita.com/cdn/shop/files/Dasaita_car_stereo.jpg?crop=center&height=1200&v=1752287796&width=1200',
  };

  static String forNewsId(String id) {
    return newsById[id] ?? 'assets/images/products/p_9.jpg';
  }

  static String forCouponCode(String code) {
    final hash = code.codeUnits.fold<int>(0, (a, b) => a + b);
    return coupons[hash % coupons.length];
  }
}

/// Renders local raster/SVG assets (or network URLs if ever provided) with graceful fallback.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackColor = AppColors.inkElevated,
    this.fallbackIcon = Icons.directions_car_rounded,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color fallbackColor;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('assets/')) {
      if (url.endsWith('.svg')) {
        return SvgPicture.asset(
          url,
          width: width,
          height: height,
          fit: fit,
        );
      }
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || disableAnimations) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: AppDurations.small,
          curve: AppCurves.enter,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SkeletonShimmer(
          child: Container(
            width: width,
            height: height,
            color: AppColors.surfaceSubtle,
          ),
        );
      },
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: fallbackColor,
      child: Center(
        child: Icon(
          fallbackIcon,
          color: Colors.white54,
          size: AppIconSize.xl,
        ),
      ),
    );
  }
}
