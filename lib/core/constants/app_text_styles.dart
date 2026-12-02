import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Konfigurasi tipografi profesional Prevanta (Opsi 1: Clinical Standard & Warmth)
/// - [Plus Jakarta Sans]: Display, Judul Halaman, Angka Metrik Medis & Tombol (Modern, Tegas, Berwibawa)
/// - [Inter]: Body text, Formulir, Label, NIK & Caption (Standar emas keterbacaan UI digital global)
class AppTextStyles {
  // ==========================================
  // HEADINGS (Judul Halaman, Hero Banner, Section)
  // ==========================================

  /// H1 / Display (Judul Banner Anakku / Hero, ex: "Halo, Bunda!")
  static TextStyle get h1 => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.judulhalaman,
        height: 1.25,
        letterSpacing: -0.6,
      );

  /// Judul Halaman Standar (Identik dengan Jadwal & Monitoring: 19pt, w700, -0.3)
  static TextStyle get pageTitle => GoogleFonts.plusJakartaSans(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.judulhalaman,
        height: 1.2,
        letterSpacing: -0.3,
      );

  /// Subjudul Halaman Standar di bawah pageTitle (Inter, 12pt, slate500)
  static TextStyle get pageSubtitle => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.slate500,
      );

  /// Section Header (Subjudul daftar seperti "Daftar Balita", "Daftar Agenda")
  static TextStyle get sectionHeader => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.2,
      );

  /// Hero Title (Judul putih di atas Hero Gradient Auth)
  static TextStyle get heroTitle => GoogleFonts.plusJakartaSans(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: -0.4,
      );

  /// Hero Subtitle (Subjudul putih transparan di atas Hero Gradient Auth)
  static TextStyle get heroSubtitle => GoogleFonts.inter(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: Colors.white.withValues(alpha: 0.88),
        height: 1.4,
      );

  /// H2 / Section Title (Judul bagian, ex: "Status Pertumbuhan", "Jadwal Posyandu")
  static TextStyle get h2 => GoogleFonts.plusJakartaSans(
        fontSize: 18.5,
        fontWeight: FontWeight.w800,
        color: AppColors.judulhalaman,
        height: 1.3,
        letterSpacing: -0.4,
      );

  /// H3 / Sub-section / Card Title (Judul dalam kartu/dialog)
  static TextStyle get h3 => GoogleFonts.plusJakartaSans(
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
  static TextStyle get bodyRegular => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body Medium (Teks paragraf berbobot sedang)
  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.5,
      );

  /// Body SemiBold (Teks penting di paragraf / data label)
  static TextStyle get bodySemiBold => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.5,
      );

  // ==========================================
  // SMALL / CAPTION / SUBTITLE
  // ==========================================

  /// Caption / Small Regular (Keterangan waktu, info sekunder)
  static TextStyle get captionRegular => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.4,
      );

  /// Caption Medium (Keterangan dengan bobot sedang)
  static TextStyle get captionMedium => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
        height: 1.4,
      );

  /// Caption SemiBold (Label form kecil, timestamp penting)
  static TextStyle get captionSemiBold => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textBody,
        height: 1.4,
      );

  // ==========================================
  // BUTTONS & BADGES / PILLS
  // ==========================================

  /// Label Tombol Utama (CTA Button)
  static TextStyle get button => GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.1,
      );

  /// Badge / Pill Status (ex: "Normal", "Gizi Kurang", "Aktif")
  static TextStyle get badge => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      );

  // ==========================================
  // METRICS / ANGKA STATISTIK (BB, TB, Umur)
  // ==========================================

  /// Angka Besar Pengukuran (ex: "11.2", "85")
  static TextStyle get metricValue => GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
      );

  /// Satuan Pengukuran (ex: "kg", "cm", "bulan")
  static TextStyle get metricUnit => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      );

  /// Angka Pengukuran Kompak di Card Monitoring (BB, TB, LK, LILA)
  static TextStyle get metricValueCompact => GoogleFonts.plusJakartaSans(
        fontSize: 15.5,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.3,
      );

  // ==========================================
  // FORM & INPUT FIELDS
  // ==========================================

  /// Judul Section di dalam Form Card (ex: "Identitas Diri Orang Tua")
  static TextStyle get formSectionTitle => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.1,
      );

  /// Label di atas Input Field
  static TextStyle get fieldLabel => GoogleFonts.inter(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.slate700,
      );

  /// Teks yang diketik di dalam Input Field
  static TextStyle get inputText => GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: AppColors.textDark,
      );

  /// Hint / Placeholder di dalam Input Field
  static TextStyle get inputHint => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.slate400,
      );
}
