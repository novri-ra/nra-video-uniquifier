# Reports Index

Active and recent reports for this project live in `0ai_context/reports/` while
the current phase is open. Once a phase closes, its reports are moved under
`archive/` and summarized in the table below. Every report file is registered
in `0ai_context/index.json` with a unique registry number.

## Active Reports (not yet archived)

Reports 174–182 remain in `0ai_context/reports/` until the next phase closes.
Number gaps (168, 176) are intentional — no report was filed for those slots.
Reports 164–167 and 169–173 were archived into `archive/phase9-post-v1.1.1/`.

- **174** — [Audit: Navigation & Settings + LUT Opacity Slider with FFmpeg `blend`](174-audit-navigation-and-lut-opacity.md)
- **175** — [Fix Navigation Bugs (NAV-01..04), Disable Dead Settings (SET-01/02), and Fix 99% Render Hang](175-fix-nav-bugs-and-render-hang.md)
- **177** — [Real-time LUT Opacity Preview with Debounce](177-feat-lut-opacity-preview.md)
- **178** — [Context Mapping Synchronization](178-chore-context-mapping-sync.md)
- **179** — [Deep Audit & Report Registry Cleanup](179-deep-audit-and-report-registry-cleanup.md)
- **180** — [Resolve Silent-Catch Gate & Commit Report 179](180-resolve-catch-gate-and-commit-report-179.md)
- **181** — [Fix Raw Exception Interpolation (AUDIT-20261220-043)](181-fix-raw-e-interpolation-audit-043.md)
- **182** — [Rebuild Release APK 1.1.1+8 (Reports 174–181)](182-rebuild-release-apk-post-report-181.md)

The next free report number is `183` (tracked as `next_report_number` in `0ai_context/index.json`).

Silent-catch gate (Report 180, defined in `HANDOFF.md` §14): empty-body catches in `lib/` = 0; the literal `catch (_)` scan finds 4 documented non-empty fallback handlers (Report 146) and is an inventory, not a failure gate.

Raw exception interpolation gate (Report 181, `HANDOFF.md` §14): raw `$e` exception interpolation in `lib/` = 0 code sites; wrap exception and stack trace text with `redactException`.

Release artifact (Report 182): `app-arm64-v8a-release.apk` rebuilt from `aed20d0` at version `1.1.1+8` (versionCode 2008; 124,650,660 B; built 2026-12-20 19:12:09 local) and installed on Realme 3 Pro device `5e599699`; manual device checklist pending.

## Archived Phases

| Phase | Folder | Scope |
|---|---|---|
| Phase 1 | `archive/phase1-foundation/` | Foundation work and initial architecture |
| Phase 2 | `archive/phase2-polish-and-v1.0.0/` | Polish leading up to v1.0.0 |
| Phase 3 | `archive/phase3-v1.0.1-to-v1.0.3/` | Releases v1.0.1 - v1.0.3 |
| Phase 4 | `archive/phase4-v1.0.5-fixes/` | Reports 086–120: baseline audit, silent-catch remediation, privacy fixes |
| Phase 5 | `archive/phase5-v1.0.5-audit/` | Reports 123–138: stability and quality, LUT setup, navigation tests, FFmpeg stall audit, filter bottlenecks, audio leaks, mapper refreshes, and context migration |
| Phase 6 | `archive/phase6-ffmpeg-fixes/` | Reports 139–140: Deep system audit, FFmpeg buffer queue overflow fix, muxer queue depth guard, CFR enforcement, dead code cleanup |
| Phase 7 | `archive/phase7-preview-audit/` | Reports 141–142: Popup Preview lifecycle audit, effect stacking stress test, dead-code inventory, and OOM adaptive resource safeguards |
| Phase 8 | `archive/phase8-v1.1.1/` | Reports 143–163: Deep system audit, LUT features, telemetry, custom export, dynamic memory budgets, complex graphs v7, v1.1.1 release stabilization |
| Phase 9 | `archive/phase9-post-v1.1.1/` | Reports 164–167 and 169–173: post-v1.1.1 evidence refresh, docs/version reconciliation, archival, effect/LUT audit, P0 fixes, device validation, overflow fix, deployment sync |
| Legacy (pre-103) | `archive/legacy-pre-103/` | Legacy sprint reports 086–094, 096–097 moved out of the active root; archive root `archive/` retains legacy 01–85 |

Registry note: legacy duplicate prefixes are disambiguated with decimal aliases
in `0ai_context/index.json` (for example, phase 4's duplicate of legacy `86`
is registered as `86.1`). Files themselves are not renamed. Moved legacy
reports 86–94, 96–97 remain in `archive/legacy-pre-103/`.

See `0ai_context/findings.json` for the authoritative finding state and
`0ai_context/index.json` for report → path mappings.
