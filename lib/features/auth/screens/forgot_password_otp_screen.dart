import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/forgot_password_widgets.dart';

class ForgotPasswordOtpScreen extends StatefulWidget {
  final ForgotPasswordOtpArgs? args;
  final AuthService? authService;

  const ForgotPasswordOtpScreen({
    super.key,
    this.args,
    this.authService,
  });

  @override
  State<ForgotPasswordOtpScreen> createState() =>
      _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen>
    with WidgetsBindingObserver {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  late final AuthService _authService;

  ForgotPasswordOtpArgs? _args;
  bool _didInitArgs = false;

  bool _isVerifying = false;
  bool _isResending = false;
  bool _hasOtpError = false;
  bool _highlightResend = false;

  String? _statusMessage;
  String? _errorMessage;
  ForgotPasswordBannerType _errorBannerType = ForgotPasswordBannerType.error;

  bool _isHourlyRateLimitLock = false;
  DateTime? _resendAvailableAt;
  int _remainingResendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authService = widget.authService ?? AuthService();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitArgs) return;
    _didInitArgs = true;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final resolvedArgs =
        widget.args ?? (routeArgs is ForgotPasswordOtpArgs ? routeArgs : null);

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
        'Kode OTP 6 digit telah terkirim ke email Anda. Silakan periksa kotak masuk atau folder spam.';

    if (resolvedArgs.cooldownSeconds > 0) {
      _startResendTimer(
        resolvedArgs.cooldownSeconds,
        isHourlyRateLimit: resolvedArgs.cooldownSeconds > 60,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _resendTimer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncRemainingResend();
    }
  }

  void _startResendTimer(int seconds, {required bool isHourlyRateLimit}) {
    _resendTimer?.cancel();
    if (seconds <= 0) {
      setState(() {
        _resendAvailableAt = null;
        _remainingResendSeconds = 0;
        _isHourlyRateLimitLock = false;
      });
      return;
    }

    _resendAvailableAt = DateTime.now().add(Duration(seconds: seconds));
    _isHourlyRateLimitLock = isHourlyRateLimit;
    _remainingResendSeconds = seconds;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncRemainingResend();
    });
  }

  void _syncRemainingResend() {
    final target = _resendAvailableAt;
    if (target == null || !mounted) return;

    final diff = target.difference(DateTime.now()).inSeconds;
    if (diff <= 0) {
      _resendTimer?.cancel();
      setState(() {
        _resendAvailableAt = null;
        _remainingResendSeconds = 0;
        _isHourlyRateLimitLock = false;
      });
    } else if (diff != _remainingResendSeconds) {
      setState(() {
        _remainingResendSeconds = diff;
      });
    }
  }

  Future<void> _handleVerifyOtp() async {
    final args = _args;
    if (args == null) return;

    final validationError = OrangTuaValidators.validateOtp(_otpController.text);
    if (validationError != null) {
      setState(() {
        _hasOtpError = true;
        _errorBannerType = ForgotPasswordBannerType.error;
        _errorMessage = validationError;
      });
      return;
    }

    if (_isVerifying || _isResending) return;

    HapticFeedback.lightImpact();
    setState(() {
      _isVerifying = true;
      _hasOtpError = false;
      _errorMessage = null;
    });

    final result = await _authService.verifyPasswordOtp(
      email: args.email,
      otp: _otpController.text,
    );

    if (!mounted) return;

    setState(() {
      _isVerifying = false;
    });

    if (result.success &&
        result.resetToken != null &&
        result.resetToken!.isNotEmpty) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.forgotPasswordReset,
        arguments: ForgotPasswordResetArgs(
          email: result.email ?? args.email,
          maskedEmail: result.maskedEmail ?? args.maskedEmail,
          resetToken: result.resetToken!,
          expiresInSeconds: result.expiresInSeconds ?? 900,
          initialStatusMessage: result.message,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    _otpController.clear();

    if (result.isRateLimited) {
      setState(() {
        _hasOtpError = true;
        _statusMessage = null;
        _errorBannerType = ForgotPasswordBannerType.warning;
        _errorMessage = result.message;
      });
      return;
    }

    setState(() {
      _hasOtpError = true;
      _statusMessage = null;
      _highlightResend = result.shouldRequestNewOtp;
      _errorBannerType = ForgotPasswordBannerType.error;
      _errorMessage = result.fieldErrors['otp'] ?? result.message;
    });
  }

  Future<void> _handleResendOtp() async {
    final args = _args;
    if (args == null || _isResending || _isVerifying || _remainingResendSeconds > 0) {
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isResending = true;
      _errorMessage = null;
      _hasOtpError = false;
    });

    final result = await _authService.requestPasswordOtp(
      email: args.email,
      isResend: true,
    );

    if (!mounted) return;

    setState(() {
      _isResending = false;
    });

    if (result.success) {
      HapticFeedback.mediumImpact();
      _otpController.clear();
      setState(() {
        _highlightResend = false;
        _errorMessage = null;
        _statusMessage = result.message;
      });
      _startResendTimer(
        result.cooldownRemainingSeconds ?? 60,
        isHourlyRateLimit: false,
      );
      return;
    }

    HapticFeedback.heavyImpact();

    if (result.isCooldown || result.isRateLimited) {
      final retrySec = result.effectiveRetrySeconds;
      setState(() {
        _statusMessage = null;
        _errorBannerType = ForgotPasswordBannerType.warning;
        _errorMessage = result.message;
      });
      if (retrySec > 0) {
        _startResendTimer(
          retrySec,
          isHourlyRateLimit: result.isRateLimited,
        );
      }
      return;
    }

    setState(() {
      _statusMessage = null;
      _errorBannerType = ForgotPasswordBannerType.error;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    if (args == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final bool canVerify =
        _otpController.text.length == OrangTuaValidators.otpExactLength &&
        !_isVerifying &&
        !_isResending;
    final bool isResendLocked = _remainingResendSeconds > 0;
    final String waitLabel = isResendLocked
        ? ((!_isHourlyRateLimitLock && _remainingResendSeconds <= 60)
              ? '$_remainingResendSeconds detik'
              : OrangTuaValidators.formatWaitDuration(_remainingResendSeconds))
        : '';

    return ForgotPasswordScaffoldLayout(
      stepNumber: 2,
      headerIcon: Icons.verified_user_outlined,
      title: 'Verifikasi Kode OTP',
      subtitle:
          'Masukkan 6 digit kode OTP yang dikirim ke ${args.maskedEmail}.',
      backLabel: 'Ganti Email',
      onBack: () => Navigator.of(context).maybePop(),
      child: ForgotPasswordOtpFormSection(
        otpController: _otpController,
        otpFocusNode: _otpFocusNode,
        expiresInMinutes: (args.expiresInSeconds / 60).round(),
        statusMessage: _statusMessage,
        errorMessage: _errorMessage,
        errorBannerType: _errorBannerType,
        hasOtpError: _hasOtpError,
        isVerifying: _isVerifying,
        isResending: _isResending,
        canVerify: canVerify,
        isResendLocked: isResendLocked,
        isHourlyRateLimitLock: _isHourlyRateLimitLock,
        highlightResend: _highlightResend,
        waitLabel: waitLabel,
        onOtpChanged: (_) {
          setState(() {
            if (_hasOtpError) {
              _hasOtpError = false;
            }
          });
        },
        onVerify: _handleVerifyOtp,
        onResend: _handleResendOtp,
      ),
    );
  }
}