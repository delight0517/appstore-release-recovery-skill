---
name: appstore-release-recovery
description: >-
  Diagnose an App Store / Mac App Store rejection and drive it back to
  resubmission. Use when an app was rejected or failed review, when you need to
  check what App Store Connect is actually showing for a submission, or when you
  want a pre-submission sanity check that the metadata, screenshots and build are
  correct. Follows a fixed order: capture the exact rejection reason -> research
  the guideline on the web -> classify the cause -> fix -> resubmit. Includes
  real-world traps for Guideline 4.3 (Spam), 2.3.8 (Accurate Metadata), 2.4.5
  (macOS Hardware Compatibility / excess entitlements) and 2.1 / 5.1.1 (demo
  account). Triggers (KO/EN): "앱이 반려됐어" / "my app got rejected",
  "심사 통과 못했대" / "it failed review", "재출시 도와줘" / "help me resubmit",
  "App Store Connect 확인해줘" / "check App Store Connect".
---

# App Store Rejection Recovery & Resubmission

Many App Store rejections are **not caused by the app itself** — they are caused
by the *submission* being filled in wrong (wrong screenshots, wrong review notes,
excess entitlements, missing demo account). Do not start by reading app code.
Follow the order below.

## Default working method

**Once you have the rejection reason, research it on the web before you change
anything.** Then fix according to what you found, then resubmit.

1. **Capture the reason** — the full message from App Store Connect (see section 1).
2. **Web search** — find out what that guideline actually requires and how other
   developers passed the same rejection. Get at least:
   - the exact text of the clause from Apple's official App Review Guidelines
     (`developer.apple.com/app-store/review/guidelines/#<number>`)
   - real cases rejected under the same guideline number and how they were
     resolved (Apple Developer Forums, Stack Overflow — e.g. search
     `"Guideline 4.3(a)" rejection appeal how to fix`)
   Do not fix by guessing. Clauses like 4.3 (Spam) and 2.4.5 (accessibility /
   hardware) rarely tell you *what* to change from the message alone — research
   is mandatory there.
3. **Summarise for the user once** — what the problem is and what you will change.
4. **Fix -> resubmit.**

Use whatever web search / fetch tools your setup has; if those are blocked, do
the search in a browser.

## 0. Before you start — avoid wasting effort

- **Navigate by URL, do not click around.** App Store Connect is a single-page
  app; synthetic clicks often do not register. Pull the link list once and jump
  by URL:
  ```js
  // list every app-related link on the page
  [...document.querySelectorAll('a')]
    .map(a => a.textContent.trim() + ' :: ' + a.getAttribute('href'))
    .filter(s => s.includes('/apps/'))
  ```
- Page URL patterns (`{id}` is the numeric app id):
  - rejection message list: `/apps/{id}/distribution/reviewsubmissions`
  - rejection detail (full reason): follow the `reviewsubmissions/details` href
    from the list page
  - version / screenshots / description:
    `/apps/{id}/distribution/{ios|macos}/version/inflight`
- Read page content as text, not screenshots. **Screenshots are a last resort** —
  they are far more expensive in tokens.
- The user must log in themselves (never enter credentials). If your browser
  automation is not connected, ask the user to connect it and wait.

### Concrete waste to avoid (learned from a real session)

1. **Check state with one line of JS, not a screenshot.** A screenshot costs many
   times more than a state-check script. Handy ones:
   ```js
   // screenshot count + filenames (instantly tells you if they belong to the wrong app)
   ({ count: (document.body.innerText.match(/\d+ of \d+ screenshots?/i) || [''])[0],
      imgs: [...document.querySelectorAll('img')]
        .filter(i => i.src.includes('mzstatic'))
        .map(i => i.src.split('/').slice(-2)[0]) })

   // review notes / demo-account flag / save button enabled?
   ({ notes: ([...document.querySelectorAll('textarea')]
                .find(e => e.name === 'notes') || {}).value?.slice(0, 80),
      demo: [...document.querySelectorAll('input')]
                .find(e => e.name === 'demoAccountRequired')?.checked,
      save: ([...document.querySelectorAll('button')]
                .find(b => b.textContent.trim() === 'Save') || {}).disabled })
   ```
