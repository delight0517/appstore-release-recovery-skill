# Installing the `appstore-release-recovery` skill

Claude Code loads skills from two locations:

- **User-level** — `~/.claude/skills/<skill-name>/` — available in every project.
- **Project-level** — `<project>/.claude/skills/<skill-name>/` — available only
  in that project (and shareable with your team via the repo).

A skill is a directory containing a `SKILL.md` file with YAML frontmatter
(`name` and `description`). Claude Code discovers it automatically — there is no
registration step.

## Option 0 — plugin (recommended)

This repository is also a plugin marketplace for Claude Code and Codex.

Claude Code (v2.1.275 or later), inside a session:

```
/plugin install appstore-release-recovery --marketplace delight0517/appstore-release-recovery-skill
```

Codex:

```bash
git clone https://github.com/delight0517/appstore-release-recovery-skill
codex plugin marketplace add ./appstore-release-recovery-skill
```

The plugin loads `skills/appstore-release-recovery/SKILL.md`. The root
`SKILL.md` is the same file, kept so that the clone-based options below keep
working. `scripts/check-skill-sync.sh` checks that the two match.

## Option A — user-level

```bash
git clone https://github.com/delight0517/appstore-release-recovery-skill \
  ~/.claude/skills/appstore-release-recovery
```

Update later with:

```bash
git -C ~/.claude/skills/appstore-release-recovery pull
```

## Option B — project-level

```bash
cd <your-project>
git clone https://github.com/delight0517/appstore-release-recovery-skill \
  .claude/skills/appstore-release-recovery
```

If you do not want the skill's own `.git` directory inside your project, either
delete it (`rm -rf .claude/skills/appstore-release-recovery/.git`) or use a
submodule (Option C).

## Option C — git submodule (keeps it updatable, version-pinned)

```bash
cd <your-project>
git submodule add https://github.com/delight0517/appstore-release-recovery-skill \
  .claude/skills/appstore-release-recovery
git commit -m "Add appstore-release-recovery skill as submodule"
```

Teammates then run `git submodule update --init` after cloning. Update the pinned
version with:

```bash
git submodule update --remote .claude/skills/appstore-release-recovery
git commit -am "Bump appstore-release-recovery skill"
```

## Verify Claude Code picked it up

1. Start a Claude Code session in a project.
2. Ask: `what skills are available?` — the skill should be listed by name with
   its description.
3. Or trigger it directly:

   > My app got rejected under Guideline 2.4.5 on macOS.

   Claude Code should announce that it is using the `appstore-release-recovery`
   skill and start with capturing the rejection reason.

If it is not detected, check that the path is exactly
`.../.claude/skills/appstore-release-recovery/SKILL.md` and that the frontmatter
block at the top of `SKILL.md` is intact (starts and ends with `---`).

## What you still need yourself

The skill guides the process but a human does the sensitive steps:

- Logging in to Apple / App Store Connect (never hand credentials to automation).
- Pressing the final "Resubmit to App Review" button.
- Typing localized (non-ASCII) sample data into simulators.
- Supplying your own App Store Connect API key (`.p8`), Team ID and signing
  certificates — keep these outside the repo.

## 한국어

- 플러그인 설치(권장): Claude Code 세션에서
  `/plugin install appstore-release-recovery --marketplace delight0517/appstore-release-recovery-skill`,
  Codex에서는 저장소를 클론한 뒤 `codex plugin marketplace add ./appstore-release-recovery-skill`.

Claude Code 스킬은 `~/.claude/skills/<이름>/`(모든 프로젝트) 또는
`<프로젝트>/.claude/skills/<이름>/`(해당 프로젝트)에 `SKILL.md`가 있는 디렉토리를
두면 **자동 인식**됩니다. 별도 등록 과정은 없습니다.

- 사용자 레벨 설치: `~/.claude/skills/appstore-release-recovery`에 클론.
- 프로젝트 레벨: 프로젝트의 `.claude/skills/`에 클론하거나 git submodule로 추가.
- 확인: 세션에서 "사용 가능한 스킬 알려줘" 또는 "내 앱이 2.4.5로 반려됐어"라고
  하면 스킬이 로드됩니다.
- 사람이 해야 하는 것: Apple 로그인, 최종 재제출 버튼, 한글 샘플 입력, 본인의
  App Store Connect API 키/팀 ID/서명 인증서 준비(저장소 밖에 보관).
