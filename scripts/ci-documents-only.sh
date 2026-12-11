#!/bin/sh
# Exits 0 when the change from commit $1 to commit $2 touches only documents, so CI's long check has
# nothing to fail on; exits 1 otherwise, and on any error. Only the listed places count: Markdown
# elsewhere in the tree can be read by a test or shipped with the mod. An empty change, a file moved
# out of the code, another README at the root and a change to a version the check reads from a
# document all run the check: the Claude Code floor in a README, a translated one included, or the
# site (scripts/tests/claude-code-floor.test.sh), and the codex the README says LiveBridge is
# tested with (scripts/tests/codex-watch.test.sh). So does a README.md the install skill no longer
# agrees with: this runs that check itself (scripts/check-skill.sh) on the README and the skill as
# they are at $2.
set -eu

files=$(git diff --no-renames --name-only "$1" "$2")

if ! printf '%s\n' "$files" | while IFS= read -r file; do
  case "$file" in
    docs/* | site/* | .github/ISSUE_TEMPLATE/* | .github/pull_request_template.md) ;;
    */* | README?*.md) exit 1 ;;
    *.md | LICENSE) ;;
    *) exit 1 ;;
  esac
done; then
  exit 1
fi

versions=$(git diff --text "$1" "$2" -- README.md 'docs/i18n/README.*.md' site/index.html)
if printf '%s\n' "$versions" | grep -Eq '^[-+].*(Claude Code|tested with) [0-9]+\.[0-9]+\.[0-9]+'; then
  exit 1
fi

if printf '%s\n' "$files" | grep -qx README.md; then
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/livebridge-documents.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  git show "$2:README.md" >"$tmp/README.md" 2>/dev/null &&
    git show "$2:skills/livebridge-setup/SKILL.md" >"$tmp/SKILL.md" 2>/dev/null &&
    sh "$(dirname "$0")/check-skill.sh" "$tmp/README.md" "$tmp/SKILL.md" >/dev/null 2>&1 ||
    exit 1
fi
