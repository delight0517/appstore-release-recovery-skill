# Changelog

All notable changes to this skill are documented here. Format loosely follows
[Keep a Changelog](https://keepachangelog.com/).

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
