import 'package:flutter/material.dart';
import 'package:prevanta_mobile/shared/screens/monitoring_balita_screen.dart';

class KaderMonitoringPage extends StatelessWidget {
  final bool isNestedInMainNav;

  const KaderMonitoringPage({super.key, this.isNestedInMainNav = false});

  @override
  Widget build(BuildContext context) {
    return SharedMonitoringBalitaScreen(
      role: 'kader',
      isNestedInMainNav: isNestedInMainNav,
    );
  }
}
