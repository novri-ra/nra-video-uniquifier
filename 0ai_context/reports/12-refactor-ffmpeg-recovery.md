---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-28T09:15:00Z
evidence_map_version: 7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637
parent_report: reports/11-refactor-ffmpeg-preview.md
---

# Wave 4 Sub-Session 2 — Recovery Helpers Extraction from `ffmpeg_service.dart`

## Skills Loaded
- `senior-architect` (mandatory)
- `clean-code` (mandatory)
- `systematic-debugging` (mandatory)
- `senior-qa` (mandatory)
- `ponytail` (mandatory)
- `flutter-expert` (stack)

## MCP Evidence
- `index_repository(mode=full)` re-run (E-19): 2183 nodes / 6519 edges, indexed_at `2026-12-28T02:05:34Z`.
- `index_status` (E-20): status `ready`, 2183 nodes / 6519 edges.
- `check_index_coverage` (E-01): paths `lib`,`test` -> `status: no_recorded_issue`, `ignored_files 128/128`.
- `detect_changes` (E-02): base `HEAD`, merge_base `6fe3238a07020856bc6173b0824403a8f7699464`, changed_total 0 before sub-session 2 edits.
- `get_file_outline` (E-10): outline fetched successfully for `lib/core/services/ffmpeg_service.dart`.
- Evidence map version unchanged: `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637` (29 entries).

## Mode & Plan
- **Mode**: UPDATE
- **Goal**: Extract ONLY recovery helpers (`_tryRecoverRename`, `_tryRecoverCopy`, `_recoveredFileName`, `_recoverTimedOutExport`) from `lib/core/services/ffmpeg_service.dart` into new part file `lib/core/services/ffmpeg_service_recovery.dart` via `part`/`part of`, reducing parent from 777 lines to 650 lines while preserving zero behavior and zero public API change.
- **Backup branch**: `0ai-context-backup-20261228T090648Z` at commit `6fe3238`.

## Baseline Section — Recovery Helpers Exact Spans (verified via MCP outline + `path:line`)

| Helper | Kind (instance/static/field) | Start line | End line | Line count | Dipanggil oleh (dalam parent, path:line) |
|---|---|---|---|---|---|
| `recoverTimedOutExport` | public static method | **570** | **658** | **89** | `recoverTimedOutExport` called on timeout (`ffmpeg_service.dart:521`) |
| `_recoveredFileName` | static method | **660** | **666** | **7** | Called from `_recoverTimedOutExport` line 580 (`:580`) |
| `_tryRecoverRename` | static method | **668** | **680** | **13** | Called from `_recoverTimedOutExport` lines 583, 611, 644 (`:583, 611, 644`) |
| `_tryRecoverCopy` | static method | **682** | **708** | **27** | Called from `_recoverTimedOutExport` lines 592, 619 (`:592, 619`) |

**Actual Pre-Edit Body of `recoverTimedOutExport`**:
```dart
  @visibleForTesting
  static Future<String> recoverTimedOutExport({
    required String stagedPath,
    required String finalDestPath,
    String? sourcePath,
    Duration copyBudget = const Duration(seconds: 10),
  }) async {
    // ... full 89-line body performing multi-tier recovery ...
  }
```
**Post-Edit Body of `recoverTimedOutExport` (thin delegation)**:
```dart
  @visibleForTesting
  static Future<String> recoverTimedOutExport({
    required String stagedPath,
    required String finalDestPath,
    String? sourcePath,
    Duration copyBudget = const Duration(seconds: 10),
  }) => _recoverTimedOutExport(
    stagedPath: stagedPath,
    finalDestPath: finalDestPath,
    sourcePath: sourcePath,
    copyBudget: copyBudget,
  );
```

## Phase Results
- Phase -1 Baseline: PASS
- Phase 0 MCP: PASS
- Phase 1 Baseline & Spans: PASS
- Phase 3 Backup: PASS (`0ai-context-backup-20261228T090648Z`)
- Phase 4 Apply: PASS (`ffmpeg_service.dart` 777 -> 650 L; `ffmpeg_service_recovery.dart` created with 143 L)
- Phase 6 Quality Gate: PASS (`flutter analyze --fatal-infos` -> "No issues found!"; `flutter test` -> 253/253 pass)
- Phase 8 Lock Release: PASS (`0ai_context/.lock` removed)

