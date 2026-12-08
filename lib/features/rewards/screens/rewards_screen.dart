import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/rw2ha_logo.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';
import '../widgets/coupon_ticket_card.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final TextEditingController _couponInput = TextEditingController();
  int _selectedSegment = 0; // 0: Coupons, 1: Refer, 2: History
  CouponStatus _couponTab = CouponStatus.available;
  String? _couponError;
  int _shakeTrigger = 0;

  @override
  void dispose() {
    _couponInput.dispose();
    super.dispose();
  }

  void _applyCoupon(AppState state, String code) {
    final l10n = AppLocalizations.of(context);
    final check = state.applyCouponCode(code, ignoreMinimum: true);
    setState(() {
      switch (check.result) {
        case CouponValidationResult.valid:
          _couponError = null;
          _couponInput.clear();
          AppToast.show(
            context,
            l10n.rewardsCouponSaved(check.coupon!.code),
            tone: AppToastTone.success,
          );
        case CouponValidationResult.notFound:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrNotFound;
          _shakeTrigger++;
        case CouponValidationResult.expired:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrExpired;
          _shakeTrigger++;
        case CouponValidationResult.alreadyUsed:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrUsed;
          _shakeTrigger++;
        case CouponValidationResult.belowMinimum:
          HapticFeedback.mediumImpact();
          _couponError = l10n.rewardsCouponErrMin(AppFormatters.number(check.missingAmount));
          _shakeTrigger++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    const nextTierPoints = 2000;
    final tierProgress = (state.pointsBalance / nextTierPoints).clamp(0.0, 1.0);

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.root,
        title: l10n.rewardsTitle,
        isScrolled: isScrolled,
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.outerPadding,
          AppSpacing.cardPadding,
          AppSpacing.outerPadding,
          AppSpacing.sectionGap,
        ),
        children: [
          // Boost Club VIP Membership Pass
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadows.elevated,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Stack(
                children: [
                  Container(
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
                            const Rw2haLogo(size: 36),
                            const SizedBox(width: AppSpacing.headingToContent),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAr ? 'عضوية Boost Club' : 'Boost Club Pass',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '@boost_performance11',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withOpacity(0.72),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppPrimitives.turboRed500,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded, size: 13, color: Colors.white),
                                  const SizedBox(width: 3),
                                  Text(
                                    isAr ? 'عضو تيربو' : 'TURBO VIP',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sectionGap),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.rewardsPointsBalance,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withOpacity(0.74),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  AnimatedCountText(
                                    value: state.pointsBalance,
                                    formatter: (v) => '${AppFormatters.number(v)} ${l10n.commonPts}',
                                    style: AppTheme.tabular(
                                      theme.textTheme.displaySmall?.copyWith(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: Colors.white.withOpacity(0.18)),
                              ),
                              child: Text(
                                l10n.rewardsCashValue(AppFormatters.number(state.pointsCashValueEgp)),
                                style: AppTheme.tabular(
                                  theme.textTheme.labelMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.cardPadding),
                        // Next perk progress
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: tierProgress,
                            minHeight: 6,
                            backgroundColor: Colors.white.withOpacity(0.16),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.elementGap),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.rewardsRateNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withOpacity(0.74),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Text(
                              isAr
                                  ? '${AppFormatters.number(state.pointsBalance)} / ${AppFormatters.number(nextTierPoints)}'
                                  : '${AppFormatters.number(state.pointsBalance)} / ${AppFormatters.number(nextTierPoints)} pts',
                              style: AppTheme.tabular(
                                theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          // Boost Styling Punch Card (4 installs -> 5th FREE Wash + Photoshoot + Air Freshener)
          _BoostStylingPunchCard(doneCount: state.oilPunchCount),

          const SizedBox(height: AppSpacing.sectionGap),

          // Segmented control: Coupons | Refer | History
          Container(
            padding: const EdgeInsets.all(AppSpacing.microGap),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _SegmentTab(
                  label: l10n.rewardsTabCoupons,
                  selected: _selectedSegment == 0,
                  onTap: () => setState(() => _selectedSegment = 0),
                ),
                _SegmentTab(
                  label: l10n.rewardsTabRefer,
                  selected: _selectedSegment == 1,
                  onTap: () => setState(() => _selectedSegment = 1),
                ),
                _SegmentTab(
                  label: l10n.rewardsTabHistory,
                  selected: _selectedSegment == 2,
                  onTap: () => setState(() => _selectedSegment = 2),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.cardPadding),

          if (_selectedSegment == 0) _buildCouponsView(context, state, l10n, lang, theme),
          if (_selectedSegment == 1) _buildReferView(context, state, l10n, theme),
          if (_selectedSegment == 2) _buildHistoryView(context, state, l10n, lang, theme),
        ],
      ),
    );
  }

  Widget _buildCouponsView(
    BuildContext context,
    AppState state,
    AppLocalizations l10n,
    String lang,
    ThemeData theme,
  ) {
    final coupons = state.coupons.where((c) => c.status == _couponTab).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShakeWidget(
          shakeTrigger: _shakeTrigger,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _couponInput,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) {
                    if (_couponError != null) setState(() => _couponError = null);
                  },
                  decoration: InputDecoration(
                    hintText: l10n.cartPromoHint,
                    errorText: _couponError,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.elementGap),
              AppPrimaryButton(
                label: l10n.commonApply,
                expand: false,
                onPressed: () => _applyCoupon(state, _couponInput.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPadding),

        // Available / Used / Expired chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final st in CouponStatus.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                  child: ChoiceChip(
                    label: Text(switch (st) {
                      CouponStatus.available => l10n.rewardsCouponsAvailable,
                      CouponStatus.used => l10n.rewardsCouponsUsed,
                      CouponStatus.expired => l10n.rewardsCouponsExpired,
                    }),
                    selected: _couponTab == st,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _couponTab = st);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.headingToContent),

        if (coupons.isEmpty)
          EmptyStateView(
            icon: Icons.confirmation_number_outlined,
            message: l10n.rewardsCouponEmpty,
          )
        else
          for (int i = 0; i < coupons.length; i++) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
              child: Dismissible(
                key: ValueKey(coupons[i].code),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  final code = coupons[i].code;
                  final undo = state.deleteCoupon(code);
                  AppToast.show(
                    context,
                    l10n.commonDeletedUndo(code),
                    actionLabel: l10n.commonUndo,
                    onAction: undo,
                  );
                },
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.outerPadding),
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                ),
                child: CouponTicketCard(
                  coupon: coupons[i],
                  isActiveInCart: state.activeCouponCode == coupons[i].code,
                  onApply: coupons[i].status == CouponStatus.available
                      ? () => _applyCoupon(state, coupons[i].code)
                      : null,
                ),
              ),
            ),
          ],
      ],
    );
  }

  Widget _buildReferView(BuildContext context, AppState state, AppLocalizations l10n, ThemeData theme) {
    final steps = [l10n.rewardsReferStep1, l10n.rewardsReferStep2, l10n.rewardsReferStep3];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.rewardsReferTitle, style: theme.textTheme.titleMedium)),
              StatusChip(
                label: l10n.rewardsReferJoined(state.referredFriends),
                tone: StatusTone.success,
                icon: Icons.people_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          Text(l10n.rewardsReferCodeLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.tinyGap),
          Row(
            children: [
              Expanded(
                child: Text(
                  state.referralCode,
                  style: AppTheme.tabular(theme.textTheme.titleMedium),
                ),
              ),
              CopyActionButton(
                valueToCopy: state.referralCode,
                copyLabel: l10n.commonCopy,
                copiedLabel: l10n.commonCopied,
              ),
            ],
          ),
          const Divider(height: AppSpacing.sectionGap),
          for (int i = 0; i < steps.length; i++) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.headingToContent),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.headingToContent),
                  Expanded(child: Text(steps[i], style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.elementGap),
          AppPrimaryButton(
            label: l10n.commonShare,
            icon: Icons.share_outlined,
            onPressed: () => AppToast.show(context, l10n.rewardsReferShareToast, tone: AppToastTone.success),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryView(
    BuildContext context,
    AppState state,
    AppLocalizations l10n,
    String lang,
    ThemeData theme,
  ) {
    final history = state.pointsHistory;
    if (history.isEmpty) {
      return EmptyStateView(
        icon: Icons.history_rounded,
        message: l10n.rewardsHistoryEmpty,
      );
    }

    final Map<String, List<PointsEntry>> grouped = {};
    for (final entry in history) {
      final key = AppFormatters.monthYear(entry.date, lang);
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((group) {
        return Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sectionGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(group.key, style: theme.textTheme.titleSmall?.copyWith(color: AppColors.textMuted)),
              const SizedBox(height: AppSpacing.headingToContent),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (int i = 0; i < group.value.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.cardPadding,
                          vertical: AppSpacing.listRowVertical,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(group.value[i].title.of(lang), style: theme.textTheme.bodyMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.dateShort(group.value[i].date, lang),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.elementGap),
                            Text(
                              '${group.value[i].isEarned ? '+' : '-'}${AppFormatters.number(group.value[i].points)} ${l10n.commonPts}',
                              style: AppTheme.tabular(
                                theme.textTheme.labelMedium?.copyWith(
                                  color: group.value[i].isEarned ? AppColors.success : AppColors.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : AppDurations.small,
          constraints: const BoxConstraints(minHeight: 44),
          decoration: BoxDecoration(
            color: selected ? AppColors.inkOf(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.textMuted,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoostStylingPunchCard extends StatefulWidget {
  const _BoostStylingPunchCard({required this.doneCount});

  final int doneCount;

  @override
  State<_BoostStylingPunchCard> createState() => _BoostStylingPunchCardState();
}

class _BoostStylingPunchCardState extends State<_BoostStylingPunchCard> with SingleTickerProviderStateMixin {
  late final AnimationController _popController;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: AppDurations.punchPop,
    );
  }

  @override
  void didUpdateWidget(covariant _BoostStylingPunchCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doneCount != widget.doneCount && !MediaQuery.disableAnimationsOf(context)) {
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final done = widget.doneCount.clamp(0, 5);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'مكافأة تجهيز Boost' : 'Boost Styling Streak',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAr
                          ? '4 زيارات تجهيز والخامسة غسيل وسيشن تصوير ومعطر مجاناً'
                          : '4 styling installs → 5th FREE wash, pro photoshoot & freshener',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.elementGap),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$done / 5',
                  style: AppTheme.tabular(
                    theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              final isFreeSlot = index == 4;
              final filled = index < done;
              final isNewest = index == done - 1;

              Widget circle = AnimatedContainer(
                duration: disableAnimations ? Duration.zero : AppDurations.small,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? AppColors.primaryOf(context)
                      : (isFreeSlot ? AppPrimitives.turboRed50 : AppColors.surfaceSubtle),
                  border: Border.all(
                    color: filled
                        ? AppColors.primaryOf(context)
                        : (isFreeSlot ? AppPrimitives.turboRed500 : AppColors.border),
                    width: isFreeSlot ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: isFreeSlot
                      ? Text(
                          l10n.rewardsPunchFree,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: filled ? Colors.white : AppPrimitives.turboRed500,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        )
                      : Icon(
                          filled ? Icons.check_rounded : Icons.auto_awesome_rounded,
                          size: AppIconSize.md,
                          color: filled ? Colors.white : AppColors.textMuted,
                        ),
                ),
              );

              if (isNewest && !disableAnimations) {
                circle = AnimatedBuilder(
                  animation: _popController,
                  builder: (ctx, child) {
                    final t = _popController.value;
                    final scale = t < 0.5 ? 1.0 + (t * 0.24) : 1.12 - ((t - 0.5) * 0.24);
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: circle,
                );
              }

              return circle;
            }),
          ),
        ],
      ),
    );
  }
}
