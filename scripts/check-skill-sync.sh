#!/usr/bin/env sh
# The plugin loads skills/appstore-release-recovery/SKILL.md.
# The root SKILL.md stays for people who cloned the repo straight into
# ~/.claude/skills/. Both copies must match.
set -eu
cd "$(dirname "$0")/.."
if cmp -s SKILL.md skills/appstore-release-recovery/SKILL.md; then
  echo "SKILL.md copies match"
else
  echo "SKILL.md and skills/appstore-release-recovery/SKILL.md differ." >&2
  echo "Edit skills/appstore-release-recovery/SKILL.md, then run:" >&2
  echo "  cp skills/appstore-release-recovery/SKILL.md SKILL.md" >&2
  exit 1
fi
