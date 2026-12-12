# Report 175 — Perbaikan Bug Navigasi, Menu Mati, dan Hang 99% (0-byte / OOM)

**Tanggal:** 2026-12-12
**Tipe:** Fix (`fix(ui)`)
**Branch:** `development`
**Baseline:** `5a4be7c` (Report 174 — LUT opacity + audit navigasi)
**Referensi temuan:** Report 174 §4 (NAV-01…NAV-04, SET-01/SET-02)

---

## 1. Executive Summary

Tiga kelompok masalah diperbaiki dalam satu siklus:

1. **Navigasi (NAV-01…NAV-04).** Tombol *Launch Studio*, *jump to studio* di Batch Queue, dan kartu *Production Engine* semuanya diarahkan ke tab yang benar (Studio), dan `MicrostockNewsScreen` kini punya tombol back in-app.
2. **Menu mati (SET-01/SET-02).** Toggle *Background Processing* yang tidak dikonsumsi pipeline diganti notice eksplisit tanpa switch; kartu *Hardware Acceleration* dipanggil tanpa handler sehingga switch terkunci permanen sesuai teks "Permanently Disabled".
3. **Hang 99% (MediaStore).** Ditambahkan guard **0-byte** sebelum ekspor dan sebelum `MediaScannerService.scanFile`, plus **OOM guard** diaktifkan kembali untuk 1080p ketika rantai filter berat (blend LUT, zoompan, boxblur, curves, efek visual).

Quality gate: `flutter analyze` **0 issues**, `flutter test` **238/238 passed**.

---

## 2. Root Cause Investigation (Phase 1)

Tidak ada patch yang ditulis sebelum penyebab dikonfirmasi.

| Gejala | Bukti | Kesimpulan |
|---|---|---|
| UI berhenti di 99% dengan label "Syncing to public MediaStore gallery" | `processing_screen.dart:204` (`_progress = p.clamp(0.05, 0.99)`) + `processing_screen.dart:322` (label pada stage ≥95%) | Progress memang sengaja ditahan di 0.99; 99% berarti proses sudah masuk tahap ekspor/galeri, bukan encoding |
| Ekspor tidak pernah selesai | `ffmpeg_service.dart:_executeAndExport` → `exportStagedFile(...).timeout(30s)` → `MediaScannerService.scanFile(exportedPath)` **tanpa timeout dan tanpa validasi ukuran** | File hasil yang 0 byte tetap dikirim ke MediaStore; entri kosong tidak pernah "selesai" dipindai → UI menggantung |
| File 0 byte | `_executeFFmpeg` hanya memeriksa `ReturnCode.isSuccess` (`ffmpeg_service.dart:885`), tidak memeriksa `File.length()` | Encoder bisa keluar dengan kode sukses setelah dibunuh OOM killer, menghasilkan file kosong yang dianggap valid |
| Rantai filter berat di 1080p | `git log`: `eba4174` (bypass OOM 1080p) lalu `fcc8de8` (hapus semua guard resolusi) → tidak ada scoring RAM sama sekali | Beban split+overlay+zoompan+curves+LUT blend bisa melebihi RAM perangkat mid/entry |

Guard baru menempati dua titik: **pre-render** (tolak lebih awal dengan pesan ramah) dan **post-FFmpeg** (tolak file 0 byte sebelum menyentuh MediaStore).

---

## 3. Cakupan & Deviasi Whitelist

| Whitelist prompt | Status |
|---|---|
| `lib/features/dashboard/screens/dashboard_screen.dart` | Diubah |
| `lib/features/batch/screens/batch_queue_tab_screen.dart` | Diubah |
| `lib/features/dashboard/widgets/bento_metric_grid.dart` | Diubah |
| `lib/features/microstock/screens/microstock_news_screen.dart` | Diubah |
| `lib/features/settings/screens/settings_screen.dart` | Diubah |
| `lib/core/services/gallery_service.dart` **(atau file sinkronisasi galeri setara)** | Tidak ada `gallery_service.dart`; padanannya **`lib/core/services/media_scanner_service.dart`** (satu-satunya jembatan MediaStore) |
| `lib/core/services/ffmpeg_service.dart` | Diubah |
| `0ai_context/reports/175-…md`, `index.json`, `STATE.md` | Diubah |

