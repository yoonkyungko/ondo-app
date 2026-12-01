import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'app_locale.dart';
import 'plus_service.dart';

export 'plus_service.dart' show PlusService;

class ExportService {
  static bool get isActive => PlusService.isActive;

  static Future<bool> shareCalendarImage(GlobalKey repaintKey) async {
    File? file;
    try {
      final boundary = repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return false;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return false;

      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/ondo_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(file.path)],
        text: S.isEn ? 'My monthly emotion record — ${S.appName}' : '이번 달 나의 감정 기록 — ${S.appName}',
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      try { await file?.delete(); } catch (_) {}
    }
  }
}
