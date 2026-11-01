import 'package:flutter/material.dart';

// --- Import semua screen ---
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/kader/screens/dashboard_kader.dart';
import 'package:prevanta_mobile/features/kader/screens/create.dart';
import 'package:prevanta_mobile/features/kader/screens/jadwal.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/anakku.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/edukasi.dart';
import 'package:prevanta_mobile/features/kader/screens/edukasi.dart';
import 'package:prevanta_mobile/features/bidan/screens/dashboard.dart';
import 'package:prevanta_mobile/features/bidan/screens/verifikasi.dart';
import 'package:prevanta_mobile/features/kader/screens/monitoring.dart';
import 'package:prevanta_mobile/features/bidan/screens/monitoring.dart';

/// ```dart
/// Navigator.pushNamed(context, AppRoutes.login);
/// ```
class AppRoutes {
  // --- Nama-nama Route ---
  static const String login = '/login';
  static const String kaderDashboard = '/kader/dashboard';
  static const String kaderTambahBalita = '/kader/tambah-balita';
  static const String kaderJadwal = '/kader/jadwal';
  static const String kaderEdukasi = '/kader/edukasi';
  static const String ortuAnakku = '/ortu/anakku';
  static const String ortuEdukasi = '/ortu/edukasi';
  static const String bidanDashboard = '/bidan/dashboard';
  static const String bidanVerifikasi = '/bidan/verifikasi';
  static const String kaderMonitoring = '/kader/monitoring';
  static const String bidanMonitoring = '/bidan/monitoring';

  /// Map dari semua route ke widget screen-nya.
  /// Digunakan oleh MaterialApp sebagai parameter `routes`.
  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginScreen(),
      kaderDashboard: (context) => const KaderDashboardScreen(),
      kaderTambahBalita: (context) => const TambahBalitaScreen(),
      kaderJadwal: (context) => const JadwalPage(),
      kaderEdukasi: (context) => const KaderEdukasiPage(),
      ortuAnakku: (context) => const AnakkuScreen(),
      ortuEdukasi: (context) => const EdukasiPage(),
      bidanDashboard: (context) => const BidanDashboardScreen(),
      bidanVerifikasi: (context) => const VerifikasiScreen(),
      kaderMonitoring: (context) => const KaderMonitoringPage(),
      bidanMonitoring: (context) => const BidanMonitoringPage(),
    };
  }
}