2. **If an ASC page hangs half-loaded (tiny `innerText` length), do not
   refresh-and-wait — open a new tab and load it there.** In practice the same
   URL that failed five times in a row loaded first try in a fresh tab.
3. **Fill form fields with the native setter in one shot** (works with React):
   ```js
   const setter = Object.getOwnPropertyDescriptor(
     window.HTMLTextAreaElement.prototype, 'value').set;
   setter.call(ta, text);
   ta.dispatchEvent(new Event('input', { bubbles: true }));
   ```
4. **Do not blindly click a "Delete" button a selector returned.** A search for
   the screenshot-delete button once returned the *build*-delete button. Confirm
   the target before clicking anything in the delete family.
5. **Screenshot replacement order:** uploading does not always replace the
   existing set (sometimes it appends, leaving you with too many). Reliable
   order: **upload -> verify count -> delete only the leftover old ones
   individually.** Individual delete is the button inside the thumbnail
   container:
   ```js
   img.closest('li,div[class*=item],figure').querySelector('button').click()
   ```
6. **Do not hunt simulator UI by pixel coordinates.** To reset app state use
   `simctl terminate` + `launch` instead of poking around the UI.
7. **Do not repeatedly try to work around non-ASCII text input.** Simulator text
   input tools take ASCII only, and clipboard paste through `simctl pbcopy`
   corrupts the encoding. If you truly need localized sample data, ask the user
   to type it or seed it in the app; do not burn time on workarounds.
8. **The resubmission order is fixed** — do not wander:
   on the version page, `Submit for Review` (or `Update Submission`) ->
   (confirm dialog if shown) -> on the submission detail page, `Reply to App
   Review` to post the appeal note -> `Resubmit to App Review`.
   If the resubmit button is disabled, you have not pressed `Update Submission`
   on the version page yet.
9. **Run long builds in the background** and do other work meanwhile. A release
   IPA build takes several minutes.

## 1. Capture the rejection reason (no guessing)

Three apps rejected at once can have three different reasons. **Open each app's
detail page and read the full message.** Character of each reason:

| Guideline | Nature | Response |
|---|---|---|
| 4.3(a) Design: Spam | **Dangerous** — repeated resubmission risks account termination | Fix the real cause, then a written appeal is required |
| 2.3.8 Accurate Metadata | Name / icon mismatch | Fix in Xcode or in ASC |
| 2.4.5 Hardware Compatibility (macOS) | Excess entitlements (automated analysis) or misuse of accessibility APIs | Remove unused entitlements -> new build (section 2-b) |
| 2.1 / 5.1.1(v) | Login wall, no demo account | Provide a review demo account |

## 2-b. Guideline 2.4.5 (macOS) — excess entitlements

**Typical automated rejection message:** "automated analysis ... includes the
`com.apple.security.network.server` entitlement but does not appear to have
matching functionality." Other entitlements get flagged the same way:
`network.server`, `device.audio-input`, `device.camera`,
`personal-information.*`, `files.downloads` — if the app does not actually use
that capability, it gets flagged.

Real case: an Electron menu-bar app, macOS build, rejected under 2.4.5.
- Both `entitlements.mas.plist` and `entitlements.mas.inherit.plist` contained
  `com.apple.security.network.server`.
- The app only does cloud sync — **outbound connections only**. Nothing listens
  for incoming connections.
- A standalone script in the repo *did* contain
  `http.createServer(...).listen(8787, '0.0.0.0')` for LAN Wi-Fi sync, but it
  runs only via its own npm script and the packaged Electron app never spawns it
  (nothing in `main` requires it). It gets bundled by electron-builder `files`
  globs but it is dead code.
- **Verdict:** Apple's automated analysis was correct. Only `network.client` is
  needed.
- **Fix:** remove the
  `<key>com.apple.security.network.server</key><true/>` pair from both plists.
  Entitlements are baked into the signed app, so this **requires a new build and
  upload** (unlike a metadata rejection, you cannot resubmit the same build). An
  appeal note is not required, but adding one line on resubmission — "removed
  unused `network.server` entitlement; app only makes outbound connections" —
  speeds up review.

