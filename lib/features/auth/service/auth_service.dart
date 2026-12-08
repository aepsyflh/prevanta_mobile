import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/service/push_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';
import 'package:prevanta_mobile/features/kader/service/kader_notifikasi_service.dart';


class AuthService {
  static const FlutterSecureStorage _defaultSecureStorage =
      FlutterSecureStorage(
        aOptions: AndroidOptions(resetOnError: true),
      );

  final http.Client? _httpClient;
  final FlutterSecureStorage _secureStorage;

  AuthService({
    this._httpClient,
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? _defaultSecureStorage;

  // Sesi statis dalam memori + ValueNotifier untuk sinkronisasi UI real-time
  static String? currentToken;
  static final ValueNotifier<UserModel?> currentUserNotifier = ValueNotifier<UserModel?>(null);
  static UserModel? get currentUser => currentUserNotifier.value;
  static set currentUser(UserModel? user) {
    currentUserNotifier.value = user;
  }

  // Key penyimpanan sesi (token terenkripsi di FlutterSecureStorage, profil non-sensitif di SharedPreferences)
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';


  static bool get isAuthenticated => currentToken != null && currentToken!.isNotEmpty;


  /// Helper untuk mendapatkan route dashboard sesuai role pengguna
  static String getDashboardRouteForRole(String? role) {
    final normalized = (role ?? '').trim().toLowerCase();
    if (normalized == 'orang_tua' || normalized == 'orangtua') {
      return AppRoutes.ortuAnakku;
    } else if (normalized == 'bidan') {
      return AppRoutes.bidanDashboard;
    } else {
      return AppRoutes.kaderDashboard;
    }
  }

  /// Simpan token terenkripsi ke FlutterSecureStorage dan data user ke SharedPreferences
  Future<void> _saveSession(String token, UserModel user) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey); // Pastikan tidak ada salinan plaintext lama
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  /// Perbarui data user aktif di memori, ValueNotifier UI, dan SharedPreferences
  static Future<void> updateCurrentUser(UserModel user) async {
    currentUserNotifier.value = user;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  /// Bersihkan data sesi dari FlutterSecureStorage, SharedPreferences, dan memori
  Future<void> clearSession() async {
    currentToken = null;
    currentUser = null;
    KaderNotifikasiService().clear();
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    } catch (_) {}
  }

  /// Memulihkan sesi pengguna (Auto-Login) dengan migrasi otomatis token lama dari SharedPreferences
  Future<bool> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? savedToken;
      try {
        savedToken = await _secureStorage.read(key: _tokenKey);
      } catch (_) {}

      // Migrasi satu kali jika pengguna lama masih menyimpan token di SharedPreferences
      if (savedToken == null || savedToken.isEmpty) {
        final legacyToken = prefs.getString(_tokenKey);
        if (legacyToken != null && legacyToken.isNotEmpty) {
          savedToken = legacyToken;
          try {
            await _secureStorage.write(key: _tokenKey, value: legacyToken);
            await prefs.remove(_tokenKey);
          } catch (_) {}
        }
      }

      final savedUserJson = prefs.getString(_userKey);

      if (savedToken != null && savedToken.isNotEmpty && savedUserJson != null) {
        currentToken = savedToken;
        final Map<String, dynamic> userMap = jsonDecode(savedUserJson);
        currentUser = UserModel.fromJson(userMap);
        unawaited(PushNotificationService.instance.syncDeviceTokenWithServer());
        unawaited(PushNotificationService.instance.syncSchedulesFromApi());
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
        
        unawaited(PushNotificationService.instance.syncDeviceTokenWithServer());
        unawaited(PushNotificationService.instance.syncSchedulesFromApi(force: true));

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
    required String alamat,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse(ApiConfig.register);

    try {
      final response = await http.post(
        url,
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'name': OrangTuaValidators.normalizeNama(nama),
          'nik': nik.trim(),
          'email': OrangTuaValidators.normalizeEmail(email),
          'no_hp': noHp.trim(),
          'jenis_kelamin': jenisKelamin.toLowerCase().contains('laki') ? 'laki-laki' : 'perempuan',
          'hubungan_dengan_balita': hubunganDenganBalita.toLowerCase().contains('wali') ? 'wali' : 'orangtua',
          'alamat': OrangTuaValidators.normalizeAlamat(alamat),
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

    // Cabut token FCM dari server & hapus semua reminder lokal agar aman multi-akun
    await PushNotificationService.instance.unregisterOnLogout(
    authToken: tokenToRevoke,
    );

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
      final response = await (_httpClient != null
              ? _httpClient.get(
                  url,
                  headers: ApiConfig.headers(token: currentToken),
                )
              : http.get(
                  url,
                  headers: ApiConfig.headers(token: currentToken),
                ))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 401) {
        unawaited(  
        PushNotificationService.instance.unregisterOnLogout(
          authToken: currentToken,
            ),
      );
        await clearSession();
        return null;
      }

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

    Future<http.Response> _postJson(
    Uri url,
    Map<String, dynamic> payload, {
    required Duration timeout,
  }) {
    final future = _httpClient != null
        ? _httpClient.post(
            url,
            headers: ApiConfig.headers(),
            body: jsonEncode(payload),
          )
        : http.post(
            url,
            headers: ApiConfig.headers(),
            body: jsonEncode(payload),
          );

    return future.timeout(timeout);
  }

  Map<String, dynamic> _tryDecodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  int? _parseRetryAfterHeader(Map<String, String> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'retry-after') {
        return int.tryParse(entry.value.trim());
      }
    }
    return null;
  }

  /// Tahap 1 & Kirim Ulang: Meminta kode OTP 6 digit ke email terdaftar.
  Future<PasswordOtpRequestResult> requestPasswordOtp({
    required String email,
    bool isResend = false,
  }) async {
    final normalizedEmail = OrangTuaValidators.normalizeEmail(email);
    final url = Uri.parse(ApiConfig.forgotPasswordRequestOtp);

    try {
      final response = await _postJson(
        url,
        {
          'email': normalizedEmail,
          'is_resend': isResend,
        },
        timeout: const Duration(seconds: 20),
      );

      final data = _tryDecodeJson(response.body);
      return PasswordOtpRequestResult.fromJson(
        data,
        statusCode: response.statusCode,
        headerRetryAfter: _parseRetryAfterHeader(response.headers),
        fallbackEmail: normalizedEmail,
      );
    } on TimeoutException {
      return PasswordOtpRequestResult.failed(
        'Waktu permintaan habis saat mengirim email OTP. Silakan periksa koneksi internet dan coba lagi.',
      );
    } catch (_) {
      return PasswordOtpRequestResult.failed(
        'Gagal terhubung ke server backend. Pastikan koneksi internet & server aktif.',
      );
    }
  }

  /// Tahap 2: Memverifikasi 6 digit OTP untuk mendapatkan reset_token sementara.
  Future<PasswordOtpVerifyResult> verifyPasswordOtp({
    required String email,
    required String otp,
  }) async {
    final normalizedEmail = OrangTuaValidators.normalizeEmail(email);
    final cleanedOtp = otp.replaceAll(RegExp(r'\D+'), '');
    final url = Uri.parse(ApiConfig.forgotPasswordVerifyOtp);

    try {
      final response = await _postJson(
        url,
        {
          'email': normalizedEmail,
          'otp': cleanedOtp,
        },
        timeout: const Duration(seconds: 12),
      );

      final data = _tryDecodeJson(response.body);
      return PasswordOtpVerifyResult.fromJson(
        data,
        statusCode: response.statusCode,
        headerRetryAfter: _parseRetryAfterHeader(response.headers),
        fallbackEmail: normalizedEmail,
      );
    } on TimeoutException {
      return PasswordOtpVerifyResult.failed(
        'Waktu verifikasi habis. Silakan periksa koneksi internet Anda lalu coba lagi.',
      );
    } catch (_) {
      return PasswordOtpVerifyResult.failed(
        'Gagal terhubung ke server backend. Pastikan koneksi internet & server aktif.',
      );
    }
  }

  /// Tahap 3: Menyimpan kata sandi baru (password TIDAK di-trim).
  Future<PasswordResetSubmitResult> resetPasswordWithOtp({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    final normalizedEmail = OrangTuaValidators.normalizeEmail(email);
    final url = Uri.parse(ApiConfig.forgotPasswordResetPassword);

    try {
      final response = await _postJson(
        url,
        {
          'email': normalizedEmail,
          'reset_token': resetToken.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        timeout: const Duration(seconds: 12),
      );

      final data = _tryDecodeJson(response.body);
      return PasswordResetSubmitResult.fromJson(
        data,
        statusCode: response.statusCode,
        headerRetryAfter: _parseRetryAfterHeader(response.headers),
      );
    } on TimeoutException {
      return PasswordResetSubmitResult.failed(
        'Waktu penyimpanan kata sandi habis. Silakan coba lagi.',
      );
    } catch (_) {
      return PasswordResetSubmitResult.failed(
        'Gagal terhubung ke server backend. Pastikan koneksi internet & server aktif.',
      );
    }
  }
}
