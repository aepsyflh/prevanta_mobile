# 🗺️ Roadmap Step-by-Step Refactoring Prevanta Mobile (Full Completed)

Seluruh 6 tahapan refactoring clean code dan modularisasi telah selesai dikerjakan secara bertahap dan rapi.

---

```mermaid
graph TD
    S1[✅ Tahap 1: AppColors & AppTextStyles & ThemeData] --> S2[✅ Tahap 2: Shared AppTextField & AppBottomNavBar]
    S2 --> S3[✅ Tahap 3: Pemisahan Data Models]
    S3 --> S4[✅ Tahap 4: Refactor Halaman Jadwal Kader]
    S4 --> S5[✅ Tahap 5: Refactor Dashboard Kader & Tambah Balita]
    S5 --> S6[✅ Tahap 6: Screen Orang Tua Edukasi/Anakku & AppRoutes]
```

---

## 📌 TAHAP 1: Fondasi Warna & Tipografi (`core/constants`) [SELESAI ✅]
- [x] **1.1 [app_colors.dart](file:///c:/Users/revalino/prevanta_mobile/lib/core/constants/app_colors.dart)**: Palet brand terpadu (wine, raspberry, warm background, ink text, indikator status gizi).
- [x] **1.2 [app_text_styles.dart](file:///c:/Users/revalino/prevanta_mobile/lib/core/constants/app_text_styles.dart)**: Styling Plus Jakarta Sans (h1–h3, body, caption, button, metricValue).
- [x] **1.3 Integrasi ke [app.dart](file:///c:/Users/revalino/prevanta_mobile/lib/app/app.dart)**: ThemeData, InputDecorationTheme, dan ButtonTheme terhubung dengan AppColors.

---

## 📌 TAHAP 2: Shared Widgets Reusable (`core/widgets`) [SELESAI ✅]
- [x] **2.1 [app_text_field.dart](file:///c:/Users/revalino/prevanta_mobile/lib/core/widgets/app_text_field.dart)**: Input form modular dengan border halus, prefix/suffix, validator, dan indikator wajib (*).
- [x] **2.2 [app_bottom_nav_bar.dart](file:///c:/Users/revalino/prevanta_mobile/lib/core/widgets/app_bottom_nav_bar.dart)**: Navigasi terpadu berbasis role (`AppBottomNavBar.kader()` & `AppBottomNavBar.orangTua()`).

---

## 📌 TAHAP 3: Pemisahan Model Data (`models/`) [SELESAI ✅]
- [x] **3.1 Model Fitur Kader:**
  - [summary_metric_item.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/models/summary_metric_item.dart)
- [x] **3.2 Model Fitur Orang Tua:**
  - [article_model.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/orang_tua/models/article_model.dart)

---

## 📌 TAHAP 4: Refactor Halaman Jadwal Kader (`features/kader/screens/jadwal.dart`) [SELESAI ✅]
- [x] Ramping dari 1195 baris menjadi ~580 baris terstruktur.
- [x] Ekstraksi sub-widgets di `features/kader/widgets/`:
  - [jadwal_kader_info_card.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/jadwal_kader_info_card.dart)
  - [jadwal_info_banner.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/jadwal_info_banner.dart)
  - [jadwal_rekomendasi_chips.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/jadwal_rekomendasi_chips.dart)
  - [jadwal_simulasi_dialog.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/jadwal_simulasi_dialog.dart)
- [x] Menggunakan `AppTextField` dan `AppBottomNavBar.kader()`.

---

## 📌 TAHAP 5: Refactor Dashboard Kader & Tambah Balita [SELESAI ✅]
- [x] **5.1 Modularisasi [dashboard_kader.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/screens/dashboard_kader.dart)**:
  - Dari 1339 baris menjadi ~240 baris.
  - Sub-widgets dibuat di `features/kader/widgets/`:
    - [kader_header.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/kader_header.dart) (Logo, notifikasi, avatar, dan banner sambutan)
    - [summary_metric_card.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/summary_metric_card.dart) (Card ringkasan metrik)
    - [stunting_trend_chart.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/stunting_trend_chart.dart) (Grafik CustomPainter longitudinal prevalensi)
    - [age_group_status_card.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/widgets/age_group_status_card.dart) (Klasifikasi usia 0–23 bulan 1000 HPK & 24–59 bulan)
  - Menggunakan `AppBottomNavBar.kader()`.
- [x] **5.2 Sinkronisasi [create.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/kader/screens/create.dart)** dengan `AppColors` dan `AppTextStyles`.

---

## 📌 TAHAP 6: Screen Orang Tua, Screen Bidan, & Routing [SELESAI ✅]
- [x] **6.1 Refactor [edukasi.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/orang_tua/screens/edukasi.dart)**:
  - Menggunakan data model terpisah `ArticleModel`.
  - Menggunakan `AppBottomNavBar.orangTua()`.
- [x] **6.2 Implementasi [anakku.dart](file:///c:/Users/revalino/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart)**:
  - Layar utama orang tua untuk memantau status gizi anak, pengukuran BB/TB, dan jadwal posyandu terdekat.
- [x] **6.3 Penanganan File Kosong [dashboard.dart (bidan)](file:///c:/Users/revalino/prevanta_mobile/lib/features/bidan/screens/dashboard.dart)**:
  - Dibuatkan screen `BidanDashboardScreen` yang valid (tidak lagi 0 bytes).
- [x] **6.4 Pembaruan [app_routes.dart](file:///c:/Users/revalino/prevanta_mobile/lib/app/routes/app_routes.dart)**:
  - Mendaftarkan semua route: `/login`, `/kader/dashboard`, `/kader/tambah-balita`, `/kader/jadwal`, `/ortu/anakku`, `/ortu/edukasi`, `/bidan/dashboard`.
  - Menyelaraskan alias class (`LoginScreen`, `KaderDashboardScreen`).
