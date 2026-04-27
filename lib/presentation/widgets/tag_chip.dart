import 'package:flutter/material.dart';
import '../../core/config/app_colors.dart';

class TagChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDelete;
  final bool isCrimson;

  const TagChip({
    super.key,
    required this.label,
    this.onDelete,
    this.isCrimson = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCrimson
            ? AppColors.crimson.withOpacity(0.1)
            : (isDark ? AppColors.darkInset : AppColors.lightInset),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isCrimson ? AppColors.red300 : null,
              fontSize: 13,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onDelete,
              child: Icon(Icons.close, size: 14, color: isCrimson ? AppColors.red300 : null),
            ),
          ],
        ],
      ),
    );
  }
}
