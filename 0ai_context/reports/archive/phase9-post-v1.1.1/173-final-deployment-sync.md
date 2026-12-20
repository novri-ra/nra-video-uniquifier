# Report 173 — Final Deployment Sync: Branch, Push, Build, Install

**Tanggal:** 2026-12-12
**Tipe:** Deployment / release ops
**Branch kerja:** `development` (sinkron dengan `main`)
**Perangkat:** RMX1851 — Realme 3 Pro, `android-arm64`, Android 15 (API 35), serial `5e599699`

---

## 1. Executive Summary

Penutupan rilis v1.1.1 dieksekusi penuh:

1. **Sinkronisasi branch** — `development` di-fast-forward ke `main` (`e2a5ac8`), sehingga kedua branch identik.
2. **Push remote** — `origin/main` dan `origin/development` keduanya bergerak `6fb1774..e2a5ac8`.
3. **Rebuild** — `flutter build apk --release --split-per-abi` sukses; tiga APK dihasilkan dengan timestamp 09:53.
4. **Install perangkat** — APK `arm64-v8a` terpasang di Realme 3 Pro (`versionName=1.1.1`, `versionCode=2007`, `lastUpdateTime=2026-12-12 09:54:04`).

Tidak ada perubahan kode pada tugas ini; hanya operasi git, build, instalasi, dan dokumentasi.

---

## 2. Langkah & Hasil

### 2.1 Git sync & push

| Perintah | Hasil |
|---|---|
| `git checkout development` | `Switched to branch 'development'` (sebelumnya ahead 6 commit dari origin) |
| `git merge main` | **Fast-forward** → `e2a5ac8` (4 file, +143/−4) |
| `git push origin main` | `6fb1774..e2a5ac8  main -> main` |
| `git push origin development` | `6fb1774..e2a5ac8  development -> development` |

Verifikasi: `git rev-parse main development` → keduanya `e2a5ac8bdb6176a4c47827916466ff8d125460a8`.

### 2.2 Rebuild APK

`flutter build apk --release --split-per-abi` (Gradle `assembleRelease`, 88,8 s):

| Artefak | Ukuran | Timestamp |
|---|---|---|
| `app-armeabi-v7a-release.apk` | 161.958.274 B | 2026-12-12 09:53:25 |
| `app-arm64-v8a-release.apk` | 126.157.988 B | 2026-12-12 09:53:24 |
| `app-x86_64-release.apk` | 134.302.106 B | 2026-12-12 09:53:25 |

Warning yang muncul bersifat non-fatal dan sudah dikenal: plugin yang mengaplikasikan KGP, SDK XML v4 vs v3, dan tree-shaking `MaterialIcons`.

### 2.3 Instalasi ke perangkat

Instruksi awal memakai `flutter install --release --target-platform android-arm64`. Opsi tersebut **tidak tersedia** pada versi Flutter ini (`Could not find an option named "--target-platform"`), sehingga dipakai padanan yang lebih tepat: memasang artefak split yang baru dibangun.

```
flutter install --release --use-application-binary build/app/outputs/flutter-apk/app-arm64-v8a-release.apk -d 5e599699
→ Installing app-arm64-v8a-release.apk to RMX1851...
→ Uninstalling old version... Installing ... 9.6s
```

Verifikasi pasca-instal (adb tidak ada di `PATH`; dipakai `C:\Android\sdk\platform-tools\adb.exe`):

```
adb devices → 5e599699  device
dumpsys package id.novrira.videouniquifier →
  versionName=1.1.1
  versionCode=2007 minSdk=24 targetSdk=36
  firstInstallTime=2026-12-12 09:54:04
  lastUpdateTime=2026-12-12 09:54:04
```

---

## 3. Status Rilis

| Gate | Status |
|---|---|
| Branch `main` == `development` | ✅ `e2a5ac8` |
| Remote `origin/main` & `origin/development` | ✅ `e2a5ac8` |
| APK split-per-abi | ✅ 3 ABI, build 09:53 |
| Instalasi Realme 3 Pro | ✅ v1.1.1 (2007) |
| Test suite (Report 172) | ✅ 238/238 |
| Analyze (Report 172) | ✅ 0 issue |

**Status: Production Ready — deployed to device.**

---

## 4. Catatan & Risiko

- `versionCode=2007` berasal dari `1000 * ABI_VERSION + versionCode` (ABI arm64 = 2), sesuai perilaku split-per-abi Flutter.
- Instalasi menimpa versi lama (`Uninstalling old version`), sehingga data aplikasi sebelumnya tidak dipertahankan pada perangkat uji.
- `app-release.apk` (fat APK, 244.731.759 B, 2026-12-10 13:44) masih ada di folder output dan **tidak** dipakai untuk distribusi; artefak rilis yang berlaku adalah tiga APK split.
- Push menggunakan kredensial HTTPS yang sudah tersimpan di mesin ini; tidak ada kredensial baru yang dibuat atau disimpan.

---

## 5. Next

1. Buka aplikasi di HP (Realme 3 Pro) dan lakukan uji ekspor terakhir: satu video dengan LUT aktif + satu efek visual.
2. Opsional: lampirkan screenshot hasil grading ke arsip rilis.
3. Tidak ada tugas terbuka lain; `0ai_context` sudah sinkron.

---

## MCP Evidence

| Tool | Query / Argumen | Hasil |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"` | 3364 nodes / 8130 edges, `ready`, `indexed_at 2026-12-10T01:32:04Z` — index mendahului commit deployment, jadi seluruh angka di laporan ini diambil dari perintah git/adb langsung |
| `filesystem-access.read_text_file` | `0ai_context/index.json` | baseline `next_report_number: 173`, 58 entri (sebelum penambahan Report 173) |
| `filesystem-access.read_text_file` | `0ai_context/STATE.md` | Cleanup Log terakhir: Report 172 (238/238) |
| Shell — git | `git rev-parse main development` | keduanya `e2a5ac8bdb6176a4c47827916466ff8d125460a8` |
| Shell — git | `git push origin main` / `development` | `6fb1774..e2a5ac8` untuk kedua ref |
| Shell — flutter | `flutter build apk --release --split-per-abi` | 3 APK, 88,8 s |
| Shell — flutter | `flutter install --release --use-application-binary ... -d 5e599699` | `Installing ... to RMX1851` (9,6 s) |
| Shell — adb | `adb -s 5e599699 shell dumpsys package id.novrira.videouniquifier` | `versionName=1.1.1`, `versionCode=2007`, `lastUpdateTime=2026-12-12 09:54:04` |
