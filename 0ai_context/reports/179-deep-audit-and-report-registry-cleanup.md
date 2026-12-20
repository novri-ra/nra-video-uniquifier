# Report 179 — Deep Audit & Report Registry Cleanup

- **Date:** 2026-12-20
- **Type:** Audit + chore (`chore(context)`)
- **Branch:** `development`
- **Baseline:** `4001eb5` (Report 178 context mapping sync; code baseline `40aaa50`) — 4 commits ahead of `main`
- **Scope:** Read-only deep audit plus documentation/registry cleanup. No `lib/`, `test/`, or build files were modified.
- **Next report number:** 180

---

## 1. Summary

A read-only deep audit of the repository found ONE new active issue and confirmed that
the other observations are already documented known debt. The report registry was
rebuilt so that every report file on disk is registered, duplicate legacy numbering is
disambiguated, and the `reports/` root is reduced to the active in-flight window.

Key outcomes:

1. **New active finding `AUDIT-20261220-043` (P2, privacy):** raw `$e` exception
   interpolation has been reintroduced after Reports 114–116 closed
   `AUDIT-20261108-030` — 93 raw `$e` code sites across `lib/` (12 `debugPrint` calls
   in `lib/features`, 81 in `lib/core`/other), while `redactFileSystemPaths` has only
   one call site (`lib/features/process/screens/error_screen.dart:202`).
2. **Registry cleanup:** 86–94, 96–97 moved to `archive/legacy-pre-103/`; 164–167, 169–173 moved to
   `archive/phase9-post-v1.1.1/`; `reports/` root now holds only `INDEX.md`,
   `README.md`, and Reports 174–179. `index.json` now registers all 228 report files
   (`next_report_number: 180`); legacy duplicate numbers use decimal collision aliases
   (`86.1`, `41.1`, etc.) so every entry has a unique `number`.
3. **Known debt restated, not re-filed:** 18 files exceed the 400-line guideline;
   the four `catch (_)` sites are the non-empty fallbacks already accepted in Report
   146 (`AUDIT-20261108-020` remains resolved); dead/legacy files are unchanged;
   pending Realme 3 Pro device testing remains open.
4. No code fixes were attempted; fixing finding 043 belongs to a follow-up prompt.
5. **Verification stop (no commit):** the mandatory literal `catch (_)` scan returns
   **4**, not the expected `0`; all four are documented non-empty fallbacks from Report
   146 and empty catch blocks are 0. Because this is a FAIL and code changes are out of
   scope, the working-tree changes were not committed.

---

## 2. Baseline Health

Commands run for this report (code untouched; changes are documentation/registry only):

| Check | Result | Evidence |
|---|---|---|
| Git branch / HEAD | `development` @ `4001eb5` (4 commits ahead of `main`) | `git log --oneline -5`; `git rev-list --count main..development` = 4 |
| App version | `1.1.1+7` | `pubspec.yaml`; `SEED.md:21` |
| Static analysis | 0 issues | `dart analyze --fatal-infos` → "No issues found!" (run post-edit) |
| Tests | 238/238 | `flutter test` → "All tests passed!" (run post-edit) |
| Format | clean | `dart format --output=none --set-exit-if-changed lib test` → 0 changed, exit 0 (run post-edit) |
| MCP index status | stale | `index_status(project=\"nra_video_uniquifier\", diagnostics=\"summary\")` → 3364 nodes / 8130 edges, `status: ready`, `indexed_at: 2026-12-10T01:32:04Z`, 103 files / 5 dirs not indexed, 5 parse-partial native glue files |
| Dart source scale | 99 files `lib/`, 27 files `test/` | `Get-ChildItem lib -Recurse -Filter *.dart` count 99; same for `test/` count 27 |

MCP graph facts (`search_graph`/`index_status`) predate Reports 174–179. All line
numbers cited in this report for newer code are from filesystem reads.

---

## 3. Deep Audit Evidence

### 3.1 Line ceilings

`Get-ChildItem lib -Recurse -Filter *.dart` sorted by line count (top 15):

