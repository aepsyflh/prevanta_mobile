import 'package:prevanta_mobile/core/config/api_config.dart';

class OrangTuaModel {
  final int? id;
  final int? usersId;
  final String? nik;
  final String? jenisKelamin;
  final String? hubunganDenganBalita;
  final String? alamat;
  final String? fotoProfil;
  final String? fotoProfilUrl;

  OrangTuaModel({
    this.id,
    this.usersId,
    this.nik,
    this.jenisKelamin,
    this.hubunganDenganBalita,
    this.alamat,
    this.fotoProfil,
    this.fotoProfilUrl,
  });

   /// URL foto profil siap pakai yang telah disesuaikan dengan host `ApiConfig.baseUrl`
  /// dan diarahkan ke endpoint media API agar mendukung CORS di Flutter Web & Mobile.
  String? get resolvedFotoProfilUrl {
    final rawUrl = fotoProfilUrl?.trim();
    if (rawUrl != null &&
        rawUrl.isNotEmpty &&
        rawUrl.contains('/api/media/profil-orangtua/')) {
      return ApiConfig.resolveStorageUrl(rawUrl);
    }

    final rawPath = fotoProfil?.trim();
    if (rawPath != null && rawPath.isNotEmpty) {
      final cleanPath = rawPath.replaceFirst(RegExp(r'^/+'), '');
      if (cleanPath.startsWith('profil-orangtua/')) {
        final filename = cleanPath.split('/').last;
        if (filename.isNotEmpty) {
          return ApiConfig.resolveStorageUrl(
            'api/media/profil-orangtua/$filename',
          );
        }
      }

      return ApiConfig.resolveStorageUrl(rawPath);
    }

    return ApiConfig.resolveStorageUrl(rawUrl);
  }

  static String? _parseNullableString(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) {
      return null;
    }
    return text;
  }

  factory OrangTuaModel.fromJson(Map<String, dynamic> json) {
    return OrangTuaModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      usersId: json['users_id'] is int
          ? json['users_id'] as int
          : int.tryParse(json['users_id']?.toString() ?? ''),
      nik: _parseNullableString(json['nik']),
      jenisKelamin: _parseNullableString(json['jenis_kelamin']),
      hubunganDenganBalita: _parseNullableString(
        json['hubungan_dengan_balita'],
      ),
      alamat: _parseNullableString(json['alamat']),
      fotoProfil: _parseNullableString(json['foto_profil']),
      fotoProfilUrl: _parseNullableString(json['foto_profil_url']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'users_id': usersId,
      'nik': nik,
      'jenis_kelamin': jenisKelamin,
      'hubungan_dengan_balita': hubunganDenganBalita,
      'alamat': alamat,
      'foto_profil': fotoProfil,
      'foto_profil_url': fotoProfilUrl,
    };
  }
}

class UserModel {
  final int id;
  final String nama;
  final String email;
  final String? noHp;
  final String role;
  final OrangTuaModel? orangTua;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    this.noHp,
    required this.role,
    this.orangTua,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      nama: (json['nama'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      noHp: json['no_hp']?.toString(),
      role: (json['role'] ?? '').toString(),
      orangTua: json['orang_tua'] != null && json['orang_tua'] is Map<String, dynamic>
          ? OrangTuaModel.fromJson(json['orang_tua'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'no_hp': noHp,
      'role': role,
      if (orangTua != null) 'orang_tua': orangTua!.toJson(),
    };
  }
}

/// Model pembungkus respon otentikasi
class AuthResult {
  final bool success;
  final String message;
  final String? token;
  final UserModel? user;
  final Map<String, dynamic>? errors;

  AuthResult({
    required this.success,
    required this.message,
    this.token,
    this.user,
    this.errors,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    final bool isSuccess = json['success'] == true || (statusCode != null && statusCode >= 200 && statusCode < 300);
    final data = json['data'];

    UserModel? parsedUser;
    String? parsedToken;

    if (data is Map<String, dynamic>) {
      parsedToken = data['token']?.toString();
      if (data['user'] is Map<String, dynamic>) {
        parsedUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }
    }

    // Tangani jika respon direct objek user
    if (parsedUser == null && json['user'] is Map<String, dynamic>) {
      parsedUser = UserModel.fromJson(json['user'] as Map<String, dynamic>);
    }

    return AuthResult(
      success: isSuccess,
      message: (json['message'] ?? (isSuccess ? 'Operasi berhasil' : 'Terjadi kesalahan')).toString(),
      token: parsedToken,
      user: parsedUser,
      errors: json['errors'] is Map<String, dynamic> ? json['errors'] as Map<String, dynamic> : null,
    );
  }

  factory AuthResult.failed(String message, {Map<String, dynamic>? errors}) {
    return AuthResult(
      success: false,
      message: message,
      errors: errors,
    );
  }
}

