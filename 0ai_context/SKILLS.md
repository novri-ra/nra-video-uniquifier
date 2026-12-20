---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: MIGRATE-LEGACY
mode_last_update: UPDATE
generated_at: 2026-12-20T07:50:19Z
evidence_map_version: 639e26e176c7206da1894a1b162bcd556789b7914159d8ae1cf23785bba599a4
parent_report: 178-chore-context-mapping-sync.md
---

# Skills & MCP Usage Matrix

## Mandatory Skills
1. `senior-architect`
2. `clean-code`
3. `systematic-debugging`
4. `senior-qa`

## Per-Stack Skills
- Flutter / Dart: `flutter-expert`, `mobile-design`, `mobile-native` (touch targets, platform conventions).
- UI passes for `lib/features/**`: `ui-craft`, `a11y-audit`, `polish`.

## MCP Usage Matrix (codebase-memory-mcp)

| Task | Primary | Fallback |
|---|---|---|
| Mapping | `get_file_outline`, `search_graph` | path:line reads |
| Dead-code | `search_graph` with `max_degree:0` + `trace_path` inbound | grep + manual confirm |
| Dependency | `get_architecture(aspects=["dependencies"])` | `get_graph_schema` + import grep |
| Impact analysis | `trace_path` (inbound/outbound) | reverse grep |
| Change impact | `detect_changes` | `git diff` + grep |

Notes:
- `search_graph` requires at least one filter (`query`, `label`, `name_pattern`, `file_pattern`, `semantic_query`).
- No `fan_in`/`fan_out` in this graph; use incoming-edge aggregation and mark results unverified.
- `query_graph` accepts only a subset of openCypher; `count(*)` and `AS` are unreliable.
