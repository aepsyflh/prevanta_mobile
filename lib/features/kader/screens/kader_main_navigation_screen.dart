import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/shared/screens/dashboard.dart';
import 'package:prevanta_mobile/features/kader/screens/monitoring.dart';
import 'package:prevanta_mobile/features/kader/screens/jadwal.dart';
import 'package:prevanta_mobile/features/kader/screens/edukasi.dart';

/// Shell Scaffold utama untuk Kader.
/// Menggunakan IndexedStack sehingga tab tidak pernah destroy & bottom nav tidak refresh/flicker.
class KaderMainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const KaderMainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<KaderMainNavigationScreen> createState() => _KaderMainNavigationScreenState();
}

class _KaderMainNavigationScreenState extends State<KaderMainNavigationScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    SharedDashboardScreen(role: 'kader', isNestedInMainNav: true),
    KaderMonitoringPage(isNestedInMainNav: true),
    JadwalPage(isNestedInMainNav: true),
    KaderEdukasiPage(isNestedInMainNav: true),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Membuat floating nav bar tampak melayang di atas konten
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavBar.kader(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (_currentIndex != index) {
            setState(() {
              _currentIndex = index;
            });
          }
        },
      ),
    );
  }
}
