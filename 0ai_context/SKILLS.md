---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: UPDATE
generated_at: 2026-12-25T13:36:38Z
evidence_map_version: 71fe5623091d0d0c9575c8b10b9e67159c1eb618fdbc00c4a469bb5e1513f1c1
parent_report: reports/03-truth-baseline.md
---

# SKILLS — Loaded & Recommended Capabilities

## Mandatory Skills (5/5 loaded, none missing)
| Skill | Status | Use in this session |
|---|---|---|
| `senior-architect` | loaded | Architecture summary, module dependency map, documentation conventions |
| `clean-code` | loaded | Naming/structure rules, small functions, verification self-check |
| `systematic-debugging` | loaded | Investigation-first approach for future bug-fix runs |
| `senior-qa` | loaded | Test commands, coverage/test-gap notes, quality-gate planning |
| `ponytail` | loaded | Minimal complete change; smallest diff, no unrequested abstraction (added Wave 0) |

Missing skills: none (`[MISSING:...]` count = 0).

## Per-stack Skills (recommended for Phase 1 findings)
- `flutter-expert` — Flutter/Dart 3 widgets, multi-platform builds (Android/Windows/Linux targets in repo).
- `mobile-design` / `mobile-native` — mobile interaction conventions for Android/iOS shells.
- `ui-craft` — avoid generic UI when editing the 8 feature screens/widget groups.
- `a11y-audit` — accessibility pass for shared widgets and settings controls.
- `performance` — FFmpeg/staging and Dart runtime profiling when optimizing renders.
- `senior-qa` (mandatory) — test strategy for 27 test files and FFmpeg regression matrix.

## MCP Usage Matrix
| Task | Primary | Fallback |
|---|---|---|
| Mapping | file_outline, search_symbols | path:line reads |
| Dead-code | find_references, incoming_edges | grep + manual confirm |
| Dependency | get_dependency_graph | get_graph_schema |
| Impact analysis | find_references | reverse grep |

Actual server (`codebase-memory-mcp`) tool mapping:
- Mapping -> `get_file_outline`, `search_graph`, `search_code`.
- Dependency -> `query_graph` (IMPORTS), `get_architecture` (boundaries/clusters), `get_graph_schema`.
- Impact analysis -> `trace_path`, `search_graph`, `query_graph`; no `find_references`/`incoming_edges` tool exists in this server, so grep cross-check is the fallback.
- Dead-code -> `search_graph(max_degree=0)` + `git grep` cross-check (documented in STATE hygiene).

## Notes
- Mandatory skills are 5 per remediation prompt; `ponytail` added to this file at the Wave 0 confirm gate.
- Load mandatory skills at the start of every session before touching artifacts.
- If 2+ mandatory skills are missing in a future environment, stop with a blocker message.
- Tier gate: this session is T1 (tool calling + MCP verified, large context).
