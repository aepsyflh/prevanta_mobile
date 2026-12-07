import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengujian Non-Fungsional: Keamanan (Security Testing) — Prevanta Mobile
/// Skenario SEC-06:
/// - SEC-06a: Input kata sandi pada LoginPage termasking (obscureText: true)
/// - SEC-06b: Penyimpanan token menggunakan FlutterSecureStorage (bukan plaintext SharedPreferences)
///            dan konfigurasi rilis produksi menggunakan HTTPS serta Android non-cleartext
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

    test('SEC-06b: Token autentikasi disimpan di FlutterSecureStorage & konfigurasi produksi memakai HTTPS', () async {
      // Simulasikan pengguna lama yang masih punya token plaintext di SharedPreferences
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'auth_token': '1|legacy-sanctum-token-demo',
        'auth_user': '{"id":1,"nama":"Ibu Sari","email":"sari@prevanta.test","role":"orang_tua"}',
      });

      final restored = await AuthService().restoreSession();
      expect(restored, isTrue);
      expect(AuthService.currentToken, '1|legacy-sanctum-token-demo');

      // Pastikan token otomatis dimigrasi ke FlutterSecureStorage dan dihapus dari SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      const secureStorage = FlutterSecureStorage();
      final tokenInPrefs = prefs.getString('auth_token');
      final tokenInSecureStorage = await secureStorage.read(key: 'auth_token');

      expect(tokenInPrefs, isNull, reason: 'Token tidak boleh tersisa sebagai plaintext di SharedPreferences.');
      expect(tokenInSecureStorage, '1|legacy-sanctum-token-demo');

      final pubspecContent = File('pubspec.yaml').readAsStringSync();
      final manifestContent = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final usesSecureStorage = pubspecContent.contains('flutter_secure_storage');
      final usesHttpsProduction = ApiConfig.productionBaseUrl.startsWith('https://');
      final androidDisablesCleartext = manifestContent.contains('android:usesCleartextTraffic="false"');
      final androidDisablesBackup = manifestContent.contains('android:allowBackup="false"');

      await AuthService().clearSession();
      expect(await secureStorage.read(key: 'auth_token'), isNull);

      expect(
        usesSecureStorage && usesHttpsProduction && androidDisablesCleartext && androidDisablesBackup,
        isTrue,
        reason:
            'SEC-06b GAGAL: flutter_secure_storage=$usesSecureStorage, '
            'productionBaseUrl="${ApiConfig.productionBaseUrl}" (HTTPS=$usesHttpsProduction), '
            'usesCleartextTraffic="false"=$androidDisablesCleartext, '
            'allowBackup="false"=$androidDisablesBackup.',
      );
    });
  });
}
