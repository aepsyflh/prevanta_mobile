import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';

/// Header atas halaman Registrasi dengan Hero Gradient Posyandu
class RegisterTopHeader extends StatelessWidget {
  final VoidCallback onBack;

  const RegisterTopHeader({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.authHeroGradient,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
          child: Column(
            children: [
              // Row Atas: Tombol Kembali Putih Minimalis
              Row(
                children: [
                  InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kembali ke Halaman Masuk',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Logo Prevanta dalam Emblem Putih
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  'assets/images/logo_prevanta.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFBE3455),
                      size: 26,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Judul Registrasi Putih
              Text(
                'Daftar Akun Baru',
                textAlign: TextAlign.center,
                style: AppTextStyles.heroTitle,
              ),

              const SizedBox(height: 4),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Lengkapi data orang tua untuk memantau KMS dan jadwal posyandu balita',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heroSubtitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form Registrasi Terstruktur 2 Card (Identitas Pribadi + Kredensial Akun)
class RegisterFormSheet extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController namaController;
  final TextEditingController nikController;
  final TextEditingController emailController;
  final TextEditingController noHpController;
  final TextEditingController alamatController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final String? selectedHubungan;
  final String? selectedJenisKelamin;
  final List<String> hubunganOptions;
  final List<String> jenisKelaminOptions;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isLoading;
  final ValueChanged<String?> onHubunganChanged;
  final ValueChanged<String?> onJenisKelaminChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback onRegister;
  final VoidCallback onLoginTap;

  const RegisterFormSheet({
    super.key,
    required this.formKey,
    required this.namaController,
    required this.nikController,
    required this.emailController,
    required this.noHpController,
    required this.alamatController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.selectedHubungan,
    required this.selectedJenisKelamin,
    required this.hubunganOptions,
    required this.jenisKelaminOptions,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.isLoading,
    required this.onHubunganChanged,
    required this.onJenisKelaminChanged,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onRegister,
    required this.onLoginTap,
  });

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.inter(
        color: const Color(0xFF94A3B8),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: const Color(0xFF64748B),
        size: 19,
      ),
      suffixIcon: suffixIcon,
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
        borderSide: const BorderSide(color: Color(0xFFBE3455), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE11D48)),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF334155),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Form(
        key: formKey,
        child: Column(
          children: [
            // ── CARD 1: Identitas Orang Tua / Wali ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C0F172A),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF2F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.badge_outlined,
                          size: 16,
                          color: Color(0xFFBE3455),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Identitas Orang Tua / Wali',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 1. Nama Lengkap
                  _buildFieldLabel('Nama Lengkap Orang Tua'),
                  TextFormField(
                    controller: namaController,
                    keyboardType: TextInputType.name,
                    inputFormatters: const [NamaLengkapInputFormatter()],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: 'Contoh: Siti Rahmawati',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    validator: OrangTuaValidators.validateNama,
                  ),
                  const SizedBox(height: 14),

                  // 2. NIK
                  _buildFieldLabel('NIK Sesuai KTP'),
                  TextFormField(
                    controller: nikController,
                    keyboardType: TextInputType.number,
                    maxLength: OrangTuaValidators.nikExactLength,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.nikExactLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: '16 digit angka NIK',
                      prefixIcon: Icons.credit_card_outlined,
                    ).copyWith(counterText: ''),
                    validator: OrangTuaValidators.validateNik,
                  ),
                  const SizedBox(height: 14),

                  // 3. No HP / WhatsApp
                  _buildFieldLabel('Nomor WhatsApp / HP'),
                  TextFormField(
                    controller: noHpController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.noHpMaxLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: '08xxxxxxxxxx',
                      prefixIcon: Icons.phone_outlined,
                    ),
                    validator: OrangTuaValidators.validateNoHp,
                  ),
                  const SizedBox(height: 14),

                  // 4. Baris 2 Kolom: Jenis Kelamin & Hubungan
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Jenis Kelamin
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Jenis Kelamin'),
                            DropdownButtonFormField<String>(
                              initialValue: selectedJenisKelamin,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1E293B)),
                              decoration: _buildInputDecoration(
                                hintText: 'Pilih',
                                prefixIcon: Icons.wc_rounded,
                              ),
                              items: jenisKelaminOptions.map((opt) {
                                return DropdownMenuItem(value: opt, child: Text(opt));
                              }).toList(),
                              onChanged: onJenisKelaminChanged,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Hubungan dengan Balita
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Hubungan'),
                            DropdownButtonFormField<String>(
                              initialValue: selectedHubungan,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1E293B)),
                              decoration: _buildInputDecoration(
                                hintText: 'Pilih',
                                prefixIcon: Icons.family_restroom_rounded,
                              ),
                              items: hubunganOptions.map((opt) {
                                return DropdownMenuItem(value: opt, child: Text(opt));
                              }).toList(),
                              onChanged: onHubunganChanged,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 5. Alamat Lengkap Domisili
                  _buildFieldLabel('Alamat Lengkap Domisili'),
                  TextFormField(
                    controller: alamatController,
                    keyboardType: TextInputType.streetAddress,
                    maxLines: 3,
                    minLines: 2,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.alamatMaxLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: 'Contoh: Jl. Melati No. 12, RT 02/RW 01, Desa Rowo Indah',
                      prefixIcon: Icons.location_on_outlined,
                    ).copyWith(alignLabelWithHint: true),
                    validator: OrangTuaValidators.validateAlamat,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── CARD 2: Kredensial Akun ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C0F172A),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF2F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: Color(0xFFBE3455),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kredensial Akun Masuk',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Email
                  _buildFieldLabel('Alamat Email Aktif'),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.emailMaxLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: 'nama@email.com',
                      prefixIcon: Icons.mail_outline_rounded,
                    ),
                    validator: OrangTuaValidators.validateEmail,
                  ),
                  const SizedBox(height: 14),

