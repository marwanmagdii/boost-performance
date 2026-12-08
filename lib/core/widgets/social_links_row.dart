import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../tokens/app_tokens.dart';
import '../utils/external_launcher.dart';
import 'app_card.dart';
import 'app_toast.dart';
import 'boost_contact_card.dart';

/// Social media & direct contact strip powered by Simple Icons SVGs
/// (WhatsApp, Facebook, Instagram, TikTok, Google Maps) in brand-tinted badges.
class SocialLinksRow extends StatelessWidget {
  const SocialLinksRow({super.key});

  static const _items = [
    (
      id: 'whatsapp',
      svg: 'assets/images/brands/whatsapp.svg',
      color: Color(0xFF25D366),
      bg: Color(0xFFE9FBF0),
      labelAr: 'واتساب',
      labelEn: 'WhatsApp',
      handle: '01101179922 / 01101189922',
      isWhatsapp: true,
    ),
    (
      id: 'facebook',
      svg: 'assets/images/brands/facebook.svg',
      color: Color(0xFF1877F2),
      bg: Color(0xFFEAF3FF),
      labelAr: 'فيسبوك',
      labelEn: 'Facebook',
      handle: 'fb.com/boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'instagram',
      svg: 'assets/images/brands/instagram.svg',
      color: Color(0xFFE4405F),
      bg: Color(0xFFFDECEF),
      labelAr: 'إنستجرام',
      labelEn: 'Instagram',
      handle: '@boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'tiktok',
      svg: 'assets/images/brands/tiktok.svg',
      color: Color(0xFF0C192C),
      bg: Color(0xFFE8EEF5),
      labelAr: 'تيك توك',
      labelEn: 'TikTok',
      handle: '@boost_performance11',
      isWhatsapp: false,
    ),
    (
      id: 'maps',
      svg: 'assets/images/brands/googlemaps.svg',
      color: Color(0xFF1466B8),
      bg: Color(0xFFEBF4FC),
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
                      if (item.isWhatsapp) {
                        showBoostPhonePickerSheet(context, isAr: isAr, isWhatsapp: true);
                        return;
                      }
                      final url = switch (item.id) {
                        'facebook' => 'https://www.facebook.com/search/top?q=boost_performance11',
                        'instagram' => 'https://www.instagram.com/boost_performance11/',
                        'tiktok' => 'https://www.tiktok.com/@boost_performance11',
                        'maps' => 'https://www.google.com/maps/search/?api=1&query=17+Al-Maqrizi+St+Heliopolis+Cairo',
                        _ => 'https://www.instagram.com/boost_performance11/',
                      };
                      launchExternalLink(url);
                      AppToast.show(
                        context,
                        isAr ? 'فتح $label • ${item.handle}' : 'Opening $label • ${item.handle}',
                        tone: AppToastTone.neutral,
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: item.bg,
                            shape: BoxShape.circle,
                            border: Border.all(color: item.color.withOpacity(0.18)),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              item.svg,
                              width: 22,
                              height: 22,
                              colorFilter: ColorFilter.mode(item.color, BlendMode.srcIn),
                            ),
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
