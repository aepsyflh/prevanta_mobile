import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/pengukuran_options.dart';

class PengukuranFormService {
  /// Memuat daftar layanan serta batas nilai untuk formulir balita.
  Future<PengukuranOptions> getOptions(int balitaId) async {
    final uri = Uri.parse(ApiConfig.kaderPengukuranOptions)
        .replace(queryParameters: {'balita_id': '$balitaId'});
    final response = await http
        .get(uri, headers: ApiConfig.headers(token: AuthService.currentToken))
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(response.body);

    if (response.statusCode != 200 ||
        body is! Map<String, dynamic> ||
        body['success'] != true ||
        body['data'] is! Map<String, dynamic>) {
      throw Exception('Pilihan layanan pengukuran gagal dimuat.');
    }
    return PengukuranOptions.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Mengirim nilai antropometri dan layanan pilihan ke endpoint kader.
  Future<String> simpan({
    required int balitaId,
    required String tanggalPengukuran,
    required String berat,
    required String tinggi,
    required String lila,
    required String lingkarKepala,
    required int? imunisasiId,
    required int? vitaminId,
  }) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.kaderBalitaPengukuran(balitaId)),
          headers: ApiConfig.headers(token: AuthService.currentToken),
          body: jsonEncode({
            'tanggal_pengukuran': tanggalPengukuran,
            'berat_badan': _normalizeDecimal(berat),
            'tinggi_badan': _normalizeDecimal(tinggi),
            'lingkar_lengan_atas': _normalizeDecimal(lila),
            'lingkar_kepala': _normalizeDecimal(lingkarKepala),
            'jenis_imunisasi_id': imunisasiId,
            'jenis_vitamin_id': vitaminId,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return '${body['message'] ?? 'Pengukuran berhasil disimpan.'}';
    }
    if (body is Map<String, dynamic> &&
        body['errors'] is Map<String, dynamic>) {
      final errors = body['errors'] as Map<String, dynamic>;
      final firstError = errors.values.firstOrNull;
      if (firstError is List && firstError.isNotEmpty) {
        throw Exception(firstError.first.toString());
      }
    }
    throw Exception(
      body is Map<String, dynamic>
          ? body['message'] ?? 'Pengukuran gagal disimpan.'
          : 'Respons server tidak valid.',
    );
  }

  /// Menormalkan koma desimal agar angka dapat dibaca oleh server.
  String _normalizeDecimal(String value) => value.trim().replaceAll(',', '.');
}
