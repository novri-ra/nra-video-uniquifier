# Report 170 — Fix P0: Pipeline LUT (`hasVisual`, Fallback, `noCompress`)

**Tanggal:** 2026-12-12
**Tipe:** Fix (kode + konfigurasi build)
**Branch:** `development` @ `a47a0c6`
**Referensi audit:** Report 169 — `reports/169-audit-effect-pipeline.md` (FP-01, FP-02, FP-03)
**APK terverifikasi:** `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (126.157.988 B, 2026-12-12 09:26:23 +07:00)

---

## 1. Executive Summary

Report 169 menemukan tiga jalur di mana LUT terpilih dibuang tanpa error: (1) `hasVisual` mengabaikan `lutPath` sehingga ekspor jatuh ke `-c:v copy`, (2) `catch (_)` pada `buildVideoFilter` jatuh ke `_fallbackVideoFilter` yang tidak menerima LUT, dan (3) `resolveLutPath` menelan exception lalu `return null`.

Ketiganya sudah ditutup pada commit `a47a0c6`, dan `androidResources { noCompress += "cube" }` ditambahkan agar 32 aset `.cube` disimpan **STORED** (tanpa deflate) di dalam APK. Hasil verifikasi: `flutter analyze` 0 issue, 237 test lulus (+1 test baru `D5b`), dan 32/32 entri `.cube` di APK benar-benar uncompressed.

Perilaku baru yang penting untuk QA: **LUT saja (tanpa toggle visual lain) kini menghasilkan encode penuh** (`-filter_complex` + `lut3d`), **bukan** stream copy; dan LUT yang gagal di-resolve kini **menggagalkan render dengan pesan jelas**, bukan menghasilkan video tanpa grading.

---

## 2. Ruang Lingkup Perubahan (whitelist 5 file)

| File | Perubahan | Menutup |
|---|---|---|
| `lib/core/services/ffmpeg/ffmpeg_command_builder.dart` | `hasLut` + masuk ke `hasVisual` | FP-01 |
| `lib/core/services/filter_builders.dart` | early return sadar-LUT, `_fallbackVideoFilter(lutPath:)`, `catch (e, st)` + `debugPrint`, `debugPrintStack` | FP-01, FP-02 |
| `lib/core/services/ffmpeg/ffmpeg_file_helper.dart` | `resolveLutPath` melempar `Exception('Failed to resolve LUT: $e')` | FP-03 |
| `android/app/build.gradle.kts` | `androidResources { noCompress += "cube" }` | dukungan build |
| `test/ffmpeg_service_test.dart` | test regresi `D5b LUT-only export never falls back to -c:v copy` | FP-01 |

Tidak ada file lain yang disentuh (`lib/`, `test/`, `android/` di luar daftar di atas tetap utuh). Diff total: 5 file, +52 / −5.

---

## 3. Detail Perbaikan

### 3.1 `hasVisual` menghitung LUT (`ffmpeg_command_builder.dart:213-226`)

```dart
// A selected LUT is a visual stage on its own: without this, a LUT-only
// export falls through to `-c:v copy` and silently loses the grade.
final hasLut = lutPath != null && lutPath.isNotEmpty;
final hasVisual =
    modifyVisuals ||
    ...
    hasActiveEffects ||
    hasLut;
