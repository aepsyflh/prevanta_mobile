import 'dart:async';
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/app_text_field.dart';
import 'package:prevanta_mobile/features/kader/service/jadwal_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/notifikasi_settings_sheet.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaKegiatanController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _waktuMulaiController =
      TextEditingController(text: '08:00');
  final TextEditingController _waktuSelesaiController =
      TextEditingController(text: '11:30');
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  int _selectedNavIndex = 2; // Default tab 'Jadwal'

  final JadwalService _jadwalService = JadwalService();
  List<JadwalItemModel> _daftarJadwal = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String _selectedDateApi = ''; // Format: YYYY-MM-DD

  @override
  void initState() {
    super.initState();
    _loadJadwal();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(showNotificationPermissionPrePrompt(context));
      unawaited(PushNotificationService.instance.syncSchedulesFromApi());
    });
  }

  @override
  void dispose() {
    _namaKegiatanController.dispose();
    _tanggalController.dispose();
    _waktuMulaiController.dispose();
    _waktuSelesaiController.dispose();
    _lokasiController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  /// Mengambil data jadwal dari API
  Future<void> _loadJadwal() async {
    setState(() => _isLoading = true);
    final result = await _jadwalService.getJadwal();
    if (!mounted) return;

    setState(() {
      _daftarJadwal = result.semuaJadwal;
      _isLoading = false;
    });
  }

  /// Memilih tanggal pelaksanaan kegiatan
  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
      helpText: 'PILIH TANGGAL KEGIATAN',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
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
        final formattedDay = picked.day.toString().padLeft(2, '0');
        final formattedMonth = picked.month.toString().padLeft(2, '0');
        _tanggalController.text = '$formattedDay/$formattedMonth/${picked.year}';
        _selectedDateApi = '${picked.year}-$formattedMonth-$formattedDay';
      });
    }
  }

  /// Memilih jam mulai / selesai kegiatan
  Future<void> _selectTime(TextEditingController controller) async {
    final parts = controller.text.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '8') ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryDark,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        ),
      ),
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => controller.text = '$hh:$mm');
    }
  }

  /// Menyimpan jadwal baru via API
  Future<void> _simpanJadwal() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDateApi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih tanggal terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await _jadwalService.createJadwal(
      jenisKegiatan: _namaKegiatanController.text.trim(),
      tanggal: _selectedDateApi,
      waktuMulai: _waktuMulaiController.text.trim(),
      waktuSelesai: _waktuSelesaiController.text.trim(),
      lokasi: _lokasiController.text.trim(),
      keterangan: _keteranganController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      _namaKegiatanController.clear();
      _tanggalController.clear();
      _waktuMulaiController.text = '08:00';
      _waktuSelesaiController.text = '11:30';
      _lokasiController.clear();
      _keteranganController.clear();
      _selectedDateApi = '';

      _loadJadwal();
      unawaited(PushNotificationService.instance.syncSchedulesFromApi(force: true));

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
                result.message,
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
                  child: Text('Selesai', style: AppTextStyles.button),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  /// Konfirmasi hapus jadwal kegiatan
  Future<void> _konfirmasiHapus(JadwalItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Jadwal?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Jadwal "${item.namaKegiatan}" akan dihapus permanen.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final result = await _jadwalService.deleteJadwal(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? AppColors.greenDark : AppColors.primaryDark,
        ),
      );
      if (result.success) {
        _loadJadwal();
        unawaited(
          PushNotificationService.instance.syncSchedulesFromApi(force: true),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF6F7),
      body: Stack(
        children: [
          // Latar Belakang Kurva Organik Pastel Khas Mockup
          _buildMockupBackground(),

          SafeArea(
            child: Column(
              children: [
                const KaderHeader(horizontalPadding: 16),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadJadwal,
                    color: AppColors.primaryDark,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            _buildTitleSection(),
                            const SizedBox(height: 20),

                            // Card Agenda Jadwal Mendatang (Sesuai Desain yang Diminta)
                            _buildAgendaSection(),
                            const SizedBox(height: 24),

                            // Card Form Tambah Jadwal Baru
                            _buildFormTambahJadwal(),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar.kader(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, AppRoutes.kaderDashboard);
          } else if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.kaderMonitoring);
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, AppRoutes.kaderEdukasi);
          } else {
            setState(() => _selectedNavIndex = index);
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
            letterSpacing: 1.3,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Jadwal Kegiatan',
          style: AppTextStyles.h1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.judulhalaman,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kelola agenda pelayanan dan kegiatan posyandu',
          style: AppTextStyles.bodyRegular.copyWith(
            fontSize: 13,
            color: const Color(0xFF475569),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  /// Section Card Agenda & Jadwal Mendatang sesuai layout gambar
  Widget _buildAgendaSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF0E5EB),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar berwarna Pink Lembut
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF2F4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.access_time_filled_rounded,
                      color: Color(0xFF881337),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Agenda Mendatang',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF881337),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF881337).withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${_daftarJadwal.length} Kegiatan',
                        style: const TextStyle(
                          color: Color(0xFF881337),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => showNotifikasiSettingsSheet(context),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF881337).withValues(alpha: 0.15),
                          ),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 16,
                          color: Color(0xFF881337),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Konten Body
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primaryDark,
                ),
              ),
            )
          else if (_daftarJadwal.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Center(
                child: Text(
                  'Belum ada agenda kegiatan mendatang.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _daftarJadwal.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF8FAFC),
              ),
              itemBuilder: (context, index) {
                return _buildAgendaItemRow(_daftarJadwal[index]);
              },
            ),
        ],
      ),
    );
  }

  String _getDayNumber(JadwalItemModel item) {
    if (item.tanggalRaw.isNotEmpty) {
      try {
        return DateTime.parse(item.tanggalRaw).day.toString();
      } catch (_) {}
    }
    final match = RegExp(r'\b(\d{1,2})\b').firstMatch(item.tanggalFormatted);
    return match?.group(1) ?? '1';
  }

  String _getMonthAbbr(JadwalItemModel item) {
    if (item.tanggalRaw.isNotEmpty) {
      try {
        const abbr = ['', 'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN', 'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES'];
        return abbr[DateTime.parse(item.tanggalRaw).month];
      } catch (_) {}
    }
    return 'KEG';
  }

  /// Baris item agenda sesuai layout gambar (Box Tanggal, Title, Tanggal & Lokasi, Keterangan, Delete)
  Widget _buildAgendaItemRow(JadwalItemModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Box Tanggal di Kiri (Rounded Square seperti pada gambar)
          Container(
            width: 50,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _getDayNumber(item),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _getMonthAbbr(item),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Detail Info Tengah
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul Kegiatan
                Text(
                  item.namaKegiatan,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Baris Tanggal & Lokasi dengan Icon
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 2,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Color(0xFFE11D48),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.tanggalFormatted,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: Color(0xFFE11D48),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.waktuLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (item.lokasi.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 12,
                            color: Color(0xFFE11D48),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.lokasi,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Keterangan jika ada
                if (item.keterangan != null && item.keterangan!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.keterangan!.trim(),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Tombol Delete di Kanan (Kotak Abu-Abu Lembut seperti di gambar)
          InkWell(
            onTap: () => _konfirmasiHapus(item),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 17,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Form Tambah Jadwal Baru
  Widget _buildFormTambahJadwal() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF0E5EB),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: const BoxDecoration(color: AppColors.primaryDark),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _waktuMulaiController,
                        label: 'Jam Mulai',
                        hintText: '08:00',
                        isRequired: true,
                        readOnly: true,
                        onTap: () => _selectTime(_waktuMulaiController),
                        suffixIcon: const Icon(
                          Icons.access_time_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _waktuSelesaiController,
                        label: 'Jam Selesai',
                        hintText: '11:30',
                        isRequired: false,
                        readOnly: true,
                        onTap: () => _selectTime(_waktuSelesaiController),
                        suffixIcon: const Icon(
                          Icons.access_time_outlined,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _lokasiController,
                  label: 'Lokasi Posyandu',
                  hintText: 'Misal: Posko RW 03 Mawar Melati',
                  isRequired: false,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _keteranganController,
                  label: 'Keterangan Tambahan',
                  hintText: 'Catatan untuk orang tua (contoh: Bawa KMS dan fotokopi KK)',
                  isRequired: false,
                  maxLines: 4,
                  minLines: 3,
                ),
                const SizedBox(height: 22),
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
                    onPressed: _isSubmitting ? null : _simpanJadwal,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text('Simpan Jadwal', style: AppTextStyles.button),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockupBackground() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFF0F3),
                    Color(0xFFFDF6F8),
                    Color(0xFFFAF7F6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE4EA).withValues(alpha: 0.6),
                ),
              ),
            ),
            Positioned(
              top: 220,
              left: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE8EE).withValues(alpha: 0.45),
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              right: -80,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFDE2E8).withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
