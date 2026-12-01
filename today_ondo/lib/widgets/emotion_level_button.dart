import 'package:flutter/material.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../theme/app_theme.dart';

class EmotionLevelButton extends StatelessWidget {
  final EmotionLevel level;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback? onTap;

  const EmotionLevelButton({
    super.key,
    required this.level,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: isDimmed ? 0.4 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? level.color.withValues(alpha: 0.2) : AppTheme.surface,
            border: Border.all(
              color: isSelected ? level.color : AppTheme.divider,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                EmotionData.emoji(level.level),
                style: const TextStyle(fontSize: 18),
              ),
              Text(
                S.emotionLabel(level.level),
                style: AppTheme.caption.copyWith(
                  fontSize: 10,
                  color: isSelected ? level.color : AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

}