```

Dengan ini preset "Quick Export" (`modifyVisuals: false`, `upscale1080p: false`) atau toggle **Modify Visuals** yang dimatikan tidak lagi memaksa `-c:v copy` selama ada LUT terpilih.

### 3.2 Early return sadar-LUT (`filter_builders.dart:374-377`)

```dart
// A LUT needs the filtergraph even when no other visual stage is active.
if (!hasVisual && (lutPath == null || lutPath.isEmpty)) {
  return hasAudio ? 'copy' : '';
}
```

Kontrak `buildVideoFilter` (`''` / `copy` / simple / complex) tidak berubah untuk kasus tanpa LUT, sehingga seluruh test lama tetap valid.

### 3.3 Fallback tidak lagi membuang LUT (`filter_builders.dart:294-333`)

`_fallbackVideoFilter` mendapat parameter `String? lutPath`; graph fallback kini dibentuk dulu, lalu `_applyLut(graph, lutPath)` diterapkan sebelum return. LUT sengaja **tidak** diteruskan ke rekursi `buildVideoFilter`, agar kegagalan yang sama tidak berulang tanpa batas.

### 3.4 Kegagalan tidak lagi senyap (`filter_builders.dart:457-459`)

```dart
} catch (e, st) {
  debugPrint('[FilterBuilders] fallback triggered: $e');
  debugPrintStack(stackTrace: st, maxFrames: 8);
```

Sebelumnya `catch (_)` menelan semua error tanpa jejak log, sehingga mustahil membedakan "fallback dipakai" dari "pipeline normal".

### 3.5 `resolveLutPath` gagal keras (`ffmpeg_file_helper.dart:28-31`)

```dart
} catch (e) {
  debugPrint('[FfmpegFileHelper] resolveLutPath failed: ${e.runtimeType}');
  throw Exception('Failed to resolve LUT: $e');
}
```

Throw terjadi di `FfmpegService.processVideo` (`ffmpeg_service.dart:367`) **di luar** blok `try` render, jadi exception naik ke provider/screen dan tampil sebagai error ekspor. Sebelumnya `null` diperlakukan sebagai "tanpa LUT" dan ekspor tetap "sukses".

### 3.6 `noCompress` untuk `.cube` (`android/app/build.gradle.kts:21-25`)

```kotlin
androidResources {
    // Keep .cube LUTs stored, not deflated, so native lut3d reads stay
    // cheap and never depend on a decompression warm-up.
    noCompress += "cube"
}
```

Catatan kejujuran: LUT dibaca via `rootBundle` lalu diekstrak ke cache, sehingga `noCompress` **bukan** syarat kebenaran fungsi; ini optimasi + jaring keamanan agar aset tidak pernah bergantung pada jalur dekompresi.

---

## 4. Verifikasi

| Cek | Perintah | Hasil |
|---|---|---|
| Static analysis | `flutter analyze` | `No issues found!` (119,8 s) |
| Test suite | `flutter test` | **237 lulus, 1 gagal** (238 total) |
| Test regresi baru | `flutter test test/ffmpeg_service_test.dart --plain-name "D5b"` | `+1 All tests passed!` |
| `noCompress` hadir | `Select-String -Pattern "noCompress" android/app/build.gradle.kts` | 1 match (baris 24) |
| `hasLut` hadir | `Select-String -Pattern "lutPath != null && lutPath.isNotEmpty" lib/core/services/ffmpeg/ffmpeg_command_builder.dart` | 1 match (baris 215) |
| APK dibangun | `flutter build apk --release --split-per-abi` | 3 ABI: armeabi-v7a 154,5 MB · arm64-v8a 120,3 MB · x86_64 128,1 MB |
| APK lebih baru dari commit | mtime APK vs commit `a47a0c6` | APK 09:26:23 > commit 09:21:36 |
| Aset `.cube` uncompressed | `System.IO.Compression.ZipFile` pada `app-arm64-v8a-release.apk` | 32 entri `assets/flutter_assets/assets/luts/*.cube`, **32/32 STORED** (`CompressedLength == Length`) |

### Test regresi `D5b` (`test/ffmpeg_service_test.dart:1336`)

`buildCommand(lutPath: '/test.cube', modifyVisuals: false)` diuji dengan dua asersi: command **mengandung** `lut3d=` dan **tidak mengandung** `-c:v copy`. Ini mengunci FP-01 agar tidak kembali.

---

## 5. Known Issue (pre-existing, di luar whitelist)

`flutter test` menyisakan **satu** kegagalan:

- `test/widget_test.dart` › `ModifiersCard displays dynamic title and subtitle for resolution state`
- Penyebab: `RenderFlex overflow` pada viewport 320x480 (teks judul/subjudul).
- Status: **bukan regresi**. Test yang sama juga gagal sebelum perubahan ini (236/237 pada tree pra-fix), dan tidak menyentuh kode FFmpeg/LUT.
- Perbaikan memerlukan `test/widget_test.dart` / `modifiers_card.dart`, keduanya **di luar whitelist** tugas ini.

---

## 6. Dampak & Catatan QA

- **Ekspor LUT-only** kini meng-encode ulang (lebih lambat, kualitas terjaga) alih-alih copy; ini konsekuensi yang diinginkan.
- **LUT rusak / aset hilang** kini memunculkan error ekspor, bukan video tanpa grading — pastikan copy error di UI ramah (tidak membocorkan path absolut).
- `noCompress` menambah ukuran APK sedikit (32 file `.cube`), dapat diterima.
- Device validation di Realme 3 Pro masih **belum** dilakukan pada build ini (`adb devices` kosong saat pengerjaan).

---

## 7. Rollback

```bash
git reset HEAD~1 && git checkout -- lib/ android/ test/
```

atau `git revert a47a0c6` bila commit sudah terlanjur dibagikan.

---

## 8. Next

1. Install `app-arm64-v8a-release.apk` di Realme 3 Pro dan jalankan ekspor **LUT-only** (preset Quick Export + LUT) untuk konfirmasi output bergrading.
2. Uji jalur error: pilih LUT lalu hapus/rusak asetnya (atau injeksikan path invalid) → pastikan pesan error muncul, bukan ekspor diam-diam.
3. Selesaikan satu pre-existing widget test (`widget_test.dart`) pada tugas terpisah dengan whitelist yang sesuai.

---

## MCP Evidence

Index MCP **stale** relatif terhadap commit yang diaudit/diperbaiki (`indexed_at 2026-12-10T01:32:04Z`, `watch.watched: false`, 103 file belum ter-index). Semua nomor baris di laporan ini diverifikasi langsung dari sumber di disk via `filesystem-access`, bukan dari index.

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.list_projects` | — | 2 project; `nra_video_uniquifier` @ `development` |
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` | 3364 nodes / 8130 edges, status `ready`, `indexed_at 2026-12-10T01:32:04Z`, `watch.watched: false`, `not_indexed: 103 files` |
| `codebase-memory-mcp.search_graph` | `name_pattern: ".*hasVisual.*"` | 0 node — `hasVisual` adalah variabel lokal, bukan simbol graph (bukti negatif yang diharapkan) |
| `filesystem-access.read_text_file` | `ffmpeg_command_builder.dart` | `hasLut` baris 215, masuk `hasVisual` baris 226, `-c:v copy` baris 322 |
| `filesystem-access.read_text_file` | `filter_builders.dart` | early return LUT-aware 374-377, `_fallbackVideoFilter` 294-333, `return _applyLut` 456, log 458, `_applyLut` 510-511 |
| `filesystem-access.read_text_file` | `ffmpeg_file_helper.dart` | `throw Exception('Failed to resolve LUT: $e')` baris 30 |
| `filesystem-access.read_text_file` | `android/app/build.gradle.kts` | `noCompress += "cube"` baris 24 |
| `filesystem-access.read_text_file` | `test/ffmpeg_service_test.dart` | `D5b` baris 1336 |
| `filesystem-access.get_file_info` | `app-arm64-v8a-release.apk` | 126.157.988 B, modified 2026-12-12 09:26:23 |
| Shell — zip probe | `System.IO.Compression.ZipFile` | `cube_entries=32`, `stored_entries=32` |
| Shell — git | `git log -1 --format="%H %cI"` | `a47a0c6f9f6ace08c1a61b35202ba476361ea72f 2026-12-12T09:21:36+07:00` |
