import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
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

  static const List<String> _categories = [
    'Semua Topik',
    'Gizi & MP-ASI',
    'Imunisasi & Vaksin',
    'Stimulasi Balita',
    'Sanitasi & Higienitas',
    'Pola Istirahat',
  ];

  static const List<ArticleModel> _articles = [
    ArticleModel(
      id: '1',
      tag: 'Imunisasi & Vaksin',
      tagColor: Color(0xFFE11D48),
      title: 'Pentingnya Imunisasi untuk Anak',
      description: 'Melindungi anak dari penyakit infeksi berbahaya dan...',
      readTime: '2 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=500',
    ),
    ArticleModel(
      id: '2',
      tag: 'Gizi & MP-ASI',
      tagColor: Color(0xFFD97706),
      title: 'Pentingnya Gizi Seimbang & Protein untuk Balita',
      description: 'Asupan makanan bernutrisi tinggi mendukung laju...',
      readTime: '4 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500',
    ),
    ArticleModel(
      id: '3',
      tag: 'Stimulasi Balita',
      tagColor: Color(0xFF0D9488),
      title: 'Stimulasi Tumbuh Kembang Sesuai Usia',
      description: 'Mengasah perkembangan motorik halus, kemampuan...',
      readTime: '3 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1502086223501-7ea6ecd79368?w=500',
    ),
    ArticleModel(
      id: '4',
      tag: 'Pola Istirahat',
      tagColor: Color(0xFF6366F1),
      title: 'Pentingnya Tidur yang Cukup bagi Balita',
      description: 'Memicu hormon pertumbuhan (HGH) untuk regenerasi dan...',
      readTime: '3 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=500',
    ),
    ArticleModel(
      id: '5',
      tag: 'Sanitasi & Higienitas',
      tagColor: Color(0xFF059669),
      title: 'Menjaga Kebersihan untuk Cegah Diare',
      description: 'Praktik cuci tangan & higienitas peralatan efektif...',
      readTime: '2 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=500',
    ),
    ArticleModel(
      id: '6',
      tag: 'Gizi & MP-ASI',
      tagColor: Color(0xFFEA580C),
      title: 'Mengatasi Gerakan Tutup Mulut (GTM)',
      description: 'Kenali sinyal lapar dan ciptakan suasana makan...',
      readTime: '3 mnt',
      imageUrl:
          'https://images.unsplash.com/photo-1596464716127-f2a82984de30?w=500',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F9),
      body: SafeArea(
        child: Column(
          children: [
            // Kader Header
            KaderHeader(horizontalPadding: horizontalPadding),

            // Konten Scrollable
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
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

                      // Shared EdukasiSection
                      const EdukasiSection(
                        articles: _articles,
                        categories: _categories,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF9E385D),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Materi Edukasi',
          style: AppTextStyles.h1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.judulhalaman,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Panduan dan edukasi tumbuh kembang balita',
          style: AppTextStyles.bodyRegular.copyWith(
            fontSize: 13,
            color: const Color(0xFF6B5864),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  /// Button Input Materi Elegan & Profesional (Tanpa form input)
  Widget _buildInputMateriButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
        label: const Text(
          'Input Materi',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDarkDeep,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: AppColors.primaryDarkDeep.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
