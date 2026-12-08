import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../data/models/app_models.dart';

/// Impeccable pit-lane voucher pass with clean top/bottom perforation notches,
/// crisp vertical tear line, zero inner-border noise, and high-contrast discount stub.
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
    final isAr = lang == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final isAvailable = coupon.status == CouponStatus.available;
    final isFlagship = coupon.discountPercent >= 25;
    final isVip = coupon.discountPercent >= 20 && !isFlagship;

    final List<Color> stubGradient = !isAvailable
        ? [const Color(0xFF64748B), const Color(0xFF475569)]
        : isFlagship
            ? [AppPrimitives.turboRed500, const Color(0xFFA3130E)]
            : isVip
                ? [AppColors.inkOf(context), AppPrimitives.charcoal800]
                : [AppColors.primaryOf(context), AppColors.primaryDark];

    final String badgeLabel = !isAvailable
        ? (coupon.status == CouponStatus.used
            ? (isAr ? 'مستخدم' : 'USED')
            : (isAr ? 'منتهي' : 'EXPIRED'))
        : isFlagship
            ? (isAr ? 'بوست فرايداي' : 'BOOST DEAL')
            : isVip
                ? (isAr ? 'خصم VIP' : 'VIP OFFER')
                : (isAr ? 'عرض متاح' : 'ACTIVE');

    final Color badgeBg = !isAvailable
        ? AppColors.surfaceSubtle
        : isFlagship
            ? AppPrimitives.turboRed50
            : AppColors.primaryTint;

    final Color badgeFg = !isAvailable
        ? AppColors.textMuted
        : isFlagship
            ? AppPrimitives.turboRed500
            : AppColors.primaryDark;

    final validUntil = isAr
        ? 'حتى ${AppFormatters.dateShort(coupon.expiryDate, lang)}'
        : 'Until ${AppFormatters.dateShort(coupon.expiryDate, lang)}';

    const double stubFraction = 0.29;
    final double splitXFraction = isRtl ? stubFraction : (1.0 - stubFraction);

    return Opacity(
      opacity: isAvailable ? 1.0 : 0.72,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.soft,
        ),
        child: ClipPath(
          clipper: _PassTicketClipper(splitXFraction: splitXFraction),
          child: CustomPaint(
            foregroundPainter: _PassPerforationPainter(
              splitXFraction: splitXFraction,
              borderColor: isActiveInCart ? AppColors.success : AppColors.border,
              isHighlighted: isActiveInCart,
            ),
            child: Container(
              color: AppColors.surface,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Main Voucher Body (71%)
                    Expanded(
                      flex: 71,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top meta strip: logo + tag + expiry
                            Row(
                              children: [
                                const Rw2haLogo(size: 22),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    badgeLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  validUntil,
                                  style: AppTheme.tabular(
                                    theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // Offer headline
                            Text(
                              coupon.title.of(lang),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                                height: 1.3,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Conditions
                            Text(
                              coupon.conditions.of(lang),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textMuted,
                                height: 1.4,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Action footer: crisp code pill + Apply CTA
                            Row(
                              children: [
                                _CodeCopyPill(
                                  code: coupon.code,
                                  copiedLabel: l10n.commonCopied,
                                ),
                                const Spacer(),
                                if (isActiveInCart)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.successTint,
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 15,
                                          color: AppColors.success,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          l10n.rewardsCouponActive,
                                          style: theme.textTheme.labelSmall?.copyWith(
                                            color: AppColors.success,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (isAvailable && onApply != null)
                                  SizedBox(
                                    height: 36,
                                    child: FilledButton(
                                      onPressed: onApply,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: isFlagship
                                            ? AppPrimitives.turboRed500
                                            : AppColors.primaryOf(context),
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(76, 36),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppRadius.sm),
                                        ),
                                        textStyle: theme.textTheme.labelMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      child: Text(l10n.commonApply),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // High-contrast Discount Stub (29%)
                    Expanded(
                      flex: 29,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: stubGradient,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isAr ? 'وفر' : 'SAVE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withOpacity(0.78),
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${coupon.discountPercent}%',
                              style: AppTheme.tabular(
                                theme.textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 28,
                                  height: 1.05,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAr ? 'خصم' : 'OFF',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.8,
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
        ),
      ),
    );
  }
}

class _CodeCopyPill extends StatelessWidget {
  const _CodeCopyPill({
    required this.code,
    required this.copiedLabel,
  });

  final String code;
  final String copiedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        HapticFeedback.selectionClick();
        AppToast.show(context, '$copiedLabel: $code', tone: AppToastTone.success);
      },
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: AppTheme.tabular(
                theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.copy_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PassTicketClipper extends CustomClipper<Path> {
  const _PassTicketClipper({required this.splitXFraction});

  final double splitXFraction;

  @override
  Path getClip(Size size) {
    const double r = 16;
    const double notch = 8;
    final double splitX = size.width * splitXFraction;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(splitX - notch, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset(splitX, 0), radius: notch),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
      ..lineTo(splitX + notch, size.height)
      ..arcTo(
        Rect.fromCircle(center: Offset(splitX, size.height), radius: notch),
        0,
        -math.pi,
        false,
      )
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant _PassTicketClipper oldClipper) =>
      oldClipper.splitXFraction != splitXFraction;
}

class _PassPerforationPainter extends CustomPainter {
  const _PassPerforationPainter({
    required this.splitXFraction,
    required this.borderColor,
    required this.isHighlighted,
  });

  final double splitXFraction;
  final Color borderColor;
  final bool isHighlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final splitX = size.width * splitXFraction;

    // Crisp outer hairline border
    final outlinePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isHighlighted ? 1.5 : 1.0;

    final clipPath = _PassTicketClipper(splitXFraction: splitXFraction).getClip(size);
    canvas.drawPath(clipPath, outlinePaint);

    // Clean vertical tear perforation between voucher body and discount stub
    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    double y = 14;
    while (y < size.height - 14) {
      canvas.drawLine(
        Offset(splitX, y),
        Offset(splitX, math.min(y + 4, size.height - 14)),
        dashPaint,
      );
      y += 9;
    }
  }

  @override
  bool shouldRepaint(covariant _PassPerforationPainter oldDelegate) =>
      oldDelegate.splitXFraction != splitXFraction ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.isHighlighted != isHighlighted;
}
