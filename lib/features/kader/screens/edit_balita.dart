import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/kader/widgets/balita_form_sections.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

class EditBalitaScreen extends StatefulWidget {
  final String balitaId;
  final BalitaMonitoringItem? initialItem;

  const EditBalitaScreen({
    super.key,
    required this.balitaId,
    this.initialItem,
  });

  @override
  State<EditBalitaScreen> createState() => _EditBalitaScreenState();
}

class _EditBalitaScreenState extends State<EditBalitaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _ortuSearchController = TextEditingController();
  final _tanggalLahirController = TextEditingController();

  String? _selectedGender;
  DateTime? _selectedDate;

  Map<String, String>? _selectedOrtu;
  bool _showOrtuDropdown = false;

  List<Map<String, String>> _ortuList = [];
  List<Map<String, String>> _filteredOrtuList = [];
  bool _isLoadingOrtu = false;
  bool _isLoadingBalita = false;
  bool _isSubmitting = false;

  File? _selectedImage;
  String? _existingPhotoUrl;
  bool _removeExistingPhoto = false;

  @override
  void initState() {
    super.initState();
    _initPrefillFromInitialItem();
    _loadBalitaDetail();
    _loadOrtuList();
    _ortuSearchController.addListener(_filterOrtu);
    _nikController.addListener(() => setState(() {}));
    _namaController.addListener(() => setState(() {}));
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _selectedImage = File(picked.path);
          _removeExistingPhoto = false;
        });
      }
    } catch (_) {}
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Pilih Sumber Foto Balita',
                style: AppTextStyles.bodySemiBold.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.camera_alt_outlined, color: AppColors.primaryDark),
                ),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.photo_library_outlined, color: AppColors.primaryDark),
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _ortuSearchController.dispose();
    _tanggalLahirController.dispose();
    super.dispose();
  }

  void _initPrefillFromInitialItem() {
    final item = widget.initialItem;
    if (item != null) {
      _namaController.text = item.nama;
      _nikController.text = item.nik;
      _selectedGender = item.jenisKelamin.toUpperCase() == 'P' ? 'P' : 'L';
      if (item.photoUrl != null && !item.photoUrl!.contains('ui-avatars.com')) {
        _existingPhotoUrl = item.photoUrl;
      }
    }
  }

  Future<void> _loadBalitaDetail() async {
    setState(() => _isLoadingBalita = true);
    try {
      final token = AuthService.currentToken;
      final response = await http.get(
        Uri.parse('${ApiConfig.balita}/${widget.balitaId}'),
        headers: ApiConfig.headers(token: token),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          final data = body['data'] as Map<String, dynamic>;
          _populateDataFromApi(data);
        }
      }
    } catch (_) {
      // Jika offline, gunakan data initial
    } finally {
      if (mounted) setState(() => _isLoadingBalita = false);
    }
  }

  void _populateDataFromApi(Map<String, dynamic> data) {
    if (!mounted) return;
    setState(() {
      _namaController.text = (data['nama'] ?? '').toString();
      _nikController.text = (data['nik'] ?? '').toString();
      _selectedGender = (data['jenis_kelamin'] ?? 'L').toString().toUpperCase();

      final tglRaw = (data['tanggal_lahir'] ?? '').toString();
      if (tglRaw.isNotEmpty) {
        try {
          final parsed = DateTime.parse(tglRaw);
          _selectedDate = parsed;
          _tanggalLahirController.text =
              '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
        } catch (_) {}
      }

      final ot = data['orang_tua'] as Map<String, dynamic>?;
      if (ot != null) {
        _selectedOrtu = {
          'id': ot['id'].toString(),
          'nama': ot['nama']?.toString() ?? '',
          'nik': ot['nik']?.toString() ?? '',
          'hubungan': ot['hubungan_dengan_balita']?.toString() ?? '',
          'no_hp': ot['no_hp']?.toString() ?? '',
          'alamat': (ot['alamat'] ?? data['alamat'])?.toString() ?? '',
        };
      }

      final rawFoto =
          (data['foto_profil_url'] ?? data['foto_profil'] ?? '').toString().trim();
      if (rawFoto.isNotEmpty && !rawFoto.contains('ui-avatars.com')) {
        _existingPhotoUrl = ApiConfig.resolveStorageUrl(rawFoto);
      }
    });
  }

  Future<void> _loadOrtuList() async {
    setState(() => _isLoadingOrtu = true);
    try {
      final token = AuthService.currentToken;
      final response = await http.get(
        Uri.parse(ApiConfig.orangTua),
        headers: ApiConfig.headers(token: token),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> data = body['data'] ?? [];
        if (mounted) {
          setState(() {
            _ortuList = data
                .map<Map<String, String>>(
                  (e) => {
                    'id': e['id'].toString(),
                    'nama': e['nama']?.toString() ?? '',
                    'nik': e['nik']?.toString() ?? '',
                    'hubungan': e['hubungan_dengan_balita']?.toString() ?? '',
                    'no_hp': e['no_hp']?.toString() ?? '',
                    'alamat': e['alamat']?.toString() ?? '',
                  },
                )
                .toList();
            _filteredOrtuList = _ortuList;
          });
        }
      }
    } catch (_) {
      // Abaikan jika gagal
    } finally {
      if (mounted) setState(() => _isLoadingOrtu = false);
    }
  }

  void _filterOrtu() {
    final query = _ortuSearchController.text.toLowerCase();
    setState(() {
      _filteredOrtuList = _ortuList
          .where((o) => (o['nama'] ?? '').toLowerCase().contains(query))
          .toList();
    });
  }

  void _selectOrtu(Map<String, String> ortu) {
    setState(() {
      _selectedOrtu = ortu;
      _showOrtuDropdown = false;
      _ortuSearchController.clear();
    });
  }

  void _resetOrtu() {
    setState(() {
      _selectedOrtu = null;
      _showOrtuDropdown = true;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 6),
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primaryDark,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  String _hitungUsia() {
    if (_selectedDate == null) return '-';
    final now = DateTime.now();
    int bulan =
        (now.year - _selectedDate!.year) * 12 + (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;
    if (bulan < 0) bulan = 0;
    return '$bulan Bulan';
  }

  String _kategoriUsia() {
    if (_selectedDate == null) return '-';
    final now = DateTime.now();
    int bulan =
        (now.year - _selectedDate!.year) * 12 + (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;
    if (bulan < 0) return '-';
    if (bulan <= 24) return 'Baduta (< 2 Tahun)';
    if (bulan <= 60) return 'Balita (< 5 Tahun)';
    return 'Di atas usia balita';
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedOrtu == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih orang tua terlebih dahulu'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih jenis kelamin'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal lahir'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final token = AuthService.currentToken;
      final tanggalLahir =
          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

      final http.Response response;
      if (_selectedImage != null) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${ApiConfig.balita}/${widget.balitaId}'),
        );
        request.headers.addAll({
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });
        request.fields['_method'] = 'PUT';
        request.fields['orang_tua_id'] = _selectedOrtu!['id']!;
        request.fields['nama'] = _namaController.text.trim();
        request.fields['nik'] = _nikController.text.trim();
        request.fields['tanggal_lahir'] = tanggalLahir;
        request.fields['jenis_kelamin'] = _selectedGender!;
        request.files.add(
          await http.MultipartFile.fromPath('foto_profil', _selectedImage!.path),
        );
        final streamed = await request.send();
        response = await http.Response.fromStream(streamed);
      } else {
        response = await http.put(
          Uri.parse('${ApiConfig.balita}/${widget.balitaId}'),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode({
            'orang_tua_id': _selectedOrtu!['id'],
            'nama': _namaController.text.trim(),
            'nik': _nikController.text.trim(),
            'tanggal_lahir': tanggalLahir,
            'jenis_kelamin': _selectedGender,
          }),
        );
      }

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data balita berhasil diperbarui!'),
            backgroundColor: AppColors.green,
          ),
        );
        Navigator.pop(context, true);
      } else if (response.statusCode == 422) {
        final body = jsonDecode(response.body);
        final errors = body['errors'] as Map<String, dynamic>?;
        final firstError = errors?.values.first is List
            ? (errors!.values.first as List).first.toString()
            : body['message']?.toString() ?? 'Validasi gagal';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(firstError), backgroundColor: AppColors.red),
        );
      } else {
        final body = jsonDecode(response.body);
        final msg = body['message']?.toString() ?? 'Gagal memperbarui data';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.red),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal terhubung ke server'),
            backgroundColor: AppColors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            child: Column(
              children: [
                const KaderHeader(horizontalPadding: 16),
                Expanded(
                  child: _isLoadingBalita && widget.initialItem == null
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.primaryDark),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildBreadcrumb(),
                                const SizedBox(height: 16),
                                _buildHeaderTitle(),
                                const SizedBox(height: 20),
                                _buildSection1Identitas(),
                                const SizedBox(height: 16),
                                _buildSection2OrtuDomisili(),
                                const SizedBox(height: 24),
                                _buildBottomActionButtons(),
                                const SizedBox(height: 16),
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
    );
  }

  // ── Breadcrumb ──────────────────────────────────────────────────────────

  Widget _buildBreadcrumb() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155), size: 18),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Monitoring Balita',
                  style: AppTextStyles.captionMedium.copyWith(
                    fontSize: 12.5,
                    color: AppColors.slate500,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('/', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              ),
              Flexible(
                child: Text(
                  'Edit Data Balita',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    fontSize: 12.5,
                    color: AppColors.primaryDark,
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

  Widget _buildHeaderTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ubah Identitas Balita',
          style: AppTextStyles.pageTitle,
        ),
        const SizedBox(height: 3),
        Text(
          'Perbarui identitas balita untuk sinkronisasi KMS digital.',
          style: AppTextStyles.pageSubtitle,
        ),
      ],
    );
  }

  // ── Section 1: Identitas Balita ─────────────────────────────────────────

  Widget _buildSection1Identitas() {
    return _buildSectionContainer(
      title: 'Identitas Balita',
      children: [
        // Foto
        _buildPhotoSection(),
        const SizedBox(height: 16),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        const SizedBox(height: 16),

        // Nama
        _buildFieldLabel(
          'Nama Lengkap Balita',
          isRequired: true,
          trailing: _buildHintTop('Sesuai Dokumen Resmi'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _namaController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Contoh: Muhammad Rayyan Al-Ghifari'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Nama balita wajib diisi';
            if (v.trim().length < 3) return 'Nama minimal 3 karakter';
            return null;
          },
        ),
        const SizedBox(height: 6),
        _buildHintRow('Nama sesuai dengan akta kelahiran atau KK.'),
        const SizedBox(height: 16),

        // NIK
        _buildFieldLabel(
          'NIK Balita',
          isRequired: true,
          trailing: Text(
            '${_nikController.text.length}/16 digit',
            style: AppTextStyles.captionRegular.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nikController,
          keyboardType: TextInputType.number,
          maxLength: 16,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'Masukkan 16 digit NIK balita',
            counterText: '',
            prefixIcon: Icon(Icons.credit_card_outlined),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'NIK wajib diisi';
            if (v.length != 16) return 'NIK harus 16 digit';
            return null;
          },
        ),
        const SizedBox(height: 6),
        _buildHintRow('Bila belum memiliki NIK, gunakan NIK Kepala Keluarga sementara.'),
        const SizedBox(height: 16),

        // Jenis Kelamin
        _buildFieldLabel('Jenis Kelamin', isRequired: true, isRequiredText: 'Wajib diisi'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BalitaGenderButton(
                icon: Icons.male_rounded,
                label: 'Laki-laki',
                isSelected: _selectedGender == 'L',
                onTap: () => setState(() => _selectedGender = 'L'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BalitaGenderButton(
                icon: Icons.female_rounded,
                label: 'Perempuan',
                isSelected: _selectedGender == 'P',
                onTap: () => setState(() => _selectedGender = 'P'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Tanggal Lahir
        _buildFieldLabel('Tanggal Lahir', isRequired: true, isRequiredText: 'Wajib diisi'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _tanggalLahirController,
          readOnly: true,
          decoration: const InputDecoration(
            hintText: 'Pilih tanggal lahir',
            prefixIcon: Icon(Icons.calendar_today_outlined),
          ),
          onTap: _pickDate,
          validator: (v) {
            if (v == null || v.isEmpty) return 'Tanggal lahir wajib diisi';
            return null;
          },
        ),
        const SizedBox(height: 6),
        _buildHintRow('Pilih tanggal lahir sesuai surat keterangan lahir/akta.'),
        const SizedBox(height: 12),

        // Kalkulator Usia
        _buildUsiaCalculator(),
      ],
    );
  }

  Widget _buildUsiaCalculator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Usia Terhitung',
                style: AppTextStyles.captionMedium.copyWith(
                  color: AppColors.slate500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _selectedDate != null ? _hitungUsia() : 'Belum dipilih',
                style: AppTextStyles.bodySemiBold.copyWith(
                  fontSize: 13.5,
                  color: AppColors.judulhalaman,
                ),
              ),
            ],
          ),
          if (_selectedDate != null)
            Text(
              _kategoriUsia(),
              style: AppTextStyles.captionSemiBold.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
        ],
      ),
    );
  }

  // ── Section 2: Orang Tua & Domisili ────────────────────────────────────

  Widget _buildSection2OrtuDomisili() {
    return _buildSectionContainer(
      title: 'Data Orang Tua & Domisili',
      children: [
        _buildFieldLabel('Orang Tua / Wali', isRequired: true),
        const SizedBox(height: 8),

        if (_selectedOrtu == null) ...[
          TextFormField(
            controller: _ortuSearchController,
            decoration: InputDecoration(
              hintText: 'Cari nama orang tua...',
              prefixIcon: _isLoadingOrtu
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.search),
              suffixIcon: _ortuSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _ortuSearchController.clear(),
                    )
                  : null,
            ),
            onTap: () => setState(() => _showOrtuDropdown = true),
          ),
          const SizedBox(height: 8),
          if (_showOrtuDropdown)
            Container(
              constraints: const BoxConstraints(maxHeight: 180),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: _filteredOrtuList.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _isLoadingOrtu ? 'Memuat daftar orang tua...' : 'Tidak ditemukan',
                        style:
                            AppTextStyles.captionRegular.copyWith(color: AppColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: _filteredOrtuList.length,
                      separatorBuilder: (ctx, idx) =>
                          const Divider(height: 1, color: AppColors.borderSoft),
                      itemBuilder: (context, i) {
                        final ortu = _filteredOrtuList[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              ortu['nama']!.isNotEmpty
                                  ? ortu['nama']![0].toUpperCase()
                                  : 'O',
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(ortu['nama']!, style: AppTextStyles.bodyMedium),
                          subtitle: ortu['hubungan']!.isNotEmpty
                              ? Text(ortu['hubungan']!, style: AppTextStyles.captionRegular)
                              : null,
                          onTap: () => _selectOrtu(ortu),
                        );
                      },
                    ),
            ),
        ],

        if (_selectedOrtu != null) _buildSelectedOrtuCard(),
        const SizedBox(height: 16),

        // Preview Alamat Domisili (otomatis mengikuti Orang Tua terpilih)
        _buildFieldLabel('Alamat Domisili (Otomatis dari Orang Tua)'),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  (_selectedOrtu?['alamat']?.trim().isNotEmpty ?? false)
                      ? _selectedOrtu!['alamat']!
                      : 'Pilih orang tua terlebih dahulu untuk menampilkan alamat domisili.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w400,
                    color: (_selectedOrtu?['alamat']?.trim().isNotEmpty ?? false)
                        ? const Color(0xFF1E293B)
                        : AppColors.slate500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        _buildHintRow(
          'Alamat balita otomatis mengikuti alamat domisili pada akun Orang Tua.',
        ),
      ],
    );
  }

  // ── Bottom Action ───────────────────────────────────────────────────────

  Widget _buildBottomActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: _isSubmitting ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Batal',
                style: AppTextStyles.button.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _handleSubmit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                _isSubmitting ? 'Menyimpan...' : 'Simpan Perubahan',
                style: AppTextStyles.button.copyWith(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Shared Helpers ──────────────────────────────────────────────────────

  Widget _buildSectionContainer({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.sectionHeader,
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.borderSoft),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    final String initial = _namaController.text.trim().isNotEmpty
        ? _namaController.text.trim()[0].toUpperCase()
        : 'B';
    final hasPhoto =
        _selectedImage != null || (_existingPhotoUrl != null && !_removeExistingPhoto);

    return Row(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryLight,
            border: Border.all(color: AppColors.primaryDark, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: _selectedImage != null
                ? Image.file(_selectedImage!, width: 72, height: 72, fit: BoxFit.cover)
                : (_existingPhotoUrl != null && !_removeExistingPhoto)
                    ? Image.network(
                        _existingPhotoUrl!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _showImagePickerOptions,
                icon: const Icon(Icons.camera_alt_outlined, size: 16),
                label: Text(
                  hasPhoto ? 'Ubah Foto' : 'Pilih Foto',
                  style: AppTextStyles.button
                      .copyWith(fontSize: 12, color: AppColors.textDark),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textDark,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (hasPhoto)
                TextButton.icon(
                  onPressed: () => setState(() {
                    _selectedImage = null;
                    _removeExistingPhoto = true;
                  }),
                  icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.red),
                  label: Text(
                    'Hapus',
                    style: AppTextStyles.captionSemiBold
                        .copyWith(color: AppColors.red, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(
    String text, {
    bool isRequired = false,
    String? isRequiredText,
    Widget? trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: RichText(
            text: TextSpan(
              style: AppTextStyles.h3.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              children: [
                TextSpan(text: text),
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: Color(0xFFBE3455), fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing,
        ] else if (isRequiredText != null) ...[
          const SizedBox(width: 8),
          Text(
            isRequiredText,
            style: AppTextStyles.captionSemiBold.copyWith(
              color: const Color(0xFFBE3455),
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHintTop(String text) {
    return Text(
      text,
      style: AppTextStyles.captionRegular.copyWith(
        color: AppColors.textMuted,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildHintRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.help_outline, size: 13, color: AppColors.textMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style:
                AppTextStyles.captionRegular.copyWith(color: AppColors.textMuted, height: 1.3),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedOrtuCard() {
    final nama = _selectedOrtu!['nama'] ?? '';
    final parts = nama.split(' ');
    final initials = nama.isNotEmpty
        ? (nama[0].toUpperCase() + (parts.length > 1 ? parts[1][0].toUpperCase() : ''))
        : 'O';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primaryTint,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: AppTextStyles.bodySemiBold),
                    if ((_selectedOrtu!['hubungan'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(_selectedOrtu!['hubungan']!, style: AppTextStyles.captionRegular),
                    ],
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _resetOrtu,
                icon: const Icon(Icons.swap_horiz, size: 14),
                label: Text(
                  'Ganti',
                  style: AppTextStyles.captionSemiBold.copyWith(color: AppColors.primaryDark),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if ((_selectedOrtu!['nik'] ?? '').isNotEmpty)
            Row(
              children: [
                const Icon(Icons.credit_card_outlined, size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('NIK: ${_selectedOrtu!['nik']}', style: AppTextStyles.captionRegular),
              ],
            ),
          if ((_selectedOrtu!['nik'] ?? '').isNotEmpty) const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                (_selectedOrtu!['no_hp'] ?? '').isNotEmpty
                    ? _selectedOrtu!['no_hp']!
                    : '-',
                style: AppTextStyles.captionRegular,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
