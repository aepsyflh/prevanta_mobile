import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/kader/models/summary_metric_item.dart';
import 'package:prevanta_mobile/features/kader/widgets/age_group_status_card.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/kader/widgets/stunting_trend_chart.dart';
import 'package:prevanta_mobile/features/kader/widgets/summary_metric_card.dart';

class DashboardKader extends StatefulWidget {
  const DashboardKader({super.key});

  @override
  State<DashboardKader> createState() => _DashboardKaderState();
}

typedef KaderDashboardScreen = DashboardKader;

class _DashboardKaderState extends State<DashboardKader> {
  int _currentNavIndex = 0;

  // Daftar 6 kartu metrik RINGKASAN HARI INI
  static const List<SummaryMetricItem> _summaryMetrics = [
    SummaryMetricItem(
      title: 'Total Balita',
      value: '68',
      unit: 'Jiwa',
      icon: Icons.groups_rounded,
      iconColor: AppColors.primary,
      iconBgColor: AppColors.primaryLight,
    ),
    SummaryMetricItem(
      title: 'Hadir Ditimbang',
      value: '42',
      unit: '/ 68 Balita',
      icon: Icons.scale_rounded,
      iconColor: Color(0xFF9333EA),
      iconBgColor: Color(0xFFF3E8FF),
    ),
    SummaryMetricItem(
      title: 'Prevalensi',
      value: '21.9%',
      titleColor: AppColors.primaryDark,
      valueColor: AppColors.primaryDark,
      icon: Icons.insert_chart_rounded,
      iconColor: Colors.white,
      iconBgColor: AppColors.primaryDark,
      borderColor: AppColors.primaryTint,
    ),
    SummaryMetricItem(
      title: 'Gizi Baik',
      value: '30',
      unit: 'Balita',
      valueColor: AppColors.greenDark,
      icon: Icons.check_circle_rounded,
      iconColor: AppColors.green,
      iconBgColor: AppColors.greenTint,
    ),
    SummaryMetricItem(
      title: 'Kondisi Pendek',
      value: '7',
      unit: 'Balita',
      valueColor: AppColors.amber,
      icon: Icons.sort_rounded,
      iconColor: AppColors.amber,
      iconBgColor: AppColors.amberTint,
    ),
    SummaryMetricItem(
      title: 'Sangat Pendek',
      value: '5',
      unit: 'Balita',
      valueColor: AppColors.red,
      icon: Icons.error_rounded,
      iconColor: AppColors.red,
      iconBgColor: AppColors.redTint,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isCompact = screenWidth < 380;
    final double horizontalPadding = isCompact ? 12.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            // Top Header Bar (Fixed / Tidak ikut discroll)
            KaderHeader(horizontalPadding: horizontalPadding),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),

              // Welcome Banner Hero Card
              KaderHeroWelcomeCard(
                horizontalPadding: horizontalPadding,
                isCompact: isCompact,
              ),

              const SizedBox(height: 20),

              // Ringkasan Hari Ini Section Header
              _buildSectionHeader(
                title: 'RINGKASAN HARI INI',
                actionText: 'Posko RW 03',
                padding: horizontalPadding,
              ),
              const SizedBox(height: 10),

              // Ringkasan Hari Ini Grid
              _buildSummaryGrid(horizontalPadding),

              const SizedBox(height: 20),

              // Analisis Longitudinal (Tren Prevalensi Stunting & Chart)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: const StuntingTrendChart(),
              ),

              const SizedBox(height: 20),

              // Status Balita Per Usia
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: const AgeGroupStatusCard(),
              ),

              const SizedBox(height: 24),

              // Footer Info
              _buildFooter(),
            ],
          ),
        ),
      ),
    ],
  ),
),
      bottomNavigationBar: AppBottomNavBar.kader(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.kaderMonitoring);
          } else if (index == 2) {
            Navigator.pushNamed(context, AppRoutes.kaderJadwal);
          } else if (index == 3) {
            Navigator.pushNamed(context, AppRoutes.kaderEdukasi);
          } else {
            setState(() {
              _currentNavIndex = index;
            });
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionText,
    required double padding,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 12,
              letterSpacing: 0.6,
            ),
          ),
          if (actionText != null)
            Text(
              actionText,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 12,
                color: AppColors.primaryDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid(double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const crossAxisCount = 2;
          const crossAxisSpacing = 12.0;
          const mainAxisSpacing = 12.0;

          final itemWidth =
              (constraints.maxWidth - crossAxisSpacing) / crossAxisCount;
          const itemHeight = 86.0;
          final childAspectRatio = itemWidth / itemHeight;

          return GridView.builder(
            itemCount: _summaryMetrics.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              return SummaryMetricCard(item: _summaryMetrics[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Text(
            'Prevanta Mobile - Sistem Terintegrasi Stunting',
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Versi 1.0.0 • Kementerian Kesehatan RI & Puskesmas Sukamaju',
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
