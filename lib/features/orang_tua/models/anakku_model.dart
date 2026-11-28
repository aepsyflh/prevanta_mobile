import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';
import 'article_model.dart';

class AgendaPosyanduModel {
  final String prioritasLabel;
  final String hariLagiLabel;
  final String judul;
  final String deskripsi;
  final String bulanSingkat;
  final String tanggalHari;
  final String waktuLabel;
  final String lokasi;

  const AgendaPosyanduModel({
    required this.prioritasLabel,
    required this.hariLagiLabel,
    required this.judul,
    required this.deskripsi,
    required this.bulanSingkat,
    required this.tanggalHari,
    required this.waktuLabel,
    required this.lokasi,
  });

  factory AgendaPosyanduModel.fromJson(Map<String, dynamic> json) {
    final int? hariLagi = int.tryParse('${json['hari_lagi'] ?? ''}');
    return AgendaPosyanduModel(
      prioritasLabel: (json['tag'] ?? 'Jadwal').toString(),
      hariLagiLabel: hariLagi != null
          ? '$hariLagi Hari Lagi'
          : (json['hari_lagi_label'] ?? '- Hari Lagi').toString(),
      judul: (json['judul'] ?? json['jenis_kegiatan'] ?? '-').toString(),
      deskripsi: (json['deskripsi'] ?? json['keterangan'] ?? '-').toString(),
      bulanSingkat: (json['tanggal_bulan'] ?? 'NOV').toString().toUpperCase(),
      tanggalHari: (json['tanggal_hari'] ?? '01').toString(),
      waktuLabel: (json['waktu_label'] ?? '-').toString(),
      lokasi: (json['lokasi'] ?? 'Posyandu').toString(),
    );
  }
}

class BalitaAnakkuModel {
  final int id;
  final String nama;
  final String nik;
  final String jenisKelamin;       // 'L' atau 'P'
  final String usiaLabel;          // Contoh: '15,0 Bulan'
  final String tanggalLahir;       // Contoh: '29 Jul 2025'
  final String namaOrangTua;       // Contoh: 'Orang Tua: Budi Santoso'
  final String? alamat;            // Contoh: 'Dusun Krajan, RT 01/RW 03, Desa Karangharjo'
  final String tanggalUkur;        // Contoh: '25 Okt 2026'
  final String statusPertumbuhan;  // Contoh: 'pendek', 'Sangat Pendek', 'Normal'
  final String level;              // 'danger' (merah) | 'warning' (oranye) | 'ok' (hijau)
  final double pbTb;
  final double bb;
  final double lila;
  final String zScoreFootnote;     // Contoh: 'Z-Score: -2.35 SD'
  final String? zScoreTerakhirNote;// Contoh: 'Z-Score terakhir: -2.35 SD'
  final String? tindakLanjutLabel; // Contoh: 'Perlu Tindak Lanjut & Intervensi'
  final String? catatanPenyuluhan; // Catatan dari Bidan
  final String? fotoProfil;

