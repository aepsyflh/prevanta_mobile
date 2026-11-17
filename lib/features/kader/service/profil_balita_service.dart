import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';

class ProfilBalitaService {
  Future<ProfilBalita> getProfil(int balitaId) async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.kaderBalitaKms(balitaId)),
          headers: ApiConfig.headers(token: AuthService.currentToken),
        )
        .timeout(const Duration(seconds: 10));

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
