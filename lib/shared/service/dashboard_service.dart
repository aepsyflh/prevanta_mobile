import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/shared/models/dashboard_model.dart';

class DashboardService {
  /// Mengambil data dashboard ringkasan stunting dari backend Laravel
  Future<DashboardDataModel?> getDashboardData() async {
    final url = Uri.parse(ApiConfig.dashboard);

    try {
      final response = await http.get(
        url,
        headers: ApiConfig.headers(token: AuthService.currentToken),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['success'] == true && body['data'] != null) {
          return DashboardDataModel.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

