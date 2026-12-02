import 'package:flutter/material.dart';
import 'package:prevanta_mobile/shared/screens/monitoring_balita_screen.dart';

class BidanMonitoringPage extends StatelessWidget {
  final bool isNestedInMainNav;

  const BidanMonitoringPage({super.key, this.isNestedInMainNav = false});

  @override
  Widget build(BuildContext context) {
    return SharedMonitoringBalitaScreen(
      role: 'bidan',
      isNestedInMainNav: isNestedInMainNav,
    );
  }
}
