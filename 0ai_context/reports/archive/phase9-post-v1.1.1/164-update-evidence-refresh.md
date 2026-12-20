---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: UPDATE
mode_last_update: UPDATE
generated_at: 2026-12-10T01:36:00Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: null
---

# 164 — Context Re-map & Evidence Refresh

## Skills Loaded
| Skill | Status | Applied to |
|---|---|---|
| `senior-architect` | loaded | §3 architecture, §4 dependency map, module boundaries |
| `clean-code` | loaded | trimming stale prose, naming, no speculative rewrites |
| `systematic-debugging` | loaded | dead-code verdicts require evidence (graph + grep), not guesses |
| `senior-qa` | loaded | verification matrix, self-check gates, test/lint command inventory |

4/4 loaded, none missing.

## MCP Evidence
- mcp_server: `codebase-memory-mcp`
- tools_used: `index_repository`, `index_status`, `search_graph`, `get_file_outline`, `get_graph_schema`, `get_architecture`
- index_stats: 3364 nodes / 8130 edges, `indexed_at = 2026-12-10T01:32:04Z`, mode `moderate`
- smoke_tests:
  - Q1 `search_graph(name_pattern="FfmpegService")` → pass (5 rows, total 9)
  - Q2 `get_file_outline("lib/main.dart")` → pass (3 decls: `main`, `VideoUniquifierApp`, `build`)
  - Q3 `get_graph_schema` → pass (14 node labels, 19 edge types)
- failed_calls: none
- evidence_ids: E-01 … E-08
- evidence_map_version: `639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4`

## Mode & Plan
- Tier: **T1** (MCP callable in-turn, context ≥64k, structured output reliable).
- Detected: source files present, `0ai_context/` present with `schema_version: 3.1`, no `.lock`, git repo on `development`.
- Mode: **UPDATE** (table rule: has_0ai_context + schema_version 3.1).
- Pre-flight catalog: `SEED.md`, `STATE.md` = v3-native (9 and 8 marker pairs); `OPENCODE-TEMPLATE.md`, `SKILLS.md`, `README.md`, `reports/README.md` = v3-no-markers (PROPOSE path); `HANDOFF.md`, `OPENCODE-PROMPT-SPEC.md`, `CHANGELOG-map.md` = no-frontmatter (out of scope, untouched); `INDEX.md`/`index.json` = repo registries (untouched).
- No core file exceeds 10,000 lines. No corrupt frontmatter.
- Report slot reserved: `164` (max existing = 163, `index.json.next_report_number = 164`).

## Phase Results

### Phase 0 — Evidence baseline
Index rebuilt from scratch (`mode=moderate`). Prior STATE recorded 2908/7070; the graph has grown to 3364/8130 (+456 nodes / +1060 edges) since the last map. Evidence map rebuilt and re-sorted; previous `evidence_map_version` was `e3b0c442…` (sha256 of empty input), i.e. the previous run recorded no queries — this run fixes that.

### Phase 1 — Deep scan
- Manifest: `pubspec.yaml` — Flutter `>=3.10.0 <4.0.0`, version `1.1.0+6`, 19 runtime deps, 2 dev deps. No Go/Node/Python manifests.
- Entry points: `lib/main.dart::main`, `linux/runner/main.cc::main` (per E-01).
- Layout (actual): `lib/core/{models,providers,services,theme,utils}`, `lib/features/{batch,dashboard,history,microstock,navigation,process,profile,settings}`, `lib/shared/widgets/`, `lib/l10n/`. **SEED §6 still described the pre-refactor `models/services/ui/widgets` layout — corrected.**
- Scale: 100 Dart files in `lib/`, 27 test suites; largest files `modifiers_card.dart` (35.7 KB), `ffmpeg_service.dart` (32.9 KB), `filter_builders.dart` (32.2 KB).
- Languages: Dart 124 files in graph, plus C/C++ (ncnn JNI), Swift, Kotlin, YAML.
- Dependency edges (imports, folder→folder): process→core/services 16, microstock→core/services 11, core/providers→core/services 11, settings→core 9, process→core/providers 7, shared/widgets→core/theme 6.
- Doc noise: 1170 `Section` nodes from `0ai_context/reports/**` dominate name searches (e.g. `FfmpegService` matched 5 report sections). Use `file_pattern` filters on future searches.

