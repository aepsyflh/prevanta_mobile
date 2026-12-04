import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';

import '../models/balita_verifikasi.dart';
import '../models/pemeriksaan_bidan.dart';
import '../widgets/pemeriksaan_sheet.dart';
import '../widgets/verifikasi_widgets.dart';

class VerifikasiScreen extends StatefulWidget {
  final bool isNestedInMainNav;

  const VerifikasiScreen({super.key, this.isNestedInMainNav = false});

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen> {
  static const int _perPage = 4;
  final BidanService _bidanService = BidanService();

  int _page = 1;
  String? _expandedId; // hanya 1 kartu terbuka dalam satu waktu (accordion)
  bool _isLoading = true;
  bool _isProcessingAction = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _bidanService.syncWithBackend();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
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

  Future<void> _onPeriksa(BalitaVerifikasi b) async {
    if (_isProcessingAction) return;

    final hasil = await showPemeriksaanSheet(context, b);
    if (hasil == null || !mounted) return;

    setState(() => _isProcessingAction = true);

    try {
      if (hasil.aksi == PemeriksaanAksi.tolak) {
        final pengukuranId = b.pengukuranId;
        if (pengukuranId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ID pengukuran tidak ditemukan.'),
              backgroundColor: AppColors.red,
            ),
          );
          return;
        }

        final result = await _bidanService.tolakPengukuran(
          pengukuranId: pengukuranId,
        );

        if (!mounted) return;

        if (result.success) {
          setState(() {
            _expandedId = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: AppColors.primaryDark,
            ),
          );
        } else {
          if (result.statusCode == 404 || result.statusCode == 422) {
            await _bidanService.syncWithBackend();
            if (mounted) {
              setState(() {
                _expandedId = null;
              });
            }
          }
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: AppColors.red,
            ),
          );
        }
        return;
      }

      final data = hasil.data;
      if (data == null) return;

      final success = await _bidanService.verifikasiBalita(
        balitaId: b.id,
        pengukuranId: b.pengukuranId,
        status: data.status,
        catatan: data.catatan,
        tindakLanjut: data.tindakLanjut,
      );

      if (!mounted) return;

      if (success) {
        setState(() {
          _expandedId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Pengukuran ${b.nama} (${b.tanggalUkur}) berhasil diverifikasi',
            ),
            backgroundColor: AppColors.primaryDark,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal memverifikasi data ke server. Silakan coba lagi.',
            ),
            backgroundColor: AppColors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingAction = false);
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
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ── Bidan Top Bar (sama dengan Monitoring) ──
                const KaderHeader(horizontalPadding: 16),

                // ── Body Scrollable ──
                Expanded(
                  child: _isLoading && filtered.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryDark,
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          color: AppColors.primaryDark,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Title Section (standar AppTextStyles sama dengan Monitoring) ──
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verifikasi Balita',
                          style: AppTextStyles.pageTitle,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tinjau rekaman penimbangan & validasi status gizi balita',
                          style: AppTextStyles.pageSubtitle,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Header Section ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Hasil Pengukuran Antropometri',
                          style: AppTextStyles.sectionHeader,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFFE8EDEE)),
                          ),
                          child: Text(
                            '${filtered.length} Balita',
                            style: AppTextStyles.captionSemiBold.copyWith(
                              fontSize: 11,
                              color: AppColors.slate500,
                            ),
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
                ),
          ],
        ),
          ),
        ],
      ),
      bottomNavigationBar: widget.isNestedInMainNav
          ? null
          : AppBottomNavBar.bidan(
              currentIndex: 2,
              onTap: (i) {
                if (i == 0) {
                  Navigator.pushReplacementNamed(
                      context, AppRoutes.bidanDashboard);
                } else if (i == 1) {
                  Navigator.pushReplacementNamed(
                      context, AppRoutes.bidanMonitoring);
                }
              },
            ),
    );
  }
}
