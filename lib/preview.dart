import 'package:flutter/material.dart';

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
      home: SharedDashboardScreen(role: 'kader'),
    );
  }
}
