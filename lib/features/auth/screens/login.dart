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

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _didApplyRouteArgs = false;
  String? _resetSuccessMessage;

  // ── Controllers Animasi ──────────────────────────────────────────
  late final AnimationController _entranceController;
  late final AnimationController _bubbleController;

  // ── Tweens Animasi Entrance ──────────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;
  late final Animation<double> _formElementsFade;

  // ── Tweens Animasi Floating Bubble Latar Belakang ────────────────
  late final Animation<double> _bubbleFloat;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _entranceController.forward();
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

  void _setupAnimations() {
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.08, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.05, 0.45, curve: Curves.easeOut),
      ),
    );

    _titleSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.20, 0.70, curve: Curves.easeOutCubic),
          ),
        );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.60, curve: Curves.easeOut),
      ),
    );

    _sheetSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.30, 0.88, curve: Curves.easeOutCubic),
          ),
        );
    _sheetFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.30, 0.75, curve: Curves.easeOut),
      ),
    );

    _formElementsFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 1.0, curve: Curves.easeOut),
      ),
    );

    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);

    _bubbleFloat = Tween<double>(begin: -7.0, end: 7.0).animate(
      CurvedAnimation(parent: _bubbleController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _entranceController.dispose();
    _bubbleController.dispose();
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
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.freshPinkStart,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenSize.height,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.freshPinkGradient,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          LoginTopHeader(
                            bubbleFloat: _bubbleFloat,
                            entranceController: _entranceController,
                            logoFade: _logoFade,
                            logoScale: _logoScale,
                            titleSlide: _titleSlide,
                            titleFade: _titleFade,
                          ),
                          LoginFormSheet(
                            sheetSlide: _sheetSlide,
                            sheetFade: _sheetFade,
                            formElementsFade: _formElementsFade,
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
