import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../l10n/generated/app_localizations.dart';
import '../tokens/app_tokens.dart';

/// Floating charcoal bottom navigation dock with 48px+ touch targets,
/// ultra-subtle ambient shadow, crisp active pill, and subtle haptic feedback.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final destinations = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.directions_car_outlined, activeIcon: Icons.directions_car_rounded, label: l10n.navGarage),
      (icon: Icons.storefront_outlined, activeIcon: Icons.storefront_rounded, label: l10n.navShop),
      (icon: Icons.card_giftcard_outlined, activeIcon: Icons.card_giftcard_rounded, label: l10n.navRewards),
      (icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: l10n.navProfile),
    ];

    return Scaffold(
      extendBody: false,
      body: AnimatedSwitcher(
        duration: disableAnimations ? Duration.zero : AppDurations.small,
        switchInCurve: AppCurves.enter,
        switchOutCurve: AppCurves.leave,
        child: KeyedSubtree(
          key: ValueKey(navigationShell.currentIndex),
          child: navigationShell,
        ),
      ),
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.headingToContent,
              AppSpacing.microGap,
              AppSpacing.headingToContent,
              AppSpacing.elementGap,
            ),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.inkOf(context),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: AppShadows.elevated,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: Row(
                  children: List.generate(destinations.length, (i) {
                    final dest = destinations[i];
                    final selected = navigationShell.currentIndex == i;
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: dest.label,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            navigationShell.goBranch(
                              i,
                              initialLocation: i == navigationShell.currentIndex,
                            );
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedContainer(
                                duration: disableAnimations ? Duration.zero : AppDurations.small,
                                curve: AppCurves.enter,
                                padding: EdgeInsets.symmetric(
                                  horizontal: selected ? 14 : 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Icon(
                                  selected ? dest.activeIcon : dest.icon,
                                  size: AppIconSize.md,
                                  color: selected ? AppColors.primaryOf(context) : Colors.white60,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.microGap),
                              Text(
                                dest.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontSize: 11,
                                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                      color: selected ? Colors.white : Colors.white60,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
