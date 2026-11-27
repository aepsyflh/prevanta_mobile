import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/shared/models/dashboard_model.dart';

// ══════════════════════════════════════════════════════════════════
//  AgeGroupStatusCard — Clean Clinical & Human-Centered Design
//  Didesain tenang, minimal warna yang menyilaukan, tipografi besar,
//  dan ramah dibaca oleh orang tua / kader posyandu.
// ══════════════════════════════════════════════════════════════════

class AgeGroupStatusCard extends StatelessWidget {
  final AgeGroupStat? stat023;
  final AgeGroupStat? stat2459;
  final int? totalDiukurHariIni;
  final int? totalBalita;

  const AgeGroupStatusCard({
    super.key,
    this.stat023,
    this.stat2459,
    this.totalDiukurHariIni,
    this.totalBalita,
  });

  @override
  Widget build(BuildContext context) {
    // ── Data Grup 1: 0–23 Bulan ──────────────────────────────────
    final int n023Total = stat023?.total ?? 24;
    final int n023Normal = stat023?.normal ?? 18;
    final int n023Pendek = stat023?.pendek ?? 4;
    final int n023Sangat = stat023?.sangat ?? 2;

    // ── Data Grup 2: 24–59 Bulan ─────────────────────────────────
    final int n2459Total = stat2459?.total ?? 18;
    final int n2459Normal = stat2459?.normal ?? 12;
    final int n2459Pendek = stat2459?.pendek ?? 3;
    final int n2459Sangat = stat2459?.sangat ?? 3;

    final int risikoGolden = n023Pendek + n023Sangat;

    // Subtitle pengukuran yang manusiawi
    final String subtitleDiukur = totalDiukurHariIni != null
        ? (totalBalita != null
            ? '$totalDiukurHariIni dari $totalBalita anak sudah diukur hari ini'
            : '$totalDiukurHariIni anak sudah diukur hari ini')
        : '42 dari 68 anak sudah diukur hari ini';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Utama ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Balita Per Usia',
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitleDiukur,
                        style: AppTextStyles.captionRegular.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: const Icon(
                    Icons.groups_2_outlined,
                    size: 20,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFF0EBE6)),

          // ── Bagian 1: Usia 0–23 Bulan ─────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: _buildAgeCategoryBlock(
              title: 'Usia 0 – 23 Bulan',
              subtitle: '1000 Hari Pertama Kehidupan (Prioritas)',
              total: n023Total,
              normal: n023Normal,
              pendek: n023Pendek,
              sangat: n023Sangat,
              isPriority: true,
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFF0EBE6)),

          // ── Bagian 2: Usia 24–59 Bulan ────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: _buildAgeCategoryBlock(
              title: 'Usia 24 – 59 Bulan',
              subtitle: 'Balita Usia Prasekolah',
              total: n2459Total,
              normal: n2459Normal,
              pendek: n2459Pendek,
              sangat: n2459Sangat,
              isPriority: false,
            ),
          ),

          // ── Catatan Ringkas di Bagian Bawah ───────────────────────
          if (risikoGolden > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFDFBF7),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
                border: Border(
                  top: BorderSide(color: Color(0xFFF0EBE6)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Perhatian: Ada $risikoGolden balita usia 0–23 bulan berkategori pendek/sangat pendek yang perlu pendampingan gizi & PMT.',
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 12,
                        color: AppColors.textBody,
                        height: 1.45,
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

  // ════════════════════════════════════════════════════════════════
  // BLOK KATEGORI USIA (TENANG, BERSIH, MUDAH DIBACA)
  // ════════════════════════════════════════════════════════════════
  Widget _buildAgeCategoryBlock({
    required String title,
    required String subtitle,
    required int total,
    required int normal,
    required int pendek,
    required int sangat,
    required bool isPriority,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul kelompok usia + total
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodySemiBold.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      if (isPriority) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDECEF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '1000 HPK',
                            style: AppTextStyles.badge.copyWith(
                              fontSize: 9.5,
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: AppTextStyles.captionRegular.copyWith(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$total Balita',
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 12,
                color: AppColors.textBody,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 3 Kolom Status: Background putih netral dengan border halus
        Row(
          children: [
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Normal',
                count: normal,
                indicatorColor: AppColors.green,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Pendek',
                count: pendek,
                indicatorColor: AppColors.amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Sangat Pendek',
                count: sangat,
                indicatorColor: AppColors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  // ITEM METRIK STATUS (BERSIH & ANGKANYA BESAR JELAS)
  // ════════════════════════════════════════════════════════════════
  Widget _buildCleanMetricItem({
    required String label,
    required int count,
    required Color indicatorColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Titik warna indikator + Label status
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionRegular.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBody,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Angka besar tegas dengan warna gelap kontras tinggi
          Text(
            '$count',
            style: AppTextStyles.metricValue.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.0,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            'anak',
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
