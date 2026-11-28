import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';

enum ForgotPasswordBannerType { success, warning, error }

/// Warna border input konsisten dengan halaman Login Prevanta Mobile.
const Color kAuthFieldBorderColor = Color(0xFFE5DDD5);

/// Helper InputDecoration terpadu untuk layar autentikasi (selaras LoginPage).
InputDecoration buildAuthInputDecoration({
  required String hintText,
  required IconData prefixIcon,
  Widget? suffixIcon,
  String? errorText,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(
      color: AppColors.textMuted,
      fontSize: 13,
    ),
    errorText: errorText,
    errorMaxLines: 3,
    prefixIcon: Icon(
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
        color: kAuthFieldBorderColor,
        width: 1.1,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: kAuthFieldBorderColor,
        width: 1.1,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: AppColors.primary,
        width: 1.8,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: AppColors.red,
        width: 1.3,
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

/// Kerangka layar bersama untuk 3 langkah Lupa Kata Sandi (header freshPinkGradient + sheet #FFF7F8).
class ForgotPasswordScaffoldLayout extends StatelessWidget {
  final int stepNumber;
  final IconData headerIcon;
  final String title;
  final String subtitle;
  final String? backLabel;
  final VoidCallback? onBack;
  final Widget child;

  const ForgotPasswordScaffoldLayout({
    super.key,
    required this.stepNumber,
    required this.headerIcon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.backLabel,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.freshPinkStart,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight,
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
                          _buildHeader(context),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7F8),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(34),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 20,
                                    offset: const Offset(0, -6),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                              child: child,
                            ),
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

  Widget _buildHeader(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -18,
          left: -24,
          child: Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1.2,
              ),
            ),
          ),
        ),
        Positioned(
          top: 14,
          right: -20,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1.0,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onBack != null)
                TextButton.icon(
                  onPressed: onBack,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    minimumSize: const Size(44, 40),
                  ),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    backLabel ?? 'Kembali',
                    style: AppTextStyles.captionSemiBold.copyWith(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 13,
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
              const SizedBox(height: 6),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Text(
                        'Langkah $stepNumber dari 3',
                        style: AppTextStyles.badge.copyWith(
                          color: Colors.white,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFFFFF), Color(0xFFFFF5F7)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.freshPinkStart.withValues(
                              alpha: 0.32,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        headerIcon,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyRegular.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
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
      ],
    );
  }
}

