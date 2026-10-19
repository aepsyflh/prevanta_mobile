import 'package:flutter/material.dart';

/// Data Model untuk Artikel & Panduan
class ArticleModel {
  final String id;
  final String tag;
  final Color tagColor;
  final String title;
  final String description;
  final String readTime;
  final String imageUrl;

  const ArticleModel({
    required this.id,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.description,
    required this.readTime,
    required this.imageUrl,
  });
}

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  int _selectedCategoryIndex = 0;
  int _currentNavIndex = 2; // Default aktif di tab 'Edukasi' (index 2)

  // Daftar Kategori Filter
  final List<String> _categories = const [
    'Semua Topik',
    'Gizi & MP-ASI',
    'Imunisasi & Vaksin',
    'Stimulasi Balita',
    'Sanitasi & Higienitas',
    'Pola Istirahat',
  ];

  // Daftar Artikel
  final List<ArticleModel> _articles = const [
    ArticleModel(
      id: '1',
      tag: 'Imunisasi & Vaksin',
      tagColor: Color(0xFFE11D48),
      title: 'Pentingnya Imunisasi untuk Anak',
      description: 'Melindungi anak dari penyakit infeksi berbahaya dan...',
      readTime: '2 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=500',
    ),
    ArticleModel(
      id: '2',
      tag: 'Gizi Seimbang',
      tagColor: Color(0xFFD97706),
      title: 'Pentingnya Gizi Seimbang & Protein...',
      description: 'Asupan makanan bernutrisi tinggi mendukung laju...',
      readTime: '4 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500',
    ),
    ArticleModel(
      id: '3',
      tag: 'Stimulasi Balita',
      tagColor: Color(0xFF0D9488),
      title: 'Stimulasi Tumbuh Kembang Sesuai Usia',
      description: 'Mengasah perkembangan motorik halus, kemampuan...',
      readTime: '3 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1502086223501-7ea6ecd79368?w=500',
    ),
    ArticleModel(
      id: '4',
      tag: 'Pola Istirahat',
      tagColor: Color(0xFF6366F1),
      title: 'Pentingnya Tidur yang Cukup bagi Balita',
      description: 'Memicu hormon pertumbuhan (HGH) untuk regenerasi dan...',
      readTime: '3 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=500',
    ),
    ArticleModel(
      id: '5',
      tag: 'Sanitasi & Higienitas',
      tagColor: Color(0xFF059669),
      title: 'Menjaga Kebersihan untuk Cegah Diare',
      description: 'Praktik cuci tangan & higienitas peralatan efektif...',
      readTime: '2 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=500',
    ),
    ArticleModel(
      id: '6',
      tag: 'Tips Makan (GTM)',
      tagColor: Color(0xFFEA580C),
      title: 'Mengatasi Gerakan Tutup Mulut (GTM)',
      description: 'Kenali sinyal lapar dan ciptakan suasana makan...',
      readTime: '3 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1596464716127-f2a82984de30?w=500',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // 1. Menggunakan MediaQuery untuk mengambil lebar layar & inset padding responsif
    final mediaQueryData = MediaQuery.of(context);
    final screenWidth = mediaQueryData.size.width;

    // Menentukan padding horizontal secara responsif dengan MediaQuery
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F9),
      // 2. Menggunakan SafeArea agar tampilan tidak terpotong notch / status bar HP
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            // Area Utama Scrollable
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // Header Top Bar (Logo, Notification, Profile, Posyandu Pill)
                      _buildHeader(),
                      const SizedBox(height: 20),

                      // Title & Subtitle Section
                      _buildTitleSection(),
                      const SizedBox(height: 16),

                      // Featured Banner
                      _buildFeaturedBanner(),
                      const SizedBox(height: 16),

                      // 3. Scrollable Widget 1: ListView Horizontal untuk Filter Kategori
                      _buildCategoryListView(),
                      const SizedBox(height: 24),

                      // Artikel Header
                      _buildArticleHeader(),
                      const SizedBox(height: 14),

                      // 4. Menggunakan LayoutBuilder untuk Responsive Grid Columns
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Menentukan jumlah kolom berdasarkan constraint lebar yang tersedia
                          int crossAxisCount = 2;
                          if (constraints.maxWidth >= 900) {
                            crossAxisCount = 4;
                          } else if (constraints.maxWidth >= 600) {
                            crossAxisCount = 3;
                          } else {
                            crossAxisCount = 2;
                          }

                          // Ratio aspek kartu responsif
                          double childAspectRatio = constraints.maxWidth < 360 ? 0.58 : 0.64;
                          if (crossAxisCount > 2) {
                            childAspectRatio = 0.75;
                          }

                          // 5. Scrollable Widget 2: GridView.builder untuk Kartu Artikel
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _articles.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 16,
                              childAspectRatio: childAspectRatio,
                            ),
                            itemBuilder: (context, index) {
                              return _buildArticleCard(_articles[index]);
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 28),

                      // Tombol Mode Petugas / Kader Posyandu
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

            // Bottom Navigation Bar Custom
            _buildBottomNavigationBar(),
          ],
        ),
      ),
    );
  }

  /// Header Top Bar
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

            // Notifikasi & Profile Icons
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF475569),
                        size: 24,
                      ),
                    ),
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD84364),
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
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

  /// Title Section Widget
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

  /// Banner Topik Unggulan
  Widget _buildFeaturedBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFE4E6),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE11D48),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Topik Unggulan Minggu Ini:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFECDD3),
                width: 1,
              ),
            ),
            child: const Text(
              'Intervensi Gizi Aktif',
              style: TextStyle(
                color: Color(0xFFE11D48),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ListView Scrollable untuk Filter Kategori
  Widget _buildCategoryListView() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE11D48) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFFE11D48) : const Color(0xFFE2E8F0),
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFE11D48).withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Header Section Artikel
  Widget _buildArticleHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            Icon(
              Icons.menu_book_rounded,
              color: Color(0xFFE11D48),
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Artikel & Panduan Bunda',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        const Text(
          '6 Rekomendasi',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Kartu Artikel untuk GridView
  Widget _buildArticleCard(ArticleModel article) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Header dengan Badge Tag Overlay
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      article.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_rounded,
                              color: Color(0xFF94A3B8),
                              size: 28,
                            ),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFE11D48),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: article.tagColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Deskripsi Artikel
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          article.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF64748B),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),

                    // Waktu Baca & Tombol Action Baca
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 11,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              article.readTime,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: const [
                            Text(
                              'Baca',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFFE11D48),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 1),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 11,
                              color: Color(0xFFE11D48),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol Mode Petugas / Kader Posyandu
  Widget _buildKaderButton() {
    return Container(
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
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
          const Icon(
            Icons.swap_horiz_rounded,
            color: Color(0xFF047857),
            size: 20,
          ),
        ],
      ),
    );
  }

  /// Tombol Keluar Akun
  Widget _buildLogoutButton() {
    return Center(
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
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

  /// Bottom Navigation Bar Widget
  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFF1F5F9),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.sentiment_satisfied_alt_rounded, 'Anakku'),
          _buildNavItem(1, Icons.show_chart_rounded, 'Riwayat'),
          _buildNavItem(2, Icons.menu_book_rounded, 'Edukasi'),
          _buildNavItem(3, Icons.person_outline_rounded, 'Profil'),
        ],
      ),
    );
  }

  /// Item Navigasi Bawah
  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentNavIndex == index;
    const activeColor = Color(0xFFE11D48);
    const inactiveColor = Color(0xFF94A3B8);

    return InkWell(
      onTap: () {
        setState(() {
          _currentNavIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? activeColor : inactiveColor,
            size: 22,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
