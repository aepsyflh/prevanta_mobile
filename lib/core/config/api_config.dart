import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, kReleaseMode;

class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_URL');
  static const String _productionBaseUrl = 'https://prevanta.my.id/api';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kReleaseMode) {
      return _productionBaseUrl;
    }
    //url emulator android
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    //url web chrome / desktop lokal
    return 'http://127.0.0.1:8000/api';
  }

  // --- Endpoints Auth (Public & Shared) ---
  static String get login => '$baseUrl/login';
  static String get register => '$baseUrl/register';
  static String get logout => '$baseUrl/logout';
  static String get me => '$baseUrl/me';
  static String get deviceTokens => '$baseUrl/device-tokens';
  static String get deviceTokenPreferences => '$baseUrl/device-tokens/preferences';
  static String get notifikasiTest => '$baseUrl/notifikasi/test';
  static String get forgotPasswordRequestOtp =>
      '$baseUrl/forgot-password/request-otp';
  static String get forgotPasswordVerifyOtp =>
      '$baseUrl/forgot-password/verify-otp';
  static String get forgotPasswordResetPassword =>
      '$baseUrl/forgot-password/reset-password';

  // --- Endpoints Kader (/api/kader/...) ---
  static String get kaderDashboard => '$baseUrl/kader/dashboard';
  static String get kaderDashboardExportExcel =>
      '$baseUrl/kader/dashboard/ekspor-excel';
  static String get kaderMonitoringBalita => '$baseUrl/kader/monitoring-balita';
  static String get kaderMonitoringBalitaUnduhPdf =>
      '$baseUrl/kader/monitoring-balita/unduh-pdf';
  static String get kaderBalita => '$baseUrl/kader/balita';
  static String kaderBalitaKms(int balitaId) => '$kaderBalita/$balitaId/kms';
  static String get kaderPengukuranOptions =>
      '$baseUrl/kader/pengukuran/options';
  static String kaderBalitaPengukuran(int balitaId) =>
      '$kaderBalita/$balitaId/pengukuran';
  static String get kaderOrangTua => '$baseUrl/kader/orang-tua';
  static String get kaderJadwal => '$baseUrl/kader/jadwal';
  static String get kaderEdukasi => '$baseUrl/kader/edukasi';
  static String get kaderEdukasiKategori => '$baseUrl/kader/edukasi/kategori';
  static String get kaderNotifikasi => '$baseUrl/kader/notifikasi';
  static String get kaderNotifikasiRead => '$kaderNotifikasi/baca';
  static String kaderNotifikasiById(String notificationId) =>
      '$kaderNotifikasi/${Uri.encodeComponent(notificationId)}';

  // Backward compatibility aliases
  static String get dashboard => kaderDashboard;
  static String get monitoringBalita => kaderMonitoringBalita;
  static String get balita => kaderBalita;
  static String get orangTua => kaderOrangTua;
  static String get jadwal => kaderJadwal;
  static String get edukasi => kaderEdukasi;

  // --- Endpoints Bidan (/api/bidan/...) ---
  static String get bidanDashboard => '$baseUrl/bidan/dashboard';
  static String get bidanDashboardExportExcel =>
      '$baseUrl/bidan/dashboard/ekspor-excel';
  static String get bidanMonitoringBalita => '$baseUrl/bidan/monitoring-balita';
  static String get bidanMonitoringBalitaUnduhPdf =>
      '$baseUrl/bidan/monitoring-balita/unduh-pdf';
  static String get bidanBalita => '$baseUrl/bidan/balita';
  static String bidanBalitaKms(int balitaId) => '$bidanBalita/$balitaId/kms';
  static String get bidanVerifikasi => '$baseUrl/bidan/verifikasi';
  static String bidanVerifikasiById(int pengukuranId) =>
      '$bidanVerifikasi/$pengukuranId';

  // --- Endpoints Orang Tua (/api/ortu/...) ---
  static String get ortuEdukasi => '$baseUrl/orangtua/edukasi';
  static String get ortuEdukasiKategori => '$baseUrl/orangtua/edukasi/kategori';
  static String get ortuDashboard => '$baseUrl/ortu/dashboard';
  static String get ortuMonitoring => '$baseUrl/ortu/monitoring';
  static String get ortuRiwayat => '$baseUrl/ortu/riwayat';
  static String get ortuJadwal => '$baseUrl/ortu/jadwal';
  static String get ortuProfil => '$baseUrl/ortu/profil';

  // --- Helper Headers ---
    /// Menyusun URL penuh untuk berkas publik Laravel Storage (`disk: public`)
  /// agar konsisten mengikuti host `ApiConfig.baseUrl` (Emulator `10.0.2.2`,
  /// localhost/Windows, maupun IP Wi-Fi HP fisik).
  static String? resolveStorageUrl(String? rawPathOrUrl) {
    final trimmed = rawPathOrUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    final apiUri = Uri.parse(baseUrl);
    final String serverOrigin =
        '${apiUri.scheme}://${apiUri.host}${apiUri.hasPort ? ':${apiUri.port}' : ''}';

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final parsed = Uri.tryParse(trimmed);
      if (parsed == null) {
        return trimmed;
      }

      // Ganti host lokal Laravel (127.0.0.1 / localhost) dengan origin ApiConfig.baseUrl
      if (parsed.host == '127.0.0.1' ||
          parsed.host == 'localhost' ||
          parsed.host == '::1') {
        final cleanPath = parsed.path.replaceFirst(RegExp(r'^/+'), '');
        final query = parsed.hasQuery ? '?${parsed.query}' : '';
        return '$serverOrigin/$cleanPath$query';
      }

      return trimmed;
    }

    final cleanPath = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (cleanPath.startsWith('storage/') ||
        cleanPath.startsWith('api/') ||
        cleanPath.startsWith('uploads/')) {
      return '$serverOrigin/$cleanPath';
    }

    return '$serverOrigin/storage/$cleanPath';
  }

  static Map<String, String> headers({String? token}) {
    final Map<String, String> map = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }

    return map;
  }
}