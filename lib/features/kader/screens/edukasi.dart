import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/kader/service/edukasi_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_section.dart';

class KaderEdukasiPage extends StatefulWidget {
  const KaderEdukasiPage({super.key});

  @override
  State<KaderEdukasiPage> createState() => _KaderEdukasiPageState();
}

class _KaderEdukasiPageState extends State<KaderEdukasiPage> {
  int _currentNavIndex = 3; // Tab Edukasi aktif

  final EdukasiService _edukasiService = EdukasiService();
  List<String> _categories = const ['Semua Topik'];
  List<ArticleModel> _articles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEdukasi();
  }

  /// Mengambil data kategori dan artikel edukasi dari API
  Future<void> _loadEdukasi() async {
    setState(() => _isLoading = true);
    final result = await _edukasiService.getEdukasi();
    if (!mounted) return;

    setState(() {
      if (result.success) {
        _categories = result.categories;
        _articles = result.articles;
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF6F7),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Pastel Khas Mockup
          _buildMockupBackground(),

          SafeArea(
            child: Column(
              children: [
                // Kader Header
                KaderHeader(horizontalPadding: horizontalPadding),

                // Konten Scrollable dengan Pull to Refresh
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadEdukasi,
                    color: AppColors.primaryDark,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: horizontalPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),

                            // Title Section
                            _buildTitleSection(),
                            const SizedBox(height: 16),

                            // Button Input Materi (Hanya Button)
                            _buildInputMateriButton(),
                            const SizedBox(height: 20),

                            // State Loading / Konten EdukasiSection
                            if (_isLoading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              )
                            else
                              EdukasiSection(
                                articles: _articles,
                                categories: _categories,
                              ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar.kader(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.kaderDashboard,
              (route) => false,
            );
          } else if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.kaderMonitoring);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.kaderJadwal);
          } else {
            setState(() {
              _currentNavIndex = index;
            });
          }
        },
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KADER POSYANDU',
          style: AppTextStyles.captionSemiBold.copyWith(
            fontSize: 11,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Materi Edukasi',
          style: AppTextStyles.h1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.judulhalaman,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Panduan dan edukasi tumbuh kembang balita',
          style: AppTextStyles.bodyRegular.copyWith(
            fontSize: 13,
            color: const Color(0xFF475569),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  /// Button Input Materi Elegan & Profesional
  Widget _buildInputMateriButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () async {
          final refresh = await Navigator.pushNamed(context, AppRoutes.kaderCreateEdukasi);
          if (refresh == true) {
            _loadEdukasi();
          }
        },
        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
        label: const Text(
          'Input Materi',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: AppColors.primaryDark.withValues(alpha: 0.28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildMockupBackground() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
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
}
