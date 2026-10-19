import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/app_text_field.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/kader/widgets/jadwal_rekomendasi_chips.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for TextFormField
  final TextEditingController _namaKegiatanController = TextEditingController(
    text: 'Posyandu Balita & Penimbangan Rutin',
  );
  final TextEditingController _tanggalController = TextEditingController(
    text: '05/15/2025',
  );
  final TextEditingController _waktuMulaiController = TextEditingController(
    text: '08:30 AM',
  );
  final TextEditingController _waktuSelesaiController = TextEditingController(
    text: '11:30 AM',
  );
  final TextEditingController _lokasiController = TextEditingController(
    text: 'Balai Warga RW 03 Dusun Melati, Posko Posyandu Melati',
  );
  final TextEditingController _keteranganController = TextEditingController(
    text:
        'Bawa alat antropometri terstandar (dacin digital & pita LiLA). Ada 4 balita kategori perhatian khusus perlu verifikasi bersama Bidan Dewi.',
  );

  int _selectedNavIndex = 2; // Default tab 'Jadwal'

  // Quick Recommendations list
  final List<String> _rekomendasiCepat = const [
    '+ Posyandu Balita',
    '+ Skrining 2T & Stunting',
    '+ Home Visit',
    '+ Edukasi MP-ASI & PMT',
  ];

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

  // Pick Time helper
  Future<void> _selectTime(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: controller.text.contains('08:30')
          ? const TimeOfDay(hour: 8, minute: 30)
          : const TimeOfDay(hour: 11, minute: 30),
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
        final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
        final minute = picked.minute.toString().padLeft(2, '0');
        final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
        controller.text =
            '${hour.toString().padLeft(2, '0')}:$minute $period';
      });
    }
  }

  // Handle Form Submission
  void _simpanJadwal() {
    if (_formKey.currentState!.validate()) {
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
                'Kegiatan "${_namaKegiatanController.text}" telah ditambahkan dan dikirim ke Bidan Pendamping.',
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
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tombol Kembali (Terpisah dari Header)
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back,
                                size: 16,
                                color: AppColors.textBody,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Kembali',
                                style: AppTextStyles.captionSemiBold.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Page Title
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryDark,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'AGENDA & PELAYANAN POSYANDU',
                            style: AppTextStyles.badge.copyWith(
                              color: AppColors.primaryDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Buat Jadwal Baru',
                        style: AppTextStyles.h1.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tambahkan agenda kegiatan kesehatan rutin, verifikasi balita, dan tentukan bidan pendamping.',
                        style: AppTextStyles.bodyRegular.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 20),

                      // FORM FIELD 1: Nama Kegiatan Pelayanan
                      AppTextField(
                        controller: _namaKegiatanController,
                        label: 'Nama Kegiatan Pelayanan',
                        isRequired: true,
                        isRequiredText: 'Wajib diisi',
                        prefixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama kegiatan tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // Rekomendasi Cepat Chips
                      JadwalRekomendasiChips(
                        items: _rekomendasiCepat,
                        onSelected: (text) {
                          setState(() {
                            _namaKegiatanController.text = text;
                          });
                        },
                      ),
                      const SizedBox(height: 18),

                      // FORM FIELD 2: Tanggal Pelaksanaan
                      AppTextField(
                        controller: _tanggalController,
                        label: 'Tanggal Pelaksanaan',
                        isRequired: true,
                        readOnly: true,
                        onTap: () => _selectDate(context),
                        prefixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Tanggal pelaksanaan wajib dipilih';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // FORM FIELD 3: Waktu Pelaksanaan
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: AppTextStyles.h3.copyWith(fontSize: 13),
                              children: const [
                                TextSpan(text: 'Waktu Pelaksanaan '),
                                TextSpan(
                                  text: '*',
                                  style: TextStyle(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Estimasi: 3 Jam',
                            style: AppTextStyles.captionSemiBold.copyWith(
                              color: AppColors.primaryDark,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _waktuMulaiController,
                              readOnly: true,
                              onTap: () =>
                                  _selectTime(context, _waktuMulaiController),
                              prefixIcon: const Icon(
                                Icons.access_time_outlined,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              controller: _waktuSelesaiController,
                              readOnly: true,
                              onTap: () =>
                                  _selectTime(context, _waktuSelesaiController),
                              prefixIcon: const Icon(
                                Icons.access_time_outlined,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Format Waktu Indonesia Barat (WIB)',
                        style: AppTextStyles.captionRegular,
                      ),
                      const SizedBox(height: 18),

                      // FORM FIELD 4: Lokasi / Tempat Pelaksanaan
                      AppTextField(
                        controller: _lokasiController,
                        label: 'Lokasi / Tempat Pelaksanaan',
                        isRequired: true,
                        isRequiredText: 'Fasilitas Desa',
                        helperText:
                            'Tentukan lokasi posyandu, balai desa, atau sasaran kunjungan binaan.',
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Lokasi pelaksanaan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // FORM FIELD 5: Keterangan (Opsional)
                      AppTextField(
                        controller: _keteranganController,
                        label: 'Keterangan (Opsional)',
                        isRequired: false,
                        maxLines: 4,
                        minLines: 3,
                        helperText:
                            'Catatan ini otomatis tampil di lembar rangkuman kegiatan bidan.',
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons: Batal & Simpan & Jadwalkan
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.card,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side:
                                    const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _namaKegiatanController.clear();
                                  _tanggalController.clear();
                                  _waktuMulaiController.clear();
                                  _waktuSelesaiController.clear();
                                  _lokasiController.clear();
                                  _keteranganController.clear();
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('Formulir telah dikosongkan.'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Text(
                                'Batal',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryDark,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _simpanJadwal,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.calendar_month_outlined,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Simpan & Jadwalkan',
                                    style: AppTextStyles.button,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
            Navigator.pop(context);
          } else {
            setState(() {
              _selectedNavIndex = index;
            });
          }
        },
      ),
    );
  }
}
