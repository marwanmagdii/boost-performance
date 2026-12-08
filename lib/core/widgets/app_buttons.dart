import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/app_tokens.dart';
import 'app_card.dart';

/// Primary CTA button (10% accent color, 48px+ touch target, 0.96 press scale, haptic).
/// Enforce Von Restorff: only ONE primary button per viewport.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    final child = icon != null
        ? Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppIconSize.md, color: enabled ? Colors.white : AppColors.textMuted),
              const SizedBox(width: AppSpacing.elementGap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: enabled ? Colors.white : AppColors.textMuted,
                      ),
                ),
              ),
            ],
          )
        : Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: enabled ? Colors.white : AppColors.textMuted,
                ),
          );

    final surface = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.small,
      curve: AppCurves.enter,
      constraints: const BoxConstraints(
        minHeight: AppSpacing.minTapTarget,
        minWidth: AppSpacing.minTapTarget,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.outerPadding,
        vertical: AppSpacing.listRowVertical,
      ),
      decoration: BoxDecoration(
        color: enabled ? AppColors.primaryOf(context) : AppColors.border,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Center(widthFactor: expand ? null : 1.0, child: child),
    );

    final interactive = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: PressableScale(
        onTap: enabled ? onPressed : null,
        haptic: true,
        child: surface,
      ),
    );

    if (!expand) return interactive;
    return SizedBox(width: double.infinity, child: interactive);
  }
}

/// Secondary outlined button (48px+ touch target, 0.96 press scale, cancel on drag).
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg = !enabled
        ? AppColors.textMuted
        : (destructive ? AppColors.danger : AppColors.text);
    final border = !enabled
        ? AppColors.border
        : (destructive ? AppColors.danger.withOpacity(0.45) : AppColors.border);

    final child = icon != null
        ? Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppIconSize.md, color: fg),
              const SizedBox(width: AppSpacing.elementGap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
                ),
              ),
            ],
          )
        : Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
          );

    final surface = Container(
      constraints: const BoxConstraints(
        minHeight: AppSpacing.minTapTarget,
        minWidth: AppSpacing.minTapTarget,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.listRowVertical,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Center(widthFactor: expand ? null : 1.0, child: child),
    );

    final interactive = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: PressableScale(
        onTap: enabled ? onPressed : null,
        child: surface,
      ),
    );

    if (!expand) return interactive;
    return SizedBox(width: double.infinity, child: interactive);
  }
}

/// Tonal copy button whose icon cross-fades into a checkmark for 1.5s on tap.
class CopyActionButton extends StatefulWidget {
  const CopyActionButton({
    super.key,
    required this.valueToCopy,
    required this.copyLabel,
    required this.copiedLabel,
    this.onCopied,
  });

  final String valueToCopy;
  final String copyLabel;
  final String copiedLabel;
  final VoidCallback? onCopied;

  @override
  State<CopyActionButton> createState() => _CopyActionButtonState();
}

class _CopyActionButtonState extends State<CopyActionButton> {
  bool _copied = false;

  Future<void> _handleCopy() async {
    await Clipboard.setData(ClipboardData(text: widget.valueToCopy));
    HapticFeedback.lightImpact();
    widget.onCopied?.call();
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return PressableScale(
      onTap: _handleCopy,
      child: AnimatedContainer(
        duration: disableAnimations ? Duration.zero : AppDurations.small,
        curve: AppCurves.enter,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.headingToContent,
          vertical: AppSpacing.elementGap,
        ),
        decoration: BoxDecoration(
          color: _copied ? AppColors.successTint : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: disableAnimations ? Duration.zero : AppDurations.small,
              child: Icon(
                _copied ? Icons.check_rounded : Icons.copy_rounded,
                key: ValueKey(_copied),
                size: AppIconSize.sm,
                color: _copied ? AppColors.success : AppColors.ink,
              ),
            ),
            const SizedBox(width: AppSpacing.tinyGap),
            Text(
              _copied ? widget.copiedLabel : widget.copyLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: _copied ? AppColors.success : AppColors.ink,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
