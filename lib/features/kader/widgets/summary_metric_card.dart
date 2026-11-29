import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/kader/models/summary_metric_item.dart';

class SummaryMetricCard extends StatelessWidget {
  final SummaryMetricItem item;

  const SummaryMetricCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.borderColor ?? const Color(0xFFF1E6EC),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Baris Atas: Judul + Badge Ikon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: AppTextStyles.captionSemiBold.copyWith(
                    fontSize: 12,
                    color: item.titleColor ?? const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.iconBgColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor,
                  size: 16.5,
                ),
              ),
            ],
          ),

          // Baris Bawah: Nilai Angka + Satuan
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                item.value,
                style: AppTextStyles.metricValue.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: item.valueColor ?? const Color(0xFF0F172A),
                  height: 1,
                ),
              ),
              if (item.unit != null) ...[
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.unit!,
                    style: AppTextStyles.metricUnit.copyWith(
                      fontSize: 11,
                      color: const Color(0xFF94A3B8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