**Diagnostic procedure** (confirm the entitlement is really unused *before*
removing it):
```bash
# 1) Identify which entitlement was flagged, from the rejection message.
# 2) Verify whether that capability actually exists in the app code:
grep -rn "\.listen(\|createServer\|WebSocketServer\|dgram\|Bonjour\|mDNS" \
  main/ src/ --include=*.js | grep -v node_modules
#    - Even if `listen` shows up: is that file actually executed by the
#      packaged app? Trace whether the main process requires/spawns it.
#      If it is a standalone script, it is dead code.
# 3) If unused, remove it from the plist. If ambiguous (a real incoming server
#    exists), do NOT remove it — document the purpose in App Review Information
#    and reply to the reviewer instead.
```

macOS entitlement file locations vary by build system:
- **Electron (electron-builder):** `build/entitlements.mas.plist`,
  `build/entitlements.mas.inherit.plist` (check `build.mac.entitlements` /
  `build.mas.entitlements` in `package.json` for the real paths)
- **Xcode native:** `*/*.entitlements`
  (`grep -rl com.apple.security --include=*.entitlements`)
- **Flutter macOS:** `macos/Runner/*.entitlements` (both Release and
  DebugProfile)

## 2-c. Guideline 2.1(a) (macOS) — sandboxed Electron app crashes on launch

**Typical rejection message:** "We were unable to review the app as it
crashed on launch on Mac running macOS <version>." with an attached crash log
containing:
```
FATAL:mach_port_rendezvous.cc(276) bootstrap_check_in
  <bundle-id>.MachPortRendezvousServer.<pid>: Permission denied (1100)
```

Real case: an Electron app, macOS build, crashed immediately under the Mac
App Store sandbox but ran fine with `npm start` (unsandboxed) — so the crash
was invisible in local dev and only reproduced in the actual MAS-signed build.

- **Root cause:** inside the App Sandbox, Electron/Chromium needs to register
  a `<bundle-id>.MachPortRendezvousServer` Mach service for internal IPC
  (renderer/GPU process handshake). Registering that service requires the app
  to belong to an `com.apple.security.application-groups` namespace — without
  it, `bootstrap_check_in` is denied and the app dies before any window opens.
- **How it got broken:** a prior fix for a 2.4.5 "excess entitlements"
  rejection (see 2-b above) stripped entitlements down aggressively and
  deleted `application-groups` along with the genuinely unused ones. Nothing
  in the app actually reads/writes an app group *file* — the entitlement's
  only purpose here is enabling the Mach service namespace, which is easy to
  miss when auditing "what does this app group do."
- **The value matters and is non-obvious:** the sandbox derives the allowed
  Mach-service prefix from the app-group ID *with the team prefix stripped*.
  So the entitlement array must contain the **team-prefixed form**:
  `<TEAMID>.<bundle-id>` (e.g. `ABCDE12345.com.example.myapp`) — stripping
  `ABCDE12345.` leaves `com.example.myapp`, which matches the
  `<bundle-id>.MachPortRendezvousServer.*` service name. The Apple Developer
  Portal UI *forces* new App Group IDs to start with `group.` (e.g.
  `group.com.example.myapp`) — if you enter that form into the entitlements
  plist, the crash is **not fixed**, because `group.com.example.myapp` doesn't
  match the bundle-id prefix the sandbox expects. Registering the App Group
  as `group.<bundle-id>` in the portal still works, though: once the
  associated provisioning profile is generated, its entitlements include a
  `<TEAMID>.*` wildcard alongside the literal `group.` ID, and that wildcard
  is what authorizes the team-prefixed value you actually put in the plist.
- **Fix:** add to both `entitlements.mas.plist` and
  `entitlements.mas.inherit.plist` (the inherit/helper-process file needs it
  too, or renderer/GPU child processes fail the same handshake):
  ```xml
  <key>com.apple.security.application-groups</key>
  <array>
    <string>TEAMID.com.example.bundleid</string>
  </array>
  ```
  Then in the Developer Portal: enable App Groups capability on the App ID,
  register the group as `group.com.example.bundleid`, and re-generate the
  provisioning profile so it picks up the `TEAMID.*` wildcard. This is a
  restricted entitlement, so a plain re-sign is not enough — profile
  regeneration is required.
