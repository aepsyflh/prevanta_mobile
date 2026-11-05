import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/summary_metric_item.dart';
import 'package:prevanta_mobile/features/kader/widgets/age_group_status_card.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/kader/widgets/stunting_trend_chart.dart';
import 'package:prevanta_mobile/features/kader/widgets/summary_metric_card.dart';
import 'package:prevanta_mobile/shared/models/dashboard_model.dart';
import 'package:prevanta_mobile/shared/service/dashboard_service.dart';

class SharedDashboardScreen extends StatefulWidget {
  final String? role;

  const SharedDashboardScreen({super.key, this.role});

  @override
  State<SharedDashboardScreen> createState() => _SharedDashboardScreenState();
}

typedef DashboardScreen = SharedDashboardScreen;
typedef DashboardKader = SharedDashboardScreen;
typedef KaderDashboardScreen = SharedDashboardScreen;
typedef BidanDashboardScreen = SharedDashboardScreen;

class _SharedDashboardScreenState extends State<SharedDashboardScreen> {
  int _currentNavIndex = 0;
  final DashboardService _dashboardService = DashboardService();

  DashboardDataModel? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final data = await _dashboardService.getDashboardData(role: widget.role);

    if (!mounted) return;

    setState(() {
      _dashboardData = data;
      _isLoading = false;
    });
  }

  List<SummaryMetricItem> _getSummaryMetrics() {
    final data = _dashboardData;

    final String totalBalitaStr = data != null ? data.totalBalita.toString() : '68';
    final String hadirStr = data != null ? data.hadirDitimbang.toString() : '42';
    final String unitHadir = '/ $totalBalitaStr Balita';
    final String prevalensiStr = data != null ? '${data.prevalensi.toStringAsFixed(1)}%' : '21.9%';
    final String giziNormalStr = data != null ? data.giziNormal.toString() : '30';
    final String pendekStr = data != null ? data.pendek.toString() : '7';
    final String sangatPendekStr = data != null ? data.sangatPendek.toString() : '5';

    return [
      SummaryMetricItem(
        title: 'Total Balita',
        value: totalBalitaStr,
        unit: 'Jiwa',
        icon: Icons.groups_rounded,
        iconColor: AppColors.primary,
        iconBgColor: AppColors.primaryLight,
      ),
      SummaryMetricItem(
        title: 'Hadir Ditimbang',
        value: hadirStr,
        unit: unitHadir,
        icon: Icons.scale_rounded,
        iconColor: const Color(0xFF9333EA),
        iconBgColor: const Color(0xFFF3E8FF),
      ),
      SummaryMetricItem(
        title: 'Prevalensi',
        value: prevalensiStr,
        titleColor: AppColors.primaryDark,
        valueColor: AppColors.primaryDark,
        icon: Icons.insert_chart_rounded,
        iconColor: Colors.white,
        iconBgColor: AppColors.primaryDark,
        borderColor: AppColors.primaryTint,
      ),
      SummaryMetricItem(
        title: 'Gizi Baik',
        value: giziNormalStr,
        unit: 'Balita',
        valueColor: AppColors.greenDark,
        icon: Icons.check_circle_rounded,
        iconColor: AppColors.green,
        iconBgColor: AppColors.greenTint,
      ),
      SummaryMetricItem(
        title: 'Kondisi Pendek',
        value: pendekStr,
        unit: 'Balita',
        valueColor: AppColors.amber,
        icon: Icons.sort_rounded,
        iconColor: AppColors.amber,
        iconBgColor: AppColors.amberTint,
      ),
      SummaryMetricItem(
        title: 'Sangat Pendek',
        value: sangatPendekStr,
        unit: 'Balita',
        valueColor: AppColors.red,
        icon: Icons.error_rounded,
        iconColor: AppColors.red,
        iconBgColor: AppColors.redTint,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isCompact = screenWidth < 380;
    final double horizontalPadding = isCompact ? 12.0 : 16.0;

    final effectiveRole = (widget.role ?? AuthService.currentUser?.role ?? 'kader').toLowerCase();
    final summaryMetrics = _getSummaryMetrics();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            // Top Header Bar (Fixed / Tidak ikut discroll)
            KaderHeader(horizontalPadding: horizontalPadding),

            // Scrollable Content dengan Pull to Refresh
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: AppColors.primaryDark,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),

                      // Welcome Banner Hero Card
                      KaderHeroWelcomeCard(
                        horizontalPadding: horizontalPadding,
                        isCompact: isCompact,
                        userRole: effectiveRole,
                      ),

                      const SizedBox(height: 20),

                      // Ringkasan Hari Ini Section Header
                      _buildSectionHeader(
                        title: 'RINGKASAN HARI INI',
                        actionText: effectiveRole == 'bidan' ? 'Puskesmas Sukamaju' : 'Posko RW 03',
                        padding: horizontalPadding,
                      ),
                      const SizedBox(height: 10),

                      // Ringkasan Hari Ini Grid
                      _buildSummaryGrid(horizontalPadding, summaryMetrics),

                      const SizedBox(height: 20),

                      // Analisis Longitudinal (Tren Prevalensi Stunting & Chart)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                        child: StuntingTrendChart(
                          labels: _dashboardData?.trenLabels,
                          values: _dashboardData?.trenValues,
                          latestPrevalence: _dashboardData?.prevalensi,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Status Balita Per Usia
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                        child: AgeGroupStatusCard(
                          stat023: _dashboardData?.stat023,
                          stat2459: _dashboardData?.stat2459,
                          totalDiukurHariIni: _dashboardData?.totalDiukurHariIni,
                          totalBalita: _dashboardData?.totalBalita,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Footer Info
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: effectiveRole == 'bidan'
          ? AppBottomNavBar.bidan(
              currentIndex: _currentNavIndex,
              onTap: (index) {
                if (index == 1) {
                  Navigator.pushNamed(context, AppRoutes.bidanMonitoring);
                } else if (index == 2) {
                  Navigator.pushNamed(context, AppRoutes.bidanVerifikasi);
                } else {
                  setState(() {
                    _currentNavIndex = index;
                  });
                }
              },
            )
          : AppBottomNavBar.kader(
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

  Widget _buildSummaryGrid(double horizontalPadding, List<SummaryMetricItem> metrics) {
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
            itemCount: metrics.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              return SummaryMetricCard(item: metrics[index]);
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
