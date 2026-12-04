import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/service/edukasi_service.dart';

void main() {
  tearDown(() {
    AuthService.currentToken = null;
    AuthService.currentUser = null;
  });

  test('EdukasiService mengarahkan role orang_tua ke /orangtua/edukasi dengan parameter q',
      () async {
    AuthService.currentToken = 'token-ortu';
    Uri? requestedUri;

    final mockClient = MockClient((request) async {
      requestedUri = request.url;
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'kategori_list': ['Semua Topik', 'Gizi & MP-ASI'],
            'edukasi': [
              {
                'id': 1,
                'judul': 'Panduan MP-ASI Sehat',
                'kategori': 'Gizi & MP-ASI',
                'konten': 'Berikan protein hewani setiap hari.',
                'gambar': null,
                'created_at': '2026-12-01 08:00:00',
              },
            ],
          },
        }),
        200,
      );
    });

    final service = EdukasiService(httpClient: mockClient);
    final result = await service.getEdukasi(
      role: 'orang_tua',
      kategori: 'Gizi & MP-ASI',
      search: 'protein',
    );

    expect(result.success, isTrue);
    expect(result.articles, hasLength(1));
    expect(result.articles.first.title, 'Panduan MP-ASI Sehat');
    expect(requestedUri?.path, endsWith('/orangtua/edukasi'));
    expect(requestedUri?.queryParameters['kategori'], 'Gizi & MP-ASI');
    expect(requestedUri?.queryParameters['q'], 'protein');
  });

  test('EdukasiService tetap mengarahkan role kader ke /kader/edukasi',
      () async {
    AuthService.currentToken = 'token-kader';
    Uri? requestedUri;

    final mockClient = MockClient((request) async {
      requestedUri = request.url;
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'kategori_list': ['Semua Topik'],
            'edukasi': [],
          },
        }),
        200,
      );
    });

    final service = EdukasiService(httpClient: mockClient);
    final result = await service.getEdukasi(role: 'kader');

    expect(result.success, isTrue);
    expect(requestedUri?.path, endsWith('/kader/edukasi'));
  });
}
