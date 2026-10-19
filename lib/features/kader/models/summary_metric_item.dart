import 'package:flutter/material.dart';

class SummaryMetricItem {
  final String title;
  final String value;
  final String? unit;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Color? titleColor;
  final Color? valueColor;
  final Color? borderColor;

  const SummaryMetricItem({
    required this.title,
    required this.value,
    this.unit,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.titleColor,
    this.valueColor,
    this.borderColor,
  });
}
