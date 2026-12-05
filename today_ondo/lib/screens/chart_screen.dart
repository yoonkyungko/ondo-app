import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/record_repository.dart';
import '../theme/app_theme.dart';

class ChartScreen extends StatefulWidget {
  final int year;
  final int month;
  const ChartScreen({super.key, required this.year, required this.month});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  late int _year;
  late int _month;
  late Map<String, dynamic> _records;

  @override
  void initState() {
    super.initState();
    _year = widget.year;
    _month = widget.month;
    _loadRecords();
  }

  void _loadRecords() {
    _records = RecordRepository().getMonthRecords(_year, _month);
  }

  bool get _canGoNext {
    final now = DateTime.now();
    return _year < now.year || (_year == now.year && _month < now.month);
  }

  void _prevMonth() {
    setState(() {
      if (_month == 1) { _month = 12; _year--; } else _month--;
      _loadRecords();
    });
  }

  void _nextMonth() {
    if (!_canGoNext) return;
    setState(() {
      if (_month == 12) { _month = 1; _year++; } else _month++;
      _loadRecords();
    });
  }

  String _headerTitle() {
    if (S.isEn) {
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[_month - 1]} $_year';
    }
    return '${_year}년 ${_month}월';
  }

  List<FlSpot> get _spots {
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    final spots = <FlSpot>[];
    for (var d = 1; d <= daysInMonth; d++) {
      final key = RecordRepository.dateKey(DateTime(_year, _month, d));
      final record = _records[key];
      if (record != null) {
        spots.add(FlSpot(d.toDouble(), (record.energyLevel as int).toDouble()));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final spots = _spots;
    final daysInMonth = DateTime(_year, _month + 1, 0).day;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _prevMonth,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.chevron_left, color: AppTheme.textPrimary, size: 20),
              ),
            ),
            Text(
              _headerTitle(),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            GestureDetector(
              onTap: _canGoNext ? _nextMonth : null,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_right,
                  color: _canGoNext ? AppTheme.textPrimary : const Color(0xFF94A3B8),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: spots.isEmpty
              ? Center(
                  child: Text(S.noRecordYet,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: AspectRatio(
                        aspectRatio: 1.6,
                        child: LineChart(
                          LineChartData(
                            minX: 1,
                            maxX: daysInMonth.toDouble(),
                            minY: 0.5,
                            maxY: 5.5,
                            clipData: const FlClipData.all(),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 1,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: AppTheme.divider,
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  reservedSize: S.isEn ? 36 : 52,
                                  getTitlesWidget: (v, _) {
                                    if (v % 1 != 0) return const SizedBox.shrink();
                                    final i = v.toInt();
                                    if (i < 1 || i > 5) return const SizedBox.shrink();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: Text(
                                        S.emotionLabel(i),
                                        style: TextStyle(fontSize: 9, color: AppTheme.textSecondary),
                                        textAlign: TextAlign.right,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 7,
                                  getTitlesWidget: (v, _) => Text(
                                    '${v.toInt()}',
                                    style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                                  ),
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                curveSmoothness: 0.3,
                                color: AppTheme.textPrimary.withValues(alpha: 0.2),
                                barWidth: 2,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                                    radius: 5,
                                    color: EmotionData.levelColor(spot.y.toInt()),
                                    strokeWidth: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      children: EmotionData.levels.map((e) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(color: e.color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          Text(S.emotionLabel(e.level),
                              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                        ],
                      )).toList(),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
