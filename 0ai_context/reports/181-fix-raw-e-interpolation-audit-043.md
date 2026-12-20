# Report 181 — Fix Raw Exception Interpolation (AUDIT-20261220-043)

- **Date:** 2026-12-20
- **Type:** Fix (`fix(privacy)`)
- **Branch:** `development`
- **Baseline:** `f3970e8` (Reports 179–180 sync; code baseline `40aaa50`) — 5 commits ahead of `main`
- **Scope:** `lib/` privacy fix, `test/` unit coverage, and context ledger/registry/docs sync. No `pubspec.yaml`, assets, platform folders, `docs/`, or unrelated files were modified. No push.
- **Next report number:** 182

---

## 1. Summary

1. **Helper:** Added `redactException(Object error)` to `lib/core/utils/path_redactor.dart`
   as a thin wrapper over the existing `redactFileSystemPaths(error.toString())`.
   `redactFileSystemPaths` itself was not changed.
2. **Raw `$e` removed from code:** Replaced all **93 raw `$e` code sites** across
   **24 files** with `${redactException(e)}` and added the relative
   `path_redactor.dart` import to every touched file. Three sites that also logged
   `$stackTrace` now pass it through the same helper (`${redactException(stackTrace)}`).
   The 2 explanatory comment lines and all 68 safe `${e.runtimeType}` sites were left
   untouched.
3. **Tests:** Extended `test/path_redactor_test.dart` with 4 `redactException` tests
   (absolute Android path in `FileSystemException`, Windows drive path, plain
   `FormatException`, plain message without paths). Test suite: **242/242 passed**.
4. **Ledger/registry:** `AUDIT-20261220-043` is `resolved` with
   `resolved_by: "report 181"` (24 entries: 23 resolved, 1 invalid, 0 active).
   Registered Report 181 in `index.json` (**230 entries**, `next_report_number: 182`),
   added it to `reports/INDEX.md` (active 174–181), and fixed the README drift in
   `0ai_context/README.md` and `0ai_context/reports/README.md`.
5. **MCP:** Re-ran `index_repository` after the code/doc changes; refreshed graph is
   **4888 nodes / 11904 edges** (see Evidence appendix).

---

## 2. Implementation

### Helper (`lib/core/utils/path_redactor.dart`)

```dart
/// Redacts absolute filesystem paths from an exception's string form so
/// exception text can be logged or shown without leaking device paths.
String redactException(Object error) {
  return redactFileSystemPaths(error.toString());
}
```

### Replacement policy

- Every raw `$e` interpolation in `lib/` (bounded pattern `\$e([^A-Za-z0-9_.]|$)`)
  was replaced with `${redactException(e)}`.
- Files with more than one site received one import of
  `core/utils/path_redactor.dart` via the correct relative path.
- 3 raw-`$e` sites also interpolated `$stackTrace`; both values now go through
  `redactException` (`lib/core/providers/locale_provider.dart` old line 23,
  `lib/core/providers/uniquifier_provider.dart` old line 162,
  `lib/core/services/ffmpeg_service.dart` old line 124).
- Left untouched:
  - 2 comment lines: `lib/main.dart:24`,
    `lib/features/microstock/services/user_news_bookmark_service.dart:27`.
  - All 68 safe `${e.runtimeType}` lines.
  - `redactFileSystemPaths` definition and its existing `error_screen.dart:202`
    call site.
- No production test assertions needed exception-text updates; only the new unit
  tests were added (the `FileSystemException` test asserts containment of the
  redacted message and absence of the raw `/storage/emulated/0` path).
- `dart format lib test` was run on the touched files; final format check is clean.

### Site list (baseline `HEAD` line numbers)

24 files, 93 raw `$e` code sites replaced:

| File | Sites | Baseline lines |
|---|---:|---|
| `lib/core/providers/batch_queue_provider.dart` | 1 | 127 |
| `lib/core/providers/locale_provider.dart` | 2 | 23, 37 |
| `lib/core/providers/theme_provider.dart` | 2 | 21, 32 |
| `lib/core/providers/uniquifier/uniquifier_modifiers_mixin.dart` | 29 | 66, 80, 173, 189, 201, 213, 225, 237, 249, 261, 275, 287, 301, 313, 325, 337, 349, 361, 373, 385, 397, 409, 421, 432, 460, 472, 511, 521, 562 |
| `lib/core/providers/uniquifier_provider.dart` | 1 | 162 |
| `lib/core/services/connectivity_service.dart` | 2 | 29, 38 |
| `lib/core/services/ffmpeg/ffmpeg_file_helper.dart` | 1 | 30 |
| `lib/core/services/ffmpeg_service.dart` | 5 | 124, 182, 250, 300, 931 |
| `lib/core/services/filter_builders.dart` | 1 | 460 |
| `lib/core/services/history_service.dart` | 7 | 63, 70, 144, 156, 228, 235, 341 |
| `lib/core/services/media_scanner_service.dart` | 2 | 36, 55 |
| `lib/core/services/microstock_news_service.dart` | 8 | 181, 198, 250, 513, 691, 769, 779, 789 |
| `lib/core/services/notification_service.dart` | 8 | 66, 128, 160, 178, 228, 255, 308, 349 |
| `lib/core/services/render_diagnostic_service.dart` | 1 | 92 |
| `lib/core/services/settings_service.dart` | 3 | 387, 408, 419 |
| `lib/core/services/user_interest_service.dart` | 4 | 71, 82, 284, 315 |
| `lib/core/services/wakelock_service.dart` | 3 | 26, 40, 51 |
| `lib/core/utils/variation_generator.dart` | 1 | 184 |
| `lib/features/history/screens/recent_history_screen.dart` | 5 | 216, 335, 406, 423, 445 |
| `lib/features/microstock/screens/microstock_news_screen.dart` | 1 | 82 |
| `lib/features/microstock/services/article_reader_extractor.dart` | 3 | 44, 92, 214 |
| `lib/features/microstock/widgets/microstock_news_card.dart` | 1 | 65 |
| `lib/features/process/screens/process_screen.dart` | 1 | 47 |
| `lib/features/process/screens/processing_screen.dart` | 1 | 99 |

Breakdown: 12 `debugPrint` sites in `lib/features` + 81 in `lib/core`/other = 93.
Helper added in 25th `lib/` file (`lib/core/utils/path_redactor.dart`), plus one
`test/` file.

---

## 3. Tests

`test/path_redactor_test.dart` (existing file, extended):

- `redactException` redacts absolute paths in `FileSystemException` text
  (asserts redacted containment and no raw `/storage/emulated/0`).
- `redactException` redacts Windows drive paths in exception text.
- `redactException` keeps plain `FormatException` text intact.
- `redactException` keeps plain messages without paths intact.

Targeted run: `flutter test test/path_redactor_test.dart` → 12/12 passed.
Full suite: `flutter test` → **242/242 passed** (238 prior + 4 new).

---

## 4. Ledger, Registry & Docs

- `0ai_context/findings.json`: `AUDIT-20261220-043` status `resolved`,
  `resolved_by: "report 181"`. Totals: 24 entries = 23 resolved, 1 invalid,
  **0 active**.
- `0ai_context/index.json`: added Report 181 (`number: 181`, `type: "fix"`,
  `path: "reports/181-fix-raw-e-interpolation-audit-043.md"`), now **230 entries**;
  `next_report_number: 182`.
- `0ai_context/reports/INDEX.md`: active window 174–181, link to Report 181,
  next free number 182, raw-exception gate note added.
- `0ai_context/reports/181-fix-raw-e-interpolation-audit-043.md`: this report.
- `0ai_context/STATE.md`: timestamp/frontmatter, git status (Report 181 fix commit,
  6 ahead of `main`, clean, not pushed), recent commits, TODO (043 removed; device
  test + push remain), MCP index status refreshed, module health (privacy resolved,
  raw `$e` 0), hygiene (230/230, active 174–181, next 182), cleanup log entry.
- `0ai_context/HANDOFF.md`: §1/§4/§5/§7/§8/§9/§10/§11/§14/§15/§16 synced; §10 back to
  zero active findings; §14 gains the raw exception interpolation gate = 0 code
  sites; Realme 3 Pro pending device-test thread preserved.
- `0ai_context/SEED.md`: frontmatter, §1/§2 test counts (242), §7 committed state,
  §9 refreshed MCP evidence.
- `0ai_context/CHANGELOG.md`: Report 181 section added.
- `0ai_context/handoff-diff.json`: `REPORT-181` and `REPORT-181-COMMIT` notes,
  health change updated (tests 238→242, graph refreshed, findings 1 active→0 active,
  registry 229→230 / next 181→182, raw `$e` 93→0).
- `0ai_context/README.md` and `0ai_context/reports/README.md`: drift fixed to
  230 entries / next 182 / active Reports 174–181.
