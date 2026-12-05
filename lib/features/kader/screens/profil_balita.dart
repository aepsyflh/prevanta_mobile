import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/screens/catat_pengukuran.dart';
import 'package:prevanta_mobile/features/kader/service/profil_balita_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_growth_chart_card.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/shared/widgets/prevanta_pagination_bar.dart';

/// Menampilkan identitas, KMS digital, dan riwayat layanan satu balita.
class KaderProfilBalitaPage extends StatefulWidget {
  final ProfilBalitaService? service;
  final int? initialBalitaId;

  /// Membuat halaman profil dengan ID balita yang diterima dari navigasi.
  const KaderProfilBalitaPage({
    super.key,
    this.service,
    this.initialBalitaId,
  });

  /// Membuat state untuk memuat profil dan mengelola pilihan grafik/riwayat.
  @override
  State<KaderProfilBalitaPage> createState() => _KaderProfilBalitaPageState();
}

/// Mengatur data profil KMS dan state interaksi halaman.
class _KaderProfilBalitaPageState extends State<KaderProfilBalitaPage> {
  static const int _riwayatPerPage = 5;

  late final ProfilBalitaService _service;
  ProfilBalita? _profil;
  int? _balitaId;
  bool _isLoading = true;
  bool _isPageChanging = false;
  String? _errorMessage;

  // Sub-filter Riwayat: 0: Pengukuran, 1: Imunisasi & Vit
  int _selectedRiwayatSubTab = 0;
  int _pengukuranPage = 1;
  int _riwayatLayananPage = 1;

