import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import '../models/riwayat_model.dart';

class RiwayatService {
  final http.Client? httpClient;

  RiwayatService({this.httpClient});

  /// Mengambil data Riwayat Antropometri & Imunisasi secara terpaginasi dari API Laravel Prevanta.
  /// Mengembalikan null jika gagal memuat agar tidak menampilkan data dummy anak lain.
  Future<RiwayatDashboardModel?> getRiwayat({
    int? anakId,
    int page = 1,
    int perPage = 10,
    int imunisasiPage = 1,
    int imunisasiPerPage = 10,
  }) async {
    // 1. Pulihkan sesi jika belum terisi di memori
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
      'imunisasi_page': imunisasiPage.toString(),
      'imunisasi_per_page': imunisasiPerPage.toString(),
    };
    if (anakId != null) {
      queryParams['anak_id'] = anakId.toString();
    }

    final url = Uri.parse(ApiConfig.ortuRiwayat).replace(
      queryParameters: queryParams,
    );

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
