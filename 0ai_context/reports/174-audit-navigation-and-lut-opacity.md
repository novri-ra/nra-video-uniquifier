# Report 174 — Navigation & Settings Audit + LUT Opacity Slider

**Tanggal:** 2026-12-12
**Tipe:** Audit + feature (`feat(lut)`)
**Branch:** `development`
**Baseline:** `6d5ae3b` (Report 173, v1.1.1 terpasang di Realme 3 Pro)

---

## 1. Executive Summary

Dua pekerjaan diselesaikan dalam satu siklus:

1. **Audit navigasi & menu (read-only).** Seluruh layar, edge navigasi, dan item `SettingsScreen` dipetakan. Tidak ditemukan layar *orphan* atau *dead-end* mutlak, tetapi ditemukan **2 bug navigasi P1** (tombol "Launch Studio" dan "jump to studio" mendarat di tab History, bukan Studio), **1 tujuan tap yang tidak masuk akal** (kartu Production Engine → History), **1 layar tanpa tombol back in-app** (Microstock News), serta **2 toggle yang tidak berefek** (Background Processing, Hardware Acceleration).
2. **Fitur LUT opacity.** Slider `LUT Intensity` 0.0–1.0 ditambahkan, dipersistenkan (`app_lut_opacity`), dan diterapkan di FFmpeg lewat `split` + `lut3d` + `blend=all_mode=normal:all_opacity=X`. Nilai `1.0` tetap memakai jalur absolut lama sehingga tidak ada regresi.

Quality gate: `flutter analyze` **0 issues**, `flutter test` **238/238 passed**, APK split-per-abi dibangun ulang dan diverifikasi memuat string fitur baru.

---

## 2. Cakupan & Deviasi Whitelist

Whitelist prompt hanya memuat 4 file kode. Untuk membuat fitur benar-benar sampai ke FFmpeg (bukan sekadar UI), whitelist diperluas **5 file** (disetujui saat eksekusi):

| File tambahan | Alasan |
|---|---|
| `lib/core/services/settings_service.dart` | Key + getter/setter `app_lut_opacity` |
| `lib/core/providers/uniquifier_provider.dart` | Restore opacity saat init + preview chain |
| `lib/core/services/ffmpeg_service.dart` | `processVideo` → `buildCommand` |
| `lib/features/process/screens/processing_screen.dart` | Call site ekspor tunggal |
| `lib/core/providers/batch_queue_provider.dart` | Call site ekspor batch |

Tidak ada file di `test/` atau `android/` yang diubah.

---

## 3. Peta Navigasi

### 3.1 Tab utama (`root_navigation_screen.dart:19-51`)

| Index | Label nav bar | Screen | State |
|---|---|---|---|
| 0 | Home | `DashboardScreen` | `IndexedStack`, lazy-mount (`_initializedTabs`) |
| 1 | Studio | `ProcessScreen` | idem |
| 2 | History | `RecentHistoryScreen` | idem |
| 3 | Profile | `ProfilePlaceholderScreen` | idem |

Label terverifikasi di `floating_capsule_nav_bar.dart:23,29,36,42`. Perpindahan tab memakai `provider.setTabIndex(index)` (`root_navigation_screen.dart:49-50`), sehingga index 2 = **History**.

### 3.2 Edge navigasi non-tab

| Dari | Aksi | Ke | Bukti |
|---|---|---|---|
| Semua layar | Ikon settings di `TopAppBar` | `SettingsScreen` (push) | `top_app_bar.dart:28-35, 81-98` |
| Dashboard | Ikon settings eksplisit | `SettingsScreen` | `dashboard_screen.dart:17-21, 30` |
| Dashboard | Kartu "Production Engine" | `setTabIndex(2)` | `bento_metric_grid.dart:79-86` |
| Dashboard | Kartu "Asset Staging" | `BatchQueueTabScreen` (push) | `bento_metric_grid.dart:96-105` |
| Dashboard | Live Intel ticker | `MicrostockNewsScreen` (push) | `live_intel_ticker_card.dart:59-61` |
| Process | Tombol proses | `ProcessingScreen` / `BatchProcessingScreen` | `process_screen.dart:98-104` |
| Batch Queue | Tombol mulai | `BatchProcessingScreen` | `batch_queue_tab_screen.dart:86-88` |
| Processing | Sukses / gagal | `SuccessScreen` / `ErrorScreen` (`pushReplacement`) | `processing_screen.dart:93-103` |
| Success | Selesai | `popUntil(isFirst)` | `success_screen.dart:203` |
| Error | Retry / Close | `pop()` / `popUntil(isFirst)` | `error_screen.dart:331, 348-349` |

