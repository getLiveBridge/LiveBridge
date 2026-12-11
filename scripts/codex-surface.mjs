// What LiveBridge sends to and reads from `codex app-server`, checked against the JSON schema a
// codex generates (`codex app-server generate-json-schema --experimental --out <dir>`). Prints one
// line per name or key the schema lacks and exits 1 if any; `--expected` prints what it checks.
// A key is a dotted path through the params or the type; `key=value` also needs `value` among
// the values the schema allows there, where it lists them (an enum or a const). scripts/codex-watch.sh runs it on each new codex release.
// usage: node scripts/codex-surface.mjs <schema-dir> | --expected
import { readFileSync } from 'node:fs'
import { join } from 'node:path'

/** Each request the app sends, with the params it sets (app/Sources/BridgeCore/Codex, Limits). */
const requests = {
  initialize: ['clientInfo.name', 'clientInfo.title', 'clientInfo.version', 'capabilities.experimentalApi', 'capabilities.requestAttestation'],
  'account/read': [],
  'config/read': ['cwd'],
  'thread/start': ['cwd', 'sandbox=read-only', 'approvalPolicy=never', 'ephemeral', 'config', 'developerInstructions'],
  'mcpServerStatus/list': ['threadId', 'detail=toolsAndAuthOnly', 'cursor'],
  'thread/realtime/start': [
    'threadId', 'version=v3', 'outputModality=audio', 'transport.type=webrtc', 'transport.sdp', 'includeStartupContext',
    'clientManagedHandoffs', 'delegationAckFiller', 'prompt', 'initialItems',
  ],
  'thread/realtime/stop': ['threadId'],
  'thread/realtime/appendText': ['threadId', 'text', 'role=user'],
  'thread/realtime/appendSpeech': ['threadId', 'text'],
  'turn/interrupt': ['threadId', 'turnId'],
  'account/rateLimits/read': ['excludeResetCreditDetails'],
}

/** Each notification the app acts on, with the params it reads. */
const notifications = {
  'thread/realtime/sdp': ['threadId', 'sdp'],
  'thread/realtime/error': ['threadId', 'message'],
  'thread/realtime/closed': ['threadId', 'reason'],
  'thread/realtime/itemAdded': ['threadId', 'item'],
  'thread/realtime/transcript/delta': ['threadId', 'delta', 'role'],
  'thread/realtime/transcript/done': ['threadId', 'text', 'role'],
  'turn/started': ['threadId', 'turn.id'],
  'mcpServer/startupStatus/updated': ['name', 'status=starting', 'status=ready'],
}

/** The replies the app reads, by the schema's type name. */
const types = {
  GetAccountResponse: ['account'],
  ConfigReadResponse: ['config'],
  ThreadStartResponse: ['thread.id'],
  ListMcpServerStatusResponse: ['data', 'nextCursor'],
  McpServerStatus: ['name', 'runtimeStatus=disabled'],
  GetAccountRateLimitsResponse: [
    'rateLimitsByLimitId', 'rateLimits.limitId', 'rateLimits.primary.usedPercent', 'rateLimits.primary.windowDurationMins',
    'rateLimits.primary.resetsAt', 'rateLimits.secondary.usedPercent', 'ordinaryUsageAllowed',
  ],
}

if (process.argv[2] === '--expected') {
  console.log(JSON.stringify({ requests, notifications, types }))
  process.exit(0)
}

const dir = process.argv[2]
const read = name => JSON.parse(readFileSync(join(dir, name), 'utf8'))
const problems = []

/** The schema a `$ref` names, within `doc`. */
function resolve(doc, schema) {
  for (let seen = 0; schema?.$ref !== undefined && seen < 50; seen++) {
    schema = doc.definitions?.[schema.$ref.replace('#/definitions/', '')]
  }
  return schema
}

/** The schema and every one it is made of (`allOf`, `anyOf`, `oneOf`), resolved. */
function parts(doc, schema, out = []) {
  schema = resolve(doc, schema)
  if (schema === undefined || out.includes(schema)) return out
  out.push(schema)
  for (const key of ['allOf', 'anyOf', 'oneOf']) for (const part of schema[key] ?? []) parts(doc, part, out)
  return out
}

/** The problem with `path` under `schema`, or null. */
function lacks(doc, schema, path) {
  const [keys, value] = path.split('=')
  let here = [schema]
  for (const key of keys.split('.')) {
    here = here.flatMap(s => parts(doc, s)).map(s => s.properties?.[key]).filter(Boolean)
    if (here.length === 0) return `no \`${keys}\``
  }
  if (value === undefined) return null
  const allowed = here.flatMap(s => parts(doc, s)).flatMap(s => [...(s.enum ?? []), ...('const' in s ? [s.const] : [])])
  return allowed.length === 0 || allowed.includes(value) ? null : `\`${keys}\` does not allow \`${value}\``
}

/** The `params` schema of each method in a `oneOf` of messages. */
function methods(doc) {
  const found = new Map()
  for (const message of doc.oneOf ?? []) {
    const method = message.properties?.method
    for (const name of [...(method?.enum ?? []), ...(method && 'const' in method ? [method.const] : [])]) {
      found.set(name, message.properties?.params ?? {})
    }
  }
  return found
}

for (const [file, expected] of [['ClientRequest.json', requests], ['ServerNotification.json', notifications]]) {
  const doc = read(file)
  const known = methods(doc)
  for (const [method, keys] of Object.entries(expected)) {
    if (!known.has(method)) {
      problems.push(`${method}: not in ${file}`)
      continue
    }
    for (const key of keys) {
      const problem = lacks(doc, known.get(method), key)
      if (problem !== null) problems.push(`${method}: ${problem}`)
    }
  }
}

const bundle = read('codex_app_server_protocol.v2.schemas.json')
for (const [type, keys] of Object.entries(types)) {
  if (bundle.definitions?.[type] === undefined) {
    problems.push(`${type}: no such type`)
    continue
  }
  for (const key of keys) {
    const problem = lacks(bundle, { $ref: `#/definitions/${type}` }, key)
    if (problem !== null) problems.push(`${type}: ${problem}`)
  }
}

for (const problem of problems) console.log(`- ${problem}`)
process.exit(problems.length > 0 ? 1 : 0)
