import 'package:flutter/material.dart';

// --- Import semua screen ---
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/kader/screens/dashboard_kader.dart';
import 'package:prevanta_mobile/features/kader/screens/create.dart';



/// ```dart
/// Navigator.pushNamed(context, AppRoutes.login);
/// ```
class AppRoutes {
  // --- Nama-nama Route ---
  static const String login = '/login';
  static const String kaderDashboard = '/kader/dashboard';
  static const String kaderTambahBalita = '/kader/tambah-balita';


  /// Map dari semua route ke widget screen-nya.
  /// Digunakan oleh MaterialApp sebagai parameter `routes`.
  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginScreen(),
      kaderDashboard: (context) => const KaderDashboardScreen(),
      kaderTambahBalita: (context) => const TambahBalitaScreen(),
    };
  }
}
