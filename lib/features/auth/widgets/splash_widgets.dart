import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Ornamen lingkaran latar belakang untuk kedalaman visual SplashScreen Deep Berry
class SplashOrnamentCircles extends StatelessWidget {
  const SplashOrnamentCircles({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lingkaran besar — pojok kiri atas
        Positioned(
          top: -70,
          left: -60,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.04),
            ),
          ),
        ),
        // Lingkaran sedang — pojok kanan bawah
        Positioned(
          bottom: -60,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.035),
            ),
          ),
        ),
        // Lingkaran aksen tengah kanan
        Positioned(
          top: 140,
          right: 20,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.03),
            ),
          ),
        ),
      ],
    );
  }
}

/// Watermark ikon kesehatan samar di sudut kanan bawah SplashScreen
class SplashWatermarkIcon extends StatelessWidget {
  const SplashWatermarkIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -25,
      bottom: 40,
      child: Icon(
        Icons.health_and_safety_rounded,
        size: 200,
        color: Colors.white.withValues(alpha: 0.03),
      ),
    );
  }
}

/// Frame Logo Solid Putih Murni — Tajam, Berwibawa & Tidak Tenggelam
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
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: [
            // Ambient deep glow
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 28,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
            // Subtle crisp border glow
            BoxShadow(
              color: const Color(0xFFBE3455).withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(15),
        child: Image.asset(
          'assets/images/logo_prevanta.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Center(
            child: Icon(
              Icons.favorite_rounded,
              size: 44,
              color: Color(0xFFBE3455),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tipografi Nama Aplikasi & Tagline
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
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 3.5,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 2,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sistem Terintegrasi Pencegahan Stunting\n& KMS Digital Balita',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.88),
                height: 1.5,
                letterSpacing: 0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge Kapsul Resmi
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_rounded,
                size: 13,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 6),
              Text(
                'STANDAR PELAYANAN POSYANDU & KEMENKES RI',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Indikator titik loading animasi 3 titik di bagian bawah SplashScreen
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
          margin: const EdgeInsets.symmetric(horizontal: 3.5),
          width: isActive ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: isActive
                ? Colors.white
                : Colors.white.withValues(alpha: 0.3),
          ),
        );
      }),
    );
  }
}
