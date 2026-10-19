import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Base Font Family: Plus Jakarta Sans (Sesuai web Prevanta)
  static TextStyle get _base => GoogleFonts.plusJakartaSans();

  // ==========================================
  // HEADINGS (Judul Halaman, Hero Banner, Section)
  // ==========================================
  
  /// H1 / Display (Judul Banner Anakku / Hero, ex: "Halo, Bunda!")
  static TextStyle get h1 => _base.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        height: 1.25,
        letterSpacing: -0.5,
      );

  /// H2 / Section Title (Judul bagian, ex: "Status Pertumbuhan", "Jadwal Posyandu")
  static TextStyle get h2 => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.3,
        letterSpacing: -0.3,
      );

  /// H3 / Sub-section / Card Title (Judul dalam kartu/dialog)
  static TextStyle get h3 => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.35,
      );

  // ==========================================
  // BODY / CONTENT (Paragraf & Keterangan)
  // ==========================================

  /// Body Regular (Teks paragraf standar)
  static TextStyle get bodyRegular => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body Medium (Teks paragraf berbobot sedang)
  static TextStyle get bodyMedium => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body SemiBold (Teks penting di paragraf / data label)
  static TextStyle get bodySemiBold => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.5,
      );

  // ==========================================
  // SMALL / CAPTION / SUBTITLE
  // ==========================================

  /// Caption / Small Regular (Keterangan waktu, info sekunder)
  static TextStyle get captionRegular => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.4,
      );

  /// Caption Medium (Keterangan dengan bobot sedang)
  static TextStyle get captionMedium => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.4,
      );

  /// Caption SemiBold (Label form kecil, timestamp penting)
  static TextStyle get captionSemiBold => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textBody,
        height: 1.4,
      );

  // ==========================================
  // BUTTONS & BADGES / PILLS
  // ==========================================

  /// Label Tombol Utama (CTA Button)
  static TextStyle get button => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.2,
      );

  /// Badge / Pill Status (ex: "Normal", "Gizi Kurang", "Aktif")
  static TextStyle get badge => _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      );

  // ==========================================
  // METRICS / ANGKA STATISTIK (BB, TB, Umur)
  // ==========================================

  /// Angka Besar Pengukuran (ex: "11.2", "85")
  static TextStyle get metricValue => _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
      );

  /// Satuan Pengukuran (ex: "kg", "cm", "bulan")
  static TextStyle get metricUnit => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      );
}
