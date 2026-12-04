# Planning & Spesifikasi Teknis: Verifikasi Penolakan Pengukuran Balita (Bidan) & Notifikasi Penolakan Kader di Mobile (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0`  
> **Cakupan Proyek:** Backend API Laravel (`d:\laragon\www\prevanta`) & Aplikasi Flutter Mobile (`d:\laragon\www\prevanta_mobile`)  
> **Referensi Konteks Web:** Implementasi penolakan pengukuran Bidan ([VerifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Bidan/VerifikasiController.php), [verifikasi.blade.php](file:///d:/laragon/www/prevanta/resources/views/bidan/verifikasi.blade.php)) serta manajemen & hapus notifikasi penolakan Kader ([NotifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/NotifikasiController.php), [kader.blade.php](file:///d:/laragon/www/prevanta/resources/views/kader/layouts/kader.blade.php)).  
> Dokumen ini merupakan spesifikasi teknis resmi sebelum eksekusi perubahan kode. Belum ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

---

## 1. Latar Belakang & Audit Kesenjangan (Web vs Mobile)

Pada versi web Laravel (`prevanta`), alur **Penolakan Pengukuran Balita oleh Bidan** hingga **Notifikasi Penolakan & Penghapusan Notifikasi oleh Kader** sudah berjalan penuh:
- **Bidan (Web):** Membuka modal *Form Verifikasi Pengukuran*, menekan tombol **Tolak Pengukuran**, mengonfirmasi lewat pop-up *"Tolak dan hapus pengukuran ini?"*, lalu server menghapus data `pengukuran` (bila belum terverifikasi) dan menyimpan pemberitahuan ke cache `kader_rejection_notifications`.
- **Kader (Web):** Melihat ikon lonceng dengan badge jumlah notifikasi belum dibaca di topbar, membuka daftar *Notifikasi Penolakan* (otomatis menandai terbaca), serta dapat menghapus **satu notifikasi** maupun **Hapus Semua** dengan pop-up konfirmasi bergaya modal Profil Orang Tua agar notifikasi tidak menumpuk.

Hasil audit menyeluruh terhadap kedua repositori (`prevanta` & `prevanta_mobile`) menemukan **5 kesenjangan utama** yang perlu diselesaikan agar fitur ini berjalan mulus dan tersinkronisasi penuh antara Web dan Mobile:

1. **Belum Ada Endpoint API Penolakan Pengukuran untuk Bidan Mobile:**
   - [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php#L133-L150) dan [Api/BidanController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BidanController.php) saat ini baru menyediakan `GET /api/bidan/verifikasi` dan `POST /api/bidan/verifikasi/{pengukuranId}`. Belum ada `DELETE /api/bidan/verifikasi/{pengukuranId}`.
2. **Belum Ada Endpoint API Notifikasi Penolakan untuk Kader Mobile:**
   - [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php#L88-L126) belum memiliki endpoint untuk mengambil daftar notifikasi penolakan, menandai sudah dibaca, menghapus satu notifikasi, maupun menghapus semua notifikasi.
   - Logika manipulasi cache `kader_rejection_notifications` saat ini masih tersebar di controller web ([Bidan/VerifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Bidan/VerifikasiController.php#L102-L116) dan [Kader/NotifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/NotifikasiController.php)), sehingga perlu dipusatkan ke satu Service agar Web & Mobile menggunakan sumber data dan aturan yang 100% identik.
3. **Bottom Sheet Pemeriksaan Bidan Mobile Belum Memiliki Aksi Penolakan:**
   - Di [pemeriksaan_sheet.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/widgets/pemeriksaan_sheet.dart#L815-L879), footer baru berisi 2 tombol: **Batal** dan **Sahkan Data**.
   - [bidan_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/service/bidan_service.dart) belum memiliki method `tolakPengukuran()`, dan [verifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/screens/verifikasi.dart) belum memiliki `RefreshIndicator` maupun handler penolakan.
4. **Header Kader Mobile Belum Memiliki Ikon Lonceng & Badge Notifikasi:**
   - [kader_header.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_header.dart) (yang dipakai bersama oleh Kader dan Bidan) saat ini hanya menampilkan logo+lokasi di kiri dan avatar logout di kanan. Perlu penambahan tombol lonceng + badge merah reaktif **khusus untuk role `kader`** (tidak tampil pada role `bidan`).
5. **Belum Ada Halaman Notifikasi Penolakan Kader & Pop-up Konfirmasi Hapus di Mobile:**
   - Belum ada screen/model/service khusus notifikasi penolakan Kader di `lib/features/kader/`, termasuk fitur hapus satuan, hapus semua, serta modal konfirmasi bergaya [ProfilConfirmSaveDialog](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L851-L975).

---

## 2. Keputusan Arsitektur & Aturan Bisnis Terkunci (Disetujui User)

| No | Area | Keputusan Terkunci | Alasan & Manfaat |
| :--- | :--- | :--- | :--- |
| 1 | **Single Source of Truth Storage** | Ekstrak `App\Services\KaderRejectionNotificationService` di Laravel dengan key cache bersama `kader_rejection_notifications` (maks `30` item, TTL `3 bulan`, zona waktu `Asia/Jakarta`). | Penolakan dari Bidan Web langsung muncul di Kader Mobile, penolakan dari Bidan Mobile langsung muncul di Kader Web & Mobile, dan aksi baca/hapus sinkron lintas platform. |
| 2 | **Proteksi Data Terverifikasi** | Pengukuran yang sudah berstatus `terverifikasi` **dilarang ditolak** (`422 Unprocessable Entity`). Penghapusan hanya berlaku untuk pengukuran yang belum diverifikasi atau berstatus `menunggu`. | Menjaga integritas histori KMS & rekap verifikasi, identik dengan guard pada [VerifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Bidan/VerifikasiController.php#L90-L94). |
| 3 | **Isolasi Role & Keamanan API** | `DELETE /api/bidan/verifikasi/{pengukuranId}` hanya untuk `role:bidan`. Seluruh endpoint `/api/kader/notifikasi*` hanya untuk `role:kader`. Di Flutter, lonceng hanya dirender saat `role == 'kader'`. | Memastikan `bidan` dan `orang_tua` mendapat `403 Forbidden` pada endpoint notifikasi kader, serta `kader`/`orang_tua` mendapat `403` pada endpoint tolak bidan. |
| 4 | **Ergonomi Footer Mobile (Bidan)** | Pada `PemeriksaanSheet`, tombol **tutup (`×`)** diletakkan di kanan atas header sheet (seperti modal web), sedangkan footer bawah menampilkan 2 tombol penuh sejajar: **`Tolak`** (soft red) dan **`Sahkan Data`** (primary maroon). | Menghindari 3 tombol berdesakan / *RenderFlex overflow* pada layar 360dp sekaligus menjaga target sentuh nyaman (`height: 48`). |
| 5 | **Presentasi Notifikasi Kader Mobile** | Menggunakan **halaman penuh** (`KaderNotifikasiScreen` pada rute `/kader/notifikasi`) dengan `RefreshIndicator`, bukan dropdown sempit. | Konsisten dengan pola `PrevantaAppBar` → `NotifikasiScreen` milik Orang Tua serta jauh lebih nyaman saat daftar penolakan mencapai 10–30 item. |
| 6 | **Model Pop-up Konfirmasi** | Dialog konfirmasi penolakan (Bidan) dan dialog konfirmasi hapus satuan / hapus semua notifikasi (Kader) mengadopsi desain [ProfilConfirmSaveDialog](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L851-L975) (`Dialog` putih `radius 20`, `maxWidth 330`, ikon kotak membulat di atas, teks dinamis, 2 tombol sejajar + state loading anti *double-submit*). | Konsistensi visual penuh dengan aplikasi Prevanta Web & Mobile. |
| 7 | **Best-Effort FCM Push (Bonus Non-Blocking)** | Saat `KaderRejectionNotificationService::recordRejection()` dipanggil, server juga mencoba mengirim push FCM ke perangkat aktif milik `role:kader` (dibungkus `try/catch`). | Jika FCM aktif di Android, Kader langsung mendapat notifikasi heads-up dengan deep-link ke `/kader/notifikasi`. Jika FCM tidak aktif / di Chrome Web, fitur tetap berjalan 100% lewat REST API. |

---

## 3. Alur End-to-End (Bidan Tolak → Backend → Kader Notifikasi)

```mermaid
sequenceDiagram
    actor Bidan as Bidan (Mobile)
    participant Sheet as PemeriksaanSheet
    participant API as Laravel API (prevanta)
    participant Cache as Cache + DB + FCM
    actor Kader as Kader (Mobile / Web)

    Bidan->>Sheet: Tap "Periksa & Sahkan" lalu tap "Tolak"
    Sheet->>Bidan: Tampilkan Dialog Konfirmasi\n"Tolak dan hapus pengukuran ini?"
    Bidan->>Sheet: Konfirmasi "Ya, Tolak"
    Sheet->>API: DELETE /api/bidan/verifikasi/{pengukuranId}
    API->>Cache: Cek status != terverifikasi -> Hapus pengukuran (cascade verifikasi menunggu)
    API->>Cache: Push item ke cache 'kader_rejection_notifications' (max 30, TTL 3 bln)
    API-->>Cache: (Best-effort) Kirim FCM push ke device aktif role kader
    API-->>Bidan: 200 OK + pesan sukses
    Bidan->>Bidan: Hapus card dari list antrean + tampilkan SnackBar

    Note over Kader: Kader membuka aplikasi / resume / ganti tab / terima FCM
    Kader->>API: GET /api/kader/notifikasi
    API-->>Kader: List notifikasi + unread_count
    Kader->>Kader: Badge merah muncul di ikon lonceng KaderHeader (semua tab)
    Kader->>API: Tap Lonceng -> buka KaderNotifikasiScreen -> POST /api/kader/notifikasi/baca
    API-->>Kader: 200 OK (unread_count = 0, badge hilang)

    alt Hapus Satu Notifikasi
        Kader->>Kader: Tap ikon tempat sampah -> Modal Konfirmasi (Model Profil Orang Tua)
        Kader->>API: DELETE /api/kader/notifikasi/{id}
        API-->>Kader: 200 OK (remaining_count, unread_count)
    else Hapus Semua Notifikasi
        Kader->>Kader: Tap "Hapus Semua" -> Modal Konfirmasi (Model Profil Orang Tua)
        Kader->>API: DELETE /api/kader/notifikasi
        API-->>Kader: 200 OK (remaining_count: 0, unread_count: 0)
    end
```

---

## 4. Spesifikasi Backend Laravel (`d:\laragon\www\prevanta`)

### 4.1. Service Baru: `app/Services/KaderRejectionNotificationService.php`

Memusatkan seluruh operasi notifikasi penolakan agar dipakai bersama oleh controller Web maupun API:

- **Konstanta:**
  - `CACHE_KEY = 'kader_rejection_notifications'`
  - `MAX_ITEMS = 30`
  - `TTL_MONTHS = 3`
- **Struktur Data Tersimpan (kompatibel 100% dengan Web saat ini):**
  ```php
  [
      'id' => (string) Str::uuid(),
      'nama_balita' => $namaBalita,
      'nik_balita' => $nikBalita,
      'tanggal_pengukuran' => $tanggalUkur, // contoh: '04 Okt 2026' (locale 'id')
      'created_at' => $now->format('d M Y H:i'),
      'expires_at' => $now->copy()->addMonths(3)->timestamp,
      'read_by' => [],
  ]
  ```
- **Method Publik:**
  1. `recordRejection(Pengukuran $pengukuran): array` — mencatat notifikasi baru, menyaring item expired, memotong maks 30 item, menyimpan ke cache, lalu memanggil helper internal `sendRejectionPushToKaders($entry)` dalam blok `try/catch` (menggunakan `FcmHttpV1Service` bila `isEnabled()` bernilai `true`).
  2. `getActiveNotifications(): array` — mengembalikan seluruh item aktif yang `expires_at > now('Asia/Jakarta')->timestamp`.
  3. `listForUser(?int $userId): array` — memetakan setiap item aktif menjadi payload bersih untuk API (`id`, `nama_balita`, `nik_balita`, `tanggal_pengukuran`, `created_at`, `is_unread`), disertai `total_count` dan `unread_count`.
  4. `markAllAsRead(?int $userId): array` — menambahkan `$userId` ke `read_by` bila belum ada, menyimpan kembali ke cache (hanya bila daftar tidak kosong), dan mengembalikan `['total_count' => ..., 'unread_count' => 0]`.
  5. `deleteById(string $notificationId, ?int $userId): ?array` — menghapus item sesuai `id`; mengembalikan `null` jika tidak ditemukan; memanggil `Cache::forget(self::CACHE_KEY)` bila tersisa 0 item; mengembalikan `['remaining_count' => ..., 'unread_count' => ...]`.
  6. `deleteAll(): array` — memanggil `Cache::forget(self::CACHE_KEY)` dan mengembalikan `['remaining_count' => 0, 'unread_count' => 0]`.

- **Sinkronisasi Controller Web:**
  - [Bidan/VerifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Bidan/VerifikasiController.php) (`destroy`) dan [Kader/NotifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/NotifikasiController.php) (`markAsRead`, `destroy`, `destroyAll`) diarahkan menggunakan `KaderRejectionNotificationService` dengan tetap mempertahankan format respons web & 7 feature test eksisting.

### 4.2. Kontrak Endpoint REST API Baru ([routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php))

| Method & Endpoint | Middleware | Controller & Action | Respon Sukses | Respon Error |
| :--- | :--- | :--- | :--- | :--- |
| `DELETE /api/bidan/verifikasi/{pengukuranId}` | `auth:sanctum`, `role:bidan` | `Api\BidanController@destroyVerifikasi` | `200 OK`: `{"success": true, "message": "Pengukuran <Nama> ditolak dan dihapus. Kader dapat melakukan pengukuran ulang.", "data": {"pengukuran_id": 12, "notification": {...}}}` | `404` (data tidak ada), `422` (sudah terverifikasi), `401`/`403` |
| `GET /api/kader/notifikasi` | `auth:sanctum`, `role:kader` | `Api\KaderNotifikasiController@index` | `200 OK`: `{"success": true, "data": {"notifications": [...], "total_count": 3, "unread_count": 2}}` | `401`/`403` |
| `POST /api/kader/notifikasi/baca` | `auth:sanctum`, `role:kader` | `Api\KaderNotifikasiController@markAsRead` | `200 OK`: `{"success": true, "message": "Notifikasi penolakan ditandai sudah dibaca.", "data": {"total_count": 3, "unread_count": 0}}` | `401`/`403` |
| `DELETE /api/kader/notifikasi/{notificationId}` | `auth:sanctum`, `role:kader` | `Api\KaderNotifikasiController@destroy` | `200 OK`: `{"success": true, "message": "Notifikasi penolakan berhasil dihapus.", "data": {"remaining_count": 2, "unread_count": 0}}` | `404` (`Notifikasi tidak ditemukan.`), `401`/`403` |
| `DELETE /api/kader/notifikasi` | `auth:sanctum`, `role:kader` | `Api\KaderNotifikasiController@destroyAll` | `200 OK`: `{"success": true, "message": "Semua notifikasi penolakan berhasil dihapus.", "data": {"remaining_count": 0, "unread_count": 0}}` | `401`/`403` |

> [!NOTE]
> **Integritas Database saat Penghapusan:** Foreign key `fk_verifikasi_pengukuran` pada migrasi [2026_09_22_171038_add_foreign_keys_to_verifikasi_table.php](file:///d:/laragon/www/prevanta/database/migrations/2026_09_22_171038_add_foreign_keys_to_verifikasi_table.php#L16) sudah menerapkan `onDelete('cascade')`, sehingga `$pengukuran->delete()` otomatis membersihkan baris `verifikasi` berstatus `menunggu` tanpa meninggalkan data yatim.

---

## 5. Spesifikasi Flutter Mobile (`d:\laragon\www\prevanta_mobile`)

### 5.1. Konfigurasi API & Rute

1. **[api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart):**
   - Grup Bidan:
     - `static String get bidanVerifikasi => '$baseUrl/bidan/verifikasi';`
     - `static String bidanVerifikasiById(int pengukuranId) => '$bidanVerifikasi/$pengukuranId';`
   - Grup Kader:
     - `static String get kaderNotifikasi => '$baseUrl/kader/notifikasi';`
     - `static String get kaderNotifikasiRead => '$kaderNotifikasi/baca';`
     - `static String kaderNotifikasiById(String notificationId) => '$kaderNotifikasi/$notificationId';`
2. **[app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart):**
   - Tambahkan konstanta `static const String kaderNotifikasi = '/kader/notifikasi';` dan daftarkan `kaderNotifikasi: (context) => const KaderNotifikasiScreen()`.

### 5.2. Fitur Bidan — Penolakan Pengukuran Balita

1. **Model Aksi ([pemeriksaan_bidan.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/models/pemeriksaan_bidan.dart)):**
   - Tambahkan `enum PemeriksaanAksi { sahkan, tolak }` dan kelas `PemeriksaanSheetResult` (`PemeriksaanSheetResult.sahkan(PemeriksaanBidan)` & `PemeriksaanSheetResult.tolak()`).
2. **Pembaruan `PemeriksaanSheet` ([pemeriksaan_sheet.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/widgets/pemeriksaan_sheet.dart)):**
   - Ubah tipe kembalian `showPemeriksaanSheet(BuildContext, BalitaVerifikasi)` menjadi `Future<PemeriksaanSheetResult?>`.
   - **Header Sheet:** Tambahkan tombol ikon tutup (`Icons.close_rounded`) di pojok kanan atas sebagai pengganti tombol Batal yang rapi di mobile.
   - **Footer Sheet (2 Tombol Sejajar, Anti-Overflow 360dp):**
     - Kiri (`Expanded(flex: 2)`): `OutlinedButton.icon` **`Tolak`** (`Icons.block_rounded`, background `#FEE2E2`, foreground `#B91C1C`, border `#FECACA`, tinggi `48`, `borderRadius: 14`).
     - Kanan (`Expanded(flex: 3)`): `ElevatedButton.icon` **`Sahkan Data`** (`Icons.verified_user_rounded`, background `VColors.action`, foreground putih, tinggi `48`, `borderRadius: 14`).
   - **Dialog Konfirmasi Penolakan (`VerifikasiRejectConfirmDialog`):**
     - Saat Bidan menekan **`Tolak`**, tampilkan modal konfirmasi bergaya `ProfilConfirmSaveDialog`:
       - Ikon 52×52: `Icons.block_rounded` (bg `#FEE2E2`, border `#FECACA`, ikon `#B91C1C`).
       - Judul: `Tolak dan hapus pengukuran ini?`
       - Deskripsi (`Text.rich`): `Pengukuran ` + **`[Nama Balita]`** + ` pada ` + **`[Tanggal Ukur]`** + ` akan dihapus. Kader akan menerima notifikasi dan dapat melakukan pengukuran ulang di bulan yang sama.`
       - Tombol sejajar: **`Batal`** (`#EFEAE3`) dan **`Ya, Tolak`** (`#9F1239`).
     - Bila Bidan memilih **`Ya, Tolak`**, `PemeriksaanSheet` menutup diri dan mengembalikan `const PemeriksaanSheetResult.tolak()`.
3. **Service Bidan ([bidan_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/service/bidan_service.dart)):**
   - Tambahkan model hasil ringan `BidanActionResult({required bool success, required String message, int? statusCode})`.
   - Tambahkan `Future<BidanActionResult> tolakPengukuran({required int pengukuranId})`:
     - Memanggil `DELETE ApiConfig.bidanVerifikasiById(pengukuranId)` dengan header token Sanctum (`timeout: 15s`).
     - Jika `200 OK`: hapus item dari `_balitaList` via `_balitaList.removeWhere((x) => x.pengukuranId == pengukuranId)` dan kembalikan `BidanActionResult(success: true, message: ...)`.
     - Jika gagal (`422`, `404`, `401`, `500`, atau timeout/network error): jangan hapus state lokal, kembalikan pesan error dari server (atau fallback ramah pengguna).
4. **Halaman Verifikasi ([verifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/screens/verifikasi.dart)):**
   - Perbarui `_onPeriksa(BalitaVerifikasi b)`:
     - Jika `hasil.aksi == PemeriksaanAksi.sahkan` → jalankan alur verifikasi seperti sebelumnya.
     - Jika `hasil.aksi == PemeriksaanAksi.tolak` → panggil `_bidanService.tolakPengukuran(pengukuranId: b.pengukuranId!)` (dengan guard loading agar tidak dobel klik):
       - Sukses → reset `_expandedId = null`, perbarui UI (`setState`), tampilkan `SnackBar` sukses dengan pesan dari server.
       - Gagal (`404`/`422`) → panggil `syncWithBackend()` agar antrean selalu mutakhir + tampilkan `SnackBar` merah dengan pesan server.
   - Bungkus konten scrollable dengan `RefreshIndicator` (pull-to-refresh) + tampilkan indikator loading awal yang bersih saat sinkronisasi pertama.

### 5.3. Fitur Kader — Lonceng Header, Daftar Notifikasi, & Hapus dengan Modal Konfirmasi

1. **Model Baru (`lib/features/kader/models/kader_rejection_notification.dart`):**
   - `KaderRejectionNotification`: `id`, `namaBalita`, `nikBalita`, `tanggalPengukuran`, `createdAt`, `isUnread`.
   - Dilengkapi `factory fromJson(Map<String, dynamic>)` dan `copyWith({bool? isUnread})`.
2. **Service Terpusat Baru (`lib/features/kader/service/kader_notifikasi_service.dart`):**
   - Pola Singleton + `ValueNotifier` agar seluruh instance `KaderHeader` di 4 tab `IndexedStack` selalu sinkron:
     - `ValueNotifier<List<KaderRejectionNotification>> notificationsNotifier`
     - `ValueNotifier<int> unreadCountNotifier`
     - `ValueNotifier<bool> isLoadingNotifier`
   - Method:
     - `fetchNotifications({bool silent = false, bool force = false})` → `GET /api/kader/notifikasi` (dilengkapi throttle ringan 10–15 detik saat `force == false` agar pindah tab tidak membanjiri server).
     - `markAllAsRead()` → `POST /api/kader/notifikasi/baca`, memperbarui `unreadCountNotifier.value = 0` dan seluruh item lokal menjadi `isUnread: false`.
     - `deleteNotification(String notificationId)` → `DELETE /api/kader/notifikasi/{id}`, menghapus item dari `notificationsNotifier` dan menyelaraskan `unreadCountNotifier` dengan `data['unread_count']` dari server.
     - `deleteAllNotifications()` → `DELETE /api/kader/notifikasi`, mengosongkan `notificationsNotifier` dan mereset `unreadCountNotifier.value = 0`.
     - `clear()` → mereset seluruh notifier & timestamp cache; dipanggil dari [AuthService.clearSession()](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart#L67-L75) agar data akun lama tidak tertinggal setelah logout.
3. **Pembaruan `KaderHeader` ([kader_header.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_header.dart)):**
   - Tambahkan parameter opsional `final bool showNotificationBell;` (default `true`).
   - Cek role: `final bool isKader = (AuthService.currentUser?.role ?? '').trim().toLowerCase() == 'kader';`.
   - Jika `isKader && showNotificationBell`, tampilkan tombol lonceng putih 36×36 (`borderRadius: 12`, border `AppColors.slate200`, ikon `Icons.notifications_none_rounded`) tepat di sebelah kiri avatar profil, dibungkus `ValueListenableBuilder<int>(valueListenable: KaderNotifikasiService().unreadCountNotifier, ...)`:
     - Bila `unreadCount > 0`, tampilkan badge merah (`#E11D48`) di sudut kanan atas (`'${unreadCount > 99 ? '99+' : unreadCount}'`).
     - Saat ditekan → `Navigator.pushNamed(context, AppRoutes.kaderNotifikasi)` lalu `fetchNotifications(silent: true, force: true)` saat kembali.
   - **Role Bidan:** `isKader` bernilai `false`, sehingga tampilan header Bidan tetap 100% bersih tanpa ikon lonceng.
4. **Sinkronisasi Otomatis di `KaderMainNavigationScreen` ([kader_main_navigation_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/kader_main_navigation_screen.dart)):**
   - Tambahkan `WidgetsBindingObserver`:
     - `initState()` → `unawaited(KaderNotifikasiService().fetchNotifications(silent: true, force: true));`
     - `didChangeAppLifecycleState(AppLifecycleState.resumed)` → `unawaited(KaderNotifikasiService().fetchNotifications(silent: true));`
     - Saat perpindahan tab di `onTap` → `unawaited(KaderNotifikasiService().fetchNotifications(silent: true));` (dengan throttle internal 15 detik).
5. **Halaman Baru `KaderNotifikasiScreen` (`lib/features/kader/screens/notifikasi.dart`) & Widget (`lib/features/kader/widgets/kader_notifikasi_widgets.dart`):**
   - **Struktur Halaman:**
     - `Scaffold` dengan latar `const Color(0xFFFAF7F2)` + `MockupBackground()` (seragam dengan [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) milik Orang Tua).
     - `AppBar`: tombol kembali, judul `Notifikasi Penolakan`, dan tombol `Refresh`.
     - Subjudul singkat: *"Daftar pengukuran balita yang ditolak bidan. Silakan lakukan pengukuran ulang pada balita terkait."*
     - **Bar Ringkasan & Aksi Massal** (muncul jika daftar tidak kosong):
       - Kiri: jumlah total (`N notifikasi`) + pill status (`X Baru` bila ada unread pada kunjungan awal, atau `Terbaca`).
       - Kanan: tombol **`Hapus Semua`** (bg `#FFF1F2`, border `#FECDD3`, teks & ikon `#BE123C`).
     - **Daftar Kartu (`KaderRejectionNotifCard`):**
       - Warna latar `#FFF1F2` + border `#FECDD3` saat belum dibaca pada sesi kunjungan tersebut, atau putih + `#E2E8F0` bila sudah terbaca.
       - Ikon kiri kotak membulat (`Icons.block_rounded`, bg `#FFE4E6`, warna `#BE123C`).
       - Label `DITOLAK BIDAN` (+ titik merah unread bila baru) di kiri atas, tombol ikon tempat sampah (`Icons.delete_outline_rounded`, target sentuh `32×32`) di kanan atas.
       - Nama balita (`maxLines: 2`, `overflow: TextOverflow.ellipsis`), baris `NIK: <nik>`, dan baris meta bawah (ikon kalender + `tanggalPengukuran` di kiri, `createdAt` di kanan).
     - **Auto Mark-as-Read:** Saat `KaderNotifikasiScreen` selesai memuat data dan `unreadCount > 0`, catat `Set<String> _sessionUnreadIds` agar kader tetap bisa melihat penanda visual item mana yang baru pada kunjungan ini, sekaligus panggil `KaderNotifikasiService().markAllAsRead()` agar badge merah di header segera kembali ke `0` dan sinkron ke server.
     - **Empty State:** Ikon `Icons.notifications_off_outlined`, teks *"Tidak ada notifikasi"* dan *"Penolakan pengukuran dari bidan akan muncul di sini."*
     - **Error State:** Pesan ramah + tombol *"Coba Lagi"*.
6. **Dialog Konfirmasi Hapus Notifikasi (`KaderNotifDeleteConfirmDialog` — Model `ProfilConfirmSaveDialog`):**
   - Meniru tata letak, tipografi, dan proporsi [ProfilConfirmSaveDialog](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L851-L975):
     - `Dialog` putih `borderRadius: 20`, `maxWidth: 330`, padding `20/22/20/18`.
     - Ikon atas 48×48 (`borderRadius: 14`, bg `AppColors.primaryLight`, border `AppColors.primaryTint`, ikon `Icons.delete_outline_rounded`, warna `AppColors.primaryDark`).
     - **Mode Hapus Satuan:**
       - Judul: `Hapus Notifikasi Penolakan?`
       - Deskripsi: `Apakah Anda yakin ingin menghapus notifikasi penolakan untuk ` + **`[Nama Balita]`** + `? Notifikasi yang dihapus tidak dapat dikembalikan.`
       - Aksi: **`Batal`** (`#EFEAE3`) & **`Ya, Hapus`** (`AppColors.primaryDark`).
     - **Mode Hapus Semua:**
       - Judul: `Hapus Semua Notifikasi?`
       - Deskripsi: `Apakah Anda yakin ingin menghapus seluruh ` + **`[N] notifikasi penolakan`** + `? Semua notifikasi yang dihapus tidak dapat dikembalikan.`
       - Aksi: **`Batal`** (`#EFEAE3`) & **`Ya, Hapus Semua`** (`AppColors.primaryDark`).
     - **State Loading & Error Inline:** Saat tombol konfirmasi ditekan, dialog mengelola state `_isSubmitting = true` (menonaktifkan kedua tombol, mengunci `PopScope(canPop: !_isSubmitting)`, menampilkan spinner kecil). Bila server mengembalikan error, tampilkan kotak pesan error merah di dalam dialog agar user dapat mencoba ulang atau klik Batal.
7. **Integrasi `PushNotificationService` ([push_notification_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/service/push_notification_service.dart)):**
   - Pada `_handleForegroundMessage()`: bila `type == 'pengukuran_ditolak'`, panggil `unawaited(KaderNotifikasiService().fetchNotifications(silent: true, force: true))` agar badge lonceng segera bertambah.
   - Pada `handleNotificationTap()`: pastikan `type == 'pengukuran_ditolak'` untuk role `kader` membuka `AppRoutes.kaderNotifikasi`.

---

## 6. Daftar File yang Akan Dibuat & Diubah

### 6.1. Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `app/Services/KaderRejectionNotificationService.php` | **Baru** | Service terpusat untuk mencatat, membaca, menandai terbaca, menghapus satuan/semua notifikasi penolakan di cache `kader_rejection_notifications` + best-effort FCM push ke perangkat Kader. |
| 2 | `app/Http/Controllers/Api/KaderNotifikasiController.php` | **Baru** | REST API controller untuk `GET`, `POST /baca`, `DELETE /{notificationId}`, dan `DELETE /` notifikasi penolakan Kader. |
| 3 | [app/Http/Controllers/Api/BidanController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/BidanController.php) | **Edit** | Menambahkan action `destroyVerifikasi(int\|string $pengukuranId)` dengan guard status `terverifikasi` (422) & pencatatan notifikasi via service. |
| 4 | [app/Http/Controllers/Bidan/VerifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Bidan/VerifikasiController.php) | **Edit** | Refactor `destroy()` agar memakai `KaderRejectionNotificationService::recordRejection()` (sinkron 100% dengan API & memicu push ke mobile). |
| 5 | [app/Http/Controllers/Kader/NotifikasiController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/NotifikasiController.php) | **Edit** | Refactor `markAsRead()`, `destroy()`, dan `destroyAll()` agar memakai `KaderRejectionNotificationService`. |
| 6 | [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) | **Edit** | Mendaftarkan `DELETE /api/bidan/verifikasi/{pengukuranId}` (grup `role:bidan`) dan 4 route `/api/kader/notifikasi*` (grup `role:kader`). |
| 7 | `tests/Feature/Api/BidanVerifikasiRejectApiTest.php` | **Baru** | Feature test PHPUnit untuk penolakan pengukuran API (sukses, guard terverifikasi 422, 404, proteksi role 403 & guest 401, verifikasi entry cache). |
| 8 | `tests/Feature/Api/KaderNotifikasiApiTest.php` | **Baru** | Feature test PHPUnit untuk list, mark-as-read, hapus satuan, hapus terakhir clear cache, 404, hapus semua, proteksi role 403 & guest 401. |

### 6.2. Aplikasi Flutter Mobile (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [lib/core/config/api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) | **Edit** | Menambahkan URL endpoint `bidanVerifikasi`, `bidanVerifikasiById`, `kaderNotifikasi`, `kaderNotifikasiRead`, `kaderNotifikasiById`. |
| 2 | [lib/app/routes/app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart) | **Edit** | Menambahkan route `kaderNotifikasi = '/kader/notifikasi'` yang memetakan ke `KaderNotifikasiScreen`. |
| 3 | [lib/features/bidan/models/pemeriksaan_bidan.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/models/pemeriksaan_bidan.dart) | **Edit** | Menambahkan `PemeriksaanAksi` dan `PemeriksaanSheetResult`. |
| 4 | [lib/features/bidan/service/bidan_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/service/bidan_service.dart) | **Edit** | Menambahkan `BidanActionResult` dan `tolakPengukuran()` (`DELETE /api/bidan/verifikasi/{id}`) beserta sinkronisasi list lokal. |
| 5 | [lib/features/bidan/widgets/pemeriksaan_sheet.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/widgets/pemeriksaan_sheet.dart) | **Edit** | Menambahkan tombol tutup `×` di header, tombol `Tolak` di footer, dan `VerifikasiRejectConfirmDialog`. |
| 6 | [lib/features/bidan/screens/verifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/bidan/screens/verifikasi.dart) | **Edit** | Menangani hasil `PemeriksaanAksi.tolak`, panggilan `tolakPengukuran()`, `SnackBar` dinamis, dan `RefreshIndicator`. |
| 7 | `lib/features/kader/models/kader_rejection_notification.dart` | **Baru** | Model `KaderRejectionNotification` (`fromJson`, `copyWith`). |
| 8 | `lib/features/kader/service/kader_notifikasi_service.dart` | **Baru** | Singleton service HTTP + `ValueNotifier` untuk sinkronisasi badge dan daftar notifikasi Kader lintas tab. |
| 9 | `lib/features/kader/widgets/kader_notifikasi_widgets.dart` | **Baru** | Widget `KaderRejectionNotifCard`, `KaderNotifDeleteConfirmDialog` (model Profil Orang Tua), empty state, dan error state. |
| 10 | `lib/features/kader/screens/notifikasi.dart` | **Baru** | Halaman `KaderNotifikasiScreen` lengkap dengan pull-to-refresh, auto mark-as-read, hapus satuan, dan hapus semua. |
| 11 | [lib/features/kader/widgets/kader_header.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/widgets/kader_header.dart) | **Edit** | Menambahkan tombol lonceng + badge merah reaktif khusus untuk `role == 'kader'`. |
| 12 | [lib/features/kader/screens/kader_main_navigation_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/screens/kader_main_navigation_screen.dart) | **Edit** | Menambahkan `WidgetsBindingObserver` dan auto-refresh badge notifikasi saat masuk, resume, dan berpindah tab. |
| 13 | [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Memanggil `KaderNotifikasiService().clear()` pada `clearSession()`. |
| 14 | [lib/core/service/push_notification_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/service/push_notification_service.dart) | **Edit** | Refresh badge saat FCM `pengukuran_ditolak` diterima di foreground & routing deep-link ke `AppRoutes.kaderNotifikasi`. |
| 15 | `test/features/bidan/verifikasi_reject_test.dart` | **Baru** | Unit & widget test tombol tolak, dialog konfirmasi Bidan, pemanggilan API `DELETE`, dan proteksi overflow 360dp. |
| 16 | `test/features/kader/kader_notifikasi_test.dart` | **Baru** | Unit & widget test lonceng khusus Kader (tersembunyi di Bidan), daftar notifikasi, auto mark-as-read, dialog hapus satuan & hapus semua. |

---

## 7. Urutan Eksekusi Implementasi

1. **Fase 1 — Backend Laravel (`prevanta`):**
   - Buat `KaderRejectionNotificationService` dan refactor controller web (`Bidan\VerifikasiController` & `Kader\NotifikasiController`).
   - Implementasikan `Api\BidanController@destroyVerifikasi`, `Api\KaderNotifikasiController`, dan daftarkan route di `routes/api.php`.
   - Tulis & jalankan PHPUnit test (`NotifikasiControllerTest`, `BidanVerifikasiRejectApiTest`, `KaderNotifikasiApiTest`) serta `vendor/bin/pint --dirty`.
2. **Fase 2 — Mobile Role Bidan (`prevanta_mobile`):**
   - Perbarui `ApiConfig`, `PemeriksaanBidan`, `BidanService`, `PemeriksaanSheet` (tombol `Tolak` + `VerifikasiRejectConfirmDialog`), dan `VerifikasiScreen`.
3. **Fase 3 — Mobile Role Kader (`prevanta_mobile`):**
   - Buat model `KaderRejectionNotification`, `KaderNotifikasiService`, `KaderNotifikasiWidgets` (termasuk `KaderNotifDeleteConfirmDialog`), dan `KaderNotifikasiScreen`.
   - Hubungkan `AppRoutes`, `KaderHeader` (lonceng + badge khusus Kader), `KaderMainNavigationScreen`, `AuthService`, dan `PushNotificationService`.
4. **Fase 4 — Pengujian & Verifikasi Menyeluruh:**
   - Tulis & jalankan unit/widget test Flutter + `flutter analyze`.
   - Uji skenario lintas platform (Bidan Mobile → Kader Mobile & Web; Bidan Web → Kader Mobile).

---

## 8. Rencana Verifikasi & Pengujian

### 8.1. Automated Tests — Backend (`prevanta`)
- `php artisan test --compact tests/Feature/Http/Controllers/Kader/NotifikasiControllerTest.php` (memastikan 7 test web eksisting tetap hijau).
- `php artisan test --compact tests/Feature/Api/BidanVerifikasiRejectApiTest.php`:
  - Bidan dapat menolak pengukuran belum terverifikasi (`200`, record `pengukuran` terhapus, notifikasi masuk cache).
  - Pengukuran sudah `terverifikasi` ditolak dengan `422` dan data tidak terhapus.
  - ID tidak ditemukan mengembalikan `404`.
  - Role `kader` & `orang_tua` mendapat `403`; guest mendapat `401`.
- `php artisan test --compact tests/Feature/Api/KaderNotifikasiApiTest.php`:
  - `GET /api/kader/notifikasi` mengembalikan item aktif beserta `is_unread`, `total_count`, `unread_count` (item expired tersaring).
  - `POST /api/kader/notifikasi/baca` menandai seluruh item sebagai terbaca untuk user Kader terkait (`unread_count: 0`).
  - `DELETE /api/kader/notifikasi/{id}` menghapus 1 item, mengembalikan `remaining_count` & `unread_count`, menghapus key cache jika item terakhir, dan `404` bila ID tidak ada.
  - `DELETE /api/kader/notifikasi` menghapus seluruh notifikasi sekaligus.
  - Role `bidan` & `orang_tua` mendapat `403`; guest mendapat `401`.

### 8.2. Automated Tests — Mobile (`prevanta_mobile`)
- `flutter analyze` — 0 error dan 0 warning baru.
- `flutter test test/features/bidan/verifikasi_reject_test.dart`:
  - `PemeriksaanSheet` merender tombol `Tolak`, `Sahkan Data`, dan tombol tutup `×` tanpa *overflow* pada viewport `360x800`.
  - Menekan `Tolak` memunculkan `VerifikasiRejectConfirmDialog` dengan nama balita & tanggal ukur; menekan `Batal` menutup dialog tanpa menolak; menekan `Ya, Tolak` mengembalikan `PemeriksaanSheetResult.tolak()`.
- `flutter test test/features/kader/kader_notifikasi_test.dart`:
  - `KaderHeader` menampilkan ikon lonceng & badge unread saat user adalah `kader`, dan **tidak** menampilkan ikon lonceng saat user adalah `bidan`.
  - `KaderNotifikasiScreen` menampilkan daftar kartu penolakan, memicu `markAllAsRead`, membuka `KaderNotifDeleteConfirmDialog` (mode satuan & mode hapus semua), menghapus item dari list saat dikonfirmasi, dan menampilkan empty state ketika semua terhapus.

### 8.3. Checklist Uji Manual End-to-End (Cross-Platform)
1. **Bidan Mobile → Kader Mobile:** Login Bidan di Mobile → buka tab *Verifikasi* → buka sheet *Pemeriksaan & Pengesahan* → tap **Tolak** → tap **Ya, Tolak** → pastikan kartu hilang & `SnackBar` sukses muncul → login sebagai Kader di Mobile → pastikan badge merah `1` muncul di lonceng header → tap lonceng → pastikan nama balita, NIK, dan tanggal ukur sesuai & badge langsung hilang → coba hapus 1 notifikasi via pop-up konfirmasi → coba **Hapus Semua** saat ada >1 notifikasi.
2. **Bidan Web → Kader Mobile:** Tolak pengukuran dari browser Web Laravel → refresh/buka aplikasi Kader Mobile → pastikan notifikasi langsung tampil.
3. **Bidan Mobile → Kader Web:** Tolak pengukuran dari aplikasi Bidan Mobile → reload Web Kader → pastikan badge & dropdown notifikasi penolakan langsung menampilkan item tersebut.
4. **Pengukuran Ulang:** Setelah pengukuran ditolak Bidan, pastikan Kader dapat langsung mencatat pengukuran ulang untuk balita tersebut pada bulan yang sama.

---

## 9. Ringkasan Keputusan Terkunci (Hasil Konfirmasi User)

Seluruh **5 keputusan desain & perilaku** berikut telah dikonfirmasi dan dikunci sebagai acuan tunggal implementasi:

| No | Topik Keputusan | Pilihan Terkunci (Disetujui) |
| :--- | :--- | :--- |
| 1 | **Posisi Lonceng & Tampilan Notifikasi Kader** | **Opsi A (Halaman Penuh `/kader/notifikasi`):** Ikon lonceng notifikasi (+ badge merah unread) diletakkan di bagian header (`KaderHeader`) **di sebelah kiri avatar profil** khusus role `kader`. Saat diklik langsung menavigasi ke halaman penuh `KaderNotifikasiScreen` (konsisten dengan pola Orang Tua & nyaman untuk 10–30 item). |
| 2 | **Tata Letak Tombol `PemeriksaanSheet` (Bidan)** | **Opsi A:** Tombol tutup (`×`) di kanan atas header sheet + 2 tombol sejajar di footer (**`Tolak`** & **`Sahkan Data`**) — ergonomis & bebas *overflow* di layar `360dp`. |
| 3 | **Kolom Alasan Penolakan Bidan** | **Opsi A:** Tanpa kolom alasan penolakan — 100% sinkron dengan implementasi Web saat ini (menampilkan Nama Balita, NIK, Tanggal Pengukuran, dan Waktu Penolakan). |
| 4 | **Integrasi FCM Push Notification** | **Opsi A:** In-App REST API + **Best-Effort FCM Push** (heads-up Android non-blocking ke perangkat aktif milik Kader dengan deep-link ke `/kader/notifikasi`). |
| 5 | **Aksi pada Kartu Notifikasi Kader** | **Opsi A:** Kartu informatif + tombol hapus satuan (serta tombol **Hapus Semua** di header/bar ringkasan, keduanya memakai pop-up konfirmasi model Profil Orang Tua — identik dengan versi Web). |
