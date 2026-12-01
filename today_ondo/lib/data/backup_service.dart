import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' show Share, ShareResult, ShareResultStatus, XFile;
import '../models/daily_record.dart';
import 'record_repository.dart';

class BackupService {
  static Box<DailyRecord> get _box => Hive.box<DailyRecord>('records');

  // H-1: 빈 기록 내보내기 방지 / H-5: 민감정보 포함 경고
  static Future<void> export(BuildContext context) async {
    if (_box.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('내보낼 기록이 없어요'), behavior: SnackBarBehavior.floating),
        );
      }
      return;
    }

    // H-5: 민감정보 포함 경고
    if (context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('내보내기 전 확인해주세요'),
          content: const Text('내보낸 파일에는 감정 기록과 메모가 포함됩니다.\n안전한 위치에 저장해주세요.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('내보내기')),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    final data = <String, dynamic>{};
    for (final key in _box.keys) {
      final r = _box.get(key)!;
      data[key.toString()] = {
        'energyLevel': r.energyLevel,
        'detailEmotions': r.detailEmotions,
        'note': r.note,
        'createdAt': r.createdAt.toIso8601String(),
      };
    }

    final json = const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'records': data,
    });

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ondo_backup.json');
    await file.writeAsString(json);

    if (!context.mounted) return;
    final renderBox = context.findRenderObject();
    final rect = (renderBox is RenderBox)
        ? renderBox.localToGlobal(Offset.zero) & renderBox.size
        : const Rect.fromLTWH(0, 200, 100, 100);
    final result = await Share.shareXFiles(
      [XFile(file.path)],
      subject: '오늘의 온도 백업',
      sharePositionOrigin: rect,
    );

    if (!context.mounted) return;
    if (result.status == ShareResultStatus.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('기록이 안전하게 내보내졌어요 🌿'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // B-5: 타입 안전 캐스팅 / B-6: 덮어쓰기 확인 다이얼로그
  static Future<({int count, String? error})> import(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) {
      return (count: 0, error: null);
    }

    final content = await File(result.files.single.path!).readAsString();
    final Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      return (count: 0, error: '파일 형식이 올바르지 않아요.');
    }

    final records = parsed['records'] as Map<String, dynamic>?;
    if (records == null || records.isEmpty) {
      return (count: 0, error: '백업 파일에 기록이 없어요.');
    }

    // B-6: 기존 데이터 덮어쓰기 확인
    final overlapping = records.keys.where((k) => _box.containsKey(k)).length;
    if (overlapping > 0 && context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('기존 기록 덮어쓰기'),
          content: Text('${overlapping}개의 날짜가 기존 기록과 겹칩니다.\n해당 날짜의 기록이 백업 내용으로 교체됩니다.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('가져오기')),
          ],
        ),
      );
      if (confirmed != true) return (count: 0, error: null);
    }

    int count = 0;
    for (final entry in records.entries) {
      try {
        final v = entry.value as Map<String, dynamic>;
        final level = v['energyLevel'];
        final createdAt = v['createdAt'];
        if (level is! int || level < 1 || level > 5) continue;
        if (createdAt is! String) continue;
        final record = DailyRecord(
          energyLevel: level,
          detailEmotions: (v['detailEmotions'] as List?)
              ?.whereType<String>()
              .toList() ?? [],
          note: v['note'] is String ? v['note'] as String : null,
          createdAt: DateTime.parse(createdAt),
        );
        await _box.put(entry.key, record);
        count++;
      } catch (_) {
        continue;
      }
    }
    return (count: count, error: null);
  }
}
