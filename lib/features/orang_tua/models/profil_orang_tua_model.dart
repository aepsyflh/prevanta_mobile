import 'package:prevanta_mobile/features/auth/models/user_models.dart';

/// Model pembungkus respon API `/api/ortu/profil` (`GET` & `POST`).
class ProfilOrangTuaResult {
  final bool success;
  final String message;
  final UserModel? user;
  final Map<String, String> fieldErrors;
  final int? statusCode;

  const ProfilOrangTuaResult({
    required this.success,
    required this.message,
    this.user,
    this.fieldErrors = const {},
    this.statusCode,
  });

  bool get isUnauthorized => statusCode == 401;

  factory ProfilOrangTuaResult.fromResponse(
    Map<String, dynamic> json, {
    int? statusCode,
  }) {
    final bool isSuccess =
        json['success'] == true ||
        (statusCode != null && statusCode >= 200 && statusCode < 300);

    UserModel? parsedUser;
    final data = json['data'];
    if (data is Map<String, dynamic> && data['user'] is Map<String, dynamic>) {
      parsedUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } else if (json['user'] is Map<String, dynamic>) {
      parsedUser = UserModel.fromJson(json['user'] as Map<String, dynamic>);
    }

    final Map<String, String> parsedErrors = {};
    final rawErrors = json['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        final fieldKey = key.toString();
        if (value is List && value.isNotEmpty) {
          parsedErrors[fieldKey] = value.first.toString();
        } else if (value != null && value.toString().trim().isNotEmpty) {
          parsedErrors[fieldKey] = value.toString().trim();
        }
      });
    }

    String resolvedMessage = (json['message'] ?? '').toString().trim();
    if (resolvedMessage.isEmpty) {
      if (parsedErrors.isNotEmpty) {
        resolvedMessage = parsedErrors.values.first;
      } else {
        resolvedMessage = isSuccess
            ? 'Operasi profil berhasil.'
            : 'Terjadi kesalahan saat memproses data profil.';
      }
    }

    return ProfilOrangTuaResult(
      success: isSuccess,
      message: resolvedMessage,
      user: parsedUser,
      fieldErrors: parsedErrors,
      statusCode: statusCode,
    );
  }

  factory ProfilOrangTuaResult.failed(
    String message, {
    Map<String, String> fieldErrors = const {},
    int? statusCode,
  }) {
    return ProfilOrangTuaResult(
      success: false,
      message: message,
      fieldErrors: fieldErrors,
      statusCode: statusCode,
    );
  }
}