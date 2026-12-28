---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-28T10:05:00Z
evidence_map_version: 7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637
parent_report: reports/10-micro-wave-b.md
---

# Wave 4 Sub-Session 1 — Preview Helpers Extraction from `ffmpeg_service.dart`

## Skills Loaded
- `senior-architect` (mandatory)
- `clean-code` (mandatory)
- `systematic-debugging` (mandatory)
- `senior-qa` (mandatory)
- `ponytail` (mandatory)
- `flutter-expert` (stack)

## MCP Evidence
- `index_repository(mode=full)` before edits (E-19 re-run): 2161 nodes / 6470 edges, parse_partial 7, parse_unusable 0, skipped 0.
- `index_status` (E-20): status `ready`, indexed_at `2026-12-27T12:43:56Z`, 2161 nodes / 6470 edges.
- `check_index_coverage` (E-01): paths `lib`,`test` -> `status: no_recorded_issue`, `ignored_files 123/123`, `hash_records_complete true`, `generation_matches true`.
- `detect_changes` (E-02): base `HEAD`, merge_base `8a34c63e21c04d73820de9b45427fea5a004ad1e`, changed_total 0 before refactor.
- `get_file_outline(file_path="lib/core/services/ffmpeg_service.dart", limit=200)` (E-10 re-run): 24 rows; preview helper spans confirmed before edit.
- Evidence map version unchanged: `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (29 entries; query args identical to E-01/E-02/E-10/E-19/E-20).

## Mode & Plan
- **Mode**: UPDATE (Tahap B -> Tahap C)
- **Confirm gate**: user replied `Confirm — apply Sub-Session 1.` with additional pre/post-edit requirements.
- **Goal**: Extract ONLY preview helpers from `lib/core/services/ffmpeg_service.dart` into a sibling Dart part file `lib/core/services/ffmpeg_service_preview.dart` via `part`/`part of`; zero behavior change, zero public API change.
- **Backup branch**: `0ai-context-backup-20261228T003709Z` at commit `8a34c63` (created before edits).
- **Lock**: `0ai_context/.lock` held during apply/verification; released after Phase 8 pass (`Test-Path 0ai_context/.lock` -> `False`).

## Baseline
Baseline (pre-edit) at HEAD `8a34c63`, working branch `development`, clean working tree, `lib/core/services/ffmpeg_service.dart` = 943 lines, sha256 `16DA90ECA93AC17FB8957333BE72046636F7A6DCD3E04459949FF01E10CACCDB`.

| Item | Kind | Pre-edit lines | Note |
|---|---|---|---|
| `_activePreviewSessionId` | `static int?` field | 34 | Inside `class FfmpegService` |
| `cancel()` | public static method | 119–128 | Full implementation; calls `FFmpegKit.cancel()` at **122**; `redactException` at 125 (2 occurrences on that line) |
| `extractThumbnail()` | public static method | 135–162 | Full implementation |
| `renderFilteredPreviewFrame()` | public static method | 166–258 | Full implementation |
| `_appendLutIfMissing()` | private static method | 262–275 | Full implementation |
| `_cleanupOldPreviews()` | private static method | 278–309 | Full implementation |

- Baseline `redactException`: 6 regex occurrences on 5 lines (125, 184, 254, 306, 938).
- Baseline `catch\s*\(`: 14; empty catch `catch (...) {}`: 0.
- Baseline `debugPrint\s*\(`: 25.
- Baseline `processVideo` span: lines 321–361 (41 lines).

### Actual Pre-Edit Bodies (per user pre-edit requirement)
`cancel()` (lines 119–128) was a **full implementation** (not a thin delegate):
```dart
119:   static Future<void> cancel() async {
120:     try {
121:       await NotificationService.cancelProgressNotification();
122:       await FFmpegKit.cancel();
123:     } catch (e, stackTrace) {
124:       debugPrint(
125:         '[FfmpegService] Failed to cancel operations: ${redactException(e)}\n${redactException(stackTrace)}',
126:       );
127:     }
128:   }
```
Caller line confirmation: the actual `FFmpegKit.cancel()` call in pre-edit `cancel()` body was at **line 122** (test log stack `FfmpegService.cancel` `:122`); baseline table's line 119 was the method declaration start, not the cancel call.
`extractThumbnail()` (lines 135–162) and `renderFilteredPreviewFrame()` (lines 166–258) were also full implementations (spans verified via outline + `path:line`; full bodies moved verbatim into the part file).

### Actual Post-Edit Public Method Bodies (thin delegation)
```dart
119:   static Future<void> cancel() => _cancelOperations();
...
126:   static Future<String?> extractThumbnail(
127:     String inputPath, {
128:     String? targetPath,
129:   }) => _extractThumbnail(inputPath, targetPath: targetPath);
...
133:   static Future<String?> renderFilteredPreviewFrame({
134:     required String inputPath,
135:     required String filterComplex,
136:     required double timestampSeconds,
137:     String? lutPath,
138:   }) => _renderFilteredPreviewFrame(
139:     inputPath: inputPath,
140:     filterComplex: filterComplex,
141:     timestampSeconds: timestampSeconds,
142:     lutPath: lutPath,
143:   );
```
Public signatures are unchanged; bodies now delegate to top-level private functions in the part file.

## Phase Results

| Phase | Result |
|---|---|
| Phase -1 Baseline | PASS — HEAD `8a34c63`, branch `development`, clean tree, no lock/part files |
| Phase 0 MCP | PASS — index 2161/6470 @ `2026-12-27T12:43:56Z`; coverage clean; detect_changes 0; outline 24 rows |
| Phase 1 Baseline | PASS — spans/redaction/catch/print counts captured; actual bodies inspected |
| Phase 2 Plan/Confirm | PASS — plan presented; user confirmed `Confirm — apply Sub-Session 1.` |
| Phase 3 Backup | PASS — `0ai-context-backup-20261228T003709Z` created at `8a34c63` |
| Phase 4 Apply | PASS — parent edited (10 insertions / 176 deletions); part file created (188 L) |
| Phase 5 Static Checks | PASS — see Disk Verification |
| Phase 6 Quality Gate | PASS — `flutter analyze --fatal-infos` 0 issues; `flutter test --reporter expanded` 253/253 passed |
| Phase 7 Hygiene Sync | PASS — report 11, STATE AUTO blocks, SEED §6+§9, INDEX row 11 updated |
| Phase 8 Lock Release | PASS — `0ai_context/.lock` removed; no commit/push |

## Refactor Design / Merge Diff

### `lib/core/services/ffmpeg_service.dart` (943 -> 777 lines)
- Added `part 'ffmpeg_service_preview.dart';` at line 33 after all exports and before `class FfmpegService`.
- Removed `static int? _activePreviewSessionId;` from class.
- Replaced full bodies of `cancel()`, `extractThumbnail()`, `renderFilteredPreviewFrame()`, `_appendLutIfMissing()`, `_cleanupOldPreviews()` with thin public delegation (for the 3 public methods) and removed the 2 private helpers from the class.
- Untouched: `processVideo` body, recovery helpers (`_tryRecoverRename`, `_tryRecoverCopy`, `_recoveredFileName`, `_recoverTimedOutExport`), execution helpers (`_runProcessExecution`, `_executeAndExport`, `_executeFFmpeg`, `_notifyProcessFailure`, `_cleanupAfterProcess`, `_resolveInputMeta`, `_memoryGuardMessage`, `_stageDescription`, `_setupCallbacks`), `buildCommand`, `stageInputFile`, `generateOutputPath`, `probeMediaMeta`, and all other non-preview code.

### `lib/core/services/ffmpeg_service_preview.dart` (new, 188 lines, LF, no BOM)
- Line 1: `part of 'ffmpeg_service.dart';` (no imports).
- Line 3: `int? _activePreviewSessionId;` — now a top-level library-private variable (0 static field matches remaining).
- Line 5: `Future<void> _cancelOperations() async { ... }` (verbatim body from old `cancel()`, including `redactException` at both sites).
- Line 16: `Future<String?> _extractThumbnail(String inputPath, {String? targetPath}) async { ... }`.
- Line 45: `Future<String?> _renderFilteredPreviewFrame({...}) async { ... }`.
- Line 141: `String _appendLutIfMissing(String filter, String? lutPath)`.
- Line 157: `void _cleanupOldPreviews(String currentPath)`.
- Internal calls to `_escapePath` updated to `FfmpegService._escapePath(...)` (private static remains in parent class).

## Disk Verification (verbatim outputs)

```text
PS> git status --porcelain
 M 0ai_context/SEED.md
 M 0ai_context/STATE.md
 M 0ai_context/reports/INDEX.md
 M lib/core/services/ffmpeg_service.dart
?? 0ai_context/.lock
?? 0ai_context/reports/11-refactor-ffmpeg-preview.md
?? lib/core/services/ffmpeg_service_preview.dart

PS> git diff --stat lib/core/services/ffmpeg_service.dart
 lib/core/services/ffmpeg_service.dart | 186 ++--------------------------------
 1 file changed, 10 insertions(+), 176 deletions(-)

PS> Select-String -Path lib/core/services/ffmpeg_service.dart -Pattern "^part "
lib\core\services\ffmpeg_service.dart:33:part 'ffmpeg_service_preview.dart';

PS> Get-Content lib/core/services/ffmpeg_service_preview.dart -First 5
part of 'ffmpeg_service.dart';

int? _activePreviewSessionId;

Future<void> _cancelOperations() async {

PS> Get-ChildItem lib/core/services/ffmpeg_service*.dart | ForEach-Object { "{0,-55} {1,5}" -f $_.Name, (Get-Content $_.FullName).Length }
ffmpeg_service.dart                                       777
ffmpeg_service_preview.dart                               188

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "redactException").Count
5
# (5 lines; 6 regex occurrences total: parent 1 + part 5 -> baseline 6 occurrences preserved)

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "catch\s*\([^)]*\)\s*\{\s*\}").Count
0

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "^\s*static\s+.*_activePreviewSessionId").Count
0

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "_activePreviewSessionId").Count
7

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "_cancelOperations").Count
2

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "_extractThumbnail").Count
2

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "_renderFilteredPreviewFrame").Count
2

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "debugPrint\s*\(").Count
25

