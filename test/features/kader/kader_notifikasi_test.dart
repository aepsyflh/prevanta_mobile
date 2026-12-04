import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/kader_rejection_notification.dart';
import 'package:prevanta_mobile/features/kader/screens/notifikasi.dart';
import 'package:prevanta_mobile/features/kader/service/kader_notifikasi_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';

UserModel _makeUser(String role) => UserModel(
      id: 7,
      nama: role == 'bidan' ? 'Bidan Mawar' : 'Ibu Kader Melati',
      email: '$role@prevanta.test',
      role: role,
    );

void main() {
  tearDown(() {
    AuthService.currentToken = null;
    AuthService.currentUser = null;
    KaderNotifikasiService().setHttpClientForTesting(null);
    KaderNotifikasiService().clear();
  });

  group('KaderHeader — Ikon Lonceng & Badge Khusus Role Kader', () {
    testWidgets(
      'menampilkan ikon lonceng + badge merah di sebelah kiri profil untuk role kader',
      (tester) async {
        AuthService.currentToken = 'token-kader';
        AuthService.currentUser = _makeUser('kader');
        KaderNotifikasiService().setStateForTesting(
          notifications: const [
            KaderRejectionNotification(
              id: 'n1',
              namaBalita: 'Arka Putra Pratama',
              nikBalita: '3512010809260003',
              tanggalPengukuran: '04 Okt 2026',
              createdAt: '04 Dec 2026 14:30',
              isUnread: true,
            ),
          ],
          unreadCount: 2,
        );

        await tester.pumpWidget(
          MaterialApp(
            routes: {
              AppRoutes.kaderNotifikasi: (_) => const Scaffold(
                    body: Text('Halaman Notifikasi Kader'),
                  ),
            },
            home: const Scaffold(
              body: SafeArea(
                child: KaderHeader(horizontalPadding: 16),
              ),
            ),
          ),
        );

        expect(find.byKey(const Key('btn_kader_notifikasi_bell')), findsOneWidget);
        expect(find.byKey(const Key('kader_notifikasi_badge')), findsOneWidget);
        expect(find.text('2'), findsOneWidget);

        // Pastikan ikon lonceng berada di sebelah kiri avatar inisial profil ('I')
        final bellPos = tester.getCenter(
          find.byKey(const Key('btn_kader_notifikasi_bell')),
        );
        final avatarPos = tester.getCenter(find.text('I'));
        expect(bellPos.dx, lessThan(avatarPos.dx));
      },
    );

    testWidgets('menyembunyikan ikon lonceng notifikasi untuk role bidan',
        (tester) async {
      AuthService.currentToken = 'token-bidan';
      AuthService.currentUser = _makeUser('bidan');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SafeArea(
              child: KaderHeader(horizontalPadding: 16),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('btn_kader_notifikasi_bell')), findsNothing);
    });
  });

  group('KaderNotifikasiScreen — Daftar, Auto-Read, Hapus Satuan & Hapus Semua',
      () {
    testWidgets(
      'memuat daftar, otomatis mark-as-read, menghapus satuan dan hapus semua dengan pop-up konfirmasi',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        AuthService.currentToken = 'token-kader';
        AuthService.currentUser = _makeUser('kader');

        bool markReadCalled = false;
        String? deletedSingleId;
        bool deleteAllCalled = false;

        final serverItems = <Map<String, dynamic>>[
          {
            'id': 'notif-1',
            'nama_balita': 'Arka Putra Pratama',
            'nik_balita': '3512010809260003',
            'tanggal_pengukuran': '04 Okt 2026',
            'created_at': '04 Dec 2026 14:30',
            'is_unread': true,
          },
          {
            'id': 'notif-2',
            'nama_balita': 'Nadia Azzahra',
            'nik_balita': '3512010809260004',
            'tanggal_pengukuran': '05 Okt 2026',
            'created_at': '04 Dec 2026 14:40',
            'is_unread': false,
          },
        ];

        final mockClient = MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path.endsWith('/api/kader/notifikasi')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'notifications': serverItems,
                  'total_count': serverItems.length,
                  'unread_count':
                      serverItems.where((e) => e['is_unread'] == true).length,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.method == 'POST' &&
              request.url.path.endsWith('/api/kader/notifikasi/baca')) {
            markReadCalled = true;
            for (final item in serverItems) {
              item['is_unread'] = false;
            }
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Notifikasi penolakan ditandai sudah dibaca.',
                'data': {'total_count': serverItems.length, 'unread_count': 0},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.method == 'DELETE' &&
              request.url.path.endsWith('/api/kader/notifikasi/notif-1')) {
            deletedSingleId = 'notif-1';
            serverItems.removeWhere((e) => e['id'] == 'notif-1');
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Notifikasi penolakan berhasil dihapus.',
                'data': {
                  'remaining_count': serverItems.length,
                  'unread_count': 0,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.method == 'DELETE' &&
              request.url.path.endsWith('/api/kader/notifikasi')) {
            deleteAllCalled = true;
            serverItems.clear();
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Semua notifikasi penolakan berhasil dihapus.',
                'data': {'remaining_count': 0, 'unread_count': 0},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          return http.Response('Not Found', 404);
        });

        KaderNotifikasiService().setHttpClientForTesting(mockClient);

        await tester.pumpWidget(
          const MaterialApp(
            home: KaderNotifikasiScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(markReadCalled, isTrue);
        expect(KaderNotifikasiService().unreadCountNotifier.value, 0);
        expect(find.text('Arka Putra Pratama'), findsOneWidget);
        expect(find.text('Nadia Azzahra'), findsOneWidget);
        expect(find.text('2 notifikasi'), findsOneWidget);

        // 1. Hapus satuan lewat dialog konfirmasi
        await tester.tap(find.byKey(const Key('btn_delete_notif_notif-1')));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Notifikasi Penolakan?'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('btn_konfirmasi_hapus_notif_dialog')),
        );
        await tester.pumpAndSettle();

        expect(deletedSingleId, 'notif-1');
        expect(find.text('Arka Putra Pratama'), findsNothing);
        expect(find.text('Nadia Azzahra'), findsOneWidget);
        expect(find.text('1 notifikasi'), findsOneWidget);

        // 2. Hapus semua lewat dialog konfirmasi
        await tester.tap(find.byKey(const Key('btn_hapus_semua_notif')));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Semua Notifikasi?'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('btn_konfirmasi_hapus_notif_dialog')),
        );
        await tester.pumpAndSettle();

        expect(deleteAllCalled, isTrue);
        expect(find.text('Tidak ada notifikasi'), findsOneWidget);
        expect(
          find.text('Penolakan pengukuran dari bidan akan muncul di sini.'),
          findsOneWidget,
        );
      },
    );
  });
}
