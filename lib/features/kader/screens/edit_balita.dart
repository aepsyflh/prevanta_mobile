import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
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
  final _alamatController = TextEditingController();
  final _ortuSearchController = TextEditingController();
  final _tanggalLahirController = TextEditingController();

  String? _selectedGender;
  DateTime? _selectedDate;
  bool _sameAddress = false;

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
    _alamatController.dispose();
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

  /// Ambil detail balita dari API untuk mendapatkan data lengkap (alamat & orang tua)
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
      // Jika offline atau gagal, gunakan data initial yang sudah ada
    } finally {
      if (mounted) setState(() => _isLoadingBalita = false);
    }
  }

  void _populateDataFromApi(Map<String, dynamic> data) {
    if (!mounted) return;
    setState(() {
      _namaController.text = (data['nama'] ?? '').toString();
      _nikController.text = (data['nik'] ?? '').toString();
      _alamatController.text = (data['alamat'] ?? '').toString();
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
        };
      }

      final rawFoto = (data['foto_profil_url'] ?? data['foto_profil'] ?? '').toString().trim();
      if (rawFoto.isNotEmpty && !rawFoto.contains('ui-avatars.com')) {
        _existingPhotoUrl = ApiConfig.resolveStorageUrl(rawFoto);
      }
    });
  }

  /// Ambil daftar orang tua dari API untuk dropdown ganti orang tua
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
    int bulan = (now.year - _selectedDate!.year) * 12 +
        (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;
    if (bulan < 0) bulan = 0;
    return '$bulan Bulan';
  }

  String _kategoriUsia() {
    if (_selectedDate == null) return '-';
    final now = DateTime.now();
    int bulan = (now.year - _selectedDate!.year) * 12 +
        (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;

    if (bulan < 0) return '-';
    if (bulan <= 24) return 'Baduta (Bawah Dua Tahun)';
    if (bulan <= 60) return 'Balita (Bawah Lima Tahun)';
    return 'Di atas usia balita';
  }

  /// Handler simpan perubahan data balita (PUT /api/kader/balita/{id})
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
        request.fields['alamat'] = _alamatController.text.trim();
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
            'alamat': _alamatController.text.trim(),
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
    } catch (e) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const KaderHeader(horizontalPadding: 16),
            Expanded(
              child: _isLoadingBalita && widget.initialItem == null
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryDark),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Tombol Kembali
                            Align(
                              alignment: Alignment.centerLeft,
                              child: InkWell(
                                onTap: () => Navigator.pop(context),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 13,
                                        color: AppColors.textDark,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Kembali',
                                        style: AppTextStyles.captionSemiBold.copyWith(
                                          color: AppColors.textDark,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Header Formulir Edit
                            _buildFormHeader(),
                            const SizedBox(height: 20),

                            // Foto Profil Balita
                            _buildPhotoSection(),
                            const SizedBox(height: 12),

                            // Nama Lengkap Balita
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'Nama Lengkap Balita',
                                  isRequired: true,
                                  trailing: _buildFieldHintTop('Sesuai Dokumen Resmi'),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _namaController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: Muhammad Rayyan Al-Ghifari',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Nama balita wajib diisi';
                                    }
                                    if (value.trim().length < 3) {
                                      return 'Nama minimal 3 karakter';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildHintRow(
                                  'Nama sesuai dengan akta kelahiran atau KK.',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // NIK Balita
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'NIK Balita',
                                  isRequired: true,
                                  trailing: Text(
                                    '${_nikController.text.length}/16 digit',
                                    style: AppTextStyles.captionRegular.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _nikController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 16,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan 16 digit NIK balita',
                                    counterText: '',
                                    prefixIcon: Icon(Icons.credit_card_outlined),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'NIK wajib diisi';
                                    }
                                    if (value.length != 16) {
                                      return 'NIK harus 16 digit';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildHintRow(
                                  'Bila belum memiliki NIK, gunakan NIK Kepala Keluarga sementara.',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Pilih Orang Tua
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'Orang Tua Terdaftar',
                                  isRequired: true,
                                ),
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
                                                child: CircularProgressIndicator(
                                                    strokeWidth: 2),
                                              ),
                                            )
                                          : const Icon(Icons.search),
                                      suffixIcon: _ortuSearchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(Icons.close, size: 18),
                                              onPressed: () {
                                                _ortuSearchController.clear();
                                              },
                                            )
                                          : null,
                                    ),
                                    onTap: () {
                                      setState(() => _showOrtuDropdown = true);
                                    },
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
                                                _isLoadingOrtu
                                                    ? 'Memuat daftar orang tua...'
                                                    : 'Tidak ditemukan',
                                                style: AppTextStyles.captionRegular
                                                    .copyWith(
                                                  color: AppColors.textMuted,
                                                ),
                                              ),
                                            )
                                          : ListView.separated(
                                              shrinkWrap: true,
                                              itemCount: _filteredOrtuList.length,
                                              separatorBuilder: (context, index) =>
                                                  const Divider(
                                                      height: 1,
                                                      color: AppColors.borderSoft),
                                              itemBuilder: (context, index) {
                                                final ortu = _filteredOrtuList[index];
                                                return ListTile(
                                                  leading: CircleAvatar(
                                                    backgroundColor:
                                                        AppColors.primaryLight,
                                                    child: Text(
                                                      ortu['nama']![0].toUpperCase(),
                                                      style: const TextStyle(
                                                        color: AppColors.primaryDark,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  title: Text(
                                                    ortu['nama']!,
                                                    style: AppTextStyles.bodyMedium,
                                                  ),
                                                  subtitle: ortu['hubungan']!.isNotEmpty
                                                      ? Text(
                                                          ortu['hubungan']!,
                                                          style: AppTextStyles
                                                              .captionRegular,
                                                        )
                                                      : null,
                                                  onTap: () => _selectOrtu(ortu),
                                                );
                                              },
                                            ),
                                    ),
                                ],

                                if (_selectedOrtu != null) _buildSelectedOrtuCard(),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Tanggal Lahir
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'Tanggal Lahir',
                                  isRequired: true,
                                  isRequiredText: 'Wajib diisi',
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _tanggalLahirController,
                                  readOnly: true,
                                  decoration: const InputDecoration(
                                    hintText: 'Pilih tanggal lahir',
                                    prefixIcon:
                                        Icon(Icons.calendar_today_outlined),
                                  ),
                                  onTap: _pickDate,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Tanggal lahir wajib diisi';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildHintRow(
                                  'Pilih tanggal lahir sesuai surat keterangan lahir/akta.',
                                ),
                                const SizedBox(height: 14),

                                // Kalkulator Usia
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Kalkulator Usia Posyandu',
                                        style: AppTextStyles.captionSemiBold.copyWith(
                                          color: AppColors.textDark,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.cake_outlined,
                                              size: 16, color: AppColors.primaryDark),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Usia: ${_hitungUsia()}',
                                            style: AppTextStyles.bodySemiBold,
                                          ),
                                          const Spacer(),
                                          if (_selectedDate != null)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryLight,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                    color: AppColors.borderSoft),
                                              ),
                                              child: Text(
                                                _kategoriUsia(),
                                                style: AppTextStyles.badge.copyWith(
                                                  color: AppColors.primaryDark,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Jenis Kelamin
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'Jenis Kelamin',
                                  isRequired: true,
                                  isRequiredText: 'Wajib diisi',
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _GenderToggleButton(
                                        icon: Icons.male_rounded,
                                        label: 'Laki-laki',
                                        isSelected: _selectedGender == 'L',
                                        onTap: () =>
                                            setState(() => _selectedGender = 'L'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _GenderToggleButton(
                                        icon: Icons.female_rounded,
                                        label: 'Perempuan',
                                        isSelected: _selectedGender == 'P',
                                        onTap: () =>
                                            setState(() => _selectedGender = 'P'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Alamat Domisili
                            _buildSectionCard(
                              children: [
                                _buildFieldLabel(
                                  'Alamat Domisili',
                                  isRequired: true,
                                  trailing: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _sameAddress = !_sameAddress;
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: Checkbox(
                                            value: _sameAddress,
                                            onChanged: (val) {
                                              setState(() {
                                                _sameAddress = val ?? false;
                                              });
                                            },
                                            activeColor: AppColors.primaryDark,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize.shrinkWrap,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Sama Orang Tua',
                                          style: AppTextStyles.captionMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _alamatController,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    hintText: 'Alamat lengkap tempat tinggal',
                                    alignLabelWithHint: true,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Alamat wajib diisi';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildHintRow(
                                  'Pastikan RW/RT dicantumkan dengan jelas untuk penugasan kunjungan kader.',
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Tombol Batal & Simpan Perubahan
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: AppColors.border),
                                      foregroundColor: AppColors.textBody,
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _isSubmitting
                                        ? null
                                        : () => Navigator.pop(context),
                                    child: Text(
                                      'Batal',
                                      style: AppTextStyles.button.copyWith(
                                          color: AppColors.textBody),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryDark,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed:
                                        _isSubmitting ? null : _handleSubmit,
                                    icon: _isSubmitting
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.check_circle_outline,
                                            size: 18),
                                    label: Text(
                                      _isSubmitting
                                          ? 'Menyimpan...'
                                          : 'Simpan Perubahan',
                                      style: AppTextStyles.button,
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
          ],
        ),
      ),
    );
  }

  // ── Helper Widgets ──────────────────────────────────────────────────────────

  Widget _buildPhotoSection() {
    final String initial = _namaController.text.trim().isNotEmpty
        ? _namaController.text.trim()[0].toUpperCase()
        : 'B';
    final hasPhoto = _selectedImage != null ||
        (_existingPhotoUrl != null && !_removeExistingPhoto);

    return _buildSectionCard(
      children: [
        _buildFieldLabel(
          'Foto Profil Balita',
          isRequired: false,
          trailing: _buildFieldHintTop('Opsional'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Preview Avatar (72x72 Lingkaran seperti di Web)
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight,
                border: Border.all(
                  color: AppColors.primaryDark,
                  width: 2,
                ),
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
                    ? Image.file(
                        _selectedImage!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      )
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

            // Tombol Pilih / Ubah & Hapus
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
                      hasPhoto ? 'Ubah Foto' : 'Pilih Foto Balita',
                      style: AppTextStyles.button.copyWith(
                        fontSize: 12,
                        color: AppColors.textDark,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  if (hasPhoto)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                          _removeExistingPhoto = true;
                        });
                      },
                      icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.red),
                      label: Text(
                        'Hapus',
                        style: AppTextStyles.captionSemiBold.copyWith(
                          color: AppColors.red,
                          fontSize: 12,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Keterangan di bawah avatar lebar penuh (Full Width)
        _buildHintRow(
          'Format JPG, PNG, WebP (Maks. 3MB). Jika kosong, avatar otomatis menggunakan inisial nama balita.',
        ),
      ],
    );
  }

  Widget _buildFormHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ubah Data Balita',
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: 4),
                Text(
                  'Perbarui identitas dan data balita untuk sinkronisasi KMS digital Posyandu.',
                  style: AppTextStyles.captionRegular.copyWith(
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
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
                    style: TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.bold,
                    ),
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
              color: AppColors.primaryDark,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFieldHintTop(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        text,
        style: AppTextStyles.captionRegular.copyWith(
          color: AppColors.textMuted,
          fontStyle: FontStyle.italic,
        ),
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
            style: AppTextStyles.captionRegular.copyWith(
              color: AppColors.textMuted,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedOrtuCard() {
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
                  _selectedOrtu!['nama']!.isNotEmpty
                      ? _selectedOrtu!['nama']![0].toUpperCase()
                      : 'O',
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
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _selectedOrtu!['nama']!,
                            style: AppTextStyles.bodySemiBold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.greenTint,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.greenBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle,
                                  size: 11, color: AppColors.greenDark),
                              const SizedBox(width: 3),
                              Text(
                                'Terpilih',
                                style: AppTextStyles.badge.copyWith(
                                  fontSize: 10,
                                  color: AppColors.greenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if ((_selectedOrtu!['hubungan'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _selectedOrtu!['hubungan']!,
                        style: AppTextStyles.captionRegular,
                      ),
                    ],
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _resetOrtu,
                icon: const Icon(Icons.swap_horiz, size: 14),
                label: Text(
                  'Ganti',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    color: AppColors.primaryDark,
                  ),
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
                const Icon(Icons.credit_card_outlined,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  'NIK: ${_selectedOrtu!['nik']}',
                  style: AppTextStyles.captionRegular,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _GenderToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderToggleButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryDark : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textBody,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textBody,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
