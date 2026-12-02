import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'file_saver_stub.dart'
    if (dart.library.html) 'file_saver_web.dart'
    if (dart.library.io) 'file_saver_io.dart';

class FileDownloadHelper {
  /// Mengunduh berkas dengan Bearer Token dan memicu pop-up unduhan browser (jika di Web)
  /// atau menyimpan ke folder Downloads (jika di Android/Windows)
  static Future<void> downloadFile({
    required BuildContext context,
    required String url,
    required String defaultFileName,
    required String loadingMessage,
    required String successMessage,
  }) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(loadingMessage)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    try {
      final token = AuthService.currentToken;
      final uri = Uri.parse(url);
      final response = await http.get(
        uri,
        headers: {
          'Accept': '*/*',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final result = await saveFileBytes(
          bytes: response.bodyBytes,
          fileName: defaultFileName,
        );

        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF1E7E34),
            content: Text(
              result.isNotEmpty
                  ? '$successMessage ($result)'
                  : '$successMessage (Berhasil diunduh)',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Gagal mengunduh berkas (${response.statusCode})'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      scaffoldMessenger.hideCurrentSnackBar();
      scaffoldMessenger.showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Terjadi kesalahan saat mengunduh: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
