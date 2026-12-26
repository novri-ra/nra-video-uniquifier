---
generator: prompt-pemetaan-v3.1
schema_version: 3.1
mode_created: BOOTSTRAP
mode_last_update: BOOTSTRAP
generated_at: 2026-12-25T12:52:36Z
evidence_map_version: f1f8a7b19144cb2712f62335838fe12ffed3239ad467256c1818cbde0891842b
parent_report: reports/01-bootstrap.md
---

# 0ai_context — Context Packet (schema 3.1)

## Why the `0` prefix
- `0` sorts before letters/symbols in default lexicographic order, pinning the context folder to the top of file explorers, `ls`, and glob output.
- `_ai_context` / `_context` relies on underscore-private conventions that sort inconsistently across tools and locales; `0ai_context` stays stable and is not mistaken for a code module.

## Workflow
1. Paste `0ai_context/SEED.md` into a new AI chat.
2. Agent reads `STATE.md`, then newest `reports/NN-slug.md`, then `OPENCODE-TEMPLATE.md` and `SKILLS.md`.
3. Work is logged in `reports/NN-slug.md` (zero-padded, no dates).
4. Update `STATE.md` (TODO, git, MCP index, hygiene) after the session.

## Files
| File | Role |
|---|---|
| `SEED.md` | Stable project spine: identity, commands, architecture, dependencies, entities, tree, continuation guide, glossary, evidence index |
| `STATE.md` | Live snapshot: timestamp, git, commits, TODO, MCP status, module health, hygiene, cleanup log, manual notes |
| `OPENCODE-TEMPLATE.md` | Reusable phase-by-phase session skeleton + common patterns |
| `SKILLS.md` | Loaded mandatory skills, stack skills, MCP usage matrix |
| `README.md` | This guide |
| `reports/README.md` | Report naming and archive rules |
| `reports/NN-slug.md` | Per-session work reports |

## Report rule
Every report ends with an `## MCP Evidence` appendix listing tools, queries, result counts, evidence IDs (`E-NN`), and the `evidence_map_version` sha256.

## Ownership markers
- `AUTO` blocks are replaced on re-runs; `HUMAN` blocks are never modified; `HYBRID` preserves `human-line` entries and refreshes `auto-line` entries; `PRESERVE` and `APPEND` keep existing content (APPEND adds at block end).
