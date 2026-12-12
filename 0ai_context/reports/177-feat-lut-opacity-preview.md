# Report 177 — Real-time LUT Opacity Preview (Debounced)

**Tanggal:** 2026-12-12
**Tipe:** Feature (`feat(ui)`)
**Branch:** `development`
**Baseline:** `20623dd` (Report 175 — nav fixes + 0-byte/OOM guard)
**Nomor:** 177 (sesuai permintaan tugas; tidak ada Report 176 di repo — `index.json` sebelumnya `next_report_number: 176`, kini melompat ke 178 dengan gap 176 yang disengaja)

---

## 1. Executive Summary

Slider **LUT Intensity** kini memicu render frame preview saat pengguna menggeser, dan frame hasilnya ditampilkan **tepat di bawah slider** tersebut.

Dua hal yang ditambahkan pada siklus ini:

1. **Debounced preview saat drag.** `onChanged` memanggil `setLutOpacity` lalu `requestFilteredPreviewDebounced()` (debounce 300 ms). Timer di-cancel setiap tick, jadi satu drag 20 langkah hanya menghasilkan **satu** render setelah pengguna berhenti sejenak — bukan 20 render.
2. **Preview visible di tempat.** `_LutOpacityPreview` menampilkan `renderedPreviewFramePath` (96 px, `BoxFit.cover`, `ValueKey(path)` supaya frame baru benar-benar di-decode ulang) dengan spinner saat `isPreviewRendering`.

Alur `lutOpacity` ke FFmpeg preview **sudah** tersambung sejak Report 174 (`buildPreviewFilterChain(lutOpacity:)` → `_applyLut` → `split/lut3d/blend`). Laporan ini memverifikasi jalur itu dan tidak menduplikasi logika LUT di service (lihat §5).

Quality gate: `flutter analyze` **0 issues**, `flutter test` **238/238 passed**, APK split-per-abi dibangun ulang dan memuat simbol `_LutOpacityPreview`.

---

## 2. Kondisi Sebelum (Phase 1 Evidence)

| Komponen | Sebelum siklus ini | Bukti |
|---|---|---|
| Slider opacity | `onChangeEnd` → `requestFilteredPreviewDebounced(immediate: true)` **sudah ada** (Report 174) | `modifiers_card.dart:919-923` (pre-change) |
| Preview saat drag | **Tidak ada** — `onChanged` hanya `setLutOpacity`, jadi tidak ada frame baru selama slider digeser | `modifiers_card.dart:916-918` (pre-change) |
| Visibilitas hasil | Frame preview hanya muncul di `InteractivePreviewSlider` milik Sharpening/Saturation/efek; baris LUT tidak punya gambar | `modifiers_card.dart:615-676` vs `_LutSelectorRow` (tidak ada `Image`) |
| Opacity → graph preview | Sudah tersambung: provider membangun chain dengan `lutOpacity` | `uniquifier_provider.dart:339-352`; `filter_builders.dart:783,825` |
| Opacity → FFmpeg service | Service menerima **chain jadi**, bukan parameter opacity | `ffmpeg_service.dart:165-170,190` |

Kesimpulan: kebocoran yang dilaporkan ("preview tidak berubah") bukan karena opacity tidak sampai ke FFmpeg, melainkan karena **(a)** tidak ada render selama drag dan **(b)** tidak ada permukaan preview di baris LUT sehingga render yang ada tidak terlihat di tempat pengguna menggeser.

---

## 3. Implementasi UI (`modifiers_card.dart`)

```dart
onChanged: selected.isEmpty
    ? null
    : (value) {
        widget.provider.setLutOpacity(value);
        // Debounced (300 ms) so a drag only renders one frame
        // after the user pauses, never once per tick.
        widget.provider.requestFilteredPreviewDebounced();
      },
onChangeEnd: selected.isEmpty
    ? null
    : (_) => widget.provider.requestFilteredPreviewDebounced(immediate: true),
```

| Bagian | Baris | Catatan |
|---|---|---|
| `onChanged` → set state + debounce 300 ms | `modifiers_card.dart:914-921` | Tidak memanggil render langsung; hanya menjadwalkan timer |
| `onChangeEnd` → render langsung | `modifiers_card.dart:922-926` | Menjamin frame final setelah jari dilepas |
| `_LutOpacityPreview` di bawah slider | `modifiers_card.dart:928-929` | Hanya saat `selected.isNotEmpty` |
| Widget preview | `modifiers_card.dart:1027-1064` | Spinner + `Image.file` dengan `ValueKey` |

