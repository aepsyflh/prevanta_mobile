import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/service/edukasi_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';

class CreateEdukasiPage extends StatefulWidget {
  const CreateEdukasiPage({super.key});

  @override
  State<CreateEdukasiPage> createState() => _CreateEdukasiPageState();
}

class _CreateEdukasiPageState extends State<CreateEdukasiPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _kontenController = TextEditingController();

  final EdukasiService _edukasiService = EdukasiService();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  bool _isSubmitting = false;

  final List<String> _kategoriOptions = const [
    'Gizi & MP-ASI',
    'Imunisasi & Pencegahan',
    'Stimulasi & Tumbuh Kembang',
    'Kebutuhan Khusus / GTM',
    'Kesehatan & Sanitasi',
  ];

  String? _selectedKategori = 'Gizi & MP-ASI';

  @override
  void dispose() {
    _judulController.dispose();
    _kontenController.dispose();
    super.dispose();
  }

  /// Memilih foto dari Galeri HP
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: AppColors.red,
          ),
        );
      }
    }
  }

  /// Submit Form
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedKategori == null || _selectedKategori!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kategori topik'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gambar sampul materi edukasi wajib diunggah'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await _edukasiService.createEdukasi(
      judul: _judulController.text.trim(),
      kategori: _selectedKategori!,
      konten: _kontenController.text.trim(),
      imagePath: _selectedImage?.path,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth > 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            child: Column(
              children: [
                // Header Bar Konsisten Kader (Tetap Diam di Atas)
                KaderHeader(horizontalPadding: horizontalPadding),

                // Scrollable Body Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                        horizontalPadding, 12, horizontalPadding, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tombol Kembali & Breadcrumb Header
                          _buildBreadcrumbAndBackButton(),
                          const SizedBox(height: 16),

                          // Title & Subtitle Form
                          _buildHeaderTitle(),
                          const SizedBox(height: 20),

                          // Section 1: Informasi Dasar Materi
                          _buildSection1InfoDasar(),
                          const SizedBox(height: 16),

                          // Section 2: Isi Materi & Panduan Praktis
                          _buildSection2IsiMateri(),
                          const SizedBox(height: 16),

                          // Section 3: Media Gambar & Lampiran
                          _buildSection3MediaLampiran(),
                          const SizedBox(height: 24),

                          // Bottom Action Buttons (Batal & Publikasikan)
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

  /// Tombol Kembali dan Breadcrumb sebelum header form
  Widget _buildBreadcrumbAndBackButton() {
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
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Edukasi & Materi',
                  style: AppTextStyles.captionMedium.copyWith(
                    fontSize: 12.5,
                    color: AppColors.slate500,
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
              Flexible(
                child: Text(
                  'Form Input Materi Baru',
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

  /// Judul & Deskripsi Header Form
  Widget _buildHeaderTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Input Materi Edukasi',
          style: AppTextStyles.pageTitle,
        ),
        const SizedBox(height: 3),
        Text(
          'Publikasikan materi edukasi untuk keluarga dampingan.',
          style: AppTextStyles.pageSubtitle,
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    Widget? trailing,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.sectionHeader),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.borderSoft),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  /// SECTION 1: Informasi Dasar Materi
  Widget _buildSection1InfoDasar() {
    return _buildSectionCard(
      title: 'Informasi Dasar Materi',
      children: [
        // Field: Judul Materi
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Judul Materi Edukasi', style: AppTextStyles.fieldLabel),
            Text(
              'Maks. 90 Karakter',
              style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _judulController,
          maxLength: 90,
          decoration: InputDecoration(
            counterText: '',
            hintText: 'Misal: Pentingnya Protein Hewani & Telur Tiap Hari',
            hintStyle: AppTextStyles.inputHint,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primaryDark, width: 1.5),
            ),
          ),
          style: AppTextStyles.inputText,
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Judul materi wajib diisi';
            }
            if (!RegExp(r'^[a-zA-Z0-9\s]+$').hasMatch(v.trim())) {
              return 'Judul hanya boleh berisi huruf dan angka (tanpa simbol)';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Field: Kategori Topik (Dropdown)
        Text('Kategori Topik', style: AppTextStyles.fieldLabel),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedKategori,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primaryDark, width: 1.5),
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.slate500),
          items: _kategoriOptions.map((kat) {
            return DropdownMenuItem<String>(
              value: kat,
              child: Text(kat, style: AppTextStyles.inputText),
            );
          }).toList(),
          onChanged: (val) {
            setState(() => _selectedKategori = val);
          },
        ),
      ],
    );
  }

  /// SECTION 2: Isi Materi & Panduan Praktis
  Widget _buildSection2IsiMateri() {
    return _buildSectionCard(
      title: 'Isi Materi & Panduan Praktis',
      children: [
        TextFormField(
          controller: _kontenController,
          maxLines: 8,
          minLines: 6,
          decoration: InputDecoration(
            hintText:
                'Tuliskan panduan nutrisi, stimulasi, atau penjelasan edukasi lengkap di sini...\n\nContoh poin panduan:\n• 1 Butir Telur Tiap Hari: Sumber kolin dan asam amino esensial.\n• Hati Ayam: Kaya zat besi tinggi untuk cegah anemia.',
            hintStyle: AppTextStyles.inputHint.copyWith(height: 1.4),
            contentPadding: const EdgeInsets.all(14),
            filled: true,
            fillColor: const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primaryDark, width: 1.5),
            ),
          ),
          style: AppTextStyles.inputText.copyWith(height: 1.45),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Isi materi edukasi wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// SECTION 3: Media Gambar & Lampiran
  Widget _buildSection3MediaLampiran() {
    return _buildSectionCard(
      title: 'Media Gambar & Sampul',
      trailing: Text(
        'Opsional • 16:9',
        style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
      ),
      children: [
        InkWell(
          onTap: _pickImageFromGallery,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.border,
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_rounded,
                  color: AppColors.primaryDark,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Unggah Foto Sampul / Infografis',
                  style: AppTextStyles.bodySemiBold.copyWith(
                    fontSize: 13.5,
                    color: AppColors.judulhalaman,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Maksimal file 3 MB (JPG, PNG, WebP)',
                  style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _pickImageFromGallery,
                  icon: const Icon(Icons.photo_library_rounded, size: 16),
                  label: Text(
                    'Pilih Dari Galeri',
                    style: AppTextStyles.button.copyWith(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Preview Sampul Saat Ini (Jika gambar sudah dipilih dari galeri)
        if (_selectedImage != null) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sampul Saat Ini',
                style: AppTextStyles.captionSemiBold,
              ),
              Flexible(
                child: Text(
                  _selectedImage!.name,
                  style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.file(
                    File(_selectedImage!.path),
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedImage = null);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Tombol Batal & Publikasikan Materi di Bagian Bawah
  Widget _buildBottomActionButtons() {
    return Row(
      children: [
        // Tombol Batal
        Expanded(
          flex: 1,
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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

        // Tombol Publikasikan Materi
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitForm,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(
                _isSubmitting ? 'Menyimpan...' : 'Publikasikan Materi',
                style: AppTextStyles.button.copyWith(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