### Phase 2 — Hygiene (flag-only)
- `.gitignore`: **unchanged** — already covers `build/`, `.dart_tool/`, `*.mp4`, `Movies/`, keystores, `*.log`, `*.tmp`, `__pycache__/`, test artifacts.
- Junk flagged, nothing deleted: `build/`, `.dart_tool/`, `Movies/` (all ignored by git).

Dead-code table (A10):

| file | query_id | incoming_refs | grep_hits | verdict |
|---|---|---|---|---|
| `lib/features/microstock/screens/microstock_ai_screen.dart` | E-06 (`Class`, `max_degree:0`) | 0 | 2 (definition + constructor, same file only) | **dead-code candidate** — flag only, needs user confirmation |
| `lib/features/dashboard/helpers/seasonal_event_helper.dart` (`SeasonalCampaignInfo`) | E-06 | 0 | 9+ (declared and returned by its own static helpers) | not dead — internally used |
| `windows/CMakeLists.txt` / `linux/CMakeLists.txt` (`APPLY_STANDARD_SETTINGS`) | E-07 | 0 | build-script macro | not dead — build files |
| `linux/runner/my_application.cc` (`my_application_init`) | E-07 | 0 | native entry glue, parse-partial file | unverified — grep-only territory |

Coverage caveat: 5 files are parse-partial (native C/C++ runner glue). Per `index_status`, use grep there; no dead-code claims were made in those ranges.

### Phase 3–7 — Draft
Drafted to staging `%TEMP%/0ai_context-e7f12d2f/`: `SEED.md`, `STATE.md`, `SKILLS.md`, `OPENCODE-TEMPLATE.md`, `README.md`, `reports/README.md`, `reports/164-update-evidence-refresh.md`, plus `_evidence.md`, `_scan.md`, `_merge_plan.md`. No writes to `0ai_context/**` yet.

Content changes proposed:
- `SEED.md`: §2 adds format/l10n/codegen commands; §3 restructured with E-01/E-08 citations, adds AI super-resolution + OOM scoring; §4 corrected dependency list (`ffmpeg_kit_flutter_new`, not `…_https`) + real folder edges; §6 replaced with the real feature-first tree; §7 updated continuation; §9 rebuilt to E-01…E-08.
- `STATE.md`: ts/git/commits refreshed (HEAD `15dcfeb`, clean tree), MCP index 3364/8130, health rewritten around actual fan-in hotspots, hygiene reports 1 dead-code candidate, cleanup log appended.
- `SKILLS.md`: **correctness fix** — matrix referenced tools that do not exist (`file_outline`, `search_symbols`, `find_references`, `get_dependency_graph`); now maps to `get_file_outline`, `search_graph`, `trace_path`, `get_architecture`, `detect_changes`.
- `OPENCODE-TEMPLATE.md`, `README.md`, `reports/README.md`: frontmatter refresh + small accuracy edits (budgets note, file map, report naming incl. next-integer source).

## Merge Diff
| file | action | reason | bytes_delta | sections_changed |
|---|---|---|---|---|
| `0ai_context/SEED.md` | MERGE | v3-native (9 marker pairs) | +~3.5 KB | `cmd`, `arch`, `deps`, `entities`, `tree`, `continuation`, `glossary(auto)`, `evidence-index`; `identity(human line)` preserved |
| `0ai_context/STATE.md` | MERGE | v3-native (8 marker pairs) | +~4.3 KB | `ts`, `git`, `commits`, `mcp-index`, `health`, `hygiene`, `cleanup-log(append)`; `todo(PRESERVE)` and `Manual Notes(HUMAN)` untouched |
| `0ai_context/SKILLS.md` | PROPOSE (a) | v3-no-markers | +~1.2 KB | full replace |
| `0ai_context/OPENCODE-TEMPLATE.md` | PROPOSE (a) | v3-no-markers | +~0.7 KB | full replace |
| `0ai_context/README.md` | PROPOSE (a) | v3-no-markers | +~0.6 KB | full replace |
| `0ai_context/reports/README.md` | PROPOSE (a) | v3-no-markers | +~0.4 KB | full replace |
| `0ai_context/reports/164-update-evidence-refresh.md` | CREATE | new report slot | +this file | — |
| `0ai_context/index.json`, `reports/INDEX.md`, `HANDOFF.md` | SKIP | repo registries / out of spec scope | 0 | — |

## Self-Check

