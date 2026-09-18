import 'package:flutter/material.dart';
import '../data/emotion_data.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import '../widgets/emotion_chip.dart';

class DetailScreen extends StatelessWidget {
  final DateTime date;
  final DailyRecord record;

  const DetailScreen({super.key, required this.date, required this.record});

  @override
  Widget build(BuildContext context) {
    final levelColor = EmotionData.levelColor(record.energyLevel);
    final levelLabel = EmotionData.levelLabel(record.energyLevel);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(EmotionData.formatDate(date), style: AppTheme.emotionLabel),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(color: AppTheme.divider),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: levelColor.withValues(alpha: 0.15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(EmotionData.emoji(record.energyLevel), style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Text(levelLabel, style: AppTheme.emotionLabel),
                    ],
                  ),
                  if (record.detailEmotions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: record.detailEmotions
                          .map((e) => EmotionChip(
                                label: e,
                                isSelected: true,
                                color: levelColor,
                                onTap: () {},
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            if (record.note != null && record.note!.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Divider(color: AppTheme.divider),
              const SizedBox(height: 16),
              SelectableText(record.note!, style: AppTheme.bodyText),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
