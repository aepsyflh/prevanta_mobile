class ApiConfig {
  /// Base URL API Laravel.
  /// Sesuaikan dengan platform yang kamu gunakan:
  /// - Android Emulator : 'http://10.0.2.2:8000/api'
  /// - Windows / Web / iOS Sim : 'http://127.0.0.1:8000/api'
  /// - HP Fisik (Wi-Fi) : 'http://<IP_KOMPUTER_ANDA>:8000/api'
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  // --- Endpoints Auth (Public & Shared) ---
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String me = '$baseUrl/me';

  // --- Endpoints Kader (/api/kader/...) ---
  static const String kaderDashboard = '$baseUrl/kader/dashboard';
  static const String kaderMonitoringBalita =
      '$baseUrl/kader/monitoring-balita';
  static const String kaderBalita = '$baseUrl/kader/balita';
  static String kaderBalitaKms(int balitaId) => '$kaderBalita/$balitaId/kms';
  static const String kaderPengukuranOptions =
      '$baseUrl/kader/pengukuran/options';
  static String kaderBalitaPengukuran(int balitaId) =>
      '$kaderBalita/$balitaId/pengukuran';
  static const String kaderOrangTua = '$baseUrl/kader/orang-tua';
  static const String kaderJadwal = '$baseUrl/kader/jadwal';
  static const String kaderEdukasi = '$baseUrl/kader/edukasi';
  static const String kaderEdukasiKategori = '$baseUrl/kader/edukasi/kategori';

  // Backward compatibility aliases
  static const String dashboard = kaderDashboard;
  static const String monitoringBalita = kaderMonitoringBalita;
  static const String balita = kaderBalita;
  static const String orangTua = kaderOrangTua;
  static const String jadwal = kaderJadwal;
  static const String edukasi = kaderEdukasi;

  // --- Endpoints Bidan (/api/bidan/...) ---
  static const String bidanDashboard = '$baseUrl/bidan/dashboard';
  static const String bidanMonitoringBalita =
      '$baseUrl/bidan/monitoring-balita';
  static const String bidanBalita = '$baseUrl/bidan/balita';
  static String bidanBalitaKms(int balitaId) => '$bidanBalita/$balitaId/kms';

  // --- Endpoints Orang Tua (/api/ortu/...) ---
  static const String ortuEdukasi = '$baseUrl/orangtua/edukasi';
  static const String ortuEdukasiKategori =
      '$baseUrl/orangtua/edukasi/kategori';
  static const String ortuDashboard = '$baseUrl/ortu/dashboard';
  static const String ortuMonitoring = '$baseUrl/ortu/monitoring';
  static const String ortuRiwayat = '$baseUrl/ortu/riwayat';
  static const String ortuJadwal = '$baseUrl/ortu/jadwal';
  static const String ortuProfil = '$baseUrl/ortu/profil';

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
    if (cleanPath.startsWith('storage/') || cleanPath.startsWith('api/')) {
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
