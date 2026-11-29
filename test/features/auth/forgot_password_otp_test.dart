import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/models/password_reset_models.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_email_screen.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_otp_screen.dart';
import 'package:prevanta_mobile/features/auth/screens/forgot_password_reset_screen.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/auth/widgets/forgot_password_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Unit Tests — Validator & Helper OTP', () {
    test('validateOtp mewajibkan tepat 6 digit angka', () {
      expect(OrangTuaValidators.validateOtp(''), 'Kode OTP wajib diisi.');
      expect(
        OrangTuaValidators.validateOtp('12345'),
        'Kode OTP harus berupa tepat 6 digit angka.',
      );
      expect(
        OrangTuaValidators.validateOtp('1234567'),
        'Kode OTP harus berupa tepat 6 digit angka.',
      );
      expect(OrangTuaValidators.validateOtp('482910'), isNull);
      expect(OrangTuaValidators.validateOtp('482 910'), isNull);
    });

    test('maskEmail menyamarkan email dengan aman & case-insensitive', () {
      expect(
        OrangTuaValidators.maskEmail('  Siti.Aminah@Gmail.com '),
        'si*****@gmail.com',
      );
      expect(
        OrangTuaValidators.maskEmail('ab@mail.com'),
        'a***@mail.com',
      );
    });

    test('formatWaitDuration memformat detik, menit, dan jam secara ramah', () {
      expect(OrangTuaValidators.formatWaitDuration(0), '1 detik');
      expect(OrangTuaValidators.formatWaitDuration(45), '45 detik');
      expect(OrangTuaValidators.formatWaitDuration(60), '1 menit');
      expect(OrangTuaValidators.formatWaitDuration(2700), '45 menit');
      expect(OrangTuaValidators.formatWaitDuration(3600), '1 jam');
      expect(OrangTuaValidators.formatWaitDuration(3661), '1 jam 2 menit');
    });
  });

  group('Unit Tests — AuthService OTP & Auto-Clean 401', () {
    test('requestPasswordOtp mem-parsing 200, 404, 429 cooldown, dan 429 jam', () async {
      final serviceSent = AuthService(
        httpClient: MockClient((request) async {
          expect(request.url.path, endsWith('/forgot-password/request-otp'));
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['email'], 'siti@example.test');
          return http.Response(
            jsonEncode({
              'success': true,
              'message':
                  'Kode OTP 6 digit telah terkirim ke email Anda. Silakan periksa kotak masuk atau folder spam.',
              'data': {
                'status': 'sent',
                'email': 'siti@example.test',
                'masked_email': 'si**@example.test',
                'expires_in_seconds': 600,
                'cooldown_remaining_seconds': 60,
              },
            }),
            200,
          );
        }),
      );

      final sentResult = await serviceSent.requestPasswordOtp(
        email: '  SITI@Example.Test ',
      );
      expect(sentResult.success, isTrue);
      expect(sentResult.status, 'sent');
      expect(sentResult.maskedEmail, 'si**@example.test');
      expect(sentResult.cooldownRemainingSeconds, 60);

      final serviceNotFound = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message':
                  'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
              'data': {'status': 'not_found'},
              'errors': {
                'email': [
                  'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
                ],
              },
            }),
            404,
          );
        }),
      );

      final notFoundResult = await serviceNotFound.requestPasswordOtp(
        email: 'tidakada@example.test',
      );
      expect(notFoundResult.success, isFalse);
      expect(notFoundResult.isNotFound, isTrue);
      expect(
        notFoundResult.fieldErrors['email'],
        'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
      );

      final serviceCooldown = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message': 'Mohon tunggu 42 detik sebelum meminta kode OTP baru.',
              'data': {
                'status': 'cooldown',
                'email': 'siti@example.test',
                'masked_email': 'si**@example.test',
                'cooldown_remaining_seconds': 42,
                'retry_after_seconds': 42,
              },
            }),
            429,
            headers: {'retry-after': '42'},
          );
        }),
      );

      final cooldownResult = await serviceCooldown.requestPasswordOtp(
        email: 'siti@example.test',
      );
      expect(cooldownResult.isCooldown, isTrue);
      expect(cooldownResult.isRateLimited, isFalse);
      expect(cooldownResult.effectiveRetrySeconds, 42);

      final serviceHourlyLimit = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message':
                  'Terlalu banyak permintaan kode OTP. Silakan coba lagi dalam 1 jam.',
              'data': {'retry_after_seconds': 3600},
            }),
            429,
            headers: {'retry-after': '3600'},
          );
        }),
      );

      final rateLimitResult = await serviceHourlyLimit.requestPasswordOtp(
        email: 'siti@example.test',
      );
      expect(rateLimitResult.isRateLimited, isTrue);
      expect(rateLimitResult.isCooldown, isFalse);
      expect(rateLimitResult.effectiveRetrySeconds, 3600);
    });

    test('verifyPasswordOtp & resetPasswordWithOtp menjaga password tanpa trim dan tangani 410', () async {
      final token64 = List.filled(64, 'x').join();

      final serviceVerify = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Kode OTP valid. Silakan buat kata sandi baru Anda.',
              'data': {
                'status': 'verified',
                'email': 'siti@example.test',
                'masked_email': 'si**@example.test',
                'reset_token': token64,
                'expires_in_seconds': 900,
              },
            }),
            200,
          );
        }),
      );

      final verifyResult = await serviceVerify.verifyPasswordOtp(
        email: 'siti@example.test',
        otp: '482 910',
      );
      expect(verifyResult.success, isTrue);
      expect(verifyResult.resetToken, token64);

      String? sentPassword;
      final serviceResetOk = AuthService(
        httpClient: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sentPassword = body['password']?.toString();
          return http.Response(
            jsonEncode({
              'success': true,
              'message':
                  'Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru Anda.',
              'data': {'status': 'reset'},
            }),
            200,
          );
        }),
      );

      final resetOk = await serviceResetOk.resetPasswordWithOtp(
        email: 'siti@example.test',
        resetToken: token64,
        password: '  SandiSpasi2026  ',
        passwordConfirmation: '  SandiSpasi2026  ',
      );
      expect(resetOk.success, isTrue);
      expect(sentPassword, '  SandiSpasi2026  ');

      final serviceResetExpired = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message':
                  'Sesi atur ulang kata sandi tidak valid atau telah kedaluwarsa. Silakan ulangi permintaan OTP.',
              'data': {'status': 'invalid_token'},
            }),
            410,
          );
        }),
      );

      final resetExpired = await serviceResetExpired.resetPasswordWithOtp(
        email: 'siti@example.test',
        resetToken: token64,
        password: 'SandiBaru2026',
        passwordConfirmation: 'SandiBaru2026',
      );
      expect(resetExpired.success, isFalse);
      expect(resetExpired.isInvalidToken, isTrue);
    });

    test('getProfile otomatis membersihkan sesi lokal saat menerima 401 Unauthorized', () async {
      SharedPreferences.setMockInitialValues({
        'auth_token': '1|revoked-token',
        'auth_user':
            '{"id":1,"nama":"Siti Aminah","email":"siti@example.test","role":"orang_tua"}',
      });

      AuthService.currentToken = '1|revoked-token';
      AuthService.currentUser = UserModel(
        id: 1,
        nama: 'Siti Aminah',
        email: 'siti@example.test',
        role: 'orang_tua',
      );

      final service = AuthService(
        httpClient: MockClient((_) async => http.Response('{"message":"Unauthenticated."}', 401)),
      );

      final profile = await service.getProfile();
      expect(profile, isNull);
      expect(AuthService.currentToken, isNull);
      expect(AuthService.currentUser, isNull);
    });
  });

  group('Widget Tests — Alur Lupa Kata Sandi OTP Mobile', () {
    testWidgets('LoginPage memiliki tautan Lupa kata sandi? dan meneruskan email ke Langkah 1', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byType(TextFormField).first,
        'bunda.siti@gmail.com',
      );
      await tester.ensureVisible(find.byKey(const Key('forgot_password_link')));
      await tester.tap(find.byKey(const Key('forgot_password_link')));
      await tester.pumpAndSettle();

      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      expect(find.text('bunda.siti@gmail.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('OtpPinInputField menyaring non-digit dan mendukung paste 6 digit + backspace', (
      WidgetTester tester,
    ) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      String? completedOtp;

      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: OtpPinInputField(
                controller: controller,
                focusNode: focusNode,
                onCompleted: (value) => completedOtp = value,
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('otp_hidden_input')), '48-29 10');
      await tester.pump();

      expect(controller.text, '482910');
      expect(completedOtp, '482910');
      expect(find.text('4'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      // Simulasi backspace 1 karakter
      await tester.enterText(find.byKey(const Key('otp_hidden_input')), '48291');
      await tester.pump();
      expect(controller.text, '48291');
    });

    testWidgets('Ketiga layar Forgot Password responsif tanpa overflow di layar kecil 360x640', (
      WidgetTester tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details);

      try {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          const MaterialApp(home: ForgotPasswordEmailScreen()),
        );
        await tester.pump();

        await tester.pumpWidget(
          const MaterialApp(
            home: ForgotPasswordOtpScreen(
              args: ForgotPasswordOtpArgs(
                email: 'siti@example.test',
                maskedEmail: 'si**@example.test',
                cooldownSeconds: 0,
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(
          MaterialApp(
            home: ForgotPasswordResetScreen(
              args: ForgotPasswordResetArgs(
                email: 'siti@example.test',
                maskedEmail: 'si**@example.test',
                resetToken: List.filled(64, 'a').join(),
              ),
            ),
          ),
        );
        await tester.pump();
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        FlutterError.onError = oldHandler;
        tester.view.reset();
      }

      final overflowErrors = errors
          .where((e) => e.exceptionAsString().contains('overflowed'))
          .toList();
      expect(overflowErrors, isEmpty);
    });

    testWidgets('Langkah 1 menampilkan error 404 email tidak terdaftar & banner durasi rate limit 429', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int callCount = 0;
      final mockService = AuthService(
        httpClient: MockClient((_) async {
          callCount++;
          if (callCount == 1) {
            return http.Response(
              jsonEncode({
                'success': false,
                'message':
                    'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
                'data': {'status': 'not_found'},
                'errors': {
                  'email': [
                    'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
                  ],
                },
              }),
              404,
            );
          }
          return http.Response(
            jsonEncode({
              'success': false,
              'message':
                  'Terlalu banyak permintaan kode OTP. Silakan coba lagi dalam 1 jam.',
              'data': {'retry_after_seconds': 3600},
            }),
            429,
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ForgotPasswordEmailScreen(authService: mockService),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('forgot_email_field')),
        'salah@example.test',
      );
      await tester.tap(find.text('Kirim Kode OTP'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar.',
        ),
        findsOneWidget,
      );

      // Permintaan ke-2 terkena rate limit 1 jam
      await tester.tap(find.text('Kirim Kode OTP'));
      await tester.pump();

      expect(find.text('Batas Permintaan Tercapai'), findsOneWidget);
      expect(find.textContaining('1 jam'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Langkah 2 menampilkan countdown cooldown & error sisa percobaan OTP salah', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mockService = AuthService(
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message': 'Kode OTP tidak sesuai. Sisa percobaan: 4 kali.',
              'data': {
                'status': 'mismatch',
                'remaining_attempts': 4,
              },
              'errors': {
                'otp': ['Kode OTP tidak sesuai. Sisa percobaan: 4 kali.'],
              },
            }),
            422,
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ForgotPasswordOtpScreen(
            authService: mockService,
            args: const ForgotPasswordOtpArgs(
              email: 'siti@example.test',
              maskedEmail: 'si**@example.test',
              cooldownSeconds: 60,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('si**@example.test'), findsOneWidget);
      expect(find.text('Kirim ulang kode dalam 60 detik'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('otp_hidden_input')), '111111');
      await tester.pump();

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Verifikasi Kode OTP'),
      );
      await tester.pump();

      expect(find.text('Verifikasi Gagal'), findsOneWidget);
      expect(
        find.text('Kode OTP tidak sesuai. Sisa percobaan: 4 kali.'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Langkah 3 memvalidasi panjang kata sandi 8–64 karakter & konfirmasi cocok', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: ForgotPasswordResetScreen(
            args: ForgotPasswordResetArgs(
              email: 'siti@example.test',
              maskedEmail: 'si**@example.test',
              resetToken: List.filled(64, 'z').join(),
            ),
          ),
        ),
      );
      await tester.pump();

      // Sandi < 8 karakter
      await tester.enterText(
        find.byKey(const Key('reset_new_password_field')),
        '1234567',
      );
      await tester.enterText(
        find.byKey(const Key('reset_confirm_password_field')),
        '1234567',
      );
      await tester.tap(find.text('Simpan Kata Sandi Baru'));
      await tester.pump();

      expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);

      // Sandi valid tapi konfirmasi berbeda
      await tester.enterText(
        find.byKey(const Key('reset_new_password_field')),
        'SandiBaru2026',
      );
      await tester.enterText(
        find.byKey(const Key('reset_confirm_password_field')),
        'Berbeda2026',
      );
      await tester.tap(find.text('Simpan Kata Sandi Baru'));
      await tester.pump();

      expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}