- **Local verification is impossible for this one:** a build signed with a
  *distribution* (MAS) provisioning profile that uses a restricted
  entitlement like `application-groups` will refuse to launch on your own Mac
  at all (`amfid: No matching profile found`, silent `exit 137`) — AMFI
  enforces profile matching for restricted entitlements outside of Xcode's
  managed run. Static checks are the only thing you can do before uploading:
  ```bash
  codesign -d --entitlements :- "YourApp.app" | grep -A3 application-groups
  # confirm the array contains the team-prefixed value, not the group.* value
  ```
  Real functional verification only happens after upload, via TestFlight (or
  App Review itself).
- Don't conflate this with 2-b: that entitlement-trimming pass is exactly what
  causes this crash if it goes one entitlement too far. When responding to a
  2.4.5 rejection, only remove entitlements you've confirmed via `grep` are
  functionally unused — don't remove `application-groups` on an Electron app
  without checking whether Chromium's sandboxed IPC needs it.

## 2. If 4.3 Spam shows up — suspect the submission first

In one real session two unrelated apps (a journaling app and a sleep-alarm app)
were both rejected under 4.3(a) at the same time. The real cause:

- The journaling app's product page had **the sleep-alarm app's screenshots**
  uploaded (filenames looked right, but the image content was the other app's
  screens, complete with its dev version badge).
