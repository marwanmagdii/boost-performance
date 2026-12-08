import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

/// Progress bar that animates from 0 to target value on first view (600 ms)
/// and tweens smoothly on subsequent updates.
// UX Law: Goal-Gradient — clear visual progress motivates maintenance and shipping milestones.
class AnimatedProgressBar extends StatefulWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.backgroundColor = AppColors.border,
    this.height = 8,
  });

  final double value;
  final Color color;
  final Color backgroundColor;
  final double height;

  @override
  State<AnimatedProgressBar> createState() => _AnimatedProgressBarState();
}

class _AnimatedProgressBarState extends State<AnimatedProgressBar> {
  double _from = 0;

  @override
  void didUpdateWidget(covariant AnimatedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _from = oldWidget.value.clamp(0.0, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final clamped = widget.value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: widget.backgroundColor),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: disableAnimations ? clamped : _from, end: clamped),
              duration: disableAnimations ? Duration.zero : AppDurations.progress,
              curve: AppCurves.enter,
              builder: (context, progress, _) {
                return FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: progress,
                  child: AnimatedContainer(
                    duration: disableAnimations ? Duration.zero : AppDurations.small,
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