| Lines | File |
|---:|---|
| 1064 | `lib/features/process/widgets/modifiers_card.dart` |
| 936 | `lib/core/services/ffmpeg_service.dart` |
| 911 | `lib/features/microstock/widgets/microstock_article_sheet.dart` |
| 879 | `lib/core/services/filter_builders.dart` |
| 840 | `lib/core/services/microstock_news_service.dart` |
| 754 | `lib/features/settings/screens/settings_screen.dart` |
| 589 | `lib/features/microstock/widgets/microstock_news_card.dart` |
| 578 | `lib/l10n/app_localizations.dart` |
| 567 | `lib/core/providers/uniquifier/uniquifier_modifiers_mixin.dart` |
| 560 | `lib/shared/widgets/interactive_preview_slider.dart` |
| 554 | `lib/features/history/screens/recent_history_screen.dart` |
| 506 | `lib/core/services/settings_service.dart` |
| 491 | `lib/features/process/screens/processing_screen.dart` |
| 491 | `lib/features/process/widgets/source_file_section.dart` |
| 466 | `lib/features/process/widgets/visual_effect_selector_card.dart` |

Three more files exceed 400 lines below the top 15: `notification_service.dart` (454),
`bento_cards.dart` (431), `history_storage_bar.dart` (409) — **18 files total**.
`HANDOFF.md:60` already records the >400-line guideline debt for `modifiers_card.dart`
and `settings_screen.dart`; this report restates the full count as known debt (no new ID).

### 3.2 Silent catches

- `rg -n \"catch \\(_\\)\" lib/` → **4 matches**, all non-empty fallbacks:
  - `lib/core/services/filter_builders.dart:618` (static audio fallback return, line 619)
  - `lib/core/providers/uniquifier_provider.dart:368` (preview state recovery, lines 369–372)
  - `lib/features/process/widgets/modifiers_card.dart:762` (returns `const <String>[]`)
  - `lib/features/process/screens/success_screen.dart:32` (returns `0x0000..0000 (ERROR)`)
- Empty-catch regex `catch\\s*\\([^)]*\\)\\s*\\{\\s*\\}` → **0 matches**.
- Report 146 (`0ai_context/reports/archive/phase8-v1.1.1/146-chore-hygiene-cleanup.md:24-33`)
  already inspected all four discard-style catches and marked `AUDIT-20261108-020` resolved
  (`findings.json:11-17`). The task template's literal `grep -rn \"catch (_)\" lib/ | wc -l → 0`
  expectation does not match the current code (4) or Report 146; the semantic empty-catch
  closure remains 0. Restated as known debt, no new finding.

### 3.3 Privacy scan

- `rg -n '\\$e' lib/features` → **14 matching lines**: 12 `debugPrint` raw `$e` calls,
  1 explanatory comment (`user_news_bookmark_service.dart:27`), 1 false positive
  (`processing_log_viewer.dart:52` uses `$estimatedRemaining`).
- Raw `$e` interpolation across `lib/` (`rg -n '\\$e([^A-Za-z0-9_.]|$)' lib/`): **95 lines**,
  of which **93 are code interpolation sites** (12 in `lib/features`, 81 in
  `lib/core`/other) and 2 are comments (`lib/main.dart:24`,
  `lib/features/microstock/services/user_news_bookmark_service.dart:27`).
- Example raw sites:
  - `lib/features/history/screens/recent_history_screen.dart:216,335,406,423,445`
  - `lib/features/process/screens/process_screen.dart:47`
  - `lib/features/process/screens/processing_screen.dart:99`
  - `lib/features/microstock/screens/microstock_news_screen.dart:82`
  - `lib/features/microstock/widgets/microstock_news_card.dart:65`
  - `lib/features/microstock/services/article_reader_extractor.dart:44,92,214`
  - `lib/core/providers/uniquifier/uniquifier_modifiers_mixin.dart:66,80,173,189,201,213,225,237,249,261,275,287,301,313,325,337,349,361,373,385,397,409,421,432,460,472,511,521,562`
  - `lib/core/services/ffmpeg/ffmpeg_file_helper.dart:30` (`throw Exception('Failed to resolve LUT: $e')`)
  - `lib/core/services/render_diagnostic_service.dart:92` (logs path + `$e`)
  - `lib/core/providers/uniquifier_provider.dart:162` (logs `$e` + `$stackTrace`)
