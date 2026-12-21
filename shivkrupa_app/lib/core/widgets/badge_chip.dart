import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Small pill badges used across product cards and detail screens —
/// discount %, NEW, in-stock status. See FLUTTER_APP_SPEC.md §5.4.
class BadgeChip extends StatelessWidget {
  const BadgeChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = true,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  factory BadgeChip.discount(String percentLabel) =>
      BadgeChip(label: percentLabel, color: AppColors.info);

  factory BadgeChip.newItem() =>
      const BadgeChip(label: 'NEW', color: AppColors.success);

  factory BadgeChip.inStock() => BadgeChip(
        label: 'In Stock',
        color: AppColors.success,
        icon: Icons.check_circle,
        filled: false,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: filled ? Colors.white : color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.caption(color: filled ? Colors.white : color)
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
