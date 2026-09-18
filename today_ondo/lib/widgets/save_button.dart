import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SaveButton extends StatelessWidget {
  final bool isEnabled;
  final bool isSaved;
  final bool isExisting;
  final Color color;
  final VoidCallback onTap;

  const SaveButton({
    super.key,
    required this.isEnabled,
    required this.isSaved,
    required this.isExisting,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isEnabled ? color : AppTheme.divider,
        ),
        child: Center(
          child: isSaved
              ? const Icon(Icons.check, color: Colors.white)
              : Text(
                  isExisting ? '수정하기' : '저장하기',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
