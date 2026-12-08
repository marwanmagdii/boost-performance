import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';
import 'app_card.dart';
import 'app_toast.dart';

/// Social media & direct contact strip showing full, unboxed brand logos
/// (WhatsApp green, Facebook, Instagram, TikTok, Google Maps).
class SocialLinksRow extends StatelessWidget {
  const SocialLinksRow({super.key});

  static const _items = [
    (
      id: 'whatsapp',
      asset: 'assets/images/social/whatsapp_green.png',
      labelAr: 'واتساب',
      labelEn: 'WhatsApp',
      handle: '01101179922 / 01101189922',
      isWhatsapp: true,
    ),
    (
      id: 'facebook',
      asset: 'assets/images/social/facebook.png',
      labelAr: 'فيسبوك',
      labelEn: 'Facebook',
      handle: 'fb.com/boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'instagram',
      asset: 'assets/images/social/instagram.png',
      labelAr: 'إنستجرام',
      labelEn: 'Instagram',
      handle: '@boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'tiktok',
      asset: 'assets/images/social/tiktok.png',
      labelAr: 'تيك توك',
      labelEn: 'TikTok',
      handle: '@boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'maps',
      asset: 'assets/images/social/google_maps.webp',
      labelAr: 'الموقع',
      labelEn: 'Maps',
      handle: '17 Al-Maqrizi St., Heliopolis',
      isWhatsapp: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'تواصل معنا وتابع Boost Performance' : 'Connect & Follow Boost Performance',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.map((item) {
              final label = isAr ? item.labelAr : item.labelEn;
              return Expanded(
                child: Semantics(
                  button: true,
                  label: label,
                  child: PressableScale(
                    haptic: true,
                    onTap: () {
                      AppToast.show(
                        context,
                        isAr ? 'فتح $label • ${item.handle}' : 'Opening $label • ${item.handle}',
                        tone: item.isWhatsapp ? AppToastTone.success : AppToastTone.neutral,
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: Image.asset(
                            item.asset,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.tinyGap),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
