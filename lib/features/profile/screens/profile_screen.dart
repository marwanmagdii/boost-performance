import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/social_links_row.dart';
import '../../../data/state/app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);
    final localeProvider = context.watch<LocaleProvider>();
    final state = context.watch<AppState>();

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        title: l10n.profileTitle,
        isScrolled: isScrolled,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.outerPadding,
          AppSpacing.cardPadding,
          AppSpacing.outerPadding,
          AppSpacing.sectionGap,
        ),
        children: [
          // User Header Card
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Center(
                    child: Text(
                      lang == 'ar' ? 'ك' : 'K',
                      style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.cardPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang == 'ar' ? '${state.userNameAr} منصور' : '${state.userName} Mansour',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.microGap),
                      Text(
                        state.userPhone,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // Language Switch (Instant Arabic RTL <-> English LTR)
          SectionHeader(title: l10n.profileLanguage),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.tinyGap),
            child: Row(
              children: [
                Expanded(
                  child: _LangButton(
                    label: l10n.profileArabic,
                    selected: localeProvider.isArabic,
                    onTap: () => localeProvider.setLocale(const Locale('ar')),
                  ),
                ),
                const SizedBox(width: AppSpacing.tinyGap),
                Expanded(
                  child: _LangButton(
                    label: l10n.profileEnglish,
                    selected: !localeProvider.isArabic,
                    onTap: () => localeProvider.setLocale(const Locale('en')),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // Theme Tone Switch (#0C192C Deep Navy vs #000000 Pure Carbon)
          SectionHeader(title: lang == 'ar' ? 'تخصيص الألوان والمظهر' : 'Theme & Color Controls'),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.tinyGap),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ThemeToneButton(
                        label: lang == 'ar' ? 'كحلي #0C192C' : 'Navy #0C192C',
                        swatch: AppPrimitives.charcoal950,
                        selected: !localeProvider.isPureBlack,
                        onTap: () => localeProvider.setPureBlack(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.tinyGap),
                    Expanded(
                      child: _ThemeToneButton(
                        label: lang == 'ar' ? 'كربوني #000000' : 'Carbon #000000',
                        swatch: AppPrimitives.pureBlack,
                        selected: localeProvider.isPureBlack,
                        onTap: () => localeProvider.setPureBlack(true),
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.headingToContent),
                Row(
                  children: [
                    Expanded(
                      child: _ThemePairButton(
                        label: lang == 'ar' ? 'كحلي / أزرق' : 'Navy / Blue',
                        firstColor: localeProvider.isPureBlack
                            ? AppPrimitives.pureBlack
                            : AppPrimitives.charcoal950,
                        secondColor: AppColors.primary,
                        selected: !localeProvider.isReversedPalette,
                        onTap: () => localeProvider.setReversedPalette(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.tinyGap),
                    Expanded(
                      child: _ThemePairButton(
                        label: lang == 'ar' ? 'أزرق / كحلي' : 'Blue / Navy',
                        firstColor: AppColors.primary,
                        secondColor: localeProvider.isPureBlack
                            ? AppPrimitives.pureBlack
                            : AppPrimitives.charcoal950,
                        selected: localeProvider.isReversedPalette,
                        onTap: () => localeProvider.setReversedPalette(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // Quick Links (calm neutral icon badges — no decorative rainbow colors)
          SectionHeader(title: l10n.profileQuickLinks),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.receipt_long_rounded),
                  title: Text(l10n.invoicesTitle),
                  trailing: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => context.push('/invoices'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.description_rounded),
                  title: Text(l10n.documentsTitle),
                  subtitle: state.documentsMissingPhotoCount > 0
                      ? Text(
                          l10n.homeMissingDocPhoto(state.documentsMissingPhotoCount),
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                        )
                      : null,
                  trailing: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => context.push('/documents'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.article_rounded),
                  title: Text(l10n.newsTitle),
                  trailing: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => context.push('/news'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // Notification Toggles
          SectionHeader(title: l10n.profileNotifications),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: AppSpacing.tinyGap,
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: state.notifMaintenance,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    state.updateNotificationPrefs(maintenance: v);
                  },
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.profileNotifMaintenance, style: theme.textTheme.bodyMedium),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: state.notifDocuments,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    state.updateNotificationPrefs(documents: v);
                  },
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.profileNotifDocuments, style: theme.textTheme.bodyMedium),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: state.notifOffers,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    state.updateNotificationPrefs(offers: v);
                  },
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.profileNotifOffers, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // Social Media & WhatsApp
          const SocialLinksRow(),

          const SizedBox(height: AppSpacing.sectionGap),

          // About RW2HA
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Rw2haLogo(size: 32),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Text(l10n.profileAbout, style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.elementGap),
                Text(l10n.profileAboutDesc, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : AppDurations.small,
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          decoration: BoxDecoration(
            color: selected ? AppColors.inkOf(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? Colors.white : AppColors.text,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeToneButton extends StatelessWidget {
  const _ThemeToneButton({
    required this.label,
    required this.swatch,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : AppDurations.small,
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.elementGap),
          decoration: BoxDecoration(
            color: selected ? swatch : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.white70 : AppColors.border,
                    width: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.tinyGap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected ? Colors.white : AppColors.text,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemePairButton extends StatelessWidget {
  const _ThemePairButton({
    required this.label,
    required this.firstColor,
    required this.secondColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color firstColor;
  final Color secondColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : AppDurations.small,
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.elementGap),
          decoration: BoxDecoration(
            color: selected ? firstColor : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 22,
                height: 14,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: 0,
                      top: 1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: firstColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.white70 : AppColors.border,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 8,
                      top: 1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: secondColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.white70 : AppColors.border,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.tinyGap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected ? Colors.white : AppColors.text,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileIconBadge extends StatelessWidget {
  const _ProfileIconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(icon, color: AppColors.ink, size: AppIconSize.md),
    );
  }
}
