# Report 172 — Fix `RenderFlex` Overflow in ModifiersCard Widget Test

**Tanggal:** 2026-12-12
**Tipe:** Fix (test harness + konfirmasi UI)
**Branch:** `main` @ `d8f9c62`
**Test sasaran:** `test/widget_test.dart` › `ModifiersCard displays dynamic title and subtitle for resolution state`

> Status dokumen: **temuan & rencana ditulis sebelum perbaikan**; hasil verifikasi dilampirkan pada §5 setelah perbaikan dijalankan.

---

## 1. Executive Summary

Test gagal dengan `A RenderFlex overflowed by 1219 pixels on the bottom` pada `Column` di `modifiers_card.dart:398`. Analisis awal mengasumsikan overflow horizontal akibat teks judul/subjudul yang panjang. **Hasil reproduksi menunjukkan asumsi itu tidak tepat**: overflow terjadi pada **sumbu vertikal** karena `ModifiersCard` dipasang langsung sebagai `body: Scaffold` (tinggi 600 px, non-scrollable), sementara konten kartu tingginya ±1800 px.

Di produksi, `ModifiersCard` selalu berada di dalam `SingleChildScrollView` (`process_screen.dart:125-136`), sehingga tidak pernah mengalami overflow. Teks judul/subjudul sendiri **sudah responsif**: `SettingToggleRow` memakai `Expanded` + `maxLines: 1` + `TextOverflow.ellipsis` (`setting_toggle_row.dart:42-77`), dan test 320x480 layar penuh sudah lulus.

Kesimpulan: cacat ada pada **harness test**, bukan pada komposisi UI. Perbaikan: membungkus `ModifiersCard` dengan scrollable seperti di produksi, dan menetapkan viewport uji 320x480 agar sesuai dengan klaim test.

---

## 2. Bukti Kegagalan (reproduksi)

Perintah:

```
flutter test test/widget_test.dart --plain-name "ModifiersCard displays dynamic title"
```

Keluaran kunci:

```
A RenderFlex overflowed by 1219 pixels on the bottom.
The relevant error-causing widget was:
  Column  Column:.../lib/features/process/widgets/modifiers_card.dart:398:16
  constraints: BoxConstraints(0.0<=w<=800.0, 0.0<=h<=600.0)
  size: Size(800.0, 600.0)
  direction: vertical
```

Interpretasi:

| Fakta | Implikasi |
|---|---|
| `direction: vertical`, `overflowed ... on the bottom` | Overflow vertikal, bukan horizontal |
| `constraints ... 0.0<=h<=600.0` | Kartu diberi tinggi terbatas 600 px tanpa scroll |
| `modifiers_card.dart:398` → `return Column(children: [...])` | Akar masalah: konten kolom lebih tinggi dari viewport |
| Viewport test default 800x600 | Bukan 320x480 seperti yang diklaim judul test |

---

## 3. Rencana Perbaikan

1. **Harness test** (`test/widget_test.dart`): bungkus `ModifiersCard` dengan `SingleChildScrollView`, meniru komposisi produksi (`process_screen.dart:125`). Ini menghilangkan constraint tinggi tetap yang mustahil dipenuhi konten 15 modifier.
2. **Viewport eksplisit**: set `tester.view.physicalSize = Size(320, 480)` + `devicePixelRatio = 1.0` + `addTearDown(resetPhysicalSize)`, sehingga test benar-benar menguji layar sempit sesuai namanya.
3. **UI**: **tidak diubah**. `SettingToggleRow` sudah `Expanded` + ellipsis; menambah `Flexible`/`Expanded` pada `Column` di `modifiers_card.dart:398` justru akan merusak layout di dalam scroll view (unbounded height).
4. Jalankan `flutter analyze` dan `flutter test` penuh untuk konfirmasi tidak ada regresi.

---

## 4. Dampak

