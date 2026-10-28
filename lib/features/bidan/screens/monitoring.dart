import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// DATA DUMMY (Bidan - view only)
// ─────────────────────────────────────────────
final List<BalitaMonitoringItem> _bidanDummyData = [
  const BalitaMonitoringItem(
    id: '1',
    nama: 'Muhammad Arka Pratama',
    nik: '3204281904240003',
    usia: '18 Bulan',
    tanggalLahir: '24 Apr 2024',
    ibu: 'Ny. Siti Rahayu · RW 03',
    tanggalUkur: '24 Okt 2025',
    pbTb: 77.8,
    bb: 8.45,
    lila: 12.8,
    statusKey: 'danger',
    highlightLabel: 'Sangat Pendek (-3.12 SD)',
    referralLabel: 'Rujukan Puskesmas & PMT',
    initial: 'M',
    avatarColor: AppColors.red,
    jenisKelamin: 'L',
  ),
  const BalitaMonitoringItem(
    id: '2',
    nama: 'Kenzo Pratama Wijaya',
    nik: '3204281201250001',
    usia: '9 Bulan',
    tanggalLahir: '12 Jan 2025',
    ibu: 'Ny. Kartika Dewi · RT02/RW03',
    tanggalUkur: '24 Okt 2025',
    pbTb: 77.8,
    bb: 8.45,
    lila: 12.8,
    statusKey: 'warning',
    highlightLabel: 'Pendek (-2.20 SD)',
    referralLabel: 'Perlu Pemantauan',
    initial: 'K',
    avatarColor: AppColors.amber,
    jenisKelamin: 'L',
  ),
  const BalitaMonitoringItem(
    id: '3',
    nama: 'Naura Khadijah',
    nik: '3204285507240004',
    usia: '15 Bulan',
    tanggalLahir: '10 Jul 2024',
    ibu: 'Ny. Siti Aminah',
    tanggalUkur: '24 Okt 2025',
    pbTb: 78.2,
    bb: 9.8,
    lila: 14.2,
    statusKey: 'normal',
    highlightLabel: 'Normal (-0.85 SD)',
    initial: 'N',
    avatarColor: AppColors.green,
    jenisKelamin: 'P',
  ),
];

// ─────────────────────────────────────────────
// SCREEN BIDAN MONITORING BALITA (View Only)
// ─────────────────────────────────────────────
class BidanMonitoringPage extends StatefulWidget {
  const BidanMonitoringPage({super.key});

  @override
  State<BidanMonitoringPage> createState() => _BidanMonitoringPageState();
}

class _BidanMonitoringPageState extends State<BidanMonitoringPage> {
  String _searchQuery = '';
  String _filterStatus = 'Semua';

  final List<({String label, String key, Color color})> _statusTabs = [
    (label: 'Semua Status', key: 'semua', color: AppColors.primaryDark),
    (label: 'Normal', key: 'normal', color: AppColors.green),
    (label: 'Pendek', key: 'warning', color: AppColors.amber),
    (label: 'Sangat Pendek', key: 'danger', color: AppColors.red),
  ];

  List<BalitaMonitoringItem> get _filtered {
    return _bidanDummyData.where((item) {
      final matchSearch = item.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.nik.contains(_searchQuery);
      final matchStatus = _filterStatus == 'Semua' || item.statusKey == _filterStatus;
      return matchSearch && matchStatus;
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
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textDark),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Monitoring Balita',
                        style: AppTextStyles.h3.copyWith(fontSize: 16, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.medical_services_outlined, size: 14, color: AppColors.primaryDark),
                        const SizedBox(width: 5),
                        Text(
                          'Mode Bidan',
                          style: AppTextStyles.captionSemiBold.copyWith(fontSize: 11, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Page Title Banner ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryDark, AppColors.primaryDarkDeep],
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
                            child: const Icon(Icons.monitor_heart_outlined, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Monitoring Balita',
                                  style: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Pantau data gizi & verifikasi rujukan kader',
                                  style: AppTextStyles.bodyRegular.copyWith(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          // Unduh Rekap
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.download_outlined, color: Colors.white, size: 14),
                                const SizedBox(width: 5),
                                Text('Rekap', style: AppTextStyles.captionSemiBold.copyWith(color: Colors.white, fontSize: 11)),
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
                        style: AppTextStyles.bodyRegular.copyWith(fontSize: 13, color: AppColors.textDark),
                        decoration: InputDecoration(
                          hintText: 'Cari nama balita atau NIK...',
                          hintStyle: AppTextStyles.bodyRegular.copyWith(fontSize: 13, color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 11),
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
                            onTap: () => setState(() => _filterStatus = tab.key == 'semua' ? 'Semua' : tab.key),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSelected ? tab.color : AppColors.card,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: isSelected ? tab.color : AppColors.border),
                              ),
                              child: Text(
                                tab.label,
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
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.list_alt_rounded, color: AppColors.primaryDark, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daftar Hasil Pengukuran Antropometri',
                              style: AppTextStyles.h3.copyWith(fontSize: 13, color: AppColors.textDark),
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
                            style: AppTextStyles.captionSemiBold.copyWith(fontSize: 11, color: AppColors.primaryDark),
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
                              const Icon(Icons.search_off_rounded, size: 40, color: AppColors.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'Tidak ada data ditemukan',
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
                          showActions: false, // bidan: view only
                          onLihatKms: () {},
                        ),
                      ),

                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Menampilkan 1–${filtered.length} dari ${_bidanDummyData.length} Balita',
                        style: AppTextStyles.captionRegular.copyWith(fontSize: 12, color: AppColors.textMuted),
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
    );
  }
}

