#!/bin/sh
# The weekly codex check (.github/workflows/codex-watch.yml).
#   codex-watch.sh tested         prints the codex version the README says LiveBridge is tested with
#   codex-watch.sh check <codex>  checks that codex against what LiveBridge needs of it, prints one
#                                 Markdown line per problem, and exits 1 if there is any
# The check launches the codex as the app does (app/Tests/BridgeCoreTests/CodexWatchTests.swift),
# signed out, and checks its app-server's experimental JSON schema for every method and key the
# app sends or reads (scripts/codex-surface.mjs). Logs go to stderr.
set -eu
cd "$(dirname "$0")/.."

case "${1:-}" in
tested)
  sed -n 's/.*(`codex`, tested with \([0-9][0-9.]*\)).*/\1/p' README.md
  ;;
check)
  codex=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
  work=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/codex-watch.XXXXXX")
  trap 'rm -rf "$work"' EXIT
  # An empty CODEX_HOME: no login, no config, nothing of the machine's own codex.
  mkdir "$work/home" "$work/schema"
  fail=0
  "$codex" --version >&2
  if ! (cd app && CODEX_WATCH_BINARY="$codex" CODEX_HOME="$work/home" \
    swift test --filter CodexWatchTests) >&2; then
    echo "- The app's launch of codex fails: \`swift test --filter CodexWatchTests\` (the run's log has its output)."
    fail=1
  fi
  if ! CODEX_HOME="$work/home" "$codex" app-server generate-json-schema --experimental \
    --out "$work/schema" >&2; then
    echo '- `codex app-server generate-json-schema --experimental` fails.'
    exit 1
  fi
  node scripts/codex-surface.mjs "$work/schema" || fail=1
  exit "$fail"
  ;;
*)
  echo "usage: $0 tested | check <codex>" >&2
  exit 2
  ;;
esac
