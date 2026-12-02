import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/splash_widgets.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';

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

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _textSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
        );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _badgeSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.5),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _badgeController, curve: Curves.easeOutBack),
        );
    _badgeOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _badgeController, curve: Curves.easeOut),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeIn),
    );
  }

  Future<void> _startSequence() async {
    final sessionCheckFuture = AuthService().restoreSession();

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _textController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _badgeController.forward();

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _startDotsAnimation();

    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;

    final hasSession = await sessionCheckFuture;

    _dotsTimer?.cancel();
    await _exitController.forward();
    if (!mounted) return;

    if (hasSession && AuthService.isAuthenticated) {
      unawaited(AuthService().getProfile());
      final targetRoute = AuthService.getDashboardRouteForRole(
        AuthService.currentUser?.role,
      );
      Navigator.of(context).pushReplacementNamed(targetRoute);
      PushNotificationService.instance.consumePendingNavigationIfAny();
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

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _exitOpacity,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF881337), // Deep Royal Berry
                Color(0xFF6B0E2A),
                Color(0xFF4C0519), // Dark wine foundation
              ],
            ),
          ),
          child: Stack(
            children: [
              const SplashOrnamentCircles(),
              const SplashWatermarkIcon(),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),
                      SplashLogoFrame(
                        logoController: _logoController,
                        logoScale: _logoScale,
                        logoOpacity: _logoOpacity,
                      ),
                      const SizedBox(height: 28),
                      SplashTypography(
                        textOpacity: _textOpacity,
                        textSlide: _textSlide,
                      ),
                      const SizedBox(height: 32),
                      SplashPortalBadge(
                        badgeOpacity: _badgeOpacity,
                        badgeSlide: _badgeSlide,
                      ),
                      const Spacer(flex: 2),
                      SplashLoadingDots(activeDot: _activeDot),
                      const SizedBox(height: 14),
                      Text(
                        'Kementerian Kesehatan Republik Indonesia',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.55),
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
