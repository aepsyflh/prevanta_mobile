import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';

class AuthService {
  // Sesi statis dalam memori
  static String? currentToken;
  static UserModel? currentUser;

  /// Cek apakah pengguna sudah login
  static bool get isAuthenticated => currentToken != null && currentToken!.isNotEmpty;

  /// Login pengguna (Kader, Bidan, Orang Tua)
  Future<AuthResult> login({
    required String email,
    required String password,
    String deviceName = 'flutter-app',
  }) async {
    final url = Uri.parse(ApiConfig.login);

    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
          'device_name': deviceName,
        }),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);
      final result = AuthResult.fromJson(data, statusCode: response.statusCode);

      if (result.success && result.token != null) {
        currentToken = result.token;
        currentUser = result.user;
      }

      return result;
    } catch (e) {
      return AuthResult.failed(
        'Gagal terhubung ke server backend. Pastikan server Laravel aktif (${e.toString()})',
      );
    }
  }

  /// Registrasi akun orang tua
  Future<AuthResult> register({
    required String nama,
    required String nik,
    required String email,
    required String noHp,
    required String jenisKelamin,
    required String hubunganDenganBalita,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse(ApiConfig.register);

    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'name': nama.trim(),
          'nik': nik.trim(),
          'email': email.trim(),
          'no_hp': noHp.trim(),
          'jenis_kelamin': jenisKelamin.toLowerCase().contains('laki') ? 'laki-laki' : 'perempuan',
          'hubungan_dengan_balita': hubunganDenganBalita.toLowerCase().contains('wali') ? 'wali' : 'orangtua',
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);
      return AuthResult.fromJson(data, statusCode: response.statusCode);
    } catch (e) {
      return AuthResult.failed(
        'Gagal terhubung ke server backend (${e.toString()})',
      );
    }
  }

  /// Logout akun dan revoke token di Sanctum
  Future<bool> logout() async {
    if (currentToken == null) {
      currentUser = null;
      return true;
    }

    final url = Uri.parse(ApiConfig.logout);

    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers(token: currentToken),
      );

      // Reset data sesi lokal terlepas dari status response
      currentToken = null;
      currentUser = null;

      return response.statusCode == 200;
    } catch (_) {
      currentToken = null;
      currentUser = null;
      return false;
    }
  }

  /// Mengambil profil user terbaru dari backend
  Future<UserModel?> getProfile() async {
    if (currentToken == null) return null;

    final url = Uri.parse(ApiConfig.me);

    try {
      final response = await http.get(
        url,
        headers: ApiConfig.headers(token: currentToken),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['user'] != null) {
          currentUser = UserModel.fromJson(data['data']['user']);
          return currentUser;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

