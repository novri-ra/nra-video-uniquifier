---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-27T00:00:00Z
evidence_map_version: 7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637
parent_report: reports/08-corrective-wave3.md
---

# Report 09 — Feature & Design Map + Gap/Removal Planning (UPDATE, Mini-Fix Revised)

## Skills Loaded
- Tier: **T1** (MCP tool calling verified, 17 tools enumerated, large context).
- Mandatory 5/5 loaded via `skill`: `senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`.
- Stack skills loaded: `flutter-expert`, `performance`, `ui-craft`, `a11y-audit`.
- Anti-slop skills loaded: `antislop` (core), `antislop-ui`, `antislop-copywriting`, `antislop-human`, `antislop-layoutmobile`, `antislop-code`.
- Missing: none (`0 [MISSING:...]`). `0ai_context/SKILLS.md` untouched this session.

## Anti-Slop Self-Install
- Config dir resolved: `C:\Users\Administrator\.config\opencode\skills` (via `OPENCODE_CONFIG_DIR` or `%USERPROFILE%\.config\opencode\skills`).
- Node/npx version: Node v24.21.0, npx 12.2.3.
- Installation: Installed via `npx skills add miqdadbadjuber/anti-slop` (copied 7 skills to `~\.agents\skills\`, then synced to `C:\Users\Administrator\.config\opencode\skills`).
- Verified SKILL.md presence: `antislop` (56KB), `antislop-code` (10KB), `antislop-copywriting` (47KB), `antislop-human` (18KB), `antislop-layoutmobile` (18KB), `antislop-pixel` (17KB), `antislop-ui` (33KB).
- Collisions: None (`.opencode/skills`, `.claude/skills`, `.agents/skills` project-level folders did not exist).

## MCP Evidence & Evidence Map Re-Verification
- Server `codebase-memory-mcp`; 17 tools enumerated.
- `index_repository(mode=full)` (E-19): project `nra_video_uniquifier`, 2132 nodes / 6394 edges, `adr_present: true`; indexed_at `2026-12-26T14:31:00Z` (E-20).
- `check_index_coverage(diagnostics=full, paths=[lib,test])` (E-01): both paths `no_recorded_issue`, `freshness: not_tracked`, `recommended_action: read_source_and_reindex`; metadata ignored_files 126/126, hash_records_complete true, coverage_version 9, generation_matches true.
- `detect_changes(base_branch=HEAD, scope=files, limit=30)` (E-02): merge_base `5c8ef87e95949fe1d77b56bd272cf87cb3649c50`; changed files: `0ai_context/.lock`, `0ai_context/reports/09-feature-design-map.md`.
- `manage_adr(mode=get, format=json)` (E-22): ADR present, slug `real-esrgan-ncnn-bridge-is-a-stub-upscale-is-lanczos3`.
- **Evidence Map Status**: **No new MCP queries; evidence_map_version unchanged because args identical to E-01..E-29** (`7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637`). All tool calls executed during Tahap A match the exact 29 canonical `{tool,args}` signatures registered in the active Evidence Map index (`SEED.md §9`). No new query arguments were introduced; hence the canonical JSON array hash remains strictly identical. See Query List Appendix below.

---

## ## Phase Results
- **Phase -1 (Preconditions & Lock)**: Captured HEAD (`5c8ef87`), verified clean baseline (`flutter analyze` 0 issues, 253/253 tests passing), created `0ai_context/.lock`, reserved report slot `0ai_context/reports/09-feature-design-map.md`, installed anti-slop skills globally/locally.
- **Phase 0 (MCP Re-Index & Evidence Map)**: Ran `index_repository`, `index_status`, `check_index_coverage`, and `detect_changes`. Verified index ready (2132 nodes / 6394 edges). Re-verified evidence map hash (`7d4f87b7...`) with 100% reuse of E-01..E-29.
- **Phase 1 (Inventory)**: Mapped 8 feature modules, core services, providers, models, assets, l10n parity (74 keys), tests (253 passing), and persistence layers via MCP outlines and architecture views.
- **Phase 2 (Anti-Slop Audit)**: Executed `antislop` core + UI/copy/human/layoutmobile/code skills on codebase. Found 4 anti-slop items (`AS-01` to `AS-04`) with exact rule IDs and `path:line` references. Read-only source audit strictly maintained.

---

## 1. Feature Map
Summary of all 99 Dart files under `lib/` categorized by functional domain:

| Feature / Module | Entry Point | Screens / Widgets (`path:line`) | Services / Providers | Assets / LUTs / Models | l10n Keys (en/id) | Test Coverage | Status |
|---|---|---|---|---|---|---|---|
| **Root Shell & Navigation** | `lib/main.dart` | `RootNavigationScreen` (`lib/features/navigation/screens/root_navigation_screen.dart:11`), `FloatingCapsuleNavBar` (`lib/shared/widgets/floating_capsule_nav_bar.dart`) | `ThemeProvider`, `LocaleProvider`, `UniquifierProvider`, `BatchQueueProvider` | Icons/SVGs | `navDashboard`, `navStudio`, `navMicrostock`, `navBatch`, `navHistory`, `navSettings` | `widget_test.dart` (Sprint 73) | **ACTIVE** |
| **Dashboard** | Tab 0 (`RootNavigationScreen`) | `DashboardScreen` (`lib/features/dashboard/screens/dashboard_screen.dart:14`), Bento cards (`bento_*.dart`) | `SettingsService`, `HistoryService`, `UniquifierProvider` | SVG icons | `greetingMorning`, `greetingAfternoon`, `engineHardwareActive`, `storageAvailable`, `queueReady` | `widget_test.dart` (Sprint 82) | **ACTIVE** |
| **Studio Process & Modifiers** | Tab 1 (`RootNavigationScreen`) | `ProcessScreen` (`lib/features/process/screens/process_screen.dart:19`), `ProcessingScreen`, `SuccessScreen`, `ErrorScreen`, `BatchProcessingScreen`, `ModifiersCard` | `UniquifierProvider` (with 4 mixins), `FfmpegService`, `BatchQueueProvider` | LUTs (`assets/luts/*.cube`, 34 files), Icons | `selectVideo`, `startProcess`, `processingVideo`, `exportSuccess`, `sharpeningLabel`, `saturationLabel` | `ffmpeg_service_test.dart`, `filter_builders_test.dart`, `widget_test.dart` | **ACTIVE** |
| **History & Exports** | Tab 2 (`RootNavigationScreen`) | `RecentHistoryScreen` (`lib/features/history/screens/recent_history_screen.dart:12`), `HistoryItemCard`, `HistoryStorageBar` | `HistoryService`, `MediaScannerService`, `StorageService` | Thumbnail cache | `historyTitle`, `exportShareVideo`, `openGallery` | `widget_test.dart` | **ACTIVE** |
| **Microstock AI Feed** | Nav drawer / Ticker card | `MicrostockNewsScreen` (`lib/features/microstock/screens/microstock_news_screen.dart:15`), `MicrostockArticleSheet` | `MicrostockNewsService`, `UserNewsBookmarkService`, `TranslationService` | Web RSS / JSON cache | `inspirationTitle`, `trendMicrostockTitle`, `tapChipCopy` | `widget_test.dart` (Sprint 77) | **ACTIVE** |
| **Settings & Advanced** | TopAppBar / Dashboard gear | `SettingsScreen` (`lib/features/settings/screens/settings_screen.dart:20`), codec/resolution/upscale cards | `SettingsService`, `StorageService`, `DeviceCapabilityService` | App icon / assets | `settingsTitle`, `languageLabel`, `themeModeLabel`, `groupPreferences` | `widget_test.dart` | **ACTIVE** |
| **Profile Placeholder** | Tab 3 (`RootNavigationScreen`) | `ProfilePlaceholderScreen` (`lib/features/profile/screens/profile_placeholder_screen.dart:14`) | `SettingsService`, `NotificationService` | Avatar assets | `navProfile`, `profileTitle` | `widget_test.dart` | **STUB / PLACEHOLDER** |
| **Core FFmpeg Pipeline** | `FfmpegService.processVideo` (`ffmpeg_service.dart:321`) | Background runner (`ffmpeg_kit_flutter_new`) | `FfmpegCommandBuilder`, `FilterBuilders`, `VariationGenerator`, `RenderDiagnosticService`, `MediaProbeHelper` | `assets/luts/*.cube` | N/A (headless) | `ffmpeg_service_test.dart` (47 tests), `filter_builders_test.dart` (3 tests) | **ACTIVE** |
| **AI Super-Resolution** | `AiSuperResolutionService` (`ai_super_resolution_service.dart:34`) | Used by upscale config UI / resolver | `SettingsService`, `MethodChannel` (Vulkan probe) | `assets/models/realesr-animevideov3-x2/x4` (.bin/.param) | N/A | Tested via service stubs | **PARTIAL (Stub NCNN / Lanczos effective)** |

---

## 2. Design Map
- **Design System Source**: Follows Material 3 with customized dark/light theme tokens defined in `lib/core/theme/app_colors.dart` and `lib/core/theme/app_theme.dart`, aligned with the Obsidian Mint Precision design specification (`docs/stitch_offline_video_uniquifier_app/obsidian_mint_precision/DESIGN.md`).
- **Color Tokens**:
  - Dark surface base: `obsidianBase` (`#111817`), `surface` (`#1A2523`), `surfaceContainer` (`#22302D`).
  - Accent: `primary` / `mintSage` (`#A3EFD5`), `secondary` (`#4DFFB2`).
  - Text: `onSurface` (`#F2F6F4`), `onSurfaceVariant` (`#B9CBBF`).
  - Light palette: `forestDeep` (`#0E5535`), `offWhiteCanvas` (`#F4F7F5`).
- **Typography**: Inter (primary display/body) + JetBrains Mono (monospaced technical data, timecodes, byte sizes, status badges).
- **Hardcoded Styling Audit**:
  - `Color(0x` literal occurrences: 43 across 5 files (primarily in `app_colors.dart` and specialized toast/preview widgets).
  - `Colors.*` references: 68 occurrences across 32 files.
  - `BorderRadius.circular`: 158 occurrences across 46 files (mostly standard 4px/8px radii matching the DESIGN.md soft-corner industrial spec).
  - `TextStyle(` literal occurrences: 259 across the codebase (some use `AppTheme` / textTheme, others define inline mono styles).
- **Status**: **TOKENIZED** with minor inline font styling exceptions.

---

## 3. Anti-Slop Audit (After Mode)
Executed using `antislop` core + UI/copy/human/layoutmobile/code skills:

| Finding ID | Rule ID | File & Line | Priority | Description & Slop Pattern | Recommendation |
|---|---|---|---|---|---|
| `AS-01` | `R-02` (Excessive Card Decoration) | `lib/features/dashboard/widgets/bento_cards.dart:40-85` | Medium | Multiple nested rounded containers with subtle borders. While conforming to dark obsidian theme, some cards stack redundant container wrappers increasing widget tree depth. | Consolidate container hierarchy to reduce widget tree depth. |
| `AS-02` | `R-38` (Real Content or Honest Placeholder) / `R-15` (CTA/Placeholder Tone) | `lib/features/profile/screens/profile_placeholder_screen.dart:45-75` | Low | Profile screen is explicitly a placeholder ("Profile placeholder screen under active development..."). While functional, copy reads as generic placeholder text without honest offline context. | Update copy to be direct and explicit about offline local-first state, or wire real profile management if needed. |
| `AS-03` | `R-31` (Code Comment Redundancy) | `lib/core/services/ffmpeg_service.dart:320` | Low | Note: Line 320 holds a doc comment (`/// Executes FFmpeg with input staging, real-time statistics, & cleanup.`). No redundant inline comment `// Process video with ffmpeg` is present in the actual file; doc comment preserved per clean code. | **APPLIED (Tahap B AS-03)**: doc comment verified/preserved, no removal needed. |
| `AS-04` | `R-10` (Hardcoded Padding/Spacing Magic Numbers) | `lib/features/process/screens/process_screen.dart:128` (and `recent_history_screen.dart:475`) | Low | Use of magic padding `EdgeInsets.fromLTRB(16, 16, 16, 108)` for floating nav bar clearance. | **APPLIED (Tahap B AS-04)**: named constant `AppTheme.kBottomNavBarClearance` in `app_theme.dart:7`, used at `process_screen.dart:128`. |

- **Design Direction Gap**: There is no top-level `DESIGN.md` in the root repository; however, the comprehensive design spec exists at `docs/stitch_offline_video_uniquifier_app/obsidian_mint_precision/DESIGN.md`.

---

## 4. Removal Candidates (Flag-Only — Re-Verified via MCP Outline & Grep)

| Candidate Item | Reason & Re-Verification (`get_file_outline` + `path:line`) | Evidence (`path:line`) | Risk & Impact | Recommendation | butuh_konfirmasi |
|---|---|---|---|---|---|
| `TargetResolution.scaleFilter` | Unused helper method in resolution enum. Re-verified via `get_file_outline` on `lib/core/services/settings_service.dart` and grep (hits=1). | `lib/core/services/settings_service.dart:81` | Low; not invoked by filter builder (which builds canonical scale strings dynamically). | **DEFER** / Keep for API completeness | ya |
| `UserInterestService.flushQueue` | Unused batch queue flush method in interest telemetry service. Re-verified via grep (hits=1, doc comment explicitly states "Retained for test compatibility"). | `lib/core/services/user_interest_service.dart:329` | Low; internal helper method without active caller. | **KEEP** (part of telemetry stub / test compatibility) | ya |
| `UserNewsBookmarkService.isBookmarkedSync` | Synchronous bookmark check method. Re-verified via grep (hits=1). | `lib/features/microstock/services/user_news_bookmark_service.dart:36` | Low; async version used primarily, sync version available for synchronous checks. | **KEEP** (convenience method) | ya |
| Linux `my_application_init` | Empty static GTK GApplication init callback required by GTK C++ scaffolding. Re-verified via grep (hits=1 at line 136). (Note: old report draft line 57 reference corrected; line 57 is `FlDartProject`). | `linux/runner/my_application.cc:136` | Low; standard GTK / Flutter desktop C++ entrypoint scaffolding. | **KEEP** (platform scaffold) | ya |
| Unreferenced l10n keys | 74 l10n keys defined in `app_localizations_en.dart` / `app_localizations_id.dart` but accessed via fallback strings or not directly referenced via `l10n.*` in lib source. | `lib/l10n/app_localizations_en.dart` | Medium; Flutter intl delegate relies on keys for generated internationalization. Removing them breaks codegen. | **KEEP** (required by intl generator) | ya |

---

## 5. Fill Candidates (Flag-Only — Requires Approval)

| Candidate Item | Category | Effort | Dependency | Risk | Recommendation | butuh_konfirmasi |
|---|---|---|---|---|---|---|
| Profile Screen Real Data wiring | Feature completeness | M | `SettingsService` | Low | Replace placeholder profile with actual export statistics and local storage summary. | **FILL-BACKLOG** |
| Real-ESRGAN NCNN Native Bridge wiring | AI Upscaling | L | C++ / NCNN library binaries | High | Wire native JNI calls for real neural upscaling instead of Lanczos3 fallback, or update documentation to state AI upscaler is planned/stubbed. | **FILL-BACKLOG** (ADR already documents stub) |
| Empty State Error Handling & Retry UI | Error resilience | S | None | Low | Expand explicit error handling and retry UI paths across core screens: <br>1. `lib/features/process/screens/process_screen.dart:47-56`: File picker try/catch logs error and shows SnackBar ("Failed to open file picker."), but lacks an in-UI retry button or empty state card when pick fails.<br>2. `lib/features/history/screens/recent_history_screen.dart:214-222`: Storage load failure try/catch sets `_error` and displays error text banner (`recent_history_screen.dart:517-526`), but lacks an interactive retry action button in the error state view.<br>3. `lib/features/microstock/screens/microstock_news_screen.dart:82-90`: RSS feed fetch failure try/catch sets `_isLoading = false` but leaves article list empty without explicit network error banner or reload prompt. | **FILL-NOW** (Actionable UI resilience items) |

---

## 6. Proposed DESIGN.md (Extracted from existing tokens/screens)
If requested to formalize root `DESIGN.md`, the extracted spec from `docs/stitch_offline_video_uniquifier_app/obsidian_mint_precision/DESIGN.md` and `app_colors.dart` is:
- **Movement**: Technical Minimalist / Flat Utility.
- **Palette**: Obsidian Deep Base (`#111817`), Surface (`#1A2523`), Electric Mint (`#A3EFD5` / `#00F0A8`), Vivid Coral (`#FF4431`).
- **Typography**: Inter (Body/Headings) + JetBrains Mono (Monospaced Technical Data).
- **Radius**: 4px standard components, 8px major cards.
- **Elevation**: 0 (Flat tonal stacking with 1px solid borders `#2A3A37`).

---

## 7. Merge Diff & Confirm Gate (Phase 7.1 — Tahap A & B)

| Category | Item | Evidence (`path:line`) | Recommendation | Effort | Risiko | butuh_konfirmasi |
|---|---|---|---|---|---|---|
| Removal candidate | `TargetResolution.scaleFilter` | `settings_service.dart:81` | DEFER | S | Low | ya |
| Removal candidate | Linux `my_application_init` | `linux/runner/my_application.cc:136` | KEEP | S | Low | ya |
| Fill candidate | Profile Screen real data | `profile_placeholder_screen.dart` | FILL-BACKLOG | M | Low | ya |
| Fill candidate | Empty State Error Handling & Retry UI | `process_screen.dart:47`, `recent_history_screen.dart:214`, `microstock_news_screen.dart:82` | FILL-NOW | S | Low | ya |
| Anti-slop finding | `AS-01` Bento card nesting | `bento_cards.dart:40` | KEEP (Themed) | S | Low | ya |
| Anti-slop finding | `AS-03` FFmpeg doc comment | `ffmpeg_service.dart:320` | **APPLIED — KEEP (Doc comment verified/preserved)** | S | Low | ya |
| Anti-slop finding | `AS-04` Bottom nav clearance padding | `process_screen.dart:128` | **APPLIED (Tahap B AS-04)** — `AppTheme.kBottomNavBarClearance` | S | Low | ya |

---

## 8. Self-Check
- [x] 5/5 mandatory skills loaded (`senior-architect`, `clean-code`, `systematic-debugging`, `senior-qa`, `ponytail`) + stack skills (`flutter-expert`, `performance`, `ui-craft`, `a11y-audit`) + antislop skills.
- [x] Anti-slop self-install executed successfully; config dir resolved to `C:\Users\Administrator\.config\opencode\skills`; 7 skills verified with SKILL.md.
- [x] Evidence map re-verified: hash unchanged because args identical to E-01..E-29 (`7d4f87b7...`); complete query list appendix included.
- [x] Linux `my_application_init` re-verified (`linux/runner/my_application.cc:136`, grep hits=1) and categorized as required GTK platform scaffold (line 57 reference corrected).
- [x] Dead code 4 items re-verified via `get_file_outline` + grep (`scaleFilter`, `flushQueue`, `isBookmarkedSync`, `my_application_init`).
- [x] Empty state error handling & retry UI expanded with 3 specific file:line entries (`process_screen.dart:47`, `recent_history_screen.dart:214`, `microstock_news_screen.dart:82`) and concrete failure/gap reasons.
- [x] Phase Results added covering Phase -1 to Phase 2.
- [x] AS-01 terminology corrected to "widget tree depth"; AS-02 rule cross-checked against R-38 / R-15.
- [x] Report written to `0ai_context/reports/09-feature-design-map.md`.

---

## MCP Evidence Appendix & Query List
- `mcp_server`: codebase-memory-mcp
- `evidence_map_version`: `7d4f87b7e7ff73c75535291e67387844d859353bc6736a4ceb2c20e4a5351637`
- `index_stats`: nodes=2132, edges=6394, status=ready, indexed_at=2026-12-26T14:31:00Z.
- `evidence_map_status`: hash unchanged because args identical to E-01..E-29 (pure reuse; 0 new queries executed).

### Active E-01..E-29 Query List (`SEED.md §9`)
| ID | Tool | Args (canonical) |
|---|---|---|
| E-01 | check_index_coverage | paths=[lib,test], diagnostics=full, format=json |
| E-02 | detect_changes | base_branch=HEAD, scope=files, format=json, limit=30 |
| E-03 | get_architecture | path=lib, aspects=[file_tree] |
| E-04 | get_architecture | path=lib, aspects=[overview,languages,entry_points,boundaries,clusters,file_tree] |
| E-05 | get_architecture | aspects=[overview,languages,entry_points,boundaries,clusters,hotspots] |
| E-06 | get_file_outline | file_path=README.md, format=json, limit=200 |
| E-07 | get_file_outline | file_path=lib/core/models/batch_video_item.dart, limit=200 |
| E-08 | get_file_outline | file_path=lib/core/providers/uniquifier_provider.dart, limit=200 |
| E-09 | get_file_outline | file_path=lib/core/services/ai_super_resolution_service.dart, limit=200 |
| E-10 | get_file_outline | file_path=lib/core/services/ffmpeg_service.dart, limit=200 |
| E-11 | get_file_outline | file_path=lib/core/services/filter_builders.dart, limit=200 |
| E-12 | get_file_outline | file_path=lib/core/services/history_service.dart, limit=200 |
| E-13 | get_file_outline | file_path=lib/core/services/render_diagnostic_service.dart, limit=200 |
| E-14 | get_file_outline | file_path=lib/core/services/settings_service.dart, limit=200 |
| E-15 | get_file_outline | file_path=lib/core/services/user_interest_service.dart, limit=200 |
| E-16 | get_file_outline | file_path=lib/core/utils/path_redactor.dart, limit=200 |
| E-17 | get_file_outline | file_path=lib/features/microstock/services/user_news_bookmark_service.dart, limit=200 |
| E-18 | get_graph_schema | diagnostics=full, format=json |
| E-19 | index_repository | mode=full, repo_path=<repo> |
| E-20 | index_status | diagnostics=summary, format=json |
| E-21 | list_projects | detail=stats |
| E-22 | manage_adr | mode=get, format=json |
| E-23 | query_graph | MATCH (a)-[r:IMPORTS]->(b) RETURN a.file_path,b.file_path LIMIT 200 |
| E-24 | search_code | pattern=README, mode=files, limit=5 |
| E-25 | search_graph | name_pattern=Provider, limit=50, fields=5 |
| E-26 | search_graph | label=Function, max_degree=0 |
| E-27 | search_graph | label=Method, max_degree=0 |
| E-28 | search_graph | 15 key entity names regex |
| E-29 | trace_path | function_name=processVideo, limit=60 |
