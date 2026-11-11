import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';

import '../models/balita_verifikasi.dart';
import '../widgets/pemeriksaan_sheet.dart';
import '../widgets/verifikasi_widgets.dart';

class VerifikasiScreen extends StatefulWidget {
  const VerifikasiScreen({super.key});

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen> {
  static const int _perPage = 4;
  final BidanService _bidanService = BidanService();

  final TextEditingController _searchCtrl = TextEditingController();
  JenisKelamin? _gender;
  String _filterStatus = 'semua';
  int _page = 1;
  String? _expandedId; // hanya 1 kartu terbuka dalam satu waktu (accordion)

  final List<({String label, String key, Color color})> _statusTabs = [
    (label: 'Semua Status', key: 'semua', color: AppColors.primaryDark),
    (label: 'Normal', key: 'normal', color: AppColors.green),
    (label: 'Pendek', key: 'pendek', color: AppColors.amber),
    (label: 'Sangat Pendek', key: 'sangat_pendek', color: AppColors.red),
  ];

  @override
  void initState() {
    super.initState();
    _bidanService.syncWithBackend().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------- DATA ----------
  // Data balita yang sudah diverifikasi dihapus dari tampilan verifikasi
  List<BalitaVerifikasi> get _all =>
      _bidanService.allBalita.where((b) => !b.sudahSah).toList();

  List<BalitaVerifikasi> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _all.where((b) {
      final matchQ = q.isEmpty ||
          b.nama.toLowerCase().contains(q) ||
          b.namaIbu.toLowerCase().contains(q) ||
          b.nik.contains(q);
      final matchG = _gender == null || b.jenisKelamin == _gender;

      bool matchS = true;
      if (_filterStatus == 'normal') {
        matchS = b.status == StatusGizi.normal;
      } else if (_filterStatus == 'pendek') {
        matchS = b.status == StatusGizi.pendek;
      } else if (_filterStatus == 'sangat_pendek') {
        matchS = b.status == StatusGizi.sangatPendek;
      }

      return matchQ && matchG && matchS;
    }).toList();
  }

  Future<void> _onPeriksa(BalitaVerifikasi b) async {
    final hasil = await showPemeriksaanSheet(context, b);
    if (hasil == null || !mounted) return;

    await _bidanService.verifikasiBalita(
      balitaId: b.id,
      status: hasil.status,
      catatan: hasil.catatan,
      tindakLanjut: hasil.tindakLanjut,
    );

    if (mounted) {
      setState(() {
        _expandedId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data ${b.nama} berhasil diverifikasi & dipindahkan'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final totalPages = math.max(1, (filtered.length / _perPage).ceil());
    final int page = math.min(math.max(_page, 1), totalPages);
    final pageItems =
        filtered.skip((page - 1) * _perPage).take(_perPage).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Bidan Top Bar (sesuai gambar) ──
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
                        'Verifikasi Balita',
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

            // ── Body Scrollable ──
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Hero Banner (Pink berry sesuai gambar) ──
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
                                  'Verifikasi Balita',
                                  style: AppTextStyles.h2.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Tinjau rekaman penimbangan & validasi gizi balita',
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

                    // ── Search Field (sesuai gambar) ──
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _page = 1),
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

                    // ── Tab Filter Status Pills (sesuai gambar) ──
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _statusTabs.map((tab) {
                          final isSelected = _filterStatus == tab.key;
                          return GestureDetector(
                            onTap: () => setState(() {
                              _filterStatus = tab.key;
                              _page = 1;
                            }),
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

                    // ── Header Section (Icon List Pink + 6 Balita pill) ──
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

                    // ── Daftar Kartu Balita (Hanya yang belum diverifikasi) ──
                    if (filtered.isEmpty)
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
                              const Icon(Icons.verified_rounded,
                                  size: 40, color: AppColors.green),
                              const SizedBox(height: 8),
                              Text(
                                'Semua data balita sudah diverifikasi',
                                style: AppTextStyles.h3.copyWith(
                                    color: AppColors.textDark, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tidak ada antrean verifikasi saat ini.',
                                style: AppTextStyles.bodyRegular.copyWith(
                                    color: AppColors.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (final b in pageItems)
                            BalitaVerifikasiCard(
                              key: ValueKey(b.id),
                              balita: b,
                              isExpanded: _expandedId == b.id,
                              onToggle: () => setState(() {
                                _expandedId =
                                    _expandedId == b.id ? null : b.id;
                              }),
                              onPeriksa: () => _onPeriksa(b),
                            ),
                        ],
                      ),
                    const SizedBox(height: 10),

                    // ── Pagination Bar ──
                    if (filtered.isNotEmpty)
                      Center(
                        child: PaginationBar(
                          currentPage: page,
                          totalPages: totalPages,
                          totalItems: filtered.length,
                          perPage: _perPage,
                          onPageChanged: (p) => setState(() {
                            _page = p;
                            _expandedId = null;
                          }),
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
        currentIndex: 2,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanDashboard);
          } else if (i == 1) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanMonitoring);
          }
        },
      ),
    );
  }
}
