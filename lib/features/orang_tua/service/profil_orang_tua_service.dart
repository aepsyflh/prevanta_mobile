import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/profil_orang_tua_model.dart';

class ProfilOrangTuaService {
  static const Duration _getTimeout = Duration(seconds: 12);
  static const Duration _postTimeout = Duration(seconds: 20);

  /// Pastikan token sesi sudah dipulihkan sebelum memanggil API.
  Future<String?> _ensureToken() async {
    if (AuthService.currentToken == null ||
        AuthService.currentToken!.trim().isEmpty) {
      await AuthService().restoreSession();
    }
    return AuthService.currentToken;
  }

  /// Decode body JSON secara aman tanpa melempar exception jika server mengembalikan non-JSON.
  Map<String, dynamic> _tryDecodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return {};
  }

  /// GET /api/ortu/profil
  /// Mengambil data profil terbaru user orang tua dan menyinkronkannya ke AuthService.
  Future<ProfilOrangTuaResult> fetchProfil() async {
    final token = await _ensureToken();
    if (token == null || token.isEmpty) {
      return ProfilOrangTuaResult.failed(
        'Sesi login Anda telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }

    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.ortuProfil),
            headers: ApiConfig.headers(token: token),
          )
          .timeout(_getTimeout);

      final body = _tryDecodeJson(response.body);

      if (response.statusCode == 401) {
        return ProfilOrangTuaResult.failed(
          body['message']?.toString() ??
              'Sesi login Anda telah berakhir. Silakan masuk kembali.',
          statusCode: 401,
        );
      }

      final result = ProfilOrangTuaResult.fromResponse(
        body,
        statusCode: response.statusCode,
      );

      if (result.success && result.user != null) {
        await AuthService.updateCurrentUser(result.user!);
      }

      return result;
    } on TimeoutException {
      return ProfilOrangTuaResult.failed(
        'Koneksi ke server melebihi batas waktu. Periksa jaringan Anda lalu coba lagi.',
      );
    } catch (e) {
      return ProfilOrangTuaResult.failed(
        'Gagal memuat profil dari server. Pastikan server Laravel aktif ($e)',
      );
    }
  }

  /// POST /api/ortu/profil (multipart/form-data)
  /// Memperbarui 6 field profil orang tua (nama, nik, email, no_hp, foto_profil/hapus_foto,
  /// serta current_password, password, password_confirmation saat mengubah kata sandi).
  Future<ProfilOrangTuaResult> updateProfil({
    required String nama,
    required String nik,
    required String email,
    required String noHp,
    String? currentPassword,
    String? password,
    String? passwordConfirmation,
    XFile? fotoProfil,
    bool hapusFoto = false,
  }) async {
    final token = await _ensureToken();
    if (token == null || token.isEmpty) {
      return ProfilOrangTuaResult.failed(
        'Sesi login Anda telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.ortuProfil),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['nama'] = OrangTuaValidators.normalizeNama(nama);
      request.fields['nik'] = nik.trim();
      request.fields['email'] = OrangTuaValidators.normalizeEmail(email);
      request.fields['no_hp'] = noHp.trim();
      request.fields['hapus_foto'] =
          (hapusFoto && fotoProfil == null) ? '1' : '0';

      final rawCurrentPassword = currentPassword ?? '';
      final rawPassword = password ?? '';
      final rawPasswordConfirmation = passwordConfirmation ?? '';
      if (rawCurrentPassword.isNotEmpty ||
          rawPassword.isNotEmpty ||
          rawPasswordConfirmation.isNotEmpty) {
        request.fields['current_password'] = rawCurrentPassword;
        request.fields['password'] = rawPassword;
        request.fields['password_confirmation'] = rawPasswordConfirmation;
      }

      if (fotoProfil != null) {
        final bytes = await fotoProfil.readAsBytes();
        final fallbackName = fotoProfil.path.split(RegExp(r'[/\\]')).last;
        final fileName = fotoProfil.name.trim().isNotEmpty
            ? fotoProfil.name.trim()
            : (fallbackName.isNotEmpty ? fallbackName : 'profil.jpg');

        request.files.add(
          http.MultipartFile.fromBytes(
            'foto_profil',
            bytes,
            filename: fileName,
          ),
        );
      }

      final streamedResponse = await request.send().timeout(_postTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      final body = _tryDecodeJson(response.body);

      if (response.statusCode == 401) {
        return ProfilOrangTuaResult.failed(
          body['message']?.toString() ??
              'Sesi login Anda telah berakhir. Silakan masuk kembali.',
          statusCode: 401,
        );
      }

      final result = ProfilOrangTuaResult.fromResponse(
        body,
        statusCode: response.statusCode,
      );

      if (result.success && result.user != null) {
        await AuthService.updateCurrentUser(result.user!);
      }

      return result;
    } on TimeoutException {
      return ProfilOrangTuaResult.failed(
        'Proses simpan profil melebihi batas waktu. Silakan coba lagi.',
      );
    } catch (e) {
      return ProfilOrangTuaResult.failed(
        'Gagal menyimpan perubahan profil. Periksa koneksi server ($e)',
      );
    }
  }
}