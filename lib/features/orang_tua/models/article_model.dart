import 'package:flutter/material.dart';

class ArticleModel {
  final String id;
  final String tag;
  final Color tagColor;
  final String title;
  final String description;
  final String readTime;
  final String imageUrl;

  const ArticleModel({
    required this.id,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.description,
    required this.readTime,
    required this.imageUrl,
  });
}
