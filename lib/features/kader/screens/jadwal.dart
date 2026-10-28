import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/app_text_field.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';

class JadwalKegiatanItem {
  final String id;
  final String namaKegiatan;
  final String tanggal;
  final String lokasi;
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final String? keterangan;

  const JadwalKegiatanItem({
    required this.id,
    required this.namaKegiatan,
    required this.tanggal,
    required this.lokasi,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    this.keterangan,
  });
}

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for TextFormField
  final TextEditingController _namaKegiatanController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  int _selectedNavIndex = 2; // Default tab 'Jadwal'

  // Daftar Agenda Kegiatan Terjadwal (konsisten dengan tema Prevanta)
  final List<JadwalKegiatanItem> _daftarJadwal = [
    const JadwalKegiatanItem(
      id: '1',
      namaKegiatan: 'Posyandu Balita & Penimbangan Rutin',
      tanggal: '15 Mei 2025',
      lokasi: 'Posko RW 03 Dusun Melati',
      status: 'Mendatang',
      statusColor: AppColors.primaryDark,
      statusBgColor: AppColors.primaryLight,
      keterangan: 'Bawa alat antropometri terstandar & KMS balita.',
    ),
    const JadwalKegiatanItem(
      id: '2',
      namaKegiatan: 'Skrining 2T & Verifikasi Stunting',
      tanggal: '22 Mei 2025',
      lokasi: 'Balai Warga RW 03',
      status: 'Terjadwal',
      statusColor: AppColors.greenDark,
      statusBgColor: AppColors.greenTint,
      keterangan: 'Verifikasi bersama Bidan Dewi untuk balita sasaran khusus.',
    ),
  ];

  @override
  void dispose() {
    _namaKegiatanController.dispose();
    _tanggalController.dispose();
    _lokasiController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  // Pick Date helper
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2025, 5, 15),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryDark,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        final formattedMonth = picked.month.toString().padLeft(2, '0');
        final formattedDay = picked.day.toString().padLeft(2, '0');
        _tanggalController.text = '$formattedMonth/$formattedDay/${picked.year}';
      });
    }
  }

  // Handle Form Submission
  void _simpanJadwal() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _daftarJadwal.insert(
          0,
          JadwalKegiatanItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            namaKegiatan: _namaKegiatanController.text.trim(),
            tanggal: _tanggalController.text.trim(),
            lokasi: _lokasiController.text.trim(),
            status: 'Mendatang',
            statusColor: AppColors.primaryDark,
            statusBgColor: AppColors.primaryLight,
            keterangan: _keteranganController.text.trim().isNotEmpty
                ? _keteranganController.text.trim()
                : null,
          ),
        );
      });

      showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: AppColors.greenTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.green,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Jadwal Berhasil Disimpan!',
                style: AppTextStyles.h2.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Kegiatan "${_namaKegiatanController.text}" telah ditambahkan ke agenda kegiatan.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyRegular,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Selesai',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header Konsisten Kader
            const KaderHeader(horizontalPadding: 16),

            // Scrollable Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      // Title Section
                      _buildTitleSection(),
                      const SizedBox(height: 20),

                      // Agenda Jadwal Kegiatan yang Sudah Dibuat
                      _buildAgendaSection(),
                      const SizedBox(height: 24),

                      // Card Form Tambah Jadwal Baru
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryDark.withValues(alpha: 0.15),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Banner Header ──────────────────────────────────
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 18,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryDark,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Buat Jadwal Baru',
                                    style: AppTextStyles.h2.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tambahkan kegiatan Posyandu baru',
                                    style: AppTextStyles.bodyRegular.copyWith(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ── Form Fields ────────────────────────────────────
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // FORM FIELD 1: Nama/Jenis Kegiatan
                                  AppTextField(
                                    controller: _namaKegiatanController,
                                    label: 'Nama/Jenis Kegiatan',
                                    hintText: 'Misal: Posyandu Balita & Imunisasi',
                                    isRequired: true,
                                    isRequiredText: 'Wajib diisi',
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Nama kegiatan tidak boleh kosong';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // FORM FIELD 2: Tanggal Pelaksanaan
                                  AppTextField(
                                    controller: _tanggalController,
                                    label: 'Tanggal Pelaksanaan',
                                    hintText: 'dd/mm/yyyy',
                                    isRequired: true,
                                    readOnly: true,
                                    onTap: () => _selectDate(context),
                                    suffixIcon: const Icon(
                                      Icons.calendar_month_outlined,
                                      size: 18,
                                      color: AppColors.primaryDark,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Tanggal pelaksanaan wajib dipilih';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // FORM FIELD 3: Lokasi Posyandu
                                  AppTextField(
                                    controller: _lokasiController,
                                    label: 'Lokasi Posyandu',
                                    hintText: 'Misal: Posko RW 03 Mawar Melati',
                                    isRequired: false,
                                  ),
                                  const SizedBox(height: 16),

                                  // FORM FIELD 4: Keterangan Tambahan
                                  AppTextField(
                                    controller: _keteranganController,
                                    label: 'Keterangan Tambahan',
                                    hintText: 'Catatan untuk orang tua (contoh: Bawa KMS dan fotokopi KK)',
                                    isRequired: false,
                                    maxLines: 4,
                                    minLines: 3,
                                  ),
                                  const SizedBox(height: 22),

                                  // Action Button: Simpan Jadwal
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryDark,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(vertical: 15),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: _simpanJadwal,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.add_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Simpan Jadwal',
                                            style: AppTextStyles.button,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar Terpadu
      bottomNavigationBar: AppBottomNavBar.kader(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, AppRoutes.kaderDashboard) ;
          } else if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.kaderMonitoring);
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, AppRoutes.kaderEdukasi);
          } else {
            setState(() {
              _selectedNavIndex = index;
            });
          }
        },
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KADER POSYANDU',
          style: AppTextStyles.captionSemiBold.copyWith(
            fontSize: 11,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF9E385D),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Jadwal Kegiatan',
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
          'Kelola agenda pelayanan dan kegiatan posyandu',
          style: AppTextStyles.bodyRegular.copyWith(
            fontSize: 13,
            color: const Color(0xFF6B5864),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  /// Section Agenda Jadwal Kegiatan yang Sudah Dibuat (Scroll Menyamping)
  Widget _buildAgendaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  child: const Icon(
                    Icons.event_note_rounded,
                    color: AppColors.primaryDark,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Agenda Terjadwal',
                  style: AppTextStyles.h2.copyWith(fontSize: 16),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_daftarJadwal.length} Jadwal',
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.primaryDark,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_daftarJadwal.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Center(
              child: Text(
                'Belum ada agenda jadwal kegiatan.',
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 155,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _daftarJadwal.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return _buildAgendaCard(_daftarJadwal[index]);
              },
            ),
          ),
      ],
    );
  }

  /// Kartu Agenda Kegiatan Individual (Kompak & Rapi untuk Horizontal Scroll)
  Widget _buildAgendaCard(JadwalKegiatanItem item) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Accent strip kiri berwarna status
            Container(
              width: 4,
              color: item.statusColor,
            ),
            // Konten card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Baris Atas: Tanggal & Badge Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 13,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.tanggal,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 11.5,
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: item.statusBgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(
                              color: item.statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Nama Kegiatan
                    Text(
                      item.namaKegiatan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Lokasi Pelaksanaan
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 13,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.lokasi,
                            style: AppTextStyles.bodyRegular.copyWith(
                              fontSize: 11,
                              color: AppColors.textBody,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    // Keterangan Ringkas
                    if (item.keterangan != null && item.keterangan!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.keterangan!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.captionRegular.copyWith(
                            fontSize: 10.5,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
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
