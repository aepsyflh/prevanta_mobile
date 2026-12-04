import 'package:flutter/services.dart';

/// Input formatter untuk nama lengkap orang tua sesuai aturan KTP v1.1:
/// hanya mengizinkan huruf ASCII (`A-Z`, `a-z`) dan spasi tunggal,
/// mencegah spasi di awal teks, serta membatasi panjang maksimal karakter.
class NamaLengkapInputFormatter extends TextInputFormatter {
  final int maxLength;

  const NamaLengkapInputFormatter({
    this.maxLength = OrangTuaValidators.namaMaxLength,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text;
    final rawBase = newValue.selection.baseOffset;

    final buffer = StringBuffer();
    int newOffset = 0;
    bool lastWasSpace = true;

    for (int i = 0; i < rawText.length; i++) {
      final char = rawText[i];
      final codeUnit = rawText.codeUnitAt(i);
      final isAsciiLetter =
          (codeUnit >= 65 && codeUnit <= 90) ||
          (codeUnit >= 97 && codeUnit <= 122);
      final isSpace = char == ' ';

      bool accepted = false;
      if (isAsciiLetter) {
        accepted = true;
        lastWasSpace = false;
      } else if (isSpace && !lastWasSpace) {
        accepted = true;
        lastWasSpace = true;
      }

      if (accepted) {
        if (buffer.length >= maxLength) {
          break;
        }
        buffer.write(char);
        if (rawBase >= 0 && i < rawBase) {
          newOffset = buffer.length;
        }
      }
    }

    final formatted = buffer.toString();
    final clampedOffset = rawBase < 0
        ? formatted.length
        : newOffset.clamp(0, formatted.length);

    final composing = newValue.composing;
    final TextRange nextComposing =
        (composing.isValid &&
            composing.start >= 0 &&
            composing.end <= formatted.length &&
            formatted == rawText)
        ? composing
        : TextRange.empty;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: clampedOffset),
      composing: nextComposing,
    );
  }
}

/// Kumpulan konstanta, normalizer, dan validator terpusat untuk form
/// Profil Orang Tua dan Registrasi (selaras dengan backend Laravel v1.1).
class OrangTuaValidators {
  OrangTuaValidators._();

  static const int namaMinLength = 2;
  static const int namaMaxLength = 60;
  static const int nikExactLength = 16;
  static const int emailMaxLength = 100;
  static const int noHpMinLength = 8;
  static const int noHpMaxLength = 13;
  static const int alamatMinLength = 5;
  static const int alamatMaxLength = 500;
  static const int currentPasswordMaxLength = 72;
  static const int passwordMinLength = 8;
  static const int passwordMaxLength = 64;
  static const int otpExactLength = 6;

  static final RegExp namaRegex = RegExp(r'^[a-zA-Z]+(?: [a-zA-Z]+)*$');
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp digitsOnlyRegex = RegExp(r'^\d+$');

  static String normalizeNama(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String normalizeEmail(String raw) => raw.trim().toLowerCase();

  static String normalizeAlamat(String raw) => raw.trim();

  static String? validateNama(String? value) {
    final normalized = normalizeNama(value ?? '');
    if (normalized.isEmpty) {
      return 'Nama lengkap orang tua wajib diisi.';
    }
    if (normalized.length < namaMinLength) {
      return 'Nama lengkap minimal $namaMinLength karakter.';
    }
    if (normalized.length > namaMaxLength) {
      return 'Nama lengkap maksimal $namaMaxLength karakter.';
    }
    if (!namaRegex.hasMatch(normalized)) {
      return 'Nama lengkap hanya boleh berisi huruf dan spasi.';
    }
    return null;
  }

  static String? validateNik(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'NIK wajib diisi.';
    }
    if (trimmed.length != nikExactLength ||
        !digitsOnlyRegex.hasMatch(trimmed)) {
      return 'NIK harus tepat $nikExactLength digit angka.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (trimmed.length > emailMaxLength) {
      return 'Email maksimal $emailMaxLength karakter.';
    }
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? validateNoHp(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'No. HP / WhatsApp wajib diisi.';
    }
    if (!digitsOnlyRegex.hasMatch(trimmed) ||
        trimmed.length < noHpMinLength ||
        trimmed.length > noHpMaxLength) {
      return 'No. HP / WhatsApp harus terdiri dari $noHpMinLength sampai $noHpMaxLength digit angka.';
    }
    return null;
  }

  static String? validateAlamat(String? value) {
    final trimmed = normalizeAlamat(value ?? '');
    if (trimmed.isEmpty) {
      return 'Alamat lengkap wajib diisi.';
    }
    if (trimmed.length < alamatMinLength) {
      return 'Alamat lengkap minimal $alamatMinLength karakter.';
    }
    if (trimmed.length > alamatMaxLength) {
      return 'Alamat lengkap maksimal $alamatMaxLength karakter.';
    }
    return null;
  }