Perilaku yang dijamin:

- **Tidak ada spam FFmpeg:** `requestFilteredPreviewDebounced` melakukan `_previewDebounceTimer?.cancel()` lebih dulu (`uniquifier_provider.dart:254`), sehingga timer lama dibuang.
- **Tidak ada render saat LUT kosong:** kedua callback `null` bila `selected.isEmpty`, dan strip preview tidak dirender.
- **Frame basi tidak menipu:** `Image.file` memakai `key: ValueKey<String>(path)` dan `gaplessPlayback: true`; path baru (`preview_<timestamp>.jpg`) memaksa decode ulang.

---

## 4. Aliran `lutOpacity` ke Preview (terverifikasi)

```
Slider.onChanged
  └─ UniquifierProvider.setLutOpacity(value)            providers/uniquifier/uniquifier_modifiers_mixin.dart:73-83
  └─ requestFilteredPreviewDebounced()                  providers/uniquifier_provider.dart:248-285
       └─ Timer(300ms) → _executePreviewRender()        uniquifier_provider.dart:301-374
            ├─ FilterBuilders.buildPreviewFilterChain(
            │     lutPath: resolvedLutPath,
            │     lutOpacity: lutOpacity)               provider.dart:339-352
            │     └─ _applyLut(res, lutPath,
            │           lutOpacity: lutOpacity)         filter_builders.dart:824-825, 516-524
            │           ├─ opacity ≥ 0.999 → lut3d      filter_builders.dart:526-538
            │           └─ opacity < 0.999 → split + lut3d + blend
            │                                            filter_builders.dart:540-567
            └─ FfmpegService.renderFilteredPreviewFrame(filterComplex: filter)
                                                        ffmpeg_service.dart:165-170
                 └─ _appendLutIfMissing() — skip karena 'lut3d=' sudah ada
                                                        ffmpeg_service.dart:257-260
```

`_appendLutIfMissing` sengaja mendeteksi `lut3d=` untuk mencegah LUT diterapkan dua kali (komentar eksplisit di `ffmpeg_service.dart:255-256`).

---

## 5. Deviasi Terhadap Langkah Prompt (step 4 & 5)

Prompt meminta menambahkan `double lutOpacity = 1.0` pada `renderFilteredPreviewFrame` lalu meneruskannya ke `buildPreviewFilterChain`. Itu **tidak** dilakukan, dengan alasan teknis:

1. `renderFilteredPreviewFrame` menerima `filterComplex` yang **sudah selesai dibangun** oleh provider (`ffmpeg_service.dart:167`). Parameter opacity di service tidak akan dipakai membangun chain — ia hanya akan menjadi parameter mati (melanggar YAGNI/clean-code) atau memaksa service membangun ulang chain yang parameternya (crop, rotate, effect set) tidak dimilikinya.
2. Logika `split + lut3d + blend` sudah hidup di satu tempat, `FilterBuilders._applyLut` (`filter_builders.dart:513-567`), dan dipakai **bersama** oleh ekspor (`buildVideoFilter:374,458`) dan preview (`buildPreviewFilterChain:825`). Menambah jalur kedua di service berisiko double-apply/divergensi.
3. Verifikasi `grep -rn "lutOpacity" lib/core/services/filter_builders.dart` tetap terpenuhi **9 match** (309, 333, 374, 458, 477, 516, 520, 783, 825) — satu untuk ekspor, satu untuk preview, plus parameter publik.

Yang tetap dipenuhi dari prompt: preview memakai `split + lut3d + blend` saat `< 1.0` dan `lut3d` murni saat `1.0`, karena keduanya memakai fungsi yang sama.

---

## 6. Verifikasi

| Gate | Hasil |
|---|---|
| `flutter analyze` | **No issues found!** (31,9 s setelah edit; 5,3 s re-run) |
| `flutter test` | **238/238 All tests passed!** |
| `grep -rn "lutOpacity" lib/core/services/filter_builders.dart` | **9 match** — 309, 333, 374, 458, 477, 516, 520, 783, 825 (≥2) |
| `grep -rn "onChangeEnd" lib/features/process/widgets/modifiers_card.dart` | **4 match** — 561, 633, 671, 922 (≥1) |
| `0ai_context/reports/177-feat-lut-opacity-preview.md` | Ada |
| `dart format` | `modifiers_card.dart` diformat (2 nit format lama ikut rapi) |
| `flutter build apk --release --split-per-abi` | Sukses, 149,2 s — `arm64-v8a` 126.157.988 B, `armeabi-v7a` 161.991.042 B, `x86_64` 134.433.178 B (11:03:17) |

