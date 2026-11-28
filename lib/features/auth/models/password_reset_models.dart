import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';

int? _parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString().trim());
}

Map<String, String> _parseFieldErrors(dynamic rawErrors) {
  final Map<String, String> parsed = {};
  if (rawErrors is! Map) {
    return parsed;
  }

  rawErrors.forEach((key, value) {
    final fieldKey = key.toString();
    if (value is List && value.isNotEmpty) {
      parsed[fieldKey] = value.first.toString();
    } else if (value != null && value.toString().trim().isNotEmpty) {
      parsed[fieldKey] = value.toString().trim();
    }
  });

  return parsed;
}

/// Hasil respons endpoint POST /api/forgot-password/request-otp
class PasswordOtpRequestResult {
  final bool success;
  final String message;
  final int? statusCode;
  final String? status;
  final String? email;
  final String? maskedEmail;
  final int? expiresInSeconds;
  final int? cooldownRemainingSeconds;
  final int? retryAfterSeconds;
  final Map<String, String> fieldErrors;

  const PasswordOtpRequestResult({
    required this.success,
    required this.message,
    this.statusCode,
    this.status,
    this.email,
    this.maskedEmail,
    this.expiresInSeconds,
    this.cooldownRemainingSeconds,
    this.retryAfterSeconds,
    this.fieldErrors = const {},
  });

  bool get isCooldown => status == 'cooldown';
  bool get isNotFound => status == 'not_found' || statusCode == 404;
  bool get isRateLimited => statusCode == 429 && !isCooldown;
  int get effectiveRetrySeconds =>
      retryAfterSeconds ?? cooldownRemainingSeconds ?? 0;

  factory PasswordOtpRequestResult.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
    int? headerRetryAfter,
    String? fallbackEmail,
  }) {
    final bool isSuccess =
        json['success'] == true ||
        (statusCode != null && statusCode >= 200 && statusCode < 300);
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final fieldErrors = _parseFieldErrors(json['errors']);

    final rawStatus = data['status']?.toString();
    final resolvedStatus =
        rawStatus ??
        (statusCode == 429
            ? 'rate_limited'
            : statusCode == 404
            ? 'not_found'
            : statusCode == 422
            ? 'validation_error'
            : null);

    final resolvedEmail =
        data['email']?.toString().trim() ?? fallbackEmail?.trim();
    final resolvedMaskedEmail =
        data['masked_email']?.toString().trim() ??
        (resolvedEmail != null && resolvedEmail.isNotEmpty
            ? OrangTuaValidators.maskEmail(resolvedEmail)
            : null);

    final cooldownSec = _parseNullableInt(data['cooldown_remaining_seconds']);
    final retrySec =
        _parseNullableInt(data['retry_after_seconds']) ??
        headerRetryAfter ??
        cooldownSec;

    String resolvedMessage = (json['message'] ?? '').toString().trim();
    if (resolvedMessage.isEmpty && fieldErrors.isNotEmpty) {
      resolvedMessage = fieldErrors.values.first;
    }
    if (resolvedMessage.isEmpty) {
      resolvedMessage = isSuccess
          ? 'Kode OTP 6 digit telah terkirim ke email Anda.'
          : 'Permintaan kode OTP gagal diproses.';
    }

    return PasswordOtpRequestResult(
      success: isSuccess,
      message: resolvedMessage,
      statusCode: statusCode,
      status: resolvedStatus,
      email: resolvedEmail,
      maskedEmail: resolvedMaskedEmail,
      expiresInSeconds: _parseNullableInt(data['expires_in_seconds']),
      cooldownRemainingSeconds: cooldownSec,
      retryAfterSeconds: retrySec,
      fieldErrors: fieldErrors,
    );
  }

  factory PasswordOtpRequestResult.failed(
    String message, {
    int? statusCode,
    String status = 'network_error',
  }) {
    return PasswordOtpRequestResult(
      success: false,
      message: message,
      statusCode: statusCode,
      status: status,
    );
  }
}

/// Hasil respons endpoint POST /api/forgot-password/verify-otp
class PasswordOtpVerifyResult {
  final bool success;
  final String message;
  final int? statusCode;
  final String? status;
  final String? email;
  final String? maskedEmail;
  final String? resetToken;
  final int? expiresInSeconds;
  final int? remainingAttempts;
  final int? retryAfterSeconds;
  final Map<String, String> fieldErrors;

  const PasswordOtpVerifyResult({
    required this.success,
    required this.message,
    this.statusCode,
    this.status,
    this.email,
    this.maskedEmail,
    this.resetToken,
    this.expiresInSeconds,
    this.remainingAttempts,
    this.retryAfterSeconds,
    this.fieldErrors = const {},
  });

  bool get isRateLimited => statusCode == 429;
  bool get shouldRequestNewOtp =>
      status == 'locked' || status == 'expired' || status == 'invalid';

