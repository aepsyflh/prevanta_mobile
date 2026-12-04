import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';

class ProfilBalitaService {
  /// Memuat profil KMS dan riwayat balita secara terpaginasi (5 item/halaman) sesuai peran.
  Future<ProfilBalita> getProfil(
    int balitaId, {
    int pengukuranPage = 1,
    int pengukuranPerPage = 5,
    int riwayatLayananPage = 1,
    int riwayatLayananPerPage = 5,
  }) async {
    final isBidan = AuthService.currentUser?.role.toLowerCase() == 'bidan';
    final queryParams = <String, String>{
      'pengukuran_page': pengukuranPage.toString(),
      'pengukuran_per_page': pengukuranPerPage.toString(),
      'riwayat_layanan_page': riwayatLayananPage.toString(),
      'riwayat_layanan_per_page': riwayatLayananPerPage.toString(),
    };

    Uri buildUri(String baseUrl) =>
        Uri.parse(baseUrl).replace(queryParameters: queryParams);

    final primaryUrl = isBidan
        ? ApiConfig.bidanBalitaKms(balitaId)
        : ApiConfig.kaderBalitaKms(balitaId);

    var response = await http
        .get(
          buildUri(primaryUrl),
          headers: ApiConfig.headers(token: AuthService.currentToken),
        )
        .timeout(const Duration(seconds: 10));

    // Fallback ke endpoint kader jika route /bidan/balita/{id}/kms belum tersedia (404)
    if (isBidan && response.statusCode == 404) {
      response = await http
          .get(
            buildUri(ApiConfig.kaderBalitaKms(balitaId)),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 10));
    } else if (!isBidan && response.statusCode == 403) {
      // Fallback ke endpoint bidan jika currentUser null/berbeda tetapi token milik bidan
      response = await http
          .get(
            buildUri(ApiConfig.bidanBalitaKms(balitaId)),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 10));
    }

    final body = jsonDecode(response.body);
    if (response.statusCode != 200 ||
        body is! Map<String, dynamic> ||
        body['success'] != true ||
        body['data'] is! Map<String, dynamic>) {
      throw Exception(
        body is Map<String, dynamic>
            ? body['message'] ?? 'Profil balita gagal dimuat.'
            : 'Respons server tidak valid.',
      );
    }

    return ProfilBalita.fromJson(body['data'] as Map<String, dynamic>);
  }
}