/// Banner status inline untuk sukses (hijau), peringatan cooldown/rate limit (amber), dan error (merah).
class ForgotPasswordStatusBanner extends StatelessWidget {
  final ForgotPasswordBannerType type;
  final String message;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ForgotPasswordStatusBanner({
    super.key,
    required this.type,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color borderColor;
    final Color textColor;
    final IconData icon;

    switch (type) {
      case ForgotPasswordBannerType.success:
        bgColor = AppColors.greenTint;
        borderColor = AppColors.greenBorder;
        textColor = AppColors.greenDark;
        icon = Icons.check_circle_rounded;
      case ForgotPasswordBannerType.warning:
        bgColor = AppColors.amberTint;
        borderColor = AppColors.amberBorder;
        textColor = AppColors.amber;
        icon = Icons.schedule_rounded;
      case ForgotPasswordBannerType.error:
        bgColor = AppColors.redTint;
        borderColor = AppColors.redBorder;
        textColor = AppColors.red;
        icon = Icons.error_outline_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: AppTextStyles.captionSemiBold.copyWith(
                      color: textColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: AppTextStyles.bodyRegular.copyWith(
                    color: textColor,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onAction,
                    child: Text(
                      actionLabel!,
                      style: AppTextStyles.captionSemiBold.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 12.5,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol utama pill gradient khas Prevanta Mobile.
class ForgotPasswordPrimaryButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final IconData? icon;

  const ForgotPasswordPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = !isLoading && onPressed != null;

    return Opacity(
      opacity: isEnabled || isLoading ? 1.0 : 0.55,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryStrong],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.button.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(icon, size: 18, color: Colors.white),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// Widget 6 kotak input OTP berbasis 1 TextField transparan + 6 kotak visual interaktif.
/// Stabil untuk backspace Gboard/Samsung Keyboard, paste 6 digit sekaligus, & autofill OTP.
class OtpPinInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  const OtpPinInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hasError = false,
    this.enabled = true,
    this.onChanged,
    this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => focusNode.requestFocus() : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([controller, focusNode]),
            builder: (context, _) {
              final text = controller.text;
              final hasFocus = focusNode.hasFocus;

              return Row(
                children: List.generate(6, (index) {
                  final char = index < text.length ? text[index] : '';
                  final isFilled = char.isNotEmpty;
                  final isActive =
                      hasFocus &&
                      (index == text.length ||
                          (text.length == 6 && index == 5));

                  final Color borderColor = hasError
                      ? AppColors.red
                      : isActive
                      ? AppColors.primary
                      : isFilled
                      ? AppColors.primary.withValues(alpha: 0.65)
                      : kAuthFieldBorderColor;

                  final Color fillColor = hasError
                      ? AppColors.redTint
                      : isFilled
                      ? AppColors.primaryLight.withValues(alpha: 0.55)
                      : Colors.white;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 0 : 4,
                        right: index == 5 ? 0 : 4,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: borderColor,
                            width: isActive || hasError ? 1.8 : 1.2,
                          ),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.16,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          char,
                          style: AppTextStyles.h2.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: hasError
                                ? AppColors.red
                                : AppColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          // TextField transparan di atas 6 kotak agar tap, paste, backspace, dan autofill OTP native bekerja mulus.
          SizedBox(
            width: double.infinity,
            height: 54,
            child: Semantics(
              label: 'Masukkan 6 digit kode OTP',
              child: TextField(
                key: const Key('otp_hidden_input'),
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 6,
                showCursor: false,
                cursorColor: Colors.transparent,
                enableSuggestions: false,
                autocorrect: false,
                style: const TextStyle(
                  color: Colors.transparent,
                  fontSize: 1,
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  filled: false,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onChanged: (value) {
                  onChanged?.call(value);
                  if (value.length == 6) {
                    onCompleted?.call(value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Seksi form Langkah 1 Lupa Kata Sandi (Input Email + banner cooldown/rate limit + CTA).
class ForgotPasswordEmailFormSection extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final bool isWaiting;
  final bool isCooldownLock;
  final String buttonLabel;
  final String? bannerMessage;
  final ForgotPasswordBannerType bannerType;
  final String? emailServerError;
  final ValueChanged<String> onEmailChanged;
  final VoidCallback onSubmit;
  final VoidCallback onOpenExistingOtp;
  final VoidCallback onBackToLogin;

  const ForgotPasswordEmailFormSection({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.isWaiting,
    required this.isCooldownLock,
    required this.buttonLabel,
    required this.bannerType,
    required this.onEmailChanged,
    required this.onSubmit,
    required this.onOpenExistingOtp,
    required this.onBackToLogin,
    this.bannerMessage,
    this.emailServerError,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bannerMessage != null && bannerMessage!.isNotEmpty) ...[
            ForgotPasswordStatusBanner(
              type: isWaiting ? ForgotPasswordBannerType.warning : bannerType,
              title: isWaiting
                  ? (isCooldownLock
                        ? 'Tunggu Sebentar'
                        : 'Batas Permintaan Tercapai')
                  : null,
              message: bannerMessage!,
              actionLabel: isCooldownLock && isWaiting
                  ? 'Sudah menerima kode? Masukkan OTP'
                  : null,
              onAction: isCooldownLock && isWaiting ? onOpenExistingOtp : null,
            ),
            const SizedBox(height: 18),
          ],
          Text(
            'Alamat Email',
            style: AppTextStyles.h3.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextFormField(
              key: const Key('forgot_email_field'),
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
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
              decoration: buildAuthInputDecoration(
                hintText: 'Masukkan alamat email terdaftar',
                prefixIcon: Icons.mail_outline_rounded,
                errorText: emailServerError,
              ),
              onChanged: onEmailChanged,
              onFieldSubmitted: (_) {
                if (!isWaiting && !isLoading) {
                  onSubmit();
                }
              },
              validator: OrangTuaValidators.validateEmail,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Berlaku untuk seluruh akun terdaftar (Orang Tua, Kader, maupun Bidan) Posyandu Jambu 77.',
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 12,
              color: AppColors.textBody,
            ),
          ),
          const SizedBox(height: 26),
          ForgotPasswordPrimaryButton(
            label: buttonLabel,
            isLoading: isLoading,
            icon: isWaiting ? null : Icons.send_rounded,
            onPressed: isWaiting ? null : onSubmit,
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: isLoading ? null : onBackToLogin,
              child: Text(
                'Ingat kata sandi Anda? Kembali Masuk',
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seksi form Langkah 2 Lupa Kata Sandi (6 kotak OTP + tombol verifikasi + tombol kirim ulang ber-countdown).
class ForgotPasswordOtpFormSection extends StatelessWidget {
  final TextEditingController otpController;
  final FocusNode otpFocusNode;
  final int expiresInMinutes;
  final String? statusMessage;
  final String? errorMessage;
  final ForgotPasswordBannerType errorBannerType;
  final bool hasOtpError;
  final bool isVerifying;
  final bool isResending;
  final bool canVerify;
  final bool isResendLocked;
  final bool isHourlyRateLimitLock;
  final bool highlightResend;
  final String waitLabel;
  final ValueChanged<String> onOtpChanged;
  final VoidCallback onVerify;
  final VoidCallback onResend;

  const ForgotPasswordOtpFormSection({
    super.key,
    required this.otpController,
    required this.otpFocusNode,
    required this.expiresInMinutes,
    required this.errorBannerType,
    required this.hasOtpError,
    required this.isVerifying,
    required this.isResending,
    required this.canVerify,
    required this.isResendLocked,
    required this.isHourlyRateLimitLock,
    required this.highlightResend,
    required this.waitLabel,
    required this.onOtpChanged,
    required this.onVerify,
    required this.onResend,
    this.statusMessage,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (statusMessage != null && errorMessage == null) ...[
          ForgotPasswordStatusBanner(
            type: ForgotPasswordBannerType.success,
            message: statusMessage!,
          ),
          const SizedBox(height: 18),
        ],
        if (errorMessage != null) ...[
          ForgotPasswordStatusBanner(
            type: errorBannerType,
            title: errorBannerType == ForgotPasswordBannerType.warning
                ? 'Batas Percobaan / Waktu Tunggu'
                : 'Verifikasi Gagal',
            message:
                isHourlyRateLimitLock &&
                    isResendLocked &&
                    errorBannerType == ForgotPasswordBannerType.warning
                ? 'Terlalu banyak permintaan kode OTP. Silakan coba lagi dalam $waitLabel.'
                : errorMessage!,
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'Kode OTP (6 Digit Angka)',
          style: AppTextStyles.h3.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 10),
        OtpPinInputField(
          controller: otpController,
          focusNode: otpFocusNode,
          hasError: hasOtpError,
          enabled: !isVerifying && !isResending,
          onChanged: onOtpChanged,
        ),
        const SizedBox(height: 12),
        Text(
          'Kode berlaku $expiresInMinutes menit. Anda bisa langsung menempel (paste) 6 digit kode dari email. Belum masuk? Cek folder Spam atau Promosi.',
          style: AppTextStyles.captionRegular.copyWith(
            fontSize: 12,
            color: AppColors.textBody,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 24),
        ForgotPasswordPrimaryButton(
          label: 'Verifikasi Kode OTP',
          isLoading: isVerifying,
          icon: Icons.arrow_forward_rounded,
          onPressed: canVerify ? onVerify : null,
        ),
        const SizedBox(height: 24),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 18),
        Center(
          child: Column(
            children: [
              Text(
                'Tidak menerima kode OTP?',
                style: AppTextStyles.captionRegular.copyWith(
                  fontSize: 12.5,
                  color: AppColors.textBody,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('resend_otp_button'),
                onPressed: (!isResendLocked && !isResending && !isVerifying)
                    ? onResend
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: highlightResend
                      ? AppColors.primaryDark
                      : AppColors.primary,
                  side: BorderSide(
                    color: isResendLocked
                        ? AppColors.border
                        : (highlightResend
                              ? AppColors.primaryDark
                              : AppColors.primary),
                    width: highlightResend && !isResendLocked ? 1.6 : 1.2,
                  ),
                  backgroundColor: highlightResend && !isResendLocked
                      ? AppColors.primaryLight
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: isResending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(
                        isResendLocked
                            ? (isHourlyRateLimitLock
                                  ? 'Coba kirim ulang dalam $waitLabel'
                                  : 'Kirim ulang kode dalam $waitLabel')
                            : 'Kirim Ulang Kode OTP',
                        style: AppTextStyles.captionSemiBold.copyWith(
                          fontSize: 13,
                          color: isResendLocked
                              ? AppColors.textMuted
                              : AppColors.primary,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seksi form Langkah 3 Lupa Kata Sandi (Kata Sandi Baru + Konfirmasi 8–64 karakter + CTA).
class ForgotPasswordResetFormSection extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isSubmitting;
  final String? statusMessage;
  final String? bannerErrorMessage;
  final ForgotPasswordBannerType bannerErrorType;
  final Map<String, String> serverFieldErrors;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final ValueChanged<String> onFieldChanged;
  final VoidCallback onSubmit;

  const ForgotPasswordResetFormSection({
    super.key,
    required this.formKey,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.isSubmitting,
    required this.bannerErrorType,
    required this.serverFieldErrors,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onFieldChanged,
    required this.onSubmit,
    this.statusMessage,
    this.bannerErrorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (statusMessage != null && bannerErrorMessage == null) ...[
            ForgotPasswordStatusBanner(
              type: ForgotPasswordBannerType.success,
              message: statusMessage!,
            ),
            const SizedBox(height: 18),
          ],
          if (bannerErrorMessage != null) ...[
            ForgotPasswordStatusBanner(
              type: bannerErrorType,
              title: bannerErrorType == ForgotPasswordBannerType.warning
                  ? 'Terlalu Banyak Percobaan'
                  : 'Gagal Menyimpan Kata Sandi',
              message: bannerErrorMessage!,
            ),
            const SizedBox(height: 18),
          ],
          Text(
            'Kata Sandi Baru',
            style: AppTextStyles.h3.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('reset_new_password_field'),
            controller: passwordController,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.passwordMaxLength,
              ),
            ],
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
            ),
            decoration: buildAuthInputDecoration(
              hintText: '8–64 karakter',
              prefixIcon: Icons.lock_outline_rounded,
              errorText: serverFieldErrors['password'],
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
            onChanged: (_) => onFieldChanged('password'),
            validator: OrangTuaValidators.validateRegisterPassword,
          ),
          const SizedBox(height: 6),
          Text(
            '8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka.',
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 12,
              color: AppColors.textBody,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Konfirmasi Kata Sandi Baru',
            style: AppTextStyles.h3.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('reset_confirm_password_field'),
            controller: confirmPasswordController,
            obscureText: obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                OrangTuaValidators.passwordMaxLength,
              ),
            ],
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
            ),
            decoration: buildAuthInputDecoration(
              hintText: 'Ulangi kata sandi baru',
              prefixIcon: Icons.verified_user_outlined,
              errorText: serverFieldErrors['password_confirmation'],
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
            onChanged: (_) => onFieldChanged('password_confirmation'),
            onFieldSubmitted: (_) => onSubmit(),
            validator: (value) =>
                OrangTuaValidators.validateRegisterPasswordConfirmation(
                  value,
                  password: passwordController.text,
                ),
          ),
          const SizedBox(height: 28),
          ForgotPasswordPrimaryButton(
            label: 'Simpan Kata Sandi Baru',
            isLoading: isSubmitting,
            icon: Icons.check_circle_outline_rounded,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

/// Dialog konfirmasi pembatalan alur Atur Ulang Kata Sandi pada Langkah 3.
class ForgotPasswordCancelDialog extends StatelessWidget {
  const ForgotPasswordCancelDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const ForgotPasswordCancelDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'Batalkan Atur Ulang Sandi?',
        style: AppTextStyles.h3.copyWith(fontSize: 16),
      ),
      content: Text(
        'Sesi verifikasi OTP Anda akan dibatalkan dan Anda perlu meminta kode OTP baru jika ingin mengatur ulang kata sandi lagi.',
        style: AppTextStyles.bodyRegular.copyWith(fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Lanjutkan'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
          ),
          child: const Text('Ya, Batalkan'),
        ),
      ],
    );
  }
}

/// Dialog pemberitahuan bahwa sesi reset_token (>15 menit / sudah terpakai) telah kedaluwarsa.
class ForgotPasswordExpiredTokenDialog extends StatelessWidget {
  final String message;

  const ForgotPasswordExpiredTokenDialog({
    super.key,
    required this.message,
  });

  static Future<void> show(BuildContext context, {required String message}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ForgotPasswordExpiredTokenDialog(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'Sesi Reset Kedaluwarsa',
        style: AppTextStyles.h3.copyWith(fontSize: 16),
      ),
      content: Text(
        message,
        style: AppTextStyles.bodyRegular.copyWith(fontSize: 13),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
          ),
          child: const Text('Minta OTP Baru'),
        ),
      ],
    );
  }
}
