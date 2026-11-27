import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/anakku_model.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';

class AnakkuService {
  /// Mengambil data Dashboard Orang Tua (Anakku) dari API Laravel.
  Future<AnakkuDashboardModel> getDashboardData() async {
    // 1. Pulihkan sesi jika belum terisi di memori
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final primaryUrl = Uri.parse(ApiConfig.ortuDashboard);

    try {
      final response = await http
          .get(
            primaryUrl,
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return AnakkuDashboardModel.fromJson(body);
      } else {
        debugPrint(
          'Gagal memuat /api/ortu/dashboard (Status ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error koneksi /api/ortu/dashboard: $e');
    }

    return getDummyFigmaData();
  }

  /// Data fallback jika aplikasi dijalankan tanpa server Laravel
  AnakkuDashboardModel getDummyFigmaData() {
    return AnakkuDashboardModel(
      posyanduNama: 'Posyandu Jambu 77 - Desa Rowo Indah',
      notifCount: 3,
      sapaanKeluarga: 'Budi Santoso!',
      tanggalHariIni: 'Kamis, 29 Oktober 2026',
      periodeSiklus: 'Siklus Okt 2026',
      agendaList: [
        AgendaPosyanduModel(
          prioritasLabel: 'Jadwal',
          hariLagiLabel: '3 Hari Lagi',
          judul: 'Posyandu Rutin & Penimbangan Balita',
          deskripsi:
              'Penimbangan berat badan, pengukuran panjang/tinggi badan, dan pemantauan tumbuh kembang.',
          bulanSingkat: 'NOV',
          tanggalHari: '01',
          waktuLabel: 'Minggu Pagi • 08.00 - 11.30 WIB',
          lokasi: 'Balai RW 01 Posyandu Mawar',
        ),
        AgendaPosyanduModel(
          prioritasLabel: 'Jadwal',
          hariLagiLabel: '10 Hari Lagi',
          judul: 'Bulan Imunisasi & Pembagian Vitamin A',
          deskripsi:
              'Pemberian vitamin A dosis tinggi dan imunisasi lengkap balita.',
          bulanSingkat: 'NOV',
          tanggalHari: '08',
          waktuLabel: 'Minggu Pagi • 08.00 - 11.30 WIB',
          lokasi: 'Puskesmas Pembantu Sukamaju',
        ),
      ],
      anakList: [
        BalitaAnakkuModel(
          id: 3,
          nama: 'Kenzo Al-Ghifari',
          nik: '3512011409240003',
          jenisKelamin: 'L',
          usiaLabel: '15,0 Bulan',
          tanggalLahir: '29 Jul 2025',
          namaOrangTua: 'Orang Tua: Budi Santoso',
          alamat: 'Dusun Krajan, RT 01/RW 03, Desa Karangharjo',
          tanggalUkur: '25 Okt 2026',
          statusPertumbuhan: 'pendek',
          level: 'warning',
          pbTb: 73.20,
          bb: 8.70,
          lila: 13.00,
          zScoreFootnote: 'Z-Score: -2.35 SD',
          zScoreTerakhirNote: 'Z-Score terakhir: -2.35 SD',
          tindakLanjutLabel: 'Perlu Tindak Lanjut & Intervensi',
          catatanPenyuluhan:
              'Perlu intervensi PMT pemulihan tinggi protein hewani (telur & ikan) serta evaluasi berat badan berkala.',
        ),
      ],
      edukasiTerbaruList: [
        ArticleModel(
          id: '101',
          tag: 'Stimulasi & Tumbuh Kembang',
          tagColor: Color(0xFF0D9488),
          title:
              'Main Bareng Ayah Bunda Rahasia Anak Cerdas dan Aktif Tanpa Ketergantungan...',
          description:
              'Tahukah Ayah dan Bunda bahwa bermain bersama anak adalah cara terbaik untuk membangun...',
          konten:
              'Tahukah Ayah dan Bunda bahwa bermain bersama anak adalah cara terbaik untuk membangun ikatan emosional dan menstimulasi kecerdasan motorik serta kognitif anak secara optimal. Melalui interaksi bermain yang aktif, anak belajar mengenali ekspresi emosi, mengasah daya imajinasi, dan mengurangi risiko ketergantungan pada gawai sejak usia dini.',
          readTime: '3 mnt',
          imageUrl:
              'https://images.unsplash.com/photo-1516627145497-ae6968895b74?auto=format&fit=crop&w=800&q=80',
          tanggalFormatted: '25 Nov 2026',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ArticleModel(
          id: '102',
          tag: 'Gizi & MP-ASI',
          tagColor: const Color(0xFFD97706),
          title: 'gizi',
          description: 'naksnhdkmwbsknabsjjfnf',
          konten:
              'Pemenuhan gizi seimbang serta asupan nutrisi makro dan mikro yang adekuat sangat penting untuk mendukung tumbuh kembang balita secara optimal dan bebas dari stunting.',
          readTime: '2 mnt',
          imageUrl:
              'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80',
          tanggalFormatted: '18 Nov 2026',
          createdAt: DateTime.now().subtract(const Duration(days: 8)),
        ),
      ],
    );
  }
}