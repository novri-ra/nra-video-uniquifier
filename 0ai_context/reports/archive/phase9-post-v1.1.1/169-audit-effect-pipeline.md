# Report 169 — Forensic Audit: Efek/LUT Pipeline (UI → FFmpeg)

**Tanggal:** 2026-12-11
**Tipe:** Audit (read-only) — tidak ada perubahan kode sumber
**Branch:** `development` @ `8eea154`
**Symptom yang diaudit:** Ekspor 1080p sukses, tetapi warna video tidak berubah walaupun LUT (mis. *High Contrast B&W*) sudah dipilih di UI.

---

## 1. Executive Summary

Pipeline LUT **tidak putus secara utuh**. Jalur `UI → Provider → Service → CommandBuilder → FilterBuilders` terbukti menyambung, dan `lut3d` benar-benar tersedia di binary FFmpeg yang dikirim (lihat §5). Kegagalan bersifat **kondisional dan senyap**: ada tiga kondisi di mana LUT dibuang tanpa error apa pun, sehingga ekspor tetap "sukses" dengan warna asli.

**Root cause utama (P0):** `hasVisual` di `FfmpegCommandBuilder.writeFilterAndCodecOptions` **tidak memperhitungkan `lutPath`**. Jika seluruh toggle visual mati — kondisi yang dihasilkan oleh preset bawaan **"Quick Export"** (`modifyVisuals: false`, `upscale1080p: false`) atau saat user mematikan toggle **"Modify Visuals"** — maka `buildVideoFilter` mengembalikan `'copy'`, builder menulis `-c:v copy`, dan **tidak ada `-filter_complex` sama sekali**. LUT tidak pernah sampai ke FFmpeg, tetapi state UI tetap menampilkan LUT terpilih dan ekspor tetap sukses.

Dua jalur senyap tambahan: `catch (_)` pada `buildVideoFilter` jatuh ke `_fallbackVideoFilter` yang **tidak punya parameter `lutPath`**, dan `resolveLutPath` menelan exception lalu `return null` tanpa log yang terlihat user.

---

## 2. Ruang Lingkup & Metode

- **Read-only.** Tidak ada file di `lib/` atau `test/` yang diubah.
- Trace statis end-to-end pada 7 file inti + verifikasi artefak build (APK).
- Verifikasi graph via `codebase-memory-mcp` (`trace_path` calls & data_flow, `search_graph`, `check_index_coverage`).
- Verifikasi artefak: isi `app-arm64-v8a-release.apk` (entri aset, isi `libavfilter.so`, `AssetManifest.bin`).
- Catatan kejujuran: index MCP berstatus `metadata_changed` (`indexed_at 2026-12-10T01:32:04Z`, sebelum commit LUT `18:08`). Semua nomor baris di laporan ini **diverifikasi ulang dari sumber di disk**, bukan dari index.

---

## 3. Aliran Data (terverifikasi)

```
modifiers_card.dart:596-602   provider.lutName = val        (DropdownButton onChanged)
        │
        ├─ setter  uniquifier_modifiers_mixin.dart:59-68    _lutName + SharedPreferences
        │
processing_screen.dart:171    lutName: provider.lutName      (single export)
batch_queue_provider.dart:175 lutName: config.lutName        (batch export)
        │
ffmpeg_service.dart:349       String? lutName                 (parameter processVideo)
ffmpeg_service.dart:367       resolvedLutPath = resolveLutPath(lutName)
ffmpeg_service.dart:403       lutPath: resolvedLutPath
        │
ffmpeg_command_builder.dart:49,123,202,253   teruskan lutPath
        │
ffmpeg_command_builder.dart:213-222          hasVisual  ◄──── LUT TIDAK dihitung
ffmpeg_command_builder.dart:227-254          FilterBuilders.buildVideoFilter(lutPath: …)
        │
filter_builders.dart:370      if (!hasVisual) return 'copy'  ◄──── LUT hilang di sini
filter_builders.dart:449      _applyLut(graph, lutPath)
filter_builders.dart:500-512  lut3d='<path>' → [vout_prelut] … [vout]
        │
ffmpeg_command_builder.dart:295  -filter_complex "…"  (hanya jika videoProcessed)
ffmpeg_command_builder.dart:317-319  else  -c:v copy   ◄──── LUT dibuang
```

