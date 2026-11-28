import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/forgot_password_widgets.dart';

class ForgotPasswordEmailScreen extends StatefulWidget {
  final ForgotPasswordEmailArgs? args;
  final AuthService? authService;

  const ForgotPasswordEmailScreen({
    super.key,
    this.args,
    this.authService,
  });

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  late final AuthService _authService;
  bool _didInitArgs = false;

  bool _isLoading = false;
  String? _emailServerError;
  String? _bannerMessage;
  ForgotPasswordBannerType _bannerType = ForgotPasswordBannerType.error;

  bool _isCooldownLock = false;
  String? _cooldownEmail;
  String? _cooldownMaskedEmail;
  DateTime? _waitEndTime;
  int _remainingWaitSeconds = 0;
  Timer? _waitTimer;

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
        widget.args ??
        (routeArgs is ForgotPasswordEmailArgs ? routeArgs : null);

    if (resolvedArgs != null) {
      final initialEmail = resolvedArgs.initialEmail?.trim() ?? '';
      if (initialEmail.isNotEmpty) {
        _emailController.text = initialEmail;
      }

      final initialWarning = resolvedArgs.initialWarningMessage;
      if (initialWarning != null && initialWarning.isNotEmpty) {
        _bannerType = ForgotPasswordBannerType.warning;
        _bannerMessage = initialWarning;
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _waitTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncRemainingWait();
    }
  }

  void _startWaitTimer(int seconds, {required bool isCooldown}) {
    _waitTimer?.cancel();
    if (seconds <= 0) {
      setState(() {
        _waitEndTime = null;
        _remainingWaitSeconds = 0;
        _isCooldownLock = false;
      });
      return;
    }

    _waitEndTime = DateTime.now().add(Duration(seconds: seconds));
    _isCooldownLock = isCooldown;
    _remainingWaitSeconds = seconds;

    _waitTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncRemainingWait();
    });
  }

  void _syncRemainingWait() {
    final endTime = _waitEndTime;
    if (endTime == null || !mounted) return;

    final diff = endTime.difference(DateTime.now()).inSeconds;
    if (diff <= 0) {
      _waitTimer?.cancel();
      setState(() {
        _waitEndTime = null;
        _remainingWaitSeconds = 0;
        _isCooldownLock = false;
      });
    } else if (diff != _remainingWaitSeconds) {
      setState(() {
        _remainingWaitSeconds = diff;
      });
    }
  }

  Future<void> _handleSendOtp() async {
    final normalizedEmail = OrangTuaValidators.normalizeEmail(
      _emailController.text,
    );
    if (_emailController.text != normalizedEmail) {
      _emailController.text = normalizedEmail;
    }

    setState(() {
      _emailServerError = null;
      _bannerMessage = null;
    });

    if (!_formKey.currentState!.validate() || _isLoading) {
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
    });

    final result = await _authService.requestPasswordOtp(
      email: normalizedEmail,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.success) {
      HapticFeedback.mediumImpact();
      final targetEmail = result.email ?? normalizedEmail;
      final masked =
          result.maskedEmail ?? OrangTuaValidators.maskEmail(targetEmail);

      Navigator.of(context).pushNamed(
        AppRoutes.forgotPasswordVerifyOtp,
        arguments: ForgotPasswordOtpArgs(
          email: targetEmail,
          maskedEmail: masked,
          cooldownSeconds: result.cooldownRemainingSeconds ?? 60,
          expiresInSeconds: result.expiresInSeconds ?? 600,
          initialStatusMessage: result.message,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();

    if (result.isNotFound) {
      setState(() {
        _emailServerError = result.fieldErrors['email'] ?? result.message;
      });
      return;
    }

    if (result.isCooldown) {
      final retrySec = result.effectiveRetrySeconds > 0
          ? result.effectiveRetrySeconds
          : 60;
      setState(() {
        _cooldownEmail = result.email ?? normalizedEmail;
        _cooldownMaskedEmail =
            result.maskedEmail ?? OrangTuaValidators.maskEmail(normalizedEmail);
        _bannerType = ForgotPasswordBannerType.warning;
        _bannerMessage = result.message;
      });
      _startWaitTimer(retrySec, isCooldown: true);
      return;
    }

    if (result.isRateLimited) {
      final retrySec = result.effectiveRetrySeconds;
      setState(() {
        _bannerType = ForgotPasswordBannerType.warning;
        _bannerMessage = result.message;
      });
      if (retrySec > 0) {
        _startWaitTimer(retrySec, isCooldown: false);
      }
      return;
    }

    if (result.fieldErrors.containsKey('email')) {
      setState(() {
        _emailServerError = result.fieldErrors['email'];
      });
      return;
    }

    setState(() {
      _bannerType = ForgotPasswordBannerType.error;
      _bannerMessage = result.message;
    });
  }

  void _openExistingOtpScreen() {
    final email =
        _cooldownEmail ??
        OrangTuaValidators.normalizeEmail(_emailController.text);
    final masked = _cooldownMaskedEmail ?? OrangTuaValidators.maskEmail(email);

    Navigator.of(context).pushNamed(
      AppRoutes.forgotPasswordVerifyOtp,
      arguments: ForgotPasswordOtpArgs(
        email: email,
        maskedEmail: masked,
        cooldownSeconds: _remainingWaitSeconds,
        initialStatusMessage:
            'Silakan masukkan 6 digit kode OTP yang sebelumnya telah dikirim ke email Anda.',
      ),
    );
  }

  String _formatWaitLabel() {
    if (_isCooldownLock && _remainingWaitSeconds <= 60) {
      return '$_remainingWaitSeconds detik';
    }
    return OrangTuaValidators.formatWaitDuration(_remainingWaitSeconds);
  }

  String? _resolveBannerText() {
    if (_remainingWaitSeconds > 0) {
      final waitText = _formatWaitLabel();
      if (_isCooldownLock) {
        return 'Mohon tunggu $waitText sebelum meminta kode OTP baru.';
      }
      return 'Terlalu banyak permintaan kode OTP. Silakan coba lagi dalam $waitText.';
    }
    return _bannerMessage;
  }

  @override
  Widget build(BuildContext context) {
    final bool isWaiting = _remainingWaitSeconds > 0;
    final String buttonLabel = isWaiting
        ? 'Coba lagi dalam ${_formatWaitLabel()}'
        : 'Kirim Kode OTP';

    return ForgotPasswordScaffoldLayout(
      stepNumber: 1,
      headerIcon: Icons.mark_email_unread_outlined,
      title: 'Lupa Kata Sandi?',
      subtitle:
          'Masukkan email akun Anda untuk menerima kode verifikasi (OTP) 6 digit.',
      backLabel: 'Kembali ke Masuk',
      onBack: () => Navigator.of(context).maybePop(),
      child: ForgotPasswordEmailFormSection(
        formKey: _formKey,
        emailController: _emailController,
        isLoading: _isLoading,
        isWaiting: isWaiting,
        isCooldownLock: _isCooldownLock,
        buttonLabel: buttonLabel,
        bannerMessage: _resolveBannerText(),
        bannerType: _bannerType,
        emailServerError: _emailServerError,
        onEmailChanged: (_) {
          if (_emailServerError != null) {
            setState(() {
              _emailServerError = null;
            });
          }
        },
        onSubmit: _handleSendOtp,
        onOpenExistingOtp: _openExistingOtpScreen,
        onBackToLogin: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
