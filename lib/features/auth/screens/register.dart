import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? _selectedHubungan;
  String? _selectedJenisKelamin;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final List<String> _hubunganOptions = ['Orang Tua', 'Wali'];
  final List<String> _jenisKelaminOptions = ['Laki-laki', 'Perempuan'];

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final normalizedNama = OrangTuaValidators.normalizeNama(
      _namaController.text,
    );
    if (_namaController.text != normalizedNama) {
      _namaController.text = normalizedNama;
    }

    final normalizedEmail = OrangTuaValidators.normalizeEmail(
      _emailController.text,
    );
    if (_emailController.text != normalizedEmail) {
      _emailController.text = normalizedEmail;
    }

    if (!_formKey.currentState!.validate() || _isLoading) {
      return;
    }

    if (_selectedJenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jenis kelamin terlebih dahulu'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    if (_selectedHubungan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih hubungan dengan balita terlebih dahulu'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authService = AuthService();
    final result = await authService.register(
      nama: _namaController.text,
      nik: _nikController.text,
      email: _emailController.text,
      noHp: _noHpController.text,
      jenisKelamin: _selectedJenisKelamin!,
      hubunganDenganBalita: _selectedHubungan!,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Registrasi berhasil! Silakan masuk.',
          ),
          backgroundColor: AppColors.primaryDark,
        ),
      );

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      String errorMessage = result.message;
      if (result.errors != null && result.errors!.isNotEmpty) {
        final firstError = result.errors!.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          errorMessage = firstError.first.toString();
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required Color fieldBorderColor,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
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
        borderSide: BorderSide(
          color: fieldBorderColor,
          width: 1.2,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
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
    const headerColor = AppColors.primaryDarkDeep; // Wine/Berry primary palette konsisten dg login
    const fieldBorderColor = AppColors.primaryDark;

    return Scaffold(
      backgroundColor: headerColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // --- TOP SECTION DENGAN DEKORASI LINGKARAN & LOGO CARD ---
              ClipRect(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Lingkaran dekoratif latar belakang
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

                    // Tombol Kembali
                    Positioned(
                      top: 12,
                      left: 12,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          }
                        },
                      ),
                    ),

                    // Konten Header: Logo card, Judul & Subjudul
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo Card Putih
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
                              errorBuilder: (context, error, stackTrace) => Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: AppColors.primaryDark,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 2),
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

                          // Judul
                          Text(
                            'Daftar Akun Baru',
                            style: AppTextStyles.h1.copyWith(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Subjudul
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
              ),

              // --- BOTTOM SHEET FORM SECTION (WARM BLUSH OFF-WHITE) ---
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7F8), // Warm blush off-white konsisten dg login
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(36),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Nama lengkap orang tua
                      _buildFieldLabel('Nama lengkap orang tua'),
                      _buildFieldWrapper(
                        child: TextFormField(
                          controller: _namaController,
                          keyboardType: TextInputType.name,
                          inputFormatters: const [NamaLengkapInputFormatter()],
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                          decoration: _buildInputDecoration(
                            hintText: 'Masukkan nama lengkap sesuai KTP',
                            fieldBorderColor: fieldBorderColor,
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
                          controller: _nikController,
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
                            fieldBorderColor: fieldBorderColor,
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
                          controller: _emailController,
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
                            fieldBorderColor: fieldBorderColor,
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
                          controller: _noHpController,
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
                            fieldBorderColor: fieldBorderColor,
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
                          initialValue: _selectedHubungan,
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
                            fieldBorderColor: fieldBorderColor,
                            prefixIcon: Icons.people_outline_rounded,
                          ),
                          items: _hubunganOptions.map((String item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedHubungan = value;
                            });
                          },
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
                          initialValue: _selectedJenisKelamin,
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
                            fieldBorderColor: fieldBorderColor,
                            prefixIcon: Icons.transgender_rounded,
                          ),
                          items: _jenisKelaminOptions.map((String item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedJenisKelamin = value;
                            });
                          },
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
                          controller: _passwordController,
                          obscureText: _obscurePassword,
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
                            fieldBorderColor: fieldBorderColor,
                            prefixIcon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textBody,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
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
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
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
                            fieldBorderColor: fieldBorderColor,
                            prefixIcon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textBody,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) => OrangTuaValidators
                              .validateRegisterPasswordConfirmation(
                                value,
                                password: _passwordController.text,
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
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: headerColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: _isLoading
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
                          onTap: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginPage(),
                                ),
                              );
                            }
                          },
                          child: RichText(
                            text: TextSpan(
                              style: AppTextStyles.bodyRegular.copyWith(
                                fontSize: 13,
                                color: AppColors.textBody,
                              ),
                              children: [
                                const TextSpan(text: 'Sudah punya akun? '),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