  String _activeChartKey = 'tb-u';

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ProfilBalitaService();
    if (widget.initialBalitaId != null) {
      _balitaId = widget.initialBalitaId;
      _loadProfil(id: _balitaId!);
    }
  }

  /// Membaca ID balita dari route lalu meminta data profil ke service.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argument = ModalRoute.of(context)?.settings.arguments;
    final id = widget.initialBalitaId ??
        (argument is int ? argument : int.tryParse('$argument'));
    if (id != null && id != _balitaId) {
      _balitaId = id;
      _pengukuranPage = 1;
      _riwayatLayananPage = 1;
      _loadProfil(id: id);
    }
  }

  Future<void> _loadProfil({
    required int id,
    int? pengukuranPage,
    int? riwayatLayananPage,
    bool isPageChange = false,
  }) async {
    final targetPengukuranPage = pengukuranPage ?? _pengukuranPage;
    final targetLayananPage = riwayatLayananPage ?? _riwayatLayananPage;

    if (mounted) {
      setState(() {
        if (isPageChange && _profil != null) {
          _isPageChanging = true;
        } else {
          _isLoading = true;
        }
        _errorMessage = null;
      });
    }

    try {
      final profil = await _service.getProfil(
        id,
        pengukuranPage: targetPengukuranPage,
        pengukuranPerPage: _riwayatPerPage,
        riwayatLayananPage: targetLayananPage,
        riwayatLayananPerPage: _riwayatPerPage,
      );
      if (!mounted) return;
      setState(() {
        _profil = profil;
        _pengukuranPage = profil.pengukuranMeta.currentPage;
        _riwayatLayananPage = profil.riwayatLayananMeta.currentPage;
        _isLoading = false;
        _isPageChanging = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isPageChanging = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  /// Menampilkan loading, error, atau konten profil sesuai hasil pemuatan data.
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF9),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Pastel Khas Mockup
          const MockupBackground(),

          SafeArea(
            child: Column(
              children: [
                // Header Bar Konsisten Kader (Tetap Diam di Atas)
                KaderHeader(horizontalPadding: horizontalPadding),

                Expanded(
                  child: _balitaId == null
                      ? _buildError('Data balita tidak ditemukan.')
                      : _isLoading && _profil == null
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFBE3455),
                              ),
                            )
                          : _profil == null
                              ? _buildError(
                                  _errorMessage ?? 'Profil balita gagal dimuat.',
                                )
                              : _buildProfile(_profil!, horizontalPadding),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Menyusun profil, grafik KMS, tombol catat, dan riwayat balita.
  Widget _buildProfile(ProfilBalita profil, double horizontalPadding) {
    final verifiedMeasurements =
        profil.pengukuran.where((m) => m.terverifikasi).toList();
    final latest = (profil.latestPengukuran?.terverifikasi == true)
        ? profil.latestPengukuran
        : (verifiedMeasurements.isNotEmpty ? verifiedMeasurements.first : null);

    return RefreshIndicator(
      color: const Color(0xFFBE3455),
      // Muat ulang profil dari halaman 1 ketika kader menarik daftar ke bawah.
      onRefresh: () => _loadProfil(
        id: profil.id,
        pengukuranPage: 1,
        riwayatLayananPage: 1,
      ),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(horizontalPadding, 12, horizontalPadding, 32),
        children: [
          // Tombol Kembali & Breadcrumb Header
          _buildBreadcrumbAndBackButton(),
          const SizedBox(height: 14),

          // Tombol Aksi Catat Pengukuran (Khusus Kader, Bidan Hanya Memantau)
          if (AuthService.currentUser?.role.toLowerCase() == 'kader') ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                // Buka formulir pengukuran dan perbarui profil jika penyimpanan berhasil.
                onPressed: () async {
                  // Membuka form ukur; nilai true menandakan data berhasil disimpan.
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      // Berikan data anak yang sedang dilihat ke halaman formulir.
                      builder: (_) => CatatPengukuranPage(profil: profil),
                    ),
                  );
                  if (saved == true && mounted) {
                    // Ambil ulang KMS dari halaman 1 agar hasil pengukuran baru langsung terlihat.
                    _loadProfil(
                      id: profil.id,
                      pengukuranPage: 1,
                      riwayatLayananPage: 1,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Pengukuran berhasil disimpan dan menunggu verifikasi Bidan.',
                        ),
                        backgroundColor: AppColors.greenDark,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBE3455),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                label: const Text(
                  'Catat Pengukuran Hari Ini',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 1. KARTU PASPOR KESEHATAN BALITA & QUICK VITALS BAR
          _ProfileCard(profil: profil, latest: latest),
          const SizedBox(height: 16),

          // 2. GRAFIK KMS LANGSUNG (TANPA TAB)
          KaderGrowthChartCard(
            activeChartKey: _activeChartKey,
            // Simpan metrik pilihan agar widget grafik menampilkan seri yang sesuai.
            onChartTabChanged: (chartKey) {
              // Mengubah metrik KMS yang sedang ditampilkan di grafik.
              setState(() => _activeChartKey = chartKey);
            },
            charts: profil.webGrowthCharts,
            childName: profil.nama,
            statusTerkini: latest?.status,
            zScoreTerkini: latest?.zScore,
          ),
          const SizedBox(height: 16),

          // 3. RIWAYAT TIMBANGAN & IMUNISASI (LANGSUNG DI BAWAH GRAFIK)
          _buildRiwayatSection(profil),
        ],
      ),
    );
  }

  /// Membuat navigasi kembali ke daftar Monitoring dan penanda halaman KMS.
  Widget _buildBreadcrumbAndBackButton() {
    return Row(
      children: [
        InkWell(
          // Kembali ke halaman sebelumnya dari tombol panah.
          onTap: () => Navigator.maybePop(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF0E5EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF334155),
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              InkWell(
                // Jadikan breadcrumb monitoring sebagai navigasi kembali.
                onTap: () => Navigator.maybePop(context),
                child: const Text(
                  'Monitoring Balita',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '/',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
              const Flexible(
                child: Text(
                  'Profil & KMS Balita',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFBE3455),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Memilih dan menampilkan riwayat pengukuran/layanan secara terpaginasi (5 per halaman).
  Widget _buildRiwayatSection(ProfilBalita profil) {
    final verifiedMeasurements =
        profil.pengukuran.where((m) => m.terverifikasi).toList();
    final displayedMeasurements =
        verifiedMeasurements.take(_riwayatPerPage).toList();
    final displayedServices =
        profil.riwayatLayanan.take(_riwayatPerPage).toList();
    final pengukuranMeta = profil.pengukuranMeta;
    final layananMeta = profil.riwayatLayananMeta;
    final hasUnverifiedInPage =
        verifiedMeasurements.length != profil.pengukuran.length;
    final totalMeasurements = hasUnverifiedInPage
        ? verifiedMeasurements.length
        : (pengukuranMeta.total > displayedMeasurements.length
            ? pengukuranMeta.total
            : profil.pengukuranTotal);
    final totalServices = layananMeta.total > displayedServices.length
        ? layananMeta.total
        : profil.riwayatLayananTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFBE3455),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Riwayat',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Sub-filter Chip Ringkas (Pengukuran vs Imunisasi)
        Row(
          children: [
            _RiwayatChip(
              label: 'Timbangan ($totalMeasurements)',
              isSelected: _selectedRiwayatSubTab == 0,
              // Pilih daftar riwayat pengukuran antropometri.
              onTap: () => setState(() => _selectedRiwayatSubTab = 0),
            ),
            const SizedBox(width: 8),
            _RiwayatChip(
              label: 'Imunisasi & Vit ($totalServices)',
              isSelected: _selectedRiwayatSubTab == 1,
              // Pilih daftar riwayat imunisasi dan vitamin.
              onTap: () => setState(() => _selectedRiwayatSubTab = 1),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (_isPageChanging)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFBE3455)),
            ),
          )
        else if (_selectedRiwayatSubTab == 0) ...[
          if (displayedMeasurements.isEmpty)
            const _EmptyHistory(message: 'Belum ada catatan timbangan.')
          else ...[
            // Render maksimal 5 pengukuran untuk halaman aktif.
            ...displayedMeasurements.map(
              (item) => _CompactMeasurementCard(item: item),
            ),
            if (pengukuranMeta.hasMultiplePages) ...[
              const SizedBox(height: 8),
              Center(
                child: PrevantaPaginationBar(
                  currentPage: pengukuranMeta.currentPage,
                  lastPage: pengukuranMeta.lastPage,
                  totalItems: totalMeasurements,
                  fromItem: pengukuranMeta.from,
                  toItem: pengukuranMeta.to,
                  itemLabel: 'pengukuran',
                  isLoading: _isPageChanging,
                  onPageSelected: (targetPage) => _loadProfil(
                    id: profil.id,
                    pengukuranPage: targetPage,
                    riwayatLayananPage: _riwayatLayananPage,
                    isPageChange: true,
                  ),
                ),
              ),
            ],
          ],
        ] else ...[
          if (displayedServices.isEmpty)
            const _EmptyHistory(
              message: 'Belum ada catatan imunisasi atau vitamin.',
            )
          else ...[
            // Render maksimal 5 layanan untuk halaman aktif.
            ...displayedServices.map(
              (item) => _CompactServiceCard(item: item),
            ),
            if (layananMeta.hasMultiplePages) ...[
              const SizedBox(height: 8),
              Center(
                child: PrevantaPaginationBar(
                  currentPage: layananMeta.currentPage,
                  lastPage: layananMeta.lastPage,
                  totalItems: totalServices,
                  fromItem: layananMeta.from,
                  toItem: layananMeta.to,
                  itemLabel: 'riwayat layanan',
                  isLoading: _isPageChanging,
                  onPageSelected: (targetPage) => _loadProfil(
                    id: profil.id,
                    pengukuranPage: _pengukuranPage,
                    riwayatLayananPage: targetPage,
                    isPageChange: true,
                  ),
                ),
              ),
            ],
          ],
        ],
      ],
    );
  }

  /// Menampilkan pesan gagal beserta aksi mencoba memuat ulang atau kembali.
  Widget _buildError(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 44,
            color: Color(0xFF94A3B8),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          if (_balitaId != null)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBE3455),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              // Ulangi permintaan profil setelah kegagalan pemuatan.
              onPressed: () => _loadProfil(
                id: _balitaId!,
                pengukuranPage: _pengukuranPage,
                riwayatLayananPage: _riwayatLayananPage,
              ),
              child: const Text('Coba Lagi'),
            ),
          TextButton(
            // Tutup halaman profil dari tampilan pesan gagal.
            onPressed: () => Navigator.maybePop(context),
            child: const Text('Kembali', style: TextStyle(color: Color(0xFF64748B))),
          ),
        ],
      ),
    ),
  );

  
}

