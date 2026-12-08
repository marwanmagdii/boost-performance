import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../tokens/app_tokens.dart';

/// Renders crisp brand SVG icons sourced from Simple Icons (`assets/images/brands/`).
class BrandIcon extends StatelessWidget {
  const BrandIcon({
    super.key,
    required this.brand,
    this.size = 24,
    this.color = AppColors.ink,
  });

  final String brand;
  final double size;
  final Color color;

  static String? slugForCarBrand(String brand) {
    final b = brand.trim().toLowerCase();
    if (b.contains('volkswagen') || b == 'vw') return 'volkswagen';
    if (b.contains('bmw')) return 'bmw';
    if (b.contains('audi')) return 'audi';
    if (b.contains('skoda') || b.contains('škoda')) return 'skoda';
    if (b.contains('peugeot')) return 'peugeot';
    if (b.contains('hyundai')) return 'hyundai';
    if (b.contains('kia')) return 'kia';
    if (b.contains('toyota')) return 'toyota';
    if (b.contains('honda')) return 'honda';
    if (b.contains('chevrolet') || b.contains('chevy')) return 'chevrolet';
    if (b == 'mg' || b.contains('mg ')) return 'mg';
    if (b.contains('nissan')) return 'nissan';
    if (b.contains('renault')) return 'renault';
    if (b.contains('opel')) return 'opel';
    if (b.contains('seat')) return 'seat';
    if (b.contains('ford')) return 'ford';
    if (b.contains('mitsubishi')) return 'mitsubishi';
    if (b.contains('suzuki')) return 'suzuki';
    if (b.contains('jeep')) return 'jeep';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final slug = slugForCarBrand(brand);
    if (slug == null) {
      return Icon(Icons.directions_car_rounded, size: size, color: color);
    }
    return SvgPicture.asset(
      'assets/images/brands/$slug.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
