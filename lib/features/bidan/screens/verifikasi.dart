import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';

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

  int _page = 1;
  String? _expandedId; // hanya 1 kartu terbuka dalam satu waktu (accordion)

  @override
  void initState() {
    super.initState();
    _bidanService.syncWithBackend().then((_) {
      if (mounted) setState(() {});
    });
  }

  // ---------- DATA ----------
  // Data balita yang tampil pada verifikasi HANYA pengukuran yang sudah diukur oleh kader
  // dan BELUM diverifikasi oleh Bidan (pengukuran berbeda dengan balita yang sama tampil sebagai card terpisah),
  // diurutkan berdasarkan tanggal pengukuran terlama (FIFO).
  List<BalitaVerifikasi> get _all {
    final list = _bidanService.allBalita
        .where((b) => b.sudahDiukur && !b.sudahSah)
        .toList();
    list.sort((a, b) => a.tanggalUkurDateTime.compareTo(b.tanggalUkurDateTime));
    return list;
  }

  List<BalitaVerifikasi> get _filtered => _all;

  String _formatTanggalIndonesia(DateTime date) {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final namaHari = hari[date.weekday - 1];
    final namaBulan = bulan[date.month - 1];
    return '$namaHari, ${date.day} $namaBulan ${date.year}';
  }

  Future<void> _onPeriksa(BalitaVerifikasi b) async {
    final hasil = await showPemeriksaanSheet(context, b);
    if (hasil == null || !mounted) return;

    final success = await _bidanService.verifikasiBalita(
      balitaId: b.id,
      pengukuranId: b.pengukuranId,
      status: hasil.status,
      catatan: hasil.catatan,
      tindakLanjut: hasil.tindakLanjut,
    );

    if (mounted) {
      if (success) {
        setState(() {
          _expandedId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pengukuran ${b.nama} (${b.tanggalUkur}) berhasil diverifikasi'),
            backgroundColor: AppColors.primaryDark,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memverifikasi data ke server. Silakan coba lagi.'),
            backgroundColor: AppColors.red,
          ),
        );
      }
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
            // ── Bidan Top Bar (sama dengan Monitoring) ──
            const KaderHeader(horizontalPadding: 16),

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
                      child: Column(
                        children: [
                          Row(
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
                                    const SizedBox(height: 3),
                                    Text(
                                      'Tinjau rekaman penimbangan & validasi status gizi antropometri balita.',
                                      style: AppTextStyles.bodyRegular.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFACC15),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${filtered.length} Data Balita butuh persetujuan',
                                    style: AppTextStyles.captionSemiBold.copyWith(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                _formatTanggalIndonesia(DateTime.now()),
                                style: AppTextStyles.bodyRegular.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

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
                              key: ValueKey(b.cardKey),
                              balita: b,
                              isExpanded: _expandedId == b.cardKey,
                              onToggle: () => setState(() {
                                _expandedId =
                                    _expandedId == b.cardKey ? null : b.cardKey;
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