- No edits to `pubspec.yaml`, assets, platform folders, `docs/`, moved/archived report
  files, or prior reports 179–180.

---

## 5. Verification

| Gate | Result |
|---|---|
| `dart analyze --fatal-infos` | PASS — "No issues found!" exit 0 |
| `flutter test` | PASS — 242/242, "All tests passed!" exit 0 |
| `dart format --output=none --set-exit-if-changed lib test` | PASS — 126 files, 0 changed, exit 0 |
| Raw `$e` code-site gate (`\$e([^A-Za-z0-9_.]|$)` excluding comments) | PASS — `raw code sites: 0 []` |
| `rg -n '\$e' lib/` | 2 comment lines + non-exception prefix false positives (`$effectFilter` at `filter_builders.dart:845`, `$ext` at `ffmpeg_file_helper.dart:44`, `$estimatedRemaining` at `processing_log_viewer.dart:52`); no raw `$e` exception interpolation |
| `rg -n "redactException" lib/` | 94 lines (1 definition + 93 replaced sites; 3 stackTrace calls share lines with `$e`) |
| Literal `catch (_)` inventory | 4 matches (unchanged non-empty fallbacks, Report 146) |
| Empty-catch gate | `empty catches: 0 []` |
| JSON parse (`index.json`, `findings.json`, `handoff-diff.json`) | PASS — `json ok` |
| Registry count / next | PASS — `230 entries; next: 182` |
| Disk vs registry | PASS — `unregistered: []`, `missing: []` |
| Duplicate report numbers | PASS — `dupes: []` |
| `reports/INDEX.md` relative links | PASS — `broken: []` |
| Findings `resolved_by` refs / active | PASS — `bad refs: []`, `active: []` (23 resolved, 1 invalid) |
| `reports/` root listing | `INDEX.md`, `README.md`, 174, 175, 177, 178, 179, 180, 181 |
| README drift | `0ai_context/README.md` and `reports/README.md` reflect 230 entries / next 182 / active 174–181 |
| `git status --short` after commit | clean (empty) |
| `git rev-list --count main..development` | 6 |
| `git log --oneline -1` | `fix(privacy): redact raw exception interpolation at 93 sites (Report 181, AUDIT-20261220-043)` |
| Push | not pushed |

---

## 6. Next

1. Install `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (built
   2026-12-12 11:03:17) on the Realme 3 Pro and device-test the LUT Intensity preview
   slider, navigation buttons, Microstock News back button, and a heavy 1080p export.
2. Push `development` (6 commits ahead of `main`) when requested.
3. Keep the raw-`$e` gate at 0 code sites in future code prompts; use
   `redactException(e)` / `redactException(stackTrace)` for exception text.

---

## MCP Evidence

| Tool | Query / Arguments | Result |
|---|---|---|
| `codebase-memory-mcp.index_repository` | `repo_path: "C:/Users/Administrator/Saved Games/_Project/nra_video_uniquifier"`, `mode: "moderate"` | Re-indexed after Reports 179–180 to include all `lib/`/`test/` changes. |
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"`, `diagnostics: "summary"` | **4888 nodes / 11904 edges**, status `ready`, `indexed_at: 2026-12-20T11:52:51Z`; parse-partial 5 files / 7 ranges (native glue + archived report 169 line 198); 120 files / 5 dirs excluded by design. |
| Shell — `rg -n "redactException" lib/` | `lib/` | 94 lines: definition `lib/core/utils/path_redactor.dart:27` + 93 site lines (97 total call tokens incl. 3 `$stackTrace`). |
| Shell — bounded raw `$e` scan + `rg -n '\$e' lib/` | `lib/**/*.dart` | `raw code sites: 0`; `$e` text remains only in 2 comments and 3 non-exception prefix identifiers. |
| Shell — `dart analyze --fatal-infos`, `flutter test`, `dart format --output=none --set-exit-if-changed lib test` | repo root | 0 issues; 242/242 passed; 126 files 0 changed (exit 0). |
| Shell — Python JSON/registry/README/ground-truth checks | `0ai_context/{index.json,findings.json,handoff-diff.json,reports/INDEX.md,README.md,reports/README.md}` | JSON ok; 230 entries, next 182; `unregistered: []`, `missing: []`, `dupes: []`, `broken: []`, `bad refs: []`, `active: []`; root listing 174–181 + INDEX/README. |
| Shell — git commit/status checks | repo root | one fix commit on `development`, clean tree, 6 ahead of `main`, not pushed. |
