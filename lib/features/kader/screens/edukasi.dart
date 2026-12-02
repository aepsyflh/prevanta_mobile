import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/kader/service/edukasi_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_section.dart';

class KaderEdukasiPage extends StatefulWidget {
  final bool isNestedInMainNav;

  const KaderEdukasiPage({super.key, this.isNestedInMainNav = false});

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

  Future<void> _handleDeleteArticle(ArticleModel article) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Menghapus materi edukasi...'),
        duration: Duration(seconds: 1),
      ),
    );

    final res = await _edukasiService.deleteEdukasi(article.id);
    if (!mounted) return;

    if (res.success) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1E7E34),
          content: Text(res.message),
        ),
      );
      _loadEdukasi();
    } else {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(res.message),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAFAF9),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Pastel Khas Mockup
          const MockupBackground(),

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
                            const SizedBox(height: 8),

                            // Title Section
                            _buildTitleSection(),
                            const SizedBox(height: 16),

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
                                onDeleteArticle: _handleDeleteArticle,
                              ),

                            const SizedBox(height: 96),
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
      floatingActionButton: _buildInputMateriButton(),
      bottomNavigationBar: widget.isNestedInMainNav
          ? null
          : AppBottomNavBar.kader(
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
          'Materi Edukasi',
          style: AppTextStyles.pageTitle,
        ),
        const SizedBox(height: 3),
        Text(
          'Panduan dan edukasi tumbuh kembang balita',
          style: AppTextStyles.pageSubtitle,
        ),
      ],
    );
  }

  /// Floating Action Button Input Materi (konsisten dengan Monitoring & Jadwal)
  Widget _buildInputMateriButton() {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isNestedInMainNav ? 86 : 0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primaryStrong],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.38),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              final refresh =
                  await Navigator.pushNamed(context, AppRoutes.kaderCreateEdukasi);
              if (refresh == true) {
                _loadEdukasi();
              }
            },
            borderRadius: BorderRadius.circular(24),
            splashColor: Colors.white.withValues(alpha: 0.25),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+ Input Materi',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  
}
