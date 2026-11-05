// File: lib/features/orang_tua/screens/kms_screen.dart
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../models/kms_model.dart';
import '../service/kms_service.dart';
import '../widgets/anakku_widgets.dart';
import '../widgets/kms_widgets.dart';

class KmsScreen extends StatefulWidget {
  final int? balitaId;

  const KmsScreen({super.key, this.balitaId});

  @override
  State<KmsScreen> createState() => _KmsScreenState();
}

class _KmsScreenState extends State<KmsScreen> {
  // [TEMPEL BLOK 4A DI SINI: State Variables & Pemanggilan Service]
  final KmsService _service = KmsService();
  KmsPageModel? _kmsData;
  bool _isLoading = true;
  bool _hasLoadedInitial = false;

  int? _resolvedBalitaId;
  int _selectedTabIndex = 0; // 0: Pengukuran Terakhir, 1: Imunisasi & vitamin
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




  // [TEMPEL BLOK 4B DI SINI: Navigasi & Method build() + _buildBody()]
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnakkuColors.background,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // KMS merupakan sub-halaman dari menu Dashboard (Anakku)
        onTap: _handleBottomNavTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AnakkuColors.primary,
        unselectedItemColor: AnakkuColors.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Edukasi',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AnakkuColors.primary),
      );
    }

    final data = _kmsData;
    if (data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Data Buku KMS belum dapat dimuat.',
              style: TextStyle(color: AnakkuColors.textMuted),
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

    return RefreshIndicator(
      color: AnakkuColors.primary,
      onRefresh: _loadKmsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header AppBar Prevanta
            PrevantaAppBar(
              namaPosyandu: data.posyanduNama,
              jumlahNotifikasi: data.notifCount,
              onNotifikasiTap: () {},
              onProfilTap: () {},
            ),

            // Konten dengan Padding Horizontal 16px dan Gap SizedBox yang konsisten
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Tombol Kembali ke Daftar Anakku
                  KmsBackButton(onTap: _kembaliKeAnakku),
                  const SizedBox(height: 14),

                  // 3. Kartu Profil Balita + Status Tindak Lanjut
                  KmsProfileCard(data: data),
                  const SizedBox(height: 16),

                  // 4. Kartu Tab: Pengukuran Terakhir vs Imunisasi & Vitamin
                  KmsTabbedMeasurementCard(
                    pengukuran: data.pengukuranTerakhir,
                    imunisasiList: data.imunisasiVitaminList,
                    selectedTabIndex: _selectedTabIndex,
                    onTabChanged: (idx) {
                      setState(() => _selectedTabIndex = idx);
                    },
                  ),
                  const SizedBox(height: 16),

                  // 5. Kartu Grafik Pertumbuhan (KMS Digital) WHO
                  KmsGrowthChartCard(
                    namaPanggilan: data.namaPanggilan,
                    activeChartKey: _activeChartKey,
                    onChartTabChanged: (key) {
                      setState(() => _activeChartKey = key);
                    },
                    charts: data.charts,
                  ),
                  const SizedBox(height: 16),

                  // 6. Kartu Catatan Penyuluhan & Pendampingan
                  KmsCounselingCard(pengukuran: data.pengukuranTerakhir),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}