Tidak ada file `test/` yang diubah. `lib/features/process/screens/processing_screen.dart` **tidak** disentuh: pesan 99% murni efek samping progres, bukan bug terpisah.

---

## 4. Perbaikan Navigasi

### 4.1 Peta indeks tab (sumber kebenaran)

| Index | Tab | Bukti |
|---|---|---|
| 0 | Home | `floating_capsule_nav_bar.dart:20-25` |
| 1 | **Studio** | `floating_capsule_nav_bar.dart:26-32` (`isHeroAction: true`) |
| 2 | History | `floating_capsule_nav_bar.dart:33-38` |
| 3 | Profile | `floating_capsule_nav_bar.dart:39-44` |

> **Catatan verifikasi:** prompt meminta `grep "setTabIndex(0)"` ≥1 match, tetapi index Studio yang benar adalah **1**, bukan 0. `setTabIndex(0)` akan mendarat di Home. Karena itu verifikasi yang dipakai adalah `setTabIndex(1)` (lihat §8) — permintaan "pastikan index Studio benar" terpenuhi, literal `0` sengaja tidak dipakai.

### 4.2 Perubahan

| ID | Sebelum | Sesudah | Bukti |
|---|---|---|---|
| NAV-01 | `_openStudioTab` → `setTabIndex(2)` | `setTabIndex(1)` | `dashboard_screen.dart:24` |
| NAV-02 | `onJumpToStudio: () => config.setTabIndex(2)` | `setTabIndex(1)` | `batch_queue_tab_screen.dart:35` |
| NAV-03 | Kartu *Production Engine* → tab History | `setTabIndex(1)` (Studio) | `bento_metric_grid.dart:85` |
| NAV-04 | `TopAppBar` tanpa back → hanya system back | `showBackButton: true` | `microstock_news_screen.dart:168-171`; implementasi tombol `top_app_bar.dart:61-73` (`Navigator.maybePop()`, target 48×48) |

NAV-04 memakai komponen yang sudah ada (`TopAppBar.showBackButton`) alih-alih `AppBar`+`IconButton` baru: hasil visual sama, konsisten dengan Settings, dan tidak menambah widget duplikat.

---

## 5. Menu Mati (SET-01 / SET-02)

| ID | Keputusan | Bukti |
|---|---|---|
| SET-01 *Background Processing* | Switch dihapus; diganti kartu info **"Background Processing — Coming soon"** dengan badge `SOON`, sehingga tidak ada kontrol yang bisa ditekan tanpa efek | `settings_screen.dart:258-265` (section), `settings_screen.dart:687-…` (`_BackgroundProcessingNotice`); state/loader `_backgroundProcessing` dihapus (`settings_screen.dart:35-56`) |
| SET-02 *Hardware Acceleration* | Kartu tetap tampil tetapi switch terkunci: `const HardwareAccelerationCard()` tanpa `onToggle` — kartu memang sudah menulis "Permanently Disabled (Software Engine Active)" dan memakai `Switch(onChanged: null)` | `settings_screen.dart:249-255`; `hardware_acceleration_card.dart:47-63` |

Kunci `SharedPreferences` lama (`getBackgroundProcessing`/`setBackgroundProcessing`, key hardware accel) **tidak dihapus** dari `settings_service.dart` agar tidak memutus data pengguna dan agar fitur bisa dihidupkan lagi tanpa migrasi.

Header `HARDWARE ACCELERATION` dan `BACKGROUND & ALERTS` dipertahankan (test `settings_screen_test.dart:41-42` meng-assert kedua judul), hanya kontrolnya yang dibuat jujur.

---

## 6. Perbaikan Hang 99% — 0-byte Guard & OOM Guard

### 6.1 Guard file kosong (`media_scanner_service.dart`)

