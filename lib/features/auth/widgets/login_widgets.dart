import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/auth/widgets/forgot_password_widgets.dart';

/// Header atas LoginPage berisi bubble melayang animasi, logo card 3D timbul, dan judul sapaan.
class LoginTopHeader extends StatelessWidget {
  final Animation<double> bubbleFloat;
  final AnimationController entranceController;
  final Animation<double> logoFade;
  final Animation<double> logoScale;
  final Animation<Offset> titleSlide;
  final Animation<double> titleFade;

  const LoginTopHeader({
    super.key,
    required this.bubbleFloat,
    required this.entranceController,
    required this.logoFade,
    required this.logoScale,
    required this.titleSlide,
    required this.titleFade,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Lingkaran dekoratif 1 (Kiri Atas)
        AnimatedBuilder(
          animation: bubbleFloat,
          builder: (context, child) {
            return Positioned(
              top: 8 + bubbleFloat.value,
              left: -20,
              child: child!,
            );
          },
          child: Container(
            width: 135,
            height: 135,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1.5,
              ),
            ),
          ),
        ),

        // Lingkaran dekoratif 2 (Kanan Atas)
        AnimatedBuilder(
          animation: bubbleFloat,
          builder: (context, child) {
            return Positioned(
              top: 22 - bubbleFloat.value,
              right: -15,
              child: child!,
            );
          },
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1.2,
              ),
            ),
          ),
        ),

        // Lingkaran dekoratif 3 (Kiri Tengah)
        AnimatedBuilder(
          animation: bubbleFloat,
          builder: (context, child) {
            return Positioned(
              top: 130 + (bubbleFloat.value * 0.7),
              left: 20,
              child: child!,
            );
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1.0,
              ),
            ),
          ),
        ),

        // Lingkaran dekoratif 4 (Kanan Bawah)
        AnimatedBuilder(
          animation: bubbleFloat,
          builder: (context, child) {
            return Positioned(
              top: 142 - (bubbleFloat.value * 0.6),
              right: 24,
              child: child!,
            );
          },
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.05),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.0,
              ),
            ),
          ),
        ),

        // Watermark Ikon Kesehatan Samar
        Positioned(
          right: 10,
          bottom: 10,
          child: Icon(
            Icons.health_and_safety_rounded,
            size: 110,
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),

        // Konten Header: Logo Card 3D Timbul, Judul & Subjudul
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: entranceController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: logoFade,
                    child: Transform.scale(
                      scale: logoScale.value,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 98,
                  height: 98,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFFFF9FA),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: Colors.white,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.freshPinkStart.withValues(alpha: 0.35),
                        blurRadius: 26,
                        spreadRadius: 2,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 8,
                        spreadRadius: -2,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.90),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(13),
                  child: Image.asset(
                    'assets/images/logo_prevanta.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Prevanta',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SlideTransition(
                position: titleSlide,
                child: FadeTransition(
                  opacity: titleFade,
                  child: Column(
                    children: [
                      Text(
                        'Selamat Datang',
                        style: AppTextStyles.h1.copyWith(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Lanjutkan perjalanan untuk mendukung pertumbuhan si kecil',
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bottom sheet form LoginPage berisi input email, kata sandi, tautan opsional lupa kata sandi,
/// tombol masuk gradient, dan tautan daftar orang tua.
class LoginFormSheet extends StatelessWidget {
  final Animation<Offset> sheetSlide;
  final Animation<double> sheetFade;
  final Animation<double> formElementsFade;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final String? resetSuccessMessage;
  final VoidCallback onTogglePassword;
  final VoidCallback onLogin;
  final VoidCallback? onForgotPasswordTap;
  final VoidCallback onRegisterTap;

  const LoginFormSheet({
    super.key,
    required this.sheetSlide,
    required this.sheetFade,
    required this.formElementsFade,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onLogin,
    required this.onRegisterTap,
    this.resetSuccessMessage,
    this.onForgotPasswordTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SlideTransition(
        position: sheetSlide,
        child: FadeTransition(
          opacity: sheetFade,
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
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
            child: FadeTransition(
              opacity: formElementsFade,
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (resetSuccessMessage != null) ...[
                      ForgotPasswordStatusBanner(
                        type: ForgotPasswordBannerType.success,
                        message: resetSuccessMessage!,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Label Email
                    Text(
                      'Email',
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Input Email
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
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                        decoration: buildAuthInputDecoration(
                          hintText: 'Masukkan alamat email anda',
                          prefixIcon: Icons.mail_outline_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!value.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Label Kata Sandi
                    Text(
                      'Kata sandi',
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Input Kata Sandi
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
                        controller: passwordController,
                        obscureText: obscurePassword,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                        decoration: buildAuthInputDecoration(
                          hintText: 'Masukkan kata sandi',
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
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ),

                    if (onForgotPasswordTap != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const Key('forgot_password_link'),
                          onPressed: isLoading ? null : onForgotPasswordTap,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            minimumSize: const Size(44, 40),
                            tapTargetSize: MaterialTapTargetSize.padded,
                          ),
                          child: Text(
                            'Lupa kata sandi?',
                            style: AppTextStyles.bodySemiBold.copyWith(
                              fontSize: 13,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ] else
                      const SizedBox(height: 28),

                    // Tombol Masuk
                    ForgotPasswordPrimaryButton(
                      label: 'Masuk',
                      isLoading: isLoading,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: isLoading ? null : onLogin,
                    ),
                    const SizedBox(height: 24),

                    // Link Daftar Orang Tua
                    Center(
                      child: GestureDetector(
                        onTap: onRegisterTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: AppTextStyles.bodyRegular.copyWith(
                                fontSize: 13,
                                color: AppColors.textBody,
                              ),
                              children: const [
                                TextSpan(text: 'Belum punya akun? '),
                                TextSpan(
                                  text: 'Daftar',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(text: ' sebagai orang tua'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
