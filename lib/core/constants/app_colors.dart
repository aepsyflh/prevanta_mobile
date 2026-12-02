import 'package:flutter/material.dart';

class AppColors {
  // ==========================================
  // 1. BRAND & PRIMARY COLORS (Wine / Raspberry / Pink)
  // ==========================================
  
  static const Color judulhalaman = Color(0xFF0F172A);     // Deep Slate Charcoal (Judul utama berwibawa & tajam)
  static const Color primaryDark = Color(0xFFB02A5A);     // Maroon/Wine tua (Brand utama Kader/Bidan)
  static const Color primaryDarkDeep = Color(0xFFBE3455); // Varian lebih gelap
  static const Color primary = Color(0xFFE2536F);         // Raspberry Pink (Tombol utama, CTA, Orangtua)
  static const Color primaryStrong = Color(0xFFD63A5C);   // Raspberry Pink pekat / Hover
  static const Color primaryLight = Color(0xFFFCEEF2);    // Background tint pink sangat muda
  static const Color primaryTint = Color(0xFFFBE1E7);     // Background badge / pill pink
  static const Color wine = Color(0xFFC85A7A);            // Soft Wine accent
  
  // ==========================================
  // FRESH PINK PALETTE (Segar, Bersahabat & Relevan Posyandu)
  // ==========================================
  static const Color freshPinkStart = Color(0xFFC7365F); // Vibrant Rose (Awal gradasi pink segar)
  static const Color freshPinkMid = Color(0xFFE2536F);   // Raspberry Pink Segar (Primary utama)
  static const Color freshPinkEnd = Color(0xFFF27B93);   // Fresh Blossom Pink (Pendaran glow cerah)

  // Gradient Fresh Pink Siap Pakai
  static const LinearGradient freshPinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.45, 1.0],
    colors: [
      freshPinkStart,
      freshPinkMid,
      freshPinkEnd,
    ],
  );

  // Card Sapaan Hero Dashboard (Gradasi Berdimensi & Aksesoris)
  static const Color heroGradientStart = Color(0xFF6E142F); // Deep Luxury Maroon (Warna awal gradasi & soft drop shadow)
  static const Color heroGradientMid = Color(0xFF9E234F);   // Rich Brand Wine (Warna transisi tengah gradasi)
  static const Color heroGradientEnd = Color(0xFFD63A5C);   // Vibrant Raspberry Glow (Warna akhir gradasi berdimensi)
  static const Color heroGold = Color(0xFFFFD700);          // Aksen emas untuk icon bintang / badge hero card

  // ==========================================
  // ROSE BERRY POSYANDU GRADIENT (Auth & Hero Elegan)
  // ==========================================
  static const Color roseBerryBright = Color(0xFFD8436B);   // Rose Berry Cerah (Awal gradasi)
  static const Color velvetRose = Color(0xFF962444);        // Velvet Rose (Akhir gradasi lembut)

  static const LinearGradient authHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      roseBerryBright,
      primaryDarkDeep, // 0xFFBE3455
      velvetRose,
    ],
  );

  // ==========================================
  // 2. BACKGROUND & SURFACES (Krem Hangat & Netral)
  // ==========================================
  static const Color background = Color(0xFFFBF9F6);      // Background halaman (Warm cream / Off-white)
  static const Color pageBgAlt = Color(0xFFFDF6F2);       // Background halaman alternatif orangtua
  static const Color warmBlushBg = Color(0xFFFBF8F9);     // Background canvas Auth (Soft Warm Blush)
  static const Color softRoseTint = Color(0xFFFFF1F2);    // Badge usia, highlight kalender hari ini
  static const Color softRoseBorder = Color(0xFFFECDD3);  // Border badge/card soft rose
  static const Color inputFill = Color(0xFFF8FAFC);       // Latar dalam input field & surface netral
  static const Color card = Color(0xFFFFFFFF);            // Permukaan kartu / dialog / input

  // ==========================================
  // 3. TEXT & TYPOGRAPHY (Ink tones)
  // ==========================================
  static const Color textDark = Color(0xFF0F172A);        // Heading / Teks utama (Deep Slate Ink tajam)
  static const Color textDarkAlt = Color(0xFF23262B);     // Varian teks utama
  static const Color slate700 = Color(0xFF334155);        // Label form & teks sekunder gelap
  static const Color slate600 = Color(0xFF475569);        // Status "Mendatang", tautan sekunder
  static const Color slate500 = Color(0xFF64748B);        // Ikon input, subjudul form
  static const Color slate400 = Color(0xFF94A3B8);        // Hint text, trust badge, status selesai
  static const Color textBody = Color(0xFF6B6259);        // Teks isi / paragraf / label sekunder
  static const Color textMuted = Color(0xFF9C9289);       // Teks placeholder / nonaktif / faint

  // ==========================================
  // 4. BORDER & DIVIDER
  // ==========================================
  static const Color border = Color(0xFFECE3D8);          // Border kartu / divider
  static const Color borderSoft = Color(0xFFEEF0F2);      // Border abu halus
  static const Color slate200 = Color(0xFFE2E8F0);        // Border input & card bersih
  static const Color slate100 = Color(0xFFF1F5F9);        // Background badge netral
  static const Color errorRose = Color(0xFFE11D48);       // Border error input form

  // ==========================================
  // 5. STATUS / INDIKATOR GIZI & KESEHATAN
  // ==========================================
  // Normal / Sukses (Hijau)
  static const Color green = Color(0xFF2FA36B);           // Hijau status Normal
  static const Color greenDark = Color(0xFF227A49);       // Teks badge hijau
  static const Color greenTint = Color(0xFFE8F6EE);       // Bg badge / card status hijau
  static const Color greenBorder = Color(0xFFCDE9D6);

  // Waspada / Warning (Kuning / Amber / Gizi Kurang)
  static const Color amber = Color(0xFFC9820A);           // Oranye / Amber
  static const Color yellow = Color(0xFFF4B740);          // Kuning terang
  static const Color amberTint = Color(0xFFFBF1DE);       // Bg badge waspada
  static const Color amberBorder = Color(0xFFF0DCAE);

  // Bahaya / Stunting / Risiko (Merah)
  static const Color red = Color(0xFFE15D6F);             // Merah / Coral alert
  static const Color redTint = Color(0xFFFDECEF);         // Bg badge bahaya
  static const Color redBorder = Color(0xFFF7CBD4);

  // Info / Posyandu (Biru)
  static const Color blue = Color(0xFF3B82C4);            // Biru status
  static const Color blueTint = Color(0xFFE7F1FA);        // Bg badge info biru
  static const Color blueBorder = Color(0xFFC6DEF2);

  // ==========================================
  // 6. GRADIENT HERO BANNER (Khas Prevanta)
  // ==========================================
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFDF1F3),
      Color(0xFFF7CDD6),
    ],
  );

  // ==========================================
  // 7. GLASSMORPHISM & LOGO GLOW (Luminous Core)
  // ==========================================
  static const Color glassSurface = Color(0x38FFFFFF);      // Frosted white glass ~22%
  static const Color glassBorder = Color(0x7AFFFFFF);       // Crisp glass border ~48%
  static const Color logoLuminousCore = Color(0xEEFFFFFF);  // Bright white backlight ~93%
  static const Color logoLuminousHalo = Color(0x33FFFFFF);  // Outer soft halo glow ~20%
}
