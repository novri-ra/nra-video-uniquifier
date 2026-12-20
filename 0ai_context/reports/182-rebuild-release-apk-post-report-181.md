# Report 182 — Rebuild Release APK 1.1.1+8 (Reports 174–181)

- **Date:** 2026-12-20
- **Type:** Release (`release`)
- **Branch:** `development`
- **Baseline:** `aed20d0` (Report 181 privacy fix; Reports 174–181 code) — 6 commits ahead of `main`
- **Scope:** Version bump and release artifact rebuild only. `pubspec.yaml` version line, context ledger/registry/docs. No `lib/`, `test/`, `assets/`, platform folder, or `docs/` changes. No old APK artifacts deleted. No push.
- **Next report number:** 183

---

## 1. Summary

1. **Version bump:** `pubspec.yaml` moved from `1.1.1+7` to **`1.1.1+8`** (only the version line changed).
2. **Release rebuild:** Split-per-abi release build succeeded from HEAD `aed20d0`.
   `app-arm64-v8a-release.apk` is **124,650,660 B (118.9 MB)**, built
   **2026-12-20 19:12:09 local / 12:12:09Z**, SHA-256
   `e1b6f94318e1256c1bb229c0d3edc44aa13982413bec9811405d61287488f26f`.
   This is newer than commit `aed20d0` (2026-12-20 18:54:54 +07:00 / 11:54:54Z).
3. **Device install:** `adb devices` found Realme device `5e599699` attached;
   `adb install -r` returned **Success**. Installed package:
   `versionCode=2008`, `versionName=1.1.1`, `lastUpdateTime=2026-12-20 19:12:54`
   (`versionCode` 2008 is the split-APK arm64 code: 2000 + build number 8).
4. **Manual validation remains pending:** The on-device checklist (LUT preview,
   navigation, news back button, heavy 1080p export) must be run by the user;
   no results are claimed in this report.
5. **Registry/docs:** Registered Report 182 (`index.json` **231 entries**,
   `next_report_number: 183`, type `release`), active window 174–182; synced
   STATE/HANDOFF/SEED/CHANGELOG/handoff-diff and both READMEs. Findings unchanged:
   24 entries, 23 resolved, 1 invalid, **0 active**. MCP `indexed_at` normalized to
   **2026-12-20T11:55:12Z** from `index_status`.

---

## 2. Version & Build

### Version

```yaml
version: 1.1.1+8
```

Only this line changed in `pubspec.yaml`.

### Build commands and output

`flutter pub get` completed successfully.

`flutter build apk --release` completed successfully and produced the universal
`app-release.apk` (300,799,110 B) but does not refresh split artifacts. The
required split-per-abi build was then run with the project's release flags:

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols
```

Result: **green** after 258.9 s (`build_exit=0`).

| Artifact | Size (bytes) | Size (MB) | Local timestamp |
|---|---:|---:|---|
| `app-arm64-v8a-release.apk` | 124,650,660 | 118.9 | 2026-12-20 19:12:09 |
| `app-armeabi-v7a-release.apk` | 160,172,418 | 152.8 | 2026-12-20 19:12:10 |
| `app-x86_64-release.apk` | 132,860,314 | 126.7 | 2026-12-20 19:12:10 |

Build warnings were non-blocking: Kotlin Gradle Plugin deprecation notice for
`device_info_plus`, `ffmpeg_kit_flutter_new`, and `share_plus`; and the
split-debug-info DWARF warning. No build failure.

`aapt dump badging` for the arm64 APK:
`versionCode='2008' versionName='1.1.1'`, `minSdkVersion 24`,
`targetSdkVersion 36`.

Symbol evidence: plaintext `redactException` is not visible in the obfuscated
`lib/arm64-v8a/libapp.so`, so the APK binary lookup is inconclusive. The matching
split-debug-info symbol map `build/app/outputs/symbols/app.android-arm64.symbols`
contains `redactException`, `redactFileSystemPaths`, `LutOpacityPreview`, and
`requestFilteredPreviewDebounced`, confirming the Report 181 code and prior
preview feature are in the build inputs.

---

## 3. Device Install

```
$ adb devices
List of devices attached
5e599699        device

$ adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Performing Streamed Install
Success
```

Installed package check:

```
versionCode=2008 minSdk=24 targetSdk=36
versionName=1.1.1
lastUpdateTime=2026-12-20 19:12:54
```

### Pending manual checklist (Realme 3 Pro, device `5e599699`)

- [ ] LUT Intensity slider `0% → 50% → 100%`: preview strip updates, no render spam.
- [ ] Launch Studio opens Studio (tab 1).
- [ ] Batch Queue "jump to studio" opens Studio.
- [ ] Production Engine card opens Studio.
- [ ] Microstock News back button returns correctly.
- [ ] Heavy 1080p export completes, or shows the friendly RAM-guard message.

Checklist results must be supplied by the user and recorded in Report 183; this
report records build/install only.

---

## 4. Registry, Docs & Ledger

- `0ai_context/index.json`: added Report 182 (`number: 182`, `type: "release"`,
  `path: "reports/182-rebuild-release-apk-post-report-181.md"`), now **231 entries**;
  `next_report_number: 183`.
- `0ai_context/reports/INDEX.md`: active window 174–182, Report 182 link added,
  next free number 183.
- `0ai_context/reports/182-rebuild-release-apk-post-report-181.md`: this report.
- `0ai_context/STATE.md`: frontmatter/timestamp, version `1.1.1+8`, release commit
  status (7 ahead of `main`, clean, not pushed), recent commits, TODO (device test
  + push only), artifact/install status, MCP timestamp `2026-12-20T11:55:12Z`,
  hygiene (231/231, active 174–182, next 183), cleanup log entry.
- `0ai_context/HANDOFF.md`: §1/§4/§5/§7/§8/§15/§16 synced to version `1.1.1+8`,
  new artifact metadata, device install, pending checklist, registry 231/231,
  normalized MCP timestamp; Realme 3 Pro thread retained.
- `0ai_context/SEED.md`: frontmatter, version `1.1.1+8`, §7 continuation,
  E-04/E-05 MCP timestamp normalized.
- `0ai_context/CHANGELOG.md`: Report 182 release-rebuild section added.
- `0ai_context/handoff-diff.json`: `generated_at`, `REPORT-182` /
  `REPORT-182-COMMIT` notes, health change (version, artifact, registry, graph
  timestamp).
- `0ai_context/README.md` and `0ai_context/reports/README.md`: 231 entries /
  next 183 / active 174–182.
- `findings.json`: unchanged (24 entries: 23 resolved, 1 invalid, 0 active).
- No old APK files were deleted.

---

## 5. Verification

| Gate | Result |
|---|---|
| `dart analyze --fatal-infos` | PASS — "No issues found!" exit 0 |
| `flutter test` | PASS — 242/242, "All tests passed!" exit 0 |
| `dart format --output=none --set-exit-if-changed lib test` | PASS — 126 files, 0 changed, exit 0 |
| `pubspec.yaml` version | PASS — `version: 1.1.1+8` |
| arm64 APK artifact | PASS — 124,650,660 B, 2026-12-20 19:12:09 local (newer than `aed20d0` at 18:54:54 +07:00) |
| `adb devices` | Device attached: `5e599699 device` |
| `adb install -r` | PASS — `Success`; installed `versionCode=2008`, `versionName=1.1.1` |
| JSON parse (`index.json`, `findings.json`, `handoff-diff.json`) | PASS — `json ok` |
| Registry count / next | PASS — `231 entries; next: 183` |
| Disk vs registry | PASS — `unregistered: []`, `missing: []` |
| Duplicate report numbers | PASS — `dupes: []` |
| `reports/INDEX.md` relative links | PASS — `broken: []` |
| Findings refs / active | PASS — `bad refs: []`, `active: []` |
| `reports/` root listing | `INDEX.md`, `README.md`, 174, 175, 177, 178, 179, 180, 181, 182 |
| MCP `indexed_at` | PASS — `2026-12-20T11:55:12Z` (from `index_status` in this run) |
| `git status --short` after commit | clean (empty) |
| `git rev-list --count main..development` | 7 |
| `git log --oneline -1` | `release: rebuild APK 1.1.1+8 from aed20d0 (Report 182)` |
| Push | not pushed |

---

## 6. Next

1. Run the manual checklist above on the installed `1.1.1+8` build and report
   results for Report 183.
2. Push `development` (7 commits ahead of `main`) when requested.
3. Keep the raw-`$e` gate at 0 code sites and the silent-catch gate at 0 empty
   catches in future code prompts.

---

## MCP Evidence

| Tool | Query / Arguments | Result |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"`, `diagnostics: "summary"` | 4888 nodes / 11904 edges, status `ready`, **`indexed_at: 2026-12-20T11:55:12Z`**; parse-partial 5 files / 7 ranges (native glue + archived report 169 line 198); 121 files / 5 dirs excluded by design. |
| Shell — artifact inspection (Python) | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | 124,650,660 B; mtime 2026-12-20 19:12:09 local / 12:12:09Z; SHA-256 `e1b6f94318e1256c1bb229c0d3edc44aa13982413bec9811405d61287488f26f`. |
| Shell — `aapt dump badging` | arm64 APK | `versionCode='2008'`, `versionName='1.1.1'`, minSdk 24, targetSdk 36. |
| Shell — `adb devices` / `adb install -r` | device `5e599699`, arm64 APK | Device listed; install `Success`; package `versionCode=2008`, `versionName=1.1.1`, lastUpdateTime 2026-12-20 19:12:54. |
| Shell — split-debug-info symbol map | `build/app/outputs/symbols/app.android-arm64.symbols` | Contains `redactException`, `redactFileSystemPaths`, `LutOpacityPreview`, `requestFilteredPreviewDebounced`. |
| Shell — `dart analyze --fatal-infos`, `flutter test`, `dart format` | repo root | 0 issues; 242/242 passed; 126 files 0 changed (exit 0). |
| Shell — Python JSON/registry/INDEX/ground-truth checks | `0ai_context/{index.json,findings.json,handoff-diff.json,reports/INDEX.md,README.md,reports/README.md}` | JSON ok; 231 entries, next 183; `unregistered: []`, `missing: []`, `dupes: []`, `broken: []`, `bad refs: []`, `active: []`; root listing 174–182 + INDEX/README. |
| Shell — git commit/status checks | repo root | one release commit on `development`, clean tree, 7 ahead of `main`, not pushed. |
