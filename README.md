# News Reader — Flutter MVVM + Provider

Aplikasi Flutter yang menampilkan berita terkini dari **REST API publik**
menggunakan arsitektur **MVVM** dan **Provider**. Tidak memerlukan API key.

## Identitas Kelompok

| Peran | Nama | Kelas |
| --- | --- | --- |
| Siswa 1 — Data, API & ViewModel | Naufal Baihaqi | XI-PPLG-1 |
| Siswa 2 — UI, Testing & Dokumentasi | Ahmad Wildan Maulana | XI-PPLG-1 |

## Teknologi

- Flutter 3.x / Dart 3.x
- [`http`](https://pub.dev/packages/http) — request REST API
- [`provider`](https://pub.dev/packages/provider) — state management / MVVM
- [`cached_network_image`](https://pub.dev/packages/cached_network_image) — gambar dengan cache
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — bookmark, cache artikel, preferensi tema
- [`url_launcher`](https://pub.dev/packages/url_launcher) — membuka artikel asli
- [`intl`](https://pub.dev/packages/intl) — format tanggal Indonesia
- Material 3

## Sumber Data

Endpoint utama:

```text
https://api.spaceflightnewsapi.net/v4/articles/?limit=20&ordering=-published_at
```

Spaceflight News API v4 dipilih karena gratis, stabil, dan **tanpa API key**.
Endpoint Inshorts yang disarankan soal (`https://inshortsapi.vercel.app`)
mengembalikan HTTP 402 saat diuji, sehingga diganti. Tidak ada kredensial
atau token yang disimpan di repository ini.

Filter kategori diterjemahkan menjadi parameter API:

| Kategori UI | Parameter API |
| --- | --- |
| `all` | tanpa filter tambahan |
| `nasa` | `news_site=NASA` |
| `spacex` | `news_site=SpaceX` |
| `science`, `technology`, `business`, `launch`, `moon`, `mars` | `search=<kategori>` |

Pencarian teks dilakukan **lokal** pada artikel yang sedang dimuat (debounce
400 ms, minimal 3 karakter), sehingga tidak memakai kuota API tambahan.

## Fitur

- [x] Daftar berita terkini dari API publik
- [x] Filter 9 kategori lewat chip horizontal
- [x] Pencarian lokal dengan debounce
- [x] Halaman detail artikel + tombol buka tautan eksternal
- [x] Bookmark persisten (SharedPreferences)
- [x] Pull-to-refresh (RefreshIndicator)
- [x] Loading, error, empty state, dan tombol coba lagi
- [x] Offline reading: fallback ke artikel tersimpan + banner offline
- [x] Dark mode dengan preferensi tersimpan
- [x] UI responsif: `ListView` di HP, `GridView` 2–3 kolom di layar lebar
- [x] 13 test otomatis (3 model, 7 provider, 3 widget)

## Struktur Folder

```text
kode/
├── lib/
│   ├── core/
│   │   ├── constants/api_constants.dart       # endpoint, kategori, query
│   │   └── exceptions/news_exceptions.dart    # error domain
│   ├── data/
│   │   ├── models/news_model.dart             # parser manual JSON
│   │   ├── datasources/
│   │   │   ├── news_remote_data_source.dart   # HTTP
│   │   │   └── news_local_data_source.dart    # SharedPreferences
│   │   └── repositories/news_repository_impl.dart
│   ├── domain/
│   │   └── repositories/news_repository.dart  # kontrak repository
│   ├── presentation/
│   │   ├── providers/
│   │   │   ├── news_provider.dart             # ViewModel berita
│   │   │   └── theme_provider.dart            # ViewModel tema
│   │   ├── screens/
│   │   │   ├── news_list_screen.dart          # Stateful (controller + debounce)
│   │   │   ├── news_detail_screen.dart        # Stateless
│   │   │   └── bookmark_screen.dart           # Stateless
│   │   ├── widgets/
│   │   │   ├── news_item.dart                 # kartu artikel
│   │   │   └── category_chips.dart            # filter kategori
│   │   └── themes/app_theme.dart              # tema terang & gelap
│   └── main.dart                              # DI + MaterialApp
├── test/
│   ├── fake_news_repository.dart
│   ├── fake_news_local_data_source.dart
│   ├── news_model_test.dart
│   ├── news_provider_test.dart
│   └── widget_test.dart
└── pubspec.yaml
```

## Alur MVVM

```text
View (Screen/Widget)
   │  memanggil method, membaca getter
   ▼
ViewModel (NewsProvider / ThemeProvider)  ── notifyListeners() ──▶ View
   │  memanggil
   ▼
Domain (NewsRepository — abstrak)
   │  diimplementasikan oleh
   ▼
Data (NewsRepositoryImpl)
   ├── RemoteDataSource  → Spaceflight News API (HTTP)
   └── LocalDataSource   → SharedPreferences (cache + bookmark + tema)
```

## Cara Menjalankan

```bash
flutter pub get
flutter run        # pilih HP/emulator yang terhubung
flutter analyze    # No issues found!
flutter test       # 13/13 test passed
```

Izinkan akses internet di HP/emulator. Permission `INTERNET` sudah ditambahkan
di `android/app/src/main/AndroidManifest.xml`.

## Catatan Testing

`NewsRepository` dan `NewsLocalDataSource` sengaja dibuat sebagai antarmuka.
Di unit/widget test keduanya diganti fake in-memory, sehingga test tidak
bergantung pada jaringan maupun SharedPreferences perangkat.

`initializeDateFormatting('id_ID')` dipanggil di `main()` dan di `setUpAll()`
test karena `intl` membutuhkan data locale sebelum `DateFormat` dipakai.

Widget test mengatur `tester.binding.setSurfaceSize(const Size(400, 800))`
supaya `LayoutBuilder` memilih `ListView` (mode HP), bukan `GridView`.

## Bukti & Laporan

Laporan PDF berformat lengkap dan screenshot dikumpulkan di root
`News_reader/`, bukan di repository GitHub ini. Repository ini berisi source
code Flutter, test, `README.md`, dan `LAPORAN.md`.
