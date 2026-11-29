import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import '../models/riwayat_model.dart';

class RiwayatService {
  final http.Client? httpClient;

  RiwayatService({this.httpClient});

  /// Mengambil data Riwayat Antropometri & Imunisasi dari API Laravel Prevanta.
  /// Mengembalikan null jika gagal memuat agar tidak menampilkan data dummy anak lain.
  Future<RiwayatDashboardModel?> getRiwayat({int? anakId}) async {
    // 1. Pulihkan sesi jika belum terisi di memori
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final queryParams = anakId != null ? '?anak_id=$anakId' : '';
    final url = Uri.parse('${ApiConfig.ortuRiwayat}$queryParams');

    try {
      final headers = ApiConfig.headers(token: AuthService.currentToken);
      final response = await (httpClient != null
              ? httpClient!.get(url, headers: headers)
              : http.get(url, headers: headers))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return RiwayatDashboardModel.fromJson(body);
      } else {
        debugPrint(
          'Gagal memuat ${ApiConfig.ortuRiwayat} (Status ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error koneksi ${ApiConfig.ortuRiwayat}: $e');
    }

    return null;
  }
}