PS> (Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern "catch\s*\(").Count
14

After removing lock: Test-Path 0ai_context/.lock = False
```

Verbatim quality gate outputs:
```text
PS> flutter analyze --fatal-infos
Analyzing nra_video_uniquifier...
No issues found! (ran in 139.0s)

PS> flutter test --reporter expanded
...
00:59 +253: All tests passed!
```

Additional static facts:
```text
parent CRLF pairs: 777 (pre-existing checkout line endings; sha256 10EB0B13D7E10CF2F417990470C621BAC0A5D3DE66CE5B781E4162FD0C2FF988)
part CRLF pairs: 0 (LF; sha256 BA903FDB02DCCA3B56EAD031D1DE97561117B2673A210E3993B5A87FEA7D8E84)
parent BOM: 69-6D-70 ("imp", no BOM); part BOM: 70-61-72 ("par", no BOM)
```

## Self-Check
- [x] 5/5 mandatory skills loaded + stack skill (`flutter-expert`)
- [x] `lib/core/services/ffmpeg_service.dart` = 777 lines (< 943)
- [x] `lib/core/services/ffmpeg_service_preview.dart` = 188 lines (< 400)
- [x] `part` directive present in parent; `part of 'ffmpeg_service.dart';` first line in part; no imports in part
- [x] Public signatures unchanged (`cancel`, `extractThumbnail`, `renderFilteredPreviewFrame`); bodies delegate to top-level functions
- [x] `_activePreviewSessionId` is top-level variable; 0 `static ... _activePreviewSessionId` matches
- [x] `flutter analyze --fatal-infos` -> `No issues found!`
- [x] `flutter test --reporter expanded` -> `00:59 +253: All tests passed!`
- [x] `redactException`: 6 occurrences preserved (5 lines)
- [x] `catch`: 14 total; empty catch: 0
- [x] `debugPrint`: 25 unchanged
- [x] `processVideo` body untouched (signature at parent line 155; pre-edit body preserved)
- [x] Recovery and execution helpers untouched in parent
- [x] Tests, other source files, deps, ADR, flags, `.gitignore`/`.gitattributes`, `README.md`, `AGENTS.md` untouched
- [x] 4 dead-code flags preserved (`TargetResolution.scaleFilter`, `UserInterestService.flushQueue`, `UserNewsBookmarkService.isBookmarkedSync`, Linux `my_application_init`)
- [x] Real-ESRGAN ADR stub note unchanged
- [x] No commit/push performed
- [x] Lock released (`Test-Path 0ai_context/.lock` = `False`)
- [x] Backup branch `0ai-context-backup-20261228T003709Z` recorded

## Next Steps
- User review of uncommitted changes: `M lib/core/services/ffmpeg_service.dart`, `?? lib/core/services/ffmpeg_service_preview.dart`, plus `0ai_context/**` report/STATE/SEED/INDEX sync.
- Remaining F4 refactor sub-sessions (recovery helpers, execution helpers) deferred to Sub-Session 2/3.

## MCP Evidence Appendix

| Tool | Query (canonical args) | Result | Used for |
|---|---|---|---|
| `index_repository` (E-19) | `mode=full, repo_path=<repo>` | 2161 nodes / 6470 edges; parse_partial 7; skipped 0 | Baseline index |
| `index_status` (E-20) | `diagnostics=summary, format=json` | status `ready`, `indexed_at=2026-12-27T12:43:56Z` | Baseline state |
| `check_index_coverage` (E-01) | `paths=[lib,test], diagnostics=full, format=json` | `no_recorded_issue`; ignored 123/123; `hash_records_complete true` | Coverage gate |
| `detect_changes` (E-02) | `base_branch=HEAD, scope=files, format=json, limit=30` | changed_total 0; merge_base `8a34c63...` | Pre-edit clean check |
| `get_file_outline` (E-10) | `file_path=lib/core/services/ffmpeg_service.dart, limit=200` | 24 rows | Baseline spans; post-edit sanity |
| `search_graph` (E-25 smoke, prior map) | `name_pattern=Provider, limit=50, fields=5` | 26 | Evidence map continuity (no new hash) |
| `manage_adr` (E-22, prior map) | `mode=get, format=json` | 5 sections / 27 lines | ADR stub preserved |