- Safe pattern `${e.runtimeType}` is present on **68 lines**, showing the Reports 114–116
  fix style was applied elsewhere and later regressed.
- `rg -n \"redactFileSystemPaths\" lib/` → **2 matches**: definition
  `lib/core/utils/path_redactor.dart:17` and one call site
  `lib/features/process/screens/error_screen.dart:202` (verified count of call sites = 1).
- Blame sample: `git blame` places the raw `debugPrint` sites at commit `5f385bf5`
  (2026-11-14), after Reports 114–116 (2026-11-08) had declared zero raw `$e` sites
  (`reports/archive/phase5-v1.0.5-audit/116-fix-narrow-ui-batch-3.md:63`).
- **New finding filed:** `AUDIT-20261220-043` (P2 privacy, active) in
  `0ai_context/findings.json` with `resolved_by: null`.

### 3.4 TODO / FIXME

`rg -n \"TODO|FIXME\" lib/` → **0 matches**.

### 3.5 Dead code scan (MCP + grep confirmation)

- MCP `search_graph(label: \"Class\", max_degree: 0, project: \"nra_video_uniquifier\")`
  returned 89 zero-degree rows project-wide; only **2** are in `lib/` or `test/`:
  - `MicrostockAiScreen` — `lib/features/microstock/screens/microstock_ai_screen.dart:6-47`
    in the stale index, but `Test-Path` = `False`: the file does **not** exist on disk.
    This is stale MCP data (already flagged in Report 164), not dead code.
  - `SeasonalCampaignInfo` — `lib/features/dashboard/helpers/seasonal_event_helper.dart:2-16`;
    grep confirms it is used (`seasonal_hero_card.dart:30` parameter type, `SeasonalEventHelper`
    returns it), and Report 164 already classified it as not dead.
- MCP `search_graph(label: \"Function\", max_degree: 0, ...)` → **3 rows**, all build scripts
  (`linux/CMakeLists.txt:42-47`, `windows/CMakeLists.txt:40-46`,
  `linux/runner/my_application.cc:136`).
- Grep-confirmed known legacy/dead candidates:
  - `lib/features/history/screens/history_screen.dart:1-6` — self import/export alias,
    no external imports found; retained intentionally per `HANDOFF.md:59`.
  - `lib/core/services/settings_service.dart:170-172` — `getBackgroundProcessing` /
    `setBackgroundProcessing`; only test callers at `test/settings_service_test.dart:255-257`;
    retained compatibility key per `HANDOFF.md:59`.
  - `lib/features/settings/widgets/hardware_acceleration_card.dart:4` — used at
    `lib/features/settings/screens/settings_screen.dart:255` as the permanently disabled card.

No new dead-code finding filed; all are known debt.

### 3.6 New-feature test coverage

`rg -l \"lutOpacity|requestFilteredPreviewDebounced|setTabIndex\" test/` → **3 files**
(7 matching lines):

- `test/widget_test.dart:33,198`
- `test/uniquifier_provider_test.dart:57,252,253`
- `test/unified_effect_preview_test.dart:184,187`

Covers provider state, tab index, debounced preview, and widget routes.

### 3.7 `.gitignore` coverage

- `git check-ignore -v build/ .dart_tool/ Movies/` →
  `.gitignore:30:/build/`, `.gitignore:24:.dart_tool/`, `.gitignore:65:Movies/`.
- `git check-ignore -v android/release-keystore.jks` →
  `android/.gitignore:14:**/*.jks`; `android/key.properties` and
  `android/release-keystore-password.txt` are also ignored (git status `!!`).
- `.gitignore` also covers `*.mp4`, `staged_*`, `*.keystore`, `key.properties`,
  and `0ai_context/reports/screenshots/` — no change needed.

### 3.8 Docs consistency & registry cross-refs (baseline)

- Before edits, docs referenced code baseline `40aaa50` + Report 178 sync and
  “4 commits ahead of `main`”; `STATE.md:20`, `HANDOFF.md:6,28,53`, `SEED.md:106`.
  Updated in this report to `development@4001eb5` + uncommitted Report 179 cleanup,
  still 4 commits ahead of `main` (no commit was created after the verification stop).
