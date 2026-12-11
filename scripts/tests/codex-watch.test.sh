#!/bin/sh
# The weekly codex check reads the README's tested-with version, knows every method the app calls,
# and fails a codex schema that drops a method, a key or a value the app relies on. The schemas are
# made here from what the checker expects, in the layout codex writes, so no codex is needed.
set -eu
cd "$(dirname "$0")/../.."

tmp=$(mktemp -d "${TMPDIR:-/tmp}/livebridge-codex-watch.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
fail=0

problem() {
  echo "$1" >&2
  fail=1
}

tested=$(sh scripts/codex-watch.sh tested)
printf '%s\n' "$tested" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' ||
  problem "codex-watch.sh tested printed '$tested', not one version from README.md"

expected=$(node scripts/codex-surface.mjs --expected)
for method in $(grep -rhoE '"[a-z][a-zA-Z]*(/[a-z][a-zA-Z]*)+"' app/Sources/BridgeCore | tr -d '"' | sort -u); do
  printf '%s' "$expected" | grep -qF "\"$method\":" ||
    problem "codex-surface.mjs does not check $method, which app/Sources/BridgeCore uses"
done

# A schema with exactly what the checker expects, then `$1`, a change to it, applied.
schema() {
  rm -rf "$tmp/schema"
  mkdir "$tmp/schema"
  printf '%s' "$expected" | node -e '
    const fs = require("fs")
    const [dir, change] = process.argv.slice(1)
    const want = JSON.parse(fs.readFileSync(0, "utf8"))
    // An object schema with every dotted key, and an enum of the values asked for.
    function object(keys) {
      const root = { type: "object", properties: {} }
      for (const key of keys) {
        const [path, value] = key.split("=")
        let node = root
        for (const part of path.split(".")) {
          node.properties ??= {}
          node = node.properties[part] ??= { type: "string" }
        }
        if (value !== undefined) (node.enum ??= []).push(value)
      }
      return root
    }
    function messages(map) {
      const definitions = {}
      const oneOf = Object.entries(map).map(([method, keys], i) => {
        definitions[`Params${i}`] = object(keys)
        return { properties: { method: { enum: [method] }, params: { $ref: `#/definitions/Params${i}` } } }
      })
      return { oneOf, definitions }
    }
    const files = {
      "ClientRequest.json": messages(want.requests),
      "ServerNotification.json": messages(want.notifications),
      "codex_app_server_protocol.v2.schemas.json": {
        definitions: Object.fromEntries(Object.entries(want.types).map(([t, keys]) => [t, object(keys)])),
      },
    }
    new Function("files", change)(files)
    for (const [name, doc] of Object.entries(files)) fs.writeFileSync(`${dir}/${name}`, JSON.stringify(doc))
  ' "$tmp/schema" "$1"
}

# Name, a change to the schema, and the line the checker must print ('' for none and exit 0).
expect() {
  schema "$2"
  if got=$(node scripts/codex-surface.mjs "$tmp/schema"); then status=0; else status=1; fi
  if [ -z "$3" ]; then
    [ "$status" = 0 ] && [ -z "$got" ] || problem "$1: wanted a pass, got exit $status: $got"
  else
    [ "$status" = 1 ] && printf '%s\n' "$got" | grep -qxF -- "$3" ||
      problem "$1: wanted '$3', got exit $status: $got"
  fi
}

expect 'everything the app uses' '' ''
expect 'a realtime start key gone' \
  'const d = files["ClientRequest.json"]; for (const p of Object.values(d.definitions)) delete p.properties.prompt' \
  '- thread/realtime/start: no `prompt`'
expect 'a request gone' \
  'const d = files["ClientRequest.json"]; d.oneOf = d.oneOf.filter(m => m.properties.method.enum[0] !== "turn/interrupt")' \
  '- turn/interrupt: not in ClientRequest.json'
expect 'a notification gone' \
  'const d = files["ServerNotification.json"]; d.oneOf = d.oneOf.filter(m => m.properties.method.enum[0] !== "thread/realtime/sdp")' \
  '- thread/realtime/sdp: not in ServerNotification.json'
expect 'a nested key gone' \
  'delete files["codex_app_server_protocol.v2.schemas.json"].definitions.GetAccountRateLimitsResponse.properties.rateLimits.properties.primary' \
  '- GetAccountRateLimitsResponse: no `rateLimits.primary.usedPercent`'
expect 'a value no longer allowed' \
  'files["codex_app_server_protocol.v2.schemas.json"].definitions.McpServerStatus.properties.runtimeStatus.enum = ["connected"]' \
  '- McpServerStatus: `runtimeStatus` does not allow `disabled`'
expect 'a value gone behind a reference and a union' \
  'const t = files["codex_app_server_protocol.v2.schemas.json"].definitions; t.Status = { enum: ["connected"] }; t.McpServerStatus.properties.runtimeStatus = { anyOf: [{ $ref: "#/definitions/Status" }, { type: "null" }] }' \
  '- McpServerStatus: `runtimeStatus` does not allow `disabled`'
expect 'a reply type gone' \
  'delete files["codex_app_server_protocol.v2.schemas.json"].definitions.ThreadStartResponse' \
  '- ThreadStartResponse: no such type'

exit "$fail"
