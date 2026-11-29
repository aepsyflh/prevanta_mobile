import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';

/// Ornamen lingkaran latar belakang untuk kedalaman visual SplashScreen.
class SplashOrnamentCircles extends StatelessWidget {
  const SplashOrnamentCircles({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lingkaran besar — pojok kiri atas (ambient depth)
        Positioned(
          top: -60,
          left: -50,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
        ),
        // Lingkaran sedang — pojok kanan bawah (kontra visual)
        Positioned(
          bottom: -55,
          right: -45,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
        ),
        // Lingkaran kecil — floating tengah-kanan (glow fokus)
        Positioned(
          top: 120,
          right: 30,
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
        ),
        // Lingkaran mikro — kiri bawah (layering tambahan)
        Positioned(
          bottom: 180,
          left: 20,
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
        ),
      ],
    );
  }
}

/// Watermark ikon kesehatan samar di sudut kanan bawah SplashScreen.
class SplashWatermarkIcon extends StatelessWidget {
  const SplashWatermarkIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -20,
      bottom: 60,
      child: Icon(
        Icons.health_and_safety_rounded,
        size: 220,
        color: Colors.white.withValues(alpha: 0.055),
      ),
    );
  }
}

/// Frame logo glassmorphic dengan animasi scale & fade-in pada SplashScreen.
class SplashLogoFrame extends StatelessWidget {
  final AnimationController logoController;
  final Animation<double> logoScale;
  final Animation<double> logoOpacity;

  const SplashLogoFrame({
    super.key,
    required this.logoController,
    required this.logoScale,
    required this.logoOpacity,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logoController,
      builder: (context, child) {
        return FadeTransition(
          opacity: logoOpacity,
          child: Transform.scale(
            scale: logoScale.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.freshPinkStart.withValues(alpha: 0.35),
              blurRadius: 28,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.20),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.glassSurface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.glassBorder,
                  width: 1.5,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Luminous Backlight Core (Pusat cahaya lembut di balik logo)
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.65,
                        colors: [
                          AppColors.logoLuminousCore,
                          AppColors.logoLuminousHalo,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),

                  // Aset Logo
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Image.asset(
                      'assets/images/logo_prevanta.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.child_care_rounded,
                              size: 56,
                              color: AppColors.primary,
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
    );
  }
}

/// Tipografi nama aplikasi & tagline dengan animasi slide-up + fade-in.
class SplashTypography extends StatelessWidget {
  final Animation<double> textOpacity;
  final Animation<Offset> textSlide;

  const SplashTypography({
    super.key,
    required this.textOpacity,
    required this.textSlide,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: textOpacity,
      child: SlideTransition(
        position: textSlide,
        child: Column(
          children: [
            Text(
              'PREVANTA',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 2.5,
                shadows: [
                  Shadow(
                    color: AppColors.freshPinkStart.withValues(alpha: 0.40),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 1.5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Sistem Informasi Kesehatan\nAnak Terpadu',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.82),
                height: 1.5,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge kapsul glassmorphic "PORTAL POSYANDU TERPADU".
class SplashPortalBadge extends StatelessWidget {
  final Animation<double> badgeOpacity;
  final Animation<Offset> badgeSlide;

  const SplashPortalBadge({
    super.key,
    required this.badgeOpacity,
    required this.badgeSlide,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: badgeOpacity,
      child: SlideTransition(
        position: badgeSlide,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 13,
                color: AppColors.heroGold,
              ),
              const SizedBox(width: 7),
              Text(
                'PORTAL POSYANDU TERPADU',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Indikator titik loading animasi 3 titik di bagian bawah SplashScreen.
class SplashLoadingDots extends StatelessWidget {
  final int activeDot;

  const SplashLoadingDots({
    super.key,
    required this.activeDot,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = index == activeDot;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 20 : 7,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isActive
                ? Colors.white.withValues(alpha: 0.90)
                : Colors.white.withValues(alpha: 0.35),
          ),
        );
      }),
    );
  }
}