- `findings.json` `resolved_by` report numbers were cross-checked against report numbers;
  all resolved references exist. `next_report_number` was 179 = max registered (178) + 1.
- Baseline `index.json`: 63 entries, all 63 paths present, **164 unregistered** files on
  disk (87 root `archive/*.md` 01–85, 44 phase 1–3 reports, 22 phase-4 reports 86–102/105–109,
  11 root reports 86–94, 96–97), and **56 collision groups / 113 files** sharing numeric prefixes.
- Actual numeric gaps on disk before Report 179: `104–109`, `121–122`, `130–132`, `168`,
  `176`. (Files 98–102 exist in `archive/phase4-v1.0.5-fixes/`; 130–132 are absent.)

---

## 4. Known Debt Restated vs New Findings

### New active finding

| ID | Severity | Category | Description |
|---|---|---|---|
| `AUDIT-20261220-043` | P2 | privacy | Raw `$e` interpolation reintroduced across `lib/` after Reports 114–116: 93 code sites (12 `debugPrint` in `lib/features`, 81 in `lib/core`/other); `redactFileSystemPaths` has 1 call site (`error_screen.dart:202`); violates `HANDOFF.md` §14 path-redaction policy. |

### Known debt restated (no new ID)

- 18 Dart files exceed the 400-line guideline (see §3.1), including the previously
  documented `modifiers_card.dart` (1064), `settings_screen.dart` (754), and
  `filter_builders.dart` (879).
- Four `catch (_)` fallback handlers remain (non-empty; Report 146:24–33); empty catches = 0;
  `AUDIT-20261108-020` stays resolved.
- Legacy/dead files: `history_screen.dart` alias shim, `SettingsService` background
  processing getter/setter (test-only), `HardwareAccelerationCard` (disabled card).
- Pending device validation on Realme 3 Pro for Reports 175/177 changes (LUT opacity preview,
  navigation buttons, heavy export) remains open; not changed by this report.
- MCP index is stale (2026-12-10T01:32:04Z, 103 files not indexed); re-index before relying
  on graph queries for newer code.
- Report numbering collisions/legacy duplicates are resolved in the registry via decimal
  aliases; no report files were renamed or edited.

---

## 5. Report Registry Before / After

### Counts

| Metric | Before | After |
|---|---:|---:|
| `index.json` entries | 63 | 228 |
| `next_report_number` | 179 | 180 |
| Registered paths missing on disk | 0 | 0 |
| Report `.md` files on disk (excl. INDEX/README) | 227 | 228 (179 added) |
| Unregistered disk files | 164 | 0 |
| Duplicate `number` entries | 0 | 0 |
| Numeric collision groups in filenames | 56 groups / 113 files | disambiguated with decimal aliases |
| `reports/` root `.md` files | 26 (4 active 174, 175, 177, 178 + 9 phase-9 164-167/169-173 + 11 legacy 86-94/96-97 + INDEX/README) | 7 (5 active 174, 175, 177, 178, 179 + INDEX/README) |

### Move map (`git mv`, contents unchanged)

| Files | From | To |
|---|---|---|
| 11 files: 86, 87, 88, 89, 90, 91, 92, 93, 94, 96, 97 | `0ai_context/reports/` | `0ai_context/reports/archive/legacy-pre-103/` |
| 9 files: 164, 165, 166, 167, 169, 170, 171, 172, 173 | `0ai_context/reports/` | `0ai_context/reports/archive/phase9-post-v1.1.1/` |

Resulting active root window: `INDEX.md`, `README.md`, `174-audit-navigation-and-lut-opacity.md`,
`175-fix-nav-bugs-and-render-hang.md`, `177-feat-lut-opacity-preview.md`,
`178-chore-context-mapping-sync.md`, `179-deep-audit-and-report-registry-cleanup.md`.

### Numbering and gaps

- Registered `number` is unique for every entry. Legacy collisions use decimal aliases:
  archive root 01–44 and 85 keep integer numbers while phase 1–3 duplicates use `.1`
  (the second archive-root `41` uses `41.1` and phase 3's `41` uses `41.2`; a second
  archive-root `85` uses `85.1`). Legacy root 86–94, 96–97 (moved to `legacy-pre-103/`)
  keep integer numbers 86–94, 96–97; the phase-4 duplicates use `86.1`–`94.1`,
  `96.1`, `97.1`, while phase-4 `95` and `98`–`102` keep integers.
