import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/emotion_data.dart';
import '../data/event_repository.dart';
import '../data/record_repository.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/emotion_level_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _recordRepo = RecordRepository();
  final _eventRepo = EventRepository();
  final _textController = TextEditingController();

  late final DateTime _today;
  int? _selectedLevel;
  final Set<String> _selectedDetails = {};
  bool _isSaved = false;
  bool _hasExistingRecord = false;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    _loadTodayRecord();
  }

  void _loadTodayRecord() {
    final record = _recordRepo.getByDate(_today);
    if (record == null) return;
    setState(() {
      _selectedLevel = record.energyLevel;
      _selectedDetails.addAll(record.detailEmotions);
      _textController.text = record.note ?? '';
      _hasExistingRecord = true;
      _isSaved = true;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onLevelSelected(int level) {
    setState(() {
      _selectedLevel = _selectedLevel == level ? null : level;
      _selectedDetails.clear();
    });
  }

  void _onDetailToggled(String emotion) {
    setState(() {
      if (!_selectedDetails.remove(emotion)) _selectedDetails.add(emotion);
    });
  }

  Future<void> _onSave() async {
    if (_selectedLevel == null) return;

    final note = _textController.text.trim();
    final record = DailyRecord(
      energyLevel: _selectedLevel!,
      detailEmotions: _selectedDetails.toList(),
      note: note.isEmpty ? null : note,
      createdAt: _recordRepo.getByDate(_today)?.createdAt ?? DateTime.now(),
    );

    await _recordRepo.save(_today, record);
    await _eventRepo.logRecordSaved();
    await _eventRepo.logFirstRecordSaved();

    HapticFeedback.lightImpact();
    setState(() {
      _isSaved = true;
      _hasExistingRecord = true;
    });
  }

  Widget _buildCompletedCard() {
    final level = EmotionData.levels.firstWhere((e) => e.level == _selectedLevel!);
    final note = _textController.text.trim();
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Divider(color: AppTheme.divider),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: level.color.withValues(alpha: 0.12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(EmotionData.emoji(_selectedLevel!), style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Text(level.label, style: AppTheme.emotionLabel),
                  ],
                ),
                if (_selectedDetails.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedDetails
                        .map((e) => EmotionChip(
                              label: e,
                              isSelected: true,
                              color: level.color,
                              onTap: () {},
                            ))
                        .toList(),
                  ),
                ],
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(note, style: AppTheme.bodyText),
                ],
              ],
            ),
          ),
          const Spacer(),
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _isSaved = false),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  '수정하기',
                  style: AppTheme.caption.copyWith(
                    color: AppTheme.textSecondary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(EmotionData.formatDate(_today), style: AppTheme.displayDate),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.info_outline, color: AppTheme.textSecondary, size: 20),
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: '오늘의 온도',
                      applicationVersion: '1.0.0',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(color: AppTheme.divider),
              const SizedBox(height: 20),
              Text(
                '지금 이 순간 내 감정은',
                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: EmotionData.levels.map((level) {
                  final isSelected = _selectedLevel == level.level;
                  return EmotionLevelButton(
                    level: level,
                    isSelected: isSelected,
                    isDimmed: _selectedLevel != null && !isSelected,
                    onTap: _isSaved ? null : () => _onLevelSelected(level.level),
                  );
                }).toList(),
              ),
              if (_isSaved && _selectedLevel != null)
                _buildCompletedCard()
              else ...[
                AnimatedSize(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  child: _selectedLevel == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '조금 더 정확하게 표현해볼까요?',
                                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: (EmotionData.detailEmotions[_selectedLevel] ?? [])
                                    .map((emotion) => EmotionChip(
                                          label: emotion,
                                          isSelected: _selectedDetails.contains(emotion),
                                          color: EmotionData.levelColor(_selectedLevel!),
                                          onTap: () => _onDetailToggled(emotion),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                const Divider(color: AppTheme.divider),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: AppTheme.bodyText,
                    decoration: InputDecoration(
                      hintText: '오늘 어떤 하루였어? (선택사항)',
                      hintStyle: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                      border: InputBorder.none,
                      filled: true,
                      fillColor: AppTheme.surface,
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _selectedLevel != null ? _onSave : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: _selectedLevel != null
                          ? EmotionData.levelColor(_selectedLevel!)
                          : AppTheme.divider,
                    ),
                    child: Center(
                      child: Text(
                        _hasExistingRecord ? '수정하기' : '저장하기',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
