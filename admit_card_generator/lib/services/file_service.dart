import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class FileService {
  static Future<String> saveImagePermanently(
    String sourcePath, {
    String subfolder = 'photos',
    String? fileName,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(appDir.path, subfolder));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final name = fileName ?? '${DateTime.now().millisecondsSinceEpoch}${p.extension(sourcePath)}';
    final targetPath = p.join(targetDir.path, name);

    if (sourcePath != targetPath) {
      await File(sourcePath).copy(targetPath);
    }
    return targetPath;
  }

  static Future<void> deleteImage(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static bool exists(String? path) =>
      path != null && File(path).existsSync();
}