**Kesimpulan aliran:** data LUT **tidak hilang** di UI→state→service (semua parameter diteruskan). Data hilang di **dua titik keputusan** pada lapisan builder/filter (§4).

---

## 4. Titik Kegagalan (failure points)

| ID | Severity | Lokasi | Efek | Terdeteksi user? |
|----|----------|--------|------|------------------|
| FP-01 | **P0** | `ffmpeg_command_builder.dart:213-222` + `filter_builders.dart:370` | LUT (dan seluruh visual) dibuang → `-c:v copy` | Tidak (ekspor sukses) |
| FP-02 | **P0** | `filter_builders.dart:450-466` + `:292-329` | Exception apa pun → fallback tanpa LUT | Tidak (tanpa log) |
| FP-03 | P1 | `ffmpeg_file_helper.dart:28-31` | Gagal ekstrak aset → `null` → LUT dilewati | Tidak (hanya debugPrint) |
| FP-04 | P2 | `ffmpeg_file_helper.dart:12-14` | Nama `.cube` relatif dipakai apa adanya → `lut3d` gagal buka file | Ya (ekspor gagal) |
| FP-05 | P2 | `ffmpeg_service.dart:187,254-267` | Perbaikan LUT hanya untuk preview, tidak untuk ekspor | — |
| FP-06 | P2 | `filter_builders.dart:163,245,249` | Sharpening/saturation/crop bergantung toggle lain | Tidak |
| FP-07 | P3 | `ffmpeg_service.dart:596-608` | Diagnosis pasca-render tidak memverifikasi warna/LUT | Tidak |
| FP-08 | P3 | artefak build | APK di disk (14:52) lebih tua dari commit LUT (18:08) | — |

---

### FP-01 (P0) — `hasVisual` mengabaikan `lutPath`; preset "Quick Export" mematikan seluruh visual

`hasVisual` tidak memuat `lutPath`, sehingga LUT tidak dianggap sebagai alasan untuk memproses video:

```dart
// lib/core/services/ffmpeg/ffmpeg_command_builder.dart:213-222
final hasVisual =
    modifyVisuals ||
    shouldUpscale ||
    enableHorizontalFlip ||
    enableBlurredCanvas ||
    enableDynamicZoom ||
    enableMicroOverlay ||
    enableFrameSkip ||
    enableChromaShift ||
    hasActiveEffects;      // lutPath TIDAK ada di sini
```

Konsekuensinya, `buildVideoFilter` langsung `return 'copy'`:

```dart
// lib/core/services/filter_builders.dart:370
if (!hasVisual) return hasAudio ? 'copy' : '';
```

Lalu builder menulis stream copy tanpa filter:

```dart
// lib/core/services/ffmpeg/ffmpeg_command_builder.dart:317-319
} else if (videoCopy || hasVisual) {
  buffer.write(' -c:v copy');
}
```

**Jalur reproduksi yang pasti (tanpa perlu setting manual):**

1. User menekan chip preset **"Quick Export"** di `lib/features/process/widgets/modifiers_card.dart:210-225`:
   ```dart
   modifyVisuals: false,
   upscale1080p: false,
   enableEnhanceAndDenoise: false,
   enableDeepAntiFingerprint: false,
   enableHorizontalFlip: false,
   enableBlurredCanvas: false,
   ```
2. `applyPreset` **tidak memiliki parameter `lutName`** (`uniquifier_preset_mixin.dart:7-27`), sehingga `provider.lutName` **tidak direset** — dropdown tetap menampilkan LUT terpilih.
3. User memilih LUT "High Contrast B&W" (state tersimpan, `modifiers_card.dart:596-602`).
4. Export → `hasVisual == false` → `-c:v copy` → **warna tidak berubah, ekspor sukses**.

Jalur kedua yang sama: user mematikan toggle **"Modify Visuals"** (`modifiers_card.dart:451-454`). Baris LUT (`:595`) berada **di luar** guard `if (provider.modifyVisuals)` (`:643`), jadi LUT tetap bisa dipilih sementara pipeline mengabaikannya.

> Ini adalah penjelasan paling konsisten dengan gejala: UI menampilkan LUT, progres berjalan normal, file keluar, warna tetap.

---

### FP-02 (P0) — `catch (_)` menukar graph ber-LUT dengan fallback tanpa LUT

