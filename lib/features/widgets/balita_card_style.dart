import 'package:flutter/material.dart';

/// Shared outer styling for child cards in Monitoring and Verification.
abstract final class BalitaCardStyle {
  static const EdgeInsets margin = EdgeInsets.only(bottom: 14);
  static const double indicatorWidth = 4.5;

  static const BoxDecoration decoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.all(Radius.circular(16)),
    border: Border.fromBorderSide(
      BorderSide(color: Color(0xFFF1F3F5), width: 1.2),
    ),
    boxShadow: [
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 10,
        offset: Offset(0, 3),
      ),
    ],
  );
}