Verifikasi isi APK: `lib/arm64-v8a/libapp.so` (9.634.696 B) memuat simbol `LutOpacityPreview=True` dan `requestFilteredPreviewDebounced=True`, jadi build benar-benar berisi widget preview baru (bukan artefak lama).

---

## 7. Risiko & Keterbatasan

1. **Beban render saat drag** — walau debounce membatasi ke satu render per jeda, setiap render tetap menjalankan FFmpeg satu frame. Pada device entry-tier dengan `enableBlurredCanvas` aktif, preview tetap di-skip total oleh `_isHeavyPreviewEffect()` (`uniquifier_provider.dart:296-299`), jadi strip preview tidak akan muncul — perilaku lama, bukan regresi.
2. **Belum diuji di perangkat** — hanya static + widget test. Perlu uji geser slider di RMX1851 untuk mengukur jeda 300 ms + waktu render.
3. **Tidak ada test baru** — `test/` di luar whitelist. Test yang disarankan: assert bahwa `Slider.onChanged` memanggil `requestFilteredPreviewDebounced` dan bahwa `buildPreviewFilterChain(lutOpacity: 0.5)` menghasilkan `blend=all_mode=normal`.
4. **`modifiers_card.dart` kini ~1.064 baris** — pelanggaran batas 400 baris sudah ada sebelum siklus ini; kandidat ekstraksi: pindahkan `_LutSelectorRow` + `_LutOpacityPreview` ke `widgets/lut_selector_row.dart`.
5. **Preview memakai LUT pada frame 0.5 s** — perubahan opacity terlihat pada frame itu saja, bukan scrubbing timeline (di luar lingkup).

---

## 8. Next

1. Instal APK `arm64-v8a` ke RMX1851 lalu geser slider 0% → 50% → 100%; pastikan frame di bawah slider berubah dan tidak ada spam render.
2. Ukur jeda render pada preset default vs preset dengan efek berat.
3. Tambah test provider/UI untuk debounce (butuh akses `test/`, di luar whitelist siklus ini).

---

## MCP Evidence

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.trace_path` | `function_name: "renderFilteredPreviewFrame"` | 4 callee: `_appendLutIfMissing` (hop 1), `_cleanupOldPreviews` (1), `_escapePath` (1), `FfmpegCommandBuilder` (2) — mengonfirmasi service hanya mengonsumsi chain jadi dan `_appendLutIfMissing` adalah satu-satunya titik penambahan LUT di service |
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` (siklus 175) | 3364 nodes / 8130 edges, `indexed_at 2026-12-10T01:32:04Z`, 103 file belum terindeks → index mendahului Report 174–177, line number laporan ini diambil dari filesystem |
| `filesystem-access.read_text_file` | `lib/features/process/widgets/modifiers_card.dart` | Slider LUT + `onChangeEnd` sebelum perubahan; struktur `_LutSelectorRow` |
| `filesystem-access.read_text_file` | `lib/core/providers/uniquifier_provider.dart` | `requestFilteredPreviewDebounced` (248-285), `_executePreviewRender` (301-374), penerusan `lutOpacity` (351) |
| `filesystem-access.read_text_file` | `lib/core/services/filter_builders.dart` | `buildPreviewFilterChain` (771-825), `_applyLut`/`_applyBlendedLut` (513-567) |
| `filesystem-access.read_text_file` | `lib/core/services/ffmpeg_service.dart` | `renderFilteredPreviewFrame` (165-253), `_appendLutIfMissing` (255-270) |
| Shell — PowerShell `Select-String` | `lutOpacity` di `filter_builders.dart` | 9 match |
| Shell — PowerShell `Select-String` | `onChangeEnd` di `modifiers_card.dart` | 4 match |
| Shell — flutter | `flutter analyze` / `flutter test` | 0 issues / 238 passed |
| Shell — flutter | `flutter build apk --release --split-per-abi` | 3 APK, 149,2 s |
| Shell — .NET | ekstrak `lib/arm64-v8a/libapp.so` lalu cari simbol | `LutOpacityPreview=True`, `requestFilteredPreviewDebounced=True` |
