import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/login_widgets.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'register.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

typedef LoginScreen = LoginPage;

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _didApplyRouteArgs = false;
  String? _resetSuccessMessage;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didApplyRouteArgs) return;
    _didApplyRouteArgs = true;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is LoginScreenArgs) {
      if (routeArgs.prefilledEmail != null &&
          routeArgs.prefilledEmail!.isNotEmpty) {
        _emailController.text = routeArgs.prefilledEmail!;
      }
      if (routeArgs.successMessage != null &&
          routeArgs.successMessage!.isNotEmpty) {
        _resetSuccessMessage = routeArgs.successMessage;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(routeArgs.successMessage!),
              backgroundColor: AppColors.greenDark,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate() || _isLoading) {
      return;
    }

    HapticFeedback.lightImpact();

    setState(() {
      _isLoading = true;
    });

    final authService = AuthService();
    final result = await authService.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.success && result.user != null) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selamat datang, ${result.user!.nama}!'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      final targetRoute = AuthService.getDashboardRouteForRole(
        result.user!.role,
      );
      Navigator.pushReplacementNamed(context, targetRoute);
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _openRegisterPage() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterPage(),
      ),
    );
  }

    void _openForgotPassword() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      AppRoutes.forgotPassword,
      arguments: ForgotPasswordEmailArgs(
        initialEmail: _emailController.text.trim(),
      ),
    );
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
                const LoginTopHeader(),

                // 2. Form Card yang tumpang-tindih (Negative Margin Overlap)
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: LoginFormSheet(
                    formKey: _formKey,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    obscurePassword: _obscurePassword,
                    isLoading: _isLoading,
                    resetSuccessMessage: _resetSuccessMessage,
                    onTogglePassword: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    onLogin: _handleLogin,
                    onForgotPasswordTap: _openForgotPassword,
                    onRegisterTap: _openRegisterPage,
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
