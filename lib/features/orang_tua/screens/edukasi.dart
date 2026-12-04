import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/service/edukasi_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/anakku_widgets.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/bottom_nav_orangTua.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_section.dart';

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  final EdukasiService _edukasiService = EdukasiService();
  List<String> _categories = const ['Semua Topik'];
  List<ArticleModel> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEdukasi();
  }

  Future<void> _loadEdukasi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final result = await _edukasiService.getEdukasi(role: 'orang_tua');
    if (!mounted) return;

    setState(() {
      if (result.success) {
        _categories = result.categories;
        _articles = result.articles;
        _errorMessage = null;
      } else {
        _errorMessage = result.message.isNotEmpty
            ? result.message
            : 'Gagal memuat materi edukasi.';
      }
      _isLoading = false;
    });
  }

  void _onNavTap(int index) {
  if (index == 2) return; // sudah di Edukasi
  final routes = [
    AppRoutes.ortuAnakku,
    AppRoutes.ortuRiwayat,
    AppRoutes.ortuEdukasi,
    AppRoutes.ortuProfil,
  ];
  Navigator.pushReplacementNamed(context, routes[index]);
}

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            top: true,
            bottom: false,
            child: Column(
              children: [
                PrevantaAppBar(
                  namaPosyandu: 'Posyandu Terpadu Prevanta',
                  horizontalPadding: horizontalPadding,
                  onNotifikasiTap: () {
                    Navigator.pushNamed(context, AppRoutes.ortuNotifikasi);
                  },
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadEdukasi,
                    color: AppColors.primaryDark,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),

                            // Title & Subtitle Section
                            _buildTitleSection(),
                            const SizedBox(height: 16),

                            // Shared EdukasiSection (artikel + filter)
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
                            else if (_errorMessage != null && _articles.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 28,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.slate200),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.cloud_off_rounded,
                                      size: 40,
                                      color: AppColors.slate400,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodyRegular.copyWith(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: _loadEdukasi,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryDark,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              )
                            else
                              EdukasiSection(
                                articles: _articles,
                                categories: _categories,
                              ),
                            const SizedBox(height: 108),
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
      bottomNavigationBar: BottomNav(
        currentIndex: 2,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Edukasi Tumbuh Kembang',
          style: AppTextStyles.pageTitle,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.softRoseTint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.softRoseBorder),
          ),
          child: Text(
            'Panduan Bunda',
            style: AppTextStyles.badge.copyWith(
              color: AppColors.primaryDarkDeep,
              fontSize: 11.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Informasi terverifikasi seputar kesehatan, pemenuhan nutrisi, dan pemantauan balita cerdas bebas stunting.',
          style: AppTextStyles.pageSubtitle,
        ),
      ],
    );
  }
}
