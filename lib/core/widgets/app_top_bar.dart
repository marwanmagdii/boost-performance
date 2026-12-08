import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../tokens/app_tokens.dart';

enum AppTopBarVariant { root, detail, productDetail, flow }

class AppTopBarAction {
  const AppTopBarAction({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.badgeCount,
    this.active = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool active;
}

/// Reusable top bar with 4 variants, fixed height (56 + status bar),
/// 48px touch targets, and consistent charcoal chrome.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.variant,
    this.title,
    this.subtitle,
    this.leadingWidget,
    this.stepText,
    this.progress,
    this.isScrolled = false,
    this.showBack = true,
    this.useCloseIcon = false,
    this.onBack,
    this.actions = const [],
    this.showProductCart = true,
    this.productCartCount = 0,
    this.onProductCartTap,
    this.cartSemanticLabel = 'Cart',
    this.backSemanticLabel = 'Back',
  });

  final AppTopBarVariant variant;
  final String? title;
  final String? subtitle;
  final Widget? leadingWidget;
  final String? stepText;
  final double? progress;
  final bool isScrolled;
  final bool showBack;
  final bool useCloseIcon;
  final VoidCallback? onBack;
  final List<AppTopBarAction> actions;
  final bool showProductCart;
  final int productCartCount;
  final VoidCallback? onProductCartTap;
  final String cartSemanticLabel;
  final String backSemanticLabel;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.topBarHeight);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final dur = disableAnimations ? Duration.zero : AppDurations.small;

    if (variant == AppTopBarVariant.productDetail) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SizedBox(
          height: AppSpacing.topBarHeight + topPadding,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: topPadding,
              start: AppSpacing.outerPadding - 4,
              end: AppSpacing.outerPadding - 4,
            ),
            child: Row(
              children: [
                _TranslucentCircleButton(
                  icon: Icons.arrow_back_rounded,
                  semanticLabel: backSemanticLabel,
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                AnimatedSlide(
                  duration: disableAnimations ? Duration.zero : AppDurations.headerShow,
                  curve: showProductCart ? AppCurves.enter : AppCurves.leave,
                  offset: showProductCart ? Offset.zero : const Offset(0, -1.5),
                  child: AnimatedOpacity(
                    duration: disableAnimations ? Duration.zero : AppDurations.headerShow,
                    opacity: showProductCart ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !showProductCart,
                      child: _TranslucentCircleButton(
                        icon: Icons.shopping_bag_outlined,
                        semanticLabel: cartSemanticLabel,
                        badgeCount: productCartCount,
                        onTap: onProductCartTap ?? () {},
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final bgColor = AppColors.inkOf(context);
    final borderColor = isScrolled ? Colors.white.withOpacity(0.12) : Colors.transparent;
    final visibleActions = variant == AppTopBarVariant.flow
        ? const <AppTopBarAction>[]
        : actions.take(2).toList();

    final hasLeading = variant == AppTopBarVariant.detail || variant == AppTopBarVariant.flow;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AnimatedContainer(
        duration: dur,
        curve: AppCurves.enter,
        height: AppSpacing.topBarHeight + topPadding,
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            bottom: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: topPadding),
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: hasLeading ? AppSpacing.elementGap : AppSpacing.outerPadding,
                  end: visibleActions.isNotEmpty ? AppSpacing.elementGap : AppSpacing.outerPadding,
                ),
                child: Row(
                  children: [
                    if (hasLeading && showBack)
                      _TopBarIconButton(
                        icon: useCloseIcon ? Icons.close_rounded : Icons.arrow_back_rounded,
                        semanticLabel: backSemanticLabel,
                        onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      ),
                    if (hasLeading && showBack) const SizedBox(width: AppSpacing.microGap),
                    if (leadingWidget != null && !hasLeading) ...[
                      leadingWidget!,
                      if (title != null && title!.isNotEmpty)
                        const SizedBox(width: AppSpacing.headingToContent),
                    ],
                    Expanded(
                      child: variant == AppTopBarVariant.flow && stepText != null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title ?? '',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  stepText!,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            )
                          : (title != null && title!.isNotEmpty)
                              ? (subtitle != null && subtitle!.isNotEmpty)
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title!,
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                color: Colors.white,
                                                height: 1.15,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          subtitle!,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Colors.white70,
                                                height: 1.25,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      title!,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    )
                              : const SizedBox.shrink(),
                    ),
                    for (int i = 0; i < visibleActions.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.microGap),
                      _TopBarIconButton(
                        icon: visibleActions[i].icon,
                        semanticLabel: visibleActions[i].semanticLabel,
                        badgeCount: visibleActions[i].badgeCount,
                        active: visibleActions[i].active,
                        onTap: visibleActions[i].onTap,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (variant == AppTopBarVariant.flow && progress != null)
              SizedBox(
                height: 2,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress!.clamp(0.0, 1.0)),
                  duration: disableAnimations ? Duration.zero : AppDurations.sheet,
                  curve: AppCurves.enter,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 2,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Scaffold wrapper that smoothly hides the [topBar] when scrolling down
/// and brings it back fast (<0.5s, 220ms) when scrolling up.
class AutoHideTopBarScaffold extends StatefulWidget {
  const AutoHideTopBarScaffold({
    super.key,
    required this.topBarBuilder,
    required this.body,
    this.bottomBar,
    this.backgroundColor,
    this.enableAutoHide = true,
  });

  final Widget Function(BuildContext context, bool isScrolled) topBarBuilder;
  final Widget body;
  final Widget? bottomBar;
  final Color? backgroundColor;
  final bool enableAutoHide;

  @override
  State<AutoHideTopBarScaffold> createState() => _AutoHideTopBarScaffoldState();
}

class _AutoHideTopBarScaffoldState extends State<AutoHideTopBarScaffold> {
  bool _headerVisible = true;
  bool _isScrolled = false;

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final pixels = notification.metrics.pixels;
    final scrolled = pixels > 8;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }

    if (!widget.enableAutoHide) return false;

    if (pixels <= 8) {
      if (!_headerVisible) setState(() => _headerVisible = true);
      return false;
    }

    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.reverse && _headerVisible && pixels > 48) {
        setState(() => _headerVisible = false);
      } else if (notification.direction == ScrollDirection.forward && !_headerVisible) {
        setState(() => _headerVisible = true);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final totalHeaderHeight = AppSpacing.topBarHeight + topPadding;

    return Scaffold(
      backgroundColor: widget.backgroundColor ?? AppColors.background,
      bottomNavigationBar: widget.bottomBar,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: Column(
          children: [
            ClipRect(
              child: AnimatedContainer(
                duration: disableAnimations
                    ? Duration.zero
                    : (_headerVisible ? AppDurations.headerShow : AppDurations.headerHide),
                curve: _headerVisible ? AppCurves.enter : AppCurves.leave,
                height: _headerVisible ? totalHeaderHeight : topPadding,
                color: AppColors.inkOf(context),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: widget.topBarBuilder(context, _isScrolled),
                ),
              ),
            ),
            Expanded(child: widget.body),
          ],
        ),
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.badgeCount,
    this.active = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: AppSpacing.minTapTarget,
        height: AppSpacing.minTapTarget,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            customBorder: const CircleBorder(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: AppIconSize.lg,
                  color: active ? AppColors.primary : Colors.white,
                ),
                if (badgeCount != null && badgeCount! > 0)
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: _AnimatedCartBadge(count: badgeCount!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TranslucentCircleButton extends StatelessWidget {
  const _TranslucentCircleButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: AppSpacing.minTapTarget,
        height: AppSpacing.minTapTarget,
        child: Center(
          child: Material(
            color: AppColors.surface.withOpacity(0.88),
            shape: const CircleBorder(),
            elevation: 0,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(icon, size: AppIconSize.md, color: AppColors.text),
                    if (badgeCount != null && badgeCount! > 0)
                      PositionedDirectional(
                        top: 2,
                        end: 2,
                        child: _AnimatedCartBadge(count: badgeCount!),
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

class _AnimatedCartBadge extends StatefulWidget {
  const _AnimatedCartBadge({required this.count});

  final int count;

  @override
  State<_AnimatedCartBadge> createState() => _AnimatedCartBadgeState();
}

class _AnimatedCartBadgeState extends State<_AnimatedCartBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.small);
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: AppCurves.enter));
  }

  @override
  void didUpdateWidget(covariant _AnimatedCartBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.count > 99 ? '99+' : '${widget.count}';
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        decoration: BoxDecoration(
          color: AppColors.primaryOf(context),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
