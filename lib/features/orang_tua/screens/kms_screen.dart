// File: lib/features/orang_tua/screens/kms_screen.dart
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_growth_chart_card.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/anakku_widgets.dart';
import 'package:prevanta_mobile/shared/widgets/kms_growth_chart.dart';

import '../../../app/routes/app_routes.dart';
import '../models/kms_model.dart';
import '../service/kms_service.dart';
import '../widgets/bottom_nav_orangTua.dart';
import '../widgets/kms_widgets.dart';

class KmsScreen extends StatefulWidget {
  final int? balitaId;

  const KmsScreen({super.key, this.balitaId});

  @override
  State<KmsScreen> createState() => _KmsScreenState();
}

class _KmsScreenState extends State<KmsScreen> {
  final KmsService _service = KmsService();
  KmsPageModel? _kmsData;
  bool _isLoading = true;
  bool _hasLoadedInitial = false;

  int? _resolvedBalitaId;
  int _selectedHistoryTab = 0; // 0: Pengukuran Antropometri, 1: Imunisasi & Vit
  String _activeChartKey = 'tb-u'; // 'tb-u' | 'bb-u' | 'bb-tb'

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoadedInitial) {
      _hasLoadedInitial = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      _resolvedBalitaId = widget.balitaId ?? (args is int ? args : null);
      _loadKmsData();
    }
  }

  Future<void> _loadKmsData() async {
    setState(() => _isLoading = true);
    final data = await _service.getKmsData(balitaId: _resolvedBalitaId);
    if (!mounted) return;
    setState(() {
      _kmsData = data;
      _isLoading = false;
    });
  }

  void _kembaliKeAnakku() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuAnakku);
    }
  }

  void _handleBottomNavTap(int index) {
    if (index == 0) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuAnakku);
    } else if (index == 1) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.ortuRiwayat,
        arguments: _resolvedBalitaId,
      );
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuEdukasi);
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuProfil);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            top: true,
            bottom: false,
            child: Column(
              children: [
                PrevantaAppBar(
                  namaPosyandu: _kmsData?.posyanduNama ?? 'Posyandu Terpadu',
                  onNotifikasiTap: () {
                    Navigator.pushNamed(context, AppRoutes.ortuNotifikasi);
                  },
                ),
                Expanded(
                  child: _buildBody(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 0,
        onTap: _handleBottomNavTap,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDark),
      );
    }

    final data = _kmsData;
    if (data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 10),
            const Text(
              'Data Buku KMS belum dapat dimuat.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadKmsData,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final measurements = data.riwayatPengukuran.isNotEmpty
        ? data.riwayatPengukuran
        : (data.pengukuranTerakhir != null
            ? [data.pengukuranTerakhir!]
            : <KmsMeasurementModel>[]);

    return RefreshIndicator(
      color: AppColors.primaryDark,
      onRefresh: _loadKmsData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
        children: [
          // Breadcrumb & Tombol Kembali (Seragam dengan KaderProfilBalitaPage)
          KmsBreadcrumbBar(onKembali: _kembaliKeAnakku),
          const SizedBox(height: 12),

          // 1. Judul Halaman
          Text('Profil Balita', style: AppTextStyles.pageTitle),
          const SizedBox(height: 3),
          Text(
            'Tumbuh kembang anak & riwayat Posyandu',
            style: AppTextStyles.pageSubtitle,
          ),
          const SizedBox(height: 14),

          // 2. Kartu Profil Balita
          KmsProfileCard(data: data),
          const SizedBox(height: 16),

          // 3. Grafik Pertumbuhan (KMS Digital) WHO (sama dengan Kader/Bidan jika growth_charts tersedia)
          if (data.growthCharts.isNotEmpty)
            KaderGrowthChartCard(
              activeChartKey: _activeChartKey,
              onChartTabChanged: (key) {
                setState(() => _activeChartKey = key);
              },
              charts: data.growthCharts,
              childName: data.nama,
              statusTerkini: data.pengukuranTerakhir?.statusPertumbuhan,
              zScoreTerkini: data.pengukuranTerakhir?.zScore,
            )
          else
            KmsGrowthChartCard(
              namaPanggilan: data.namaPanggilan,
              activeChartKey: _activeChartKey,
              onChartTabChanged: (key) {
                setState(() => _activeChartKey = key);
              },
              charts: data.charts,
            ),
          const SizedBox(height: 16),

          // 4. Pill Switcher Riwayat
          KmsHistoryTabs(
            selectedIndex: _selectedHistoryTab,
            onTabChanged: (idx) {
              setState(() => _selectedHistoryTab = idx);
            },
          ),
          const SizedBox(height: 18),

          // 5. Header Section Riwayat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedHistoryTab == 0
                    ? 'RIWAYAT PENGUKURAN BERKALA'
                    : 'RIWAYAT IMUNISASI & VITAMIN',
                style: AppTextStyles.captionSemiBold.copyWith(
                  letterSpacing: .6,
                  color: AppColors.textBody,
                ),
              ),
              Text(
                'Semua data',
                style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 6. Konten Riwayat Berdasarkan Tab
          if (_selectedHistoryTab == 0) ...[
            if (measurements.isEmpty)
              _buildEmptyState('Belum ada riwayat pengukuran.')
            else
              ...measurements.map(
                (item) => KmsMeasurementCard(item: item),
              ),
          ] else ...[
            if (data.imunisasiVitaminList.isEmpty)
              _buildEmptyState('Belum ada riwayat imunisasi atau vitamin.')
            else
              ...data.imunisasiVitaminList.map(
                (item) => KmsServiceHistoryCard(item: item),
              ),
          ],

          const SizedBox(height: 14),

          // 7. Catatan Penyuluhan & Pendampingan
          KmsCounselingCard(pengukuran: data.pengukuranTerakhir),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: kmsCardDecoration(),
      alignment: Alignment.center,
      child: Text(
        message,
        style: AppTextStyles.captionRegular.copyWith(
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
