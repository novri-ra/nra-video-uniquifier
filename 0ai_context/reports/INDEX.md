# Reports Index

Active and recent reports for this project live in `0ai_context/reports/` while
the current phase is open. Once a phase closes, its reports are moved under
`archive/` and summarized in the table below.

## Archived Phases

| Phase | Folder | Scope |
|---|---|---|
| Phase 1 | `archive/phase1-foundation/` | Foundation work and initial architecture |
| Phase 2 | `archive/phase2-polish-and-v1.0.0/` | Polish leading up to v1.0.0 |
| Phase 3 | `archive/phase3-v1.0.1-to-v1.0.3/` | Releases v1.0.1 - v1.0.3 |
| Phase 4 | `archive/phase4-v1.0.5-fixes/` | Reports 086-120: baseline audit, silent-catch remediation, privacy fixes |
| Phase 5 | `archive/phase5-v1.0.5-audit/` | Reports 123-138: stability and quality, LUT setup, navigation tests, FFmpeg stall audit, filter bottlenecks, audio leaks, mapper refreshes, and context migration |
| Phase 6 | `archive/phase6-ffmpeg-fixes/` | Reports 139-140: Deep system audit, FFmpeg buffer queue overflow fix, muxer queue depth guard, CFR enforcement, dead code cleanup |
| Phase 7 | `archive/phase7-preview-audit/` | Reports 141-142: Popup Preview lifecycle audit, effect stacking stress test, dead-code inventory, and OOM adaptive resource safeguards |
| Phase 8 | `archive/phase8-v1.1.1/` | Reports 143-163: Deep system audit, LUT features, telemetry, custom export, dynamic memory budgets, complex graphs v7, v1.1.1 release stabilization |

## Active Reports (not yet archived)

Reports 164-178 document the post-v1.1.1 work. They stay in `0ai_context/reports/` until the next phase closes. Number gaps (168, 176) are intentional - no report was filed for those slots.

- **164** - Context Re-map & Evidence Refresh (`reports/164-update-evidence-refresh.md`).
- **165** - Post-Release Documentation Synchronization & Version Reconciliation (`reports/165-chore-doc-sync-and-version-reconciliation.md`).
- **166** - Archive Phase 8 Reports 143-163 (`reports/166-chore-archive-reports.md`).
- **167** - Final Docs Commit (`reports/167-final-docs-commit.md`).
- **169** - Forensic Audit: Effect/LUT Pipeline UI -> FFmpeg (`reports/169-audit-effect-pipeline.md`).
- **170** - Fix P0: LUT Pipeline (`hasVisual`, fallback pass-through, `noCompress`) (`reports/170-fix-p0-lut-pipeline.md`).
- **171** - Final Device Validation on Realme 3 Pro (`reports/171-final-device-validation.md`).
- **172** - Fix `ModifiersCard` RenderFlex Overflow on Small Screens; suite at 238/238 (`reports/172-fix-widget-test-overflow.md`).
- **173** - Final Deployment Sync (push, rebuild, install v1.1.1) (`reports/173-final-deployment-sync.md`).
- **174** - Audit: Navigation & Settings + LUT Opacity Slider with FFmpeg `blend` (`reports/174-audit-navigation-and-lut-opacity.md`).
- **175** - Fix Navigation Bugs (NAV-01..04), Disable Dead Settings (SET-01/02), and Fix 99% Render Hang (0-byte guard + OOM guard) (`reports/175-fix-nav-bugs-and-render-hang.md`).
- **177** - Real-time LUT Opacity Preview with Debounce (`reports/177-feat-lut-opacity-preview.md`).
- **178** - Context Mapping Synchronization (`reports/178-chore-context-mapping-sync.md`).

The next free report number is `179` (tracked as `next_report_number` in `0ai_context/index.json`).

See `0ai_context/findings.json` for the authoritative finding state and
`0ai_context/index.json` for report -> path mappings.
