import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import '../models/riwayat_model.dart';

class RiwayatService {
  /// Mengambil data Riwayat Antropometri & Imunisasi dari API Laravel Prevanta.
  Future<RiwayatDashboardModel> getRiwayat({int? anakId}) async {
    // 1. Pulihkan sesi jika belum terisi di memori
    if (AuthService.currentToken == null || AuthService.currentToken!.isEmpty) {
      await AuthService().restoreSession();
    }

    final queryParams = anakId != null ? '?anak_id=$anakId' : '';
    final url = Uri.parse('${ApiConfig.ortuRiwayat}$queryParams');

    try {
      final response = await http
          .get(
            url,
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return RiwayatDashboardModel.fromJson(body);
      } else {
        debugPrint(
          'Gagal memuat ${ApiConfig.ortuRiwayat} (Status ${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error koneksi ${ApiConfig.ortuRiwayat}: $e');
    }

    // Fallback ke dummy data jika offline / server tidak merespons
    return _dummy(anakId ?? 1);
  }

  RiwayatDashboardModel _dummy(int anakId) {
    const arka = AnakRingkasModel(
      id: 1,
      nama: 'Muhammad Arka Pratama',
      nik: '3201122404240002',
      usiaLabel: '18 Bulan',
      jenisKelaminLabel: 'Laki-laki',
      infoPosyandu: 'Posyandu Mawar Melati • Data tersinkronisasi KMS',
    );
    const aisyah = AnakRingkasModel(
      id: 2,
      nama: 'Aisyah Putri Rahmadani',
      nik: '3204285807250001',
      usiaLabel: '3 Bulan',
      jenisKelaminLabel: 'Perempuan',
      infoPosyandu: 'Posyandu Mawar Melati • Data tersinkronisasi KMS',
    );
    const daftar = [arka, aisyah];

    // Data contoh hanya untuk Arka; anak lain menampilkan tampilan kosong.
    if (anakId != 1) {
      return const RiwayatDashboardModel(
        posyanduNama: 'Posyandu Jambu 77 - Desa Rowo Indah',
        notifCount: 3,
        statusPendampingan: 'Normal',
        anakAktif: aisyah,
        daftarAnak: daftar,
        pengukuran: [],
        imunisasi: [],
        diperbaruiLabel: '24 Oktober 2025',
      );
    }

    return const RiwayatDashboardModel(
      posyanduNama: 'Posyandu Jambu 77 - Desa Rowo Indah',
      notifCount: 3,
      statusPendampingan: 'Intervensi Gizi Aktif',
      anakAktif: arka,
      daftarAnak: daftar,
      diperbaruiLabel: '24 Oktober 2025',
      pengukuran: [
        PemeriksaanModel(
          usiaBulan: 18,
          judul: 'Pemeriksaan Usia 18 Bulan',
          tanggalLokasi: '24 Oktober 2025 • Posyandu Mawar',
          verifikator: 'Bidan Dewi Anggraini',
          terbaru: true,
          tb: MetrikModel(
            nilai: 77.8,
            unit: 'cm',
            footerLabel: 'Z-Score TB/U',
            footerNilai: '-3.12 SD',
            badge: 'Sangat Pendek',
            level: 'danger',
            ringkas: '-3.12 SD',
          ),
          bb: MetrikModel(
            nilai: 8.45,
            digits: 2,
            unit: 'kg',
            footerLabel: 'Z-Score BB/U',
            footerNilai: '-1.20 SD',
            badge: 'Gizi Baik / Normal',
            level: 'ok',
            ringkas: 'Normal',
          ),
          lila: MetrikModel(
            nilai: 12.8,
            unit: 'cm',
            footerLabel: 'Status LiLA',
            footerNilai: 'Kuning',
            badge: 'Waspada Ambang',
            level: 'warning',
            ringkas: 'Kuning',
          ),
          lk: MetrikModel(
            nilai: 48.0,
            unit: 'cm',
            footerLabel: 'Klasifikasi',
            footerNilai: 'Ideal',
            badge: 'Normosefali',
            level: 'info',
            ringkas: 'Normal',
          ),
        ),
        PemeriksaanModel(
          usiaBulan: 17,
          judul: 'Pemeriksaan Usia 17 Bulan',
          tanggalLokasi: '22 September 2025 • Posyandu Mawar',
          verifikator: 'Bidan Dewi Anggraini',
          tb: MetrikModel(
            nilai: 76.9,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'danger',
            ringkas: '-3.15 SD',
          ),
          bb: MetrikModel(
            nilai: 8.30,
            digits: 2,
            unit: 'kg',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'ok',
            ringkas: 'Normal',
          ),
          lila: MetrikModel(
            nilai: 12.6,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'warning',
            ringkas: 'Kuning',
          ),
          lk: MetrikModel(
            nilai: 47.8,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'info',
            ringkas: 'Normal',
          ),
        ),
        PemeriksaanModel(
          usiaBulan: 16,
          judul: 'Pemeriksaan Usia 16 Bulan',
          tanggalLokasi: '19 Agustus 2025 • Posyandu Mawar',
          verifikator: 'Bidan Dewi Anggraini',
          tb: MetrikModel(
            nilai: 75.8,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'danger',
            ringkas: '-3.20 SD',
          ),
          bb: MetrikModel(
            nilai: 8.15,
            digits: 2,
            unit: 'kg',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'ok',
            ringkas: 'Normal',
          ),
          lila: MetrikModel(
            nilai: 12.5,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'warning',
            ringkas: 'Kuning',
          ),
          lk: MetrikModel(
            nilai: 47.5,
            unit: 'cm',
            footerLabel: '',
            footerNilai: '',
            badge: '',
            level: 'info',
            ringkas: 'Normal',
          ),
        ),
      ],
      imunisasi: [
        ImunisasiModel(
          nama: 'Vitamin A Kapsul Merah (200.000 IU)',
          keterangan: 'Periode Bulan Vitamin A',
          jenis: JenisImunisasi.vitamin,
          tanggal: '14 Agustus 2025',
          usiaLabel: 'Usia 16 Bulan',
          petugas: 'Kader Ibu Siti Rahayu',
          jabatan: 'Kader Posyandu',
        ),
        ImunisasiModel(
          nama: 'Obat Cacing Albendazole',
          keterangan: 'Dosis pencegahan 200 mg',
          jenis: JenisImunisasi.obat,
          tanggal: '14 Agustus 2025',
          usiaLabel: 'Usia 16 Bulan',
          petugas: 'Kader Ibu Ratna',
          jabatan: 'Kader Posyandu',
        ),
        ImunisasiModel(
          nama: 'Campak Rubella (MR) Primer',
          keterangan: 'Dosis usia 9 bulan',
          jenis: JenisImunisasi.vaksin,
          tanggal: '24 Januari 2025',
          usiaLabel: 'Usia 9 Bulan',
          petugas: 'Bdn. Hj. Siti Aminah',
          jabatan: 'Puskesmas Pembantu',
        ),
        ImunisasiModel(
          nama: 'Polio 4 & DPT-HB-Hib 3',
          keterangan: 'Lengkap dosis primer',
          jenis: JenisImunisasi.polio,
          tanggal: '24 Agustus 2024',
          usiaLabel: 'Usia 4 Bulan',
          petugas: 'Bdn. Hj. Siti Aminah',
          jabatan: 'Bidan Desa',
        ),
        ImunisasiModel(
          nama: 'BCG & Hepatitis B 0 (HB0)',
          keterangan: 'Imunisasi neonatal awal',
          jenis: JenisImunisasi.bcg,
          tanggal: '24 April 2024',
          usiaLabel: '0 Hari (Saat Lahir)',
          petugas: 'Bdn. Dewi Anggraini',
          jabatan: 'Bidan Praktik Mandiri',
        ),
      ],
    );
  }
}
