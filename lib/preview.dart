import 'package:flutter/material.dart';

// Ganti import ini sesuai halaman yang ingin lu preview
import 'package:prevanta_mobile/features/kader/screens/dashboard_kader.dart';

void main() {
  runApp(const PreviewApp());
}

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prevanta Preview',
      home: const KaderDashboardScreen(),
    );
  }
}