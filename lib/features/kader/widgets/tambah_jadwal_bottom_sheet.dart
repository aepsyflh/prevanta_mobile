import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/kader/service/jadwal_service.dart';

/// Modal Bottom Sheet Form untuk menambah kegiatan Posyandu baru secara profesional.
class TambahJadwalBottomSheet extends StatefulWidget {
  final VoidCallback onSuccess;

  const TambahJadwalBottomSheet({
    super.key,
    required this.onSuccess,
  });

  static Future<void> show(BuildContext context, {required VoidCallback onSuccess}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TambahJadwalBottomSheet(onSuccess: onSuccess),
    );
  }

  @override
  State<TambahJadwalBottomSheet> createState() => _TambahJadwalBottomSheetState();
}

class _TambahJadwalBottomSheetState extends State<TambahJadwalBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaKegiatanController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  final JadwalService _jadwalService = JadwalService();
  bool _isSubmitting = false;
  String _selectedDateApi = '';

  @override
  void dispose() {
    _namaKegiatanController.dispose();
    _tanggalController.dispose();
    _lokasiController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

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
      Navigator.pop(context);
      widget.onSuccess();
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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TAMBAH KEGIATAN',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFBE3455),
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Buat Jadwal Baru',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF8FAFC),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Jadwalkan kegiatan Posyandu, penimbangan, atau imunisasi balita.',
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE8EDEE)),
          const SizedBox(height: 16),

          // Form fields (Scrollable inside sheet)
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Kegiatan
                    _buildLabel('Nama/Jenis Kegiatan', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _namaKegiatanController,
                      style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                      decoration: _inputDecoration(
                        hint: 'Contoh: Posyandu Balita & Penimbangan Rutin',
                        icon: Icons.event_note_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Nama kegiatan wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Tanggal Pelaksanaan
                    _buildLabel('Tanggal Pelaksanaan', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _tanggalController,
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                      decoration: _inputDecoration(
                        hint: 'Pilih tanggal pelaksanaan',
                        icon: Icons.calendar_today_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Tanggal wajib dipilih';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Lokasi Kegiatan
                    _buildLabel('Lokasi Pelaksanaan', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _lokasiController,
                      style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                      decoration: _inputDecoration(
                        hint: 'Contoh: Balai RW 03 / Posyandu Melati',
                        icon: Icons.location_on_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Lokasi kegiatan wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Keterangan Tambahan
                    _buildLabel('Keterangan / Catatan Kader (Opsional)'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _keteranganController,
                      maxLines: 2,
                      style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                      decoration: _inputDecoration(
                        hint: 'Bawa KMS/Buku KIA, target 45 balita hadir...',
                        icon: Icons.notes_rounded,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Submit
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _submitJadwal,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(
                          _isSubmitting ? 'Menyimpan...' : 'Simpan Jadwal',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBE3455),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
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
