import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/app_tokens.dart';

/// Instant tactile press feedback: scales subtly to 0.96 + slight opacity shift
/// on pointer-down, and cancels cleanly if the user drags away.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.haptic = false,
    this.scaleDown = 0.96,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool haptic;
  final double scaleDown;
  final BorderRadius? borderRadius;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final active = _pressed && widget.onTap != null;
    final scale = (active && !disableAnimations) ? widget.scaleDown : 1.0;
    final opacity = active ? 0.88 : 1.0;

    return Listener(
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
        onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
        onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) {
                  HapticFeedback.lightImpact();
                }
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: scale,
          duration: disableAnimations ? Duration.zero : AppDurations.press,
          curve: AppCurves.enter,
          child: AnimatedOpacity(
            opacity: opacity,
            duration: disableAnimations ? Duration.zero : AppDurations.press,
            curve: AppCurves.enter,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Calm surface card on the 8px grid: 16px radius, 1px hairline border,
/// ultra-subtle ambient shadow, and tactile press-scale when interactive.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.border,
    this.elevated = false,
    this.radius = AppRadius.lg,
    this.haptic = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final bool elevated;
  final double radius;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: elevated ? AppShadows.elevated : AppShadows.soft,
      ),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: borderColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding ?? const EdgeInsetsDirectional.all(AppSpacing.cardPadding),
          child: child,
        ),
      ),
    );

    if (onTap == null) return card;

    return PressableScale(
      onTap: onTap,
      haptic: haptic,
      borderRadius: borderRadius,
      child: card,
    );
  }
}
