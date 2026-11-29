import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/anakku_model.dart';

class AnakkuDashboardResult {
  final AnakkuDashboardModel? data;
  final String? errorMessage;
  final bool isUnauthorized;

  const AnakkuDashboardResult({
    this.data,
    this.errorMessage,
    this.isUnauthorized = false,
  });

  bool get isSuccess => data != null;
}

class AnakkuService {
  final http.Client? httpClient;

  AnakkuService({this.httpClient});

  /// Mengambil data Dashboard Orang Tua (Anakku) dari API Laravel.
  /// Tidak menggunakan data dummy fallback agar orang tua tidak melihat data anak fiktif.
  Future<AnakkuDashboardResult> getDashboardData() async {
    // 1. Pulihkan sesi jika belum terisi di memori
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final primaryUrl = Uri.parse(ApiConfig.ortuDashboard);

    try {
      final headers = ApiConfig.headers(token: AuthService.currentToken);
      final response = await (httpClient != null
              ? httpClient!.get(primaryUrl, headers: headers)
              : http.get(primaryUrl, headers: headers))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return AnakkuDashboardResult(
          data: AnakkuDashboardModel.fromJson(body),
        );
      }

      debugPrint(
        'Gagal memuat /api/ortu/dashboard (Status ${response.statusCode}): ${response.body}',
      );

      if (response.statusCode == 401) {
        return const AnakkuDashboardResult(
          isUnauthorized: true,
          errorMessage: 'Sesi Anda telah berakhir. Silakan masuk kembali.',
        );
      }

      String? serverMessage;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          serverMessage = decoded['message'].toString().trim();
        }
      } catch (_) {}

      return AnakkuDashboardResult(
        errorMessage: (serverMessage != null && serverMessage.isNotEmpty)
            ? serverMessage
            : 'Gagal memuat data dashboard. Silakan coba lagi.',
      );
    } catch (e) {
      debugPrint('Error koneksi /api/ortu/dashboard: $e');
      return const AnakkuDashboardResult(
        errorMessage:
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }
  }
}
