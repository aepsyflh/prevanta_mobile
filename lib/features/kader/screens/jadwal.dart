import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/service/jadwal_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/notifikasi_settings_sheet.dart';

class JadwalPage extends StatefulWidget {
  final bool isNestedInMainNav;

  const JadwalPage({super.key, this.isNestedInMainNav = false});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  int _selectedNavIndex = 2; // Default tab 'Jadwal'

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaKegiatanController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _waktuMulaiController =
      TextEditingController(text: '08:00');
  final TextEditingController _waktuSelesaiController =
      TextEditingController(text: '11:30');
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  final JadwalService _jadwalService = JadwalService();
  List<JadwalItemModel> _daftarJadwal = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String _selectedDateApi = '';
  
  // State Calendar Strip
  DateTime _currentWeekStart = DateTime.now();
  DateTime? _selectedFilterDate; // null berarti menampilkan 'Semua' atau tanggal tertentu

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFBE3455),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final yyyy = picked.year.toString();
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');

      const namaBulan = [
        '',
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
      const namaHari = [
        '',
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];

      final hari = namaHari[picked.weekday];
      final bulan = namaBulan[picked.month];

      setState(() {
        _selectedDateApi = '$yyyy-$mm-$dd';
        _tanggalController.text = '$hari, ${picked.day} $bulan $yyyy';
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

  /// Menyimpan jadwal baru
  Future<void> _submitJadwal() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDateApi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal pelaksanaan kegiatan'),
          backgroundColor: Color(0xFFBE3455),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await _jadwalService.createJadwal(
      jenisKegiatan: _namaKegiatanController.text.trim(),
      tanggal: _selectedDateApi,
      waktuMulai: _waktuMulaiController.text.trim(),
      waktuSelesai: _waktuSelesaiController.text.trim(),
      lokasi: _lokasiController.text.trim().isNotEmpty
          ? _lokasiController.text.trim()
          : null,
      keterangan: _keteranganController.text.trim().isNotEmpty
          ? _keteranganController.text.trim()
          : null,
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

      Navigator.of(context, rootNavigator: true).pop(); // Tutup bottom sheet
      _loadJadwal();
      unawaited(PushNotificationService.instance.syncSchedulesFromApi(force: true));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.message,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFFBE3455),
          behavior: SnackBarBehavior.floating,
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
        title: Text(
          'Hapus Jadwal?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'Jadwal "${item.namaKegiatan}" akan dihapus permanen dari sistem Posyandu.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: const Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.inter(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBE3455),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await _jadwalService.deleteJadwal(item.id);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? const Color(0xFF16A34A) : const Color(0xFFBE3455),
          behavior: SnackBarBehavior.floating,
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

  List<JadwalItemModel> get _filteredJadwal {
    if (_selectedFilterDate == null) return _daftarJadwal;
    final filterYear = _selectedFilterDate!.year;
    final filterMonth = _selectedFilterDate!.month;
    final filterDay = _selectedFilterDate!.day;

    return _daftarJadwal.where((item) {
      if (item.tanggalRaw.isNotEmpty) {
        try {
          final dt = DateTime.parse(item.tanggalRaw);
          return dt.year == filterYear && dt.month == filterMonth && dt.day == filterDay;
        } catch (_) {}
      }
      return false;
    }).toList();
  }

  bool _hasKegiatanOnDate(DateTime date) {
    return _daftarJadwal.any((item) {
      if (item.tanggalRaw.isNotEmpty) {
        try {
          final dt = DateTime.parse(item.tanggalRaw);
          return dt.year == date.year && dt.month == date.month && dt.day == date.day;
        } catch (_) {}
      }
      return false;
    });
  }

  String _formatBulanTahun(DateTime dt) {
    const namaBulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${namaBulan[dt.month]} ${dt.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAFAF9),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            child: Column(
              children: [
                const KaderHeader(horizontalPadding: 16),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadJadwal,
                    color: const Color(0xFFBE3455),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderTitle(),
                          const SizedBox(height: 14),

                          // Mini Calendar Strip
                          _buildMiniCalendarStrip(),
                          const SizedBox(height: 20),

                          // 1. Daftar Agenda (Card-per-item Clean Native Style)
                          _buildAgendaSection(),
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
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: widget.isNestedInMainNav ? 86 : 0),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryDark, AppColors.primaryStrong],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.38),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _showTambahJadwalModal();
              },
              borderRadius: BorderRadius.circular(24),
              splashColor: Colors.white.withValues(alpha: 0.25),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+ Buat Jadwal',
                      style: AppTextStyles.button.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.isNestedInMainNav
          ? null
          : AppBottomNavBar.kader(
              currentIndex: _selectedNavIndex,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pushReplacementNamed(context, AppRoutes.kaderDashboard);
                } else if (index == 1) {
                  Navigator.pushReplacementNamed(context, AppRoutes.kaderMonitoring);
                } else if (index == 3) {
                  Navigator.pushReplacementNamed(context, AppRoutes.kaderEdukasi);
                } else {
                  setState(() => _selectedNavIndex = index);
                }
              },
            ),
    );
  }

  Widget _buildHeaderTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jadwal Kegiatan',
                style: AppTextStyles.pageTitle,
              ),
              const SizedBox(height: 3),
              Text(
                'Agenda layanan posyandu dan pemantauan balita',
                style: AppTextStyles.pageSubtitle,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: () => showNotifikasiSettingsSheet(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x060F172A),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCalendarStrip() {
    // Menghitung 7 hari dari _currentWeekStart (Senin s/d Minggu)
    final monday = _currentWeekStart.subtract(Duration(days: _currentWeekStart.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final now = DateTime.now();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Navigasi Minggu & Bulan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    size: 16,
                    color: Color(0xFFBE3455),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatBulanTahun(monday),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (_selectedFilterDate != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilterDate = null;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Lihat Semua',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(Icons.chevron_left_rounded, size: 18, color: Color(0xFF64748B)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Baris 7 Hari
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekDays.map((day) {
              const dayNames = ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'];
              final isToday = day.year == now.year && day.month == now.month && day.day == now.day;
              final isSelected = _selectedFilterDate != null &&
                  day.year == _selectedFilterDate!.year &&
                  day.month == _selectedFilterDate!.month &&
                  day.day == _selectedFilterDate!.day;
              final hasEvent = _hasKegiatanOnDate(day);

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedFilterDate = null; // Toggle unselect
                      } else {
                        _selectedFilterDate = day;
                      }
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFBE3455) // Berry Primary Solid untuk tanggal terpilih
                          : (isToday ? const Color(0xFFFFF1F2) : Colors.white), // Soft Rose Tint untuk Hari Ini
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFBE3455)
                            : (isToday ? const Color(0xFFFECDD3) : const Color(0xFFE2E8F0)),
                        width: isToday || isSelected ? 1.4 : 0.8,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFFBE3455).withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          dayNames[day.weekday - 1],
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : (isToday ? const Color(0xFFBE3455) : const Color(0xFF64748B)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? const Color(0xFFBE3455) : const Color(0xFF0F172A)),
                          ),
                        ),
                        const SizedBox(height: 3),
                        // Titik indikator kegiatan
                        Container(
                          width: 4.5,
                          height: 4.5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasEvent
                                ? (isSelected ? Colors.white : const Color(0xFFBE3455))
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaSection() {
    final displayList = _filteredJadwal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section Agenda
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.event_note_rounded,
                        color: AppColors.primaryDark,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedFilterDate != null
                            ? 'Agenda ${_selectedFilterDate!.day} ${_formatBulanTahun(_selectedFilterDate!).split(' ')[0]}'
                            : 'Daftar Agenda',
                        style: AppTextStyles.sectionHeader,
                      ),
                    ],
                  ),
                  if (_selectedFilterDate != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF2F4),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFF0C0CA), width: 0.8),
                      ),
                      child: Text(
                        'Filter Aktif',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFBE3455),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE8EDEE)),
                ),
                child: Text(
                  '${displayList.length} kegiatan',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFBE3455)),
            ),
          )
        else if (displayList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8EDEE)),
            ),
            child: Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDF2F4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.event_busy_rounded,
                      size: 32,
                      color: Color(0xFFBE3455),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _selectedFilterDate != null
                        ? 'Tidak ada kegiatan di tanggal ini'
                        : 'Belum ada jadwal kegiatan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedFilterDate != null
                        ? 'Pilih tanggal lain atau ketuk "Lihat Semua" di kalender.'
                        : 'Tekan tombol "Buat Jadwal" di bawah untuk menambahkan agenda baru.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF94A3B8),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return _buildAgendaItemCard(displayList[index]);
            },
          ),
      ],
    );
  }

  Widget _buildAgendaItemCard(JadwalItemModel item) {
    final isSelesai = item.status == 'Selesai';
    final isHariIni = item.status == 'Hari Ini';

    // Badge styling klinis profesional
    final Color statusTextColor = isHariIni
        ? const Color(0xFFBE3455)
        : (isSelesai ? const Color(0xFF047857) : const Color(0xFF475569));
    final Color statusBgColor = isHariIni
        ? const Color(0xFFFFF1F2)
        : (isSelesai ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9));
    final Color statusBorderColor = isHariIni
        ? const Color(0xFFFECDD3)
        : (isSelesai ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHariIni ? const Color(0xFFBE3455) : const Color(0xFFE2E8F0),
          width: isHariIni ? 1.4 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Box Tanggal Modern Clinical (Sharp, High-Contrast & Elegant)
              Container(
                width: 54,
                height: 56,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isHariIni ? const Color(0xFFBE3455) : const Color(0xFFCBD5E1),
                    width: isHariIni ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isHariIni ? const Color(0x1FBE3455) : const Color(0x08000000),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top header strip bulan
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      color: isHariIni
                          ? const Color(0xFFBE3455)
                          : (isSelesai ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                      alignment: Alignment.center,
                      child: Text(
                        _getMonthAbbr(item),
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Body angka tanggal
                    Expanded(
                      child: Center(
                        child: Text(
                          _getDayNumber(item),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isHariIni
                                ? const Color(0xFFBE3455)
                                : (isSelesai ? const Color(0xFF94A3B8) : const Color(0xFF334155)),
                            height: 1.0,
                          ),
                        ),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.namaKegiatan,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isSelesai ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: statusBorderColor, width: 0.8),
                          ),
                          child: Text(
                            item.status,
                            style: GoogleFonts.inter(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: statusTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Info Waktu & Lokasi
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.tanggalFormatted} â€¢ ${item.waktuLabel}',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                    if (item.lokasi.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.lokasi,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Keterangan jika ada
                    if (item.keterangan != null && item.keterangan!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          item.keterangan!.trim(),
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            color: const Color(0xFF64748B),
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Tombol Delete
              InkWell(
                onTap: () => _konfirmasiHapus(item),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 15,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Modal Bottom Sheet Form Tambah Jadwal Baru
  void _showTambahJadwalModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag Indicator Bar
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        // Header Modal
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDF2F4),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFF0C0CA), width: 0.8),
                              ),
                              child: const Icon(
                                Icons.event_available_rounded,
                                color: Color(0xFFBE3455),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Buat Jadwal Baru',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  Text(
                                    'Lengkapi rincian kegiatan posyandu',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 22),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(height: 1, color: Color(0xFFE8EDEE)),
                        const SizedBox(height: 16),

                        // Form Fields
                        _buildFieldLabel('Nama/Jenis Kegiatan', isRequired: true),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _namaKegiatanController,
                          style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A)),
                          decoration: _inputDecoration(
                            hint: 'Misal: Posyandu Balita Melati',
                            icon: Icons.event_note_rounded,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama kegiatan tidak boleh kosong'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        _buildFieldLabel('Tanggal Pelaksanaan', isRequired: true),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () async {
                            await _selectDate(context);
                            setModalState(() {});
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: IgnorePointer(
                            child: TextFormField(
                              controller: _tanggalController,
                              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A)),
                              decoration: _inputDecoration(
                                hint: 'Pilih tanggal kegiatan',
                                icon: Icons.calendar_today_rounded,
                              ).copyWith(
                                suffixIcon: const Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Tanggal kegiatan wajib dipilih'
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Jam Mulai'),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () async {
                                      await _selectTime(_waktuMulaiController);
                                      setModalState(() {});
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: IgnorePointer(
                                      child: TextFormField(
                                        controller: _waktuMulaiController,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        decoration: _inputDecoration(
                                          hint: '08:00',
                                          icon: Icons.access_time_rounded,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Jam Selesai'),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () async {
                                      await _selectTime(_waktuSelesaiController);
                                      setModalState(() {});
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: IgnorePointer(
                                      child: TextFormField(
                                        controller: _waktuSelesaiController,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        decoration: _inputDecoration(
                                          hint: '11:30',
                                          icon: Icons.access_time_rounded,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        _buildFieldLabel('Lokasi Pelaksanaan', isRequired: true),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _lokasiController,
                          style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A)),
                          decoration: _inputDecoration(
                            hint: 'Misal: Balai RW 02 (Default: Posyandu)',
                            icon: Icons.location_on_outlined,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Lokasi kegiatan wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        _buildFieldLabel('Keterangan / Catatan Kader (Opsional)'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _keteranganController,
                          maxLines: 2,
                          style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A)),
                          decoration: _inputDecoration(
                            hint: 'Catatan peralatan, target sasaran balita, dsb.',
                            icon: Icons.notes_rounded,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  _namaKegiatanController.clear();
                                  _tanggalController.clear();
                                  _lokasiController.clear();
                                  _keteranganController.clear();
                                  _selectedDateApi = '';
                                  Navigator.pop(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Batal',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _isSubmitting
                                    ? null
                                    : () async {
                                        setModalState(() => _isSubmitting = true);
                                        await _submitJadwal();
                                        if (mounted) {
                                          setModalState(() => _isSubmitting = false);
                                        }
                                      },
                                icon: _isSubmitting
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.check_circle_rounded, size: 16),
                                label: Text(
                                  _isSubmitting ? 'Menyimpan...' : 'Simpan Jadwal',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFBE3455),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFieldLabel(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          Text(
            '*',
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFBE3455),
            ),
          ),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFFBE3455)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBE3455), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.red),
      ),
    );
  }
}
