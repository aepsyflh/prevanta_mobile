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

  // --- Endpoints Orang Tua (/api/orangtua/...) ---
  static const String ortuEdukasi = '$baseUrl/orangtua/edukasi';
  static const String ortuEdukasiKategori =
      '$baseUrl/orangtua/edukasi/kategori';
  static const String ortuDashboard = '$baseUrl/ortu/dashboard';
  static const String ortuMonitoring = '$baseUrl/ortu/monitoring';
  static const String ortuRiwayat = '$baseUrl/ortu/riwayat';
  static const String ortuJadwal = '$baseUrl/ortu/jadwal';

  // --- Helper Headers ---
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
