// storage_service.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'scanned_receipt.dart';

class StorageService {
  static const boxName = 'receipts';
  static Box<String>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(boxName);
  }

  static Future<String> appDocsPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<String> saveImageFile(String tempPath, String fileName) async {
    final dir = await appDocsPath();
    final dst = '$dir/$fileName.jpg';
    await File(tempPath).copy(dst);
    return dst;
  }

  static Future<String> saveImageBytes(Uint8List bytes, String fileName) async {
    final dir = await appDocsPath();
    final dst = '$dir/$fileName.jpg';
    final file = File(dst);
    await file.writeAsBytes(bytes, flush: true);
    return dst;
  }

  static Future<void> saveReceipt(ScannedReceipt r) async {
    if (_box == null) throw StateError('StorageService not initialized');
    await _box!.put(r.id, jsonEncode(r.toMap()));
  }

  static List<ScannedReceipt> listReceipts() {
    if (_box == null) return [];
    final out = <ScannedReceipt>[];
    for (final s in _box!.values) {
      try {
        out.add(ScannedReceipt.fromMap(jsonDecode(s)));
      } catch (_) {
        // skip bad row
      }
    }
    out.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    return out;
  }

  static Future<void> deleteReceipt(String id, {bool deleteImage = true}) async {
    if (_box == null) return;
    final json = _box!.get(id);
    if (json != null && deleteImage) {
      try {
        final r = ScannedReceipt.fromMap(jsonDecode(json));
        final f = File(r.imagePath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    await _box!.delete(id);
  }
}