```dart
static void ensureRenderable(String filePath) {
  final file = File(filePath);
  if (!file.existsSync() || file.lengthSync() == 0) {
    throw Exception(
      'Render failed: Output file is empty (OOM/Error). '
      'Coba turunkan resolusi, kurangi efek visual, atau set LUT '
      'Intensity ke 100% lalu render ulang.',
    );
  }
}
```

Dipanggil di dua titik:

| Titik | Efek | Bukti |
|---|---|---|
| Setelah `ReturnCode.isSuccess` | File 0 byte tidak pernah masuk pipeline ekspor/diagnostik | `ffmpeg_service.dart:885-891` |
| Sebelum `MediaScannerService.scanFile(exportedPath)` | MediaStore tidak pernah menerima file kosong → 99% tidak menggantung | `ffmpeg_service.dart:685` |

Kegagalan melempar `Exception` sehingga `_executeAndExport` berhenti, `deletePartialFile` membersihkan artefak, dan `ProcessingScreen` berpindah ke `ErrorScreen` dengan pesan yang bisa dibaca pengguna.

### 6.2 OOM guard diaktifkan kembali (`ffmpeg_service.dart`)

`_memoryGuardMessage()` (`ffmpeg_service.dart:565-605`) dievaluasi tepat setelah cek storage (`ffmpeg_service.dart:361-371`):

- **1080p ringan** (tanpa blend LUT, tanpa zoompan/blur/curves, tanpa efek visual) → tetap lolos tanpa scoring, mempertahankan perilaku cepat.
- **1080p berat** atau **2K/4K** → skor dihitung dari `DeviceCapabilityService.calculateComplexityScore` + bonus `+15` Dynamic Zoom, `+10` Chroma Shift, `+10` LUT blend, lalu dibandingkan `specs.maxComplexityScore` (RAM tersedia: `<4 GB → 40`, `4–6 GB → 70`, `>6 GB → 100`).
- Pesan penolakan berbahasa Indonesia dan actionable: menurunkan efek, mematikan Dynamic Zoom/Blurred Canvas, atau mengembalikan LUT Intensity ke 100%.

Efek gabungan: beban dikurangi **sebelum** FFmpeg jalan (mencegah OOM), dan jika tetap gagal, file 0 byte ditolak **sebelum** MediaStore (mencegah hang 99%).

---

## 7. Verifikasi

| Gate | Hasil |
|---|---|
| `flutter analyze` | **No issues found!** (5,4 s setelah format; 52,3 s run pertama) |
| `flutter test` | **238/238 All tests passed!** |
| `grep -rn "Output file is empty" lib/core/services/` | **1 match** — `media_scanner_service.dart:19` |
| `grep -n "setTabIndex(1)"` (dashboard / batch / bento) | 3 match — `dashboard_screen.dart:24`, `batch_queue_tab_screen.dart:35`, `bento_metric_grid.dart:85` |
| `setTabIndex(0)` | 0 match — **sengaja** (0 = Home; Studio = 1, lihat §4.1) |
| Microstock back | `microstock_news_screen.dart:170` `showBackButton: true` |
| `0ai_context/reports/175-fix-nav-bugs-and-render-hang.md` | Ada |
| `flutter build apk --release --split-per-abi` | Sukses, 144,1 s — `app-arm64-v8a-release.apk` 126.157.988 B, `app-armeabi-v7a-release.apk` 161.991.042 B, `app-x86_64-release.apk` 134.433.178 B |

Isi `lib/arm64-v8a/libapp.so` (9.634.696 B) diperiksa ulang: string `Output file is empty`, `Coming soon - rendering runs only while the app is open`, `RAM perangkat tidak cukup`, dan `Permanently Disabled` semuanya ditemukan, jadi APK memuat guard dan UI baru (bukan artefak lama).

Test yang sempat gagal saat toggle dihapus total (`settings_screen_test.dart:41-42` mengharapkan header `HARDWARE ACCELERATION` dan `BACKGROUND & ALERTS`) sudah hijau kembali setelah memilih opsi "label Coming Soon + disable" yang diizinkan prompt.

