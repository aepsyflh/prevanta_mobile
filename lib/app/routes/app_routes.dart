import 'package:flutter/material.dart';

// --- Import semua screen ---
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/shared/screens/dashboard.dart';
import 'package:prevanta_mobile/features/kader/screens/create.dart';
import 'package:prevanta_mobile/features/kader/screens/jadwal.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/anakku.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/edukasi.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/riwayat.dart';
import 'package:prevanta_mobile/features/kader/screens/edukasi.dart';
import 'package:prevanta_mobile/features/bidan/screens/dashboard.dart';
import 'package:prevanta_mobile/features/bidan/screens/verifikasi.dart';
import 'package:prevanta_mobile/features/kader/screens/create_edukasi.dart';
import 'package:prevanta_mobile/features/kader/screens/monitoring.dart';
import 'package:prevanta_mobile/features/bidan/screens/monitoring.dart';

class AppRoutes {
  // --- Nama-nama Route ---
  static const String login = '/login';

  // Route Role Kader
  static const String kaderDashboard = '/kader/dashboard';
  static const String kaderTambahBalita = '/kader/tambah-balita';
  static const String kaderJadwal = '/kader/jadwal';
  static const String kaderEdukasi = '/kader/edukasi';
  static const String kaderCreateEdukasi = '/kader/create-edukasi';
  static const String ortuAnakku = '/ortu/anakku';
  static const String ortuEdukasi = '/ortu/edukasi';
  static const String bidanDashboard = '/bidan/dashboard';
  static const String bidanVerifikasi = '/bidan/verifikasi';
  static const String kaderMonitoring = '/kader/monitoring';

  // Route Role Orang Tua
  // static const String ortuAnakku = '/ortu/anakku';
  static const String ortuMonitoring = '/ortu/monitoring';
  static const String ortuRiwayat = '/ortu/riwayat';
  // static const String ortuEdukasi = '/ortu/edukasi';

  // Route Role Bidan
  // static const String bidanDashboard = '/bidan/dashboard';
  static const String bidanMonitoring = '/bidan/monitoring';

  /// Map dari semua route ke widget screen-nya.
  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginScreen(),
      kaderDashboard: (context) => const SharedDashboardScreen(role: 'kader'),
      kaderTambahBalita: (context) => const TambahBalitaScreen(),
      kaderJadwal: (context) => const JadwalPage(),
      kaderEdukasi: (context) => const KaderEdukasiPage(),
      kaderCreateEdukasi: (context) => const CreateEdukasiPage(),
      ortuAnakku: (context) => const AnakkuScreen(),
      ortuEdukasi: (context) => const EdukasiPage(),
      bidanVerifikasi: (context) => const VerifikasiScreen(),
      bidanDashboard: (context) => const SharedDashboardScreen(role: 'bidan'),
      kaderMonitoring: (context) => const KaderMonitoringPage(),

      // Orang Tua
      ortuAnakku: (context) => const AnakkuScreen(),
      // Sementara diarahkan ke AnakkuScreen sebelum halaman Monitoring & Riwayat dibuat:
      ortuMonitoring: (context) => const AnakkuScreen(),
      // ortuRiwayat: (context) => const AnakkuScreen(),
      ortuRiwayat: (context) => const RiwayatScreen(),
      ortuEdukasi: (context) => const EdukasiPage(),

      // Bidan
      bidanDashboard: (context) => const BidanDashboardScreen(),
      bidanMonitoring: (context) => const BidanMonitoringPage(),
    };
  }
}