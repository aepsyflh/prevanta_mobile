import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/screens/register.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/profil_orang_tua_widgets.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('NamaLengkapInputFormatter', () {
    const formatter = NamaLengkapInputFormatter();

    TextEditingValue applyFormat(String input) {
      return formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: input,
          selection: TextSelection.collapsed(offset: input.length),
        ),
      );
    }

    test('menghapus angka, simbol, spasi awal, dan spasi ganda', () {
      expect(applyFormat('133333333324242').text, '');
      expect(applyFormat('   Siti   Aminah  ').text, 'Siti Aminah ');
      expect(applyFormat('Siti123 Aminah, S.Pd.!').text, 'Siti Aminah SPd');
    });

    test('membatasi panjang maksimal 60 karakter', () {
      final longInput = List.filled(80, 'a').join();
      final result = applyFormat(longInput);
      expect(result.text.length, 60);
      expect(result.selection.baseOffset, 60);
    });
  });

  group('OrangTuaValidators', () {
    test('validateNama menerapkan aturan 2–60 karakter huruf dan spasi saja', () {
      expect(OrangTuaValidators.validateNama(''), isNotNull);
      expect(OrangTuaValidators.validateNama('   '), isNotNull);
      expect(
        OrangTuaValidators.validateNama('A'),
        'Nama lengkap minimal 2 karakter.',
      );
      expect(
        OrangTuaValidators.validateNama(List.filled(61, 'A').join()),
        'Nama lengkap maksimal 60 karakter.',
      );
      expect(
        OrangTuaValidators.validateNama('Siti Aminah, S.Pd.'),
        'Nama lengkap hanya boleh berisi huruf dan spasi.',
      );
      expect(
        OrangTuaValidators.validateNama('Siti123'),
        'Nama lengkap hanya boleh berisi huruf dan spasi.',
      );
      expect(OrangTuaValidators.validateNama('Al'), isNull);
      expect(OrangTuaValidators.validateNama('  Siti   Aminah  '), isNull);
      expect(
        OrangTuaValidators.validateNama(List.filled(60, 'A').join()),
        isNull,
      );
    });

    test('validateEmail menolak format ilegal & > 100 karakter, menerima TLD panjang', () {
      expect(OrangTuaValidators.validateEmail(''), isNotNull);
      expect(
        OrangTuaValidators.validateEmail(r'333332525646463@$$@$@$455555'),
        'Format email tidak valid.',
      );
      expect(
        OrangTuaValidators.validateEmail('${List.filled(92, 'a').join()}@mail.com'),
        'Email maksimal 100 karakter.',
      );
      expect(OrangTuaValidators.validateEmail('orangtua@gmail.com'), isNull);
      expect(OrangTuaValidators.validateEmail('ibu.siti@posyandu.online'), isNull);
    });

    test('validateNoHp wajib 8–13 digit angka', () {
      expect(OrangTuaValidators.validateNoHp(''), isNotNull);
      expect(OrangTuaValidators.validateNoHp('abc12'), isNotNull);
      expect(OrangTuaValidators.validateNoHp('0812345'), isNotNull);
      expect(OrangTuaValidators.validateNoHp('08123456789012'), isNotNull);
      expect(OrangTuaValidators.validateNoHp('08123456'), isNull);
      expect(OrangTuaValidators.validateNoHp('0812345670014'), isNull);
    });

    test('matriks validasi kata sandi profil v1.1 (opsional & wajib verifikasi)', () {
      // 1. Semua kosong -> lolos
      expect(
        OrangTuaValidators.validateCurrentPassword(
          '',
          newPassword: '',
          passwordConfirmation: '',
        ),
        isNull,
      );
      expect(
        OrangTuaValidators.validateNewPassword(
          '',
          currentPassword: '',
          passwordConfirmation: '',
        ),
        isNull,
      );
      expect(
        OrangTuaValidators.validatePasswordConfirmation(
          '',
          currentPassword: '',
          newPassword: '',
        ),
        isNull,
      );

      // 2. current_password kosong saat password diisi -> gagal
      expect(
        OrangTuaValidators.validateCurrentPassword(
          '',
          newPassword: 'SandiBaru123',
          passwordConfirmation: 'SandiBaru123',
        ),
        'Kata sandi saat ini wajib diisi jika ingin mengubah kata sandi.',
      );

      // 3. Hanya current_password diisi -> password & konfirmasi wajib
      expect(
        OrangTuaValidators.validateNewPassword(
          '',
          currentPassword: 'SandiLama123',
          passwordConfirmation: '',
        ),
        'Kata sandi baru wajib diisi jika ingin mengubah kata sandi.',
      );
      expect(
        OrangTuaValidators.validatePasswordConfirmation(
          '',
          currentPassword: 'SandiLama123',
          newPassword: '',
        ),
        'Konfirmasi kata sandi baru wajib diisi.',
      );

      // 4. Hanya password_confirmation diisi -> current & new wajib
      expect(
        OrangTuaValidators.validateCurrentPassword(
          '',
          newPassword: '',
          passwordConfirmation: 'SandiBaru123',
        ),
        isNotNull,
      );
      expect(
        OrangTuaValidators.validateNewPassword(
          '',
          currentPassword: '',
          passwordConfirmation: 'SandiBaru123',
        ),
        isNotNull,
      );

      // 5. Sandi baru sama dengan sandi saat ini -> gagal
      expect(
        OrangTuaValidators.validateNewPassword(
          'SandiLama123',
          currentPassword: 'SandiLama123',
          passwordConfirmation: 'SandiLama123',
        ),
        'Kata sandi baru harus berbeda dengan kata sandi saat ini.',
      );

      // 6. Sandi baru < 8 atau > 64 -> gagal
      expect(
        OrangTuaValidators.validateNewPassword(
          '1234567',
          currentPassword: 'SandiLama123',
          passwordConfirmation: '1234567',
        ),
        'Kata sandi baru minimal 8 karakter.',
      );
      expect(
        OrangTuaValidators.validateNewPassword(
          List.filled(65, 'a').join(),
          currentPassword: 'SandiLama123',
          passwordConfirmation: List.filled(65, 'a').join(),
        ),
        'Kata sandi baru maksimal 64 karakter.',
      );

      // 7. Konfirmasi tidak cocok -> gagal
      expect(
        OrangTuaValidators.validatePasswordConfirmation(
          'Berbeda123',
          currentPassword: 'SandiLama123',
          newPassword: 'SandiBaru123',
        ),
        'Konfirmasi kata sandi baru tidak cocok.',
      );

      // 8. Semua valid (8–64 karakter, beda dari lama, cocok konfirmasi) -> lolos
      final valid64 = List.filled(64, 'x').join();
      expect(
        OrangTuaValidators.validateCurrentPassword(
          'SandiLama123',
          newPassword: valid64,
          passwordConfirmation: valid64,
        ),
        isNull,
      );
      expect(
        OrangTuaValidators.validateNewPassword(
          valid64,
          currentPassword: 'SandiLama123',
          passwordConfirmation: valid64,
        ),
        isNull,
      );
      expect(
        OrangTuaValidators.validatePasswordConfirmation(
          valid64,
          currentPassword: 'SandiLama123',
          newPassword: valid64,
        ),
        isNull,
      );
    });
  });

  group('Widget Tests — Profil Orang Tua & Registrasi v1.1', () {
    testWidgets(
      'ProfilIdentitasSection menyaring angka/simbol pada nama dan membatasi 60 karakter',
      (WidgetTester tester) async {
        final formKey = GlobalKey<FormState>();
        final namaController = TextEditingController();
        final nikController = TextEditingController(text: '3512015203900001');
        final emailController = TextEditingController(text: 'orangtua@gmail.com');
        final noHpController = TextEditingController(text: '081234567001');

        addTearDown(() {
          namaController.dispose();
          nikController.dispose();
          emailController.dispose();
          noHpController.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: ProfilIdentitasSection(
                    namaController: namaController,
                    nikController: nikController,
                    emailController: emailController,
                    noHpController: noHpController,
                    serverErrors: const {},
                    isSaving: false,
                    onFieldChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), '133333Siti   Aminah99!');
        await tester.pump();
        expect(namaController.text, 'Siti Aminah');

        await tester.enterText(fields.at(2), '33333@invalid-domain');
        await tester.pump();
        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Format email tidak valid.'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfilPasswordSection menampilkan Kata Sandi Saat Ini, batas 64 karakter, dan validasi silang',
      (WidgetTester tester) async {
        final formKey = GlobalKey<FormState>();
        final currentPassController = TextEditingController();
        final newPassController = TextEditingController();
        final confirmPassController = TextEditingController();

        addTearDown(() {
          currentPassController.dispose();
          newPassController.dispose();
          confirmPassController.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: ProfilPasswordSection(
                    currentPasswordController: currentPassController,
                    passwordController: newPassController,
                    passwordConfirmController: confirmPassController,
                    serverErrors: const {},
                    isSaving: false,
                    obscureCurrentPassword: true,
                    obscurePassword: true,
                    obscurePasswordConfirm: true,
                    onToggleCurrentPassword: () {},
                    onTogglePassword: () {},
                    onTogglePasswordConfirm: () {},
                    onFieldChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.text('Kata Sandi Saat Ini', findRichText: true), findsOneWidget);
        expect(find.text('Kata Sandi Baru', findRichText: true), findsOneWidget);
        expect(
          find.text('Konfirmasi Kata Sandi Baru', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text(
            '8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka.',
          ),
          findsOneWidget,
        );

        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(3));

        // Uji batas 64 karakter di Kata Sandi Baru & Konfirmasi
        final overlyLong = List.filled(80, '9').join();
        await tester.enterText(fields.at(1), overlyLong);
        await tester.enterText(fields.at(2), overlyLong);
        await tester.pump();

        expect(newPassController.text.length, 64);
        expect(confirmPassController.text.length, 64);

        // current_password kosong -> validasi harus gagal
        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();
        expect(
          find.text(
            'Kata sandi saat ini wajib diisi jika ingin mengubah kata sandi.',
          ),
          findsOneWidget,
        );

        // Isi current_password berbeda -> validasi harus lolos
        await tester.enterText(fields.at(0), 'SandiLama123');
        await tester.pump();
        expect(formKey.currentState!.validate(), isTrue);
      },
    );

    testWidgets(
      'ProfilHeroCard aman tanpa overflow saat menampilkan nama 60 karakter pada layar 360dp',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final errors = <FlutterErrorDetails>[];
        final oldHandler = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(details);

        try {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ProfilHeroCard(
                    nama:
                        'Siti Aminah Rahmawati Kusuma Ningrum Prameswari Putri Lestari',
                    nik: '3512015203900001',
                    hubunganLabel: 'Orang Tua / Wali',
                    jenisKelaminLabel: 'Perempuan',
                    onPickPhoto: () {},
                    onRemovePhoto: () {},
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
        } finally {
          FlutterError.onError = oldHandler;
        }

        final overflowErrors = errors
            .where((e) => e.exceptionAsString().contains('overflowed'))
            .toList();
        expect(overflowErrors, isEmpty);
      },
    );

    testWidgets(
      'RegisterPage menyaring angka pada nama dan membatasi panjang kata sandi 64 karakter',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(420, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
        await tester.pump();

        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(6));

        // Nama (index 0): angka & simbol tersaring otomatis
        await tester.enterText(fields.at(0), 'Budi123 Santoso!');
        // Kata sandi (index 4): maks 64 karakter
        await tester.enterText(fields.at(4), List.filled(75, 'p').join());
        await tester.pump();

        final namaField = tester.widget<TextFormField>(fields.at(0));
        final passField = tester.widget<TextFormField>(fields.at(4));
        expect(namaField.controller!.text, 'Budi Santoso');
        expect(passField.controller!.text.length, 64);
      },
    );
  });
}
