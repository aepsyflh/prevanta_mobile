# Planning & Spesifikasi Teknis: Optimasi Performa & Paginasi Mobile (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0` *(Final Terkunci — Seluruh 5 Keputusan Dikonfirmasi User)*  
> **Cakupan Proyek:** Backend API Laravel (`d:\laragon\www\prevanta`) & Aplikasi Flutter Mobile (`d:\laragon\www\prevanta_mobile`)  
> Dokumen ini merupakan spesifikasi teknis resmi yang telah dikunci sebelum eksekusi perubahan kode. Belum ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

---

## 1. Latar Belakang & Audit Akar Masalah Performa (HP Spek Rendah)

Pada perangkat Android entry-level (RAM 2–4 GB, CPU kelas bawah), merender puluhan hingga ratusan kartu kompleks sekaligus atau menumpuk data tanpa batas di memori memicu *frame drop (jank)*, lonjakan Garbage Collection (GC), panas perangkat, hingga potensi *Out of Memory (OOM)*.

Hasil audit langsung terhadap kode `prevanta` (Laravel API) dan `prevanta_mobile` (Flutter) pada **3 halaman yang dilaporkan** menemukan akar masalah berikut:

### 1.1. Masalah 1 — Role Orang Tua: Halaman Riwayat Anak
- **Frontend Flutter ([riwayat.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/riwayat.dart#L106-L197) & [riwayat_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/riwayat_widgets.dart#L830-L883)):**
  - Menggunakan `SingleChildScrollView` + `Column` dengan spread `..._tabAntropometri(data)` sehingga **seluruh 60 kartu** langsung di-build secara *eager* pada frame pertama (tanpa virtualisasi viewport).
  - Setiap `PemeriksaanLamaCard` memakai `AnimatedCrossFade` yang **tetap membangun `secondChild`** (bar verifikasi + 4 `_TileRingkas` + `FittedBox`) di widget tree meskipun kartu dalam keadaan tertutup (*collapsed*). Untuk balita usia 60 bulan, halaman ini langsung meng-instantiate **60 `StatefulWidget`, 240+ `_TileRingkas`, 60 `BoxShadow`, dan ribuan `RenderObject`** sekaligus.
- **Backend Laravel ([Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L450-L524)):**
  - Terdapat **duplikasi query**: baris 450–461 melakukan eager-load seluruh `pengukuran` untuk *semua* anak milik orang tua namun hasilnya tidak dipakai, lalu baris 518–523 melakukan query ulang seluruh pengukuran anak aktif tanpa paginasi (`->get()`). Hal ini juga tercatat sebagai temuan pada [PerformanceTestingTest.php](file:///d:/laragon/www/prevanta/tests/Feature/NonFunctional/PerformanceTestingTest.php#L139-L162) (`PERF-02`).

### 1.2. Masalah 2 — Role Kader & Bidan: Halaman Monitoring Balita
- **Frontend Flutter ([monitoring_balita_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/screens/monitoring_balita_screen.dart#L51-L147)):**
  - Masih menggunakan **infinite scroll** dengan `perPage: 15` dan menumpuk data via `_balitaList.addAll(result.balita)`. Jika Kader/Bidan menggulir daftar 100+ balita, seluruh item dan bitmap foto profilnya terus tertahan di RAM tanpa dibersihkan.
  - Tidak ada kontrol pindah halaman bernomor (`1, 2, 3, 4, 5, dst.`) seperti di versi Web ([monitoring-table.blade.php](file:///d:/laragon/www/prevanta/resources/views/kader/partials/monitoring-table.blade.php#L356-L390)).
  - Saat filter status atau pencarian aktif, badge jumlah di header (`L352`) dan teks footer (`L494`) masih memakai `_summary.total` (total global DB) alih-alih `meta.total` (total hasil filter).
  - Fallback offline role Bidan di [monitoring_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/service/monitoring_service.dart#L209-L233) mengembalikan seluruh list tanpa dipotong per halaman.
- **Backend Laravel ([Api/BalitaController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BalitaController.php#L132-L268)):**
  - Endpoint `GET /api/kader/monitoring-balita` & `GET /api/bidan/monitoring-balita` sudah mendukung `page` & `per_page`, namun default `per_page` masih `15` (sedangkan versi Web sudah `paginate(10)`) dan `data.meta` belum menyertakan `from` & `to`.

### 1.3. Masalah 3 — Role Kader & Bidan: Halaman Profil & KMS Balita
- **Frontend Flutter ([profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/profil_balita.dart#L113-L330)):**
  - Menggunakan `ListView(children: [...])` (eager build) dengan spread `...profil.pengukuran.map(...)` di bagian `_buildRiwayatSection()`. Akibatnya seluruh riwayat pengukuran (24–60 kartu) langsung dirender di bawah grafik KMS.
- **Backend Laravel ([Api/BalitaController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BalitaController.php#L20-L125)):**
  - Endpoint `GET /api/kader/balita/{id}/kms` dan `GET /api/bidan/balita/{id}/kms` mengirim seluruh array `pengukuran` tanpa batas.
  - **Catatan Arsitektur Penting:** Grafik KMS di mobile menggunakan payload terpisah `growth_charts` (`profil.webGrowthCharts`), **bukan** dari list `profil.pengukuran`. Oleh karena itu, array `pengukuran` dapat dibatasi maksimal 5 terbaru tanpa mengurangi satu titik pun pada kurva grafik KMS 0–60 bulan.

### 1.4. Temuan Tambahan — Dekode Foto Profil Beresolusi Tinggi di HP Kentang
- Avatar foto profil balita di [monitoring_balita_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/widgets/monitoring_balita_card.dart), [profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/profil_balita.dart#L1007-L1014), dan [riwayat_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/riwayat_widgets.dart#L135-L143) memuat `Image.network` / `NetworkImage` tanpa pembatasan resolusi dekode (`cacheWidth`/`ResizeImage`). Foto unggahan hingga 3 MB (mis. 3000×4000 px) dapat memakan ~48 MB RAM per gambar untuk ditampilkan di avatar 50×50 px. Penambahan `cacheWidth: 150` / `ResizeImage(..., width: 150)` akan memangkas pemakaian RAM gambar hingga >95%.

---

## 2. Ringkasan Target Optimasi (Sebelum vs Sesudah)

| Halaman | Sebelum Optimasi | Sesudah Optimasi | Dampak di HP Spek Rendah |
| :--- | :--- | :--- | :--- |
| **Riwayat Anak (Orang Tua)** | Eager build 60 card sekaligus (`SingleChildScrollView` + `Column`), `AnimatedCrossFade` build subtree saat collapsed, duplikasi query DB & payload penuh. | Paginasi server-side (rekomendasi **10 item/halaman**), `CustomScrollView` + `SliverList.builder`, conditional build saat collapsed, hapus duplikasi query DB. | Jumlah widget di memori turun **~85%**, render awal instan, RAM konstan `O(1)` meski usia anak 60 bulan. |
| **Monitoring Balita (Kader & Bidan)** | Infinite scroll `perPage = 15`, item terus menumpuk di `_balitaList` (100+ card di memori), tidak ada lompat halaman. | Paginasi halaman bernomor **`1, 2, 3, 4, 5, ...`**, maksimal **10 card** per halaman (ganti isi list tiap pindah halaman, bukan append). | Maksimal **10 card** aktif di RAM kapan saja, navigasi antar halaman cepat & konsisten dengan versi Web. |
| **Profil & KMS Balita (Kader & Bidan)** | Eager build 24–60 `_CompactMeasurementCard` + seluruh `_CompactServiceCard` sekaligus di bawah grafik KMS + payload JSON penuh. | Maksimal **5 card terbaru** untuk **Timbangan** maupun **Imunisasi & Vit** (dibatasi di API & dijaga di UI) + info jumlah total, **grafik KMS tetap 100% penuh** (0–60 bulan). | Halaman Profil & KMS lebih ringkas, payload jauh lebih kecil, scroll mulus saat berinteraksi dengan grafik KMS. |

```mermaid
flowchart TD
    subgraph API["Backend API Laravel (prevanta)"]
        A1["GET /api/ortu/riwayat?anak_id=X&page=P&per_page=10\n• Hapus duplikasi query\n• Paginate pengukuran + pengukuran_meta\n• Status pendampingan tetap dari data terbaru"]
        A2["GET /api/{role}/monitoring-balita?page=P&per_page=10\n• Default per_page = 10\n• Return meta: current_page, last_page, total, from, to"]
        A3["GET /api/{role}/balita/{id}/kms\n• growth_charts: SEMUA pengukuran terverifikasi (0-60 bln)\n• pengukuran: MAKS 5 terbaru + pengukuran_total"]
    end

    subgraph Mobile["Flutter Mobile (prevanta_mobile)"]
        M1["RiwayatScreen (Orang Tua)\n• CustomScrollView + SliverList.builder\n• Conditional expand (no hidden subtree)\n• PrevantaPaginationBar (1, 2, 3...)"]
        M2["SharedMonitoringBalitaScreen (Kader & Bidan)\n• Replace list (maks 10 card di RAM)\n• Hapus infinite scroll\n• PrevantaPaginationBar (1, 2, 3, 4, 5...)"]
        M3["KaderProfilBalitaPage (Kader & Bidan)\n• Grafik KMS penuh (webGrowthCharts)\n• Sub-tab Timbangan: maks 5 kartu terbaru\n• Info: Menampilkan 5 terbaru dari N"]
    end

    A1 --> M1
    A2 --> M2
    A3 --> M3
```

---

## 3. Spesifikasi Teknis — Backend Laravel (`d:\laragon\www\prevanta`)

### 3.1. `Api\AnakkuController@riwayat` ([AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L436-L711))
1. **Eliminasi Duplikasi Query (`PERF-02`):**
   - Ubah query `$balitaList` (baris 450–461) menjadi `$orangTua->balita()->get()` (tanpa `->with(['pengukuran' => ...])` yang tidak pernah digunakan).
2. **Paginasi Pengukuran Terverifikasi:**
   - Terima query opsional:
     - `page` (integer, default `1`, min `1`)
     - `per_page` (integer, default `10`, clamp `1..50`)
   - Gunakan query terpaginasi pada `$balitaAktif->pengukuran()`:
     ```php
     $pengukuranQuery = $balitaAktif->pengukuran()
         ->whereHas('verifikasi', fn ($q) => $q->where('status', 'terverifikasi'))
         ->with(['verifikasi.bidan', 'kader'])
         ->orderByDesc('tanggal_pengukuran')
         ->orderByDesc('id');

     $paginatedPengukuran = $pengukuranQuery->paginate($perPage, ['*'], 'page', $page);
     ```
   - **Akurasi Flag `terbaru` & `status_pendampingan`:**
     - `terbaru` bernilai `true` **hanya jika** `$paginatedPengukuran->currentPage() === 1 && $index === 0` (sehingga halaman 2, 3, dst. tidak salah menandai item pertamanya sebagai "Terbaru").
     - Untuk `status_pendampingan` dan `diperbarui_label`: jika halaman `1`, ambil dari item pertama halaman 1; jika halaman `> 1`, ambil 1 record terbaru via `->first()` (1 query ringan terindeks) agar status header tetap konsisten di semua halaman.
   - **Paginasi Tab Imunisasi & Vitamin (10 item/halaman):**
     - Terima query opsional `imunisasi_page` (default `1`, min `1`) dan `imunisasi_per_page` (default `10`, clamp `1..50`).
     - Urutkan gabungan imunisasi & vitamin dari tanggal pemberian terbaru, hitung `total`, lalu slice per halaman (`forPage($imunisasiPage, $imunisasiPerPage)`).
     - Kembalikan `imunisasi_meta` (`current_page`, `last_page`, `per_page`, `total`, `from`, `to`).
   - **Backward-Compatible Response Contract:**
     - Pertahankan seluruh key eksisting (`posyandu_nama`, `notif_count`, `status_pendampingan`, `anak_aktif`, `daftar_anak`, `pengukuran`, `imunisasi`, `diperbarui_label`).
     - Tambahkan key baru `pengukuran_meta` dan `imunisasi_meta`:
       ```json
       "pengukuran_meta": {
         "current_page": 1,
         "last_page": 6,
         "per_page": 10,
         "total": 60,
         "from": 1,
         "to": 10
       },
       "imunisasi_meta": {
         "current_page": 1,
         "last_page": 1,
         "per_page": 10,
         "total": 6,
         "from": 1,
         "to": 6
       }
       ```
     - Saat `balitaList` kosong, kembalikan `pengukuran_meta` dan `imunisasi_meta` dengan `current_page: 1, last_page: 1, per_page: 10, total: 0, from: 0, to: 0`.

### 3.2. `Api\BalitaController@index` ([BalitaController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BalitaController.php#L132-L268))
1. Ubah default `$perPage` dari `15` menjadi `10` (selaras dengan Web `paginate(10)`):
   ```php
   $perPage = max(1, min((int) $request->query('per_page', 10), 50));
   ```
2. Perkaya `data.meta` dengan `from` dan `to` (tetap mempertahankan `current_page`, `last_page`, `per_page`, `total`):
   ```php
   'meta' => [
       'current_page' => $paginated->currentPage(),
       'last_page' => $paginated->lastPage(),
       'per_page' => $paginated->perPage(),
       'total' => $paginated->total(),
       'from' => $paginated->firstItem() ?? 0,
       'to' => $paginated->lastItem() ?? 0,
   ],
   ```

### 3.3. `Api\BalitaController@kms` ([BalitaController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BalitaController.php#L20-L125))
1. **Grafik KMS Tetap Penuh:**
   - `$growthCharts` tetap dibangun menggunakan **seluruh** pengukuran terverifikasi milik balita (tidak dipotong), sehingga plot kurva pertumbuhan 0–60 bulan tetap utuh dan akurat.
2. **Pembatasan Daftar Riwayat Pengukuran & Layanan (Maksimal 5 Terbaru):**
   - Terima parameter opsional `pengukuran_limit` (default `5`, clamp `1..50`) dan `riwayat_layanan_limit` (default `5`, clamp `1..50`).
   - Hitung total riwayat aktual sebelum pemotongan: `$pengukuranTotal = $balita->pengukuran->count();` dan `$riwayatLayananTotal = $serviceHistory->count();`.
   - Potong masing-masing koleksi menjadi maksimal 5 terbaru (`->take($pengukuranLimit)` dan `->take($riwayatLayananLimit)`).
   - Tambahkan field metadata total & limit pada `data` (backward-compatible, tidak mengubah struktur item di `pengukuran` maupun `riwayat_layanan`):
     ```json
     "pengukuran_total": 24,
     "pengukuran_limit": 5,
     "pengukuran": [ /* maks 5 pengukuran terbaru */ ],
     "riwayat_layanan_total": 8,
     "riwayat_layanan_limit": 5,
     "riwayat_layanan": [ /* maks 5 imunisasi/vitamin terbaru */ ]
     ```

---

## 4. Spesifikasi Teknis — Flutter Mobile (`d:\laragon\www\prevanta_mobile`)

### 4.1. Komponen Pagination Bernomor Reusable: `lib/shared/widgets/prevanta_pagination_bar.dart`
Komponen UI bersama untuk **Monitoring Balita** (dan **Riwayat Orang Tua** jika opsi pagination bernomor disetujui), dirancang khusus agar nyaman di layar HP sempit (`360dp`) tanpa *RenderFlex overflow*:

- **Tampilan & Tata Letak:**
  - Baris info ringkas di atas (opsional): `Menampilkan 11–20 dari 54 balita • Hal 2/6`.
  - Baris kontrol tombol halaman (terpusat dalam container kartu putih lembut dengan border `#E2E8F0` / `radius 14`):
    - Tombol **Prev** (`Icons.chevron_left_rounded`), nonaktif saat `currentPage <= 1` atau `isLoading`.
    - **Deretan Nomor Halaman Cerdas (*Smart Window + Ellipsis*):**
      - Jika `lastPage <= 5`: tampilkan semua nomor, mis. `[<] [1] [2] [3] [4] [5] [>]`.
      - Jika `lastPage > 5` dan di awal (`currentPage <= 3`): `[<] [1] [2] [3] [4] […] [12] [>]`.
      - Jika `lastPage > 5` dan di tengah: `[<] [1] […] [4] [5] [6] […] [12] [>]`.
      - Jika `lastPage > 5` dan di akhir (`currentPage >= lastPage - 2`): `[<] [1] […] [9] [10] [11] [12] [>]`.
    - Tombol **Next** (`Icons.chevron_right_rounded`), nonaktif saat `currentPage >= lastPage` atau `isLoading`.
  - Styling halaman aktif: latar `AppColors.primaryDark` (`#BE3455` / maroon Prevanta), teks putih tebal; halaman tidak aktif: latar putih, border `AppColors.slate200`, teks `AppColors.slate700`.
  - Ukuran tombol kompak (`minWidth: 34`, `height: 36`) dibungkus `FittedBox(fit: BoxFit.scaleDown)` atau `Wrap` terukur agar **dijamin 0 overflow pada lebar 320–360dp**.
  - Saat `isLoading == true`, tombol tidak merespons klik ganda (*anti double-tap*) dan menampilkan indikator muat halus.

### 4.2. Role Orang Tua — Halaman Riwayat Anak
1. **Model ([riwayat_model.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/models/riwayat_model.dart)):**
   - Tambahkan kelas `RiwayatPaginationMeta` (`currentPage`, `lastPage`, `perPage`, `total`, `from`, `to`) dengan fallback aman apabila server lama belum mengirimkan metadata.
   - Tambahkan field `pengukuranMeta` dan `imunisasiMeta` pada `RiwayatDashboardModel`.
2. **Service ([riwayat_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/riwayat_service.dart)):**
   - Perbarui `getRiwayat({int? anakId, int page = 1, int perPage = 10, int imunisasiPage = 1, int imunisasiPerPage = 10})` agar mengirim query `?anak_id=...&page=...&per_page=...&imunisasi_page=...&imunisasi_per_page=...`.
3. **Optimasi Render Kartu ([riwayat_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/riwayat_widgets.dart)):**
   - Pada `PemeriksaanLamaCard`: ganti `AnimatedCrossFade` (yang membangun `secondChild` walaupun tertutup) dengan **conditional rendering**:
     ```dart
     AnimatedSize(
       duration: const Duration(milliseconds: 180),
       curve: Curves.easeOutCubic,
       child: _isExpanded
           ? _buildExpandedDetails(data)
           : const SizedBox.shrink(),
     )
     ```
     Dengan cara ini, detail 4 metrik hanya di-build ketika orang tua benar-benar mengetuk kartu tersebut.
   - Pada `AnakSelectorCard`: tambahkan `ResizeImage` (`width: 150`) pada `NetworkImage` avatar agar tidak men-decode foto resolusi penuh.
4. **Halaman Riwayat ([riwayat.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/riwayat.dart)):**
   - Ubah `SingleChildScrollView` + `Column` menjadi `CustomScrollView` dengan `ScrollController`:
     - `SliverToBoxAdapter` untuk header judul, `AnakSelectorCard`, dan `RiwayatTabSwitcher`.
     - `SliverList.builder` untuk daftar kartu Antropometri **dan** daftar kartu Imunisasi & Vitamin (hanya merender kartu yang berada di viewport + cacheExtent kecil).
     - `SliverToBoxAdapter` untuk `PrevantaPaginationBar` (tampil pada tab aktif **hanya jika `lastPage > 1`**; jika total ≤ 10 item maka halaman tampil bersih tanpa bar paginasi) + `EnkripsiFooter` / `SyncInfoBox`.
   - Simpan nomor halaman terpisah per tab (`_pengukuranPage`, `_imunisasiPage`); saat pindah halaman, tampilkan state loading ringan, fetch halaman baru, replace daftar, lalu scroll halus ke atas.
   - Pada `ImunisasiHeader`, tampilkan jumlah total aktual (`data.imunisasiMeta.total`) bukan hanya jumlah item pada halaman aktif.
   - Saat ganti anak (`onGanti`) atau pull-to-refresh: reset kedua halaman (`_pengukuranPage = 1`, `_imunisasiPage = 1`).

### 4.3. Role Kader & Bidan — Halaman Monitoring Balita
1. **Service ([monitoring_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/service/monitoring_service.dart)):**
   - Ubah default `perPage` dari `15` menjadi `10`.
   - Tambahkan field `from` dan `to` pada `MonitoringMeta` (dengan fallback hitung otomatis jika server tidak menyertakan).
   - Perbarui `_buildFallbackResult(List<BalitaMonitoringItem> items, {int page = 1, int perPage = 10})` agar mode fallback offline Bidan juga memotong maksimal 10 item per halaman dan menghitung `lastPage`, `from`, `to` secara konsisten.
2. **Halaman Monitoring ([monitoring_balita_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/screens/monitoring_balita_screen.dart)):**
   - **Hapus seluruh mekanisme infinite scroll** (`_onScroll`, `_scrollController.addListener(_onScroll)`, `_isLoadingMore`, `_balitaList.addAll`).
   - Ubah `_loadPage({int page = 1})` menjadi **page-based replacement**:
     - Meminta `perPage: 10` untuk nomor `page` yang dituju.
     - Menggunakan state `_isPageChanging` (untuk transisi antar halaman yang halus tanpa menghilangkan search bar & filter tab) dan `_isLoading` (untuk muat awal).
     - Mengganti isi `_balitaList` (`_balitaList..clear()..addAll(result.balita)`) sehingga di RAM **selalu maksimal 10 item**.
     - Menyimpan `_totalFiltered = result.meta.total`, `_fromItem = result.meta.from`, `_toItem = result.meta.to`.
     - Setelah data halaman baru selesai dimuat, otomatis gulir ke atas (`_scrollController.animateTo(0, ...)`).
   - **Badge Jumlah Hasil:**
     - Saat filter status == `'Semua'` dan `_searchQuery.isEmpty`: tampilkan `${_summary.total} Balita`.
     - Saat filter status atau search aktif: tampilkan `$_totalFiltered Balita` agar akurat terhadap filter.
   - **Navigasi Halaman di Bagian Bawah (`PrevantaPaginationBar`):**
     - Tampilkan `PrevantaPaginationBar` (1, 2, 3, 4, 5, dst.) di footer `CustomScrollView` saat `_lastPage > 1`.
     - Tampilkan ringkasan `Menampilkan $_fromItem–$_toItem dari $_totalFiltered balita` (identik dengan pola versi Web).
     - Berikan bottom padding memadai (`bottom: _isKader ? 148 : 96` saat nested di main nav) agar tombol pagination tidak tertimpa FAB `+ Tambah Balita` maupun bottom navigation bar.
   - **Aksi Edit & Tambah Balita:**
     - Setelah selesai Edit balita: muat ulang **halaman aktif (`_currentPage`)** (atau fallback ke halaman sebelumnya jika halaman aktif menjadi kosong).
     - Setelah selesai Tambah Balita / ganti Search / ganti Tab Status: reset ke **halaman 1**.
3. **Optimasi Avatar Kartu ([monitoring_balita_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/widgets/monitoring_balita_card.dart)):**
   - Gunakan `cacheWidth: 150` pada `Image.network` avatar balita untuk menekan penggunaan RAM GPU.

### 4.4. Role Kader & Bidan — Halaman Profil & KMS Balita
1. **Model ([profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/models/profil_balita.dart)):**
   - Tambahkan field `final int pengukuranTotal;` (parsing dari `json['pengukuran_total']`, fallback ke `pengukuran.length`) dan `final int riwayatLayananTotal;` (parsing dari `json['riwayat_layanan_total']`, fallback ke `riwayatLayanan.length`).
2. **Halaman Profil & KMS ([profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/profil_balita.dart)):**
   - Pada `_buildRiwayatSection(ProfilBalita profil)`:
     - Label chip menampilkan jumlah total aktual: `Timbangan (${profil.pengukuranTotal})` dan `Imunisasi & Vit (${profil.riwayatLayananTotal})`.
     - Terapkan batas defensif keras maksimal **5 item terbaru** di client untuk kedua sub-tab:
       - `final displayedMeasurements = profil.pengukuran.take(5).toList();`
       - `final displayedServices = profil.riwayatLayanan.take(5).toList();`
     - Tanpa tombol "Lihat Semua" (sesuai keputusan terkunci #4) agar tampilan tetap ringkas & super ringan.
     - Jika total melebihi jumlah yang ditampilkan (`profil.pengukuranTotal > displayedMeasurements.length` pada tab Timbangan, atau `profil.riwayatLayananTotal > displayedServices.length` pada tab Imunisasi & Vit), tampilkan keterangan kecil informatif di bawah chip filter (mis. *"Menampilkan 5 pengukuran terbaru dari 24 riwayat"* / *"Menampilkan 5 layanan terbaru dari 8 riwayat"*).
     - Tetap pastikan `latest` pada `_ProfileCard` dan grafik `KaderGrowthChartCard` berjalan utuh 0–60 bulan tanpa perubahan.
   - Pada `_AvatarBalita`: tambahkan `cacheWidth: 180` pada `Image.network`.

---

## 5. Daftar File yang Akan Dibuat & Diubah

### 5.1. Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [app/Http/Controllers/Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) | **Edit** | Hapus eager-load mubazir pada `$balitaList` di `riwayat()`, tambahkan paginasi `pengukuran` (`page`, `per_page=10`) & `imunisasi` (`imunisasi_page`, `imunisasi_per_page=10`), jaga akurasi `terbaru` & `status_pendampingan`, dan kembalikan `pengukuran_meta` + `imunisasi_meta`. |
| 2 | [app/Http/Controllers/Api/BalitaController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BalitaController.php) | **Edit** | (a) Di `index()`: ubah default `per_page` ke `10`, tambahkan `from` & `to` pada `meta`. (b) Di `kms()`: batasi `pengukuran` & `riwayat_layanan` masing-masing maks `5` terbaru + sertakan `pengukuran_total` & `riwayat_layanan_total` sambil menjaga `growth_charts` tetap penuh 0–60 bulan. |
| 3 | [tests/Feature/Api/AnakkuApiTest.php](file:///d:/laragon/www/prevanta/tests/Feature/Api/AnakkuApiTest.php) | **Edit** | Tambahkan test paginasi `/api/ortu/riwayat` untuk balita 60 bulan (halaman 1–6, `terbaru` hanya di hal 1 item 0, tidak ada duplikasi query). |
| 4 | `tests/Feature/Api/BalitaPerformancePaginationApiTest.php` | **Baru** | Feature test PHPUnit untuk `/api/kader/monitoring-balita` & `/api/bidan/monitoring-balita` (default 10 item/halaman, navigasi page 1..N, filter + total) dan `/api/kader/balita/{id}/kms` (maks 5 pengukuran terbaru, `pengukuran_total` akurat, `growth_charts` tetap 60 titik). |

### 5.2. Aplikasi Flutter Mobile (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `lib/shared/widgets/prevanta_pagination_bar.dart` | **Baru** | Widget reusable bar navigasi halaman bernomor (`<`, `1`, `2`, `3`, `...`, `N`, `>`) + info rentang item, anti-overflow pada viewport `360dp`, dan anti double-tap. |
| 2 | [lib/features/orang_tua/models/riwayat_model.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/models/riwayat_model.dart) | **Edit** | Tambahkan model `RiwayatPaginationMeta` & field `pengukuranMeta` + `imunisasiMeta` pada `RiwayatDashboardModel`. |
| 3 | [lib/features/orang_tua/service/riwayat_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/riwayat_service.dart) | **Edit** | Tambahkan parameter `page`, `perPage`, `imunisasiPage`, & `imunisasiPerPage` pada `getRiwayat()`. |
| 4 | [lib/features/orang_tua/widgets/riwayat_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/riwayat_widgets.dart) | **Edit** | Optimasi `PemeriksaanLamaCard` (conditional build saat expanded, hapus eager `AnimatedCrossFade` subtree) & `ResizeImage` untuk avatar. |
| 5 | [lib/features/orang_tua/screens/riwayat.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/riwayat.dart) | **Edit** | Refactor `SingleChildScrollView` + `Column` menjadi `CustomScrollView` + `SliverList.builder` + integrasi paginasi & auto scroll-to-top. |
| 6 | [lib/features/kader/service/monitoring_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/service/monitoring_service.dart) | **Edit** | Ubah default `perPage = 10`, tambahkan `from` & `to` pada `MonitoringMeta`, dan paginasi fallback offline Bidan per 10 item. |
| 7 | [lib/shared/screens/monitoring_balita_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/shared/screens/monitoring_balita_screen.dart) | **Edit** | Hapus infinite scroll, terapkan page-based replacement pagination (`perPage = 10`), pasang `PrevantaPaginationBar`, perbaiki total hasil filter, dan amankan padding terhadap FAB & bottom nav. |
| 8 | [lib/features/widgets/monitoring_balita_card.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/widgets/monitoring_balita_card.dart) | **Edit** | Tambahkan `cacheWidth: 150` pada dekode gambar avatar `Image.network`. |
| 9 | [lib/features/kader/models/profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/models/profil_balita.dart) | **Edit** | Tambahkan field `pengukuranTotal` & `riwayatLayananTotal` pada `ProfilBalita`. |
| 10 | [lib/features/kader/screens/profil_balita.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/profil_balita.dart) | **Edit** | Batasi render `_CompactMeasurementCard` & `_CompactServiceCard` masing-masing maksimal 5 terbaru, tampilkan info jumlah transparan, dan tambahkan `cacheWidth` pada `_AvatarBalita`. |
| 11 | `test/features/performance_pagination_test.dart` | **Baru** | Widget & unit test untuk `PrevantaPaginationBar` (viewport 360dp, smart ellipsis, prev/next), halaman Riwayat 60 bulan (verifikasi lazy + batas item/halaman), Monitoring Balita maks 10 card + pindah halaman, dan Profil & KMS maks 5 card dengan grafik penuh. |

---

## 6. Urutan Eksekusi Implementasi

1. **Fase 1 — Backend Laravel (`prevanta`):**
   - Optimasi `Api\AnakkuController@riwayat` (hapus duplikasi query + paginasi pengukuran).
   - Perbarui `Api\BalitaController@index` (`per_page` default `10` + `from`/`to`) dan `Api\BalitaController@kms` (maks `5` pengukuran terbaru + `pengukuran_total`, grafik tetap penuh).
   - Jalankan PHPUnit (`AnakkuApiTest`, `BalitaPerformancePaginationApiTest`, `PerformanceTestingTest`) & `vendor/bin/pint --dirty`.
2. **Fase 2 — Komponen Shared Pagination (`prevanta_mobile`):**
   - Buat `PrevantaPaginationBar` yang responsif dan teruji di layar sempit `360dp`.
3. **Fase 3 — Optimasi 3 Halaman Mobile (`prevanta_mobile`):**
   - Implementasi paginasi + `SliverList.builder` + optimasi `PemeriksaanLamaCard` pada halaman **Riwayat Anak (Orang Tua)**.
   - Implementasi paginasi 10 card + navigasi halaman `1, 2, 3, ...` pada **Monitoring Balita (Kader & Bidan)**.
   - Implementasi batas 5 card pengukuran terbaru pada **Profil & KMS Balita (Kader & Bidan)** + `cacheWidth` avatar.
4. **Fase 4 — Pengujian & Verifikasi:**
   - Jalankan `flutter analyze` (0 error/warning baru) & `flutter test`.
   - Uji manual pada skenario balita 60 bulan, 35+ balita di monitoring, dan layar sempit 360×800.

---

## 7. Rencana Verifikasi & Pengujian

### 7.1. Automated Tests — Backend (`prevanta`)
- `php artisan test --compact tests/Feature/Api/AnakkuApiTest.php`
- `php artisan test --compact tests/Feature/Api/BalitaPerformancePaginationApiTest.php`
- `php artisan test --compact tests/Feature/NonFunctional/PerformanceTestingTest.php` (memastikan `PERF-02` untuk duplikasi query `/api/ortu/riwayat` dan paginasi `/api/kader/monitoring-balita` **LULUS**).

### 7.2. Automated Tests — Mobile (`prevanta_mobile`)
- `flutter analyze` — memastikan 0 error dan 0 warning baru.
- `flutter test test/features/performance_pagination_test.dart`:
  - `PrevantaPaginationBar` bebas *overflow* pada layar `360x800` untuk `lastPage = 3`, `5`, `12`, dan `50`; tombol `Prev` disabled di hal 1, `Next` disabled di hal terakhir.
  - `PemeriksaanLamaCard` saat collapsed **tidak** membangun widget `_TileRingkas` di tree, dan baru membangunnya ketika diketuk.
  - `SharedMonitoringBalitaScreen` menampilkan maksimal 10 `BalitaMonitoringCard` dan mengganti isi saat tap halaman 2/3.
  - `KaderProfilBalitaPage` merender maksimal 5 `_CompactMeasurementCard` meskipun menerima >5 pengukuran, sambil tetap merender grafik KMS.

### 7.3. Checklist Uji Manual
1. **Role Orang Tua (Balita 60 Bulan):** Buka tab *Riwayat* → pastikan hanya tampil sejumlah item per halaman (bukan 60 sekaligus), buka salah satu card lama (expand lancar), pindah ke halaman 2, 3, dst. → pastikan label `Terbaru` hanya muncul di halaman 1 item paling atas, lalu coba ganti anak → halaman otomatis reset ke 1.
2. **Role Kader & Bidan (Monitoring Balita >25 Data):** Pastikan maksimal 10 card tampil di halaman 1 → gulir ke bawah → tap halaman `2`, `3`, `Next`, `Prev` → pastikan layar gulir kembali ke atas dan card berganti (tidak menumpuk) → coba filter status `Pendek` & pencarian nama → pastikan jumlah halaman & total otomatis menyesuaikan.
3. **Role Kader & Bidan (Profil & KMS Balita dengan >10 Pengukuran):** Buka Profil & KMS → pastikan grafik KMS di atas tetap menampilkan seluruh titik pengukuran dari awal hingga terbaru, sedangkan di bagian *Riwayat → Timbangan* hanya menampilkan maksimal **5 kartu pengukuran terbaru**.

---

## 8. Ringkasan Keputusan Terkunci (Hasil Konfirmasi User)

Seluruh **5 keputusan desain & perilaku** berikut telah dikonfirmasi dan dikunci sebagai acuan tunggal implementasi:

| No | Area | Keputusan Terkunci (Disetujui User) |
| :--- | :--- | :--- |
| **1** | **Riwayat Anak (Orang Tua) — Pola Paginasi** | **Opsi A:** Paginasi nomor halaman (`< 1 2 3 ... >`) dengan batas maksimal **10 card/halaman** (penggunaan RAM konstan di HP spek rendah, seragam dengan Monitoring Balita). |
| **2** | **Riwayat Anak (Orang Tua) — Tab Imunisasi & Vitamin** | **Opsi A:** Optimasi lazy rendering (`SliverList.builder`) + paginasi **10 item/halaman** (bar halaman hanya tampil jika total item `> 10`). |
| **3** | **Monitoring Balita (Kader & Bidan) — Format Nomor Halaman** | **Opsi A:** **Smart Ellipsis 1 baris** (`< 1 2 3 ... 12 >` / `< 1 ... 4 5 6 ... 12 >`), rapi & bebas *RenderFlex overflow* pada layar HP kecil `360dp`. |
| **4** | **Profil & KMS Balita (Kader & Bidan) — Batas Riwayat Pengukuran** | **Opsi A:** **Keras maksimal 5 terbaru saja** (tanpa tombol "Lihat Semua") + teks keterangan informatif *"Menampilkan 5 pengukuran terbaru dari N riwayat"*, sementara grafik KMS tetap penuh 0–60 bulan. |
| **5** | **Profil & KMS Balita (Kader & Bidan) — Tab Imunisasi & Vit** | **Opsi A:** Ikut dibatasi maksimal **5 item terbaru** (dengan teks keterangan jumlah total bila `> 5`) agar konsisten dan super ringan. |
