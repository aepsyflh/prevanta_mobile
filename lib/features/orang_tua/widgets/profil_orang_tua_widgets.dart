import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/anakku_widgets.dart';

/// Hero Identity & Foto Profil Card sesuai standar GEMINI.md dan Planning v1.0.
class ProfilHeroCard extends StatelessWidget {
  final String nama;
  final String nik;
  final String hubunganLabel;
  final String jenisKelaminLabel;
  final String? photoUrl;
  final Uint8List? localImageBytes;
  final bool isPhotoMarkedDeleted;
  final bool isSaving;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;

  const ProfilHeroCard({
    super.key,
    required this.nama,
    required this.nik,
    required this.hubunganLabel,
    required this.jenisKelaminLabel,
    this.photoUrl,
    this.localImageBytes,
    this.isPhotoMarkedDeleted = false,
    this.isSaving = false,
    required this.onPickPhoto,
    required this.onRemovePhoto,
  });

  bool get _hasNetworkPhoto =>
      !isPhotoMarkedDeleted && photoUrl != null && photoUrl!.trim().isNotEmpty;

  bool get _hasActivePhoto => localImageBytes != null || _hasNetworkPhoto;

  String get _initial {
    final trimmed = nama.trim();
    if (trimmed.isEmpty) return 'O';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final displayNama = nama.trim().isEmpty ? 'Orang Tua Prevanta' : nama.trim();
    final displayNik = nik.trim().isEmpty ? '-' : nik.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            AppColors.heroGradientStart,
            AppColors.heroGradientMid,
            AppColors.heroGradientEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.heroGradientStart.withValues(alpha: 0.34),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.heroGradientMid.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Ornamen Lingkaran 1 (Top Right Glow)
            Positioned(
              top: -40,
              right: -28,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            // Ornamen Lingkaran 2 (Floating Inner)
            Positioned(
              top: 38,
              right: 40,
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            // Ornamen Lingkaran 3 (Bottom Left Soft Glow)
            Positioned(
              left: -32,
              bottom: -36,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            // Watermark Ikon Samar (Keluarga / Posyandu)
            Positioned(
              right: 12,
              bottom: -10,
              child: Icon(
                Icons.family_restroom_rounded,
                size: 112,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),

            // Konten Utama Hero Card
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1 Badge Kapsul Glassmorphic di Kiri Atas (tanpa badge ID)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 0.9,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.heroGold,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'PROFIL ORANG TUA',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Baris Avatar Bersih (tanpa overlay kamera) + Identitas
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildAvatar(),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    displayNama,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: Color(0xFF4ADE80),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NIK: $displayNik',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.90),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Terdaftar di Posyandu RW 03',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w400,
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
                  const SizedBox(height: 14),

                  // 2 Pill Read-Only (Hubungan & Jenis Kelamin)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildGlassPill(
                        icon: Icons.diversity_1_rounded,
                        label: hubunganLabel,
                      ),
                      _buildGlassPill(
                        icon: jenisKelaminLabel == 'Laki-laki'
                            ? Icons.male_rounded
                            : Icons.female_rounded,
                        label: jenisKelaminLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Baris Tombol Aksi Foto (Ubah Foto Profil + Hapus Foto)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: isSaving ? null : onPickPhoto,
                            icon: const Icon(
                              Icons.file_upload_outlined,
                              size: 18,
                            ),
                            label: Text(
                              'Ubah Foto Profil',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primaryDark,
                              disabledBackgroundColor: Colors.white.withValues(
                                alpha: 0.65,
                              ),
                              disabledForegroundColor: AppColors.primaryDark
                                  .withValues(alpha: 0.55),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          onPressed: (_hasActivePhoto && !isSaving)
                              ? onRemovePhoto
                              : null,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: _hasActivePhoto ? 0.14 : 0.06,
                            ),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: Colors.white.withValues(
                              alpha: 0.45,
                            ),
                            side: BorderSide(
                              color: Colors.white.withValues(
                                alpha: _hasActivePhoto ? 0.45 : 0.20,
                              ),
                              width: 1.1,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Hapus Foto',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Catatan Foto
                  Text(
                    'Foto profil orang tua (bukan foto balita). JPG/PNG/WEBP, maks. 2 MB.',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.80),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 74,
      height: 74,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: _buildAvatarContent(),
      ),
    );
  }

  Widget _buildAvatarContent() {
    if (localImageBytes != null) {
      return Image.memory(
        localImageBytes!,
        fit: BoxFit.cover,
        width: 68,
        height: 68,
      );
    }

    if (_hasNetworkPhoto) {
      return Image.network(
        photoUrl!,
        fit: BoxFit.cover,
        width: 68,
        height: 68,
        errorBuilder: (context, error, stackTrace) => _buildInitialAvatar(),
      );
    }

    return _buildInitialAvatar();
  }

  Widget _buildInitialAvatar() {
    return Container(
      color: const Color(0xFFFDE8EE),
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: GoogleFonts.poppins(
          color: AppColors.primaryDark,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildGlassPill({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13.5,
            color: const Color(0xFFFDE8EE),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu Section Putih dengan Header Bernuansa Krem & Ikon Pink.
class ProfilSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const ProfilSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card Bersih (Seragam dengan Form Kader)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(
                  bottom: BorderSide(color: AppColors.slate200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.softRoseTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.softRoseBorder,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: AppColors.primaryDarkDeep,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.judulhalaman,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.slate500,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Isi Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Input Field Khusus Halaman Profil dengan Label, Trailing Badge Opsional,
/// Prefix Icon, Helper Text, dan Error Validasi Client/Server.
class ProfilInputField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final Widget? labelTrailing;
  final TextEditingController controller;
  final String hintText;
  final String? helperText;
  final String? errorText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  const ProfilInputField({
    super.key,
    required this.label,
    this.isRequired = false,
    this.labelTrailing,
    required this.controller,
    required this.hintText,
    this.helperText,
    this.errorText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris Label + Trailing Widget (misal badge 16/16 Digit)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: label,
                  style: GoogleFonts.poppins(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w600,
                    color: AnakkuColors.textDark,
                  ),
                  children: isRequired
                      ? [
                          TextSpan(
                            text: ' *',
                            style: GoogleFonts.poppins(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                        ]
                      : const [],
                ),
              ),
            ),
            if (labelTrailing != null) ...[
              const SizedBox(width: 8),
              labelTrailing!,
            ],
          ],
        ),
        const SizedBox(height: 7),

        // Field Input
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AnakkuColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: AnakkuColors.textHint,
            ),
            errorText: errorText,
            errorMaxLines: 3,
            errorStyle: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.red,
            ),
            filled: true,
            fillColor: AppColors.inputFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            prefixIcon: Icon(
              prefixIcon,
              size: 19,
              color: AppColors.slate500,
            ),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.slate200, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.slate200, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primaryDarkDeep,
                width: 1.4,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.errorRose, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.errorRose, width: 1.5),
            ),
          ),
        ),

        // Helper text di bawah field
        if (helperText != null && helperText!.trim().isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            helperText!,
            style: GoogleFonts.poppins(
              fontSize: 11.2,
              color: AnakkuColors.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

/// Kotak Informasi Domisili Read-Only (sesuai mockup mobile & keputusan final).
class ProfilDomisiliInfoBox extends StatelessWidget {
  const ProfilDomisiliInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5F0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AnakkuColors.greenSoft,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AnakkuColors.greenBorder, width: 1),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 16,
              color: AnakkuColors.green,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 11.8,
                  color: AppColors.textBody,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: 'Domisili aktif: Posyandu Terpadu Prevanta. ',
                    style: GoogleFonts.poppins(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w600,
                      color: AnakkuColors.textDark,
                    ),
                  ),
                  const TextSpan(
                    text:
                        'Hubungi kader Posyandu apabila terdapat perubahan domisili.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner Peringatan Amber untuk Kartu Ubah Kata Sandi Opsional.
class ProfilAmberInfoBox extends StatelessWidget {
  const ProfilAmberInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AnakkuColors.amberSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AnakkuColors.amberBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: AnakkuColors.amber,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Biarkan seluruh kolom kata sandi kosong jika Anda tidak ingin mengubah kata sandi saat ini.',
              style: GoogleFonts.poppins(
                fontSize: 11.8,
                fontWeight: FontWeight.w500,
                color: AnakkuColors.amber,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pop-up Dialog Konfirmasi Simpan Perubahan (Adaptasi Kompak Mobile dari Versi Web).
class ProfilConfirmSaveDialog extends StatelessWidget {
  const ProfilConfirmSaveDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const ProfilConfirmSaveDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      elevation: 10,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon Atas 48x48
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primaryTint,
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 26,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 14),

              // Judul
              Text(
                'Simpan Perubahan Profil?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),

              // Deskripsi Ringkas
              Text(
                'Pastikan data identitas, kontak, foto profil, dan kata sandi Anda sudah sesuai.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.textBody,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Aksi 1 Baris Sejajar
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFEAE3),
                          foregroundColor: AppColors.textDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Periksa Lagi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Ya, Simpan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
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
    );
  }
}


/// Banner error ringkas (mendukung tombol "Coba Lagi" opsional).
class ProfilErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ProfilErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.redTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.redBorder, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            onRetry != null
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            size: 18,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryDark,
                height: 1.35,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Section Card 1: Informasi Identitas & Kontak (4 Field Editable + Box Domisili).
class ProfilIdentitasSection extends StatelessWidget {
  final TextEditingController namaController;
  final TextEditingController nikController;
  final TextEditingController emailController;
  final TextEditingController noHpController;
  final Map<String, String> serverErrors;
  final bool isSaving;
  final ValueChanged<String> onFieldChanged;

  const ProfilIdentitasSection({
    super.key,
    required this.namaController,
    required this.nikController,
    required this.emailController,
    required this.noHpController,
    required this.serverErrors,
    required this.isSaving,
    required this.onFieldChanged,
  });

  Widget _buildNikCounterBadge() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: nikController,
      builder: (context, value, child) {
        final nikLen = value.text.trim().length;
        final isExact16 = nikLen == 16;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
          decoration: BoxDecoration(
            color: isExact16 ? AnakkuColors.greenSoft : AnakkuColors.amberSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isExact16
                  ? AnakkuColors.greenBorder
                  : AnakkuColors.amberBorder,
              width: 1,
            ),
          ),
          child: Text(
            '$nikLen/16 Digit',
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isExact16 ? AnakkuColors.greenDark : AnakkuColors.amber,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfilSectionCard(
      icon: Icons.badge_outlined,
      title: 'Informasi Identitas & Kontak',
      subtitle: 'Pastikan data sesuai KTP dan nomor aktif.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfilInputField(
            label: 'Nama Lengkap Orang Tua',
            isRequired: true,
            controller: namaController,
            hintText: 'Masukkan nama lengkap sesuai KTP',
            helperText:
                'Sesuai KTP, hanya huruf dan spasi (2–60 karakter, tanpa gelar, angka, atau simbol).',
            errorText: serverErrors['nama'],
            prefixIcon: Icons.person_outline_rounded,
            enabled: !isSaving,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            inputFormatters: const [NamaLengkapInputFormatter()],
            onChanged: (_) => onFieldChanged('nama'),
            validator: OrangTuaValidators.validateNama,
          ),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'NIK (Nomor Induk Kependudukan)',
            isRequired: true,
            labelTrailing: _buildNikCounterBadge(),
            controller: nikController,
            hintText: '16 digit NIK sesuai KTP',
            helperText: '16 digit angka resmi kependudukan Indonesia.',
            errorText: serverErrors['nik'],
            prefixIcon: Icons.fingerprint_rounded,
            enabled: !isSaving,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(OrangTuaValidators.nikExactLength),
            ],
            onChanged: (_) => onFieldChanged('nik'),
            validator: OrangTuaValidators.validateNik,
          ),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'Email',
            isRequired: true,
            controller: emailController,
            hintText: 'nama@email.com',
            helperText: 'Untuk notifikasi hasil KMS & buletin posyandu.',
            errorText: serverErrors['email'],
            prefixIcon: Icons.mail_outline_rounded,
            enabled: !isSaving,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            inputFormatters: [
              FilteringTextInputFormatter.deny(RegExp(r'\s')),
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.emailMaxLength,
              ),
            ],
            onChanged: (_) => onFieldChanged('email'),
            validator: OrangTuaValidators.validateEmail,
          ),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'No. HP / WhatsApp',
            isRequired: true,
            controller: noHpController,
            hintText: '08xxxxxxxxxx',
            helperText: '8–13 digit aktif untuk koordinasi jadwal Posyandu.',
            errorText: serverErrors['no_hp'],
            prefixIcon: Icons.phone_outlined,
            enabled: !isSaving,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(OrangTuaValidators.noHpMaxLength),
            ],
            onChanged: (_) => onFieldChanged('no_hp'),
            validator: OrangTuaValidators.validateNoHp,
          ),
          const SizedBox(height: 16),

          const ProfilDomisiliInfoBox(),
        ],
      ),
    );
  }
}

