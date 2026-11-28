// File: lib/features/orang_tua/service/kms_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/kms_model.dart';
import 'package:prevanta_mobile/shared/models/kms_chart_point_model.dart';

class KmsService {
  // [TEMPEL BLOK 2A DI SINI: Method getKmsData HTTP Request]
  /// Mengambil data Buku KMS & Grafik WHO spesifik untuk balita yang dipilih.
  Future<KmsPageModel> getKmsData({int? balitaId}) async {
    final String urlString = balitaId != null
        ? '${ApiConfig.ortuMonitoring}?balita_id=$balitaId'
        : ApiConfig.ortuMonitoring;
    final Uri url = Uri.parse(urlString);

    try {
      final response = await http
          .get(
            url,
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return KmsPageModel.fromJson(body);
      } else {
        debugPrint(
          'Gagal memuat /api/ortu/monitoring (Status ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error koneksi /api/ortu/monitoring: $e');
    }

    return getDummyFigmaData(balitaId: balitaId);
  }




  // [TEMPEL BLOK 2B DI SINI: Method getDummyFigmaData Fallback]
  /// Data fallback sesuai desain Figma jika aplikasi dijalankan tanpa server Laravel.
  KmsPageModel getDummyFigmaData({int? balitaId}) {
    final int id = balitaId ?? 1;
    return KmsPageModel(
      id: id,
      kodeBalita: 'BLT-${id.toString().padLeft(3, '0')}',
      nama: 'Muhammad Arka Pratama',
      nik: '3201122404240002',
      jenisKelamin: 'L',
      tanggalLahirLabel: '18 April 2023',
      usiaSekarangLabel: '3 thn 5 bln',
      namaOrangTua: 'Bunda Rina',
      domisili: 'RT 03 / RW 03, Sukamaju',
      posyanduNama: 'Posyandu Jambu 77 - Desa Rowo Indah',
      notifCount: 3,
      pengukuranTerakhir: const KmsMeasurementModel(
        id: 101,
        tanggal: '24 Oktober 2025',
        usiaLabel: 'Usia 18 Bulan',
        isVerified: true,
        verifikasiLabel: 'Terverifikasi oleh Bidan Desa',
        tinggiBadan: 77.8,
        beratBadan: 8.45,
        lila: 12.8,
        lingkarKepala: 48.0,
        zScore: -3.12,
        statusPertumbuhan: 'Sangat Pendek',
        tone: 'danger',
        bbBadge: '-1.20 SD • BB Normal',
        lilaBadge: 'Pita Kuning - Waspada',
        lkBadge: 'Normosefali - Sesuai',
        tindakLanjut:
            'Perlu rujukan segera ke Puskesmas untuk evaluasi gagal tumbuh & gizi buruk.',
        catatanPenyuluhan:
            'Grafik TB/U anak berada di zona sangat pendek (< -3.0 SD). Disarankan pemberian asupan protein hewani harian secara teratur (minimal 1-2 butir telur atau kombinasi hati ayam/ikan per hari) serta pengawasan PMT Pemulihan lokal dan pembatasan camilan berpemanis sebelum makan utama.',
        konselor: 'Bdn. Dewi Anggraini, S.Tr.Keb',
        pendamping: 'Ibu Siti Rahayu (Kader Posyandu)',
      ),
      riwayatPengukuran: const [
        KmsMeasurementModel(
          id: 101,
          tanggal: '24 Oktober 2025',
          usiaLabel: '18 Bulan',
          isVerified: true,
          verifikasiLabel: 'Terverifikasi Bidan',
          tinggiBadan: 77.8,
          beratBadan: 8.45,
          lila: 12.8,
          lingkarKepala: 48.0,
          zScore: -3.12,
          statusPertumbuhan: 'Sangat Pendek',
          tone: 'danger',
          bbBadge: '-1.20 SD • BB Normal',
          lilaBadge: 'Pita Kuning - Waspada',
          lkBadge: 'Normosefali - Sesuai',
          tindakLanjut:
              'Perlu rujukan segera ke Puskesmas untuk evaluasi gagal tumbuh & gizi buruk.',
          catatanPenyuluhan:
              'Grafik TB/U anak berada di zona sangat pendek (< -3.0 SD). Disarankan pemberian asupan protein hewani harian secara teratur (minimal 1-2 butir telur atau kombinasi hati ayam/ikan per hari) serta pengawasan PMT Pemulihan lokal dan pembatasan camilan berpemanis sebelum makan utama.',
          konselor: 'Bdn. Dewi Anggraini, S.Tr.Keb',
          pendamping: 'Ibu Siti Rahayu (Kader Posyandu)',
        ),
        KmsMeasurementModel(
          id: 100,
          tanggal: '20 September 2025',
          usiaLabel: '17 Bulan',
          isVerified: true,
          verifikasiLabel: 'Terverifikasi Bidan',
          tinggiBadan: 76.5,
          beratBadan: 8.30,
          lila: 12.6,
          lingkarKepala: 47.8,
          zScore: -3.05,
          statusPertumbuhan: 'Sangat Pendek',
          tone: 'danger',
          bbBadge: '-1.25 SD • BB Normal',
          lilaBadge: 'Pita Kuning - Waspada',
          lkBadge: 'Normosefali - Sesuai',
          tindakLanjut: 'Pemantauan berkala dan PMT Pemulihan.',
          konselor: 'Bdn. Dewi Anggraini, S.Tr.Keb',
          pendamping: 'Ibu Siti Rahayu (Kader Posyandu)',
        ),
      ],
      // Kosong secara default agar Tab "Imunisasi & vitamin" menampilkan tampilan persis Gambar Figma 2
      imunisasiVitaminList: const [],
      charts: const {
        'tb-u': [
          KmsChartPointModel(
            x: 0,
            y: -0.2,
            labelX: 'Lahir',
            calloutTitle: 'TB 49.5 cm (-0.20)',
            calloutSub: 'Zona Normal',
          ),
          KmsChartPointModel(
            x: 3,
            y: -0.7,
            labelX: '3 Bln',
            calloutTitle: 'TB 59.8 cm (-0.70)',
            calloutSub: 'Zona Normal',
          ),
          KmsChartPointModel(
            x: 6,
            y: -1.6,
            labelX: '6 Bln',
            calloutTitle: 'TB 64.2 cm (-1.60)',
            calloutSub: 'Zona Normal',
          ),
          KmsChartPointModel(
            x: 9,
            y: -2.2,
            labelX: '9 Bln',
            calloutTitle: 'TB 67.5 cm (-2.20)',
            calloutSub: 'Zona Pendek',
          ),
          KmsChartPointModel(
            x: 12,
            y: -2.5,
            labelX: '12 Bln',
            calloutTitle: 'TB 71.0 cm (-2.50)',
            calloutSub: 'Zona Pendek',
          ),
          KmsChartPointModel(
            x: 15,
            y: -2.8,
            labelX: '15 Bln',
            calloutTitle: 'TB 74.3 cm (-2.80)',
            calloutSub: 'Zona Pendek',
          ),
          KmsChartPointModel(
            x: 18,
            y: -3.12,
            labelX: '18 Bln',
            calloutTitle: 'TB 77.8 cm (-3.12)',
            calloutSub: 'Zona Sangat Pendek',
          ),
        ],
        'bb-u': [
          KmsChartPointModel(
            x: 0,
            y: 3.2,
            labelX: 'Lahir',
            calloutTitle: 'BB 3.20 kg',
            calloutSub: 'Usia 0 Bulan',
          ),
          KmsChartPointModel(
            x: 6,
            y: 6.4,
            labelX: '6 Bln',
            calloutTitle: 'BB 6.40 kg',
            calloutSub: 'Usia 6 Bulan',
          ),
          KmsChartPointModel(
            x: 12,
            y: 7.6,
            labelX: '12 Bln',
            calloutTitle: 'BB 7.60 kg',
            calloutSub: 'Usia 12 Bulan',
          ),
          KmsChartPointModel(
            x: 18,
            y: 8.45,
            labelX: '18 Bln',
            calloutTitle: 'BB 8.45 kg (-1.20)',
            calloutSub: 'BB Normal',
          ),
        ],
        'bb-tb': [
          KmsChartPointModel(
            x: 50,
            y: 3.2,
            labelX: '50 cm',
            calloutTitle: '3.2 kg / 50 cm',
            calloutSub: 'Gizi Baik',
          ),
          KmsChartPointModel(
            x: 64,
            y: 6.4,
            labelX: '64 cm',
            calloutTitle: '6.4 kg / 64 cm',
            calloutSub: 'Gizi Baik',
          ),
          KmsChartPointModel(
            x: 71,
            y: 7.6,
            labelX: '71 cm',
            calloutTitle: '7.6 kg / 71 cm',
            calloutSub: 'Gizi Baik',
          ),
          KmsChartPointModel(
            x: 77.8,
            y: 8.45,
            labelX: '78 cm',
            calloutTitle: '8.45 kg / 77.8 cm',
            calloutSub: 'Gizi Baik (Proporsional)',
          ),
        ],
      },
    );
  }
}