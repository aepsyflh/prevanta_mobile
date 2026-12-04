# Planning & Spesifikasi Teknis: Redesain Titik & Tampilan Grafik Pertumbuhan Balita KMS Digital Mobile (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0` *(Status: **Diimplementasikan & Terverifikasi Otomatis**)*  
> Dokumen ini merupakan kelanjutan langsung dari redesain grafik KMS pada sisi website ([Planning Redesain Grafik Pertumbuhan KMS version 1.0.md](file:///d:/laragon/www/prevanta/docs/Planning%20Redesain%20Grafik%20Pertumbuhan%20KMS%20version%201.0.md)), disesuaikan penuh untuk aplikasi **Flutter Mobile (`prevanta_mobile`)** pada **ketiga jenis grafik (`TB/U`, `BB/U`, `BB/TB`)** dan **seluruh role (`kader`, `bidan`, `orang_tua`)**.

---

## 1. Latar Belakang & Audit Kode Grafik KMS Mobile Saat Ini

Pada versi Web, redesain grafik KMS sudah selesai diterapkan dengan pendekatan **titik solid navy (`#1B2A4A`) + halo putih tipis (`#FFFFFF`)**, **ukuran adaptif berbasis kepadatan (*density-aware sizing*)**, **highlight titik pengukuran terbaru**, **tooltip melayang instan**, serta **sinkronisasi warna legenda**. Backend [BalitaGrowthChartBuilder.php](file:///d:/laragon/www/prevanta/app/Support/BalitaGrowthChartBuilder.php#L519-L621) juga sudah menyertakan metadata `pointDensity`, `pointRadius`, `latestPointRadius`, `hitRadius`, dan flag `isLatest` per titik secara *backward-compatible*.

Hasil audit menyeluruh pada repositori `prevanta_mobile` dan endpoint API terkait menunjukkan bahwa aplikasi mobile saat ini mengalami masalah tumpang tindih titik yang **jauh lebih parah daripada web** — ditambah beberapa temuan arsitektural penting:

### 1.1. Analisis Matematis Koordinat Canvas Mobile Saat Ini

Komponen grafik utama mobile, `KaderGrowthChartCard` ([kader_growth_chart_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_growth_chart_card.dart#L124-L137) & [baris 303-325](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_growth_chart_card.dart#L303-L325)), menggambar grafik pada dua ukuran kanvas melalui `_WebGrowthChartPainter`:

1. **Mode Kartu Ringkas (*Compact Card*, `isFullscreen: false`)**:
   - Tinggi kanvas: `260 dp` (`plot.height ≈ 186 dp`).
   - Lebar efektif area plot (`_chartRect`: `left = 44`, `right = size.width - 20`) pada layar HP standar `360–412 dp` (dikurangi padding halaman `32 dp`, padding kartu `32 dp`, dan padding kontainer `12 dp`): **`plot.width ≈ 220 – 272 dp`** (rata-rata **`~240 dp`**, yaitu sekitar **0,30× lebar plot SVG web** yang berukuran `792` unit).
2. **Mode Layar Penuh (*Fullscreen Modal*, `isFullscreen: true`)**:
   - Kontainer di dalam `InteractiveViewer`: `width: 900 dp`, `height: 440 dp` (`minScale: 0.6`, `maxScale: 4.0`).
   - Lebar area plot (`left = 52`, `right = 900 - 24`): **`plot.width = 824 dp`** (hampir identik `1,04×` dengan lebar SVG web).

Saat ini, `_drawMeasurements()` ([kader_growth_chart_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_growth_chart_card.dart#L595-L625)) menggambar titik dengan ukuran **tetap (statis)** tanpa memedulikan kepadatan data maupun lebar layar:

- **Mode Compact**: lingkaran putih `radius = 4.8 dp` (**diameter visual `9,6 dp`**) + ring stroke maroon `#BE3455` (`radius = 3.4`, `strokeWidth = 2.2`), garis plot `strokeWidth = 2.6 dp`.
- **Mode Fullscreen**: lingkaran putih `radius = 5.8 dp` (**diameter visual `11,6 dp`**) + ring stroke maroon (`radius = 4.2`, `strokeWidth = 2.2`), garis plot `strokeWidth = 3.2 dp`.

Dampak geometrisnya terhadap data seeder balita usia **5 tahun (60 titik bulanan)**:

| Mode & Grafik | Lebar Plot (`plot.width`) | Jarak Pusat-ke-Pusat Antar Titik | Diameter Titik Saat Ini | Celah Bersih | Kondisi Visual Saat Ini |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Compact — TB/U & BB/U** (60 bln) | `~240 dp` | **`~4,0 dp`** | `9,6 dp` | **`-5,6 dp`** *(tumpuk 2,4×)* | Seluruh 60 cincin bertumpuk menjadi pita tebal yang menutupi kurva WHO |
| **Compact — BB/TB** (usia 3–5 thn) | `~240 dp` | **`~1,8 – 2,1 dp`** | `9,6 dp` | **`-7,6 dp`** *(gumpal 5×)* | Titik menyatu rapat tak terbaca sama sekali |
| **Fullscreen — TB/U & BB/U** (60 bln) | `824 dp` | **`~13,7 dp`** | `11,6 dp` | `+2,1 dp` *(sempit)* | Terlihat tebal, berat, dan mendominasi garis median WHO |
| **Fullscreen — BB/TB** (usia 3–5 thn) | `824 dp` | **`~5,8 – 6,1 dp`** | `11,6 dp` | **`-5,6 dp`** *(tumpuk 2×)* | Seluruh titik di segmen tinggi 95–115 cm saling menabrak |

### 1.2. Temuan Audit Kritis Lainnya pada Mobile

1. **Model `GrowthChartModel` Belum Membaca Metadata Baru Backend**:
   - [growth_chart_model.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/models/growth_chart_model.dart) belum mem-parsing field `pointDensity`, `pointRadius`, `latestPointRadius`, `hitRadius` pada `GrowthChartModel` maupun field `isLatest` pada `GrowthChartCoordinate`.
2. **Warna & Bentuk Titik Belum Selaras dengan Web**:
   - Mobile masih memakai ring putih-maroon `#BE3455` (termasuk di `_SimpleKmsLegends`), sementara Web sudah memakai **solid navy `#1B2A4A` + halo putih tipis `#FFFFFF`** dan warna aktif maroon `#8F2845`.
3. **Belum Ada Interaksi Tap-to-Inspect & Callout Statis Menutupi Grafik**:
   - `KaderGrowthChartCard` saat ini adalah `StatelessWidget` tanpa interaksi sentuh pada titik.
   - `_drawCalloutBubble()` ([kader_growth_chart_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_growth_chart_card.dart#L628-L694)) hanya menggambar balon maroon statis pada titik terakhir (`maxWidth: 200`, `maxLines: 1`) sehingga teks tooltip panjang dari backend terpotong dengan elipsis dan sering menutupi kurva/titik tetangga.
4. **Celah Sinkronisasi Role Orang Tua (Sangat Penting)**:
   - Di [kms_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/kms_screen.dart#L180-L196), role **Orang Tua** sudah menggunakan `KaderGrowthChartCard` apabila `data.growthCharts.isNotEmpty`.
   - Namun, endpoint backend `GET /api/ortu/monitoring` ([Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L395-L418)) saat ini **belum mengirimkan key `growth_charts`** (hanya `charts` lama + `pengukuran_terakhir` saja). Akibatnya, [kms_model.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/models/kms_model.dart#L255-L262) selalu jatuh ke `_buildFallbackGrowthCharts()` yang hanya mendukung rentang **0–24 bulan** dengan **1 titik** saja!
   - Selain itu, [kms_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/kms_screen.dart#L181-L187) belum meneruskan `childName`, `statusTerkini`, dan `zScoreTerkini` ke `KaderGrowthChartCard`, sehingga status pill di atas grafik Orang Tua selalu jatuh ke default *"Tumbuh Normal di Jalur Hijau"* meskipun status anak adalah Pendek/Stunting.
   - Widget fallback lama `KmsGrowthChartCard` ([kms_growth_chart.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/widgets/kms_growth_chart.dart#L403-L466)) juga masih menggambar titik besar statis (`r = 4.8 / 3.8 dp`) dan merender seluruh label sumbu X tanpa jarak minimum (saling bertumpuk jika data > 8 bulan).

---

## 2. Arsitektur & Cakupan Role Mobile (Seluruh 3 Role × 3 Grafik)

Audit navigasi dan layanan memastikan seluruh role mobile terpetakan sebagai berikut:

```mermaid
flowchart TD
    subgraph Roles["Akses Halaman KMS per Role (Flutter Mobile)"]
        RK["Role Kader\nKaderProfilBalitaPage"]
        RB["Role Bidan\nKaderProfilBalitaPage"]
        RO["Role Orang Tua\nKmsScreen"]
    end

    subgraph API["Endpoint Backend Laravel"]
        AK["GET /api/kader/balita/{id}/kms\nApi\\BalitaController::kms"]
        AB["GET /api/bidan/balita/{id}/kms\nApi\\BalitaController::kms"]
        AO["GET /api/ortu/monitoring?balita_id={id}\nApi\\AnakkuController::monitoring"]
    end

    BUILDER["BalitaGrowthChartBuilder::build()\nOutput: tb-u, bb-u, bb-tb + pointMetrics + isLatest"]
    MODEL["GrowthChartModel & GrowthChartCoordinate\n(lib/shared/models/growth_chart_model.dart)"]

    CARD["KaderGrowthChartCard (Widget Grafik Utama Bersama)\nCompact View + Fullscreen InteractiveViewer\n(lib/features/kader/widgets/kader_growth_chart_card.dart)"]
    FALLBACK["KmsGrowthChartCard (Widget Fallback Legacy)\n(lib/shared/widgets/kms_growth_chart.dart)"]

    RK --> AK
    RB --> AB
    RO --> AO
    AK --> BUILDER
    AB --> BUILDER
    AO -. "Rekomendasi: tambah key growth_charts" .-> BUILDER
    BUILDER --> MODEL
    MODEL --> CARD
    RO -. "Jika growthCharts kosong" .-> FALLBACK
```

> [!NOTE]
> **Keuntungan Arsitektur Terpusat:**  
> Ketiga role (**Kader**, **Bidan**, dan **Orang Tua**) pada akhirnya merender **`KaderGrowthChartCard`** dengan model **`GrowthChartModel`** untuk ketiga grafik (**`TB/U`**, **`BB/U`**, **`BB/TB`**). Memperbarui `GrowthChartModel` + `KaderGrowthChartCard` (ditambah `KmsGrowthChartCard` sebagai jaring pengaman dan `growth_charts` di API Orang Tua) secara otomatis menyeragamkan tampilan seluruh 9 kombinasi (3 role × 3 grafik) di mobile!

---

## 3. Spesifikasi Desain Baru Grafik KMS Mobile

### 3.1. Ukuran Titik & Garis Adaptif Berbasis Ruang Layar (*Screen-Space Density-Aware Sizing*)

Berbeda dengan Web yang memiliki `viewBox` konstan `792` unit, Mobile memiliki dua rentang lebar plot yang sangat berbeda (**`~240 dp` di Compact Card** vs **`824 dp` di Fullscreen**). Oleh karena itu, painter mobile akan menghitung **jarak Euclidean minimum aktual dalam piksel logis (`dp`)** antar titik terproyeksi pada `plot`:

$$d_{\min,\text{px}} = \min_{i=1..n-1} \sqrt{(x_{i,\text{px}} - x_{i-1,\text{px}})^2 + (y_{i,\text{px}} - y_{i-1,\text{px}})^2}$$

Berdasarkan $d_{\min,\text{px}}$, painter memilih 4 profil kepadatan otomatis:

| Mode Kepadatan Layar | Kondisi $d_{\min,\text{px}}$ | Contoh Skenario Nyata | Radius Titik (`r`) | Tebal Halo Putih | Diameter Total | Tebal Garis Plot | Radius Titik Terbaru (`rLatest`) | Radius Titik Aktif (Tap) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`sparse`** | `≥ 18 dp` *(atau `≤ 1` titik)* | Balita 1–9 bln (Compact & Fullscreen), balita 2 thn (Fullscreen) | `3.0 dp` | `1.3 dp` | `7,3 dp` | `2.0 dp` | `4.2 dp` | `5.0 dp` |
| **`medium`** | `10` s/d `< 18 dp` | Balita 2 thn (Compact TB/U), **balita 5 thn (Fullscreen TB/U & BB/U, `13,7 dp`)** | `2.2 dp` | `1.0 dp` | `5,4 dp` | `1.75 dp` | `3.5 dp` | `4.5 dp` |
| **`dense`** | `5` s/d `< 10 dp` | Balita 2–3 thn (Compact), **balita 5 thn (Fullscreen BB/TB, `~6,0 dp`)** | `1.6 dp` | `0.8 dp` | `4,0 dp` | `1.4 dp` | `2.7 dp` | `3.8 dp` |
| **`ultraDense`** *(khusus Mobile Compact)* | `< 5 dp` | **Balita 3–5 thn di Compact Card** (`TB/U` & `BB/U` `~4,0 dp`; `BB/TB` `~1,8 dp`) | `1.2 dp` | `0.6 dp` | `3,0 dp` | `1.4 dp` | `2.6 dp` | `3.6 dp` |

#### Penanganan Khusus Mode `ultraDense` (`d_min < 5 dp`) di Kartu Compact

Pada kartu compact selebar `~240 dp` untuk grafik **`BB/TB` balita 5 tahun** (60 titik dengan jarak `~1,8 dp`), terdapat dua pendekatan penataan marker yang dapat dipilih:

- **Opsi 1 (Direkomendasikan) — Garis Presisi Penuh + *Visual Marker Thinning* Adaptif di Mode `ultraDense` (Jarak Visual Minimal `4,5 dp`)**:
  - Garis pertumbuhan tetap melewati **seluruh 60 koordinat aktual secara akurat**.
  - Pada mode `ultraDense` di Compact Card, bulatan titik hanya digambar apabila jarak layar dari titik terakhir yang digambar mencapai `≥ 4,5 dp`, dengan **titik pertama, titik yang sedang di-tap (aktif), dan titik terbaru (`isLatest`) SELALU digambar utuh**.
  - **Seluruh 60 titik tetap dapat disentuh (tap-to-inspect)** karena hit-testing mencari titik terdekat dari seluruh array `chart.points`.
  - Begitu user menekan tombol **Perbesar (Fullscreen)** (`width: 900 dp`), mode otomatis naik ke `medium`/`dense` sehingga **seluruh 60 titik tampil individual tanpa thinning dan tanpa saling menabrak** (identik dengan Web).
- **Opsi 2 — Micro-Dot di Seluruh 60 Titik Tanpa Thinning**:
  - Seluruh 60 titik tetap digambar pada Compact Card dengan radius mikro `1.1 dp` (halo `0.5 dp`). Pada `TB/U` & `BB/U` (jarak `4,0 dp`) masih ada celah `~1,3 dp`, namun pada segmen paling rapat `BB/TB` (`1,8 dp`) titik tetap akan bersentuhan halus dan baru terpisah penuh di mode Fullscreen.

### 3.2. Gaya Visual Titik & Penanda Titik Terbaru (100% Selaras Web)

Menyelaraskan palet warna dan anatomi titik dengan keputusan final Web ([profil-balita.css](file:///d:/laragon/www/prevanta/resources/css/kader/profil-balita.css#L741-L833)):

1. **Garis Plot Pengukuran Anak**: Solid **Navy `#1B2A4A`**, `StrokeCap.round`, `StrokeJoin.round`, tebal adaptif `1.4 – 2.0 dp` (lebih ramping dari kurva median WHO `2.2 – 2.6 dp` agar zona & garis baku WHO tetap dominan terbaca).
2. **Titik Plot Biasa — Solid Navy + Halo Putih Tipis**:
   - Lapisan bawah: lingkaran halo `#FFFFFF` dengan radius `r + haloWidth`.
   - Lapisan atas: lingkaran solid `#1B2A4A` dengan radius `r`.
3. **Penanda Titik Pengukuran Terbaru (`isLatest == true`)**:
   - Digambar terakhir (*z-order* paling atas) agar tidak tertimpa titik lain.
   - Cincin halo luar lembut: fill `Color(0x291B2A4A)` (16% opacity) + stroke `Color(0x591B2A4A)` (35% opacity, `0.9 dp`) pada radius `rLatest + 2.4 dp`.
   - Halo putih tipis `1.2 – 1.5 dp` + inti solid `#0F294A` ber-radius `rLatest`.
   - Jika backend tidak mengirim `isLatest`, fallback otomatis menandai `points.last` sebagai titik terbaru.
4. **Penanda Titik Aktif (Saat Di-Tap User)**:
   - Inti berubah menjadi **Maroon Aksentuasi `#8F2845`** dengan halo putih `1.5 dp` dan cincin sorotan lembut `Color(0x2E8F2845)` + stroke `Color(0x738F2845)` agar titik yang sedang diinspeksi langsung terlihat jelas.

### 3.3. Interaksi Mobile-Native: Tap-to-Inspect & Tooltip Melayang Instan

Karena perangkat mobile tidak memiliki kursor *hover* mouse, interaksi tooltip Web diadaptasi menjadi interaksi sentuh yang presisi dan bebas menutupi grafik:

1. **Hit-Testing Ramah Jari (*Nearest-Point Tap*)**:
   - Menambahkan `GestureDetector(onTapUp: ...)` pada kanvas grafik baik di **Compact Card** maupun di dalam **Fullscreen Modal (`InteractiveViewer`)**.
   - Saat user mengetuk area plot, sistem mencari titik di `chart.points` dengan jarak layar terdekat ke posisi tap dalam radius toleransi **`24 dp`** (memenuhi kenyamanan target sentuh jari meski titik visual berukuran `1.6 – 3.0 dp`).
   - Mengetuk titik yang sama lagi atau mengetuk area kosong di luar radius toleransi akan menutup tooltip (`selectedIndex = null`).
   - Saat berpindah tab grafik (`TB/U` ↔ `BB/U` ↔ `BB/TB`), state `selectedIndex` otomatis direset agar tidak membawa indeks dari tab lain.
2. **Tooltip Melayang Instan (Pengganti Static Callout Bubble)**:
   - **Menghapus `_drawCalloutBubble()` statis di dalam canvas** yang sebelumnya menutupi titik tetangga dan memotong teks panjang.
   - Menggantinya dengan **Floating Tooltip Card** (widget Flutter di dalam `Stack` atau banner inspeksi ringkas tepat di atas/dalam area grafik dengan posisi adaptif kiri/kanan/atas agar tidak pernah terpotong):
     - Latar: **Dark Navy `Color(0xF5142038)`**, border tipis `Colors.white.withValues(alpha: 0.14)`, `borderRadius: 10`, bayangan lembut.
     - Badge pill **`Terbaru`** (warna `#B43A5A`, teks putih `9.5 sp` bold) tampil otomatis jika titik yang di-tap adalah `isLatest`.
     - Teks isi lengkap (`point.tooltip`, mis. `"04 Des 2026 • Usia 60 bln • TB 109,2 cm • Z-Score -0,18 SD (Normal)"`) hingga `maxLines: 3` sehingga tidak terpotong.
     - Dilengkapi tombol ikon tutup kecil (`×`) di sudut kanan untuk UX yang jelas.
   - Di bawah kanvas (tepat di atas legenda), ditambahkan petunjuk mikro 1 baris (opsional/halus): *"Ketuk titik pada grafik untuk melihat detail pengukuran"* (dan di Fullscreen: *"Cubit untuk zoom, geser, atau ketuk titik untuk detail"*).

### 3.4. Sinkronisasi Legenda, Axis Label, & Fallback `KmsGrowthChartCard`

1. **Sinkronisasi Legenda (`_SimpleKmsLegends`)**:
   - Mengubah warna item legenda *Titik Pengukuran* dari maroon `#BE3455` menjadi **Navy `#1B2A4A`** dengan ikon mini garis-dan-titik navy ber-halo putih agar 100% cocok dengan plot aktual.
2. **Proteksi Tumpuk Label Sumbu X di Compact Card**:
   - Pada `_drawAxisLabels()`, tambahkan proteksi jarak minimum antar label `xTicks` (mis. minimal `24 dp` antar pusat label) agar label `BB/TB` atau `0–60 bln` di layar sempit `360 dp` tidak saling menabrak.
3. **Pembaruan Widget Fallback `KmsGrowthChartCard`** ([kms_growth_chart.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/widgets/kms_growth_chart.dart)):
   - Menerapkan gaya titik solid navy `#1B2A4A` + halo putih + *density-aware sizing* + highlight titik terbaru + thinning label sumbu X pada `_KmsWhoChartPainter` agar bila suatu saat mode fallback aktif (misal respons server lama), grafiknya tetap bersih dan tidak tumpang tindih.

### 3.5. Sinkronisasi Role Orang Tua (API & `KmsScreen`)

Agar role **Orang Tua** menampilkan grafik 0–60 bulan yang 100% identik dengan **Kader**, **Bidan**, dan **Web**:

1. **Di `prevanta_mobile` ([kms_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/kms_screen.dart#L180-L187))**:
   - Meneruskan parameter lengkap ke `KaderGrowthChartCard`:
     - `childName: data.nama`
     - `statusTerkini: data.pengukuranTerakhir?.statusPertumbuhan`
     - `zScoreTerkini: data.pengukuranTerakhir?.zScore`
2. **Di Backend `prevanta` ([Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L213-L419)) — *Aditif & Backward-Compatible***:
   - Menginjeksi `BalitaGrowthChartBuilder` pada method `monitoring()` dan menambahkan key `'growth_charts' => $growthCharts` ke payload `data` (tetap mempertahankan `'charts'` lama sepenuhnya).
   - Dengan satu penambahan aditif ini, `KmsPageModel.fromJson()` di mobile Orang Tua akan otomatis memakai grafik WHO lengkap 0–60 bulan dari server (persis seperti Kader & Bidan) tanpa jatuh ke fallback 0–24 bulan yang hanya punya 1 titik!

---

## 4. Rencana Perubahan File Rinci

### 4.1. Repositori Mobile (`d:\laragon\www\prevanta_mobile`)

| No | File | Jenis Perubahan | Detail Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [lib/shared/models/growth_chart_model.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/models/growth_chart_model.dart) | Modifikasi | Tambah field aditif pada `GrowthChartModel` (`pointDensity`, `pointRadius`, `latestPointRadius`, `hitRadius`) dan `isLatest` pada `GrowthChartCoordinate` dengan default/fallback aman untuk JSON lama. |
| 2 | [lib/features/kader/widgets/kader_growth_chart_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_growth_chart_card.dart) | Modifikasi | Ekstrak perhitungan *screen-space density metrics* (`KmsPointVisualMetrics` / helper yang dapat diuji lewat unit test), ubah titik menjadi solid navy `#1B2A4A` + halo putih + highlight titik terbaru `#0F294A` + halo lembut, terapkan mode `ultraDense` pada Compact Card, tambahkan interaksi tap-to-inspect + floating tooltip Dark Navy di Compact & Fullscreen modal, hapus static callout bubble penutup grafik, selaraskan warna legenda `_SimpleKmsLegends` ke navy `#1B2A4A`, dan tambah proteksi jarak label `xTicks`. |
| 3 | [lib/features/orang_tua/screens/kms_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/kms_screen.dart) | Modifikasi | Teruskan `childName`, `statusTerkini`, dan `zScoreTerkini` ke `KaderGrowthChartCard` agar status pill akurat sesuai kondisi balita. |
| 4 | [lib/shared/widgets/kms_growth_chart.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/widgets/kms_growth_chart.dart) | Modifikasi | Selaraskan widget fallback legacy (`_KmsWhoChartPainter`) dengan titik solid navy adaptif, highlight titik terbaru, warna legenda navy `#1B2A4A`, dan *step thinning* label sumbu X bila jumlah titik padat. |
| 5 | `test/shared/widgets/kms_growth_chart_redesign_test.dart` | Baru | Unit & widget test mencakup: parsing metadata baru `GrowthChartModel`/`isLatest`, komputasi kepadatan `sparse`/`medium`/`dense`/`ultraDense` untuk 9, 24, dan 60 titik (TB/U, BB/U, BB/TB) pada Compact & Fullscreen, interaksi tap-to-inspect + tampil/tutup tooltip + reset saat ganti tab, pembukaan Fullscreen modal, serta verifikasi widget fallback `KmsGrowthChartCard`. |

### 4.2. Repositori Backend (`d:\laragon\www\prevanta`) — *Rekomendasi Sinkronisasi Role Orang Tua*

| No | File | Jenis Perubahan | Detail Perubahan |
| :--- | :--- | :--- | :--- |
| 6 | [app/Http/Controllers/Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) | Modifikasi *(opsional sesuai konfirmasi)* | Tambahkan key aditif `'growth_charts'` menggunakan `BalitaGrowthChartBuilder::build()` pada response `GET /api/ortu/monitoring` agar role Orang Tua di mobile menampilkan 3 grafik WHO 0–60 bulan penuh (identik dengan Kader, Bidan, dan Web) sambil tetap mempertahankan `'charts'` lama. |
| 7 | `tests/Feature/Api/AnakkuMonitoringGrowthChartsTest.php` *(atau file test API eksisting)* | Modifikasi / Baru | Verifikasi response `GET /api/ortu/monitoring` memuat `data.growth_charts` (`tb-u`, `bb-u`, `bb-tb`) lengkap dengan `pointDensity`, `pointRadius`, `latestPointRadius`, dan `isLatest` untuk balita 5 tahun (60 titik). |

---

## 5. Rencana Verifikasi & Pengujian

### 5.1. Pengujian Otomatis (Flutter & Backend)

1. **Analisis Statis Flutter (`dart` / `flutter analyze`)**:
   ```powershell
   flutter analyze
   ```
2. **Unit & Widget Test Baru Grafik KMS**:
   ```powershell
   flutter test test/shared/widgets/kms_growth_chart_redesign_test.dart
   ```
3. **Regresi Seluruh Test Suite Mobile**:
   ```powershell
   flutter test
   ```
4. **Jika backend `AnakkuController` ikut disinkronkan**:
   ```powershell
   # dijalankan di d:\laragon\www\prevanta
   vendor/bin/pint --dirty --format agent
   php artisan test --compact
   ```

### 5.2. Verifikasi Visual Manual di Emulator / Perangkat Android

Memeriksa tampilan aktual pada **mode Compact Card** maupun **mode Perbesar (Fullscreen + pinch-to-zoom)** untuk ketiga variasi kepadatan usia balita (menggunakan data seeder yang sudah lengkap):

| Sampel Balita (Data Seeder) | Jumlah Titik | Target Mode Kepadatan (Compact → Fullscreen) | Yang Diverifikasi |
| :--- | :--- | :--- | :--- |
| **Muhammad Rayyan Al Fatih** (5 thn) | 60 titik | Compact: `ultraDense` → Fullscreen: `medium` (`TB/U`, `BB/U`) & `dense` (`BB/TB`) | Tidak ada penggumpalan titik di Compact maupun Fullscreen; kurva WHO & garis navy bersih; titik bulan ke-60 menonjol; tap titik memunculkan tooltip akurat tanpa terpotong |
| **Aisyah Humaira** (2 thn) | 24 titik | Compact: `medium`/`dense` → Fullscreen: `sparse`/`medium` | Proporsi titik nyaman dibaca, tidak kekecilan maupun kebesaran |
| **Nadia Safira** (9 bln) | 9 titik | Compact: `sparse`/`medium` → Fullscreen: `sparse` | Titik tegas, rapi, mudah di-tap |

Checklist role & grafik yang diuji di mobile:
- [ ] **Kader** — Tab `Tinggi (TB)`, `Berat (BB)`, `Gizi (BB/TB)` + Fullscreen
- [ ] **Bidan** — Tab `Tinggi (TB)`, `Berat (BB)`, `Gizi (BB/TB)` + Fullscreen
- [ ] **Orang Tua** — Tab `Tinggi (TB)`, `Berat (BB)`, `Gizi (BB/TB)` + Fullscreen

---

## 6. Keputusan Terkunci (Disetujui & Diimplementasikan)

1. **Strategi Mode `ultraDense` pada Kartu Compact (`~240 dp`)**: **Opsi 1 (Diterapkan)** — Garis pertumbuhan presisi melewati seluruh 60 titik + *visual marker thinning* berjarak minimal `4,5 dp` di Kartu Compact (titik pertama, titik aktif, dan titik terbaru selalu ditampilkan utuh; seluruh 60 titik tetap dapat disentuh; dan pada mode **Perbesar/Fullscreen** seluruh 60 titik tampil individual tanpa thinning).
2. **Penanda Titik Terbaru & Tooltip Melayang Instan**: **Diterapkan** — Callout maroon statis di dalam kanvas diganti dengan **highlight titik terbaru (navy `#0F294A` + cincin halo lembut)** serta **floating tooltip Dark Navy (`#142038`) saat titik di-tap** (baik di Compact Card maupun di Fullscreen Modal), selaras penuh dengan desain Web.
3. **Sinkronisasi API Role Orang Tua (`GET /api/ortu/monitoring`)**: **Ya (Diterapkan)** — Key aditif `growth_charts` dari `BalitaGrowthChartBuilder::build()` ditambahkan di [Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) sambil mempertahankan payload `charts` lama secara *backward-compatible*, sehingga grafik KMS role Orang Tua di mobile seragam 0–60 bulan dengan Kader, Bidan, dan Web.