                  // Kata Sandi
                  _buildFieldLabel('Kata Sandi (Min. 8 Karakter)'),
                  TextFormField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.passwordMaxLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: 'Buat kata sandi aman',
                      prefixIcon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: const Color(0xFF64748B),
                          size: 19,
                        ),
                        onPressed: onTogglePassword,
                      ),
                    ),
                    validator: OrangTuaValidators.validateRegisterPassword,
                  ),
                  const SizedBox(height: 14),

                  // Konfirmasi Sandi
                  _buildFieldLabel('Konfirmasi Ulang Kata Sandi'),
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: obscureConfirmPassword,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        OrangTuaValidators.passwordMaxLength,
                      ),
                    ],
                    style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF1E293B)),
                    decoration: _buildInputDecoration(
                      hintText: 'Ulangi kata sandi di atas',
                      prefixIcon: Icons.lock_clock_outlined,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: const Color(0xFF64748B),
                          size: 19,
                        ),
                        onPressed: onToggleConfirmPassword,
                      ),
                    ),
                    validator: (val) => OrangTuaValidators.validateRegisterPasswordConfirmation(
                      val,
                      password: passwordController.text,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tombol Daftar Berry Gradient Elegan
            Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.authHeroGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDarkDeep.withValues(alpha: 0.32),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('register_submit_button'),
                  onTap: isLoading ? null : onRegister,
                  borderRadius: BorderRadius.circular(12),
                  splashColor: Colors.white.withValues(alpha: 0.2),
                  child: Center(
                    child: isLoading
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
                              Text(
                                'Daftar Akun Sekarang',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Tautan Kembali ke Halaman Masuk
            InkWell(
              onTap: onLoginTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF475569),
                    ),
                    children: [
                      const TextSpan(text: 'Sudah punya akun? '),
                      TextSpan(
                        text: 'Masuk ke Akun',
                        style: GoogleFonts.inter(
                          color: const Color(0xFFBE3455),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Trust Badge Kredibilitas Kesehatan
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Terintegrasi Standar Pelayanan Posyandu & KMS Digital',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
