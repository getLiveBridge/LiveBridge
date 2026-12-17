#!/bin/sh
# scripts/build-directory.sh lays out the plugin Anthropic's plugin directory lists: text and one
# image only, named livebridge-setup at the release's version, with no dependency on the mod, and a
# README of at least 40 words outside code blocks that shows every command the skill runs. With
# `claude` on PATH, Claude Code validates it.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/livebridge-directory.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
out="$tmp/directory"
fail=0

problem() {
  echo "$1" >&2
  fail=1
}

sh "$root/scripts/build-directory.sh" 9.8.7 "$out"

files=$(cd "$out" && find . -type f | LC_ALL=C sort)
wanted='./.claude-plugin/icon.png
./.claude-plugin/plugin.json
./LICENSE
./README.md
./skills/livebridge-setup/SKILL.md'
[ "$files" = "$wanted" ] || problem "the directory plugin holds $(echo $files), not $(echo $wanted)"

manifest=$(node -p "const m = require('$out/.claude-plugin/plugin.json');
  [m.name, m.version, m.license, m.privacyPolicyUrl, m.dependencies].join(' ')")
[ "$manifest" = 'livebridge-setup 9.8.7 MIT https://github.com/getLiveBridge/LiveBridge/blob/main/docs/privacy.md ' ] ||
  problem "plugin.json says $manifest"

fenced() { awk '/^[ \t]*```/ { inside = !inside; next } inside { sub(/^[ \t]+/, ""); print }' "$1"; }
words=$(awk '/^[ \t]*```/ { inside = !inside; next } !inside' "$out/README.md" | wc -w)
[ "$words" -ge 40 ] || problem "the README has $words words outside code blocks, not 40"
disclosed=$(fenced "$out/README.md")
fenced "$out/skills/livebridge-setup/SKILL.md" | sort -u >"$tmp/run"
while IFS= read -r command; do
  printf '%s\n' "$disclosed" | grep -qxF -- "$command" || problem "the README does not show: $command"
done <"$tmp/run"

if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$out" >"$tmp/validate" 2>&1 || {
    cat "$tmp/validate" >&2
    problem "claude plugin validate refused the directory plugin"
  }
fi

exit "$fail"