/// Section Card 2: Ubah Kata Sandi (Opsional dengan Verifikasi Sandi Saat Ini).
class ProfilPasswordSection extends StatelessWidget {
  final TextEditingController currentPasswordController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmController;
  final Map<String, String> serverErrors;
  final bool isSaving;
  final bool obscureCurrentPassword;
  final bool obscurePassword;
  final bool obscurePasswordConfirm;
  final VoidCallback onToggleCurrentPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onTogglePasswordConfirm;
  final ValueChanged<String> onFieldChanged;

  const ProfilPasswordSection({
    super.key,
    required this.currentPasswordController,
    required this.passwordController,
    required this.passwordConfirmController,
    required this.serverErrors,
    required this.isSaving,
    required this.obscureCurrentPassword,
    required this.obscurePassword,
    required this.obscurePasswordConfirm,
    required this.onToggleCurrentPassword,
    required this.onTogglePassword,
    required this.onTogglePasswordConfirm,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ProfilSectionCard(
      icon: Icons.lock_outline_rounded,
      title: 'Ubah Kata Sandi',
      subtitle: 'Opsional — Isi hanya jika ingin mengganti sandi.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfilAmberInfoBox(),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'Kata Sandi Saat Ini',
            controller: currentPasswordController,
            hintText: 'Masukkan kata sandi saat ini',
            helperText: 'Wajib diisi hanya jika Anda ingin mengganti kata sandi.',
            errorText: serverErrors['current_password'],
            prefixIcon: Icons.key_outlined,
            obscureText: obscureCurrentPassword,
            enabled: !isSaving,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.password],
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.currentPasswordMaxLength,
              ),
            ],
            onChanged: (_) => onFieldChanged('current_password'),
            suffixIcon: IconButton(
              onPressed: onToggleCurrentPassword,
              icon: Icon(
                obscureCurrentPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: AnakkuColors.textMuted,
              ),
            ),
            validator: (value) => OrangTuaValidators.validateCurrentPassword(
              value,
              newPassword: passwordController.text,
              passwordConfirmation: passwordConfirmController.text,
            ),
          ),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'Kata Sandi Baru',
            controller: passwordController,
            hintText: '8–64 karakter',
            helperText:
                '8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka.',
            errorText: serverErrors['password'],
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: obscurePassword,
            enabled: !isSaving,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.passwordMaxLength,
              ),
            ],
            onChanged: (_) => onFieldChanged('password'),
            suffixIcon: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: AnakkuColors.textMuted,
              ),
            ),
            validator: (value) => OrangTuaValidators.validateNewPassword(
              value,
              currentPassword: currentPasswordController.text,
              passwordConfirmation: passwordConfirmController.text,
            ),
          ),
          const SizedBox(height: 16),

          ProfilInputField(
            label: 'Konfirmasi Kata Sandi Baru',
            controller: passwordConfirmController,
            hintText: 'Ulangi kata sandi baru',
            helperText: 'Pastikan sama dengan kata sandi baru.',
            errorText: serverErrors['password_confirmation'],
            prefixIcon: Icons.verified_user_outlined,
            obscureText: obscurePasswordConfirm,
            enabled: !isSaving,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.passwordMaxLength,
              ),
            ],
            onChanged: (_) => onFieldChanged('password_confirmation'),
            suffixIcon: IconButton(
              onPressed: onTogglePasswordConfirm,
              icon: Icon(
                obscurePasswordConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: AnakkuColors.textMuted,
              ),
            ),
            validator: (value) =>
                OrangTuaValidators.validatePasswordConfirmation(
                  value,
                  currentPassword: currentPasswordController.text,
                  newPassword: passwordController.text,
                ),
          ),
        ],
      ),
    );
  }
}

/// Baris Tombol Aksi (Batal & Simpan Perubahan) + Tombol Keluar Akun Full-Width.
class ProfilActionButtons extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final VoidCallback onLogout;

  const ProfilActionButtons({
    super.key,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: isSaving ? null : onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEFEAE3),
                    foregroundColor: AppColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : onSave,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 19,
                        ),
                  label: Text(
                    isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primaryDark.withValues(
                      alpha: 0.65,
                    ),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: isSaving ? null : onLogout,
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: Text(
              'Keluar Akun',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.redTint,
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(
                color: AppColors.redBorder,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
