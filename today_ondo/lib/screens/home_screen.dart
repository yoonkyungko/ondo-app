import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/ad_service.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/event_repository.dart';
import '../data/photo_service.dart';
import '../data/plus_service.dart';
import '../data/record_repository.dart';
import '../data/streak_service.dart';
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
  Timer? _adFallbackTimer;
  Timer? _midnightTimer;
  List<String> _photoPaths = [];
  List<String> _savedPhotoPaths = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    localeNotifier.addListener(_onLocaleChanged);
    _loadTodayRecord();
    _scheduleMidnightReset();
  }

  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(midnight.difference(now), () {
      if (!mounted) return;
      final today = DateTime.now();
      setState(() {
        _today = today;
        _selectedLevel = null;
        _selectedDetails.clear();
        _textController.clear();
        _isSaved = false;
        _hasExistingRecord = false;
        _photoPaths = [];
        _savedPhotoPaths = [];
      });
      _loadTodayRecord();
      _scheduleMidnightReset();
    });
  }

  void _onLocaleChanged() {
    setState(() {
      if (!_isSaved) _selectedDetails.clear();
    });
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
      _photoPaths = [];
      _savedPhotoPaths = [];
    });
    _loadTodayRecord();
  }

  void _loadTodayRecord() {
    final record = _recordRepo.getByDate(_today);
    if (record == null) return;
    setState(() {
      _selectedLevel = record.energyLevel;
      _selectedDetails.addAll(record.detailEmotions
          .map((e) => S.localizeDetailEmotion(e, record.energyLevel)));
      _textController.text = record.note ?? '';
      _hasExistingRecord = true;
      _isSaved = true;
      _photoPaths = List.from(record.photoPaths);
      _savedPhotoPaths = List.from(record.photoPaths);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    localeNotifier.removeListener(_onLocaleChanged);
    _adFallbackTimer?.cancel();
    _midnightTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _onCancelEdit() {
    final record = _recordRepo.getByDate(_today);
    if (record == null) return;
    // 이번 세션에 새로 추가한 사진 파일 삭제
    for (final p in _photoPaths.where((p) => !_savedPhotoPaths.contains(p))) {
      PhotoService.delete(p);
    }
    setState(() {
      _selectedLevel = record.energyLevel;
      _selectedDetails
        ..clear()
        ..addAll(record.detailEmotions
            .map((e) => S.localizeDetailEmotion(e, record.energyLevel)));
      _textController.text = record.note ?? '';
      _isSaved = true;
      _photoPaths = List.from(_savedPhotoPaths);
    });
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
    setState(() => _isSaving = true);

    // 삭제된 사진 파일 정리
    for (final p in _savedPhotoPaths.where((p) => !_photoPaths.contains(p))) {
      await PhotoService.delete(p);
    }

    final note = _textController.text.trim();
    final record = DailyRecord(
      energyLevel: _selectedLevel!,
      detailEmotions: _selectedDetails.toList(),
      note: note.isEmpty ? null : note,
      createdAt: _recordRepo.getByDate(_today)?.createdAt ?? DateTime.now(),
      photoPaths: List.from(_photoPaths),
    );

    await _recordRepo.save(_today, record);
    _savedPhotoPaths = List.from(_photoPaths);
    await _eventRepo.logRecordSaved();
    await _eventRepo.logFirstRecordSaved();

    if (PlusService.isActive) {
      final milestone = await StreakMilestoneService.checkNew(_recordRepo.currentStreak);
      if (milestone != null && mounted) _showMilestoneCelebration(milestone);
    }

    HapticFeedback.lightImpact();
    void complete() {
      if (mounted) setState(() { _isSaved = true; _hasExistingRecord = true; _isSaving = false; });
    }
    _adFallbackTimer = Timer(const Duration(seconds: 10), complete);
    AdService.showInterstitial(onDismissed: () {
      _adFallbackTimer?.cancel();
      complete();
    });
  }

  void _showMilestoneCelebration(int days) {
    var dismissed = false;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 500),
      routeSettings: const RouteSettings(name: '/milestone'),
      pageBuilder: (_, __, ___) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(StreakMilestoneService.emoji(days), style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 14),
                Text(S.milestoneTitle(days),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(S.milestoneBodyFor(days),
                    style: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: FadeTransition(opacity: anim, child: child),
      ),
    ).whenComplete(() => dismissed = true);
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (!mounted || dismissed) return;
      Navigator.of(context).popUntil((route) => route.settings.name != '/milestone');
    });
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt_outlined, color: AppTheme.textPrimary),
              title: Text(S.camera, style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () { Navigator.pop(context); _addPhoto(ImageSource.camera); },
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: AppTheme.textPrimary),
              title: Text(S.gallery, style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () { Navigator.pop(context); _addPhoto(ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addPhoto(ImageSource source) async {
    if (_photoPaths.length >= PhotoService.maxPhotos) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(S.photoLimitReached),
          behavior: SnackBarBehavior.floating,
        ));
      }
      return;
    }
    final dateKey = '${_today.year}${_today.month.toString().padLeft(2, '0')}${_today.day.toString().padLeft(2, '0')}';
    final path = await PhotoService.pickAndSave(source, dateKey);
    if (path == null || !mounted) return;
    setState(() => _photoPaths.add(path));
  }

  void _removePhoto(String path) {
    // 저장되지 않은 새 사진이면 파일 즉시 삭제
    if (!_savedPhotoPaths.contains(path)) PhotoService.delete(path);
    setState(() => _photoPaths.remove(path));
  }

  Widget _buildPhotoRow({bool readOnly = false}) {
    return SizedBox(
      height: 80,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._photoPaths.map((path) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(path),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.divider,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.broken_image_outlined, color: AppTheme.textSecondary),
                    ),
                  ),
                ),
                if (!readOnly)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => _removePhoto(path),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          )),
          if (!readOnly && !PlusService.isActive && _photoPaths.length > PhotoService.maxPhotos)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                S.isEn ? 'Plus expired · existing photos kept' : 'Plus 만료 · 기존 사진은 유지돼요',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ),
          if (!readOnly && _photoPaths.length < PhotoService.maxPhotos)
            GestureDetector(
              onTap: _showPhotoSourceSheet,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 24, color: AppTheme.textSecondary),
                    const SizedBox(height: 2),
                    Text(S.addPhoto, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard() {
    final level = EmotionData.levels.firstWhere((e) => e.level == _selectedLevel!, orElse: () => EmotionData.levels.first);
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
                              label: S.localizeDetailEmotion(e, _selectedLevel!),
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
                if (_photoPaths.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _buildPhotoRow(readOnly: true),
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                  if (PlusService.isActive) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: S.detailEmotions(_selectedLevel!, all: true)
                                          .skip(4)
                                          .map((emotion) => EmotionChip(
                                                label: emotion,
                                                isSelected: _selectedDetails.contains(emotion),
                                                color: EmotionData.levelColor(_selectedLevel!),
                                                onTap: () => _onDetailToggled(emotion),
                                              ))
                                          .toList(),
                                    ),
                                  ] else ...[
                                    const SizedBox(height: 8),
                                    GestureDetector(
                                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(S.isEn
                                              ? 'Get 4 more emotions with Ondo Plus'
                                              : 'Ondo Plus로 4가지 감정을 더 선택할 수 있어요'),
                                          behavior: SnackBarBehavior.floating,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: AppTheme.divider),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.lock_outline, size: 11, color: AppTheme.textSecondary),
                                            const SizedBox(width: 3),
                                            Text('+${S.detailEmotions(_selectedLevel!, all: true).length - S.detailEmotions(_selectedLevel!).length}', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Divider(color: AppTheme.divider),
                const SizedBox(height: 12),
                if (_selectedLevel != null) ...[
                  _buildPhotoRow(),
                  const SizedBox(height: 8),
                ],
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
                if (_hasExistingRecord)
                  Center(
                    child: GestureDetector(
                      onTap: _onCancelEdit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
                        child: Text(
                          S.isEn ? 'Cancel' : '취소',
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
            ],
          ),
        ),
      ),
    );
  }
}
