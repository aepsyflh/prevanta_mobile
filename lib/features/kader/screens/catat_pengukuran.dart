import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/kader/models/pengukuran_options.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/service/pengukuran_form_service.dart';

/// Menyediakan formulir untuk mencatat antropometri dan layanan balita.
class CatatPengukuranPage extends StatefulWidget {
  final ProfilBalita profil;
  final PengukuranFormService? service;

  /// Membuat halaman input dengan profil balita yang sedang dipantau.
  const CatatPengukuranPage({
    super.key,
    required this.profil,
    this.service,
  });

  /// Membuat state untuk mengelola form dan proses penyimpanan.
  @override
  State<CatatPengukuranPage> createState() => _CatatPengukuranPageState();
}

/// Mengelola input, pilihan layanan, validasi, dan penyimpanan pengukuran.
class _CatatPengukuranPageState extends State<CatatPengukuranPage> {
  final _formKey = GlobalKey<FormState>();
  late final PengukuranFormService _service;
  final _beratController = TextEditingController();
  final _tinggiController = TextEditingController();
  final _lilaController = TextEditingController();
  final _kepalaController = TextEditingController();
  late final Future<PengukuranOptions> _optionsFuture;
  DateTime? _selectedDate;
  int? _imunisasiId;
  int? _vitaminId;
  bool _isSaving = false;

  /// Memuat pilihan imunisasi dan vitamin saat halaman form dibuka.
  @override
  void initState() {
    super.initState();
    _service = widget.service ?? PengukuranFormService();
    _optionsFuture = _service.getOptions(widget.profil.id).then((options) {
      _selectedDate ??= _resolveInitialDate(options);
      return options;
    });
  }

