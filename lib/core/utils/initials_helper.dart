import 'package:flutter/material.dart';

/// Helper fungsi untuk mengekstrak inisial nama secara otomatis:
/// - 1 kata: 1 huruf pertama (contoh: "Revalino" -> "R")
/// - 2 kata: 2 huruf pertama dari masing-masing kata (contoh: "David Beckham" -> "DB")
/// - >2 kata: 2 huruf pertama dari 2 kata pertama (contoh: "Muhammad Rizky Pratama" -> "MR")
String getInitialsFromName(String? name, {String fallback = 'A'}) {
  if (name == null) return fallback;
  final cleanName = name.trim();
  if (cleanName.isEmpty) return fallback;

  // Pisahkan kata berdasarkan satu atau beberapa spasi
  final words = cleanName
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  if (words.isEmpty) return fallback;

  if (words.length == 1) {
    return words[0].characters.first.toUpperCase();
  }

  // 2 kata atau lebih: ambil huruf pertama dari 2 kata pertama
  final first = words[0].characters.first.toUpperCase();
  final second = words[1].characters.first.toUpperCase();
  return '$first$second';
}
