import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';

class AuthService {
  // Sesi statis dalam memori + ValueNotifier untuk sinkronisasi UI real-time
  static String? currentToken;
  static final ValueNotifier<UserModel?> currentUserNotifier = ValueNotifier<UserModel?>(null);
  static UserModel? get currentUser => currentUserNotifier.value;
  static set currentUser(UserModel? user) {
    currentUserNotifier.value = user;
  }

  // Key untuk SharedPreferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  /// Cek apakah pengguna sudah login
  static bool get isAuthenticated => currentToken != null && currentToken!.isNotEmpty;

  /// Helper untuk mendapatkan route dashboard sesuai role pengguna
  static String getDashboardRouteForRole(String? role) {
    final normalized = (role ?? '').trim().toLowerCase();
    if (normalized == 'orang_tua' || normalized == 'orangtua') {
      return AppRoutes.ortuAnakku;
    } else if (normalized == 'bidan') {
      return AppRoutes.bidanDashboard;
    } else {
      // Default ke kader
      return AppRoutes.kaderDashboard;
    }
  }

  /// Simpan sesi token dan data user ke SharedPreferences
  Future<void> _saveSession(String token, UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (_) {
      // Abaikan jika ada kegagalan I/O storage
    }
  }

  /// Perbarui data user aktif di memori, ValueNotifier UI, dan SharedPreferences
  /// (dipakai setelah fetch/update profil agar avatar AppBar & Dialog Logout ikut segar).
  static Future<void> updateCurrentUser(UserModel user) async {
    currentUserNotifier.value = user;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (_) {
      // Abaikan jika ada kegagalan I/O storage
    }
  }

  /// Bersihkan data sesi dari SharedPreferences dan memori
  Future<void> clearSession() async {
    currentToken = null;
    currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    } catch (_) {}
  }

  /// Memulihkan sesi pengguna dari SharedPreferences (Auto-Login)
  /// Mengembalikan true jika session berhasil dipulihkan
  Future<bool> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      final savedUserJson = prefs.getString(_userKey);

      if (savedToken != null && savedToken.isNotEmpty && savedUserJson != null) {
        currentToken = savedToken;
        final Map<String, dynamic> userMap = jsonDecode(savedUserJson);
        currentUser = UserModel.fromJson(userMap);
        return true;
      }
      return false;
    } catch (_) {
      await clearSession();
      return false;
    }
  }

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

        // Persistensi ke SharedPreferences jika data user tersedia
        if (result.user != null) {
          await _saveSession(result.token!, result.user!);
        }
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
    final tokenToRevoke = currentToken;
    final url = Uri.parse(ApiConfig.logout);

    // Hapus sesi lokal seketika
    await clearSession();

    if (tokenToRevoke == null) {
      return true;
    }

    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers(token: tokenToRevoke),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Mengambil profil user terbaru dari backend
  Future<UserModel?> getProfile() async {
    if (currentToken == null) return null;

    final url = Uri.parse(ApiConfig.me);

    try {
      final response = await http
          .get(
            url,
            headers: ApiConfig.headers(token: currentToken),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['user'] != null) {
          currentUser = UserModel.fromJson(data['data']['user']);
          // Update cache session user
          if (currentToken != null && currentUser != null) {
            await _saveSession(currentToken!, currentUser!);
          }
          return currentUser;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
