import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';
import 'skeleton_loader.dart';

/// Verified real automotive photography URLs (Unsplash, HTTP 200).
abstract final class AppPhotos {
  // Home horizontal promo banners
  static const String bannerService =
      'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?auto=format&fit=crop&w=1000&q=80';
  static const String bannerParts =
      'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=1000&q=80';
  static const String bannerRewards =
      'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=1000&q=80';

  // Category photo pools for Shop products (varied per product id)
  static const List<String> oil = [
    'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1625047509168-a7026f36de04?auto=format&fit=crop&w=700&q=80',
  ];

  static const List<String> filters = [
    'https://images.unsplash.com/photo-1530046339160-ce3e530c7d2f?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=700&q=80',
  ];

  static const List<String> brakes = [
    'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1565043666747-69f6646db940?auto=format&fit=crop&w=700&q=80',
  ];

  static const List<String> tires = [
    'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=700&q=80',
  ];

  static const List<String> accessories = [
    'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1502877338535-766e1452684a?auto=format&fit=crop&w=700&q=80',
    'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=700&q=80',
  ];

  // Coupon & News photos
  static const List<String> coupons = [
    'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=400&q=80',
  ];

  static const List<String> news = [
    'https://images.unsplash.com/photo-1625047509168-a7026f36de04?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1530046339160-ce3e530c7d2f?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1502877338535-766e1452684a?auto=format&fit=crop&w=800&q=80',
  ];

  static String forNewsId(String id) {
    final hash = id.codeUnits.fold<int>(0, (a, b) => a + b);
    return news[hash % news.length];
  }

  static String forCouponCode(String code) {
    final hash = code.codeUnits.fold<int>(0, (a, b) => a + b);
    return coupons[hash % coupons.length];
  }
}

/// Network image with smooth fade-in, layout-matching skeleton shimmer (never a bare spinner),
/// and graceful offline fallback.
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
      errorBuilder: (context, error, stackTrace) {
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
      },
    );
  }
}
