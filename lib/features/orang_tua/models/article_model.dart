import 'package:flutter/material.dart';

class ArticleModel {
  final String id;
  final String tag;
  final Color tagColor;
  final String title;
  final String description;
  final String readTime;

  /// Konten lengkap artikel — diisi oleh kader API; kosong pada data statis orang tua.
  final String konten;

  final String imageUrl;

  /// Tanggal artikel (misal: "25 Nov 2026")
  final String? tanggalFormatted;

  /// Waktu pembuatan artikel untuk filter rentang waktu (misal 2 minggu)
  final DateTime? createdAt;

  const ArticleModel({
    required this.id,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.description,
    required this.readTime,
    this.konten = '',
    required this.imageUrl,
    this.tanggalFormatted,
    this.createdAt,
  });

  static Color resolveTagColor(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('imunisasi') || lower.contains('vaksin')) {
      return const Color(0xFFE11D48); // Rose
    } else if (lower.contains('gizi') || lower.contains('mp-asi')) {
      return const Color(0xFFD97706); // Amber
    } else if (lower.contains('stimulasi') || lower.contains('tumbuh')) {
      return const Color(0xFF0D9488); // Teal
    } else if (lower.contains('tidur') || lower.contains('istirahat')) {
      return const Color(0xFF6366F1); // Indigo
    } else if (lower.contains('sanitasi') ||
        lower.contains('bersih') ||
        lower.contains('diare')) {
      return const Color(0xFF059669); // Emerald
    } else if (lower.contains('gtm') || lower.contains('khusus')) {
      return const Color(0xFFEA580C); // Orange
    }
    return const Color(0xFFE11D48);
  }

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    final tag = (json['kategori'] ?? json['tag'] ?? 'Edukasi').toString();
    final konten = (json['konten'] ?? json['deskripsi'] ?? '').toString();
    final title = (json['judul'] ?? json['title'] ?? '-').toString();
    final img = (json['gambar_url'] ?? json['gambar'] ?? json['imageUrl'] ?? '')
        .toString();

    DateTime? parsedDate;
    if (json['created_at'] != null) {
      parsedDate = DateTime.tryParse(json['created_at'].toString());
    }

    String? tglFormatted = json['tanggal_formatted']?.toString();
    if (tglFormatted == null && parsedDate != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      tglFormatted =
          '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
    }

    return ArticleModel(
      id: (json['id'] ?? '').toString(),
      tag: tag,
      tagColor: resolveTagColor(tag),
      title: title,
      description:
          konten.length > 110 ? '${konten.substring(0, 110)}...' : konten,
      readTime: (json['read_time'] ?? json['readTime'] ?? '3 mnt').toString(),
      konten: konten,
      imageUrl: img.isNotEmpty
          ? img
          : 'https://images.unsplash.com/photo-1544126592-807ade215a0b?auto=format&fit=crop&w=800&q=80',
      tanggalFormatted: tglFormatted ?? json['tanggal']?.toString(),
      createdAt: parsedDate,
    );
  }
}
