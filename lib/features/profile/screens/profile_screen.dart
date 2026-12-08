import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/brand_icon.dart';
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
    final isAr = lang == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);
    final localeProvider = context.watch<LocaleProvider>();
    final state = context.watch<AppState>();

    final displayName = isAr ? '${state.userNameAr} منصور' : '${state.userName} Mansour';
    final initialChar = (isAr ? state.userNameAr : state.userName).isNotEmpty
        ? (isAr ? state.userNameAr : state.userName).substring(0, 1).toUpperCase()
        : 'B';

    final paymentLabel = switch (state.checkoutPaymentMethod) {
      'card' => isAr ? 'بطاقة بنكية' : 'Bank Card',
      'wallet' => isAr ? 'محفظة إلكترونية' : 'Mobile Wallet',
      _ => isAr ? 'الدفع عند الاستلام' : 'Cash on Delivery',
    };

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        title: l10n.profileTitle,
        isScrolled: isScrolled,
        actions: [
          AppTopBarAction(
            icon: Icons.edit_outlined,
            semanticLabel: isAr ? 'تعديل الحساب' : 'Edit Profile',
            onTap: () => _openEditProfileSheet(context, state, isAr),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.outerPadding,
          AppSpacing.cardPadding,
          AppSpacing.outerPadding,
          AppSpacing.sectionGap,
        ),
        children: [
          // 1. Boost Club Driver Identity Hero Card
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadows.elevated,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      AppColors.inkOf(context),
                      const Color(0xFF102A4C),
                      AppColors.primaryDark,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: Colors.white.withOpacity(0.22)),
                          ),
                          child: Center(
                            child: Text(
                              initialChar,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.cardPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppPrimitives.turboRed500,
                                      borderRadius: BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: Text(
                                      isAr ? 'VIP' : 'TURBO VIP',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  state.userPhone,
                                  style: AppTheme.tabular(
                                    theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withOpacity(0.78),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${state.checkoutCity} • ${isAr ? 'مصر' : 'Egypt'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withOpacity(0.66),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openEditProfileSheet(context, state, isAr),
                          tooltip: isAr ? 'تعديل' : 'Edit',
                          icon: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardPadding),
                    Container(height: 1, color: Colors.white.withOpacity(0.14)),
                    const SizedBox(height: AppSpacing.headingToContent),
                    Row(
                      children: [
                        _HeroStatCell(
                          value: '${state.cars.length}',
                          label: isAr ? 'سياراتي' : 'My Cars',
                          onTap: () => context.go('/garage'),
                        ),
                        Container(width: 1, height: 28, color: Colors.white.withOpacity(0.14)),
                        _HeroStatCell(
                          value: AppFormatters.number(state.pointsBalance),
                          label: isAr ? 'نقاط Boost' : 'Boost Pts',
                          onTap: () => context.go('/rewards'),
                        ),
                        Container(width: 1, height: 28, color: Colors.white.withOpacity(0.14)),
                        _HeroStatCell(
                          value: '${state.favoriteCount}',
                          label: isAr ? 'المفضلة' : 'Saved',
                          onTap: () => context.go('/shop'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // 2. Quick Garage Switcher (tap to switch active car or add new)
          SectionHeader(
            title: isAr ? 'سياراتي في الجراج' : 'My Garage Cars',
            actionLabel: isAr ? '+ إضافة' : '+ Add',
            onActionTap: () => context.push('/garage/add-car'),
          ),
          const SizedBox(height: AppSpacing.headingToContent),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final car in state.cars) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                    child: PressableScale(
                      haptic: true,
                      onTap: () {
                        state.selectCar(car.id);
                        AppToast.show(
                          context,
                          isAr ? 'تم اختيار ${car.displayName}' : 'Active car: ${car.displayName}',
                          tone: AppToastTone.success,
                        );
                      },
                      child: AnimatedContainer(
                        duration: AppDurations.small,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: state.activeCar?.id == car.id
                              ? AppColors.inkOf(context)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: state.activeCar?.id == car.id
                                ? AppColors.inkOf(context)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BrandIcon(
                              brand: car.brand,
                              size: 18,
                              color: state.activeCar?.id == car.id
                                  ? Colors.white
                                  : AppColors.ink,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  car.displayName,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: state.activeCar?.id == car.id
                                        ? Colors.white
                                        : AppColors.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  car.plate,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 10.5,
                                    color: state.activeCar?.id == car.id
                                        ? Colors.white70
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // 3. Saved Delivery & Payment Defaults
          SectionHeader(
            title: isAr ? 'التوصيل والدفع الافتراضي' : 'Delivery & Payment',
            actionLabel: isAr ? 'تعديل' : 'Edit',
            onActionTap: () => _openDeliverySheet(context, state, isAr),
          ),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            onTap: () => _openDeliverySheet(context, state, isAr),
            child: Column(
              children: [
                Row(
                  children: [
                    const _ProfileIconBadge(icon: Icons.location_on_outlined),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.checkoutCity,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.checkoutAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                      textDirection: TextDirection.ltr,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.cardPadding),
                Row(
                  children: [
                    const _ProfileIconBadge(icon: Icons.payments_outlined),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Expanded(
                      child: Text(
                        paymentLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        isAr ? 'افتراضي' : 'Default',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // 4. Account & Services Hub (with live badges)
          SectionHeader(title: l10n.profileQuickLinks),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.receipt_long_rounded),
                  title: Text(l10n.invoicesTitle),
                  subtitle: state.unpaidInvoicesCount > 0
                      ? Text(
                          isAr
                              ? '${state.unpaidInvoicesCount} فاتورة غير مدفوعة'
                              : '${state.unpaidInvoicesCount} unpaid invoice',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                        )
                      : Text(
                          isAr ? '${state.invoices.length} فواتير وإيصالات حرارية' : '${state.invoices.length} invoices & receipts',
                          style: theme.textTheme.bodySmall,
                        ),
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
                  leading: const _ProfileIconBadge(icon: Icons.build_circle_outlined),
                  title: Text(isAr ? 'حجز موعد تعديل أو صيانة' : 'Reserve Styling & Service'),
                  trailing: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => context.push('/book-service'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.confirmation_number_outlined),
                  title: Text(l10n.rewardsTitle),
                  subtitle: Text(
                    isAr
                        ? '${state.availableCouponsCount} كوبونات متاحة • ${state.referralCode}'
                        : '${state.availableCouponsCount} coupons active • ${state.referralCode}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => context.go('/rewards'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _ProfileIconBadge(icon: Icons.notifications_outlined),
                  title: Text(l10n.notificationsTitle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.unreadNotificationsCount > 0)
                        Container(
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppPrimitives.turboRed500,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '${state.unreadNotificationsCount}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      Icon(
                        isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                        textDirection: TextDirection.ltr,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                  onTap: () => context.push('/notifications'),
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

          // 5. Language Switch (Instant Arabic RTL <-> English LTR)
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

          // 6. Theme & Color Controls
          SectionHeader(title: isAr ? 'تخصيص الألوان والمظهر' : 'Theme & Color Controls'),
          const SizedBox(height: AppSpacing.headingToContent),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.tinyGap),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ThemeToneButton(
                        label: isAr ? 'كحلي #0C192C' : 'Navy #0C192C',
                        swatch: AppPrimitives.charcoal950,
                        selected: !localeProvider.isPureBlack,
                        onTap: () => localeProvider.setPureBlack(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.tinyGap),
                    Expanded(
                      child: _ThemeToneButton(
                        label: isAr ? 'كربوني #000000' : 'Carbon #000000',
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
                        label: isAr ? 'كحلي / أزرق' : 'Navy / Blue',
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
                        label: isAr ? 'أزرق / كحلي' : 'Blue / Navy',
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

          // 7. Notification Preferences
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

          // 8. Boost Performance Direct Support & Branches Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Rw2haLogo(size: 32),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.garageContactTitle, style: theme.textTheme.titleSmall),
                          Text(
                            isAr ? 'مصر الجديدة (المقريزي) • مدينة نصر' : 'Heliopolis (Al-Maqrizi) • Nasr City',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.cardPadding),
                Row(
                  children: [
                    Expanded(
                      child: PressableScale(
                        haptic: true,
                        onTap: () => _showProfilePhoneSheet(context, isAr: isAr, isWhatsapp: true),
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
                        onPressed: () => _showProfilePhoneSheet(context, isAr: isAr, isWhatsapp: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          // 9. Social Media Strip
          const SocialLinksRow(),

          const SizedBox(height: AppSpacing.cardPadding),

          // 10. About Boost Performance + Referral Code
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Rw2haLogo(size: 32),
                    const SizedBox(width: AppSpacing.headingToContent),
                    Expanded(child: Text(l10n.profileAbout, style: theme.textTheme.titleMedium)),
                    Text(
                      'v1.0.0',
                      style: AppTheme.tabular(theme.textTheme.bodySmall),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.elementGap),
                Text(l10n.profileAboutDesc, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.headingToContent),
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: state.referralCode));
                    HapticFeedback.selectionClick();
                    AppToast.show(context, '${l10n.commonCopied}: ${state.referralCode}', tone: AppToastTone.success);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isAr ? 'كود الدعوة: ' : 'Referral: ',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          state.referralCode,
                          style: AppTheme.tabular(
                            theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.copy_rounded, size: 14, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditProfileSheet(BuildContext context, AppState state, bool isAr) async {
    final nameEnCtrl = TextEditingController(text: state.userName);
    final nameArCtrl = TextEditingController(text: state.userNameAr);
    final phoneCtrl = TextEditingController(text: state.userPhone);
    await showAppBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isAr ? 'تعديل الملف الشخصي' : 'Edit Driver Profile',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.cardPadding),
            TextField(
              controller: nameEnCtrl,
              decoration: InputDecoration(
                labelText: isAr ? 'الاسم بالإنجليزية' : 'First Name (English)',
              ),
            ),
            const SizedBox(height: AppSpacing.headingToContent),
            TextField(
              controller: nameArCtrl,
              decoration: InputDecoration(
                labelText: isAr ? 'الاسم بالعربية' : 'First Name (Arabic)',
              ),
            ),
            const SizedBox(height: AppSpacing.headingToContent),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: isAr ? 'رقم الهاتف' : 'Phone Number',
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AppPrimaryButton(
              label: isAr ? 'حفظ التغييرات' : 'Save Changes',
              onPressed: () {
                state.updateProfile(
                  nameEn: nameEnCtrl.text,
                  nameAr: nameArCtrl.text,
                  phone: phoneCtrl.text,
                );
                Navigator.of(sheetCtx).pop();
                AppToast.show(
                  context,
                  isAr ? 'تم تحديث بيانات الحساب' : 'Profile updated',
                  tone: AppToastTone.success,
                );
              },
            ),
          ],
        );
      },
    );
    nameEnCtrl.dispose();
    nameArCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _openDeliverySheet(BuildContext context, AppState state, bool isAr) async {
    final cityCtrl = TextEditingController(text: state.checkoutCity);
    final addrCtrl = TextEditingController(text: state.checkoutAddress);
    String method = state.checkoutPaymentMethod;

    await showAppBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isAr ? 'العنوان وطريقة الدفع الافتراضية' : 'Default Delivery & Payment',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              TextField(
                controller: cityCtrl,
                decoration: InputDecoration(
                  labelText: isAr ? 'المدينة / المحافظة' : 'City / Governorate',
                ),
              ),
              const SizedBox(height: AppSpacing.headingToContent),
              TextField(
                controller: addrCtrl,
                decoration: InputDecoration(
                  labelText: isAr ? 'العنوان بالتفصيل' : 'Street Address',
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              Text(
                isAr ? 'طريقة الدفع المفضلة' : 'Preferred Payment',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.elementGap),
              Wrap(
                spacing: AppSpacing.elementGap,
                children: [
                  for (final opt in [
                    ('cod', isAr ? 'عند الاستلام' : 'Cash on Delivery'),
                    ('card', isAr ? 'بطاقة بنكية' : 'Card'),
                    ('wallet', isAr ? 'محفظة' : 'Wallet'),
                  ])
                    ChoiceChip(
                      label: Text(opt.$2),
                      selected: method == opt.$1,
                      onSelected: (_) => setSheetState(() => method = opt.$1),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              AppPrimaryButton(
                label: isAr ? 'حفظ الإعدادات' : 'Save Defaults',
                onPressed: () {
                  state.updateDeliveryDefaults(
                    city: cityCtrl.text,
                    address: addrCtrl.text,
                    paymentMethod: method,
                  );
                  Navigator.of(ctx).pop();
                  AppToast.show(
                    context,
                    isAr ? 'تم حفظ عنوان التوصيل والدفع' : 'Delivery & payment saved',
                    tone: AppToastTone.success,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
    cityCtrl.dispose();
    addrCtrl.dispose();
  }

  void _showProfilePhoneSheet(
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
}

class _HeroStatCell extends StatelessWidget {
  const _HeroStatCell({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Text(
                value,
                style: AppTheme.tabular(
                  theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.72),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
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
            color: selected ? AppColors.inkOf(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.white70 : AppColors.border,
                    width: 1.5,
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
            color: selected ? AppColors.inkOf(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: firstColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? Colors.white70 : AppColors.border),
                ),
              ),
              const SizedBox(width: 3),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: secondColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? Colors.white70 : AppColors.border),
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
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, color: AppColors.ink, size: AppIconSize.md),
    );
  }
}