  /// Melepas controller teks ketika halaman form ditutup.
  @override
  void dispose() {
    _beratController.dispose();
    _tinggiController.dispose();
    _lilaController.dispose();
    _kepalaController.dispose();
    super.dispose();
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _resolveMinDate(PengukuranOptions options) {
    final fromApi = _tryParseDate(options.tanggalMinimal);
    if (fromApi != null) return _dateOnly(fromApi);

    final fromProfil = _tryParseDate(widget.profil.tanggalLahir);
    if (fromProfil != null) return _dateOnly(fromProfil);

    final now = _dateOnly(DateTime.now());
    return DateTime(now.year - 5, now.month, now.day);
  }

  DateTime _resolveMaxDate(PengukuranOptions options, DateTime minDate) {
    final fromApi = _tryParseDate(options.tanggalMaksimal);
    final today = _dateOnly(
      _tryParseDate(options.tanggalPengukuran) ?? DateTime.now(),
    );
    final fiveYearsLimit = _dateOnly(
      DateTime(minDate.year + 5, minDate.month, minDate.day),
    );
    final computedMax = fromApi != null
        ? _dateOnly(fromApi)
        : (fiveYearsLimit.isBefore(today) ? fiveYearsLimit : today);
    return computedMax.isBefore(minDate) ? minDate : computedMax;
  }

  DateTime _resolveInitialDate(PengukuranOptions options) {
    final minDate = _resolveMinDate(options);
    final maxDate = _resolveMaxDate(options, minDate);
    final rawDefault = _tryParseDate(options.tanggalPengukuran);
    final candidate = _dateOnly(rawDefault ?? DateTime.now());
    if (candidate.isBefore(minDate)) return minDate;
    if (candidate.isAfter(maxDate)) return maxDate;
    return candidate;
  }

  DateTime _effectiveSelectedDate(PengukuranOptions options) =>
      _selectedDate ?? _resolveInitialDate(options);

  Future<void> _pickMeasurementDate(PengukuranOptions options) async {
    final minDate = _resolveMinDate(options);
    final maxDate = _resolveMaxDate(options, minDate);
    var current = _effectiveSelectedDate(options);
    if (current.isBefore(minDate)) current = minDate;
    if (current.isAfter(maxDate)) current = maxDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: minDate,
      lastDate: maxDate,
      helpText: 'Pilih Tanggal Pengukuran',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.primaryDark,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _selectedDate = _dateOnly(picked));
    }
  }

  /// Memvalidasi form, mengirim pengukuran, lalu mengembalikan hasil ke profil.
  Future<void> _save(PengukuranOptions options) async {
    if (!_formKey.currentState!.validate()) return;

    final selectedDate = _effectiveSelectedDate(options);
    final minDate = _resolveMinDate(options);
    final maxDate = _resolveMaxDate(options, minDate);

    if (selectedDate.isBefore(minDate)) {
      _showMessage(
        'Tanggal pengukuran tidak boleh sebelum tanggal lahir balita.',
      );
      return;
    }
    if (selectedDate.isAfter(maxDate)) {
      _showMessage(
        'Tanggal pengukuran tidak boleh melewati hari ini atau batas usia balita 5 tahun.',
      );
      return;
    }
    if (options.isMonthRecorded(selectedDate)) {
      _showMessage(
        'Pengukuran balita pada bulan ${_monthYearLabel(selectedDate)} sudah pernah dicatat.',
      );
      return;
    }

    // Aktifkan indikator simpan dan nonaktifkan aksi ganda selama permintaan.
    setState(() => _isSaving = true);
    try {
      await _service.simpan(
        balitaId: widget.profil.id,
        tanggalPengukuran: _formatIsoDate(selectedDate),
        berat: _beratController.text,
        tinggi: _tinggiController.text,
        lila: _lilaController.text,
        lingkarKepala: _kepalaController.text,
        imunisasiId: _imunisasiId,
        vitaminId: _vitaminId,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      // The profile screen refreshes its data after this page returns true.
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      // Pulihkan tombol simpan hanya saat state halaman masih tersedia.
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Menampilkan kesalahan penyimpanan melalui SnackBar.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.red),
    );
  }

  /// Menyusun halaman, status pemuatan opsi, dan tombol aksi bawah.
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: FutureBuilder<PengukuranOptions>(
              future: _optionsFuture,
              // Tampilkan loading, pesan gagal, atau formulir sesuai hasil request.
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryDark,
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return _buildError(
                    snapshot.error?.toString().replaceFirst(
                          'Exception: ',
                          '',
                        ) ??
                        'Form pengukuran gagal dimuat.',
                  );
                }
                return _buildForm(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: FutureBuilder<PengukuranOptions>(
        future: _optionsFuture,
        // Aktifkan tombol simpan hanya jika data dan batas form memenuhi syarat.
        builder: (context, snapshot) {
          final options = snapshot.data;
          final bool isBlocked;
          if (options == null) {
            isBlocked = true;
          } else {
            final selectedDate = _effectiveSelectedDate(options);
            final minDate = _resolveMinDate(options);
            final maxDate = _resolveMaxDate(options, minDate);
            isBlocked = options.isMonthRecorded(selectedDate) ||
                selectedDate.isBefore(minDate) ||
                selectedDate.isAfter(maxDate);
          }

          return _buildActions(
            options: options,
            isDisabled: isBlocked,
          );
        },
      ),
    ),
  );

  /// Menampilkan navigasi kembali dan kode balita di bagian atas formulir.
  Widget _buildTopBar() => Container(
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: Colors.white,
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              // Kembali ke profil tanpa menyimpan perubahan formulir.
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.chevron_left, size: 20),
              label: const Text(
                'Kembali ke Profil Balita',
                overflow: TextOverflow.ellipsis,
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          widget.profil.kode,
          style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
        ),
      ],
    ),
  );

  /// Menyusun bidang antropometri dan pilihan layanan yang tersedia.
  Widget _buildForm(PengukuranOptions options) {
    final selectedDate = _effectiveSelectedDate(options);
    final minDate = _resolveMinDate(options);
    final maxDate = _resolveMaxDate(options, minDate);
    final isSelectedMonthRecorded = options.isMonthRecorded(selectedDate);
    final isDateOutOfBounds =
        selectedDate.isBefore(minDate) || selectedDate.isAfter(maxDate);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          _buildChildCard(),
          const SizedBox(height: 14),
          _buildInfoBanner(),
          const SizedBox(height: 14),
          _buildDatePickerCard(
            options: options,
            selectedDate: selectedDate,
            isMonthRecorded: isSelectedMonthRecorded,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Pengukuran Antropometri *',
                  style: AppTextStyles.h3.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _tag('Wajib Diisi', AppColors.redTint, AppColors.red),
            ],
          ),
          const SizedBox(height: 10),
          _NumberField(
            title: 'Berat Badan (BB)',
            icon: Icons.monitor_weight_outlined,
            unit: 'kg',
            controller: _beratController,
            min: 0.9,
            max: 30,
            helper: 'Rentang yang diperbolehkan: 0,9–30 kg.',
            validatorMessage: 'Berat badan harus antara 0,9 sampai 30 kg.',
          ),
          const SizedBox(height: 10),
          _NumberField(
            title: 'Tinggi / Panjang (TB/PB)',
            icon: Icons.straighten_rounded,
            unit: 'cm',
            controller: _tinggiController,
            min: 35,
            max: 130,
            helper:
                'Pastikan posisi ukur sesuai usia dan alat ukur tegak lurus.',
            validatorMessage:
                'Tinggi atau panjang badan harus antara 35 sampai 130 cm.',
          ),
          const SizedBox(height: 10),
          _NumberField(
            title: 'Lingkar Lengan (LiLA)',
            icon: Icons.accessibility_new_rounded,
            unit: 'cm',
            controller: _lilaController,
            min: 5,
            max: 25,
            helper: 'Masukkan hasil pengukuran pita LiLA dalam sentimeter.',
            validatorMessage: 'LiLA harus antara 5 sampai 25 cm.',
          ),
          const SizedBox(height: 10),
          _NumberField(
            title: 'Lingkar Kepala (LK)',
            icon: Icons.circle_outlined,
            unit: 'cm',
            controller: _kepalaController,
            min: 20,
            max: 60,
            helper:
                'Ukur melingkar di atas dahi dan bagian kepala paling menonjol.',
            validatorMessage: 'Lingkar kepala harus antara 20 sampai 60 cm.',
          ),
          const SizedBox(height: 16),
          _buildServiceSection(
            title: 'Imunisasi Hari Ini',
            subtitle: 'Opsional',
            values: options.imunisasi,
            selectedId: _imunisasiId,
            // Simpan pilihan imunisasi agar ikut dikirim bersama pengukuran.
            onChanged: (value) => setState(() => _imunisasiId = value),
            emptyLabel: 'Tidak ada pilihan imunisasi',
            icon: Icons.vaccines_outlined,
          ),
          const SizedBox(height: 14),
          _buildServiceSection(
            title: 'Vitamin & Suplementasi',
            subtitle: 'Opsional',
            values: options.vitamin,
            selectedId: _vitaminId,
            // Simpan pilihan vitamin agar ikut dikirim bersama pengukuran.
            onChanged: (value) => setState(() => _vitaminId = value),
            emptyLabel: 'Tidak ada pilihan vitamin',
            icon: Icons.medication_outlined,
          ),
          const SizedBox(height: 16),
          if (isSelectedMonthRecorded)
            _notice(
              'Pengukuran balita pada bulan ${_monthYearLabel(selectedDate)} sudah tercatat. Pilih tanggal di bulan lain karena pengukuran hanya dapat dicatat satu kali dalam sebulan.',
              AppColors.redTint,
              AppColors.red,
              Icons.info_outline,
            )
          else if (isDateOutOfBounds)
            _notice(
              'Tanggal pengukuran tidak boleh sebelum tanggal lahir balita atau melewati hari ini / batas usia 5 tahun.',
              AppColors.redTint,
              AppColors.red,
              Icons.info_outline,
            )
          else
            _notice(
              'Data pengukuran akan disimpan ke KMS digital balita. Z-Score dihitung otomatis dan hasil akan tampil setelah diverifikasi oleh Bidan.',
              AppColors.amberTint,
              AppColors.amber,
              Icons.info_outline,
            ),
        ],
      ),
    );
  }

  /// Menampilkan pemilih tanggal pengukuran yang selaras dengan versi website.
  Widget _buildDatePickerCard({
    required PengukuranOptions options,
    required DateTime selectedDate,
    required bool isMonthRecorded,
  }) => Container(
    padding: const EdgeInsets.all(12),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Tanggal Pengukuran *',
                style: AppTextStyles.captionSemiBold.copyWith(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _tag('Wajib Diisi', AppColors.redTint, AppColors.red),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Boleh diubah untuk mencatat hasil pengukuran sebelumnya.',
          style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        InkWell(
          key: const ValueKey('tanggal_pengukuran_picker'),
          onTap: _isSaving ? null : () => _pickMeasurementDate(options),
          borderRadius: BorderRadius.circular(9),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FB),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: isMonthRecorded ? AppColors.red : AppColors.borderSoft,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 17,
                  color: isMonthRecorded ? AppColors.red : AppColors.primaryDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _formatDisplayDate(selectedDate),
                    style: AppTextStyles.bodySemiBold.copyWith(fontSize: 13.5),
                  ),
                ),
                const Icon(
                  Icons.edit_calendar_outlined,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  /// Menampilkan identitas dan usia balita yang sedang diukur.
  Widget _buildChildCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: _cardDecoration(),
    child: Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primaryLight,
          child: Icon(
            widget.profil.jenisKelamin.toUpperCase().startsWith('L')
                ? Icons.boy_rounded
                : Icons.girl_rounded,
            color: AppColors.primaryDark,
            size: 30,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.profil.nama,
                style: AppTextStyles.bodySemiBold.copyWith(fontSize: 13),
              ),
              Text(
                '${_ageLabel(widget.profil.usiaBulan)} • ${widget.profil.kode}',
                style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
              ),
              Text(
                'NIK: ${widget.profil.nik}',
                style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// Menampilkan pengingat singkat untuk pencatatan antropometri.
  Widget _buildInfoBanner() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5F6),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.redBorder),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.assignment_outlined,
          color: AppColors.primaryDark,
          size: 20,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi Pelayanan & Antropometri',
                style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12),
              ),
              Text(
                'Lengkapi hasil pengukuran dengan teliti. Z-score dihitung otomatis dan menunggu verifikasi bidan.',
                style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// Membuat dropdown layanan opsional dari pilihan API.
  Widget _buildServiceSection({
    required String title,
    required String subtitle,
    required List<PengukuranOption> values,
    required int? selectedId,
    required ValueChanged<int?> onChanged,
    required String emptyLabel,
    required IconData icon,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12)),
          Text(
            subtitle,
            style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
          ),
        ],
      ),
      const SizedBox(height: 7),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: _cardDecoration(),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: selectedId,
            isExpanded: true,
            hint: Row(
              children: [
                Icon(icon, size: 17, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Text(emptyLabel, style: AppTextStyles.captionRegular),
              ],
            ),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(
                  'Tidak diberikan',
                  style: AppTextStyles.captionRegular,
                ),
              ),
              ...values.map(
                // Ubah setiap jenis layanan menjadi item yang dapat dipilih.
                (item) => DropdownMenuItem<int?>(
                  value: item.id,
                  child: Text(
                    item.nama,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.captionMedium,
                  ),
                ),
              ),
            ],
            onChanged: values.isEmpty ? null : onChanged,
          ),
        ),
      ),
    ],
  );

  /// Menyusun tombol batal dan simpan di area bawah halaman.
  Widget _buildActions({
    required PengukuranOptions? options,
    required bool isDisabled,
  }) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.borderSoft)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 1,
          child: OutlinedButton(
            // Tutup halaman saat kader membatalkan input.
            onPressed: _isSaving ? null : () => Navigator.maybePop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textBody,
              side: BorderSide.none,
              backgroundColor: const Color(0xFFF1F4F7),
            ),
            child: const Text('Batal'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: FilledButton.icon(
            // Kirim form hanya jika data tersedia dan tidak sedang disimpan.
            onPressed: _isSaving || isDisabled || options == null
                ? null
                : () => _save(options),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
            ),
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_alt_rounded, size: 16),
            label: Text(_isSaving ? 'Menyimpan...' : 'Simpan & Catat'),
          ),
        ),
      ],
    ),
  );

  /// Menampilkan kegagalan memuat opsi dan aksi kembali ke profil.
  Widget _buildError(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyRegular,
          ),
          const SizedBox(height: 12),
          TextButton(
            // Kembali ke profil jika opsi formulir tidak dapat dimuat.
            onPressed: () => Navigator.maybePop(context),
            child: const Text('Kembali'),
          ),
        ],
      ),
    ),
  );

  /// Membuat badge kecil untuk menandai kewajiban pengisian.
  Widget _tag(String text, Color background, Color foreground) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      text,
      style: AppTextStyles.captionSemiBold.copyWith(
        fontSize: 9,
        color: foreground,
      ),
    ),
  );

  /// Menampilkan pesan validasi usia atau informasi penyimpanan KMS.
  Widget _notice(
    String text,
    Color background,
    Color foreground,
    IconData icon,
  ) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: background,
      border: Border.all(color: foreground.withValues(alpha: .4)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: foreground),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.captionRegular.copyWith(
              color: foreground,
              fontSize: 10,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Menampilkan input angka dengan batas dan validasi khusus antropometri.
class _NumberField extends StatelessWidget {
  final String title;
  final IconData icon;
  final String unit;
  final TextEditingController controller;
  final double min;
  final double max;
  final String helper;
  final String validatorMessage;

  /// Membuat bidang angka dengan satuan, batas, dan pesan bantu.
  const _NumberField({
    required this.title,
    required this.icon,
    required this.unit,
    required this.controller,
    required this.min,
    required this.max,
    required this.helper,
    required this.validatorMessage,
  });

  /// Memeriksa format angka serta rentang nilai yang diizinkan.
  String? _validate(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return '$title wajib diisi.';
    if (!RegExp(r'^\d+(?:[.,]\d{1,2})?$').hasMatch(raw)) {
      return 'Masukkan angka yang benar, maksimal 2 angka di belakang koma.';
    }
    final number = double.tryParse(raw.replaceAll(',', '.'));
    if (number == null) return 'Masukkan angka yang benar.';
    if (number < min || number > max) return validatorMessage;
    return null;
  }

  /// Menampilkan input teks, batas nilai, dan kesalahan validasi.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textBody),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.captionSemiBold.copyWith(fontSize: 11),
              ),
            ),
            Text(
              'Batas: $min–$max $unit',
              style: AppTextStyles.captionRegular.copyWith(fontSize: 9),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          validator: _validate,
          style: AppTextStyles.bodySemiBold.copyWith(fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF7F9FB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 10,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _UnitBadge(unit: unit),
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 42,
              minHeight: 36,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.borderSoft),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.borderSoft),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.primaryDark),
            ),
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          helper,
          style: AppTextStyles.captionRegular.copyWith(
            fontSize: 9,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    ),
  );
}

