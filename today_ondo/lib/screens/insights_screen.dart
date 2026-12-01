import 'package:flutter/material.dart';
import '../data/ai_service.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/record_repository.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';

class InsightsScreen extends StatefulWidget {
  final int year;
  final int month;
  const InsightsScreen({super.key, required this.year, required this.month});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  InsightData? _data;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Map<String, DailyRecord> get _records =>
      RecordRepository().getMonthRecords(widget.year, widget.month);

  List<Map<int, int>> _buildWeeklyData(Map<String, DailyRecord> records) {
    final weeks = List.generate(5, (_) => <int, int>{});
    for (final entry in records.entries) {
      final day = int.parse(entry.key.split('-')[2]);
      final week = ((day - 1) / 7).floor().clamp(0, 4);
      final level = entry.value.energyLevel;
      weeks[week][level] = (weeks[week][level] ?? 0) + 1;
    }
    return weeks;
  }

  Future<void> _generate() async {
    setState(() { _loading = true; _error = false; _data = null; });

    final records = _records;
    if (records.isEmpty) {
      if (mounted) setState(() { _loading = false; _error = false; _data = InsightData(
        weekly: S.insightsNoRecord, monthly: '', encouragement: '',
      ); });
      return;
    }

    final counts = <int, int>{};
    final memos = <String>[];
    for (final r in records.values) {
      counts[r.energyLevel] = (counts[r.energyLevel] ?? 0) + 1;
      if (r.note != null && r.note!.isNotEmpty) memos.add(r.note!);
    }

    final result = await AiService.generateInsights(
      emotionCounts: counts,
      totalDays: records.length,
      memoSamples: memos,
      weeklyData: _buildWeeklyData(records),
    );

    if (!mounted) return;
    if (result == null) {
      setState(() { _loading = false; _error = true; });
    } else {
      setState(() { _loading = false; _data = result; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(S.aiInsights,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryCard(year: widget.year, month: widget.month),
              const SizedBox(height: 20),
              if (AiService.sundayQuote != null) ...[
                _QuoteCard(quote: AiService.sundayQuote!),
                const SizedBox(height: 16),
              ],
              _buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(strokeWidth: 2),
              const SizedBox(height: 16),
              Text(S.insightsLoading,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8))),
            ],
          ),
        ),
      );
    }

    if (_error) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(S.insightsError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8))),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _generate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.textPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(S.generateInsights,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final d = _data!;
    if (d.monthly.isEmpty) {
      return _InsightCard(label: null, text: d.weekly);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InsightCard(
          label: S.isEn ? 'Weekly Flow' : '이번 달 흐름',
          icon: Icons.show_chart,
          text: d.weekly,
        ),
        const SizedBox(height: 12),
        _InsightCard(
          label: S.isEn ? 'Monthly Pattern' : '이번 달 패턴',
          icon: Icons.insights,
          text: d.monthly,
        ),
        const SizedBox(height: 12),
        if (d.encouragement.isNotEmpty)
          _InsightCard(
            label: S.isEn ? 'Next Month' : '다음 달을 위한 응원',
            icon: Icons.favorite_outline,
            text: d.encouragement,
            accent: true,
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int year;
  final int month;
  const _SummaryCard({required this.year, required this.month});

  @override
  Widget build(BuildContext context) {
    final records = RecordRepository().getMonthRecords(year, month);
    final counts = <int, int>{};
    for (final r in records.values) {
      counts[r.energyLevel] = (counts[r.energyLevel] ?? 0) + 1;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.monthRecords(records.length),
              style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          const SizedBox(height: 10),
          Row(
            children: EmotionData.levels.map((e) {
              final count = counts[e.level] ?? 0;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: count > 0 ? e.color : const Color(0xFFE5E1D8),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('$count',
                            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(S.emotionLabel(e.level),
                        style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final String quote;
  const _QuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.surface, AppTheme.surface.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF94A3B8).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✦ ', style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          Expanded(
            child: Text(quote,
                style: TextStyle(fontSize: 13, color: AppTheme.textPrimary, height: 1.6,
                    fontStyle: FontStyle.italic)),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final String text;
  final bool accent;
  const _InsightCard({this.label, this.icon, required this.text, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent ? AppTheme.textPrimary.withOpacity(0.06) : AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: accent
            ? Border.all(color: AppTheme.textPrimary.withOpacity(0.15))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13, color: const Color(0xFF94A3B8)),
                  const SizedBox(width: 4),
                ],
                Text(label!,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(text,
              style: TextStyle(fontSize: 14, color: AppTheme.textPrimary, height: 1.7)),
        ],
      ),
    );
  }
}
