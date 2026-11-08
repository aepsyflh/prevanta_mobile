import 'package:flutter/material.dart';

// Ganti import ini sesuai halaman yang ingin lu preview
import 'package:prevanta_mobile/features/auth/screens/splash_screen.dart';
// Ganti import ini sesuai halaman yang ingin di-preview
import 'package:prevanta_mobile/shared/screens/dashboard.dart';

void main() { 
  runApp(const PreviewApp());
}

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prevanta Preview',
<<<<<<< HEAD
      home: const SplashScreen(),
=======
      home: SharedDashboardScreen(role: 'kader'),
>>>>>>> 950bbd0655025ee123cc7b9696875acb7933f059
    );
  }
}