  const BalitaAnakkuModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.usiaLabel,
    required this.tanggalLahir,
    required this.namaOrangTua,
    this.alamat,
    required this.tanggalUkur,
    required this.statusPertumbuhan,
    required this.level,
    required this.pbTb,
    required this.bb,
    required this.lila,
    required this.zScoreFootnote,
    this.zScoreTerakhirNote,
    this.tindakLanjutLabel,
    this.catatanPenyuluhan,
    this.fotoProfil,
  });

  factory BalitaAnakkuModel.fromJson(Map<String, dynamic> json) {
    final String status =
        (json['status_pertumbuhan'] ?? 'Normal').toString();
    final String statusLower = status.toLowerCase();

    // Tentukan level ('danger' | 'warning' | 'ok') sama persis dengan anakku.blade.php
    String computedLevel = (json['level'] ?? '').toString();
    if (computedLevel.isEmpty) {
      if (statusLower.contains('sangat pendek') ||
          statusLower.contains('sangat kurus') ||
          statusLower.contains('buruk')) {
        computedLevel = 'danger';
      } else if (statusLower.contains('pendek') ||
          statusLower.contains('kurus') ||
          statusLower.contains('kurang')) {
        computedLevel = 'warning';
      } else {
        computedLevel = 'ok';
      }
    }

    final String rawZScore = (json['z_score'] ?? '-').toString();

    return BalitaAnakkuModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      nama: (json['nama'] ?? '-').toString(),
      nik: (json['nik'] ?? '-').toString(),
      jenisKelamin: (json['jenis_kelamin'] ?? 'L')
              .toString()
              .toUpperCase()
              .startsWith('P')
          ? 'P'
          : 'L',
      usiaLabel:
          (json['usia_label'] ?? '${json['usia_bulan'] ?? 0} Bulan').toString(),
      tanggalLahir:
          (json['tanggal_lahir_label'] ?? json['tanggal_lahir'] ?? '-').toString(),
      namaOrangTua:
          (json['nama_orang_tua'] ?? json['info_ortu_alamat'] ?? 'Orang Tua: -')
              .toString(),
      alamat: json['alamat']?.toString(),
      tanggalUkur: (json['tanggal_ukur'] ?? '-').toString(),
      statusPertumbuhan: status,
      level: computedLevel,
      pbTb: double.tryParse('${json['tinggi_badan'] ?? json['pb_tb'] ?? 0}') ?? 0.0,
      bb: double.tryParse('${json['berat_badan'] ?? json['bb'] ?? 0}') ?? 0.0,
      lila:
          double.tryParse('${json['lingkar_lengan_atas'] ?? json['lila'] ?? 0}') ??
              0.0,
      zScoreFootnote: rawZScore != '-' && rawZScore.isNotEmpty
          ? 'Z-Score: $rawZScore SD'
          : 'Z-Score: -',
      zScoreTerakhirNote: json['z_score'] != null && rawZScore != '-'
          ? 'Z-Score terakhir: $rawZScore SD'
          : null,
      tindakLanjutLabel: json['tindak_lanjut_label']?.toString(),
      catatanPenyuluhan: json['catatan_penyuluhan']?.toString(),
      fotoProfil: json['foto_profil_url']?.toString() ?? json['foto_profil']?.toString(),
    );
  }

  BalitaMonitoringItem toMonitoringItem() {
    String statusKey = 'normal';
    final String lvl = level.toLowerCase();
    if (lvl == 'danger') {
      statusKey = 'danger';
    } else if (lvl == 'warning') {
      statusKey = 'warning';
    } else if (lvl == 'info') {
      statusKey = 'info';
    }

    final String initial = getInitialsFromName(nama);
    final Color avatarColor = jenisKelamin.toUpperCase() == 'L'
        ? const Color(0xFF2563EB)
        : const Color(0xFFEC4899);

    return BalitaMonitoringItem(
      id: id.toString(),
      nama: nama,
      nik: nik,
      usia: usiaLabel,
      tanggalLahir: tanggalLahir,
      ibu: namaOrangTua,
      tanggalUkur: tanggalUkur,
      pbTb: pbTb,
      bb: bb,
      lila: lila,
      statusKey: statusKey,
      highlightLabel: statusPertumbuhan,
      referralLabel: tindakLanjutLabel,
      initial: initial,
      avatarColor: avatarColor,
      avatarBgColor: const Color(0xFF9B2A4A),
      avatarTextColor: Colors.white,
      jenisKelamin: jenisKelamin,
      photoUrl: fotoProfil,
    );
  }
}

class AnakkuDashboardModel {
  final String posyanduNama;
  final int notifCount;
  final String sapaanKeluarga;
  final String tanggalHariIni;
  final String periodeSiklus;
  final List<AgendaPosyanduModel> agendaList;
  final List<BalitaAnakkuModel> anakList;
  final List<ArticleModel> edukasiTerbaruList;

