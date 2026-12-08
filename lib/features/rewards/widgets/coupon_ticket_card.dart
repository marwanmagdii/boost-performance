import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';

/// Perforated voucher ticket card with side notches, dashed inner border,
/// and bold colored discount stub (works in both RTL and LTR).
class CouponTicketCard extends StatelessWidget {
  const CouponTicketCard({
    super.key,
    required this.coupon,
    required this.isActiveInCart,
    required this.onApply,
  });

  final CouponModel coupon;
  final bool isActiveInCart;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final isAvailable = coupon.status == CouponStatus.available;
    final Color stubBg = !isAvailable
        ? AppColors.textMuted
        : (coupon.discountPercent >= 20 ? AppColors.ink : AppColors.primary);

    final validUntil = lang == 'ar'
        ? 'ساري حتى ${AppFormatters.dateShort(coupon.expiryDate, lang)}'
        : 'VALID UNTIL ${AppFormatters.dateShort(coupon.expiryDate, lang).toUpperCase()}';

    const double stubFraction = 0.31;
    final double splitXFraction = isRtl ? stubFraction : (1.0 - stubFraction);

    return ClipPath(
      clipper: _TicketClipper(splitXFraction: splitXFraction),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.soft,
        ),
        child: CustomPaint(
          foregroundPainter: _TicketDashedPainter(
            splitXFraction: splitXFraction,
            borderColor: AppColors.border,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Main ticket body (69%) with automotive voucher illustration
                Expanded(
                  flex: 69,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 10, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Rw2haLogo(size: 20),
                                      const SizedBox(width: 6),
                                      Text(
                                        l10n.appName,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.elementGap),
                                  Text(
                                    coupon.title.of(lang),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.microGap),
                                  Text(
                                    coupon.conditions.of(lang),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.tinyGap),
                                  Text(
                                    validUntil,
                                    style: AppTheme.tabular(
                                      theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isAvailable ? AppColors.text : AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.tinyGap),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 64,
                                height: 78,
                                child: NetworkPhoto(
                                  url: AppPhotos.forCouponCode(coupon.code),
                                  width: 64,
                                  height: 78,
                                  fit: BoxFit.cover,
                                  fallbackIcon: Icons.local_offer_rounded,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isActiveInCart) ...[
                          const SizedBox(height: AppSpacing.tinyGap),
                          StatusChip(label: l10n.rewardsCouponActive, tone: StatusTone.success),
                        ],
                        const SizedBox(height: AppSpacing.headingToContent),
                        Wrap(
                          spacing: AppSpacing.elementGap,
                          runSpacing: AppSpacing.elementGap,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CopyActionButton(
                              valueToCopy: coupon.code,
                              copyLabel: coupon.code,
                              copiedLabel: l10n.commonCopied,
                            ),
                            if (isAvailable && onApply != null)
                              AppSecondaryButton(
                                label: l10n.commonApply,
                                expand: false,
                                onPressed: onApply,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Colored voucher stub (31%)
                Expanded(
                  flex: 31,
                  child: Container(
                    color: stubBg,
                    padding: const EdgeInsetsDirectional.fromSTEB(10, 14, 14, 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          lang == 'ar' ? 'قسيمة خصم' : 'VOUCHER',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.tinyGap),
                        Text(
                          '${coupon.discountPercent}%',
                          style: AppTheme.tabular(
                            theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                        ),
                        Text(
                          lang == 'ar' ? 'خصم' : 'DISCOUNT',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.elementGap),
                        Text(
                          coupon.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.tabular(
                            theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.splitXFraction});

  final double splitXFraction;

  @override
  Path getClip(Size size) {
    const double r = 14;
    const double sideNotch = 11;
    const double tearNotch = 7;
    final double splitX = size.width * splitXFraction;
    final double midY = size.height / 2;

    final path = Path()
      // Top edge with tear-line cutout
      ..moveTo(r, 0)
      ..lineTo(splitX - tearNotch, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset(splitX, 0), radius: tearNotch),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      // Right edge with side notch
      ..lineTo(size.width, midY - sideNotch)
      ..arcTo(
        Rect.fromCircle(center: Offset(size.width, midY), radius: sideNotch),
        -math.pi / 2,
        -math.pi,
        false,
      )
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
      // Bottom edge with tear-line cutout
      ..lineTo(splitX + tearNotch, size.height)
      ..arcTo(
        Rect.fromCircle(center: Offset(splitX, size.height), radius: tearNotch),
        0,
        -math.pi,
        false,
      )
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      // Left edge with side notch
      ..lineTo(0, midY + sideNotch)
      ..arcTo(
        Rect.fromCircle(center: Offset(0, midY), radius: sideNotch),
        math.pi / 2,
        -math.pi,
        false,
      )
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant _TicketClipper oldClipper) =>
      oldClipper.splitXFraction != splitXFraction;
}

class _TicketDashedPainter extends CustomPainter {
  const _TicketDashedPainter({
    required this.splitXFraction,
    required this.borderColor,
  });

  final double splitXFraction;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final splitX = size.width * splitXFraction;
    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Vertical perforation line along the tear split
    double y = 12;
    while (y < size.height - 12) {
      canvas.drawLine(Offset(splitX, y), Offset(splitX, math.min(y + 5, size.height - 12)), dashPaint);
      y += 9;
    }

    // Subtle dashed inner border around the full ticket
    final innerPaint = Paint()
      ..color = borderColor.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      const Radius.circular(10),
    );
    final path = Path()..addRRect(innerRect);
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        canvas.drawPath(metric.extractPath(dist, math.min(dist + 5, metric.length)), innerPaint);
        dist += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TicketDashedPainter oldDelegate) =>
      oldDelegate.splitXFraction != splitXFraction || oldDelegate.borderColor != borderColor;
}