---

## 8. Risiko & Keterbatasan

1. **OOM guard bisa terasa konservatif** pada perangkat 4 GB: kombinasi blur + beberapa efek visual bisa melewati batas 40. Ini konsekuensi langsung permintaan mengaktifkan kembali guard untuk rantai berat; pesan error menyebutkan cara menurunkannya.
2. **Belum diuji di perangkat** — verifikasi hanya static + unit/widget test; hang 99% perlu direproduksi dengan video berat + LUT Intensity < 100% pada RMX1851.
3. **`settings_service.dart` menyimpan setter yang kini tak dipakai UI** (`setBackgroundProcessing`). Sengaja dibiarkan agar data lama tetap valid (dead-code yang disengaja, bukan regresi).
4. **`settings_screen.dart` kini 722 baris** — sudah melampaui batas 400 baris sebelum tugas ini; penambahan notice memperbesar pelanggaran lama. Kandidat pemecahan: `settings/alerts_card.dart`.
5. **MCP index basi** — lihat lampiran; semua nomor baris diambil dari filesystem, bukan graph.

---

## 9. Next

1. Build + install APK `arm64-v8a` ke RMX1851.
2. Uji ekspor video berat dengan LUT Intensity 50% dan 100%: pastikan 50% tidak memicu error guard, atau memunculkan pesan ramah jika RAM kurang.
3. Uji tombol Launch Studio, jump-to-studio Batch Queue, kartu Production Engine, dan back button Microstock News.
4. Pertimbangkan test graph untuk `ensureRenderable` (0-byte) — `test/` di luar whitelist siklus ini.

---

## MCP Evidence

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` | 3364 nodes / 8130 edges, `ready`, `indexed_at 2026-12-10T01:32:04Z`, `not_indexed.files_count: 103`, `watch: not_session_project` → **index mendahului Report 174/175**, sehingga line number di laporan ini diambil dari filesystem |
| `codebase-memory-mcp.search_graph` | `name_pattern: ".*RootNavigationScreen.*"` | 2 node: `RootNavigationScreen` (11-16), `_RootNavigationScreenState` (18-57) — konfirmasi satu-satunya shell navigasi |
| `codebase-memory-mcp.search_graph` | `name_pattern: ".*MediaScannerService.*"` | 1 class node `MediaScannerService` (5-43) — memastikan hanya ada satu jembatan MediaStore, jadi `media_scanner_service.dart` adalah padanan sah dari `gallery_service.dart` |
| `codebase-memory-mcp.trace_path` | `function_name: "processVideo"` | 39 callee, termasuk `_isHighOomRisk` yang **sudah tidak ada** di source (bukti index basi), serta `MediaScannerService` hop 2 dan `DeviceCapabilityService` hop 1 — mengonfirmasi dua titik intervensi guard |
| `filesystem-access.read_text_file` | `lib/core/services/ffmpeg_service.dart`, `media_scanner_service.dart`, `device_capability_service.dart` | Root cause ekspor & scoring RAM (§2, §6) |
| `filesystem-access.read_text_file` | `lib/features/settings/screens/settings_screen.dart`, `hardware_acceleration_card.dart`, `setting_toggle_row.dart` | Keputusan SET-01/SET-02 (§5) |
| `filesystem-access.read_text_file` | `lib/shared/widgets/top_app_bar.dart`, `floating_capsule_nav_bar.dart` | Implementasi back button & peta indeks tab (§4.1) |
| Shell — PowerShell `Select-String` | `"Output file is empty"` di `lib/core/services/*.dart` | 1 match (`media_scanner_service.dart:19`) |
| Shell — PowerShell `Select-String` | `setTabIndex\(` di dashboard/batch/bento | 3 match, semuanya `setTabIndex(1)` |
| Shell — flutter | `flutter analyze` / `flutter test` | 0 issues / 238 passed |
| Shell — dart | `dart format` pada 3 file yang diubah | 2 file diformat, diff tetap minimal |
