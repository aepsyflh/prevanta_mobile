import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class AgeGroupStatusCard extends StatelessWidget {
  const AgeGroupStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kategori Status Balita
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.apartment_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STATUS BALITA PER USIA',
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 13,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Klasifikasi status baku TB/U & BB/U',
                        style: AppTextStyles.captionRegular.copyWith(
                          fontSize: 11,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'WHO Antropometri',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    fontSize: 10.5,
                    color: AppColors.textBody,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Grup 1: 0 - 23 Bulan (1000 HPK)
          _buildAgeCategoryGroup(
            indicatorColor: AppColors.primary,
            ageRange: '0 – 23 Bulan',
            tag: '1000 HPK',
            total: '24',
            normalCount: '18 Anak',
            pendekCount: '4 Anak',
            sangatPendekCount: '2 Anak',
          ),

          const SizedBox(height: 12),

          // Grup 2: 24 - 59 Bulan
          _buildAgeCategoryGroup(
            indicatorColor: AppColors.textBody,
            ageRange: '24 – 59 Bulan',
            total: '18',
            normalCount: '12 Anak',
            pendekCount: '3 Anak',
            sangatPendekCount: '3 Anak',
          ),

          const SizedBox(height: 14),

          // Bar Total Diukur Hari Ini
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Diukur Hari Ini',
                  style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12.5),
                ),
                Text(
                  '42 / 68 Anak',
                  style: AppTextStyles.h3.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Kotak Peringatan Periode Emas (1000 HPK)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.amberTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.amberBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.amber,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 11,
                        color: AppColors.textDark,
                        height: 1.4,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Prioritas Intervensi: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text:
                              '6 anak usia 0–23 bulan dalam kategori pendek/sangat pendek memerlukan pendampingan ketat karena masih berada dalam periode emas 1000 HPK.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeCategoryGroup({
    required Color indicatorColor,
    required String ageRange,
    String? tag,
    required String total,
    required String normalCount,
    required String pendekCount,
    required String sangatPendekCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kategori Usia
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ageRange,
                    style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12.5),
                  ),
                  if (tag != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: AppTextStyles.badge.copyWith(
                          fontSize: 9.5,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                'Total: $total',
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.textBody,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Status Badge Row
          Row(
            children: [
              Expanded(
                child: _buildStatusPill(
                  label: 'Normal',
                  count: normalCount,
                  bgColor: AppColors.greenTint,
                  textColor: AppColors.greenDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatusPill(
                  label: 'Pendek',
                  count: pendekCount,
                  bgColor: AppColors.amberTint,
                  textColor: AppColors.amber,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatusPill(
                  label: 'Sgt Pendek',
                  count: sangatPendekCount,
                  bgColor: AppColors.redTint,
                  textColor: AppColors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill({
    required String label,
    required String count,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.badge.copyWith(
              fontSize: 9.5,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            count,
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 10.5,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
