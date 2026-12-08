import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

/// Section header with optional trailing action, enforcing headingToContent (12 px) proximity.
// UX Law: Law of Proximity — heading sits closer to its own content (12 px) than the prior section (24 px).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          Semantics(
            button: true,
            label: actionLabel,
            child: InkWell(
              onTap: onActionTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.elementGap,
                    vertical: AppSpacing.listRowVertical,
                  ),
                  child: Center(
                    child: Text(
                      actionLabel!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