- The review notes described **yet another app** ("Focus timer app for
  productivity").
- So on one page the name, the screenshots and the review notes each pointed at a
  different app.

**How to check — do not trust filenames, open the images:**
```js
// actual screenshot files live on ASC
[...document.querySelectorAll('img')].map(i => i.src).filter(s => s.includes('mzstatic'))
// review notes / description
[...document.querySelectorAll('textarea,input[type=text]')]
  .map(e => ({ n: e.name || e.id, v: (e.value || '').slice(0, 300) }))
  .filter(o => o.v)
```
Always cross-check the `notes` field against *that* app's description.

## 3. Re-taking screenshots

1. **Create a dedicated 6.5-inch (1242x2688) simulator** — the newest devices
   have different dimensions:
   ```bash
   RUNTIME=$(xcrun simctl list runtimes \
     | grep -o "com.apple.CoreSimulator.SimRuntime.iOS-[0-9-]*" | tail -1)
   UDID=$(xcrun simctl create "Shot-6.5" \
     com.apple.CoreSimulator.SimDeviceType.iPhone-11-Pro-Max "$RUNTIME")
   xcrun simctl boot "$UDID"
   ```
2. **Turn off any development version badge.** If your app shows a build/version
   badge in a screen corner, it will end up in the store screenshots. Gate it
   behind a screenshot flag (e.g. `--dart-define=SCREENSHOT_MODE=true` for
   Flutter, an env var like `SCREENSHOT_MODE=1` for a native app) and make
   release builds hide it automatically.
3. Save with `xcrun simctl io "$UDID" screenshot out.png` — native resolution.
4. **You cannot type non-ASCII text directly into the simulator.** If localized
   sample data is required, ask the user to type it or seed it in the app. **Do
   not drag this out** — repeating failed workarounds is the single biggest time
   sink here.

## 4. If the build fails, suspect source damage first

If a batch of source files has been overwritten (e.g. by an over-eager redaction
pass) the project will not compile. Check with something like
`grep -rl "\[REDACTED\]" lib/` (or `src/`). Recover carefully — **do not blanket
`git checkout`** if there is uncommitted work mixed in; back up first, restore
file by file.

## 4-b. When a new build is needed — build to upload

A metadata-only rejection can be **resubmitted with the same build**. Upload a
new build only when you changed app behaviour.

```bash
# 1) Bump the version (must be higher than the build number already on ASC).
#    Flutter: `version:` in pubspec.yaml, plus any on-screen badge constant.
# 2) Build.
cd <project-root> && flutter build ipa --release \
  --export-options-plist=ExportOptions.plist
# 3) Upload with your App Store Connect API key.
xcrun altool --upload-app --type ios -f build/ios/ipa/*.ipa \
  --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER"
```

- The API key file is a `.p8` you download from App Store Connect; keep it
  outside the repo. `ASC_KEY_ID` / `ASC_ISSUER` come from that key's page.
- Processing takes 5-30 minutes. Confirm "done" on the TestFlight page.
- **If "missing export compliance documentation" appears after processing, you
  must answer it before the submission goes through.** If you only use standard
  encryption (AES-GCM etc.), pick "standard encryption algorithms instead of, or
  in addition to, Apple's encryption", then answer the France distribution
  question. Check the actual code before answering
  (`grep -rn "AES\|Encrypter\|CryptoKit"`).
- On the version page: delete the old build -> `Add Build` -> pick the new one ->
  `Save`.
- If your team has a preferred GUI build tool, use the terminal path above only
  when explicitly asked, and say that you used it.
- Report upload / submission events to the user through whatever notification
  channel your setup uses.

## electron-builder MAS signing traps

Three specific traps when signing a Mac App Store build with electron-builder:

1. **Provisioning profile extension.** The Mac App Store provisioning profile
   must be a `.provisionprofile` file (not `.mobileprovision`). electron-builder
   looks for `build/*.provisionprofile`; a mis-named or wrong-directory profile
   is silently ignored and the build ends up unsigned for MAS.
2. **Identity double-matching.** If your keychain holds both a
   "3rd Party Mac Developer Application" and an "Apple Distribution" certificate
   for the same team, electron-builder's identity auto-match can pick the wrong
   one. Pin it explicitly via `mac.identity` (or the `CSC_NAME` env var) to the
   exact certificate common name.
3. **Installer certificate.** MAS upload needs the app signed with
   "3rd Party Mac Developer Application" **and** the `.pkg` signed with
   "3rd Party Mac Developer Installer". Missing the installer certificate
   produces an app that builds fine but is rejected at upload with an opaque
   error.

## 5. Common pre-resubmission checks

- **EU trader status** — if not filled in, submission itself is blocked
  (requires account-holder permission).
- Age-rating social-media question answered.
- If the app has a login, prepare a **review demo account**.
- If it was 4.3, write the "what was wrong and how it was fixed" reply in App
  Store Connect.

## 6. Never do

- Press "Resubmit" without fixing the cause (4.3 puts the account at risk).
- Press the final submit button without user confirmation.
- Enter Apple account credentials.

---

## 한국어 요약

App Store / Mac App Store 반려는 앱 자체보다 **제출물이 잘못 채워진 것**이 원인인
경우가 많다. 순서를 지킬 것:

1. **사유 확보** — App Store Connect 반려 상세 페이지에서 메시지 전문을 읽는다.
   여러 앱이 동시에 반려돼도 사유는 서로 다를 수 있다.
2. **웹 조사** — 추측으로 고치지 말고, 해당 가이드라인 원문과 같은 번호로 반려된
   다른 개발자 사례를 먼저 찾는다.
3. **사용자에게 1회 요약** — 무엇이 문제고 무엇을 고칠지.
4. **수정 -> 재제출.**

핵심 포인트:

- App Store Connect는 SPA다. 클릭으로 돌아다니지 말고 URL로 직접 이동하고, 상태
  확인은 스크린샷 대신 한 줄 JS로 한다(스크린샷은 토큰이 훨씬 비싸다).
- **4.3 스팸**: 먼저 제출물을 의심한다 — 스크린샷/심사 메모가 엉뚱한 앱을 가리키는
  경우가 있었다. 파일명을 믿지 말고 이미지를 직접 연다. 원인 미해결 재제출은 계정
  정지 위험.
- **2.4.5 (macOS) 엔타이틀먼트 과다**: 반려된 엔타이틀먼트가 코드에서 실제로
  쓰이는지 `grep`으로 검증한 뒤 안 쓰이면 plist에서 제거 -> **새 빌드 필수**.
  독립 스크립트에만 `listen`이 있으면 죽은 코드다.
- **재제출 순서**: 버전 페이지 `심사 업데이트` -> (다이얼로그) -> 제출 상세에서
  `앱 심사에 회신`으로 소명문 -> `앱 심사에 다시 제출`.
- 빌드가 안 되면 소스 손상(`[REDACTED]` 치환 등)부터 의심. 통째로 `git checkout`
  금지 — 백업 후 파일 단위 복구.
- 최종 제출 버튼은 사람이 누른다. Apple 계정 로그인 정보는 절대 입력하지 않는다.