### 3.3 Status dead-end

Tidak ada layar yang benar-benar terkunci:

- `ProcessingScreen` memakai `PopScope(canPop: false)` + dialog konfirmasi + tombol Cancel (`processing_screen.dart:248-252, 482-487`).
- `SuccessScreen`/`ErrorScreen` punya tombol keluar eksplisit, meski `TopAppBar` tanpa back (`success_screen.dart:181`, `error_screen.dart:16`).
- `BatchQueueTabScreen` memakai `showBackButton: Navigator.canPop(context)` (`batch_queue_tab_screen.dart:27-30`) dan hanya dibuka via push, jadi back selalu tersedia.
- `MicrostockNewsScreen` **tidak** punya back in-app (lihat NAV-04).

---

## 4. Temuan Audit (prioritas)

| ID | Sev | Temuan | Bukti |
|---|---|---|---|
| NAV-01 | **P1** | Tombol "LAUNCH STUDIO DEDUPLICATION" memanggil `_openStudioTab` yang men-set tab **2 (History)**, bukan tab 1 (Studio). | `dashboard_screen.dart:23-25`; label tombol `seasonal_hero_card.dart:186-194`; index tab `floating_capsule_nav_bar.dart:23-42` |
| NAV-02 | **P1** | Empty state Batch Queue "jump to studio" juga `setTabIndex(2)` → History. | `batch_queue_tab_screen.dart:33-36` |
| NAV-03 | P2 | Tap kartu "Production Engine" (menampilkan FPS/codec/HW accel) membuka tab History — tujuan tidak relevan; seharusnya Settings/Studio. | `bento_metric_grid.dart:79-86` |
| NAV-04 | P2 | `MicrostockNewsScreen` tidak menampilkan tombol back in-app; `TopAppBar` default `showBackButton=false`, layar ini hanya bisa ditinggalkan lewat system back. | `microstock_news_screen.dart:168-171`; `top_app_bar.dart:21` |
| NAV-05 | P3 | Tab Profile adalah placeholder "available soon" — fitur belum ada tetapi tampil di nav utama. | `profile_placeholder_screen.dart:8-10, 77` |
| NAV-06 | P3 | `history_screen.dart` hanya alias mati (`typedef HistoryScreen`), tidak direferensikan siapa pun. | `history_screen.dart:1-7` |
| SET-01 | P2 | Toggle "Background Processing" inert: hanya dibaca/ditulis oleh layar Settings, tidak dikonsumsi service mana pun. | `settings_screen.dart:44-53, 124-127, 273-278`; `settings_service.dart:169-172`; grep tidak menemukan consumer lain |
| SET-02 | P2 | Toggle "Hardware Acceleration" inert terhadap pipeline: builder menulis `-hwaccel none` dan parameter `enableHardwareAcceleration` sengaja diabaikan. | `ffmpeg_command_builder.dart:57-59, 143-147`; `settings_service.dart:145` |
| SET-03 | P3 | Kontrol FPS duplikat di dua layar (state sama). | `settings_screen.dart:206-229` vs `modifiers_card.dart:514-521` |
| SET-04 | P3 | Kontrol preset duplikat: `PresetProfileCard` dan `PresetChipRow` sama-sama memanggil `provider.applyPreset`. | `preset_profile_card.dart:27,54,78`; `modifiers_card.dart:115-233` |
| SET-05 | P3 | Thermal throttle berfungsi di FFmpeg (`-threads 4`) tetapi tidak punya kontrol UI; hanya bisa lewat config preset. | `ffmpeg_command_builder.dart:147`; `uniquifier_preset_mixin.dart:156-157`; tidak ada `toggleThermalThrottle` di UI |

**Catatan duplikasi yang wajar (bukan bug):** preset cepat di Studio vs preset lengkap di Settings, dan toggle upscale di Studio vs *default resolution* di Settings, adalah dua permukaan untuk state yang sama. Dibiarkan, tetapi dicatat agar tidak bertambah.

### 4.1 Inventaris `SettingsScreen` (`settings_screen.dart:136-153`)