| Check | Result |
|---|---|
| 7+ artifacts (6 core + report) | pass — 8 files in `0ai_context/`, report created |
| `SEED.md` < 600 lines | pass — 110 lines |
| frontmatter `schema_version: 3.1` on every written file | pass (6 core + report) |
| `mode_created` set, `mode_last_update` = UPDATE | pass (SEED/STATE report generator files; new report has both = UPDATE) |
| AUTO/HUMAN/HYBRID marker balance | pass — SEED 9/9, STATE 8/8, others have no markers by design |
| `.gitignore` | unchanged (documented in STATE hygiene) |
| 4-backtick fences | pass — 0 hits in `0ai_context/*.md` and `reports/*.md` |
| BOM / CRLF on files written this run | pass — all 7 clean, LF only |
| `SEED.md` §9 ≥ 3 `E-NN` | pass — 8 unique IDs |
| source untouched (`lib/`, `test/`, platform dirs) | pass — `git status` shows only `0ai_context/**` |
| git delta limited to `0ai_context/**` + `.gitignore` | pass — 6 modified + `.lock` + new report |
| lock released only after checks pass | pass — released after this table |
| pre-existing CRLF (not written this run) | noted — `CHANGELOG-map.md`, `OPENCODE-PROMPT-SPEC.md`, `INDEX.md`; untouched |

### Applied file hashes (sha256)
```text
1145dff19b86d849a25ac5be1ae6706a4d683f40ec2139879d7dd1c884ff58e0  SEED.md
4ce53816d9320c09ed75daf2eb666fa773bdb350a98a4788d4877df259b7fe01  STATE.md
4679058a95dc0115422081abe1186ffbb50171794943603ee880d5d9ea37df9b  SKILLS.md
dfcf6134dba7313b29572f3dfce95755ee5d111c1b67881c275cfbc69b703e1b  OPENCODE-TEMPLATE.md
d2e0a488549d57cd469a01e57e922b649f600f31e34ee0b3acfb1ebb64883cec  README.md
a5579eacc3e07e9338e69665d910d33a1b1784d2cee3ff86ba6851131491b3de  reports/README.md
```

Backup: branch `0ai-context-backup-20261210-013614` at HEAD `15dcfeb`.

## Open Items for the User
1. `HANDOFF.md` still describes Report 163 as latest and a stale 8-file mapping convention. Not in this run's artifact scope — say the word and it gets its own report.
2. Dead-code candidate `microstock_ai_screen.dart` (7.9 KB, zero references). Deletion needs explicit confirmation; nothing was deleted.
3. Evidence index now includes repo doc sections (1170 `Section` nodes). Consider adding `0ai_context/**` to a `.cbmignore` so future name searches hit code first.
4. `STATE.md` Cleanup Log claims a P1 finding (`AUDIT-20261115-038`, batch LUT forwarding) was left active in Report 147, but later entries (154/163) describe the forward as shipped. `findings.json` says zero active. Contradiction is historical; not changed here.

## MCP Evidence Appendix
| ID | Tool | Args | Result | Used in |
|---|---|---|---|---|
| E-01 | `get_architecture` | `{"aspects":["overview"],"project":"nra_video_uniquifier"}` | 3364/8130, 7 languages, 15 packages, 2 entry points, 10 hotspots | §3, Focus, health |
| E-02 | `get_file_outline` | `{"file_path":"lib/main.dart","limit":40,"project":"nra_video_uniquifier"}` | 3 decls | §3, smoke Q2 |
| E-03 | `get_graph_schema` | `{"project":"nra_video_uniquifier"}` | 14 labels / 19 edge types | smoke Q3 |
| E-04 | `index_repository` | `{"mode":"moderate","repo_path":"."}` | indexed, 3364/8130 | Phase 0 |
| E-05 | `index_status` | `{"diagnostics":"summary","project":"nra_video_uniquifier"}` | ready, 5 parse-partial | coverage caveats |
| E-06 | `search_graph` | `{"label":"Class","limit":25,"max_degree":0,"project":"nra_video_uniquifier"}` | zero-degree classes | dead-code table |
| E-07 | `search_graph` | `{"label":"Function","limit":15,"max_degree":0,"project":"nra_video_uniquifier"}` | 3 zero-degree fns (build scripts) | dead-code table |
| E-08 | `search_graph` | `{"limit":5,"name_pattern":"FfmpegService","project":"nra_video_uniquifier"}` | 5 of 9 rows | smoke Q1, §3 |

evidence_map_version: `639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4`
