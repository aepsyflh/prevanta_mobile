import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/file_download_helper.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/age_group_status_card.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/kader/widgets/posyandu_triage_dashboard_card.dart';
import 'package:prevanta_mobile/features/kader/widgets/stunting_trend_chart.dart';
import 'package:prevanta_mobile/shared/models/dashboard_model.dart';
import 'package:prevanta_mobile/shared/service/dashboard_service.dart';

class SharedDashboardScreen extends StatefulWidget {
  final String? role;
  final bool isNestedInMainNav;

  const SharedDashboardScreen({super.key, this.role, this.isNestedInMainNav = false});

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

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isCompact = screenWidth < 380;
    final double horizontalPadding = isCompact ? 12.0 : 16.0;

    final effectiveRole = (widget.role ?? AuthService.currentUser?.role ?? 'kader').toLowerCase();

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAFAF9),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Khas Mockup
          const MockupBackground(),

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
                      padding: const EdgeInsets.only(bottom: 108),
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
                            title: 'Ringkasan Layanan & Epidemiologi',
                            padding: horizontalPadding,
                          ),
                          const SizedBox(height: 12),

                          // 1. Hero Card: Capaian Layanan Posyandu
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                            child: PosyanduCoverageHeroCard(
                              totalBalita: _dashboardData?.totalBalita ?? 0,
                              hadirDitimbang: _dashboardData?.hadirDitimbang ?? 0,
                              prevalensi: _dashboardData?.prevalensi ?? 0.0,
                              stuntingCount: _dashboardData?.stuntingCount ?? 0,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // 2. Panel Triase Status Gizi Balita (WHO)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                            child: EpidemiologyTriagePanel(
                              giziNormal: _dashboardData?.giziNormal ?? 0,
                              pendek: _dashboardData?.pendek ?? 0,
                              sangatPendek: _dashboardData?.sangatPendek ?? 0,
                              totalTertimbang: _dashboardData?.hadirDitimbang ?? 0,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Analisis Longitudinal (Tren Prevalensi Stunting & Chart)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                            child: StuntingTrendChart(
                              labels: _dashboardData?.trenLabels,
                              values: _dashboardData?.trenValues,
                              latestPrevalence: _dashboardData?.prevalensi,
                              onExport: () {
                                final exportUrl = effectiveRole == 'bidan'
                                    ? ApiConfig.bidanDashboardExportExcel
                                    : ApiConfig.kaderDashboardExportExcel;
                                FileDownloadHelper.downloadFile(
                                  context: context,
                                  url: exportUrl,
                                  defaultFileName: 'tren_prevalensi_stunting.xlsx',
                                  loadingMessage: 'Mengekspor data prevalensi...',
                                  successMessage: 'Data tren prevalensi stunting berhasil diekspor!',
                                );
                              },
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
      bottomNavigationBar: widget.isNestedInMainNav
          ? null
          : (effectiveRole == 'bidan'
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
                )),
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
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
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
                style: GoogleFonts.inter(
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
            'Versi 1.0.0 • Kementerian Kesehatan RI & Puskesmas Pembantu Rowo Indah',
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
