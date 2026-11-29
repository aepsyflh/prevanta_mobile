import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';

/// Header atas halaman Registrasi dengan lingkaran dekoratif, tombol kembali, dan logo card.
class RegisterTopHeader extends StatelessWidget {
  final VoidCallback onBack;

  const RegisterTopHeader({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -40,
            left: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            top: -20,
            right: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: onBack,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/images/logo_prevanta.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite,
                          color: AppColors.primaryDark,
                          size: 32,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Prevanta',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Daftar Akun Baru',
                  style: AppTextStyles.h1.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Bergabung bersama Prevanta untuk mendukung tumbuh kembang si kecil',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyRegular.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                      height: 1.45,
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
}

/// Bottom sheet form registrasi orang tua (8 input + 2 dropdown + tombol Daftar + tautan Masuk).
class RegisterFormSheet extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController namaController;
  final TextEditingController nikController;
  final TextEditingController emailController;
  final TextEditingController noHpController;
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
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    const fieldBorderColor = AppColors.primaryDark;
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 13,
      ),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(
              prefixIcon,
              color: AppColors.textBody,
              size: 20,
            ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: fieldBorderColor,
          width: 1.2,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: fieldBorderColor,
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryDark,
          width: 1.8,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.red,
          width: 1.2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.red,
          width: 1.8,
        ),
      ),
    );
  }

  Widget _buildFieldWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: AppTextStyles.h3.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const headerColor = AppColors.primaryDarkDeep;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFFF7F8),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(36),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Nama lengkap orang tua
            _buildFieldLabel('Nama lengkap orang tua'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: namaController,
                keyboardType: TextInputType.name,
                inputFormatters: const [NamaLengkapInputFormatter()],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: 'Masukkan nama lengkap sesuai KTP',
                  prefixIcon: Icons.person_outline_rounded,
                ),
                validator: OrangTuaValidators.validateNama,
              ),
            ),
            const SizedBox(height: 18),

            // 2. NIK
            _buildFieldLabel('NIK'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: nikController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(
                    OrangTuaValidators.nikExactLength,
                  ),
                ],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: '16 digit angka',
                  prefixIcon: Icons.badge_outlined,
                ),
                validator: OrangTuaValidators.validateNik,
              ),
            ),
            const SizedBox(height: 18),

            // 3. Email
            _buildFieldLabel('Email'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  LengthLimitingTextInputFormatter(
                    OrangTuaValidators.emailMaxLength,
                  ),
                ],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: 'Masukkan email',
                  prefixIcon: Icons.mail_outline_rounded,
                ),
                validator: OrangTuaValidators.validateEmail,
              ),
            ),
            const SizedBox(height: 18),

            // 4. No. HP
            _buildFieldLabel('No. HP'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: noHpController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(
                    OrangTuaValidators.noHpMaxLength,
                  ),
                ],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: '08xxxxxxxxxx',
                  prefixIcon: Icons.phone_outlined,
                ),
                validator: OrangTuaValidators.validateNoHp,
              ),
            ),
            const SizedBox(height: 18),

            // 5. Hubungan dengan balita (Dropdown)
            _buildFieldLabel('Hubungan dengan balita'),
            _buildFieldWrapper(
              child: DropdownButtonFormField<String>(
                initialValue: selectedHubungan,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textBody,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                dropdownColor: Colors.white,
                decoration: _buildInputDecoration(
                  hintText: 'Pilih hubungan dengan balita',
                  prefixIcon: Icons.people_outline_rounded,
                ),
                items: hubunganOptions.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: onHubunganChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Hubungan dengan balita wajib dipilih';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 18),

            // 6. Jenis kelamin (Dropdown)
            _buildFieldLabel('Jenis kelamin'),
            _buildFieldWrapper(
              child: DropdownButtonFormField<String>(
                initialValue: selectedJenisKelamin,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF6B7280),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                dropdownColor: Colors.white,
                decoration: _buildInputDecoration(
                  hintText: 'Pilih jenis kelamin',
                  prefixIcon: Icons.transgender_rounded,
                ),
                items: jenisKelaminOptions.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: onJenisKelaminChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jenis kelamin wajib dipilih';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 18),

            // 7. Kata sandi
            _buildFieldLabel('Kata sandi'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: passwordController,
                obscureText: obscurePassword,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    OrangTuaValidators.passwordMaxLength,
                  ),
                ],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: '8–64 karakter',
                  prefixIcon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textBody,
                      size: 20,
                    ),
                    onPressed: onTogglePassword,
                  ),
                ),
                validator: OrangTuaValidators.validateRegisterPassword,
              ),
            ),
            const SizedBox(height: 18),

            // 8. Konfirmasi Kata sandi
            _buildFieldLabel('Konfirmasi Kata sandi'),
            _buildFieldWrapper(
              child: TextFormField(
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    OrangTuaValidators.passwordMaxLength,
                  ),
                ],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: _buildInputDecoration(
                  hintText: 'Ulangi kata sandi',
                  prefixIcon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textBody,
                      size: 20,
                    ),
                    onPressed: onToggleConfirmPassword,
                  ),
                ),
                validator: (value) =>
                    OrangTuaValidators.validateRegisterPasswordConfirmation(
                      value,
                      password: passwordController.text,
                    ),
              ),
            ),
            const SizedBox(height: 28),

            // Tombol Daftar
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: headerColor.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : onRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: headerColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        'Daftar',
                        style: AppTextStyles.button.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Link Masuk
            Center(
              child: GestureDetector(
                onTap: onLoginTap,
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodyRegular.copyWith(
                      fontSize: 13,
                      color: AppColors.textBody,
                    ),
                    children: const [
                      TextSpan(text: 'Sudah punya akun? '),
                      TextSpan(
                        text: 'Masuk',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
