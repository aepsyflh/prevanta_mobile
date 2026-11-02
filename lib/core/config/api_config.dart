class ApiConfig {
  /// Base URL API Laravel.
  /// Sesuaikan dengan platform yang kamu gunakan:
  /// - Android Emulator : 'http://10.0.2.2:8000/api'
  /// - Windows / Web / iOS Sim : 'http://127.0.0.1:8000/api'
  /// - HP Fisik (Wi-Fi) : 'http://<IP_KOMPUTER_ANDA>:8000/api'
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // --- Endpoints Auth ---
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String me = '$baseUrl/me';

  // --- Endpoints Dashboard ---
  static const String dashboard = '$baseUrl/dashboard';

  // --- Endpoints Balita & Monitoring ---
  static const String monitoringBalita = '$baseUrl/monitoring-balita';
  static const String balita = '$baseUrl/balita';
  static const String orangTua = '$baseUrl/orang-tua';

  // --- Endpoints Jadwal & Edukasi ---
  static const String jadwal = '$baseUrl/jadwal';
  static const String edukasi = '$baseUrl/edukasi';
  // --- Endpoints Role Orang Tua ---
  static const String ortuDashboard = '$baseUrl/ortu/dashboard';
  static const String ortuMonitoring = '$baseUrl/ortu/monitoring';
  static const String ortuRiwayat = '$baseUrl/ortu/riwayat';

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