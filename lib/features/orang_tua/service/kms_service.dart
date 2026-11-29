// File: lib/features/orang_tua/service/kms_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/kms_model.dart';

class KmsService {
  final http.Client? httpClient;

  KmsService({this.httpClient});

  /// Mengambil data Buku KMS & Grafik WHO spesifik untuk balita yang dipilih.
  /// Mengembalikan null jika gagal memuat agar tidak menampilkan data dummy anak lain.
  Future<KmsPageModel?> getKmsData({int? balitaId}) async {
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final String urlString = balitaId != null
        ? '${ApiConfig.ortuMonitoring}?balita_id=$balitaId'
        : ApiConfig.ortuMonitoring;
    final Uri url = Uri.parse(urlString);

    try {
      final headers = ApiConfig.headers(token: AuthService.currentToken);
      final response = await (httpClient != null
              ? httpClient!.get(url, headers: headers)
              : http.get(url, headers: headers))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return KmsPageModel.fromJson(body);
      } else {
        debugPrint(
          'Gagal memuat /api/ortu/monitoring (Status ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error koneksi /api/ortu/monitoring: $e');
    }

    return null;
  }
}
