import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_tokens.dart';
import '../utils/external_launcher.dart';
import 'app_bottom_sheet.dart';
import 'app_buttons.dart';
import 'app_card.dart';
import 'app_toast.dart';
import 'rw2ha_logo.dart';

/// Shared Boost Performance Service Center contact card with logo, address,
/// separate hours & phone rows, solid WhatsApp green CTA, and number-picker sheet.
class BoostContactCard extends StatelessWidget {
  const BoostContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Rw2haLogo(size: 32),
              const SizedBox(width: AppSpacing.headingToContent),
              Expanded(
                child: Text(l10n.garageContactTitle, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.headingToContent),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, size: AppIconSize.sm, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.elementGap),
              Expanded(child: Text(l10n.garageContactAddress, style: theme.textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: AppSpacing.tinyGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.access_time_rounded, size: AppIconSize.sm, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.elementGap),
              Expanded(child: Text(l10n.garageContactHours, style: theme.textTheme.bodySmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.tinyGap),
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: () => showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: false),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.phone_outlined, size: AppIconSize.sm, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.elementGap),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '01101179922 / 01101189922',
                      style: AppTheme.tabular(
                        theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  haptic: true,
                  onTap: () => showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: true),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.cardPadding,
                      vertical: AppSpacing.listRowVertical,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/images/brands/whatsapp.svg',
                          width: 18,
                          height: 18,
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                        const SizedBox(width: AppSpacing.elementGap),
                        Text(
                          l10n.garageContactWhatsapp,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.buttonGap),
              Expanded(
                child: AppSecondaryButton(
                  label: l10n.garageContactCall,
                  icon: Icons.phone_outlined,
                  onPressed: () => showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showBoostPhonePickerSheet(
  BuildContext context, {
  required bool isAr,
  required bool isWhatsapp,
}) {
  const numbers = ['01101179922', '01101189922'];
  showAppBottomSheet<void>(
    context: context,
    builder: (sheetCtx) {
      final theme = Theme.of(sheetCtx);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Rw2haLogo(size: 28),
              const SizedBox(width: AppSpacing.elementGap),
              Expanded(
                child: Text(
                  isWhatsapp
                      ? (isAr ? 'اختر رقم واتساب Boost Performance' : 'Choose Boost Performance WhatsApp')
                      : (isAr ? 'اختر رقم الاتصال بـ Boost Performance' : 'Choose Boost Performance Number'),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          for (final num in numbers) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.elementGap),
              child: AppCard(
                haptic: true,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: num));
                  Navigator.of(sheetCtx).pop();
                  if (isWhatsapp) {
                    launchWhatsAppChat(num);
                  } else {
                    launchPhoneDialer(num);
                  }
                  AppToast.show(
                    context,
                    isWhatsapp
                        ? (isAr ? 'فتح واتساب $num' : 'Opening WhatsApp $num')
                        : (isAr ? 'جاري الاتصال بـ $num' : 'Calling $num'),
                    tone: isWhatsapp ? AppToastTone.success : AppToastTone.neutral,
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isWhatsapp ? const Color(0xFF25D366) : AppColors.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isWhatsapp
                            ? SvgPicture.asset(
                                'assets/images/brands/whatsapp.svg',
                                width: 20,
                                height: 20,
                                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                              )
                            : const Icon(Icons.phone_rounded, size: 20, color: AppColors.primaryDark),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          num,
                          style: AppTheme.tabular(
                            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}
