# Nur Quran

Aplikasi **Quran Reader** berbahasa Indonesia untuk UTP Praktikum Mobile Programming. Nur Quran mengambil data surah dan ayat dari **Public API EQuran.id**, lalu menyimpan data pribadi pengguna (bookmark, catatan, riwayat baca, pengaturan, dan cache daftar surah) di **Local Storage**.

**Opsi Data:** Opsi 3 — Public API + Local Storage.

---

## Deskripsi Singkat

Nur Quran membantu pengguna membaca Al-Qur’an dengan nyaman: teks Arab berharakat, transliterasi latin, terjemahan bahasa Indonesia, bookmark ayat, catatan pribadi, dan fitur **Terakhir Dibaca** yang otomatis menyimpan posisi baca. Tampilan mengadaptasi bahasa visual modern emerald: header gradient, kartu rounded, aksen emas, serta bottom navigation bergaya pil mengambang.

## Fitur Utama

- **Daftar 114 surah** dari API EQuran.id.
- **Pencarian surah** berdasarkan nama latin, arti, nama Arab, atau nomor.
- **Mode offline**: daftar surah terakhir tetap tampil dari cache dengan banner “Mode offline”.
- **Terakhir Dibaca** otomatis:
  - tersimpan dengan debounce saat scroll berhenti;
  - disimpan saat halaman ditinggalkan dan saat aplikasi masuk background;
  - kartu “Lanjutkan” langsung membuka surah dan ayat terakhir.
- **Baca surah**:
  - teks Arab RTL dengan font Amiri dan harakat;
  - latin dan terjemahan dapat disembunyikan;
  - navigasi surah sebelumnya/berikutnya;
  - lompat ke nomor ayat;
  - deskripsi surah.
- **Bookmark ayat** dengan toggle dari halaman baca.
- **Catatan pribadi** per ayat; menulis catatan otomatis menyimpan bookmark.
- **Halaman Bookmark**:
  - tap untuk membuka ayat;
  - edit catatan;
  - swipe untuk menghapus dengan **Undo**;
  - empty state ramah.
- **Pengaturan**:
  - slider ukuran font Arab 20–40 pt dengan preview langsung;
  - switch transliterasi latin;
  - switch terjemahan;
  - tema Terang / Gelap / Sistem;
  - hapus semua bookmark dengan dialog konfirmasi.
- **Light & dark mode**, Material 3, locale Indonesia.
- **Hero animation** ringan pada badge nomor surah.
- Loading skeleton, error + “Coba lagi”, dan empty state di setiap alur data.

## Library yang Digunakan

| Package | Versi | Fungsi |
|---|---|---|
| `flutter` | SDK | Framework utama |
| `flutter_localizations` | SDK | Lokalisasi widget Material ke Indonesia |
| `http` | ^1.6.0 | Request REST API |
| `shared_preferences` | ^2.5.6 | Local storage JSON string |
| `provider` | ^6.1.5+1 | State management |
| `intl` | ^0.20.3 | Format tanggal Indonesia |
| `scrollable_positioned_list` | ^0.3.8 | Lompat ke ayat & tracking posisi baca |
| `cupertino_icons` | ^1.0.9 | Ikon bawaan Flutter |
| `flutter_lints` | ^6.0.0 | Lint standar Flutter |

**Font yang dibundel** (tidak mengambil font saat runtime):
- **Amiri** Regular & Bold untuk teks Arab.
- **Plus Jakarta Sans** Regular, Medium, SemiBold, Bold untuk UI.
- Lisensi OFL tersedia di `assets/fonts/`.

## Struktur Folder

