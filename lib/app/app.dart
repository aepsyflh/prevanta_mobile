import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';

/// Widget root aplikasi Prevanta.
///
/// Berisi konfigurasi MaterialApp: tema, routing, dan pengaturan umum.
class PrevantaApp extends StatelessWidget {
  const PrevantaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prevanta',
      debugShowCheckedModeBanner: false,

      // --- Tema Aplikasi ---
      theme: ThemeData(
        // Warna utama Prevanta (maroon/merah gelap sesuai website)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B1A1A), // Maroon Prevanta
          brightness: Brightness.light,
        ),

        // Scaffold background
        scaffoldBackgroundColor: const Color(0xFFFAF6F3), // Krem lembut

        // AppBar
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1A1A2E),
          elevation: 0,
          centerTitle: true,
        ),

        // Input decoration (untuk TextFormField)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF8B1A1A),
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 14,
          ),
        ),

        // Elevated Button
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B1A1A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Outlined Button
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF555555),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: const BorderSide(color: Color(0xFFDDDDDD)),
          ),
        ),

        // Font
        fontFamily: 'Roboto',

        useMaterial3: true,
      ),

      // --- Routing ---
      initialRoute: AppRoutes.login,
      routes: AppRoutes.routes,
    );
  }
}
