# LAPORAN PENGERJAAN — News Reader (MVVM + Provider)

## Identitas

| Keterangan | Isi |
| --- | --- |
| Nama | Naufal Baihaqi |
| NIS | 14717/1819.063 |
| Anggota | Naufal Baihaqi, Ahmad Wildan Maulana |
| Kelas | XI-PPLG-1 |
| Tanggal | 23 November 2026 |

## Tujuan

1. Mengintegrasikan Flutter dengan REST API publik tanpa API key.
2. Menerapkan arsitektur MVVM dengan Provider sebagai state management.
3. Menangani loading, error, offline, dan tampilan responsif.

## Pembagian Tugas

### Siswa 1 — Naufal Baihaqi

- Membuat `ApiConstants`, `AppConstants`, dan exception domain.
- Membuat `NewsModel` dengan parsing manual JSON dan format tanggal `id_ID`.
- Membuat `NewsRemoteDataSource`, `NewsLocalDataSource`, dan
  `NewsRepositoryImpl` beserta kontrak `NewsRepository` di layer domain.
- Mengatur dependency injection di `main.dart` serta inisialisasi locale.

### Siswa 2 — Ahmad Wildan Maulana

- Membuat `NewsProvider` (ViewModel berita) dan `ThemeProvider`.
- Membangun `NewsListScreen` (Stateful), `NewsDetailScreen`, dan
  `BookmarkScreen` (Stateless).
- Membuat widget `NewsItem` dan `CategoryChips`, serta `AppTheme`.
- Membuat 13 test otomatis dan dokumentasi README/LAPORAN.

## Langkah Pengerjaan Singkat

1. `flutter create --project-name news_reader --org com.pplg kode`.
2. Menambah `http`, `provider`, `cached_network_image`, `shared_preferences`,
   `url_launcher`, `intl`.
3. Menguji endpoint API: Inshorts 402 → diganti Spaceflight News API v4 (200).
4. Membuat model, datasource, dan repository.
5. Membuat Provider (ViewModel) untuk berita dan tema.
6. Membuat UI: daftar, kategori, pencarian, detail, bookmark.
7. Menambah loading/error/offline, dark mode, dan layout responsif.
8. Menjalankan `flutter analyze` dan `flutter test` hingga 13 test lulus.
9. Menyusun laporan PDF, screenshot, dan ZIP penyerahan.

## Kendala & Solusi

| Kendala | Solusi |
| --- | --- |
| Endpoint Inshorts pada soal mengembalikan HTTP 402. | Diganti Spaceflight News API v4 yang gratis dan tanpa API key. |
| `DateFormat(..., 'id_ID')` melempar `LocaleDataException` di test. | `initializeDateFormatting('id_ID')` di `main()` dan `setUpAll()`. |
| Widget test memilih `GridView` karena surface default 800×600. | `tester.binding.setSurfaceSize(const Size(400, 800))`. |
| Dart VM sesekali crash saat membangun native assets `objective_c` di Windows. | Perintah dijalankan ulang hingga cache terbentuk. |
| Kotlin gagal dengan `Could not close incremental caches` / `different roots` karena proyek di drive D: dan Pub Cache di C:. | `kotlin.incremental=false` ditambahkan di `android/gradle.properties`; folder `build/` dan `android/.gradle/` dibersihkan. |
| File lock pada `build/jni` setelah build terputus. | Gradle daemon dihentikan, proses `cmake` residual dimatikan, folder build dihapus, lalu build diulang. |
| Nama screenshot dari HP belum sesuai slot laporan. | Panduan rename ada di `screenshot/PETUNJUK.md`; skrip menyisipkan otomatis. |

## Hasil

- `flutter analyze` → **No issues found**
- `flutter test` → **13/13 test passed**
- Fitur wajib dan bonus berjalan: bookmark persisten, offline reading, dark
  mode, dan unit testing.

## Catatan Pengumpulan

Laporan PDF lengkap dan screenshot berada di root `News_reader/`, di luar
folder `kode`. Repository GitHub hanya berisi source code dan dokumen teks.
