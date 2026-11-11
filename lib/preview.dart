import 'package:flutter/material.dart';

import 'package:prevanta_mobile/features/auth/screens/splash_screen.dart';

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
      home: SplashScreen(),
    );
  }
}
