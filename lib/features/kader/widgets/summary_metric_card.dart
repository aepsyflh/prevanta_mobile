import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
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
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.borderColor ?? AppColors.border,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 8,
            offset: Offset(0, 2),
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
              Text(
                item.title,
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 12.5,
                  color: item.titleColor ?? AppColors.textBody,
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor,
                  size: 17,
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
                  fontSize: 23,
                  color: item.valueColor ?? AppColors.textDark,
                  height: 1,
                ),
              ),
              if (item.unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  item.unit!,
                  style: AppTextStyles.metricUnit.copyWith(fontSize: 11.5),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
