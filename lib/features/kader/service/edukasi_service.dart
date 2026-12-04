import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';

class EdukasiResult {
  final bool success;
  final String message;
  final List<String> categories;
  final List<ArticleModel> articles;

  const EdukasiResult({
    required this.success,
    required this.message,
    required this.categories,
    required this.articles,
  });

  factory EdukasiResult.empty({String message = ''}) {
    return EdukasiResult(
      success: false,
      message: message,
      categories: const ['Semua Topik'],
      articles: const [],
    );
  }
}

class EdukasiService {
  final http.Client? httpClient;

  EdukasiService({this.httpClient});

  bool _isOrangTuaRole(String role) {
    final normalized = role.trim().toLowerCase();
    return normalized == 'orang_tua' ||
        normalized == 'orangtua' ||
        normalized == 'ortu';
  }

  Color _getTagColor(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('imunisasi') || lower.contains('vaksin')) {
      return const Color(0xFFE11D48); // Rose
    } else if (lower.contains('gizi') || lower.contains('mp-asi')) {
      return const Color(0xFFD97706); // Amber
    } else if (lower.contains('stimulasi') || lower.contains('tumbuh')) {
      return const Color(0xFF0D9488); // Teal
    } else if (lower.contains('tidur') || lower.contains('istirahat')) {
      return const Color(0xFF6366F1); // Indigo
    } else if (lower.contains('sanitasi') || lower.contains('bersih') || lower.contains('diare')) {
      return const Color(0xFF059669); // Emerald
    } else if (lower.contains('gtm') || lower.contains('khusus')) {
      return const Color(0xFFEA580C); // Orange
    }
    return AppColors.primaryDark;
  }

  String _resolveImageUrl(dynamic item) {
    if (item is! Map<String, dynamic>) {
      return 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500';
    }

    final String gambarUrl = item['gambar_url']?.toString() ?? '';
    final String rawGambar = item['gambar']?.toString() ?? '';

    // Ambil host dari ApiConfig.baseUrl agar konsisten (tanpa memaksa port :443 pada HTTPS)
    final apiUri = Uri.parse(ApiConfig.baseUrl);
    final String serverHost =
        '${apiUri.scheme}://${apiUri.host}${apiUri.hasPort ? ':${apiUri.port}' : ''}';

    if (rawGambar.isNotEmpty) {
      if (rawGambar.startsWith('http://') || rawGambar.startsWith('https://')) {
        return rawGambar;
      }
      final cleanPath = rawGambar.startsWith('/') ? rawGambar.substring(1) : rawGambar;
      return '$serverHost/$cleanPath';
    }

    if (gambarUrl.isNotEmpty) {
      if (gambarUrl.contains('localhost') || gambarUrl.contains('127.0.0.1')) {
        final parsed = Uri.tryParse(gambarUrl);
        if (parsed != null) {
          final cleanPath = parsed.path.startsWith('/') ? parsed.path.substring(1) : parsed.path;
          return '$serverHost/$cleanPath';
        }
      }
      return gambarUrl;
    }

    return 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500';
  }

  /// Mengambil daftar artikel dan kategori materi edukasi dari API sesuai role.
  Future<EdukasiResult> getEdukasi({
    String? kategori,
    String? search,
    String? role,
  }) async {
    try {
      if (AuthService.currentToken == null ||
          AuthService.currentToken!.isEmpty) {
        await AuthService().restoreSession();
      }

      final token = AuthService.currentToken;
      final effectiveRole = role ?? AuthService.currentUser?.role ?? 'kader';
      final isOrtu = _isOrangTuaRole(effectiveRole);
      final primaryEndpoint =
          isOrtu ? ApiConfig.ortuEdukasi : ApiConfig.kaderEdukasi;

      final queryParams = <String, String>{
        if (kategori != null && kategori != 'Semua Topik') 'kategori': kategori,
        if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
      };

      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

      Future<http.Response> sendGet(String endpoint) {
        final uri = Uri.parse(endpoint).replace(
          queryParameters: queryParams.isEmpty ? null : queryParams,
        );
        final request = httpClient != null
            ? httpClient!.get(uri, headers: headers)
            : http.get(uri, headers: headers);
        return request.timeout(const Duration(seconds: 15));
      }

      var response = await sendGet(primaryEndpoint);

      // Fallback jika currentUser belum terisi/berbeda tetapi token valid untuk role lain
      if (response.statusCode == 403 && role == null) {
        final fallbackEndpoint =
            isOrtu ? ApiConfig.kaderEdukasi : ApiConfig.ortuEdukasi;
        response = await sendGet(fallbackEndpoint);
      }

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final data = body['data'] as Map<String, dynamic>? ?? {};

        final List<dynamic> catListRaw = data['kategori_list'] ?? [];
        final List<String> categories = catListRaw.map((e) => e.toString()).toList();
        if (categories.isEmpty) {
          categories.addAll([
            'Semua Topik',
            'Gizi & MP-ASI',
            'Imunisasi & Pencegahan',
            'Stimulasi & Tumbuh Kembang',
            'Kebutuhan Khusus / GTM',
            'Kesehatan & Sanitasi',
          ]);
        }

        final List<dynamic> articlesRaw = data['edukasi'] ?? [];
        final List<ArticleModel> articles = articlesRaw.map((item) {
          final m = item as Map<String, dynamic>;
          final tag = m['kategori']?.toString() ?? 'Edukasi';
          final konten = m['konten']?.toString() ?? '';
          final rawDate = m['created_at']?.toString();
          DateTime? parsedDate;
          if (rawDate != null) {
            parsedDate = DateTime.tryParse(rawDate);
          }
          String? tglFormatted = m['tanggal_formatted']?.toString();
          if (tglFormatted == null && parsedDate != null) {
            const months = [
              'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
              'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
            ];
            tglFormatted =
                '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
          }

          return ArticleModel(
            id: m['id']?.toString() ?? '',
            tag: tag,
            tagColor: _getTagColor(tag),
            title: m['judul']?.toString() ?? '',
            description: konten.length > 120 ? '${konten.substring(0, 120)}...' : konten,
            readTime: '3 mnt',
            konten: konten,
            imageUrl: _resolveImageUrl(m),
            tanggalFormatted: tglFormatted,
            createdAt: parsedDate,
          );
        }).toList();

        return EdukasiResult(
          success: true,
          message: 'Berhasil memuat materi edukasi',
          categories: categories,
          articles: articles,
        );
      } else {
        return EdukasiResult.empty(
          message: 'Gagal memuat materi edukasi (${response.statusCode})',
        );
      }
    } catch (e) {
      return EdukasiResult.empty(
        message: 'Terjadi kesalahan koneksi: $e',
      );
    }
  }

  /// Menambahkan materi edukasi baru ke API (mendukung file gambar dari galeri)
  Future<({bool success, String message})> createEdukasi({
    required String judul,
    required String kategori,
    required String konten,
    String? imagePath,
  }) async {
    try {
      final token = AuthService.currentToken;
      final uri = Uri.parse(ApiConfig.edukasi);

      if (imagePath != null && imagePath.isNotEmpty) {
        // Multipart request jika ada file gambar dari galeri
        final request = http.MultipartRequest('POST', uri);
        request.headers.addAll({
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });

        request.fields['judul'] = judul;
        request.fields['kategori'] = kategori;
        request.fields['konten'] = konten;

        request.files.add(
          await http.MultipartFile.fromPath('gambar', imagePath),
        );

        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        final body = jsonDecode(response.body);

        if (response.statusCode == 201 || response.statusCode == 200) {
          return (
            success: true,
            message: body['message']?.toString() ?? 'Materi edukasi berhasil dipublikasikan!',
          );
        } else if (response.statusCode == 422) {
          final errors = body['errors'] as Map<String, dynamic>?;
          final firstError = errors?.values.first is List
              ? (errors!.values.first as List).first.toString()
              : body['message']?.toString() ?? 'Validasi gagal';
          return (success: false, message: firstError);
        } else {
          return (
            success: false,
            message: body['message']?.toString() ?? 'Gagal mempublikasikan materi edukasi.',
          );
        }
      } else {
        // JSON request biasa jika tanpa gambar
        final response = await http.post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'judul': judul,
            'kategori': kategori,
            'konten': konten,
          }),
        );

        final body = jsonDecode(response.body);

        if (response.statusCode == 201 || response.statusCode == 200) {
          return (
            success: true,
            message: body['message']?.toString() ?? 'Materi edukasi berhasil dipublikasikan!',
          );
        } else if (response.statusCode == 422) {
          final errors = body['errors'] as Map<String, dynamic>?;
          final firstError = errors?.values.first is List
              ? (errors!.values.first as List).first.toString()
              : body['message']?.toString() ?? 'Validasi gagal';
          return (success: false, message: firstError);
        } else {
          return (
            success: false,
            message: body['message']?.toString() ?? 'Gagal mempublikasikan materi edukasi.',
          );
        }
      }
    } catch (e) {
      return (success: false, message: 'Gagal terhubung ke server: $e');
    }
  }

  /// Menghapus materi edukasi (Role Kader)
  Future<({bool success, String message})> deleteEdukasi(String id) async {
    try {
      final token = AuthService.currentToken;
      final uri = Uri.parse('${ApiConfig.edukasi}/$id');

      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return (
          success: true,
          message: body['message']?.toString() ?? 'Materi edukasi berhasil dihapus.',
        );
      } else {
        return (
          success: false,
          message: body['message']?.toString() ?? 'Gagal menghapus materi edukasi.',
        );
      }
    } catch (e) {
      return (success: false, message: 'Gagal terhubung ke server: $e');
    }
  }
}

