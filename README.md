# appstore-release-recovery

> **Your app got rejected. Claude Code takes it from the reason to resubmission.**
> When review rejects your build, this skill loads automatically and runs a fixed
> flow: capture the exact reason → research the guideline → fix the real cause →
> rebuild → re-upload → resubmit.

A [Claude Code](https://docs.claude.com/en/docs/claude-code) **skill** that turns
an App Store / Mac App Store rejection into a fix-and-resubmit plan.

Point Claude Code at your rejected app and it will: capture the exact rejection
message from App Store Connect, research the guideline on the web, classify the
real cause, apply the fix, and walk the resubmission back through review — in a
fixed order, with the traps other developers hit already mapped out.

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Claude Code](https://img.shields.io/badge/Claude%20Code-skill-8A63D2)
![Platform](https://img.shields.io/badge/platform-App%20Store%20%2F%20Mac%20App%20Store-lightgrey)
![Status](https://img.shields.io/badge/status-used%20in%20production-success)

## Why

Built by a student developer running 10+ apps on the App Store, out of the
rejection patterns that kept coming back: 2.4.5 excess entitlements, 4.3 "spam"
that was really a screenshot mix-up, electron-builder Mac App Store signing
traps. Instead of researching from scratch each time, the answer — *which file to
check, in what order* — is encoded here as a table and a set of checklists.

Real case: a shipping macOS app was auto-rejected under Guideline 2.4.5 for a
`com.apple.security.network.server` entitlement it never used. Diagnosed the
unused entitlement, removed it from both plists, cleared three electron-builder
MAS signing traps, rebuilt, re-uploaded and resubmitted — all through this flow,
with one human confirmation at the end. It does not promise approval; Apple
decides that.

Most rejections are not bugs in the app — they are the *submission* filled in
wrong: screenshots from a different app, review notes describing another product,
a macOS build carrying entitlements it never uses, a login wall with no demo
account. This skill encodes the diagnostic order so you (or Claude) stop guessing
and stop wasting tokens clicking around App Store Connect.

Covered guidelines and traps:

- **4.3(a) Design: Spam** — suspect the submission first; verify screenshots and
  review notes actually belong to this app.
- **2.3.8 Accurate Metadata** — name / icon mismatch.
- **2.4.5 Hardware Compatibility (macOS)** — excess entitlements flagged by
  automated analysis; how to prove an entitlement is unused before removing it.
- **2.1 / 5.1.1(v)** — login wall, missing review demo account.
- **electron-builder Mac App Store signing** — three specific signing traps
  (provisioning profile extension, identity double-matching, installer
  certificate).
- Screenshot re-capture, source-damage recovery, `altool` upload, export
  compliance, and the exact resubmission button order.

## Install

### As a Claude Code plugin (recommended)

Inside a Claude Code session (v2.1.275 or later):

```
/plugin install appstore-release-recovery --marketplace delight0517/appstore-release-recovery-skill
```

Or from your shell:

```bash
claude plugin marketplace add delight0517/appstore-release-recovery-skill
claude plugin install appstore-release-recovery@delight0517-plugins
```

Update later with `claude plugin update appstore-release-recovery@delight0517-plugins`.

### As a Codex plugin

```bash
git clone https://github.com/delight0517/appstore-release-recovery-skill
codex plugin marketplace add ./appstore-release-recovery-skill
```

Then install **App Store Release Recovery** from the plugin directory. The
Codex catalog lives in `.agents/plugins/marketplace.json`.

### As a plain skill

Clone into your Claude Code skills directory:

```bash
git clone https://github.com/delight0517/appstore-release-recovery-skill \
  ~/.claude/skills/appstore-release-recovery
```

Or add it to a single project:

```bash
git clone https://github.com/delight0517/appstore-release-recovery-skill \
  <your-project>/.claude/skills/appstore-release-recovery
```

See [INSTALL.md](INSTALL.md) for the git-submodule setup and for verifying that
Claude Code picked the skill up.

## Use

Once installed, just describe the situation in a Claude Code session:

> My app got rejected under 2.4.5 on macOS — "includes the
> `com.apple.security.network.server` entitlement but does not appear to have
> matching functionality."

or

> 내 앱이 App Store에서 4.3으로 반려됐어. App Store Connect 확인해줘.

Claude Code recognises the trigger, loads the skill, and follows the
capture → research → classify → fix → resubmit flow. You stay in the loop for
anything that needs a human: logging in to Apple, pressing the final submit
button, typing localized sample data.

## 한국어

App Store / Mac App Store 반려를 "원인 분류 → 수정 → 재제출" 계획으로 바꿔주는
Claude Code 스킬입니다. 반려의 상당수는 앱이 아니라 **제출물이 잘못 채워진 것**이
원인입니다 — 엉뚱한 앱 스크린샷, 다른 앱을 설명하는 심사 메모, macOS 빌드에 안 쓰는
엔타이틀먼트, 데모 계정 없는 로그인 월.

설치: `~/.claude/skills/appstore-release-recovery`에 클론하면 Claude Code가 자동
인식합니다. 자세한 방법은 [INSTALL.md](INSTALL.md).

사용: Claude Code 세션에서 "내 앱이 2.4.5로 반려됐어" 처럼 상황을 말하면 스킬이
로드되어 App Store Connect 확인 → 웹 조사 → 원인 분류 → 수정 → 재제출 순서로
진행합니다. Apple 로그인, 최종 제출 버튼, 한글 샘플 입력은 사람이 합니다.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 GeunHu Kim (vivid_wave).
