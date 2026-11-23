import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengujian Non-Fungsional: Keamanan (Security Testing) — Prevanta Mobile
/// Skenario SEC-06:
/// - SEC-06a: Input kata sandi pada LoginPage termasking (obscureText: true)
/// - SEC-06b: Penyimpanan token menggunakan secure storage (bukan plaintext SharedPreferences)
///            dan konfigurasi komunikasi HTTPS (bukan cleartext HTTP)
void main() {
  group('SEC-06: Security Testing Prevanta Mobile', () {
    testWidgets('SEC-06a: Field kata sandi pada LoginPage aktif obscureText dan memiliki toggle',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pump();

      final editableTexts = tester.widgetList<EditableText>(find.byType(EditableText)).toList();
      expect(editableTexts.length, greaterThanOrEqualTo(2));
      // Field pertama email (tidak di-mask), field kedua password (wajib obscureText: true)
      expect(editableTexts[0].obscureText, isFalse);
      expect(editableTexts[1].obscureText, isTrue);

      // Uji tombol toggle visibilitas password
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();
      final afterToggle = tester.widgetList<EditableText>(find.byType(EditableText)).toList();
      expect(afterToggle[1].obscureText, isFalse);
    });

    test('SEC-06b: Token autentikasi tidak disimpan plaintext di SharedPreferences & API memakai HTTPS', () async {
      // Simulasikan sesi tersimpan di SharedPreferences seperti perilaku AuthService
      SharedPreferences.setMockInitialValues({
        'auth_token': '1|plaintext-sanctum-token-demo',
        'auth_user': '{"id":1,"nama":"Ibu Sari","email":"sari@prevanta.test","role":"orang_tua"}',
      });

      final restored = await AuthService().restoreSession();
      expect(restored, isTrue);

      final pubspecContent = File('pubspec.yaml').readAsStringSync();
      final usesSecureStorage = pubspecContent.contains('flutter_secure_storage');
      final usesHttpsDefault = ApiConfig.baseUrl.startsWith('https://');

      await AuthService().clearSession();

      expect(
        usesSecureStorage && usesHttpsDefault,
        isTrue,
        reason:
            'SEC-06b GAGAL: AuthService menyimpan token Bearer dalam bentuk plaintext pada SharedPreferences '
            '(flutter_secure_storage terpasang=$usesSecureStorage), dan default ApiConfig.baseUrl="${ApiConfig.baseUrl}" '
            'masih menggunakan protokol cleartext HTTP tanpa TLS/HTTPS.',
      );
    });
  });
}
