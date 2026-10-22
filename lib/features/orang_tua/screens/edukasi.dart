import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_section.dart';

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  int _currentNavIndex = 2;

  // Daftar Kategori Filter
  static const List<String> _categories = [
    'Semua Topik',
    'Gizi & MP-ASI',
    'Imunisasi & Vaksin',
    'Stimulasi Balita',
    'Sanitasi & Higienitas',
    'Pola Istirahat',
  ];

  // Daftar Artikel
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
      title: 'Pentingnya Gizi Seimbang & Protein...',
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
            // Area Utama Scrollable
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // Header Top Bar
                      _buildHeader(),
                      const SizedBox(height: 20),

                      // Title & Subtitle Section
                      _buildTitleSection(),
                      const SizedBox(height: 16),

                      // Shared EdukasiSection (artikel + filter)
                      EdukasiSection(
                        articles: _articles,
                        categories: _categories,
                      ),

                      const SizedBox(height: 28),

                      // Tombol Mode Kader
                      _buildKaderButton(),
                      const SizedBox(height: 16),

                      // Tombol Keluar Akun
                      _buildLogoutButton(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Navigation Bar
            AppBottomNavBar.orangTua(
              currentIndex: _currentNavIndex,
              onTap: (index) {
                setState(() => _currentNavIndex = index);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo Brand
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD84364),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Prevanta',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9E1C3F),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),

            // Profile Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFF881337),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Badge Pill Posyandu
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF991B1B),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Posyandu Jambu 77 - Desa Rowo Indah',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Edukasi Tumbuh Kembang',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE4E6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Panduan Bunda',
            style: TextStyle(
              color: Color(0xFFE11D48),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Informasi terverifikasi seputar kesehatan, pemenuhan nutrisi, dan pemantauan balita cerdas bebas stunting.',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildKaderButton() {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.kaderEdukasi);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFD1FAE5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFA7F3D0),
            width: 1,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.smartphone_rounded,
                  color: Color(0xFF047857),
                  size: 20,
                ),
                SizedBox(width: 10),
                Text(
                  'Mode Petugas / Kader Posyandu',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF047857),
                  ),
                ),
              ],
            ),
            Icon(
              Icons.swap_horiz_rounded,
              color: Color(0xFF047857),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Center(
      child: InkWell(
        onTap: () {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (route) => false,
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.logout_rounded,
                size: 16,
                color: Color(0xFF64748B),
              ),
              SizedBox(width: 6),
              Text(
                'Keluar Akun',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
