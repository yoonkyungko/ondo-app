import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/export_service.dart';
import '../data/record_repository.dart';
import '../theme/app_theme.dart';

class ExportPreviewScreen extends StatefulWidget {
  final int year;
  final int month;
  const ExportPreviewScreen({super.key, required this.year, required this.month});

  @override
  State<ExportPreviewScreen> createState() => _ExportPreviewScreenState();
}

class _ExportPreviewScreenState extends State<ExportPreviewScreen> {
  final _repaintKey = GlobalKey();
  late final Map<String, dynamic> _records;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _records = RecordRepository().getMonthRecords(widget.year, widget.month)
        .map((k, v) => MapEntry(k, v));
  }

  String _headerTitle() {
    if (S.isEn) {
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[widget.month - 1]} ${widget.year}';
    }
    return '${widget.year}년 ${widget.month}월';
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
        title: Text(S.exportPreviewTitle,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: RepaintBoundary(
                    key: _repaintKey,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Header(title: _headerTitle()),
                          const SizedBox(height: 16),
                          _CalendarGrid(
                            year: widget.year,
                            month: widget.month,
                            records: _records,
                          ),
                          const SizedBox(height: 16),
                          _Footer(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: GestureDetector(
                onTap: _sharing ? null : _share,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _sharing ? const Color(0xFF94A3B8) : AppTheme.textPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: _sharing
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(S.shareImage,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    final ok = await ExportService.shareCalendarImage(_repaintKey);
    if (!mounted) return;
    setState(() => _sharing = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.isEn ? 'Failed to share image.' : '이미지 공유에 실패했어요.'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        Text(S.appName,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: EmotionData.levels.map((e) => Expanded(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: e.color, shape: BoxShape.circle)),
            const SizedBox(width: 3),
            Text(S.emotionLabel(e.level),
                style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
          ],
        ),
      )).toList(),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final int year;
  final int month;
  final Map<String, dynamic> records;
  const _CalendarGrid({required this.year, required this.month, required this.records});

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // 0=Mon...6=Sun → Sunday-first grid: shift by (weekday % 7)
    final startOffset = firstDay.weekday % 7;
    final totalCells = startOffset + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: [
        _WeekdayHeader(),
        const SizedBox(height: 6),
        ...List.generate(rows, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final day = cellIndex - startOffset + 1;
                if (day < 1 || day > daysInMonth) {
                  return const Expanded(child: SizedBox());
                }
                final key = RecordRepository.dateKey(DateTime(year, month, day));
                final record = records[key];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: record != null
                              ? EmotionData.levelColor(record.energyLevel)
                              : const Color(0xFFE5E1D8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text('$day',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: record != null ? Colors.white : const Color(0xFFBDB8AE),
                              )),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labels = S.isEn
        ? ['S', 'M', 'T', 'W', 'T', 'F', 'S']
        : ['일', '월', '화', '수', '목', '금', '토'];
    return Row(
      children: labels.map((l) => Expanded(
        child: Center(
          child: Text(l, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
        ),
      )).toList(),
    );
  }
}
