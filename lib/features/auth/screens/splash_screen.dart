import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';

/// Splash screen elegan Prevanta dengan animasi bertahap, visual depth,
/// dan pengecekan sesi otomatis (Auto-Login via SharedPreferences).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Animasi Controllers ──────────────────────────────────────────
  late final AnimationController _logoController;
  late final AnimationController _textController;
  late final AnimationController _badgeController;
  late final AnimationController _dotsController;
  late final AnimationController _exitController;

  // ── Animasi Values ───────────────────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _badgeSlide;
  late final Animation<double> _badgeOpacity;
  late final Animation<double> _exitOpacity;

  // ── Loading dots state ───────────────────────────────────────────
  int _activeDot = 0;
  Timer? _dotsTimer;

  @override
  void initState() {
    super.initState();

    // Sembunyikan status bar untuk tampilan full-immersive
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    // ── Logo: scale + fade in (800ms) ────────────────────────────
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );

    // ── Teks: slide up + fade in (600ms) ─────────────────────────
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    // ── Badge: slide up + fade in (400ms) ────────────────────────
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _badgeSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _badgeController, curve: Curves.easeOutBack),
    );
    _badgeOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _badgeController, curve: Curves.easeOut),
    );

    // ── Dots: controller animasi dots ───────────────────────────
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // ── Exit: fade out screen ─────────────────────────────────────
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeIn),
    );
  }

  Future<void> _startSequence() async {
    // Mulai restore session dari SharedPreferences di background
    final sessionCheckFuture = AuthService().restoreSession();

    // Step 1: Logo muncul
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    _logoController.forward();

    // Step 2: Teks muncul setelah logo
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _textController.forward();

    // Step 3: Badge muncul
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _badgeController.forward();

    // Step 4: Loading dots mulai berputar
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _startDotsAnimation();

    // Step 5: Tahan sebentar agar animasi dinikmati secara estetik
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;

    // Tunggu hasil pengecekan sesi selesai
    final hasSession = await sessionCheckFuture;

    _dotsTimer?.cancel();
    await _exitController.forward();
    if (!mounted) return;

    // Tentukan rute navigasi berdasarkan status sesi & role
    if (hasSession && AuthService.isAuthenticated) {
      // Sinkronkan data profil terbaru dari server (termasuk perubahan foto dari website)
      // di background agar ValueNotifier & SharedPreferences langsung terbarui.
      unawaited(AuthService().getProfile());
      final targetRoute = AuthService.getDashboardRouteForRole(
        AuthService.currentUser?.role,
      );
      Navigator.of(context).pushReplacementNamed(targetRoute);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  void _startDotsAnimation() {
    _dotsTimer = Timer.periodic(const Duration(milliseconds: 350), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _activeDot = (_activeDot + 1) % 3;
      });
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _badgeController.dispose();
    _dotsController.dispose();
    _exitController.dispose();
    _dotsTimer?.cancel();
    super.dispose();
  }

  // ── BUILD ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _exitOpacity,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          // Gradasi Segar & Bersahabat khas Prevanta (Terdaftar di AppColors)
          decoration: const BoxDecoration(
            gradient: AppColors.freshPinkGradient,
          ),
          child: Stack(
            children: [
              // ── Ornamen Lingkaran Latar (Visual Depth) ───────────
              _buildOrnamentCircles(),

              // ── Watermark Icon Samar ──────────────────────────────
              _buildWatermark(),

              // ── Konten Utama ──────────────────────────────────────
              _buildMainContent(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Layer 1: Ornamen Lingkaran ───────────────────────────────────
  Widget _buildOrnamentCircles() {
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

  // ── Layer 2: Watermark Icon ───────────────────────────────────────
  Widget _buildWatermark() {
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

  // ── Layer 3: Konten Utama (Center) ───────────────────────────────
  Widget _buildMainContent() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // Logo + Glassmorphic Frame
            _buildLogo(),
            const SizedBox(height: 32),

            // Nama Aplikasi + Tagline
            _buildTypography(),
            const SizedBox(height: 36),

            // Badge Glassmorphic "PORTAL POSYANDU TERPADU"
            _buildBadge(),

            const Spacer(flex: 2),

            // Loading Dots
            _buildLoadingDots(),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  // ── Logo ──────────────────────────────────────────────────────────
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _logoOpacity,
          child: Transform.scale(
            scale: _logoScale.value,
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
                        errorBuilder: (context, error, stackTrace) => const Icon(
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

  // ── Tipografi ─────────────────────────────────────────────────────
  Widget _buildTypography() {
    return FadeTransition(
      opacity: _textOpacity,
      child: SlideTransition(
        position: _textSlide,
        child: Column(
          children: [
            // Nama aplikasi utama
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
            // Garis pemisah tipis
            Container(
              width: 40,
              height: 1.5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),
            // Tagline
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

  // ── Badge Glassmorphic ────────────────────────────────────────────
  Widget _buildBadge() {
    return FadeTransition(
      opacity: _badgeOpacity,
      child: SlideTransition(
        position: _badgeSlide,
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

  // ── Loading Dots ──────────────────────────────────────────────────
  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = index == _activeDot;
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
