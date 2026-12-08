import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/app_tokens.dart';

enum DynamicButtonVariant { primary, secondary }
enum DynamicButtonWidth { content, full }

/// Animated button with smooth width transitions (`AnimatedSize`),
/// vertical slide-and-fade icon/label swaps, and 0.97 press scale.
class DynamicButton extends StatefulWidget {
  const DynamicButton({
    super.key,
    required this.label,
    this.icon,
    this.stateKey,
    this.variant = DynamicButtonVariant.primary,
    this.width = DynamicButtonWidth.content,
    this.height = 44,
    this.onPressed,
  });

  final String label;
  final Widget? icon;
  final Object? stateKey;
  final DynamicButtonVariant variant;
  final DynamicButtonWidth width;
  final double height;
  final VoidCallback? onPressed;

  @override
  State<DynamicButton> createState() => _DynamicButtonState();
}

class _DynamicButtonState extends State<DynamicButton> {
  static const Curve _uiEaseOut = Cubic(0.23, 1, 0.32, 1);
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isPrimary = widget.variant == DynamicButtonVariant.primary;
    final disabled = widget.onPressed == null;
    final bg = isPrimary
        ? (disabled ? AppColors.ink.withOpacity(0.55) : AppColors.inkOf(context))
        : AppColors.surface;
    final fg = isPrimary ? Colors.white : AppColors.ink;
    final borderColor = isPrimary ? Colors.transparent : AppColors.border;

    final animKey = ValueKey<Object?>(widget.stateKey ?? widget.label);

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
              switchInCurve: _uiEaseOut,
              switchOutCurve: _uiEaseOut,
              transitionBuilder: (child, animation) => _slideFadeTransition(
                child: child,
                animation: animation,
                reduceMotion: reduceMotion,
              ),
              child: KeyedSubtree(
                key: animKey,
                child: IconTheme(
                  data: IconThemeData(color: fg, size: 16),
                  child: widget.icon!,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          switchInCurve: _uiEaseOut,
          switchOutCurve: _uiEaseOut,
          transitionBuilder: (child, animation) => _slideFadeTransition(
            child: child,
            animation: animation,
            reduceMotion: reduceMotion,
          ),
          child: Text(
            widget.label,
            key: ValueKey<String>(widget.label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );

    if (widget.width == DynamicButtonWidth.content) {
      content = AnimatedSize(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
        curve: _uiEaseOut,
        alignment: Alignment.center,
        child: content,
      );
    }

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              HapticFeedback.selectionClick();
              widget.onPressed?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 150),
        curve: _uiEaseOut,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          curve: _uiEaseOut,
          width: widget.width == DynamicButtonWidth.full ? double.infinity : null,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: isPrimary ? AppShadows.soft : null,
          ),
          child: Center(
            widthFactor: widget.width == DynamicButtonWidth.full ? null : 1.0,
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _slideFadeTransition({
    required Widget child,
    required Animation<double> animation,
    required bool reduceMotion,
  }) {
    if (reduceMotion) {
      return FadeTransition(opacity: animation, child: child);
    }
    final isIncoming = animation.status == AnimationStatus.forward ||
        animation.status == AnimationStatus.completed;
    final beginOffset = isIncoming ? const Offset(0, 0.45) : const Offset(0, -0.45);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}
