import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';

/// Bottom navigation bar Orang Tua yang disamakan dengan gaya floating pill Kader/Bidan.
class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomNavBar.orangTua(
      currentIndex: currentIndex,
      onTap: onTap,
    );
  }
}