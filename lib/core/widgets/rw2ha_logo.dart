import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

/// Official Boost Performance turbo-snail logo asset in a crisp white enameled badge.
class Rw2haLogo extends StatelessWidget {
  const Rw2haLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);
    return Semantics(
      label: 'Boost Performance',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.06),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(
            color: AppColors.border.withOpacity(0.8),
            width: 0.75,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.20),
          child: Image.asset(
            'assets/images/boost_logo.jpg',
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => Center(
              child: Text(
                'BP',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: size * 0.44,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