```dart
// lib/core/services/filter_builders.dart:449-466
return _applyLut(graph, lutPath);
} catch (_) {                       // exception ditelan, tanpa log
  return _fallbackVideoFilter(...); // tidak meneruskan lutPath
}
```

`_fallbackVideoFilter` (`:292-329`) tidak punya parameter `lutPath` dan memanggil ulang `buildVideoFilter` tanpa LUT, sehingga **satu exception** pada penyusunan graph (mis. dari `orderEffectsByStage` / `_buildStageSegment`) cukup untuk menghapus LUT dari hasil ekspor sementara ekspor tetap sukses. Tidak ada `debugPrint`, tidak ada telemetri.

---

### FP-03 (P1) — `resolveLutPath` menelan kegagalan dan mengembalikan `null`

```dart
// lib/core/services/ffmpeg/ffmpeg_file_helper.dart:10-31
if (lutName.endsWith('.cube') || lutName.startsWith('/')) return lutName;
try {
  final target = File('${lutsDir.path}/$lutName.cube');
  if (!await target.exists() || await target.length() == 0) {
    final data = await rootBundle.load('assets/luts/$lutName.cube');
    await target.writeAsBytes(...);
  }
  return target.path;
} catch (e) {
  debugPrint('[FfmpegFileHelper] resolveLutPath failed: ${e.runtimeType}');
  return null;   // ← caller tidak membedakan "tidak ada LUT" vs "gagal resolve"
}
```

`processVideo` memperlakukan `null` sebagai "tidak ada LUT" (`ffmpeg_service.dart:367,403`) dan melanjutkan ekspor. Jadi kegagalan baca aset / tulis cache menjadi **LUT senyap hilang**, bukan error.

Catatan positif yang sudah benar:
- Path Android (`/data/user/0/<pkg>/cache/luts/...`) memakai **forward slash** dan tanpa spasi.
- `_applyLut` menormalkan backslash: `lutPath.replaceAll('\\', '/')` (`filter_builders.dart:502`).
- Cache hanya ditulis ulang jika file tidak ada / panjang 0 (tidak ada validasi header — lihat FP-08/§6).

---

### FP-04 (P2) — Nama `.cube` relatif dianggap path absolut

```dart
// ffmpeg_file_helper.dart:12-14
if (lutName.endsWith('.cube') || lutName.startsWith('/')) {
  return lutName;   // 'Cine-8-debarup.cube' dikembalikan sebagai path relatif
}
```

Nilai lama/persisted yang masih menyimpan nama ber-ekstensi (mis. hasil preset kustom lama, `uniquifier_preset_mixin.dart:78,171-172`) akan menghasilkan `lut3d='Cine-8-debarup.cube'`. FFmpeg tidak menemukan file → **ekspor gagal** (bukan senyap). Ini bukan gejala yang dilaporkan, tetapi tetap bug validitas input.

---

### FP-05 (P2) — Perbaikan LUT hanya di jalur preview

`_appendLutIfMissing` (`ffmpeg_service.dart:254-267`) memastikan preview selalu menambahkan `lut3d` bila graph belum memuatnya, dan hanya dipanggil dari `renderFilteredPreviewFrame` (`:187`). **Jalur ekspor tidak punya jaring pengaman setara**, sehingga preview bisa tampak benar sementara ekspor kehilangan LUT (FP-01/FP-02).

---

### FP-06 (P2) — Parameter efek lain bergantung pada toggle yang tidak berhubungan

| Parameter UI | Syarat agar masuk `filter_complex` | Lokasi |
|---|---|---|
| `sharpeningLevel` | `enableEnhanceAndDenoise == true` | `filter_builders.dart:245` |
| `saturationLevel` | `modifyVisuals == true` | `filter_builders.dart:249` |
| `cropZoomScale`, `rotateAngle` | `modifyVisuals == true` | `filter_builders.dart:163` |
| `enableMicroOverlay` (noise) | `modifyVisuals || enableMicroOverlay` | `filter_builders.dart:250-251` |
| `enableChromaShift` (curves) | independen | `filter_builders.dart:248` |

Slider Sharpening/Motion dapat dipindah tanpa efek apa pun bila "Denoise & Clarity" atau "Modify Visuals" mati — pola kegagalan senyap yang sama dengan LUT.

