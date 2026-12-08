import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

/// Soft skeleton shimmer loader (replaces spinners everywhere), then cross-fades into content (200 ms).
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Opacity(opacity: 0.7, child: widget.child);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.45 + (_controller.value * 0.4),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = AppRadius.md,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Shows a skeleton list for 600 ms on first load, then cross-fades into [child] in 200 ms.
class SkeletonCrossFade extends StatefulWidget {
  const SkeletonCrossFade({
    super.key,
    required this.skeleton,
    required this.child,
    this.delay = AppDurations.skeletonDelay,
  });

  final Widget skeleton;
  final Widget child;
  final Duration delay;

  @override
  State<SkeletonCrossFade> createState() => _SkeletonCrossFadeState();
}

class _SkeletonCrossFadeState extends State<SkeletonCrossFade> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _ready = true;
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) setState(() => _ready = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: disableAnimations ? Duration.zero : AppDurations.small,
      child: _ready
          ? KeyedSubtree(key: const ValueKey('content'), child: widget.child)
          : KeyedSubtree(key: const ValueKey('skeleton'), child: SkeletonShimmer(child: widget.skeleton)),
    );
  }
}
