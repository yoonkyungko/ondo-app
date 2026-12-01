import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/ad_service.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/event_repository.dart';
import '../data/record_repository.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/emotion_level_button.dart';

class HomeScreen extends StatefulWidget {
  final int refreshTick;
  const HomeScreen({super.key, this.refreshTick = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _recordRepo = RecordRepository();
  final _eventRepo = EventRepository();
  final _textController = TextEditingController();

  DateTime _today = DateTime.now();
  int? _selectedLevel;
  final Set<String> _selectedDetails = {};
  bool _isSaved = false;
  bool _hasExistingRecord = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    localeNotifier.addListener(_onLocaleChanged);
    _loadTodayRecord();
  }

  void _onLocaleChanged() {
    setState(() => _selectedDetails.clear());
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) _loadTodayRecord();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    if (now.year == _today.year && now.month == _today.month && now.day == _today.day) return;
    setState(() {
      _today = now;
      _selectedLevel = null;
      _selectedDetails.clear();
      _textController.clear();
      _isSaved = false;
      _hasExistingRecord = false;
    });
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
    WidgetsBinding.instance.removeObserver(this);
    localeNotifier.removeListener(_onLocaleChanged);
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
    if (_selectedLevel == null || _isSaving) return;
    _isSaving = true;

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
    AdService.showInterstitial(onDismissed: () {
      if (mounted) setState(() { _isSaved = true; _hasExistingRecord = true; _isSaving = false; });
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
          Divider(color: AppTheme.divider),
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
                    Text(S.emotionLabel(level.level), style: AppTheme.emotionLabel),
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
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                child: Text(
                  S.editBtn,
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
                  Text(S.formatDate(_today), style: AppTheme.displayDate),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: AppTheme.divider),
              const SizedBox(height: 20),
              Text(
                S.feelingNow,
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
                                S.moreDetail,
                                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: S.detailEmotions(_selectedLevel!)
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
                Divider(color: AppTheme.divider),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: AppTheme.bodyText,
                    decoration: InputDecoration(
                      hintText: S.diaryHint,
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
                        _hasExistingRecord ? S.editBtn : S.save,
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