```text
lib/
├── main.dart                     # Inisialisasi app, provider, tema, locale
├── models/
│   ├── surah.dart                # Model daftar surah
│   ├── surah_detail.dart         # Detail surah + SurahRef navigasi
│   ├── ayat.dart                 # Model ayat
│   ├── bookmark.dart             # Bookmark + catatan
│   ├── last_read.dart            # Posisi baca terakhir
│   └── app_settings.dart         # Pengaturan tampilan
├── services/
│   ├── quran_api_service.dart    # Fetch API + error handling
│   └── local_storage_service.dart# SharedPreferences + JSON
├── providers/
│   ├── quran_provider.dart       # Daftar surah, cache, offline
│   ├── reader_controller.dart    # Detail surah
│   ├── bookmark_provider.dart    # CRUD bookmark
│   ├── last_read_provider.dart   # Simpan/muat last read
│   └── settings_provider.dart    # Pengaturan tampilan
├── screens/
│   ├── main_shell.dart           # Bottom navigation + IndexedStack
│   ├── home_screen.dart          # Beranda / daftar surah
│   ├── surah_reader_screen.dart  # Baca surah
│   ├── bookmarks_screen.dart     # Bookmark
│   └── settings_screen.dart      # Pengaturan
├── widgets/
│   ├── app_gradient_header.dart  # Header gradient emerald
│   ├── brand_mark.dart
│   ├── surah_number_badge.dart   # Badge + Hero
│   ├── surah_card.dart
│   ├── last_read_card.dart
│   ├── ayah_card.dart
│   ├── note_sheet.dart
│   ├── offline_banner.dart
│   ├── loading_skeleton.dart
│   ├── empty_state.dart
│   └── error_state.dart
└── utils/
    ├── app_theme.dart            # Warna, radius, tema light/dark
    ├── helpers.dart              # HTML strip, tanggal, snackbar
    └── json_helpers.dart         # Safe JSON parsing
```

---

## Skema Local Storage

Semua data kompleks disimpan sebagai **JSON string** di `SharedPreferences`.

| Key | Tipe | Contoh Isi |
|---|---|---|
| `bookmarks` | JSON array | Daftar bookmark + catatan |
| `last_read` | JSON object | Posisi baca terakhir |
| `settings` | JSON object | Pengaturan tampilan |
| `surah_list_cache` | JSON object | Cache daftar surah + timestamp |

### `bookmarks`

```json
[
  {
    "surahNomor": 1,
    "namaLatin": "Al-Fatihah",
    "nomorAyat": 1,
    "teksArab": "بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ",
    "teksIndonesia": "Dengan nama Allah Yang Maha Pengasih lagi Maha Penyayang.",
    "catatan": "Dibaca setiap shalat.",
    "createdAt": "2026-11-30T10:00:00.000Z"
  }
]
```

### `last_read`

```json
{
  "surahNomor": 2,
  "namaLatin": "Al-Baqarah",
  "nomorAyat": 255,
  "updatedAt": "2026-11-30T10:15:00.000Z"
}
```

### `settings`

```json
{
  "arabFontSize": 28.0,
  "showLatin": true,
  "showTranslation": true,
  "themeMode": "system"
}
```

`themeMode` bernilai `"light"`, `"dark"`, atau `"system"`.

### `surah_list_cache`

```json
{
  "cachedAt": "2026-11-30T09:00:00.000Z",
  "data": [
    {
      "nomor": 1,
      "nama": "الفاتحة",
      "namaLatin": "Al-Fatihah",
      "jumlahAyat": 7,
      "tempatTurun": "Mekah",
      "arti": "Pembukaan",
      "deskripsi": "Surat pembukaan...",
      "audioFull": {
        "01": "https://cdn.equran.id/audio-full/Abdullah-Al-Juhany/001.mp3"
      }
    }
  ]
}
```

Cache juga kompatibel dengan format lama berupa array langsung.

---

## Endpoint API

Base URL: `https://equran.id/api/v2` — tanpa API key.

### 1. `GET /surat`

Mengambil daftar 114 surah.

```json
{
  "code": 200,
  "message": "Data retrieved successfully",
  "data": [
    {
      "nomor": 1,
      "nama": "الفاتحة",
      "namaLatin": "Al-Fatihah",
      "jumlahAyat": 7,
      "tempatTurun": "Mekah",
      "arti": "Pembukaan",
      "deskripsi": "Surat <i>Al Faatihah</i> ...",
      "audioFull": {
        "01": "https://cdn.equran.id/audio-full/Abdullah-Al-Juhany/001.mp3",
        "02": "https://cdn.equran.id/audio-full/Abdul-Muhsin-Al-Qasim/001.mp3"
      }
    }
  ]
}
```

### 2. `GET /surat/{nomor}`

Mengambil detail surah dan seluruh ayat.