- True number gaps (no file anywhere under `reports/`): `104–109`, `121–122`, `130–132`,
  `168`, `176`.
- Archive root `reports/archive/*.md` (87 legacy sprint reports 01–85) remain in place and
  are registered with inferred types; duplicate legacy numbers are disambiguated in the
  registry only.

### Registry files updated

- `0ai_context/index.json` — 228 entries, updated moved paths, added 164 previously
  unregistered files + Report 179, `next_report_number: 180`.
- `0ai_context/reports/INDEX.md` — rebuilt active list 174–179 with relative links valid
  from `reports/`, archive table now includes Phase 9, Legacy pre-103, and legacy root.
- `0ai_context/reports/README.md` — retention policy: root = current in-flight window only;
  archive on release/phase close; `NN-slug.md` naming, no dates.
- `0ai_context/findings.json` — appended active `AUDIT-20261220-043`.
- `0ai_context/README.md` — file map corrected (`reports/INDEX.md`, `0ai_context/index.json`)
  and registry retention note added.
- `0ai_context/STATE.md` — git status, MCP staleness note, TODO, cleanup log, health counts.
- `0ai_context/HANDOFF.md` — §1/§4/§8/§9/§10/§16 updated (baseline `4001eb5`, 4 ahead,
  1 active finding, uncommitted cleanup pending verification gate, production-ready
  pending device test).
- `0ai_context/SEED.md` — §7 continuation updated (1 active finding).
- `0ai_context/CHANGELOG.md` — Post-v1.1.1 audit + registry cleanup bullet.
- `0ai_context/handoff-diff.json` — `generated_at`, `REPORT-179` note, health_change.

---

## 6. Verification

| Gate | Result |
|---|---|
| `dart analyze --fatal-infos` | PASS — 0 issues ("No issues found!") |
| `flutter test` | PASS — 238/238 passed ("All tests passed!") |
| `dart format --output=none --set-exit-if-changed lib test` | PASS — 126 files, 0 changed, exit 0 |
| JSON valid (`index.json`, `findings.json`, `handoff-diff.json`) | PASS (`json ok`; 228 report entries, 24 findings, 7 handoff-diff keys) |
| `index.json` paths exist | PASS — 228 entries; missing: `[]`; next: 180 |
| `index.json` vs disk files | PASS — 228 disk report files; unregistered: `[]`; missing: `[]` |
| duplicate report numbers | PASS — `dupes: []` |
| `reports/INDEX.md` markdown links | PASS — 5 relative links; broken: `[]` |
| findings `resolved_by` cross-refs | PASS — `bad refs: []` (22 resolved, 1 invalid, 1 active) |
| `reports/` root listing | PASS — only `INDEX.md`, `README.md`, 174, 175, 177, 178, 179 |
| `grep -rn "catch (_)" lib/ \| wc -l` | **FAIL — 4** (expected 0); all four are non-empty fallbacks documented in Report 146; empty-catch regex = 0 |
| `git status --short` | **NOT CLEAN** — Report 179 changes remain uncommitted by policy after the FAIL above |

Note on the verification FAIL: the literal `grep -rn "catch (_)" lib/ | wc -l` pattern
finds the four non-empty fallback handlers documented in Report 146
(`filter_builders.dart:618`, `uniquifier_provider.dart:368`, `modifiers_card.dart:762`,
`success_screen.dart:32`); the actual empty-catch scan is 0. Fixing those sites is
outside this read-only audit's scope, so per "On any FAIL, stop and report without
committing" no commit was created and `git status --short` is intentionally non-empty.

---

## 7. Next

1. Resolve the verification-gate discrepancy: either update the gate to check empty
   catch blocks (`catch (_) {}` = 0, matching Report 146 and `AUDIT-20261108-020`) or
   schedule a code-fix report for the four non-empty fallback handlers.
2. Address `AUDIT-20261220-043` (P2 privacy raw `$e`) in a follow-up code prompt: replace
   raw `$e` with `${e.runtimeType}` or `redactFileSystemPaths(e.toString())` at the 93 code
   sites and add a regression grep check.
