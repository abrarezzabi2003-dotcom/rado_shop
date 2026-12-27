import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// صور الساعات اللي يضيفها الأدمن. تنحفظ جنب قاعدة البيانات، والقاعدة
/// تحفظ المسار بس.
abstract final class WatchPhotos {
  /// null لو الأدمن رجع بدون ما يختار.
  static Future<String?> pick() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1800,
    );
    return photo?.path;
  }

  /// تنسخ الصورة لمجلد التطبيق، لأن الملف المختار مؤقت.
  static Future<String> keep(String source) async {
    final folder = Directory(p.join(await getDatabasesPath(), 'watch_photos'));
    await folder.create(recursive: true);
    final name = '${DateTime.now().microsecondsSinceEpoch}'
        '${p.extension(source)}';
    return (await File(source).copy(p.join(folder.path, name))).path;
  }

  /// صور التطبيق الأصلية ما تنحذفش.
  static Future<void> discard(String path) async {
    if (path.startsWith('assets/')) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
