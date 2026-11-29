# Planning & Spesifikasi Teknis: Fitur Real-Time Push Notification, Reminder Acara Posyandu, & Suara Kustom (Version 1.1)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.1` *(Revisi komprehensif atas [Planning Notifikasi Push & Reminder Posyandu Mobile version 1.0.md](file:///d:/laragon/www/prevanta_mobile/docs/Planning%20Notifikasi%20Push%20%26%20Reminder%20Posyandu%20Mobile%20version%201.0.md))*  
> **Cakupan Implementasi Tahap Awal:** **100% Fokus Android** (`prevanta_mobile` Flutter + backend `prevanta` Laravel 13), dengan arsitektur kode Dart & payload backend yang tetap *platform-safe* untuk kesiapan iOS di fase lanjutan (membutuhkan macOS/Xcode).  
> Tidak ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

### Ringkasan Perubahan `v1.0 → v1.1`
1. **Siklus Hidup Pembatalan Jadwal (*Cancellation Lifecycle*):** Menambahkan **`SoftDeletes`** pada tabel `jadwal` agar audit log `event_type = 'cancelled'` tidak hilang oleh *cascade* dan kompatibel dengan cek duplikasi jadwal terbaru (commit `18f3c92`), menggunakan **DTO snapshot** pada `SendJadwalPushJob` agar bebas `ModelNotFoundException`, memasang trigger `destroy()` di Web & Mobile, serta menambahkan `cancelForJadwal(jadwalId)` + *Full Reconcile Sync* di Flutter.
2. **Operasional Queue Worker & Laravel Scheduler:** Merinci secara eksplisit konfigurasi `QUEUE_CONNECTION` (`sync` vs `database`), cara menjalankan `queue:work` & `schedule:work` di **Laragon lokal (Windows)**, arsitektur **Produksi (Supervisor / Cron)**, serta opsi pengujian `--dry-run`, `--date`, dan `--stage` pada command `jadwal:send-reminders`.
3. **Sinkronisasi *Diff & Reconcile* + Transparansi Batasan Offline (*Eventual Consistency*):** Menetapkan 4 titik sinkronisasi otomatis berbasis *signature* jadwal, TTL FCM hingga 72 jam untuk perubahan/pembatalan, *fresh fetch* saat notifikasi diketuk, serta dokumentasi jujur batasan kondisi 100% offline.
4. **Fokus Android Terlebih Dahulu:** Memindahkan seluruh konfigurasi native Xcode/iOS APNs keluar dari Fase 2 ke bagian terpisah **"Fase Lanjutan (iOS Readiness)"** agar eksekusi dan pengujian di Windows + Android Emulator/HP Fisik berjalan fokus dan tuntas.

---

## 1. Audit Kondisi Saat Ini & Analisis Kesenjangan (*Gap Analysis*)

Saat ini aplikasi Prevanta baru memiliki **tampilan notifikasi di dalam aplikasi (*in-app*)** berupa ikon lonceng dengan *badge* angka di Dashboard Orang Tua serta halaman daftar jadwal Posyandu. Orang tua belum mendapatkan pop-up sistem di HP saat aplikasi diminimize/ditutup seperti WhatsApp.

### 1.1. Audit Aplikasi Mobile Flutter (`d:\laragon\www\prevanta_mobile`)