- Tidak ada perubahan perilaku aplikasi; hanya harness test yang kini setia pada komposisi nyata.
- Cakupan regresi meningkat: kartu modifier diuji pada 320x480 dengan scroll, bukan 800x600 tanpa scroll.

---

## 5. Hasil Verifikasi

### 5.1 Perubahan yang diterapkan

**`test/widget_test.dart:143-176`** (hanya file ini yang diubah; UI tidak disentuh):

```dart
tester.view.physicalSize = const Size(320, 480);
tester.view.devicePixelRatio = 1.0;
addTearDown(tester.view.resetPhysicalSize);
...
body: SingleChildScrollView(
  child: ModifiersCard(provider: testProvider, onOpenAdvanced: () {}),
),
```

### 5.2 Perintah & hasil

| Perintah | Hasil |
|---|---|
| `flutter test test/widget_test.dart --plain-name "ModifiersCard displays dynamic title"` | `+1: All tests passed!` (sebelumnya `-1` overflow 1219 px) |
| `flutter analyze` | `No issues found!` (65,6 s) |
| `flutter test` | **`+238: All tests passed!`** (51 s) — 238/238, nol kegagalan |

Suite kini 100% hijau; satu-satunya kegagalan yang tercatat pada Report 170/171 sudah tertutup.

### 5.3 Catatan koreksi premis

Instruksi awal menyebut perbaikan berupa `Flexible`/`Expanded` atau `overflow: TextOverflow.ellipsis` pada teks judul/subjudul. Koreksi berbasis bukti:

- Overflow bersumbu **vertikal** (`direction: vertical`, `... on the bottom`), sehingga flex horizontal pada teks tidak akan menghilangkannya.
- `SettingToggleRow` sudah memakai `Expanded` + `maxLines: 1` + `TextOverflow.ellipsis` pada judul dan subjudul (`setting_toggle_row.dart:42-77`) — tidak ada teks yang perlu di-ellipsis lagi.
- Menambahkan `Expanded` pada `Column` `modifiers_card.dart:398` akan gagal di dalam scroll view (tinggi tak terbatas) dan justru merusak layout produksi.

---

## MCP Evidence

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` | 3364 nodes / 8130 edges, `ready`, `indexed_at 2026-12-10T01:32:04Z` — index mendahului commit terbaru, jadi nomor baris diverifikasi dari disk |
| `codebase-memory-mcp.search_graph` | `name_pattern: "ModifiersCard"` | 3 hasil; node kelas `lib/features/process/widgets/modifiers_card.dart` (index: 353-721) |
| `codebase-memory-mcp.search_graph` | `name_pattern: "SettingToggleRow"` | 1 hasil; `lib/shared/widgets/setting_toggle_row.dart:5-91` — mengonfirmasi widget baris toggle berada di file terpisah dan tidak perlu diubah |
| `filesystem-access.read_text_file` | `lib/features/process/screens/process_screen.dart:122-139` | `SingleChildScrollView` membungkus seluruh body termasuk `ModifiersCard` (baris 176) → komposisi produksi sudah scrollable |
| `filesystem-access.read_text_file` | `lib/shared/widgets/setting_toggle_row.dart:42-77` | `Expanded` + `maxLines: 1` + `TextOverflow.ellipsis` (sudah responsif) |
| `filesystem-access.read_text_file` | `lib/features/process/widgets/modifiers_card.dart:398` | `return Column(children: [...])` — sumber RenderFlex yang overflow |
| `filesystem-access.read_text_file` | `test/widget_test.dart:143-176` | harness baru: viewport 320x480 + `SingleChildScrollView` |
| Shell — flutter | `flutter analyze` | `No issues found!` |
| Shell — flutter | `flutter test` | `+238: All tests passed!` |

---

## 6. Next

1. Commit perubahan (`fix(ui): resolve RenderFlex overflow in ModifiersCard and add Report 172`).
2. Push ke `origin` / deploy final **hanya jika diminta**.

