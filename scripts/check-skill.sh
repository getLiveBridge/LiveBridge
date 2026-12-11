#!/bin/sh
# Exits 0 when the install skill (skills/livebridge-setup/SKILL.md) agrees with README.md: the
# install commands in its code blocks (lines that start with `brew install`, `claude plugin
# marketplace add`, `claude plugin install`, `npm install` or `npx`) are the same as those in the
# README's Quick start code block plus the Homebrew ones in backquotes under its Requirements,
# every version it names is the README's Claude Code floor, and every macOS it names is the
# README's minimum. Other commands are not compared. The README wins; the skill says so.
# Arguments: README, then skill. scripts/ci-documents-only.sh runs it too.
set -eu
readme=${1:-README.md}
skill=${2:-skills/livebridge-setup/SKILL.md}
fail=0

problem() {
  echo "check-skill.sh: $1" >&2
  fail=1
}

# The lines under one `## ` heading.
section() { awk -v heading="## $2" '$0 == heading { on = 1; next } /^## / { on = 0 } on' "$1"; }
# The lines inside fenced code blocks, indentation removed.
fenced() { awk '/^[ \t]*```/ { inside = !inside; next } inside { sub(/^[ \t]+/, ""); print }'; }

# Install commands, one per line, sorted.
installs() {
  grep -E '^(brew install|claude plugin (marketplace add|install)|npm install|npx) ' | sort -u || true
}

wanted=$(
  section "$readme" 'Quick start' | fenced
  section "$readme" Requirements | grep -oE '`brew install[^`]*`' | tr -d '`' || true
)
wanted=$(printf '%s\n' "$wanted" | installs)
given=$(fenced <"$skill" | installs)
if [ "$given" != "$wanted" ]; then
  problem "the skill's install commands differ from the README's.
README.md:
$wanted
The skill:
$given"
fi

requirements=$(section "$readme" Requirements)
floor=$(printf '%s\n' "$requirements" | sed -n 's/^- Claude Code \([0-9.]*\) or later.*/\1/p')
macos=$(printf '%s\n' "$requirements" | sed -n 's/^- macOS \([0-9]*\) or later.*/\1/p')
[ -n "$floor" ] && [ -n "$macos" ] || problem "README.md's Requirements name no Claude Code or macOS minimum"

versions=$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' "$skill" | sort -u)
[ "$versions" = "$floor" ] ||
  problem "the skill names version(s) $(echo $versions), but the README's only minimum is Claude Code $floor"
systems=$(grep -oE 'macOS [0-9]+' "$skill" | sort -u)
[ "$systems" = "macOS $macos" ] ||
  problem "the skill names $(echo $systems), but the README's minimum is macOS $macos"

exit "$fail"