---

### FP-07 (P3) — Tidak ada verifikasi pasca-render untuk warna/LUT

`RenderDiagnosticService.inspectRenderedFile` memeriksa dimensi/truncation (`ffmpeg_service.dart:596-608`), bukan apakah `lut3d` benar-benar dieksekusi. Tidak ada cara mendeteksi "ekspor sukses tetapi filter tidak terpakai".

---

### FP-08 (P3) — Artefak APK lebih tua dari perbaikan

| Artefak | Timestamp |
|---|---|
| `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | 2026-12-10 **14:52:46** |
| Commit LUT `8eea154` | 2026-12-10 **18:08:40** |

APK di disk dibangun **sebelum** perbaikan dynamic LUT loading. Perangkat yang menguji APK ini menjalankan kode lama; kesimpulan "UI sudah diperbarui" tidak berlaku untuk APK tersebut. Perlu rebuild + reinstall sebelum validasi ulang.

Tambahan: cache LUT di `getTemporaryDirectory()` hanya divalidasi `length() > 0` (`ffmpeg_file_helper.dart:20`), tanpa cek header `LUT_3D_SIZE`/`TITLE` maupun checksum, sehingga file cache korup/terpotong akan dipakai ulang.

---

## 5. Yang Bukan Penyebab (sudah dieliminasi)

| Hipotesis | Bukti | Status |
|---|---|---|
| `lut3d` tidak dikompilasi di FFmpeg | `libavfilter.so` di `app-arm64-v8a-release.apk` mengandung string `lut3d`, `lutrgb`, `lutyuv`, `hqdn3d`, `unsharp`, `zoompan` | ❌ bukan penyebab |
| Aset LUT tidak ikut ter-package | APK berisi 32 `*.cube` + `.gitkeep` di `assets/flutter_assets/assets/luts/` | ❌ bukan penyebab |
| `AssetManifest` kosong / format salah | APK memuat `AssetManifest.bin` (bukan `.json`); 66 kemunculan `luts/` di manifest; kode memakai `AssetManifest.loadFromAssetBundle` (`modifiers_card.dart:749`) | ❌ bukan penyebab |
| Path LUT pakai backslash / spasi | Android temp path POSIX; `_applyLut` menormalkan `\` → `/` | ❌ bukan penyebab |
| Filtergraph rusak saat LUT disisipkan | `_applyLut` (`filter_builders.dart:500-512`) menangani graph sederhana, berlabel `[vout]`, dan canvas; ada test `D5 LUT applied after effects in complex graphs` (`test/ffmpeg_service_test.dart:1286-1329`) | ❌ bukan penyebab |
| `-filter_complex` tidak dipakai | Dipakai saat `videoProcessed` (`ffmpeg_command_builder.dart:279-295`) | ❌ bukan penyebab (kecuali FP-01) |
| FilePicker ekstensi salah | `allowedExtensions: ['cube']` di `modifiers_card.dart:922` | ✅ sudah benar |
| Exit code 0 palsu | `_executeFFmpeg` melempar exception jika `!ReturnCode.isSuccess` (`ffmpeg_service.dart:820-858`) | ❌ bukan penyebab |

---

## 6. Rekomendasi Perbaikan (belum dieksekusi)

Diurutkan berdasarkan dampak. **Tidak satu pun diterapkan pada audit ini.**

1. **[P0] Masukkan LUT ke kriteria `hasVisual`.**
   `ffmpeg_command_builder.dart:213-222` → tambahkan `|| (lutPath != null && lutPath.isNotEmpty)`. Setara: hitung `hasLut` di `processVideo` dan teruskan sebagai `hasVisual`.
   *Efek:* LUT-only export tidak lagi jatuh ke `-c:v copy`.

2. **[P0] Jangan buang LUT pada jalur fallback.**
   `filter_builders.dart:292-329` → tambahkan parameter `String? lutPath` pada `_fallbackVideoFilter`, teruskan dari `:451-465`, dan bungkus hasilnya dengan `_applyLut(...)`. Ganti `catch (_)` menjadi `catch (e, st)` + `debugPrint` agar kegagalan terlihat.

3. **[P0] Hormati LUT saat `!hasVisual` di level filter.**
   `filter_builders.dart:370` → `if (!hasVisual && (lutPath == null || lutPath.isEmpty)) return …` sehingga LUT sendirian tetap menghasilkan graph.

4. **[P1] Bedakan "tidak ada LUT" vs "gagal resolve".**
   `ffmpeg_file_helper.dart:28-31` → lempar exception (atau kembalikan hasil `Result`) saat `rootBundle.load` gagal; `processVideo` menampilkan error yang jelas alih-alih diam-diam melanjutkan.

5. **[P1] Samakan jaring pengaman ekspor dengan preview.**
   Terapkan `_appendLutIfMissing(...)` (atau ekivalen) pada `command` sebelum `_executeFFmpeg`, dengan tetap menjaga idempoten (tidak double-apply).

6. **[P1] Validasi aset LUT saat resolve.**
   Cek header `LUT_3D_SIZE` (dan `TITLE`) sebelum menulis/memakai cache; invalidasi cache bila header tidak ada.

7. **[P2] Tangani nama `.cube` relatif.**
   `ffmpeg_file_helper.dart:12-14` → hanya lewati sebagai path bila `startsWith('/')` atau `RegExp(r'^[A-Za-z]:[\\/]')`; nama ber-ekstensi tanpa direktori harus di-resolve ke `assets/luts/`.

8. **[P2] Jadikan dependensi slider eksplisit di UI.**
   Disable slider Sharpening saat `enableEnhanceAndDenoise == false`, dan slider Saturation/Crop saat `modifyVisuals == false`, atau hapus gating di builder.

9. **[P2] Reset/pertahankan LUT secara eksplisit pada preset.**
   Tambahkan `String? lutName` ke `applyPreset` (`uniquifier_preset_mixin.dart:7-27`) agar perilaku "preset mengganti LUT" vs "preset mempertahankan LUT" menjadi keputusan sadar, bukan efek samping.

10. **[P3] Telemetri & diagnosis.**
    Catat `lut3d` presence + path hash pada log ekspor; perluas `RenderDiagnosticService` untuk memverifikasi filter yang diharapkan (mis. dari command string) vs yang dieksekusi.

11. **[P3] Rebuild artefak.**
    `flutter build apk --release --split-per-abi` setelah perbaikan, lalu reinstall sebelum validasi di Realme 3 Pro.

---

## 7. Rencana Verifikasi (untuk task perbaikan berikutnya)

1. **Repro pertama:** preset "Quick Export" + LUT → ekspor → buktikan output identik (copy) **sebelum** patch.
2. **Unit test baru (wajib):** `buildCommand(lutPath: '/x.cube', modifyVisuals: false, upscale1080p: false)` harus memuat `lut3d=` dan **tidak** memuat `-c:v copy`.
3. **Unit test fallback:** paksa exception di `buildVideoFilter` → graph hasil fallback tetap memuat `lut3d=`.
4. **Regression:** `flutter analyze --fatal-infos` = 0 issue, `flutter test` = baseline hijau (237 test; 1 kegagalan lama `ModifiersCard displays dynamic title and subtitle…` sudah ada sebelum perubahan LUT dan bukan regresi).
5. **Device:** `adb logcat | Select-String "lut3d|FFmpeg Audit"` saat ekspor — pastikan `lut3d='…'` muncul di `-filter_complex`, lalu bandingkan frame sebelum/sesudah.

---

## 8. Catatan Prosedural

- `0ai_context/index.json` saat ini berisi `next_report_number: 168` dan report terakhir yang terdaftar adalah **167**. Prompt menetapkan nomor **169**, sehingga **168 tidak terpakai**. Laporan ini dibuat sebagai `169` sesuai instruksi; index **tidak** diubah karena whitelist audit hanya mengizinkan file laporan.
- Tidak ada perubahan pada `lib/`, `test/`, atau konfigurasi build.

---

## MCP Evidence

| # | Tool | Query | Hasil |
|---|------|-------|-------|
| E1 | `codebase-memory-mcp.list_projects` | `{format:"json"}` | 2 project; `nra_video_uniquifier`, branch `development` |
| E2 | `codebase-memory-mcp.index_status` | `{project:"nra_video_uniquifier"}` | 3364 node, 8130 edge, `status: ready`, `indexed_at: 2026-12-10T01:32:04Z`, `watch.watched:false` |
| E3 | `codebase-memory-mcp.check_index_coverage` | 7 path inti | 7/7 `no_recorded_issue`, semua `freshness: metadata_changed` → nomor baris diverifikasi ulang dari disk |
| E4 | `codebase-memory-mcp.trace_path` | `function_name:"_applyLut"`, direction `both`, depth 3 | callers 3 (`buildVideoFilter`, `_fallbackVideoFilter`, file node), callees 0 |
| E5 | `codebase-memory-mcp.trace_path` | `function_name:"buildVideoFilter"`, depth 2 | callees 18 (termasuk `_applyLut` hop 1, `_fallbackVideoFilter` hop 1); callers 2 |
| E6 | `codebase-memory-mcp.trace_path` | `function_name:"processVideo"`, depth 2 | callees 31 (termasuk `FfmpegCommandBuilder.buildCommand`, `_executeAndExport`, `_executeFFmpeg`); callers 0 (entry via layar) |
| E7 | `codebase-memory-mcp.trace_path` | `function_name:"_appendLutIfMissing"` | caller 1: `renderFilteredPreviewFrame` (bukti FP-05) |
| E8 | `codebase-memory-mcp.trace_path` | `qn:…FfmpegCommandBuilder.buildCommand`, `mode:"data_flow"`, `parameter_name:"lutPath"`, depth 3 | 12 callee; edge ke `FilterBuilders` (2) dan `writeFilterAndCodecOptions` (1) → `lutPath` sampai ke filter layer |
| E9 | `codebase-memory-mcp.trace_path` | `qn:…FfmpegService.processVideo`, `mode:"data_flow"`, `parameter_name:"lutName"` | 31 callee; termasuk `FfmpegFileHelper` (resolve) dan `buildCommand` (forward) |
| E10 | `codebase-memory-mcp.trace_path` | `function_name:"buildCommand"`, direction `inbound` | 1 caller: `FfmpegService.processVideo` (satu-satunya jalur ekspor) |
| E11 | `codebase-memory-mcp.get_file_outline` | `lib/core/services/filter_builders.dart` | 23 deklarasi (`buildVideoFilter`, `_applyLut`, `_fallbackVideoFilter`, `_buildFiltersList`, …) |
| E12 | `codebase-memory-mcp.get_file_outline` | `lib/core/services/ffmpeg/ffmpeg_command_builder.dart` | 6 deklarasi (`buildCommand`, `writeFilterAndCodecOptions`, `writeInputOptions`, …) |
| E13 | `codebase-memory-mcp.search_graph` | `name_pattern:".*[Ll]ut.*"`, limit 60 | 99 baris, 60 ditampilkan; simbol kunci `FilterBuilders._applyLut`, `FfmpegService._appendLutIfMissing`, `_LutSelectorRow` |
| E14 | `grep` (repo) | `resolveLutPath\|lutPath\|lutName` | 56 match di 9 file — rantai parameter lengkap dari UI sampai `FfmpegCommandBuilder` |
| E15 | `grep` (repo) | `lut3d\|-filter_complex\|-c:v copy` | 15 match; `-filter_complex` hanya `ffmpeg_command_builder.dart:295`, `-c:v copy` di `:318` |
| E16 | arsip APK (`System.IO.Compression`) | entri `assets/flutter_assets/assets/luts/*` | 33 entri (32 `.cube` + `.gitkeep`), termasuk `high_contrast_bw.cube` |
| E17 | arsip APK | `AssetManifest.bin` | 3930 byte; 66 kemunculan `luts/`; memuat `luts/Cine-1-debarup.cube` dan `luts/high_contrast_bw.cube` |
| E18 | ekstraksi `lib/arm64-v8a/libavfilter.so` | substring ASCII | `lut3d:True`, `lutrgb:True`, `lutyuv:True`, `hqdn3d:True`, `unsharp:True`, `zoompan:True` |
| E19 | `git log` | `--format:"%h %ad %s" --date=iso` | HEAD `8eea154` 2026-12-10 18:08:40; APK mtime 2026-12-10 14:52:46 (FP-08) |

**Batasan evidence:** E4–E13 adalah graph statis, bukan runtime trace; index `metadata_changed` sehingga nomor baris dikutip dari pembacaan sumber langsung (bukan dari index). E16–E18 memvalidasi artefak build saat ini, bukan APK yang terpasang di perangkat user.