  factory PasswordOtpVerifyResult.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
    int? headerRetryAfter,
    String? fallbackEmail,
  }) {
    final bool isSuccess =
        json['success'] == true ||
        (statusCode != null && statusCode >= 200 && statusCode < 300);
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final fieldErrors = _parseFieldErrors(json['errors']);

    final rawStatus = data['status']?.toString();
    final resolvedStatus =
        rawStatus ??
        (statusCode == 429
            ? 'rate_limited'
            : statusCode == 422
            ? 'validation_error'
            : null);

    final resolvedEmail =
        data['email']?.toString().trim() ?? fallbackEmail?.trim();
    final resolvedMaskedEmail =
        data['masked_email']?.toString().trim() ??
        (resolvedEmail != null && resolvedEmail.isNotEmpty
            ? OrangTuaValidators.maskEmail(resolvedEmail)
            : null);

    String resolvedMessage = (json['message'] ?? '').toString().trim();
    if (resolvedMessage.isEmpty && fieldErrors.isNotEmpty) {
      resolvedMessage = fieldErrors.values.first;
    }
    if (resolvedMessage.isEmpty) {
      resolvedMessage = isSuccess
          ? 'Kode OTP valid. Silakan buat kata sandi baru Anda.'
          : 'Verifikasi kode OTP gagal.';
    }

    return PasswordOtpVerifyResult(
      success: isSuccess,
      message: resolvedMessage,
      statusCode: statusCode,
      status: resolvedStatus,
      email: resolvedEmail,
      maskedEmail: resolvedMaskedEmail,
      resetToken: data['reset_token']?.toString(),
      expiresInSeconds: _parseNullableInt(data['expires_in_seconds']),
      remainingAttempts: _parseNullableInt(data['remaining_attempts']),
      retryAfterSeconds:
          _parseNullableInt(data['retry_after_seconds']) ?? headerRetryAfter,
      fieldErrors: fieldErrors,
    );
  }

  factory PasswordOtpVerifyResult.failed(
    String message, {
    int? statusCode,
    String status = 'network_error',
  }) {
    return PasswordOtpVerifyResult(
      success: false,
      message: message,
      statusCode: statusCode,
      status: status,
    );
  }
}

/// Hasil respons endpoint POST /api/forgot-password/reset-password
class PasswordResetSubmitResult {
  final bool success;
  final String message;
  final int? statusCode;
  final String? status;
  final int? retryAfterSeconds;
  final Map<String, String> fieldErrors;

  const PasswordResetSubmitResult({
    required this.success,
    required this.message,
    this.statusCode,
    this.status,
    this.retryAfterSeconds,
    this.fieldErrors = const {},
  });

  bool get isInvalidToken => status == 'invalid_token' || statusCode == 410;
  bool get isRateLimited => statusCode == 429;

  factory PasswordResetSubmitResult.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
    int? headerRetryAfter,
  }) {
    final bool isSuccess =
        json['success'] == true ||
        (statusCode != null && statusCode >= 200 && statusCode < 300);
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final fieldErrors = _parseFieldErrors(json['errors']);

    final rawStatus = data['status']?.toString();
    final resolvedStatus =
        rawStatus ??
        (statusCode == 410
            ? 'invalid_token'
            : statusCode == 429
            ? 'rate_limited'
            : statusCode == 422
            ? 'validation_error'
            : null);

    String resolvedMessage = (json['message'] ?? '').toString().trim();
    if (resolvedMessage.isEmpty && fieldErrors.isNotEmpty) {
      resolvedMessage = fieldErrors.values.first;
    }
    if (resolvedMessage.isEmpty) {
      resolvedMessage = isSuccess
          ? 'Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru Anda.'
          : 'Gagal menyimpan kata sandi baru.';
    }

    return PasswordResetSubmitResult(
      success: isSuccess,
      message: resolvedMessage,
      statusCode: statusCode,
      status: resolvedStatus,
      retryAfterSeconds:
          _parseNullableInt(data['retry_after_seconds']) ?? headerRetryAfter,
      fieldErrors: fieldErrors,
    );
  }

  factory PasswordResetSubmitResult.failed(
    String message, {
    int? statusCode,
    String status = 'network_error',
  }) {
    return PasswordResetSubmitResult(
      success: false,
      message: message,
      statusCode: statusCode,
      status: status,
    );
  }
}

/// Argumen navigasi ke Layar Langkah 1 (Input Email)
class ForgotPasswordEmailArgs {
  final String? initialEmail;
  final String? initialWarningMessage;

  const ForgotPasswordEmailArgs({
    this.initialEmail,
    this.initialWarningMessage,
  });
}

/// Argumen navigasi ke Layar Langkah 2 (Verifikasi 6 Digit OTP)
class ForgotPasswordOtpArgs {
  final String email;
  final String maskedEmail;
  final int cooldownSeconds;
  final int expiresInSeconds;
  final String? initialStatusMessage;

  const ForgotPasswordOtpArgs({
    required this.email,
    required this.maskedEmail,
    this.cooldownSeconds = 60,
    this.expiresInSeconds = 600,
    this.initialStatusMessage,
  });
}

/// Argumen navigasi ke Layar Langkah 3 (Buat Kata Sandi Baru)
class ForgotPasswordResetArgs {
  final String email;
  final String maskedEmail;
  final String resetToken;
  final int expiresInSeconds;
  final String? initialStatusMessage;

  const ForgotPasswordResetArgs({
    required this.email,
    required this.maskedEmail,
    required this.resetToken,
    this.expiresInSeconds = 900,
    this.initialStatusMessage,
  });
}

/// Argumen opsional saat kembali ke LoginPage (prefill email + banner sukses)
class LoginScreenArgs {
  final String? prefilledEmail;
  final String? successMessage;

  const LoginScreenArgs({
    this.prefilledEmail,
    this.successMessage,
  });
}