/// Menampilkan satuan pengukuran di sisi bidang input angka.
class _UnitBadge extends StatelessWidget {
  final String unit;
  /// Membuat badge untuk satuan nilai yang sedang dimasukkan.
  const _UnitBadge({required this.unit});

  /// Menggambar badge satuan dengan warna utama aplikasi.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.primaryDark,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      unit,
      style: AppTextStyles.captionSemiBold.copyWith(
        color: Colors.white,
        fontSize: 10,
      ),
    ),
  );
}

/// Menyediakan dekorasi dasar yang konsisten untuk kartu formulir.
BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: AppColors.borderSoft),
);

/// Memformat umur balita dari jumlah bulan ke label tahun dan bulan.
String _ageLabel(int months) => months >= 12
    ? '${months ~/ 12} Tahun${months % 12 == 0 ? '' : ' ${months % 12} Bulan'}'
    : '$months Bulan';

const List<String> _namaBulanIndonesia = [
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

const Map<String, int> _bulanLookup = {
  'jan': 1,
  'januari': 1,
  'feb': 2,
  'februari': 2,
  'mar': 3,
  'maret': 3,
  'apr': 4,
  'april': 4,
  'mei': 5,
  'may': 5,
  'jun': 6,
  'juni': 6,
  'jul': 7,
  'juli': 7,
  'agu': 8,
  'agt': 8,
  'agustus': 8,
  'aug': 8,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'okt': 10,
  'oktober': 10,
  'oct': 10,
  'nov': 11,
  'november': 11,
  'des': 12,
  'desember': 12,
  'dec': 12,
};

DateTime? _tryParseDate(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed == '-') return null;

  final iso = DateTime.tryParse(trimmed);
  if (iso != null) return iso;

  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length == 3) {
    final day = int.tryParse(parts[0]);
    final month = _bulanLookup[parts[1].toLowerCase()];
    final year = int.tryParse(parts[2]);
    if (day != null && month != null && year != null) {
      return DateTime(year, month, day);
    }
  }
  return null;
}

String _formatIsoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _formatDisplayDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_namaBulanIndonesia[date.month - 1]} ${date.year}';

String _monthYearLabel(DateTime date) =>
    '${_namaBulanIndonesia[date.month - 1]} ${date.year}';
