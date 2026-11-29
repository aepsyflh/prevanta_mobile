import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Konfigurasi tipografi profesional Prevanta (Opsi 1: Clinical Standard & Warmth)
/// - [Plus Jakarta Sans]: Display, Judul Halaman, Angka Metrik Medis & Tombol (Modern, Tegas, Berwibawa)
/// - [Inter]: Body text, Formulir, Label, NIK & Caption (Standar emas keterbacaan UI digital global)
class AppTextStyles {
  // ── FONT FAMILIES ───────────────────────────────────────────────────────────
  /// Display & Heading Font: Plus Jakarta Sans (Desain modern, kokoh, berstandar industri)
  static TextStyle get _display => GoogleFonts.plusJakartaSans();

  /// Body & Content Font: Inter (Keterbacaan teks dan angka kecil terbaik di dunia UI mobile)
  static TextStyle get _body => GoogleFonts.inter();

  // ==========================================
  // HEADINGS (Judul Halaman, Hero Banner, Section)
  // ==========================================

  /// H1 / Display (Judul Banner Anakku / Hero, ex: "Halo, Bunda!")
  static TextStyle get h1 => _display.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.judulhalaman,
        height: 1.25,
        letterSpacing: -0.6,
      );

  /// H2 / Section Title (Judul bagian, ex: "Status Pertumbuhan", "Jadwal Posyandu")
  static TextStyle get h2 => _display.copyWith(
        fontSize: 18.5,
        fontWeight: FontWeight.w800,
        color: AppColors.judulhalaman,
        height: 1.3,
        letterSpacing: -0.4,
      );

  /// H3 / Sub-section / Card Title (Judul dalam kartu/dialog)
  static TextStyle get h3 => _display.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        color: AppColors.judulhalaman,
        height: 1.35,
        letterSpacing: -0.2,
      );

  // ==========================================
  // BODY / CONTENT (Paragraf & Keterangan)
  // ==========================================

  /// Body Regular (Teks paragraf standar)
  static TextStyle get bodyRegular => _body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body Medium (Teks paragraf berbobot sedang)
  static TextStyle get bodyMedium => _body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body SemiBold (Teks penting di paragraf / data label)
  static TextStyle get bodySemiBold => _body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.5,
      );

  // ==========================================
  // SMALL / CAPTION / SUBTITLE
  // ==========================================

  /// Caption / Small Regular (Keterangan waktu, info sekunder)
  static TextStyle get captionRegular => _body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.4,
      );

  /// Caption Medium (Keterangan dengan bobot sedang)
  static TextStyle get captionMedium => _body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.4,
      );

  /// Caption SemiBold (Label form kecil, timestamp penting)
  static TextStyle get captionSemiBold => _body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textBody,
        height: 1.4,
      );

  // ==========================================
  // BUTTONS & BADGES / PILLS
  // ==========================================

  /// Label Tombol Utama (CTA Button)
  static TextStyle get button => _display.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.1,
      );

  /// Badge / Pill Status (ex: "Normal", "Gizi Kurang", "Aktif")
  static TextStyle get badge => _display.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      );

  // ==========================================
  // METRICS / ANGKA STATISTIK (BB, TB, Umur)
  // ==========================================

  /// Angka Besar Pengukuran (ex: "11.2", "85")
  static TextStyle get metricValue => _display.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
      );

  /// Satuan Pengukuran (ex: "kg", "cm", "bulan")
  static TextStyle get metricUnit => _display.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      );
}
