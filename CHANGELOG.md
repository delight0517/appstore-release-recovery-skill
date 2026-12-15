# Changelog

All notable changes to this skill are documented here. Format loosely follows
[Keep a Changelog](https://keepachangelog.com/).

## [1.2.0] - 2026-12-15

### Added
- Claude Code plugin packaging: `.claude-plugin/plugin.json` and a
  marketplace file (`.claude-plugin/marketplace.json`, marketplace
  `delight0517-plugins`), so the skill installs with `/plugin install`.
- Codex plugin packaging: root `plugin.json` (Agent Plugins format) and
  `.agents/plugins/marketplace.json`.
- `skills/appstore-release-recovery/SKILL.md`, the copy the plugins load, and
  `scripts/check-skill-sync.sh` to keep it identical to the root `SKILL.md`.

## [1.1.0] - 2026-09-02

### Added
- Guideline 2.1(a) (macOS) case: sandboxed Electron app crashing on launch
  with `mach_port_rendezvous ... bootstrap_check_in ... Permission denied`.
  Root cause (missing `application-groups` entitlement for Chromium's
  internal Mach IPC), the non-obvious team-prefix-vs-`group.`-prefix
  requirement, the Developer Portal workaround to get the right wildcard, and
  why this crash is impossible to reproduce locally (AMFI blocks distribution
  profiles with restricted entitlements outside Xcode's managed run).
- Explicit warning that this crash is a common regression from over-eager
  2.4.5 entitlement trimming (2-b) — a caution note added there too.

## [1.0.0] - 2026-09-01

### Added
- Initial public release of the `appstore-release-recovery` Claude Code skill.
- Fixed working order: capture rejection reason -> web research -> classify ->
  fix -> resubmit.
- Guideline coverage: 4.3(a) Spam, 2.3.8 Accurate Metadata, 2.4.5 macOS
  Hardware Compatibility (excess entitlements), 2.1 / 5.1.1(v) demo account.
- Entitlement diagnostic procedure with `grep` commands for Electron, Xcode
  and Flutter macOS builds.
- electron-builder Mac App Store signing traps (provisioning profile extension,
  identity double-matching, installer certificate).
- Token-saving JavaScript snippets for App Store Connect state checks and form
  filling.
- `altool` upload flow, export compliance handling, fixed resubmission button
  order.
- Screenshot re-capture guide and source-damage recovery notes.
- English primary text with a Korean summary section.
- `README.md`, `INSTALL.md`, MIT `LICENSE`, GitHub Pages landing (`docs/`).