class _ProfileCard extends StatelessWidget {
  final ProfilBalita profil;
  final RiwayatPengukuran? latest;

  /// Menerima profil anak dan pengukuran terbaru untuk ringkasan KMS.
  const _ProfileCard({required this.profil, required this.latest});

  /// Menyusun identitas, status, vitals terkini, dan biodata balita.
  @override
  Widget build(BuildContext context) {
    final isBoy = profil.jenisKelamin.toUpperCase().startsWith('L');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row Header: Avatar, Nama, ID Balita, Usia, Status
          Row(
            children: [
              _AvatarBalita(profil: profil, isBoy: isBoy),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profil.nama,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'ID: ${profil.kode}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• Usia ${_ageLabel(profil.usiaBulan)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(
                      status: latest == null ? 'Belum ada data' : latest!.status,
                      zScore: latest?.zScore,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // QUICK VITALS BAR: 3 Kartu Ringkasan Pengukuran Terakhir
          Row(
            children: [
              Expanded(
                child: _QuickVitalCard(
                  label: 'Tinggi (TB)',
                  value: latest != null ? _format(latest!.tinggi) : '-',
                  unit: 'cm',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickVitalCard(
                  label: 'Berat (BB)',
                  value: latest != null ? _format(latest!.berat) : '-',
                  unit: 'kg',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickVitalCard(
                  label: 'LiLA',
                  value: latest != null && latest!.lila > 0 ? _format(latest!.lila) : '-',
                  unit: 'cm',
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // BIODATA RESMI & ORANG TUA (Font 13px)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ProfileField(label: 'NIK Balita', value: profil.nik),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileField(
                  label: 'Tanggal Lahir',
                  value: profil.tanggalLahir,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ProfileField(
                  label: 'Orang Tua (${profil.hubunganOrangTua})',
                  value: profil.orangTua,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileField(label: 'Alamat Domisili', value: profil.domisili),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickVitalCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  /// Membuat ringkasan satu nilai antropometri beserta satuannya.
  const _QuickVitalCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  /// Menampilkan label dan nilai vital dalam kartu ringkas.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  /// Menyimpan label dan isi biodata yang akan ditampilkan.
  const _ProfileField({required this.label, required this.value});

  /// Menampilkan satu label biodata dengan nilai pengganti jika kosong.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFF64748B),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value.isNotEmpty ? value : '-',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
      ),
    ],
  );
}

/// Tombol chip untuk memilih jenis riwayat yang ditampilkan.
class _RiwayatChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  /// Membuat chip dengan status pilihan dan aksi ketuk dari pemanggil.
  const _RiwayatChip({required this.label, required this.isSelected, required this.onTap});

  /// Menampilkan chip dengan warna yang mengikuti status pilihannya.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFBE3455) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFBE3455) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

/// Kartu riwayat antropometri berisi tanggal, status, metrik, dan Z-score.
class _CompactMeasurementCard extends StatelessWidget {
  final RiwayatPengukuran item;
  /// Membuat kartu dari satu catatan pengukuran balita.
  const _CompactMeasurementCard({required this.item});

  /// Menampilkan ringkasan pengukuran dan status pertumbuhan pada riwayat.
  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(item.status);
    final hasZScore = item.zScore != 0;
    final hasLK = item.lingkarKepala > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0E5EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header: tanggal/usia + status badge ──
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                Text(
                  item.tanggal,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '• ${_ageLabel(item.usiaBulan)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: statusColor.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Divider tipis ──
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // ── Grid Metrik (TB · BB · LiLA [· LK]) ──
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(
              children: [
                _MiniMetric(label: 'TB', value: _format(item.tinggi), unit: 'cm'),
                const _MetricDivider(),
                _MiniMetric(label: 'BB', value: _format(item.berat), unit: 'kg'),
                const _MetricDivider(),
                _MiniMetric(label: 'LiLA', value: _format(item.lila), unit: 'cm'),
                if (hasLK) ...[
                  const _MetricDivider(),
                  _MiniMetric(label: 'LK', value: _format(item.lingkarKepala), unit: 'cm'),
                ],
                if (hasZScore) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Z ',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          TextSpan(
                            text: (item.zScore ?? 0).toStringAsFixed(2).replaceAll('.', ','),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF334155),
                            ),
                          ),
                          const TextSpan(
                            text: ' SD',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

}

/// Menampilkan satu kolom metrik berisi label, nilai, dan satuan.
class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  /// Menyimpan label, hasil pengukuran, dan satuan untuk kolom metrik.
  const _MiniMetric({required this.label, required this.value, required this.unit});

  /// Menampilkan nilai antropometri pada satu kolom ringkas.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 1),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              TextSpan(
                text: ' $unit',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  /// Membuat pemisah visual antarkolom metrik.
  const _MetricDivider();

  /// Menggambar garis pemisah dengan ukuran tetap.
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 28,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    color: const Color(0xFFE2E8F0),
  );
}

/// Menampilkan satu catatan imunisasi atau vitamin dalam riwayat layanan.
class _CompactServiceCard extends StatelessWidget {
  final RiwayatLayanan item;
  /// Membuat kartu dari satu catatan layanan kesehatan.
  const _CompactServiceCard({required this.item});

  /// Membedakan ikon dan warna badge berdasarkan jenis serta status layanan.
  @override
  Widget build(BuildContext context) {
    final isVitamin = item.jenis == 'vitamin';
    final isDone = item.status == 'Sudah diberikan';
    final badgeColor = isDone ? const Color(0xFF16A34A) : const Color(0xFFD97706);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0E5EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isVitamin ? const Color(0xFFFFFBEB) : const Color(0xFFFDF2F4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isVitamin ? Icons.medication_outlined : Icons.vaccines_outlined,
              size: 18,
              color: isVitamin ? const Color(0xFFD97706) : const Color(0xFFBE3455),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.tanggal} • ${item.petugas}',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final double? zScore;
  /// Menyimpan status pertumbuhan dan Z-score untuk badge profil.
  const _StatusBadge({required this.status, this.zScore});

  /// Menampilkan badge status dan Z-score bila nilainya tersedia.
  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    final String label = (zScore != null && zScore != 0)
        ? '$status (${zScore!.toStringAsFixed(1).replaceAll('.', ',')} SD)'
        : status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _AvatarBalita extends StatelessWidget {
  final ProfilBalita profil;
  final bool isBoy;
  /// Menyimpan data profil dan jenis kelamin untuk avatar anak.
  const _AvatarBalita({required this.profil, required this.isBoy});

  /// Memilih foto profil atau avatar inisial sebagai fallback.
  @override
  Widget build(BuildContext context) {
    final fotoUrl = profil.fotoProfil != null
        ? ApiConfig.resolveStorageUrl(profil.fotoProfil)
        : null;

    final isCustomPhoto = fotoUrl != null &&
        fotoUrl.isNotEmpty &&
        !fotoUrl.contains('ui-avatars.com');

    if (isCustomPhoto) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFBE3455), width: 2),
        ),
        child: ClipOval(
          child: Image.network(
            fotoUrl,
            width: 64,
            height: 64,
            cacheWidth: 180,
            fit: BoxFit.cover,
            // Ganti foto dengan avatar inisial jika gambar gagal dimuat.
            errorBuilder: (_, _, _) => _fallbackInisial(),
          ),
        ),
      );
    }

    return _fallbackInisial();
  }

  /// Membuat avatar lingkaran dari inisial atau huruf jenis kelamin.
  Widget _fallbackInisial() {
    final inisial = profil.inisial;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFDF2F4),
        border: Border.all(color: const Color(0xFFBE3455), width: 2),
      ),
      child: Center(
        child: Text(
          inisial != null && inisial.isNotEmpty ? inisial : (isBoy ? 'L' : 'P'),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFFBE3455),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final String message;
  /// Menyimpan pesan yang ditampilkan saat riwayat belum memiliki data.
  const _EmptyHistory({required this.message});

  /// Menampilkan keadaan kosong dengan pesan yang mudah dibaca.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: _cardDecoration(),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF64748B),
          height: 1.4,
        ),
      ),
    ),
  );
}

/// Menyediakan dekorasi kartu yang konsisten untuk bagian profil balita.
BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0xFFF0E5EB)),
  boxShadow: [
    BoxShadow(
      color: const Color(0xFFBE3455).withValues(alpha: 0.03),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ],
);

/// Memetakan status pertumbuhan ke warna badge yang sesuai.
Color _statusColor(String status) {
  final normalized = status.toLowerCase();
  if (normalized.contains('sangat pendek') || normalized.contains('buruk')) {
    return const Color(0xFFE11D48);
  }
  if (normalized.contains('pendek') || normalized.contains('kurang')) {
    return const Color(0xFFD97706);
  }
  return const Color(0xFF16A34A);
}

/// Mengubah usia dalam bulan menjadi label tahun dan bulan.
String _ageLabel(int months) => months >= 12
    ? '${months ~/ 12} Thn${months % 12 == 0 ? '' : ' ${months % 12} Bln'}'
    : '$months Bulan';

/// Memformat nilai pengukuran dengan koma sebagai pemisah desimal.
String _format(double value) =>
    value == 0 ? '-' : value.toStringAsFixed(1).replaceAll('.', ',');
