import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/forgot_password_widgets.dart';

class ForgotPasswordResetScreen extends StatefulWidget {
  final ForgotPasswordResetArgs? args;
  final AuthService? authService;

  const ForgotPasswordResetScreen({
    super.key,
    this.args,
    this.authService,
  });

  @override
  State<ForgotPasswordResetScreen> createState() =>
      _ForgotPasswordResetScreenState();
}

class _ForgotPasswordResetScreenState extends State<ForgotPasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  late final AuthService _authService;

  ForgotPasswordResetArgs? _args;
  bool _didInitArgs = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  String? _statusMessage;
  String? _bannerErrorMessage;
  ForgotPasswordBannerType _bannerErrorType = ForgotPasswordBannerType.error;
  Map<String, String> _serverFieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitArgs) return;
    _didInitArgs = true;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final resolvedArgs =
        widget.args ??
        (routeArgs is ForgotPasswordResetArgs ? routeArgs : null);

    if (resolvedArgs == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRoutes.forgotPassword);
      });
      return;
    }

    _args = resolvedArgs;
    _statusMessage =
        resolvedArgs.initialStatusMessage ??
        'Kode OTP valid. Silakan buat kata sandi baru Anda.';
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _clearFieldError(String field) {
    if (_serverFieldErrors.containsKey(field)) {
      setState(() {
        _serverFieldErrors = Map<String, String>.from(_serverFieldErrors)
          ..remove(field);
      });
    }
  }

  Future<void> _confirmCancelFlow() async {
    final args = _args;
    if (_isSubmitting || args == null) return;

    final shouldLeave = await ForgotPasswordCancelDialog.show(context);
    if (shouldLeave == true && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
        arguments: LoginScreenArgs(prefilledEmail: args.email),
      );
    }
  }

  Future<void> _handleExpiredToken(String message) async {
    final args = _args;
    if (args == null) return;

    await ForgotPasswordExpiredTokenDialog.show(context, message: message);
    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.forgotPassword,
      arguments: ForgotPasswordEmailArgs(
        initialEmail: args.email,
        initialWarningMessage: message,
      ),
    );
  }

  Future<void> _handleSubmitReset() async {
    final args = _args;
    if (args == null) return;

    setState(() {
      _serverFieldErrors = const {};
      _bannerErrorMessage = null;
    });

    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isSubmitting = true;
    });

    // Password TIDAK di-trim sesuai aturan keamanan Prevanta v1.1
    final result = await _authService.resetPasswordWithOtp(
      email: args.email,
      resetToken: args.resetToken,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (result.success) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
        arguments: LoginScreenArgs(
          prefilledEmail: args.email,
          successMessage: result.message,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();

    if (result.isInvalidToken) {
      await _handleExpiredToken(result.message);
      return;
    }

    if (result.isRateLimited) {
      setState(() {
        _statusMessage = null;
        _bannerErrorType = ForgotPasswordBannerType.warning;
        _bannerErrorMessage = result.message;
      });
      return;
    }

    setState(() {
      _statusMessage = null;
      _serverFieldErrors = result.fieldErrors;
      _bannerErrorType = ForgotPasswordBannerType.error;
      _bannerErrorMessage = result.fieldErrors.isEmpty ? result.message : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    if (args == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmCancelFlow();
        }
      },
      child: ForgotPasswordScaffoldLayout(
        stepNumber: 3,
        headerIcon: Icons.lock_reset_rounded,
        title: 'Buat Kata Sandi Baru',
        subtitle:
            'Verifikasi akun ${args.maskedEmail} berhasil. Silakan masukkan kata sandi baru Anda.',
        backLabel: 'Batalkan',
        onBack: _confirmCancelFlow,
        child: ForgotPasswordResetFormSection(
          formKey: _formKey,
          passwordController: _passwordController,
          confirmPasswordController: _confirmPasswordController,
          obscurePassword: _obscurePassword,
          obscureConfirmPassword: _obscureConfirmPassword,
          isSubmitting: _isSubmitting,
          statusMessage: _statusMessage,
          bannerErrorMessage: _bannerErrorMessage,
          bannerErrorType: _bannerErrorType,
          serverFieldErrors: _serverFieldErrors,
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
          onFieldChanged: _clearFieldError,
          onSubmit: _handleSubmitReset,
        ),
      ),
    );
  }
}