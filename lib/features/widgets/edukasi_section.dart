import 'package:flutter/material.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_card.dart';

/// Section edukasi yang dipakai bersama oleh Orang Tua & Kader.
/// Menampilkan:
/// - Featured banner topik unggulan
/// - Filter kategori (horizontal scroll)
/// - Header artikel
/// - Grid artikel responsif
class EdukasiSection extends StatefulWidget {
  final List<ArticleModel> articles;
  final List<String> categories;

  /// Widget tambahan yang akan disisipkan di atas section ini.
  /// Kader menggunakannya untuk menampilkan tombol "Tambah Materi".
  final Widget? headerExtra;

  const EdukasiSection({
    super.key,
    required this.articles,
    required this.categories,
    this.headerExtra,
  });

  @override
  State<EdukasiSection> createState() => _EdukasiSectionState();
}

class _EdukasiSectionState extends State<EdukasiSection> {
  int _selectedCategoryIndex = 0;

  List<ArticleModel> get _filteredArticles {
    if (_selectedCategoryIndex == 0) return widget.articles;
    final selected = widget.categories[_selectedCategoryIndex];
    return widget.articles
        .where((a) => a.tag == selected)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Slot tambahan untuk kader (mis. tombol Tambah Materi)
        if (widget.headerExtra != null) ...[
          widget.headerExtra!,
          const SizedBox(height: 16),
        ],

        // Featured Banner
        // _buildFeaturedBanner(),
        // const SizedBox(height: 16),

        // Filter Kategori
        _buildCategoryListView(),
        const SizedBox(height: 24),

        // Header Artikel
        _buildArticleHeader(),
        const SizedBox(height: 14),

        // Grid Artikel Responsif
        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 2;
            if (constraints.maxWidth >= 900) {
              crossAxisCount = 4;
            } else if (constraints.maxWidth >= 600) {
              crossAxisCount = 3;
            }

            double childAspectRatio = constraints.maxWidth < 360 ? 0.58 : 0.64;
            if (crossAxisCount > 2) childAspectRatio = 0.75;

            final articles = _filteredArticles;

            if (articles.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.article_outlined,
                        size: 48,
                        color: Color(0xFFCBD5E1),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Belum ada artikel untuk kategori ini.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: articles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                return EdukasiCard(article: articles[index]);
              },
            );
          },
        ),
      ],
    );
  }

  // Widget _buildFeaturedBanner() {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFFFF1F2),
  //       borderRadius: BorderRadius.circular(14),
  //       border: Border.all(
  //         color: const Color(0xFFFFE4E6),
  //         width: 1,
  //       ),
  //     ),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Expanded(
  //           child: Row(
  //             children: [
  //               Container(
  //                 width: 10,
  //                 height: 10,
  //                 decoration: const BoxDecoration(
  //                   color: Color(0xFFE11D48),
  //                   shape: BoxShape.circle,
  //                 ),
  //               ),
  //               const SizedBox(width: 8),
  //               const Flexible(
  //                 child: Text(
  //                   'Topik Unggulan Minggu Ini:',
  //                   style: TextStyle(
  //                     fontSize: 13,
  //                     fontWeight: FontWeight.bold,
  //                     color: Color(0xFF1E293B),
  //                   ),
  //                   overflow: TextOverflow.ellipsis,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         const SizedBox(width: 8),
  //         Container(
  //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(20),
  //             border: Border.all(
  //               color: const Color(0xFFFECDD3),
  //               width: 1,
  //             ),
  //           ),
  //           child: const Text(
  //             'Intervensi Gizi Aktif',
  //             style: TextStyle(
  //               color: Color(0xFFE11D48),
  //               fontSize: 11,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildCategoryListView() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: widget.categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategoryIndex = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFBE3455)
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFBE3455)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFE11D48)
                              .withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                widget.categories[index],
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : const Color(0xFF475569),
                  fontSize: 12.5,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticleHeader() {
    final count = _filteredArticles.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(
              Icons.menu_book_rounded,
              color: Color(0xFFE11D48),
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Artikel & Panduan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        Text(
          '$count Artikel',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
