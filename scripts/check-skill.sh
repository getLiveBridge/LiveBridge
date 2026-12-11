#!/bin/sh
# Exits 0 when the install skill (skills/livebridge-setup/SKILL.md) agrees with README.md: its code
# blocks install exactly what the README's Quick start block runs plus the Homebrew commands its
# Requirements give, every version it names is the README's Claude Code floor, and every macOS it
# names is the README's minimum. The README wins; the skill says so. Arguments: README, then skill.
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

wanted=$(
  section "$readme" 'Quick start' | fenced | grep -v -e '^#' -e '^$' || true
  section "$readme" Requirements | grep -oE '`brew install[^`]*`' | tr -d '`' || true
)
wanted=$(printf '%s\n' "$wanted" | sort -u)
given=$(fenced <"$skill" |
  grep -E '^(brew install|claude plugin (marketplace add|install)|npm install|npx) ' | sort -u || true)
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