| Komponen Mobile | Status Saat Ini | Temuan & Kesenjangan Teknis |
| :--- | :--- | :--- |
| [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) & [notifikasi_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/notifikasi_service.dart) | **In-App List Saja** | Hanya mengambil daftar jadwal via `GET /api/ortu/jadwal` saat layar dibuka manual. Tidak ada pop-up sistem, tidak ada penjadwalan pengingat, belum ada pengaturan suara/pengingat, dan belum mendukung *deep-link highlight* ke `jadwal_id` tertentu. |
| [anakku.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart) & [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart) | **Badge Statis** | `PrevantaAppBar` menampilkan angka `notifCount` dari API, tetapi belum memicu sinkronisasi *reconcile* pengingat lokal maupun dialog izin notifikasi Android 13+. |
| [pubspec.yaml](file:///d:/laragon/www/prevanta_mobile/pubspec.yaml) | **Belum Ada Plugin Notifikasi** | Belum memasang `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, dan `flutter_timezone` (SDK aktif: Flutter `3.47.1` / Dart `^3.13.1`). |
| [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts) & [android/settings.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/settings.gradle.kts) | **Belum Siap Notifikasi & FCM** | Belum mengaktifkan `isCoreLibraryDesugaringEnabled = true` (wajib untuk `flutter_local_notifications`), belum ada plugin `com.google.gms.google-services`, belum ada `google-services.json`, dan `applicationId` masih `com.example.prevanta_mobile` (AGP `9.1.0`, Gradle `9.3.1`). |
| [AndroidManifest.xml](file:///d:/laragon/www/prevanta_mobile/android/app/src/main/AndroidManifest.xml) | **Belum Ada Izin & Receiver** | Belum memiliki izin `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, metadata default channel FCM, maupun receiver *boot reschedule* untuk pengingat lokal. |
| `android/app/src/main/res/raw/` & `drawable/` | **Belum Ada Aset** | Belum terdapat file suara kustom (`.wav`), `keep.xml` (proteksi R8 *resource shrinking* saat build release), maupun ikon notifikasi monokrom (`ic_stat_prevanta`) untuk status bar Android. |
| [main.dart](file:///d:/laragon/www/prevanta_mobile/lib/main.dart), [app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart), & [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Belum Terintegrasi** | `main.dart` belum menginisialisasi Firebase & Notification Service; `MaterialApp` belum memiliki global `navigatorKey` maupun `WidgetsBindingObserver` untuk sinkronisasi saat resume; `login()` & `logout()` belum mendaftarkan/mencabut token FCM perangkat. |

### 1.2. Audit Backend Laravel (`d:\laragon\www\prevanta`)

| Komponen Backend | Status Saat Ini | Temuan & Kesenjangan Teknis |
| :--- | :--- | :--- |
| [create_jadwal_table.php](file:///d:/laragon/www/prevanta/database/migrations/2026_09_22_171035_create_jadwal_table.php) & [Jadwal.php](file:///d:/laragon/www/prevanta/app/Models/Jadwal.php) | **Hard Delete & Tanpa Kolom Jam** | Tabel `jadwal` memakai **hard delete** (`$jadwal->delete()`) tanpa `SoftDeletes` sehingga tidak aman untuk audit log pembatalan & queue async. Selain itu belum ada kolom jam acara (`'08.00 - 11.30 WIB'` di [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L123) masih di-*hardcode*). |
| [Api/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/JadwalController.php) & [Kader/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/JadwalController.php) | **Belum Ada Trigger Push (`store`/`update`/`destroy`)** | Belum memicu notifikasi saat jadwal ditambah, diubah, ataupun dihapus/dibatalkan. *(Catatan sinkronisasi: commit `18f3c92` menambahkan validasi duplikat di Web `Kader\JadwalController::store()` — penggunaan `SoftDeletes` pada `Jadwal` memastikan jadwal yang pernah dibatalkan tidak menghalangi pembuatan ulang jadwal baru di tanggal yang sama).* |
| [.env.example](file:///d:/laragon/www/prevanta/.env.example) & [routes/console.php](file:///d:/laragon/www/prevanta/routes/console.php) | **Queue `database` Tanpa Operasional Worker/Reminder** | `QUEUE_CONNECTION=database` sudah aktif di `.env.example`, namun belum ada job pengiriman push, command reminder terjadwal, maupun panduan operasional worker/scheduler untuk lokal Laragon dan produksi. |
| [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) & [composer.json](file:///d:/laragon/www/prevanta/composer.json) | **Belum Ada Endpoint Token & FCM** | Belum ada tabel `user_device_tokens` & `jadwal_notification_logs`, dan belum ada client FCM HTTP v1 yang kompatibel Laravel 13.17 + PHP 8.5. |

---

## 2. Arsitektur Solusi: Hybrid Real-Time Push (FCM HTTP v1) + Local Scheduled Reminder

Agar Prevanta memiliki pengalaman pop-up **real-time seperti WhatsApp** sekaligus **handal sebagai pengingat acara Posyandu saat sinyal tidak stabil**, arsitektur yang dipilih adalah **Hybrid (FCM HTTP v1 + Local Scheduled Notifications)**.

### 2.1. Perbandingan Pendekatan Arsitektur

| Pendekatan | Real-Time saat App Ditutup (ala WhatsApp)? | Tetap Bunyi Saat HP Offline di Hari-H? | Suara Kustom? | Rekomendasi |
| :--- | :---: | :---: | :---: | :--- |
| Polling API Berkala | Tidak (boros baterai & dimatikan OS) | Tidak | Ya | Tidak disarankan |
| Local Notification Saja | Tidak (baru tahu jadwal baru setelah buka app) | Ya | Ya | Kurang untuk skenario real-time |
| FCM Push Saja | Ya (hitungan detik) | Tidak (jika pagi Hari-H tidak ada sinyal/kuota) | Ya | Bagus, tapi rawan saat offline |
| **Hybrid: FCM HTTP v1 + Local Scheduled** | **Ya (hitungan detik seperti WhatsApp)** | **Ya (dijadwalkan lokal di perangkat)** | **Ya (Multi-Channel Android)** | **Dipilih (Standar Produksi)** |

### 2.2. Pembagian Peran Dua Pilar & Pencegahan Notifikasi Ganda

1. **Pilar 1 — Real-Time Push via Firebase Cloud Messaging (FCM HTTP v1):**
   - **Pemicu Instan (Real-Time):** Saat Kader **menambah (`store`)**, **mengubah (`update`)**, atau **membatalkan/menghapus (`destroy`)** jadwal — dari **Web maupun Mobile** — Laravel langsung mengirim push notification via **FCM HTTP v1** ke seluruh perangkat Orang Tua aktif.
   - **Pemicu Terjadwal (Server Backup):** Command `php artisan jadwal:send-reminders` berjalan melalui Laravel Scheduler untuk mengirim pengingat H-3 (`08:00`), H-1 (`19:00`), dan Hari-H (`06:30`) WIB ke perangkat yang jarang membuka aplikasi.
   - **Implementasi `FcmHttpV1Service` Zero-Dependency:** Menggunakan fungsi standar PHP `openssl_sign` (RS256 JWT untuk Google Service Account) + Laravel `Cache` (cache OAuth2 token 55 menit) + Laravel `Http::withToken()->post()` ke `https://fcm.googleapis.com/v1/projects/{project_id}/messages:send`. **Nol konflik Composer** di Laravel 13.17 / PHP 8.5, mudah diuji dengan `Http::fake()`, dan **langsung bekerja dari Laragon lokal** tanpa perlu domain publik atau *ngrok*.
2. **Pilar 2 — Local Scheduled Reminder (`flutter_local_notifications` + `timezone`):**
   - Menjadwalkan pengingat lokal (`zonedSchedule`) berbasis zona waktu `Asia/Jakarta` (atau zona waktu lokal HP via `flutter_timezone`) untuk H-3, H-1, dan Hari-H.
   - Tetap aktif setelah HP restart (`RECEIVE_BOOT_COMPLETED`) dan tetap berbunyi walau HP sedang offline di pagi Hari-H.
3. **Strategi Anti-Dobel (*Deterministic ID & Deduplication*):**
   - Penomoran ID deterministik: `notifId = (jadwalId * 10) + stageCode`:
     - `0` = Event Real-Time (`jadwal_baru` / `jadwal_diubah` / `jadwal_cancelled`)
     - `1` = Reminder H-3 (`08:00 WIB`)
     - `2` = Reminder H-1 Malam (`19:00 WIB`)
     - `3` = Reminder Hari-H Pagi (`06:30 WIB` atau 2 jam sebelum jam mulai)
   - Di **Backend**, tabel `jadwal_notification_logs` memakai *unique key* `(jadwal_id, event_type, scheduled_for_date)` sehingga tidak pernah mengirim pengingat ganda.
   - Di **Mobile**, ketika FCM reminder (`stageCode` 1/2/3) masuk, ia menggunakan `notifId` yang sama (membatalkan/mengganti jadwal lokal yang identik) dan menyimpan `shown_notif_keys` di `SharedPreferences`.

### 2.3. Penanganan Pembatalan Jadwal (*Cancellation Lifecycle*) — Detail Penuh

Untuk menjamin jadwal yang dibatalkan Kader **tidak menimbulkan error queue di backend** dan **tidak meninggalkan pengingat lokal palsu di HP Orang Tua**, mekanisme pembatalan dikunci sebagai berikut:

1. **Sisi Backend (`prevanta`):**
   - **Soft Delete pada `jadwal`:** Menambahkan kolom `deleted_at` (`SoftDeletes`) ke tabel `jadwal` dan trait `SoftDeletes` pada [Jadwal.php](file:///d:/laragon/www/prevanta/app/Models/Jadwal.php).
     - *Dampak positif:* Seluruh query read lama (`AnakkuController`, `Api\JadwalController`, `Kader\JadwalController`) serta cek duplikasi nama+tanggal (commit `18f3c92`) **otomatis mengabaikan jadwal yang dibatalkan**, sementara relasi FK di `jadwal_notification_logs` tetap valid dan tidak terhapus oleh `ON DELETE CASCADE`!
   - **DTO Snapshot pada `SendJadwalPushJob`:** Job **tidak menerima instance model Eloquent `Jadwal`**, melainkan *plain array* / DTO (`JadwalNotificationPayload`: `jadwal_id`, `event_type`, `jenis_kegiatan`, `tanggal`, `waktu_label`, `lokasi`, `scheduled_for_date`). Dengan begitu, job tetap 100% aman dari `ModelNotFoundException` walaupun dijalankan secara *asynchronous* oleh Queue Worker setelah jadwal di-soft-delete.
   - **Audit Log `cancelled`:** `jadwal_notification_logs` mencatat `event_type = 'cancelled'` lengkap dengan `sent_count`, `failed_count`, dan `sent_at`.
   - **Trigger di 2 Titik:** Baik `Api\JadwalController@destroy` (Mobile) maupun `Kader\JadwalController@destroy` (Web) memanggil `JadwalNotificationService::notifyJadwalCancelled($jadwal)` tepat setelah `$jadwal->delete()`.
2. **Sisi Mobile (`prevanta_mobile`):**
   - **Pembatalan Real-Time (Saat HP Online):**
     - Payload FCM `type: "jadwal_cancelled"` berisi `jadwal_id`.
     - Saat app di **Foreground** (`onMessage`): tampilkan pop-up pemberitahuan pembatalan **dan langsung panggil `LocalReminderService.cancelForJadwal(jadwalId)`** (membatalkan `jadwalId*10+1`, `+2`, `+3` + menghapus dari daftar `scheduled_jadwal_map`).
     - Saat app di **Background / Terminated**: OS Android langsung memunculkan pop-up *"Jadwal Posyandu Dibatalkan"* dengan suara kustom. *(Catatan teknis Android: pada state terminated, payload `notification+data` tidak selalu langsung mengeksekusi Dart background isolate sebelum user mengetuk notifikasi — oleh karena itu, pembersihan pengingat lokal juga dijamin melalui Full Reconcile Sync di bawah ini).*
   - **Pembatalan Pasca-Offline (*Full Reconcile Sync*):**
     - Begitu app dibuka, di-resume, di-*refresh*, atau saat pop-up pembatalan diketuk, `LocalReminderService.syncWithActiveSchedules(activeList)` membandingkan daftar ID jadwal aktif terbaru dari `GET /api/ortu/jadwal` dengan map `scheduled_jadwal_map` lokal → **setiap `jadwal_id` yang sudah hilang dari server otomatis dibatalkan (`cancelForJadwal`)!**

### 2.4. Diagram Arsitektur End-to-End

```mermaid
flowchart TD
    subgraph KaderLayer["Aksi Kader (Web & Mobile)"]
        KaderWeb["Web Prevanta\nKader/JadwalController\n(store / destroy)"]
        KaderMob["Mobile Prevanta\nApi/JadwalController\n(store / update / destroy)"]
    end

    subgraph BackendLaravel["Backend Laravel 13 (d:/laragon/www/prevanta)"]
        DB[("MySQL Database\n- jadwal (+ waktu + deleted_at)\n- user_device_tokens\n- jadwal_notification_logs")]
        Sched["Laravel Scheduler\nphp artisan jadwal:send-reminders\n(06:30, 08:00, 19:00 WIB)"]
        NotifSvc["JadwalNotificationService\n(Filter Role orang_tua,\nDTO Snapshot & Anti-Duplikat)"]
        Queue["SendJadwalPushJob\n(Queue Worker / Sync Dev)"]
        FcmSvc["FcmHttpV1Service\n(OAuth2 JWT RS256 +\nCache Token 55 mnt)"]
    end

    GoogleFCM["Google FCM HTTP v1 API\n(Android Priority HIGH)"]

    subgraph MobileOrtu["Aplikasi Mobile Orang Tua — Fokus Android (prevanta_mobile)"]
        FCMClient["FirebaseMessaging\n(Token Sync, onMessage,\nOpenedApp & InitialMessage)"]
        LocalSvc["LocalReminderService\n(Diff & Reconcile Sync,\nzonedSchedule & cancelForJadwal)"]
        Channels["Android Notification Channels\n(Importance.max + Custom Sound\nres/raw/prevanta_chime.wav)"]
        Popup["Pop-Up Heads-Up Banner\n+ Lock Screen + Suara Kustom\n(Foreground / Background / Terminated)"]
        NotifUI["NotifikasiScreen + Highlight\n& Pengaturan Suara/Pengingat"]
    end

    KaderWeb -- "Tambah / Batal (SoftDelete)" --> DB
    KaderMob -- "POST/PUT/DELETE /api/kader/jadwal" --> DB
    KaderWeb --> NotifSvc
    KaderMob --> NotifSvc
    Sched --> NotifSvc
    NotifSvc <--> DB
    NotifSvc --> Queue
    Queue --> FcmSvc
    FcmSvc -- "HTTPS POST v1/messages:send" --> GoogleFCM

    GoogleFCM -- "Real-Time Push (< 3 dtk)" --> FCMClient
    FCMClient -- "Foreground / Cancel / Sync" --> LocalSvc
    FCMClient -- "Background / Terminated (OS)" --> Channels
    LocalSvc -- "Offline-Safe H-3 / H-1 / Hari-H" --> Channels
    Channels --> Popup
    Popup -- "Ketuk Pop-Up (Fresh Fetch + Deep Link)" --> NotifUI
    NotifUI -- "POST/PATCH /api/device-tokens" --> DB
```

### 2.5. Strategi Sinkronisasi *Diff & Reconcile* & Batasan Kondisi Offline (*Eventual Consistency*)

Notifikasi lokal hanya mengetahui snapshot data terakhir yang berhasil disinkronkan perangkat. Misalnya, jika HP orang tua sudah menjadwalkan pengingat untuk 10 Desember lalu Kader menggeser acara ke 12 Desember **sementara HP orang tua dalam kondisi 100% offline terus-menerus hingga 10 Desember**, maka pengingat lokal lama (10 Desember) masih berpotensi berbunyi karena perangkat belum pernah menerima pembaruan.

**4 Lapisan Mitigasi yang Diterapkan di `v1.1`:**
1. **Sinkronisasi *Diff & Reschedule* Berbasis *Signature* Jadwal:**
   - Aplikasi menyimpan map lokal di `SharedPreferences`: `scheduled_jadwal_map = { "<jadwalId>": "<tanggal>|<waktuMulai>|<lokasi>|<jenisKegiatan>" }`.
   - Saat sinkronisasi (`syncWithActiveSchedules`):
     - `jadwalId` ada di lokal tetapi **tidak ada** di respons server → `cancelForJadwal(id)` (termasuk jadwal yang dibatalkan/dihapus atau sudah lewat).
     - `jadwalId` ada di keduanya tetapi **signature berubah** → `cancelForJadwal(id)` lalu jadwalkan ulang sesuai data terbaru.
     - `jadwalId` **baru** → jadwalkan slot H-3, H-1, Hari-H sesuai preferensi user.
     - `signature` **sama** → tidak perlu tulis ulang alarm OS (hemat baterai).
2. **4 Titik Pemicu Sinkronisasi Otomatis:**
   - **(a)** Segera setelah `login()` / `restoreSession()` berhasil (role `orang_tua`).
   - **(b)** Setiap kali `AnakkuScreen` atau `NotifikasiScreen` dimuat dan saat *pull-to-refresh*.
   - **(c)** Saat aplikasi kembali ke layar depan (`WidgetsBindingObserver` → `AppLifecycleState.resumed`, diberi *throttle* minimal jeda **15 menit** agar tidak membebani server).
   - **(d)** Saat perangkat menerima push FCM `jadwal_baru`, `jadwal_diubah`, atau `jadwal_cancelled` (saat foreground atau saat notifikasi diketuk).
3. **TTL FCM Panjang untuk Perubahan & Pembatalan:**
   - Event `jadwal_diubah` & `jadwal_cancelled` menggunakan `android.ttl = "259200s"` (**72 jam**), sehingga jika HP orang tua offline selama 1–2 hari lalu baru terhubung Wi-Fi/kuota, server Google FCM akan segera mendorong pesan perubahan/pembatalan tersebut.
4. **Verifikasi Segar Saat Diketuk (*Tap-to-Verify*):**
   - Setiap kali pengguna mengetuk pop-up notifikasi (baik push maupun lokal), `NotifikasiScreen` otomatis melakukan *fresh fetch* `GET /api/ortu/jadwal`. Jika `highlightJadwalId` ternyata sudah tidak ditemukan di daftar aktif (karena baru dibatalkan saat HP offline), layar menampilkan banner info ramah: *"Jadwal ini telah diperbarui atau dibatalkan oleh Kader. Berikut daftar jadwal Posyandu terbaru."*

> [!NOTE]
> **Known Limitation & Roadmap Opsional (`v1.2`):** Apabila suatu saat dibutuhkan sinkronisasi berkala di latar belakang walaupun pengguna sama sekali tidak membuka aplikasi berhari-hari, dapat ditambahkan plugin `workmanager` (eksekusi 1× per 12 jam saat perangkat terhubung jaringan) sebagai peningkatan opsional tanpa mengubah arsitektur inti `v1.1`.

---

## 3. Desain Pengalaman Pengguna (UX), Heads-Up Pop-Up, & Suara Kustom

### 3.1. Katalog Pemicu & Format Pesan Pop-Up Posyandu

Seluruh isi notifikasi dirancang ramah orang tua, memakai **`BigTextStyleInformation`** di Android agar detail lokasi & catatan tidak terpotong, dan **tidak pernah mencantumkan data medis sensitif anak** (NIK/Z-Score/status stunting) di *lock screen*.

| Kode Event | Waktu Pemicu | Judul Pop-Up | Isi Pesan (*Body*) |
| :--- | :--- | :--- | :--- |
| `jadwal_baru` | **Real-Time** (saat Kader `store` jadwal) | `Jadwal Posyandu Baru` | `{jenis_kegiatan} akan diadakan pada {tanggal_label}, pukul {waktu_label} di {lokasi}. Yuk, catat tanggalnya!` |
| `jadwal_diubah` | **Real-Time** (saat Kader `update` jadwal) | `Perubahan Jadwal Posyandu` | `Jadwal {jenis_kegiatan} diperbarui menjadi {tanggal_label}, pukul {waktu_label} di {lokasi}.` |
| `jadwal_cancelled` | **Real-Time** (saat Kader `destroy` / batalkan) | `Jadwal Posyandu Dibatalkan` | `Kegiatan {jenis_kegiatan} pada {tanggal_label} di {lokasi} dibatalkan oleh Kader. Pengingat otomatis telah dihapus.` |
| `reminder_h3` | **H-3** pukul `08:00 WIB` | `3 Hari Lagi: Jadwal Posyandu` | `Jangan lupa, {jenis_kegiatan} di {lokasi} pada {tanggal_label} ({waktu_label}).` |
| `reminder_h1` | **H-1** pukul `19:00 WIB` *(malam sebelumnya)* | `Besok Ada Acara Posyandu!` | `Besok {tanggal_label} pukul {waktu_label} ada {jenis_kegiatan} di {lokasi}. Jangan lupa siapkan buku KMS ya, Bunda!` |
| `reminder_hari_h` | **Hari-H** pukul `06:30 WIB` *(atau 2 jam sebelum mulai)* | `Hari Ini: Waktunya ke Posyandu!` | `{jenis_kegiatan} dimulai pukul {waktu_label} di {lokasi}. Yuk, ajak si kecil untuk pantau tumbuh kembangnya!` |

### 3.2. Perilaku Heads-Up Pop-Up (Ala WhatsApp) pada Android

| Kondisi Aplikasi Saat Notifikasi Masuk | Mekanisme Teknis Android |
| :--- | :--- |
| **1. Foreground** *(App sedang terbuka)* | Listener `FirebaseMessaging.onMessage` memanggil `flutter_local_notifications.show()` ke channel `Importance.max` + `Priority.high` agar pop-up tetap melayang dari atas layar (sekaligus menjalankan `sync` / `cancelForJadwal`). |
| **2. Background** *(App diminimize / buka WA lain)* | OS Android otomatis menampilkan heads-up pop-up berdasarkan `android.notification.channel_id` (`Importance.max`) & `sound` dari payload FCM. |
| **3. Terminated** *(App ditutup / *swipe away*)* | Google Play Services + OS Android tetap menampilkan heads-up pop-up & suara kustom di *lock screen*. Saat diketuk, `getInitialMessage()` mengarahkan langsung ke `NotifikasiScreen` dengan *fresh fetch*. |

### 3.3. Spesifikasi Teknis Suara Notifikasi Kustom (Android Multi-Channel)

1. **Karakter & Format Audio:**
   - **Karakter:** Nada *chime* / lonceng lembut yang hangat, terdengar jelas, tidak mengagetkan bayi tidur.
   - **Format & Ukuran:** **`.wav` (16-bit PCM)**, durasi **2–4 detik**, ukuran **`< 100 KB`** (format `.wav` juga langsung siap dipakai untuk iOS APNs di fase lanjutan tanpa perlu konversi).
   - **Penamaan Wajib:** Huruf kecil & *underscore* saja: `prevanta_chime.wav` *(default)* dan `prevanta_melody.wav`.
2. **Pola Multi-Channel Android (Solusi Penguncian Channel Android 8+ / API 26+):**
   > [!WARNING]
   > Pada Android 8+, properti **suara & tingkat kepentingan (*importance*) sebuah Notification Channel terkunci oleh OS** setelah pertama kali dibuat. Oleh karena itu, setiap pilihan preset suara dipetakan ke **Channel ID terpisah**:

   | Preset Pilihan User | Android Channel ID | Resource Android (`res/raw/`) | Importance & Pop-Up |
   | :--- | :--- | :--- | :--- |
   | **Lonceng Lembut Prevanta** *(Default)* | `prevanta_posyandu_chime_v1` | `prevanta_chime` *(tanpa ekstensi)* | `Importance.max` + Getar + Banner |
   | **Melodi Posyandu** | `prevanta_posyandu_melody_v1` | `prevanta_melody` *(tanpa ekstensi)* | `Importance.max` + Getar + Banner |
   | **Nada Standar HP** | `prevanta_posyandu_default_v1` | *(System default notification sound)* | `Importance.max` + Getar + Banner |

3. **Proteksi Build Release (`keep.xml`):**
   - Wajib menambahkan `android/app/src/main/res/raw/keep.xml` (`tools:keep="@raw/prevanta_chime,@raw/prevanta_melody"`) agar Gradle R8 *resource shrinking* tidak menghapus file audio pada build *release*.
4. **Ikon Status Bar Monokrom (`ic_stat_prevanta`):**
   - Siluet putih latar transparan di `android/app/src/main/res/drawable/ic_stat_prevanta.png` dengan warna aksen `AppColors.primaryDark` (`#A63A55`).

### 3.4. Penyempurnaan UI Mobile (Selaras Tema Prevanta Existing)

Desain halaman [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) yang sudah dibuat rekan tim **dipertahankan penuh** dan dilengkapi:

1. **Soft Permission Pre-Prompt Dialog:** Muncul satu kali setelah Orang Tua login pertama kali di Dashboard (`AnakkuScreen`) menjelaskan manfaat pengingat Posyandu sebelum memanggil dialog izin sistem Android 13+.
2. **Pengaturan Pengingat & Suara Kustom (`notifikasi_settings_sheet.dart`):** Diakses dari ikon `Icons.tune_rounded` pada `AppBar` `NotifikasiScreen` (dan pintasan di `ProfilOrangTuaScreen`):
   - Status izin notifikasi OS (+ tombol buka Pengaturan Sistem HP bila sebelumnya ditolak).
   - Toggle pengingat: *Jadwal Baru/Perubahan/Pembatalan (Real-Time)*, *H-3 (08:00)*, *H-1 Malam (19:00)*, *Hari-H Pagi (06:30)*.
   - Pemilih **Suara Notifikasi Kustom** (3 preset) + tombol **`Tes Pop-Up & Suara`** untuk pratinjau langsung.
   - Info ringkas anti-tertunda untuk mode hemat baterai HP Xiaomi/Oppo/Vivo.
3. **Highlight Kartu Jadwal & Info Pembatalan:** Saat dibuka dari ketukan pop-up (`highlightJadwalId`), kartu jadwal disorot otomatis; jika jadwal tersebut ternyata sudah dibatalkan, tampil banner pemberitahuan di bagian atas daftar.

---

## 4. Desain Database, Kontrak REST API, & Operasional Backend (`prevanta`)

### 4.1. Skema Migrasi Database Baru

1. **Tabel `user_device_tokens`:** `id`, `users_id` (FK → `users.id` cascade), `fcm_token` (`string(255)` `unique`), `platform` (`android`/`ios`/`web`), `device_name`, `preferred_sound` (default `'prevanta_chime'`), `reminder_preferences` (`json`), `is_active` (`boolean` default `true`), `last_used_at`, `timestamps`.
2. **Tabel `jadwal_notification_logs`:** `id`, `jadwal_id` (FK → `jadwal.id` cascade), `event_type` (`created`, `updated`, `cancelled`, `reminder_h3`, `reminder_h1`, `reminder_hari_h`), `scheduled_for_date` (`date`), `sent_count`, `failed_count`, `sent_at` — dengan **unique composite** `(jadwal_id, event_type, scheduled_for_date)`.
3. **Migrasi `add_soft_deletes_and_waktu_to_jadwal_table`:**
   - Menambahkan `$table->softDeletes()` (`deleted_at`) pada tabel `jadwal` agar pembatalan aman terhadap audit log & queue async.
   - *(Opsional — direkomendasikan)* Menambahkan `waktu_mulai` (`time`, nullable, default `'08:00:00'`) dan `waktu_selesai` (`time`, nullable, default `'11:30:00'`) menggantikan *hardcode* `'08.00 - 11.30 WIB'` di [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L123).

### 4.2. Kontrak Endpoint REST API Baru ([routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php))

| Method & URL | Middleware | Fungsi |
| :--- | :--- | :--- |
| `POST /api/device-tokens` | `auth:sanctum` | Registrasi / *upsert* `fcm_token`, `platform`, `device_name`, `preferred_sound`, & `reminder_preferences`. |
| `PATCH /api/device-tokens/preferences` | `auth:sanctum` | Perbarui pilihan suara kustom & toggle pengingat perangkat aktif. |
| `DELETE /api/device-tokens` | `auth:sanctum` | Cabut/nonaktifkan `fcm_token` saat **Logout** agar HP tidak menerima notifikasi akun lama. |
| `POST /api/ortu/notifikasi/test` | `auth:sanctum`, `role:orang_tua`, `throttle:5,1` | Mengirim 1 push test FCM ke perangkat user yang sedang login untuk uji jalur end-to-end Laravel → FCM → HP. |

### 4.3. Contoh Payload FCM HTTP v1 (Real-Time, Reminder, & Pembatalan)

```json
{
  "message": {
    "token": "<USER_DEVICE_FCM_TOKEN>",
    "notification": {
      "title": "Jadwal Posyandu Dibatalkan",
      "body": "Kegiatan Bulan Imunisasi & Pembagian Vitamin A pada Kamis, 3 Desember 2026 di Puskesmas Pembantu Sukamaju dibatalkan oleh Kader."
    },
    "data": {
      "type": "jadwal_cancelled",
      "jadwal_id": "12",
      "notif_id": "120",
      "notif_key": "jadwal_12_cancelled_2026-11-30",
      "route": "/ortu/notifikasi",
      "jenis_kegiatan": "Bulan Imunisasi & Pembagian Vitamin A",
      "tanggal": "2026-12-03",
      "waktu_label": "08.00 - 11.30 WIB",
      "lokasi": "Puskesmas Pembantu Sukamaju"
    },
    "android": {
      "priority": "HIGH",
      "ttl": "259200s",
      "notification": {
        "channel_id": "prevanta_posyandu_chime_v1",
        "sound": "prevanta_chime",
        "icon": "ic_stat_prevanta",
        "color": "#A63A55",
        "click_action": "FLUTTER_NOTIFICATION_CLICK",
        "default_vibrate_timings": true
      }
    }
  }
}
```
*(Catatan: Payload `apns` ringan tetap disertakan secara kondisional bila `platform === 'ios'` untuk kesiapan masa depan.)*

### 4.4. Konfigurasi `.env` & Keamanan Kredensial Backend

```env
# Konfigurasi Firebase Cloud Messaging HTTP v1 (Prevanta)
FCM_ENABLED=true
FCM_PROJECT_ID=prevanta-posyandu-xxxxx
FCM_CREDENTIALS_PATH=storage/app/firebase/service-account.json
# Untuk dev lokal cepat bisa pakai 'sync', untuk async/produksi gunakan 'database'
FCM_QUEUE_CONNECTION=sync
```

> [!CAUTION]
> File `storage/app/firebase/service-account.json` berisi *private key* Google Cloud — **wajib masuk `.gitignore`** dan tidak pernah di-*commit* ke Git.

### 4.5. Operasional Laravel Queue Worker & Scheduler (Lokal Laragon vs Produksi)

Karena [.env.example](file:///d:/laragon/www/prevanta/.env.example#L38) memakai `QUEUE_CONNECTION=database`, dua proses backend berikut **harus dibedakan dan dioperasikan dengan benar** agar notifikasi tidak pernah tertahan diam di tabel `jobs`:

| Komponen | Mode Development Lokal (Laragon / Windows) | Mode Produksi (VPS / Shared Hosting) |
| :--- | :--- | :--- |
| **1. Queue Worker** *(memproses `SendJadwalPushJob`)* | **Opsi A (Paling Praktis saat Dev):** Set `FCM_QUEUE_CONNECTION=sync` di `.env` lokal → push langsung terkirim saat itu juga tanpa perlu terminal worker tambahan.<br>**Opsi B (Uji Async Sesungguhnya):** Set `FCM_QUEUE_CONNECTION=database` lalu jalankan terminal terpisah:<br>`php artisan queue:work --queue=notifications,default --tries=3 --backoff=10` | **VPS (Ubuntu/Linux):** Wajib dijalankan lewat **Supervisor** (`numprocs=1`, `autorestart=true`, `tries=3`, `timeout=60`).<br>**Shared Hosting (cPanel):** Jalankan via Cron tiap menit:<br>`php artisan queue:work --stop-when-empty --tries=3 --max-time=50`<br>Pantau kegagalan di tabel `failed_jobs`. |
| **2. Laravel Scheduler** *(menjalankan `jadwal:send-reminders`)* | **Uji Manual Instan (Tanpa Menunggu Jam):**<br>`php artisan jadwal:send-reminders --dry-run --date=2026-12-03 --stage=h1`<br>`php artisan jadwal:send-reminders --date=2026-12-03 --stage=h1`<br>**Simulasi Berjalan Terus:**<br>`php artisan schedule:work` | Tambahkan 1 baris Cron sistem setiap menit:<br>`* * * * * cd /path/to/prevanta && php artisan schedule:run >> /dev/null 2>&1`<br>Terdaftar di [routes/console.php](file:///d:/laragon/www/prevanta/routes/console.php) pada jam `06:30`, `08:00`, dan `19:00` WIB (`Asia/Jakarta`) dengan `->withoutOverlapping()`. |

---

## 5. Konfigurasi Native Platform, Dependency, & Fokus Android

### 5.1. Penambahan Dependency `pubspec.yaml` (`prevanta_mobile`)

```yaml
dependencies:
  firebase_core: ^5.1.0                # Inisialisasi Firebase
  firebase_messaging: ^17.0.0          # Penerima Real-Time Push FCM
  flutter_local_notifications: ^18.0.0 # Pop-up Foreground, Channel Suara Kustom, & Reminder Lokal
  timezone: ^0.10.0                    # Perhitungan TZDateTime akurat (Asia/Jakarta)
  flutter_timezone: ^4.1.0             # Deteksi zona waktu perangkat
```
*(Saat Fase 2 dieksekusi, pasang dengan `flutter pub add` agar resolver Dart `3.13.1` memilih patch stabil terbaru yang saling kompatibel.)*

### 5.2. Scope Utama `v1.0` — Konfigurasi Native Android (`android/`)

1. **`applicationId` (Keputusan Sebelum Setup Firebase):**
   - Saat ini [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts#L19) memakai `com.example.prevanta_mobile`. Putuskan apakah tetap dipakai atau diganti (mis. `id.prevanta.mobile`) **sebelum** mengunduh `google-services.json`.
2. **Gradle Kotlin DSL (`android/settings.gradle.kts` & `android/app/build.gradle.kts`):**
   - Plugin `id("com.google.gms.google-services")` kompatibel AGP `9.1.0`.
   - Aktifkan `isCoreLibraryDesugaringEnabled = true` + `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`.
3. **`AndroidManifest.xml`:**
   - Izin `INTERNET`, `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`.
   - `<meta-data>` default FCM channel (`prevanta_posyandu_chime_v1`), default icon (`ic_stat_prevanta`), default color (`#A63A55`).
   - `<receiver>` `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver` dari `flutter_local_notifications`.
   - Penjadwalan lokal memakai `AndroidScheduleMode.inexactAllowWhileIdle` (bebas kendala penolakan izin `SCHEDULE_EXACT_ALARM` Android 14+ & Google Play).
4. **Aset Native Android:**
   - `android/app/google-services.json`
   - `android/app/src/main/res/raw/prevanta_chime.wav` & `prevanta_melody.wav`
   - `android/app/src/main/res/raw/keep.xml`
   - `android/app/src/main/res/drawable/ic_stat_prevanta.png`
5. **Syarat Emulator / Perangkat Uji:**
   - Local notification bekerja di semua emulator, tetapi **FCM real-time membutuhkan Android Emulator ber-image Google Play / Google APIs atau HP Android fisik** dengan akses internet.

### 5.3. Fase Lanjutan (iOS Readiness — Dikerjakan Setelah Android Stabil & Membutuhkan macOS/Xcode)

Seluruh lapisan kode Dart (`LocalReminderService`, `PushNotificationService`) tetap ditulis *platform-safe* (`defaultTargetPlatform` guard) agar tidak error bila dikompilasi untuk iOS. Konfigurasi native iOS berikut **sengaja dipisahkan ke fase lanjutan** agar tidak menghambat pengerjaan di Windows:
- Mendaftarkan iOS App di Firebase Console & menambahkan `ios/Runner/GoogleService-Info.plist`.
- Mengunggah **APNs Authentication Key (`.p8`)** dari Apple Developer Account ke Firebase Console.
- Mengaktifkan capability *Push Notifications* & *Background Modes (Remote notifications)* di Xcode serta `UNUserNotificationCenter.current().delegate = self` di [AppDelegate.swift](file:///d:/laragon/www/prevanta_mobile/ios/Runner/AppDelegate.swift).
- Mendaftarkan `prevanta_chime.wav` & `prevanta_melody.wav` pada *Copy Bundle Resources* di Xcode.

### 5.4. Keamanan, Privasi, & Stabilitas Multi-Akun

| Aspek | Mitigasi Teknis |
| :--- | :--- |
| **Multi-Akun di Satu HP** | Saat `AuthService.logout()` atau respons `401`, app memanggil `DELETE /api/device-tokens` dan `LocalReminderService.cancelAll()` agar tidak ada notifikasi akun lama nyasar ke akun berikutnya. |
| **Role-Scoping** | Hanya akun `orang_tua` yang didaftarkan menerima broadcast jadwal & reminder Posyandu. |
| **Privasi Lock Screen** | Pop-up hanya menampilkan nama kegiatan, tanggal, jam, dan lokasi Posyandu — tanpa NIK/status gizi balita. |
| **Auto-Cleanup Token Mati** | Error FCM `404 UNREGISTERED` / `400 INVALID_ARGUMENT` otomatis menonaktifkan baris token pada `user_device_tokens`. |
| **Hemat Baterai OEM (Xiaomi/Oppo/Vivo)** | Menyediakan panduan singkat di Bottom Sheet Pengaturan Notifikasi untuk menonaktifkan pembatasan baterai bila notifikasi tertunda. |

---

## 6. Daftar File yang Akan Dibuat & Diubah (Fokus Scope Android + Backend)

### 6.1. Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `database/migrations/2026_xx_xx_create_user_device_tokens_table.php` | **Baru** | Tabel token FCM multi-perangkat, `preferred_sound`, & `reminder_preferences`. |
| 2 | `database/migrations/2026_xx_xx_create_jadwal_notification_logs_table.php` | **Baru** | Tabel log pengiriman & unique guard `(jadwal_id, event_type, scheduled_for_date)` termasuk event `cancelled`. |
| 3 | `database/migrations/2026_xx_xx_add_soft_deletes_and_waktu_to_jadwal_table.php` | **Baru** | Tambah `deleted_at` (`SoftDeletes`) + opsional `waktu_mulai` & `waktu_selesai` (default `08:00`–`11:30`). |
| 4 | `app/Models/UserDeviceToken.php`, `app/Models/JadwalNotificationLog.php`, [Users.php](file:///d:/laragon/www/prevanta/app/Models/Users.php), [Jadwal.php](file:///d:/laragon/www/prevanta/app/Models/Jadwal.php) | **Baru / Edit** | Model, relasi Eloquent, dan trait `SoftDeletes` pada `Jadwal`. |
| 5 | `config/services.php` & [.env.example](file:///d:/laragon/www/prevanta/.env.example) | **Edit** | Konfigurasi `services.fcm` (`enabled`, `project_id`, `credentials_path`, `queue_connection`). |
| 6 | `app/Services/FcmHttpV1Service.php` | **Baru** | Client FCM HTTP v1 *zero-dependency* (JWT RS256 via `openssl_sign`, cache OAuth2 55 mnt, auto-deactivate token `UNREGISTERED`). |
| 7 | `app/Services/JadwalNotificationService.php` & `app/Jobs/SendJadwalPushJob.php` | **Baru** | Orkestrator event `created`/`updated`/`cancelled`/`reminder_*`, menggunakan **DTO snapshot** (bebas `ModelNotFoundException`). |
| 8 | `app/Console/Commands/SendJadwalRemindersCommand.php` & [routes/console.php](file:///d:/laragon/www/prevanta/routes/console.php) | **Baru / Edit** | Command `jadwal:send-reminders` dengan opsi `--dry-run`, `--date`, `--stage` + pendaftaran jadwal `06:30`, `08:00`, `19:00` WIB. |
| 9 | `app/Http/Controllers/Api/DeviceTokenController.php` & [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) | **Baru / Edit** | Endpoint `POST/PATCH/DELETE /api/device-tokens` & `POST /api/ortu/notifikasi/test`. |
| 10 | [Api/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/JadwalController.php), [Kader/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/JadwalController.php), & [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) | **Edit** | Trigger push pada `store`, `update`, **dan `destroy`** (Web & Mobile) + format jam dinamis dengan fallback. |
| 11 | `tests/Feature/Api/DeviceTokenAndJadwalNotificationTest.php` | **Baru** | Feature Test PHPUnit (`Http::fake()`): CRUD token, trigger `created`/`updated`/`cancelled`, `SoftDeletes` menjaga audit log, anti-duplikat scheduler `--date`, dan auto-deactivate token mati. |

### 6.2. Mobile Flutter — Fokus Android (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [pubspec.yaml](file:///d:/laragon/www/prevanta_mobile/pubspec.yaml) | **Edit** | Tambah `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, `flutter_timezone`. |
| 2 | [android/settings.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/settings.gradle.kts), [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts), & [AndroidManifest.xml](file:///d:/laragon/www/prevanta_mobile/android/app/src/main/AndroidManifest.xml) | **Edit** | Plugin `google-services`, `isCoreLibraryDesugaringEnabled = true`, izin `POST_NOTIFICATIONS`/`RECEIVE_BOOT_COMPLETED`, metadata channel default, dan boot receivers. |
| 3 | `android/app/google-services.json`, `res/raw/prevanta_chime.wav`, `res/raw/prevanta_melody.wav`, `res/raw/keep.xml`, `res/drawable/ic_stat_prevanta.png` | **Baru** | Konfigurasi Firebase Android, 2 aset suara kustom, proteksi R8, dan ikon monokrom status bar. |
| 4 | `lib/core/config/notification_config.dart` | **Baru** | Konstanta 3 Channel ID, enum preset suara, generator deterministic ID, signature builder, dan formatter pesan pop-up. |
| 5 | `lib/core/services/notification_preference_service.dart` | **Baru** | Persistensi preferensi suara, toggle H-3/H-1/Hari-H, `scheduled_jadwal_map`, `shown_notif_keys`, dan `last_sync_at` via `SharedPreferences`. |
| 6 | `lib/core/services/local_reminder_service.dart` | **Baru** | Init plugin, pembuatan 3 channel Android, render pop-up foreground (`BigTextStyle`), **Diff & Reconcile Sync (`syncWithActiveSchedules`)**, `cancelForJadwal(id)`, tes pop-up & suara, dan `cancelAll()`. |
| 7 | `lib/core/services/push_notification_service.dart` | **Baru** | Init Firebase & FCM, request permission Android 13+, sinkronisasi token ke Laravel, handler `onMessage`, `onMessageOpenedApp`, `getInitialMessage`, dan pembersihan pengingat saat `jadwal_cancelled`. |
| 8 | [api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart), [main.dart](file:///d:/laragon/www/prevanta_mobile/lib/main.dart), [app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart), & [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Endpoint token, init startup, global `navigatorKey` + `WidgetsBindingObserver` (reconcile on resume), sync & cabut token pada login/logout/`401`. |
| 9 | [anakku.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart), [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart), [notifikasi_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/notifikasi_service.dart), & `lib/features/orang_tua/widgets/notifikasi_settings_sheet.dart` | **Edit / Baru** | Soft pre-prompt izin, auto-sync jadwal, Bottom Sheet Pengaturan Suara & Pengingat + tombol **Tes Pop-Up & Suara**, highlight kartu dari tap, dan banner info bila jadwal dibatalkan. |
| 10 | `test/core/services/notification_reminder_test.dart` | **Baru** | Unit test deterministic ID, perhitungan waktu WIB, logika *Diff & Reconcile* (tambah/ubah/batal), deduplikasi, dan widget test Bottom Sheet Pengaturan. |

---

## 7. Task Board Eksekusi (Step-by-Step — Fokus Android)

### Fase 0: Prasyarat Firebase Console & Aset Audio Kustom
- [ ] **Step 0.1:** Finalisasi `applicationId` Android (`com.example.prevanta_mobile` atau ID kustom seperti `id.prevanta.mobile`).
- [ ] **Step 0.2:** Setup Firebase Console (Android App) → unduh `google-services.json` ke `prevanta_mobile/android/app/`.
- [ ] **Step 0.3:** Generate Service Account JSON → simpan di `prevanta/storage/app/firebase/service-account.json` (pastikan masuk `.gitignore`) + isi `.env` Laravel.
- [ ] **Step 0.4:** Siapkan `prevanta_chime.wav`, `prevanta_melody.wav` (2–4 detik, `< 100 KB`), dan `ic_stat_prevanta.png`.

### Fase 1: Backend Laravel (`d:\laragon\www\prevanta`)
- [ ] **Step 1.1:** Buat 3 migrasi (`user_device_tokens`, `jadwal_notification_logs`, `softDeletes` + opsional jam pada `jadwal`) & model terkait → jalankan `php artisan migrate`.
- [ ] **Step 1.2:** Bangun `FcmHttpV1Service`, `JadwalNotificationService`, dan `SendJadwalPushJob` (berbasis DTO snapshot + konfigurasi `FCM_QUEUE_CONNECTION`).
- [ ] **Step 1.3:** Buat `Api\DeviceTokenController`, daftarkan route API, dan hubungkan trigger pada `store`, `update`, serta **`destroy`** di `Api\JadwalController` dan `Kader\JadwalController`.
- [ ] **Step 1.4:** Buat Command `jadwal:send-reminders` (`--dry-run`, `--date`, `--stage`), daftarkan di `routes/console.php`, lalu jalankan pengujian & formatting:
  ```bash
  php artisan test --compact tests/Feature/Api/DeviceTokenAndJadwalNotificationTest.php
  vendor/bin/pint --dirty --format agent
  ```

### Fase 2: Konfigurasi Native Android & Core Services (`d:\laragon\www\prevanta_mobile`)
- [ ] **Step 2.1:** Install plugin via `flutter pub add`, konfigurasi Gradle (`desugaring` + `google-services`), update `AndroidManifest.xml`, dan pasang aset `res/raw/` + `keep.xml` + `ic_stat_prevanta.png`.
- [ ] **Step 2.2:** Bangun `notification_config.dart`, `notification_preference_service.dart`, `local_reminder_service.dart` (dengan *Diff & Reconcile* + `cancelForJadwal`), dan `push_notification_service.dart`.
- [ ] **Step 2.3:** Perbarui `main.dart` dan `app.dart` (`navigatorKey` + `WidgetsBindingObserver` resume sync).

### Fase 3: Integrasi Auth Lifecycle, Sync Jadwal, & UI Pengaturan (`d:\laragon\www\prevanta_mobile`)
- [ ] **Step 3.1:** Integrasikan sync & pencabutan token + `cancelAll()` pada `auth_service.dart`.
- [ ] **Step 3.2:** Integrasikan soft pre-prompt izin & auto-sync jadwal pada `anakku.dart` dan `notifikasi_service.dart`.
- [ ] **Step 3.3:** Buat `notifikasi_settings_sheet.dart` (pilihan 3 suara kustom, toggle H-3/H-1/Hari-H, tombol **Tes Pop-Up & Suara**, panduan baterai OEM) dan sempurnakan `notifikasi.dart` (highlight jadwal + banner info pembatalan).

### Fase 4: Pengujian Otomatis & Uji End-to-End (8 Skenario Android Real-World)
- [ ] **Step 4.1:** Jalankan analisis statis & test otomatis Flutter:
  ```bash
  flutter analyze
  flutter test test/core/services/notification_reminder_test.dart
  ```
- [ ] **Step 4.2:** Uji end-to-end di **Android Emulator ber-Google Play Services / HP Android Fisik** + Laragon lokal (uji baik mode `sync` maupun `queue:work` + `jadwal:send-reminders --date=...`):
  1. **Tes Lokal Instan:** Tekan *"Tes Pop-Up & Suara"* → banner heads-up muncul & suara kustom Prevanta berbunyi.
  2. **Real-Time Foreground:** App terbuka → Kader buat jadwal baru → pop-up heads-up + suara kustom muncul `< 3 detik`.
  3. **Real-Time Background:** Buka aplikasi lain → Kader buat jadwal baru → pop-up heads-up muncul di atas layar.
  4. **Real-Time Terminated & Lock Screen:** Tutup (*swipe away*) app & kunci layar → Kader buat jadwal baru → notifikasi + suara kustom muncul → saat diketuk, langsung membuka `NotifikasiScreen` dengan kartu tersorot.
  5. **Ganti Suara Kustom:** Ubah pilihan ke *Melodi Posyandu* → kirim tes/jadwal baru → nada berubah sesuai pilihan.
  6. **Pembatalan Jadwal (Online & Offline Reconcile):**
     - *Online:* Kader hapus jadwal → pop-up *"Jadwal Posyandu Dibatalkan"* muncul & pending local reminder untuk `jadwal_id` tersebut terhapus (`pendingNotificationRequests()` berkurang).
     - *Offline:* Matikan internet HP → Kader hapus jadwal di server → nyalakan internet & buka app → *Full Reconcile Sync* otomatis membatalkan reminder lokal jadwal tersebut.
  7. **Reminder Lokal Offline:** Matikan Wi-Fi/Data → tunggu alarm pengingat lokal (+1 menit mode debug) → pop-up & suara kustom tetap muncul tanpa internet.
  8. **Keamanan Logout Multi-Akun:** Logout Orang Tua A → login Kader / Orang Tua B → pastikan token lama nonaktif & semua alarm lokal akun A terhapus.

### Fase Lanjutan (Opsional — Setelah Android 100% Stabil)
- [ ] **iOS Readiness (membutuhkan macOS/Xcode):** Setup `GoogleService-Info.plist`, APNs Key `.p8`, capability Push & Background Modes, `AppDelegate.swift`, serta bundel `.wav` di Xcode.
- [ ] **Periodic Background Sync (`v1.2`):** Evaluasi penambahan `workmanager` bila dibutuhkan sinkronisasi latar belakang bagi pengguna yang tidak membuka aplikasi berhari-hari.

---

## 8. Poin Keputusan Sebelum Mulai Implementasi

Mohon konfirmasi 4 poin berikut agar kita bisa langsung memulai Fase 0 & Fase 1:

1. **Firebase Project & `applicationId` Android:** Apakah sudah ada proyek di Firebase Console, dan apakah `applicationId` tetap memakai `com.example.prevanta_mobile` atau ingin diganti terlebih dahulu (misal `id.prevanta.mobile`)?
2. **File Suara Notifikasi Kustom:** Apakah Anda sudah punya file audio kustom sendiri (`.wav`/`.mp3`, 2–4 detik), atau ingin saya buatkan 2 nada lonceng lembut orisinal bebas hak cipta (*Lonceng Lembut Prevanta* & *Melodi Posyandu*)?
3. **Kolom Jam Acara pada Tabel `jadwal`:** Apakah disetujui menambah kolom opsional `waktu_mulai` & `waktu_selesai` (default `08:00`–`11:30 WIB`) bersamaan dengan penambahan `SoftDeletes` (`deleted_at`)?
4. **Target Role Tahap `v1.0`:** Apakah tahap awal difokuskan ke **Orang Tua saja**, atau **Kader** juga perlu menerima pengingat Hari-H?
