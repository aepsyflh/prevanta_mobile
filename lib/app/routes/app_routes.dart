import 'package:flutter/material.dart';

// --- Import semua screen ---
import 'package:prevanta_mobile/features/auth/screens/splash_screen.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_email_screen.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_otp_screen.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_reset_screen.dart';
import 'package:prevanta_mobile/features/kader/screens/create.dart';
import 'package:prevanta_mobile/features/kader/screens/edit_balita.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/anakku.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/edukasi.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/notifikasi.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/riwayat.dart';
import 'package:prevanta_mobile/features/kader/screens/create_edukasi.dart';
import 'package:prevanta_mobile/features/kader/screens/kader_main_navigation_screen.dart';
import 'package:prevanta_mobile/features/kader/screens/notifikasi.dart';
import 'package:prevanta_mobile/features/kader/screens/profil_balita.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/kms_screen.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/profil_orang_tua.dart';
import 'package:prevanta_mobile/features/bidan/screens/bidan_main_navigation_screen.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

class AppRoutes {
  // --- Auth ---
  static const String splash = '/splash';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String forgotPasswordVerifyOtp = '/forgot-password/verify-otp';
  static const String forgotPasswordReset = '/forgot-password/reset-password';

  // --- Route Role Kader ---
  static const String kaderDashboard = '/kader/dashboard';
  static const String kaderMonitoring = '/kader/monitoring';
  static const String kaderProfilBalita = '/kader/balita/kms';
  static const String kaderTambahBalita = '/kader/tambah-balita';
  static const String kaderEditBalita = '/kader/edit-balita';
  static const String kaderJadwal = '/kader/jadwal';
  static const String kaderEdukasi = '/kader/edukasi';
  static const String kaderCreateEdukasi = '/kader/create-edukasi';
  static const String kaderNotifikasi = '/kader/notifikasi';

  // --- Route Role Bidan ---
  static const String bidanDashboard = '/bidan/dashboard';
  static const String bidanMonitoring = '/bidan/monitoring';
  static const String bidanVerifikasi = '/bidan/verifikasi';

  // --- Route Role Orang Tua ---
  static const String ortuAnakku = '/ortu/anakku';
  static const String ortuMonitoring = '/ortu/monitoring';
  static const String ortuRiwayat = '/ortu/riwayat';
  static const String ortuEdukasi = '/ortu/edukasi';
  static const String ortuProfil = '/ortu/profil';
  static const String ortuNotifikasi = '/ortu/notifikasi';



  /// Map dari semua route ke widget screen-nya.
  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      // Auth
      login: (context) => const LoginScreen(),
      forgotPassword: (context) => const ForgotPasswordEmailScreen(),
      forgotPasswordVerifyOtp: (context) => const ForgotPasswordOtpScreen(),
      forgotPasswordReset: (context) => const ForgotPasswordResetScreen(),

      // Kader (Menggunakan Shell IndexedStack agar Nav Bar mengambang & tidak pernah reload)
      kaderDashboard: (context) => const KaderMainNavigationScreen(initialIndex: 0),
      kaderMonitoring: (context) => const KaderMainNavigationScreen(initialIndex: 1),
      kaderJadwal: (context) => const KaderMainNavigationScreen(initialIndex: 2),
      kaderEdukasi: (context) => const KaderMainNavigationScreen(initialIndex: 3),
      kaderProfilBalita: (context) => const KaderProfilBalitaPage(),
      kaderTambahBalita: (context) => const TambahBalitaScreen(),
      kaderEditBalita: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Map<String, dynamic>) {
          return EditBalitaScreen(
            balitaId: args['balitaId']?.toString() ?? '',
            initialItem: args['initialItem'] as BalitaMonitoringItem?,
          );
        }
        return EditBalitaScreen(balitaId: args?.toString() ?? '');
      },
      kaderCreateEdukasi: (context) => const CreateEdukasiPage(),
      kaderNotifikasi: (context) => const KaderNotifikasiScreen(),

      // Orang Tua
      ortuAnakku: (context) => const AnakkuScreen(),
      ortuMonitoring: (context) => const KmsScreen(),
      ortuRiwayat: (context) => const RiwayatScreen(),
      ortuEdukasi: (context) => const EdukasiPage(),
      ortuNotifikasi: (context) => const NotifikasiScreen(),
      ortuProfil: (context) => const ProfilOrangTuaScreen(),

      // Bidan (Menggunakan Shell IndexedStack agar Nav Bar mengambang & tidak pernah reload)
      bidanDashboard: (context) => const BidanMainNavigationScreen(initialIndex: 0),
      bidanMonitoring: (context) => const BidanMainNavigationScreen(initialIndex: 1),
      bidanVerifikasi: (context) => const BidanMainNavigationScreen(initialIndex: 2),
    };
  }

  
  
}
