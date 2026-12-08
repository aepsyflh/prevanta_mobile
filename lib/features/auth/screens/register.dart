import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/register_widgets.dart';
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
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? _selectedHubungan;
  String? _selectedJenisKelamin;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final List<String> _hubunganOptions = const ['Orang Tua', 'Wali'];
  final List<String> _jenisKelaminOptions = const ['Laki-laki', 'Perempuan'];

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _alamatController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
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

    final normalizedAlamat = OrangTuaValidators.normalizeAlamat(
      _alamatController.text,
    );
    if (_alamatController.text != normalizedAlamat) {
      _alamatController.text = normalizedAlamat;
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
      alamat: _alamatController.text,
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
      _navigateToLogin();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBlushBg,
      body: Stack(
        children: [
          // Background Blush Lembut Elegan
          const Positioned.fill(
            child: ColoredBox(color: AppColors.warmBlushBg),
          ),

          // Scrollable Content dengan Hero Banner Overlap
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              children: [
                // 1. Top Hero Gradient Banner
                RegisterTopHeader(onBack: _navigateToLogin),

                // 2. Form Cards yang tumpang-tindih (Negative Margin Overlap)
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: RegisterFormSheet(
                    formKey: _formKey,
                    namaController: _namaController,
                    nikController: _nikController,
                    emailController: _emailController,
                    noHpController: _noHpController,
                    alamatController: _alamatController,
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                    selectedHubungan: _selectedHubungan,
                    selectedJenisKelamin: _selectedJenisKelamin,
                    hubunganOptions: _hubunganOptions,
                    jenisKelaminOptions: _jenisKelaminOptions,
                    obscurePassword: _obscurePassword,
                    obscureConfirmPassword: _obscureConfirmPassword,
                    isLoading: _isLoading,
                    onHubunganChanged: (value) {
                      setState(() {
                        _selectedHubungan = value;
                      });
                    },
                    onJenisKelaminChanged: (value) {
                      setState(() {
                        _selectedJenisKelamin = value;
                      });
                    },
                    onTogglePassword: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    onToggleConfirmPassword: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                    onRegister: _handleRegister,
                    onLoginTap: _navigateToLogin,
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
