import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/bidan/widgets/bidan_bottom_nav.dart';
import 'package:prevanta_mobile/features/kader/service/monitoring_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// SCREEN BIDAN MONITORING BALITA (DINAMIS)
// Tampilan persis sama dengan Monitoring Kader
// ─────────────────────────────────────────────
class BidanMonitoringPage extends StatefulWidget {
  const BidanMonitoringPage({super.key});

  @override
  State<BidanMonitoringPage> createState() => _BidanMonitoringPageState();
}

class _BidanMonitoringPageState extends State<BidanMonitoringPage> {
  final int _selectedNavIndex = 1;
  String _searchQuery = '';
  String _filterGender = 'Semua';
  String _filterStatus = 'Semua';

  final MonitoringService _monitoringService = MonitoringService();
  List<BalitaMonitoringItem> _balitaList = [];
  MonitoringSummary _summary = const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0);
  bool _isLoading = true;

  final List<String> _genderOptions = ['Semua', 'Laki-laki', 'Perempuan'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final result = await _monitoringService.getMonitoringBalita(role: 'bidan');
    if (!mounted) return;

    setState(() {
      _balitaList = result.balita;
      _summary = result.summary;
      _isLoading = false;
    });
  }

  List<({String label, String key, Color color, int count})> get _statusTabs => [
        (label: 'Semua Status', key: 'semua', color: AppColors.primaryDark, count: _summary.total),
        (label: 'Normal', key: 'normal', color: AppColors.green, count: _summary.normal),
        (label: 'Pendek', key: 'warning', color: AppColors.amber, count: _summary.pendek),
        (label: 'Sangat Pendek', key: 'danger', color: AppColors.red, count: _summary.sangatPendek),
      ];

  List<BalitaMonitoringItem> get _filtered {
    return _balitaList.where((item) {
      final query = _searchQuery.toLowerCase().trim();
      final matchSearch = query.isEmpty ||
          item.nama.toLowerCase().contains(query) ||
          item.nik.contains(query);

      final matchGender = _filterGender == 'Semua' ||
          item.jenisKelamin.toUpperCase() == (_filterGender == 'Laki-laki' ? 'L' : 'P');

      final matchStatus = _filterStatus == 'Semua' || item.statusKey == _filterStatus;

      return matchSearch && matchGender && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const KaderHeader(horizontalPadding: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadData,
                color: AppColors.primaryDark,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _buildTitleSection(),
                      const SizedBox(height: 16),

                      // ── Search + Filter Gender ──
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: TextField(
                                onChanged: (v) => setState(() => _searchQuery = v),
                                style: AppTextStyles.bodyRegular.copyWith(fontSize: 13, color: AppColors.textDark),
                                decoration: InputDecoration(
                                  hintText: 'Cari nama / NIK balita...',
                                  hintStyle: AppTextStyles.bodyRegular.copyWith(fontSize: 13, color: AppColors.textMuted),
                                  prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _filterGender,
                                style: AppTextStyles.bodyRegular.copyWith(fontSize: 12, color: AppColors.textDark),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textBody),
                                items: _genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                onChanged: (v) => setState(() => _filterGender = v!),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // ── Tab Filter Status (Horizontal Scroll) ──
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: _statusTabs.map((tab) {
                            final isSelected = _filterStatus == tab.key ||
                                (_filterStatus == 'Semua' && tab.key == 'semua');
                            return GestureDetector(
                              onTap: () => setState(() => _filterStatus = tab.key == 'semua' ? 'Semua' : tab.key),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isSelected ? tab.color : AppColors.card,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? tab.color : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  '${tab.label} (${tab.count})',
                                  style: AppTextStyles.captionSemiBold.copyWith(
                                    fontSize: 12,
                                    color: isSelected ? Colors.white : AppColors.textBody,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Header Daftar ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Daftar Balita',
                                style: AppTextStyles.h3.copyWith(fontSize: 16, color: AppColors.textDark),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${filtered.length} Balita',
                              style: AppTextStyles.captionSemiBold.copyWith(
                                fontSize: 11,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Daftar Card / Loading ──
                      if (_isLoading)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: const Center(
                            child: CircularProgressIndicator(color: AppColors.primaryDark),
                          ),
                        )
                      else if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.search_off_rounded, size: 40, color: AppColors.textMuted),
                                const SizedBox(height: 8),
                                Text(
                                  'Tidak ada data balita ditemukan',
                                  style: AppTextStyles.bodyRegular.copyWith(color: AppColors.textMuted, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...filtered.map(
                          (item) => BalitaMonitoringCard(
                            item: item,
                            showActions: true,
                            onLihatKms: () => Navigator.pushNamed(
                              context,
                              AppRoutes.kaderProfilBalita,
                              arguments: int.tryParse(item.id) ??
                                  int.tryParse(item.id.replaceAll(RegExp(r'[^0-9]'), '')),
                            ),
                            onEdit: () {
                              // Navigasi Edit
                            },
                          ),
                        ),

                      const SizedBox(height: 8),
                      // ── Pagination / Count Info ──
                      if (!_isLoading)
                        Center(
                          child: Text(
                            'Menampilkan ${filtered.length} dari ${_balitaList.length} Balita terdaftar',
                            style: AppTextStyles.captionRegular.copyWith(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: PrevantaBottomNav(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanDashboard);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanVerifikasi);
          }
        },
      ),
    );
  }

  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BIDAN PUSKESMAS',
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF9E385D),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Monitoring Balita',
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
                'Kelola dan pantau data balita',
                style: AppTextStyles.bodyRegular.copyWith(
                  fontSize: 13,
                  color: const Color(0xFF6B5864),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mengunduh rekap monitoring...'),
                  duration: Duration(milliseconds: 1000),
                ),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFE5D5DB),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.download_rounded,
                    color: Color(0xFF9E1F4D),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Rekap',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9E1F4D),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