```json
{
  "code": 200,
  "message": "Data retrieved successfully",
  "data": {
    "nomor": 1,
    "nama": "الفاتحة",
    "namaLatin": "Al-Fatihah",
    "jumlahAyat": 7,
    "tempatTurun": "Mekah",
    "arti": "Pembukaan",
    "deskripsi": "...",
    "audioFull": {
      "01": "https://cdn.equran.id/audio-full/Abdullah-Al-Juhany/001.mp3"
    },
    "ayat": [
      {
        "nomorAyat": 1,
        "teksArab": "بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ",
        "teksLatin": "Bismillāhir-raḥmānir-raḥīm(i).",
        "teksIndonesia": "Dengan nama Allah Yang Maha Pengasih lagi Maha Penyayang.",
        "audio": {
          "01": "https://cdn.equran.id/audio-partial/Abdullah-Al-Juhany/001001.mp3"
        }
      }
    ],
    "suratSelanjutnya": {
      "nomor": 2,
      "nama": "البقرة",
      "namaLatin": "Al-Baqarah",
      "jumlahAyat": 286
    },
    "suratSebelumnya": false
  }
}
```

Catatan penting dari respons nyata:
- Semua respons dibungkus `{ code, message, data }`.
- `audioFull` dan `audio` adalah objek dengan key `"01"`–`"06"`.
- `suratSelanjutnya` / `suratSebelumnya` bisa berupa objek **atau `false`**.
- `deskripsi` mengandung tag HTML; aplikasi membersihkannya sebelum ditampilkan.
- Teks Arab dibaca dengan `utf8.decode(response.bodyBytes)` agar tidak rusak.

---

## Alur Navigasi

```text
MainShell (BottomNavigationBar)
├── Beranda
│   ├── tap kartu surah ───────────────► Baca Surah
│   ├── tap Terakhir Dibaca ───────────► Baca Surah (ayat terakhir)
│   └── search ─────────────────────────► filter daftar surah
├── Bookmark
│   ├── tap bookmark ──────────────────► Baca Surah (ayat bookmark)
│   ├── edit catatan ──────────────────► Bottom Sheet catatan
│   └── swipe kiri ────────────────────► hapus + SnackBar Undo
└── Pengaturan
    ├── slider font / switch / tema ───► langsung tersimpan
    └── hapus semua bookmark ──────────► dialog konfirmasi

Baca Surah
├── back ──────────────────────────────► kembali ke halaman asal
├── tombol bookmark ───────────────────► toggle bookmark
├── long-press / ikon catatan ─────────► Bottom Sheet catatan
├── ikon grid ─────────────────────────► lompat ke ayat
├── previous / next ───────────────────► baca surah lain (pushReplacement)
└── scroll berhenti ───────────────────► simpan Last Read (debounce 600 ms)
```

---

## Cara Menjalankan

Prasyarat:
- Flutter stable (dikembangkan dengan Flutter 3.47.7 / Dart 3.13.5)
- Android SDK/emulator untuk menjalankan versi Android
- Koneksi internet untuk mengambil data surah pertama kali

Langkah:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Build APK:

```bash
flutter build apk --release
```

Aplikasi membutuhkan permission `android.permission.INTERNET` yang sudah ditambahkan di `android/app/src/main/AndroidManifest.xml`. Nama aplikasi pada launcher juga sudah diubah menjadi **Nur Quran**.

Jika perangkat sedang offline dan cache sudah pernah terbentuk, halaman Beranda tetap menampilkan daftar surah dengan banner **Mode offline**. Halaman baca membutuhkan koneksi untuk mengambil detail ayat.

---

## Kode Utama untuk Laporan

### 1. Pengambilan data API

**File:** `lib/services/quran_api_service.dart`

- `fetchSurahList()` — mengambil 114 surah.
- `fetchSurahDetail(int nomor)` — mengambil detail surah + ayat.
- `_get(String path)` — request HTTP, timeout 15 detik, decode UTF-8, dan melempar `QuranApiException` dengan pesan yang jelas.

### 2. Local Storage

**File:** `lib/services/local_storage_service.dart`

- `loadBookmarks()` / `saveBookmarks()`
- `loadLastRead()` / `saveLastRead()`
- `loadSettings()` / `saveSettings()`
- `cacheSurahList()` / `loadCachedSurahList()`

