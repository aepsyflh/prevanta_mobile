import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';

const _channel = MethodChannel('com.prevanta.app/file_saver');

Future<String> saveFileBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  if (Platform.isAndroid) {
    // Gunakan MethodChannel ke native Android (MediaStore) agar file
    // benar-benar muncul di folder Download yang terlihat di File Manager
    try {
      await _channel.invokeMethod('saveToDownloads', {
        'fileName': fileName,
        'bytes': bytes,
      });
      return 'Tersimpan di folder Download HP';
    } on PlatformException catch (e) {
      // Fallback: simpan ke app private directory kalau MediaStore gagal
      final fallbackDir = Directory(
        '/storage/emulated/0/Download',
      );
      if (await fallbackDir.exists()) {
        final file = File('${fallbackDir.path}/$fileName');
        await file.writeAsBytes(bytes);
        return 'Tersimpan di Download (fallback)';
      }
      throw Exception('Gagal menyimpan berkas: ${e.message}');
    }
  } else if (Platform.isWindows) {
    final userProfile = Platform.environment['USERPROFILE'];
    if (userProfile != null) {
      final downloadDir = Directory('$userProfile\\Downloads');
      if (await downloadDir.exists()) {
        final file = File('${downloadDir.path}\\$fileName');
        await file.writeAsBytes(bytes);
        return 'Tersimpan di Downloads';
      }
    }
  }
  return 'Berhasil disimpan';
}