  static String? validateCurrentPassword(
    String? value, {
    required String newPassword,
    required String passwordConfirmation,
  }) {
    final current = value ?? '';
    final isChangingPassword =
        current.isNotEmpty ||
        newPassword.isNotEmpty ||
        passwordConfirmation.isNotEmpty;

    if (!isChangingPassword) {
      return null;
    }
    if (current.isEmpty) {
      return 'Kata sandi saat ini wajib diisi jika ingin mengubah kata sandi.';
    }
    if (current.length > currentPasswordMaxLength) {
      return 'Kata sandi saat ini maksimal $currentPasswordMaxLength karakter.';
    }
    return null;
  }

  static String? validateNewPassword(
    String? value, {
    required String currentPassword,
    required String passwordConfirmation,
  }) {
    final pass = value ?? '';
    final isChangingPassword =
        currentPassword.isNotEmpty ||
        pass.isNotEmpty ||
        passwordConfirmation.isNotEmpty;

    if (!isChangingPassword) {
      return null;
    }
    if (pass.isEmpty) {
      return 'Kata sandi baru wajib diisi jika ingin mengubah kata sandi.';
    }
    if (pass.length < passwordMinLength) {
      return 'Kata sandi baru minimal $passwordMinLength karakter.';
    }
    if (pass.length > passwordMaxLength) {
      return 'Kata sandi baru maksimal $passwordMaxLength karakter.';
    }
    if (currentPassword.isNotEmpty && pass == currentPassword) {
      return 'Kata sandi baru harus berbeda dengan kata sandi saat ini.';
    }
    return null;
  }

  static String? validatePasswordConfirmation(
    String? value, {
    required String currentPassword,
    required String newPassword,
  }) {
    final confirm = value ?? '';
    final isChangingPassword =
        currentPassword.isNotEmpty ||
        newPassword.isNotEmpty ||
        confirm.isNotEmpty;

    if (!isChangingPassword) {
      return null;
    }
    if (confirm.isEmpty) {
      return 'Konfirmasi kata sandi baru wajib diisi.';
    }
    if (confirm.length > passwordMaxLength) {
      return 'Konfirmasi kata sandi baru maksimal $passwordMaxLength karakter.';
    }
    if (newPassword.isNotEmpty && confirm != newPassword) {
      return 'Konfirmasi kata sandi baru tidak cocok.';
    }
    return null;
  }

  static String? validateRegisterPassword(String? value) {
    final pass = value ?? '';
    if (pass.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (pass.length < passwordMinLength) {
      return 'Kata sandi minimal $passwordMinLength karakter.';
    }
    if (pass.length > passwordMaxLength) {
      return 'Kata sandi maksimal $passwordMaxLength karakter.';
    }
    return null;
  }

  static String? validateRegisterPasswordConfirmation(
    String? value, {
    required String password,
  }) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi.';
    }
    if (confirm.length > passwordMaxLength) {
      return 'Konfirmasi kata sandi maksimal $passwordMaxLength karakter.';
    }
    if (confirm != password) {
      return 'Konfirmasi kata sandi tidak cocok.';
    }
    return null;
  }

    static String? validateOtp(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D+'), '');
    if (digits.isEmpty) {
      return 'Kode OTP wajib diisi.';
    }
    if (digits.length != otpExactLength) {
      return 'Kode OTP harus berupa tepat $otpExactLength digit angka.';
    }
    return null;
  }

  /// Menyamarkan email untuk tampilan UI (fallback jika server belum menyertakan masked_email).
  static String maskEmail(String raw) {
    final normalized = normalizeEmail(raw);
    final atIndex = normalized.indexOf('@');
    if (atIndex <= 0) {
      return normalized;
    }

    final local = normalized.substring(0, atIndex);
    final domain = normalized.substring(atIndex + 1);

    if (local.length <= 2) {
      return '${local.substring(0, 1)}***@$domain';
    }

    final starCount = (local.length - 2).clamp(1, 5);
    return '${local.substring(0, 2)}${'*' * starCount}@$domain';
  }

  /// Memformat sisa detik tunggu menjadi teks ramah pengguna (detik / menit / jam),
  static String formatWaitDuration(int seconds) {
    final safeSeconds = seconds < 1 ? 1 : seconds;

    if (safeSeconds < 60) {
      return '$safeSeconds detik';
    }

    final totalMinutes = (safeSeconds / 60).ceil();

    if (totalMinutes < 60) {
      return '$totalMinutes menit';
    }

    final hours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;

    if (remainingMinutes == 0) {
      return '$hours jam';
    }

    return '$hours jam $remainingMinutes menit';
  }
}