Semua data kompleks disimpan sebagai JSON string dan parsing dilindungi `try/catch`.

### 3. Last Read otomatis

**File:** `lib/screens/surah_reader_screen.dart`

- `_handlePositions()` — memantau ayat pertama yang terlihat.
- `_saveTimer` dengan debounce 600 ms.
- `_saveCurrentNow()` dipanggil saat `dispose` dan lifecycle `paused`/`inactive`.

### 4. State management

**Folder:** `lib/providers/`

- `QuranProvider` — daftar surah, cache, status offline.
- `ReaderController` — detail surah dan retry.
- `BookmarkProvider` — toggle, catatan, hapus, undo, hapus semua.
- `LastReadProvider` — persistensi posisi baca.
- `SettingsProvider` — font, latin, terjemahan, tema.

---

## Pemetaan ke Sistematika Laporan UTP

| Bagian Laporan | Sumber di Repository |
|---|---|
| 1. Identitas & Info Proyek | Isi nama, NPM, kelas, judul, Opsi 3, link GitHub |
| 2. Deskripsi Aplikasi | Bagian **Deskripsi Singkat** & **Fitur Utama** di README ini |
| 3. Library & Struktur Data | Bagian **Library**, **Struktur Folder**, **Skema Local Storage**, **Endpoint API** |
| 4. Alur Navigasi & Screenshot | Bagian **Alur Navigasi** + screenshot di `docs/screenshots/` |
| 5. Penjelasan Kode Utama | Bagian **Kode Utama untuk Laporan** + file service/providers |
| 6. Kendala & Solusi | Lihat bagian di bawah |

### Kendala & Solusi

| Kendala | Solusi |
|---|---|
| Teks Arab berpotensi rusak saat decode | Gunakan `utf8.decode(response.bodyBytes)` |
| `suratSebelumnya` bisa `false`, bukan objek | Parsing nullable `SurahRef?` dengan pengecekan tipe |
| Font Arab harakat kurang rapi | Bundel font Amiri, atur line height 1.85 |
| Data daftar surah hilang saat offline | Cache JSON `surah_list_cache` + banner offline |
| Posisi baca terlalu sering ditulis | Debounce 600 ms + simpan saat dispose/lifecycle |
| Scroll ke ayat jauh tidak akurat | `scrollable_positioned_list` dengan index controller |
| Undo setelah swipe | Simpan objek bookmark yang dihapus, lalu `restore` pada index semula |
| `flutter analyze` harus bersih | Hindari API deprecated, gunakan `withValues`, hapus variabel/import tak terpakai |

---

## Galeri Screenshot

Semua screenshot diambil dari build web production (`flutter build web --release`) yang dijalankan di headless Chrome (390×844, device scale 1×).

| Halaman | Light Mode | Dark Mode |
|---|---|---|
| **Beranda** | ![Home](docs/screenshots/home.png) | ![Home Dark](docs/screenshots/home_dark.png) |
| **Baca Surah** | ![Reader](docs/screenshots/reader.png) | — |
| **Baca Surah + Bookmark** | ![Reader Bookmarked](docs/screenshots/reader_bookmarked.png) | — |
| **Catatan Pribadi** | ![Note Sheet](docs/screenshots/note_sheet.png) | — |
| **Bookmark (terisi)** | ![Bookmarks Filled](docs/screenshots/bookmarks_filled.png) | — |
| **Pengaturan** | ![Settings](docs/screenshots/settings.png) | ![Settings Dark](docs/screenshots/settings_dark.png) |
| **Bookmark (kosong)** | ![Bookmarks](docs/screenshots/bookmarks.png) | — |

---

## Catatan Pengujian

- `flutter analyze` → **No issues found**.
- `flutter test` → **9 tests passed** (model parsing + local storage).
- `flutter build web --release` → berhasil.
- Build APK memerlukan Android SDK yang terpasang pada mesin pengembang.

## Kredit

- Data surah, ayat, terjemahan, dan audio: [EQuran.id](https://equran.id).
- Font Amiri & Plus Jakarta Sans: Google Fonts / SIL Open Font License.
- Dibuat untuk UTP Praktikum Mobile Programming.