  const AnakkuDashboardModel({
    required this.posyanduNama,
    required this.notifCount,
    required this.sapaanKeluarga,
    required this.tanggalHariIni,
    required this.periodeSiklus,
    required this.agendaList,
    required this.anakList,
    this.edukasiTerbaruList = const [],
  });

  AnakkuDashboardModel copyWith({
    String? posyanduNama,
    int? notifCount,
    String? sapaanKeluarga,
    String? tanggalHariIni,
    String? periodeSiklus,
    List<AgendaPosyanduModel>? agendaList,
    List<BalitaAnakkuModel>? anakList,
    List<ArticleModel>? edukasiTerbaruList,
  }) {
    return AnakkuDashboardModel(
      posyanduNama: posyanduNama ?? this.posyanduNama,
      notifCount: notifCount ?? this.notifCount,
      sapaanKeluarga: sapaanKeluarga ?? this.sapaanKeluarga,
      tanggalHariIni: tanggalHariIni ?? this.tanggalHariIni,
      periodeSiklus: periodeSiklus ?? this.periodeSiklus,
      agendaList: agendaList ?? this.agendaList,
      anakList: anakList ?? this.anakList,
      edukasiTerbaruList: edukasiTerbaruList ?? this.edukasiTerbaruList,
    );
  }

  factory AnakkuDashboardModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final List<dynamic> rawAgenda = data['agenda_list'] is List
        ? data['agenda_list'] as List<dynamic>
        : [];
    final List<dynamic> rawAnak = data['anak_list'] is List
        ? data['anak_list'] as List<dynamic>
        : [];
    final List<dynamic> rawEdukasi = data['edukasi_terbaru'] is List
        ? data['edukasi_terbaru'] as List<dynamic>
        : (data['edukasi_list'] is List
            ? data['edukasi_list'] as List<dynamic>
            : []);

    final String defaultSapaan =
        (AuthService.currentUser?.nama.trim().isNotEmpty == true)
            ? '${AuthService.currentUser!.nama.trim()}!'
            : 'Bunda & Ayah!';

    final String rawPosyandu = (data['posyandu_nama'] ?? '').toString().trim();
    final String rawSapaan = (data['sapaan_keluarga'] ?? '').toString().trim();
    final String rawTanggal = (data['tanggal_hari_ini'] ?? '').toString().trim();
    final String rawSiklus = (data['periode_siklus'] ?? '').toString().trim();

    return AnakkuDashboardModel(
      posyanduNama: rawPosyandu.isNotEmpty ? rawPosyandu : 'Posyandu Terpadu',
      notifCount: int.tryParse('${data['notif_count'] ?? 0}') ?? 0,
      sapaanKeluarga: rawSapaan.isNotEmpty ? rawSapaan : defaultSapaan,
      tanggalHariIni:
          rawTanggal.isNotEmpty ? rawTanggal : _formatTanggalHariIniIndonesia(),
      periodeSiklus:
          rawSiklus.isNotEmpty ? rawSiklus : _formatPeriodeSiklusIndonesia(),
      agendaList: rawAgenda
          .whereType<Map<String, dynamic>>()
          .map(AgendaPosyanduModel.fromJson)
          .toList(),
      anakList: rawAnak
          .whereType<Map<String, dynamic>>()
          .map(BalitaAnakkuModel.fromJson)
          .toList(),
      edukasiTerbaruList: rawEdukasi
          .whereType<Map<String, dynamic>>()
          .map(ArticleModel.fromJson)
          .toList(),
    );
  }

  static String _formatTanggalHariIniIndonesia() {
    const namaHari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final now = DateTime.now();
    return '${namaHari[now.weekday - 1]}, ${now.day} ${namaBulan[now.month - 1]} ${now.year}';
  }

  static String _formatPeriodeSiklusIndonesia() {
    const bulanSingkat = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    return 'Siklus ${bulanSingkat[now.month - 1]} ${now.year}';
  }
}