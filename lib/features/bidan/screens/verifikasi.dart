import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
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
  StatusGizi? _status;
  int _page = 1;
  String? _expandedId; // hanya 1 kartu terbuka dalam satu waktu (accordion)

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
  List<BalitaVerifikasi> get _all => _bidanService.allBalita;

  List<BalitaVerifikasi> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _all.where((b) {
      final matchQ = q.isEmpty ||
          b.nama.toLowerCase().contains(q) ||
          b.namaIbu.toLowerCase().contains(q) ||
          b.nik.contains(q);
      final matchG = _gender == null || b.jenisKelamin == _gender;
      final matchS = _status == null || b.status == _status;
      return matchQ && matchG && matchS;
    }).toList();
  }

  Map<StatusGizi, int> get _counts => {
        for (final s in StatusGizi.values)
          s: _all.where((b) => b.status == s).length,
      };

  String _tanggalHariIni() {
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final n = DateTime.now();
    return '${hari[n.weekday - 1]}, ${n.day} ${bulan[n.month - 1]} ${n.year}';
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _gender = null;
      _status = null;
      _page = 1;
      _expandedId = null;
    });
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
          content: Text('Data pengukuran ${b.nama} berhasil disahkan & diverifikasi'),
          backgroundColor: VColors.primaryDark,
        ),
      );
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double hp = screenWidth < 380 ? 12.0 : 16.0;

    final filtered = _filtered;
    final totalPages = math.max(1, (filtered.length / _perPage).ceil());
    final int page = math.min(math.max(_page, 1), totalPages);
    final pageItems =
        filtered.skip((page - 1) * _perPage).take(_perPage).toList();
    final menunggu = _all.where((b) => !b.sudahSah).length;

    return Scaffold(
      backgroundColor: VColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BidanHeader(
                posyanduLabel: 'Posyandu Mawar - Wilayah Puskesmas',
                notifCount: menunggu,
                horizontalPadding: hp,
              ),
              const SizedBox(height: 4),
              VerifikasiDateRow(
                tanggal: _tanggalHariIni(),
                menunggu: menunggu,
                horizontalPadding: hp,
              ),
              const SizedBox(height: 12),
              VerifikasiIntroCard(horizontalPadding: hp),
              const SizedBox(height: 18),
              VerifikasiFilterBar(
                searchController: _searchCtrl,
                onQueryChanged: (_) => setState(() => _page = 1),
                gender: _gender,
                onGenderChanged: (g) => setState(() {
                  _gender = g;
                  _page = 1;
                }),
                onReset: _resetFilter,
                horizontalPadding: hp,
              ),
              const SizedBox(height: 12),
              StatusFilterChips(
                selected: _status,
                total: _all.length,
                counts: _counts,
                horizontalPadding: hp,
                onChanged: (s) => setState(() {
                  _status = s;
                  _page = 1;
                }),
              ),
              const SizedBox(height: 14),

              // Daftar balita
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hp),
                child: pageItems.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Tidak ada data balita yang cocok.',
                            style: TextStyle(color: VColors.textMuted),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final b in pageItems)
                            BalitaVerifikasiCard(
                              key: ValueKey(b.id),
                              balita: b,
                              isExpanded: _expandedId == b.id,
                              onToggle: () => setState(() {
                                _expandedId = _expandedId == b.id ? null : b.id;
                              }),
                              onPeriksa: () => _onPeriksa(b),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 10),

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
              const SizedBox(height: 20),

              VerifikasiFooterPanel(
                horizontalPadding: hp,
                onModeKader: () {
                  Navigator.pushNamed(context, AppRoutes.kaderDashboard);
                },
                onKeluar: () async {
                  await AuthService().logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, AppRoutes.login, (r) => false);
                  }
                },
              ),
            ],
          ),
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