## Disk Verification (Verbatim Outputs)

1. `git status --porcelain`:
```text
 M lib/core/services/ffmpeg_service.dart
?? 0ai_context/reports/12-refactor-ffmpeg-recovery.md
?? lib/core/services/ffmpeg_service_recovery.dart
```

2. `Select-String -Path lib/core/services/ffmpeg_service.dart -Pattern "^part "`:
```text
lib\core\services\ffmpeg_service.dart:33:part 'ffmpeg_service_preview.dart';
lib\core\services\ffmpeg_service.dart:34:part 'ffmpeg_service_recovery.dart';
```

3. `Get-Content lib/core/services/ffmpeg_service_recovery.dart -First 5`:
```text
part of 'ffmpeg_service.dart';

/// Recovers a timed-out export by moving or copying the staged output
/// to the final export directory, fallback documents, or a safe temp location.
```

4. `Get-ChildItem lib/core/services/ffmpeg_service*.dart | ForEach-Object { "{0,-55} {1,5}" -f $_.Name, (Get-Content $_.FullName).Length }`:
```text
ffmpeg_service.dart                                       650
ffmpeg_service_preview.dart                               188
ffmpeg_service_recovery.dart                              143
```

5. `(Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern 'redactException').Count`: **5** (lines)

6. `(Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern 'catch\s*\([^)]*\)\s*\{\s*\}').Count`: **0**

7. `(Select-String -Path lib/core/services/ffmpeg_service*.dart -Pattern '^\s*static\s+.*_(tryRecover|recoverTimedOut|recoveredFileName)').Count`: **0**

8. Helper grep (`_recoveredFileName`, `_tryRecoverRename`, `_tryRecoverCopy`, `recoverTimedOutExport`):
- `_recoveredFileName`: 2 matches
- `_tryRecoverRename`: 4 matches
- `_tryRecoverCopy`: 3 matches
- `recoverTimedOutExport`: 4 matches

9. `flutter analyze --fatal-infos`:
```text
Analyzing nra_video_uniquifier...
No issues found! (ran in 10.2s)
```

10. `flutter test --reporter expanded`:
```text
01:02 +253: All tests passed!
```

11. Lock Release: `Test-Path 0ai_context/.lock` -> `False`.

## Merge Diff Summary
- `lib/core/services/ffmpeg_service.dart`: added `part 'ffmpeg_service_recovery.dart';`, removed recovery helper implementations and converted `recoverTimedOutExport` into a thin delegator (141 lines removed, 7 added -> net 650 lines).
- `lib/core/services/ffmpeg_service_recovery.dart`: created with `part of 'ffmpeg_service.dart';` and verbatim recovery helper implementations as top-level functions (143 lines).
- `lib/core/services/ffmpeg_service_preview.dart`: untouched.

## Self-Check
- [x] 5/5 mandatory skills loaded + stack (`flutter-expert`)
- [x] Baseline table with exact line spans from MCP outline
- [x] Parent modified (`M` in `git status`)
- [x] Part directives present in parent (both preview and recovery)
- [x] `part of 'ffmpeg_service.dart';` on first line of recovery part file
- [x] Parent line count reduced from 777 to 650; recovery part = 143; preview part = 188
- [x] `flutter analyze` 0 issues; `flutter test` 253/253 pass
- [x] `redactException` count ≥ 5 lines; 0 empty catch
- [x] Static recovery methods dropped (converted to top-level functions)
- [x] Public API signature of `recoverTimedOutExport` and other public methods unchanged
- [x] Execution helpers and `processVideo` untouched
- [x] Test files and other app modules untouched
- [x] Lock released (`Test-Path` = `False`)
- [x] No commit/push performed

## MCP Evidence Appendix
- E-19 (`index_repository`): 2183 nodes / 6519 edges @ `2026-12-28T02:05:34Z`.
- E-20 (`index_status`): status `ready`.
- E-01 (`check_index_coverage`): `status: no_recorded_issue`.
- E-02 (`detect_changes`): 0 changed files before sub-session 2.
- E-10 (`get_file_outline`): 22 rows verified.
