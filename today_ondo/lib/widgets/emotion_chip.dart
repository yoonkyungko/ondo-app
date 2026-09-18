import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmotionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const EmotionChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? color.withValues(alpha: 0.15) : AppTheme.surface,
          border: Border.all(
            color: isSelected ? color : AppTheme.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.emotionLabel.copyWith(
            fontSize: 13,
            color: isSelected ? color : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
