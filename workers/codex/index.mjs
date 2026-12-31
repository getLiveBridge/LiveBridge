import { homedir } from 'node:os'
import { basename, join } from 'node:path'
import { bridge, codex } from './client.mjs'
import { run } from './worker.mjs'

const socket = process.argv[2] || join(process.env.CFFIXED_USER_HOME || homedir(),
  'Library/Application Support/LiveBridge/run/bridge.sock')
const stop = new AbortController()
for (const name of ['SIGINT', 'SIGTERM']) process.once(name, () => stop.abort())
console.log('Connecting to LiveBridge at', socket, '— press Ctrl+C to leave.')
await run({
  send: bridge(socket), execute: codex(), signal: stop.signal,
  title: 'Codex CLI · ' + basename(process.cwd()),
})
