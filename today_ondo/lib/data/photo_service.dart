import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'plus_service.dart';

class PhotoService {
  static int get maxPhotos => PlusService.isActive ? 4 : 1;

  static Future<String?> pickAndSave(ImageSource source, String dateKey) async {
    final xFile = await ImagePicker().pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1080,
    );
    if (xFile == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${dir.path}/photos');
    if (!await photosDir.exists()) await photosDir.create();

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final dest = File('${photosDir.path}/${dateKey}_$timestamp.jpg');
    await File(xFile.path).copy(dest.path);
    return dest.path;
  }

  static Future<void> delete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