| Urutan | Item | Lokasi | Status |
|---|---|---|---|
| 1 | Language | 162-167 | Aktif |
| 2 | Appearance & Theme | 169-177 | Aktif |
| 3 | Preset Profiles | 184-189 | Aktif (duplikat SET-04) |
| 4 | Video Encoding Codec | 191-199 | Aktif |
| 5 | Target Framerate | 201-229 | Aktif (duplikat SET-03) |
| 6 | Default Resolution Upscale | 237-246 | Aktif |
| 7 | Super-Resolution Engine | 248-256 | Aktif |
| 8 | Hardware Acceleration | 258-266 | **Inert (SET-02)** |
| 9 | Background Processing | 268-278 | **Inert (SET-01)** |
| 10 | Notification Sound | 387-393 | Aktif — dipakai `notification_service.dart:347` |
| 11 | Test Notification | 400-458 | Aktif |
| 12 | Export Folder Location | 285-294 | Aktif |
| 13 | Storage & Cache Maintenance | 296-301 | Aktif |
| 14 | App Info | 303 | Aktif |

Tidak ada menu yang benar-benar duplikat identik; yang ada adalah dua permukaan untuk state yang sama (SET-03/SET-04).

---

## 5. Implementasi LUT Opacity

### 5.1 State & persistensi

| Bagian | Perubahan | Bukti |
|---|---|---|
| Setting key | `app_lut_opacity` + `getLutOpacity()`/`setLutOpacity()` (clamp 0–1) | `settings_service.dart:136, 433-441` |
| State | `_lutOpacity = 1.0`, getter `lutOpacity`, `setLutOpacity()` (clamp + persist + notify) | `uniquifier_modifiers_mixin.dart:26, 72-83` |
| Restore | `internalSetModifiersFromSettings(..., lutOpacity)` | `uniquifier_modifiers_mixin.dart:121, 149`; `uniquifier_provider.dart:124, 153` |

### 5.2 UI

Slider berada tepat di bawah dropdown LUT (`modifiers_card.dart:886-925`):

- Rentang `0.0–1.0`, 20 divisi (step 0.05), label persen `monospace`.
- Nonaktif (`onChanged: null`) saat belum ada LUT dipilih.
- `onChangeEnd` memicu `requestFilteredPreviewDebounced(immediate: true)` agar preview mengikuti nilai akhir, tanpa spam render saat drag.

### 5.3 FFmpeg blending

`FilterBuilders._applyLut` (`filter_builders.dart:513-524`) bercabang:

- **Opacity ≥ 0.999** → `_applyAbsoluteLut` (`:526-538`), perilaku lama `lut3d=...` dipertahankan penuh.
- **Opacity < 0.999** → `_applyBlendedLut` (`:540-567`):

```
[0:v]<chain>,format=yuv420p,split=2[vlut_base][vlut_src];
[vlut_src]lut3d='<path>'[vlut_out];
[vlut_base][vlut_out]blend=all_mode=normal:all_opacity=0.50,format=yuv420p[vout]
```

- Graph kompleks yang berakhir `[vout]` di-relabel menjadi `[vlut_in]`, lalu di-split dan digabung kembali dengan `blend` (`:548-555`).
- Stage `format=yuv420p` dipindah ke sebelum `split` (`_stripPixelFormatStage`, `:569-574`) agar kedua input `blend` berada di format yang sama.
- Guard defensif: graph berlabel yang tidak berakhir `[vout]` jatuh ke jalur absolut agar tidak pernah menghasilkan graph invalid (`:558-560`).

### 5.4 Plumbing parameter

`provider.lutOpacity` → `processing_screen.dart:172` dan `batch_queue_provider.dart:176` → `FfmpegService.processVideo(lutOpacity:)` (`ffmpeg_service.dart:352, 407`; wrapper `:75, 113`) → `FfmpegCommandBuilder.buildCommand` (`ffmpeg_command_builder.dart:50, 125`) → `writeFilterAndCodecOptions` (`:205, 261`) → `FilterBuilders.buildVideoFilter` (`filter_builders.dart:374, 458`) → `_applyLut`. Preview chain juga menerima opacity (`filter_builders.dart:783, 825`; `uniquifier_provider.dart:351`).

---

## 6. Verifikasi

| Gate | Hasil |
|---|---|
| `flutter analyze` | **No issues found!** (7,8 s) |
| `flutter test` | **238/238 All tests passed!** |
| `grep -rn "blend=all_mode=normal" lib/core/services/filter_builders.dart` | **1 match** — `filter_builders.dart:546` |
| `grep -rn "lutOpacity" lib/features/process/widgets/modifiers_card.dart` | **4 matches** — baris 900, 911, 915, 918 (≥2) |
| `flutter build apk --release --split-per-abi` | Sukses, 200,2 s |

APK hasil build:

| Artefak | Ukuran | Timestamp |
|---|---|---|
| `app-arm64-v8a-release.apk` | 126.157.988 B | 2026-12-12 10:23:41 |
| `app-armeabi-v7a-release.apk` | 161.974.658 B | 2026-12-12 10:23:42 |
| `app-x86_64-release.apk` | 134.433.178 B | 2026-12-12 10:23:42 |

Karena ukuran `arm64-v8a` identik dengan build sebelumnya, APK diperiksa isinya: string `LUT Intensity`, `all_mode=normal`, `app_lut_opacity`, dan `Import Custom LUT` semuanya ditemukan di `lib/arm64-v8a/libapp.so` (9.634.696 B) — build benar-benar memuat fitur baru.

---

## 7. Risiko & Keterbatasan

1. **Biaya render** — jalur `blend` menjalankan LUT pada satu cabang penuh, jadi render dengan opacity <1 sedikit lebih berat daripada LUT absolut. Tidak diukur di perangkat pada siklus ini.
2. **Preview** — preview satu frame memakai filter chain yang sama, tetapi belum diuji visual di perangkat.
3. **Tidak ada test baru** — `test/` di luar whitelist. Disarankan test lanjutan yang meng-assert graph `blend` untuk opacity 0.5 dan `lut3d` absolut untuk 1.0.
4. **File size** — `modifiers_card.dart` kini 1.009 baris (sudah >400 sebelum tugas ini; pelanggaran lama, bukan akibat tugas ini). Tidak ada file baru karena whitelist.
5. **Audit NAV-01/02/03 belum diperbaiki** — di luar whitelist (file dashboard/batch/bento). Hanya dilaporkan; perbaikan satu baris per lokasi disarankan sebagai tugas berikutnya.

---

## 8. Next

1. Perbaiki NAV-01/02/03: ganti `setTabIndex(2)` → `setTabIndex(1)` di `dashboard_screen.dart:24` dan `batch_queue_tab_screen.dart:35`; arahkan kartu Production Engine ke Settings.
2. Tambah tombol back di `MicrostockNewsScreen`, atau sembunyikan toggle inert (SET-01/SET-02) sampai pipeline memakainya.
3. Instal APK `arm64-v8a` ke Realme 3 Pro dan uji slider LUT 0% / 50% / 100%.

---

## MCP Evidence

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` | 3364 nodes / 8130 edges, `ready`, `indexed_at 2026-12-10T01:32:04Z` — index mendahului perubahan ini, jadi seluruh nomor baris di laporan ini diambil dari filesystem langsung |
| `codebase-memory-mcp.search_graph` | `name_pattern: ".*UniquifierProvider.*"` | 1 class node, in-degree 17 (dipakai untuk memastikan provider tetap titik integrasi state) |
| `codebase-memory-mcp.trace_path` | `function_name: "processVideo"` | 1 caller, 12 callees (konfirmasi jalur `processVideo` → builder) |
| `filesystem-access.read_text_file` | `lib/features/navigation/screens/root_navigation_screen.dart`, `lib/shared/widgets/top_app_bar.dart`, `lib/features/settings/screens/settings_screen.dart`, `lib/features/dashboard/screens/dashboard_screen.dart`, `lib/features/batch/screens/batch_queue_tab_screen.dart` | Peta navigasi + inventaris settings (baris 3.1–4.1) |
| `filesystem-access.read_text_file` | `lib/core/providers/uniquifier/uniquifier_modifiers_mixin.dart`, `lib/core/services/settings_service.dart`, `lib/core/providers/uniquifier_provider.dart` | State, key `app_lut_opacity`, restore init |
| `filesystem-access.read_text_file` | `lib/core/services/filter_builders.dart`, `lib/core/services/ffmpeg/ffmpeg_command_builder.dart`, `lib/core/services/ffmpeg_service.dart` | Logika `blend`, plumbing parameter |
| Shell — grep | `blend=all_mode=normal` di `filter_builders.dart` | 1 match (baris 546) |
| Shell — grep | `lutOpacity` di `modifiers_card.dart` | 4 match (baris 900, 911, 915, 918) |
| Shell — flutter | `flutter analyze` / `flutter test` | 0 issues / 238 passed |
| Shell — flutter | `flutter build apk --release --split-per-abi` | 3 APK, 200,2 s |
| Shell — .NET | ekstrak `lib/arm64-v8a/libapp.so` lalu cari string | `LUT Intensity=True`, `all_mode=normal=True`, `app_lut_opacity=True` |
