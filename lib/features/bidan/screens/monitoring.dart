import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/bidan/widgets/verifikasi_widgets.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// SCREEN BIDAN MONITORING BALITA (View Only)
// Menggunakan data riil dari database Prevanta
// ─────────────────────────────────────────────
class BidanMonitoringPage extends StatefulWidget {
  const BidanMonitoringPage({super.key});

  @override
  State<BidanMonitoringPage> createState() => _BidanMonitoringPageState();
}

class _BidanMonitoringPageState extends State<BidanMonitoringPage> {
  final BidanService _bidanService = BidanService();
  String _searchQuery = '';
  String _filterStatus = 'Semua';

  final List<({String label, String key, Color color})> _statusTabs = [
    (label: 'Semua Status', key: 'semua', color: AppColors.primaryDark),
    (label: 'Normal', key: 'normal', color: AppColors.green),
    (label: 'Pendek', key: 'warning', color: AppColors.amber),
    (label: 'Sangat Pendek', key: 'danger', color: AppColors.red),
  ];

  @override
  void initState() {
    super.initState();
    _bidanService.syncWithBackend().then((_) {
      if (mounted) setState(() {});
    });
  }

  List<BalitaMonitoringItem> get _items => _bidanService.getMonitoringItems();

  List<BalitaMonitoringItem> get _filtered {
    return _items.where((item) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          item.nama.toLowerCase().contains(q) ||
          item.nik.contains(q) ||
          item.ibu.toLowerCase().contains(q);
      final matchStatus =
          _filterStatus == 'Semua' || item.statusKey == _filterStatus;
      return matchSearch && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final totalBalita = _items.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Bidan Header ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.card,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 18, color: AppColors.textDark),
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.pushReplacementNamed(
                                context, AppRoutes.bidanDashboard);
                          }
                        },
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Monitoring Balita',
                        style: AppTextStyles.h3.copyWith(
                            fontSize: 16, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.medical_services_outlined,
                            size: 14, color: AppColors.primaryDark),
                        const SizedBox(width: 5),
                        Text(
                          'Mode Bidan',
                          style: AppTextStyles.captionSemiBold.copyWith(
                              fontSize: 11, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Page Title Banner ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.primaryDark,
                            AppColors.primaryDarkDeep
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark.withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.monitor_heart_outlined,
                                color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Monitoring Balita',
                                  style: AppTextStyles.h2.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Data riil stunting & verifikasi antropometri posyandu',
                                  style: AppTextStyles.bodyRegular.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ── Search ──
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: AppTextStyles.bodyRegular.copyWith(
                            fontSize: 13, color: AppColors.textDark),
                        decoration: InputDecoration(
                          hintText: 'Cari nama balita, NIK, atau orang tua...',
                          hintStyle: AppTextStyles.bodyRegular.copyWith(
                              fontSize: 13, color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded,
                              size: 18, color: AppColors.textMuted),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ── Tab Filter Status ──
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _statusTabs.map((tab) {
                          final isSelected = _filterStatus == tab.key ||
                              (_filterStatus == 'Semua' && tab.key == 'semua');
                          return GestureDetector(
                            onTap: () => setState(() => _filterStatus =
                                tab.key == 'semua' ? 'Semua' : tab.key),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSelected ? tab.color : AppColors.card,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: isSelected
                                        ? tab.color
                                        : AppColors.border),
                              ),
                              child: Text(
                                tab.label,
                                style: AppTextStyles.captionSemiBold.copyWith(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textBody,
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
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.list_alt_rounded,
                                  color: AppColors.primaryDark, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Hasil Pengukuran Antropometri',
                              style: AppTextStyles.h3.copyWith(
                                  fontSize: 13, color: AppColors.textDark),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${filtered.length} Balita',
                            style: AppTextStyles.captionSemiBold.copyWith(
                                fontSize: 11, color: AppColors.primaryDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Daftar Card (showActions: false = bidan view only) ──
                    if (filtered.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(Icons.search_off_rounded,
                                  size: 40, color: AppColors.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'Tidak ada data balita ditemukan',
                                style: AppTextStyles.bodyRegular.copyWith(
                                    color: AppColors.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filtered.map(
                        (item) => BalitaMonitoringCard(
                          item: item,
                          showActions: false, // bidan: view only
                          onLihatKms: () {},
                        ),
                      ),

                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Menampilkan ${filtered.length} dari $totalBalita Balita Terdaftar',
                        style: AppTextStyles.captionRegular.copyWith(
                            fontSize: 12, color: AppColors.textMuted),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PrevantaBottomNav(
        currentIndex: 1,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanDashboard);
          } else if (i == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanVerifikasi);
          }
        },
      ),
    );
  }
}
