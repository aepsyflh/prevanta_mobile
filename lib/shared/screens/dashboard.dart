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
        title: 'Total Terdaftar',
        value: totalBalitaStr,
        unit: 'Jiwa',
        valueColor: const Color(0xFFBE3455),
        icon: Icons.groups_rounded,
        iconColor: const Color(0xFFBE3455),
        iconBgColor: const Color(0xFFFDE8EC),
      ),
      SummaryMetricItem(
        title: 'Hadir Ditimbang',
        value: hadirStr,
        unit: unitHadir,
        icon: Icons.scale_rounded,
        iconColor: const Color(0xFF9333EA),
        iconBgColor: const Color(0xFFF5EEFD),
      ),
      SummaryMetricItem(
        title: 'Prevalensi Stunting',
        value: prevalensiStr,
        titleColor: AppColors.primaryDark,
        valueColor: AppColors.primaryDark,
        icon: Icons.insert_chart_rounded,
        iconColor: Colors.white,
        iconBgColor: AppColors.primaryDark,
        borderColor: const Color(0xFFF8CAD6),
      ),
      SummaryMetricItem(
        title: 'Gizi Normal',
        value: giziNormalStr,
        unit: 'Balita',
        valueColor: const Color(0xFF16A34A),
        icon: Icons.check_circle_rounded,
        iconColor: const Color(0xFF16A34A),
        iconBgColor: const Color(0xFFDCFCE7),
      ),
      SummaryMetricItem(
        title: 'Kondisi Pendek',
        value: pendekStr,
        unit: 'Balita',
        valueColor: const Color(0xFFD97706),
        icon: Icons.warning_amber_rounded,
        iconColor: const Color(0xFFD97706),
        iconBgColor: const Color(0xFFFEF3C7),
      ),
      SummaryMetricItem(
        title: 'Sangat Pendek',
        value: sangatPendekStr,
        unit: 'Balita',
        valueColor: const Color(0xFFDC2626),
        icon: Icons.error_outline_rounded,
        iconColor: const Color(0xFFDC2626),
        iconBgColor: const Color(0xFFFEE2E2),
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
      backgroundColor: const Color(0xFFFBF6F7),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Khas Mockup
          _buildMockupBackground(),

          SafeArea(
            top: true,
            bottom: false,
            child: Column(
              children: [
                // Top Header Bar (Fixed / Tidak ikut discroll)
                KaderHeader(horizontalPadding: horizontalPadding),

                // Scrollable Content dengan Pull to Refresh
                Expanded(
                  child: _isLoading && _dashboardData == null
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.primaryDark),
                        )
                      : RefreshIndicator(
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
                          const SizedBox(height: 12),

                          // Welcome Banner Hero Card
                          KaderHeroWelcomeCard(
                            horizontalPadding: horizontalPadding,
                            isCompact: isCompact,
                            userRole: effectiveRole,
                          ),

                          const SizedBox(height: 22),

                          // Ringkasan Hari Ini Section Header
                          _buildSectionHeader(
                            title: 'Ringkasan Hari Ini',
                            actionText: effectiveRole == 'bidan' ? 'Puskesmas Sukamaju' : 'Posko RW 03',
                            padding: horizontalPadding,
                          ),
                          const SizedBox(height: 12),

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
        ],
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

  Widget _buildMockupBackground() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            // Gradasi dasar hangat pastel
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFF0F3),
                    Color(0xFFFDF6F8),
                    Color(0xFFFAF7F6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Blob melengkung organik atas kanan
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE4EA).withValues(alpha: 0.6),
                ),
              ),
            ),
            // Blob melengkung tengah kiri
            Positioned(
              top: 220,
              left: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE8EE).withValues(alpha: 0.45),
                ),
              ),
            ),
            // Blob melengkung bawah kanan
            Positioned(
              bottom: 60,
              right: -80,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE2E8).withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: const Color(0xFF0F172A),
            ),
          ),
          if (actionText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF8CCD7),
                  width: 0.8,
                ),
              ),
              child: Text(
                actionText,
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 11,
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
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
          const itemHeight = 92.0;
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
