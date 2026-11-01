import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/bidan/models/balita_verifikasi.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/bidan/widgets/verifikasi_widgets.dart';

class BidanDashboardScreen extends StatefulWidget {
  const BidanDashboardScreen({super.key});

  @override
  State<BidanDashboardScreen> createState() => _BidanDashboardScreenState();
}

class _BidanDashboardScreenState extends State<BidanDashboardScreen> {
  final BidanService _bidanService = BidanService();

  @override
  void initState() {
    super.initState();
    _bidanService.syncWithBackend().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _bidanService.getSummaryMetrics();
    final allBalita = _bidanService.allBalita;
    final balitaPerluPerhatian = allBalita
        .where((b) =>
            b.status == StatusGizi.sangatPendek ||
            b.status == StatusGizi.pendek)
        .toList();

    final user = AuthService.currentUser;
    final bidanName = user != null && user.nama.isNotEmpty
        ? user.nama
        : 'Bidan Mawar';

    final screenWidth = MediaQuery.of(context).size.width;
    final double hp = screenWidth < 380 ? 12.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: hp, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Bidan ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: AppColors.primaryDark,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Bertugas,',
                            style: AppTextStyles.captionRegular
                                .copyWith(color: AppColors.textMuted),
                          ),
                          Text(
                            bidanName,
                            style: AppTextStyles.h3.copyWith(
                              fontSize: 16,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryTint),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded,
                            size: 14, color: AppColors.primaryDark),
                        const SizedBox(width: 4),
                        Text(
                          'Bidan Pembina',
                          style: AppTextStyles.captionSemiBold.copyWith(
                            fontSize: 11,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Hero Banner Dasbor ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryDarkDeep],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Wilayah Binaan Posyandu Mawar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.insights_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Prevalensi Stunting: ${metrics['prevalensi']}%',
                      style: AppTextStyles.h2.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${metrics['stuntingCount']} dari ${metrics['totalBalita']} balita terindikasi stunting (2 Pendek, 1 Sangat Pendek).',
                      style: AppTextStyles.bodyRegular.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ── Kartu Metrik Ringkasan ──
              Text(
                'Ringkasan Data Balita Riil',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 15,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      title: 'Total Balita',
                      value: '${metrics['totalBalita']}',
                      subtitle: 'Terdaftar di DB',
                      icon: Icons.groups_rounded,
                      color: AppColors.primary,
                      bgColor: AppColors.primaryLight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      title: 'Perlu Verifikasi',
                      value: '${metrics['menungguVerifikasi']}',
                      subtitle: 'Menunggu Pengesahan',
                      icon: Icons.pending_actions_rounded,
                      color: const Color(0xFFD97706),
                      bgColor: const Color(0xFFFEF3C7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      title: 'Terverifikasi',
                      value: '${metrics['terverifikasi']}',
                      subtitle: 'Sudah Disahkan',
                      icon: Icons.verified_rounded,
                      color: AppColors.green,
                      bgColor: AppColors.greenTint,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      title: 'Gizi Normal',
                      value: '${metrics['giziNormal']}',
                      subtitle: 'Sesuai Standar KMS',
                      icon: Icons.sentiment_very_satisfied_rounded,
                      color: const Color(0xFF2563EB),
                      bgColor: const Color(0xFFDBEAFE),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ── Banner Cepat ke Verifikasi ──
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.bidanVerifikasi);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VColors.pinkSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: VColors.pinkBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: VColors.action,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.checklist_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Verifikasi Pengukuran Balita',
                                  style: AppTextStyles.h3.copyWith(
                                    fontSize: 14,
                                    color: VColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: VColors.action,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${metrics['menungguVerifikasi']} Baru',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Validasi hasil ukur kader dan berikan rujukan / PMT',
                              style: AppTextStyles.captionRegular.copyWith(
                                color: VColors.textBody,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: VColors.primaryDark),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Daftar Prioritas Rujukan Balita ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 18, color: AppColors.red),
                      const SizedBox(width: 6),
                      Text(
                        'Prioritas Perhatian & Rujukan',
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 14,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.bidanMonitoring);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lihat Semua',
                      style: AppTextStyles.captionSemiBold.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (balitaPerluPerhatian.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'Semua balita dalam kondisi gizi baik.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ),
                )
              else
                ...balitaPerluPerhatian.map(
                  (b) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: b.status == StatusGizi.sangatPendek
                            ? AppColors.red.withValues(alpha: 0.3)
                            : AppColors.amber.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: b.status == StatusGizi.sangatPendek
                                ? const Color(0xFFFFE4E6)
                                : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              b.nama.isNotEmpty ? b.nama[0].toUpperCase() : 'B',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: b.status == StatusGizi.sangatPendek
                                    ? AppColors.red
                                    : AppColors.amber,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.nama,
                                style: AppTextStyles.h3.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${b.umurBulan} Bulan · Ortu: ${b.namaIbu}',
                                style: AppTextStyles.captionRegular.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: b.status == StatusGizi.sangatPendek
                                    ? AppColors.red
                                    : AppColors.amber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                b.status == StatusGizi.sangatPendek
                                    ? 'Sangat Pendek'
                                    : 'Pendek',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              b.zScoreLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: PrevantaBottomNav(
        currentIndex: 0,
        onTap: (i) {
          if (i == 1) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanMonitoring);
          } else if (i == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanVerifikasi);
          }
        },
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyles.captionRegular.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(
              fontSize: 18,
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTextStyles.captionRegular.copyWith(
              color: AppColors.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
