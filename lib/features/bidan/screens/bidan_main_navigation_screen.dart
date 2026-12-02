import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/bidan/screens/monitoring.dart';
import 'package:prevanta_mobile/features/bidan/screens/verifikasi.dart';
import 'package:prevanta_mobile/shared/screens/dashboard.dart';

/// Shell Scaffold utama untuk Bidan.
/// Menggunakan IndexedStack sehingga tab tidak pernah destroy & bottom nav tidak refresh/flicker.
class BidanMainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const BidanMainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<BidanMainNavigationScreen> createState() =>
      _BidanMainNavigationScreenState();
}

class _BidanMainNavigationScreenState extends State<BidanMainNavigationScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    SharedDashboardScreen(role: 'bidan', isNestedInMainNav: true),
    BidanMonitoringPage(isNestedInMainNav: true),
    VerifikasiScreen(isNestedInMainNav: true),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavBar.bidan(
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
