#!/bin/sh
# The install skill runs exactly the install commands the README's Quick start and Requirements
# give, and names no minimum but the README's. The tree's own skill passes; a scratch copy of the
# README and the skill, changed one way at a time, must fail.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
checker="$root/scripts/check-skill.sh"
skill="$root/skills/livebridge-setup/SKILL.md"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/livebridge-skill.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
fail=0

problem() {
  echo "$1" >&2
  fail=1
}

sh "$checker" "$root/README.md" "$skill" || problem "the tree's skill disagrees with README.md"

# Name, the file to change (readme or skill), then a sed script applied to a fresh copy of it.
expect_failure() {
  cp "$root/README.md" "$tmp/readme"
  cp "$skill" "$tmp/skill"
  sed -i.bak "$3" "$tmp/$2" && rm "$tmp/$2.bak"
  cmp -s "$tmp/$2" "$root/$([ "$2" = readme ] && echo README.md || echo skills/livebridge-setup/SKILL.md)" &&
    problem "$1: the sed script changed nothing"
  if sh "$checker" "$tmp/readme" "$tmp/skill" >/dev/null 2>&1; then
    problem "$1: the check passed"
  fi
}

expect_failure 'the skill drops a Quick start command' skill '/^ *claude plugin install livebridge@livebridge$/d'
expect_failure 'the skill adds an install command' skill 's|^\( *\)brew install --cask codex$|&\
\1brew install --cask example|'
expect_failure 'the README moves the app to another tap' readme 's|getlivebridge/tap/livebridge|example/tap/livebridge|'
expect_failure 'the README installs codex another way' readme 's|(`brew install --cask codex`)|(`brew install codex`)|'
expect_failure 'the README raises the Claude Code floor' readme 's|^- Claude Code [0-9.]* or later|- Claude Code 9.9.9 or later|'
expect_failure 'the README raises the macOS minimum' readme 's|^- macOS [0-9]* or later|- macOS 99 or later|'
expect_failure 'the skill names another version' skill 's|^description: |description: Tested with codex 0.172.0. |'
expect_failure 'the skill names another macOS' skill 's|^description: |description: Runs on macOS 13. |'

exit "$fail"
