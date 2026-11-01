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

  const ArticleModel({
    required this.id,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.description,
    required this.readTime,
    this.konten = '',
    required this.imageUrl,
  });
}