3. Install the 2026-12-12 `arm64-v8a` APK on Realme 3 Pro and device-test the LUT opacity
   preview, navigation buttons, and heavy 1080p export.
4. Re-run MCP `index_repository` before using graph queries for Reports 164–179 code.
5. Commit the Report 179 registry/docs cleanup and push `development` only after the gate
   is resolved and the commit is requested.

---

## MCP Evidence

| Tool | Query / Arguments | Result |
|---|---|---|
| `codebase-memory-mcp.index_status` | `project: "nra_video_uniquifier"`, `diagnostics: "summary"` | 3364 nodes / 8130 edges, status `ready`, `indexed_at: 2026-12-10T01:32:04Z`; 103 files / 5 dirs not indexed; 5 parse-partial native files (6 entries truncated) |
| `codebase-memory-mcp.search_graph` | `project: "nra_video_uniquifier"`, `label: "Class"`, `max_degree: 0`, `limit: 500` | 89 zero-degree class rows project-wide; 2 in `lib/`/`test/`: `MicrostockAiScreen` (stale; file absent on disk) and `SeasonalCampaignInfo` (internally used) |
| `codebase-memory-mcp.search_graph` | `project: "nra_video_uniquifier"`, `label: "Function"`, `max_degree: 0`, `limit: 500` | 3 zero-degree function rows, all Linux/Windows build scripts |
| Shell — PowerShell `git log --oneline -5`, `git rev-list --count main..development` | repo root | HEAD `4001eb5`, branch `development`, 4 commits ahead of `main` at baseline and after uncommitted cleanup |
| Shell — PowerShell `Get-ChildItem` / line count | `lib/`, `test/` | 99 Dart files in `lib/`, 27 in `test/`; 18 files >400 lines (top 15 captured) |
| Shell — `rg -n "catch \\(_\\)" lib/` | `lib/` | 4 matches (all non-empty; `filter_builders.dart:618`, `uniquifier_provider.dart:368`, `modifiers_card.dart:762`, `success_screen.dart:32`); empty-catch regex 0 |
| Shell — `rg -n '\\$e' lib/features`; raw `$e` scan `lib/` | `lib/features`, `lib/` | 14 substring lines in features (12 debugPrint + comment + false positive); 95 raw `$e` lines in `lib/` = 93 code sites + 2 comments; 68 safe `${e.runtimeType}` lines; `redactFileSystemPaths` 2 matches (1 call site) |
| Shell — `rg -n "TODO|FIXME" lib/` | `lib/` | 0 matches |
| Shell — `rg -l "lutOpacity|requestFilteredPreviewDebounced|setTabIndex" test/` | `test/` | 3 test files, 7 matching lines |
| Shell — `git check-ignore -v` / `git status --ignored` | `.gitignore`, `android/.gitignore` | build/, .dart_tool/, Movies/ ignored; android/release-keystore.jks, key.properties, release-keystore-password.txt ignored |
| Shell — Python JSON/glob registry checks (POSIX-normalized paths on Windows) | `0ai_context/index.json`, `findings.json`, `handoff-diff.json`, `reports/**/*.md` | Before: 63 entries, 164 unregistered, 56 collision groups/113 files, gaps 104–109/121–122/130–132/168/176; After: 228 entries, unregistered `[]`, missing `[]`, dupes `[]`, next 180, bad refs `[]` |
| Shell — `git mv` | `0ai_context/reports/86..97`, `164..173` | 20 files moved (11 legacy + 9 phase-9); no content edits to moved files |
| Shell — `dart analyze --fatal-infos` / `flutter test` / `dart format --output=none --set-exit-if-changed lib test` | repo root | 0 issues; 238/238 passed; 126 files 0 changed (exit 0) |
| Shell — PowerShell + Python registry verification script | `0ai_context/{index.json,findings.json,handoff-diff.json,reports/INDEX.md}`, `lib/` | index 228 entries/next 180/missing `[]`; disk 228/unregistered `[]`/missing `[]`/dupes `[]`; INDEX links 5/broken `[]`; findings 22 resolved + 1 invalid + 1 active/bad refs `[]`; `catch (_)` literal 4 FAIL (empty 0); `git status --short` non-empty (no commit) |
