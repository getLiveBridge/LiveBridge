import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { once } from 'node:events'
import { bridge } from './client.mjs'
import { run } from './worker.mjs'

const fixture = name => JSON.parse(readFileSync(new URL('../../wire/fixtures/' + name + '.json', import.meta.url)))
const { work, status } = fixture('next-request')
const sessionId = status.sessions[0].sessionId
const removed = [410, fixture('error-removed')]

test('HTTP client joins over local IPC and stops on the app removal fixture', async t => {
  const socket = process.platform === 'win32'
    ? '\\\\.\\pipe\\livebridge-test-' + process.pid
    : '/tmp/livebridge-test-' + process.pid + '.sock'
  const calls = []
  const server = createServer(async (req, res) => {
    let body = ''
    req.setEncoding('utf8')
    for await (const chunk of req) body += chunk
    calls.push([req.method, req.url, body && JSON.parse(body)])
    if (req.method === 'GET') res.writeHead(410).end(JSON.stringify(removed[1]))
    else res.end(JSON.stringify(status))
  })
  server.listen(socket)
  t.after(() => server.close())
  await once(server, 'listening')
  await run({ send: bridge(socket), sessionId, title: 'Codex CLI · Example session',
    pause: () => assert.fail('unexpected retry') })
  assert.deepEqual(calls, [
    ['POST', '/v1/join', { sessionId, title: 'Codex CLI · Example session', syncs: true }],
    ['GET', '/v1/next?sessionId=' + sessionId, ''],
  ])
})

async function simulate(polls, execute) {
  const posts = []
  async function send(route, body) {
    if (body) {
      posts.push([route, body])
      return [200, {}]
    }
    assert.equal(route, 'next?sessionId=' + sessionId)
    assert.ok(polls.length, 'unexpected poll')
    return polls.shift()
  }
  await run({ sessionId, send, execute, pause: async () => {} })
  return route => posts.filter(([name]) => name === route).map(([, body]) => body)
}

test('voice turn syncs, answers and supplies numbered context', async () => {
  const messages = await simulate([[200, { work, status }], [200, { status }],
    [200, { work: { kind: 'context', ask: 3 }, status }], removed], async () => 'Three files.')
  const turn = messages('sync')[0].turn
  assert.equal(turn.request, work.id)
  assert.deepEqual(messages('sync'), [{ sessionId, turn, kind: 'start' }])
  assert.deepEqual(messages('activity').map(m => m.state), ['working', 'idle'])
  assert.deepEqual(messages('answer'), [{ sessionId, id: work.id, status: 'ok', text: 'Three files.' }])
  assert.match(messages('context')[0].summary, /Three files/)
  assert.equal(messages('context')[0].ask, 3)
})

test('truncated answers and recaps preserve Unicode boundaries', async () => {
  const text = 'a'.repeat(1499) + '📂' + 'b'.repeat(14498) + '📂'
  const messages = await simulate([[200, { work, status }], [200, fixture('next-context')], removed],
    async () => text)
  const answer = messages('answer')[0].text
  assert.ok(answer.length <= 16000)
  assert.ok(answer.isWellFormed())
  assert.ok(messages('context')[0].summary.isWellFormed())
})

test('restart rejoins without overriding removal', async () => {
  const messages = await simulate([[404, {}], removed])
  assert.equal(messages('join').length, 2)
  assert.ok(messages('join').every(m => !m.owner))
})

test('a reply cannot become an approval or start a command', async () => {
  let calls = 0
  const messages = await simulate([[200, fixture('next-reply')], removed], async () => {
    calls++
    return 'Unexpected'
  })
  assert.equal(calls, 0)
  assert.deepEqual(messages('answer'), [])
})

test('a lost idle acknowledgement does not resend a delivered answer', async () => {
  let answers = 0
  let idle = 0
  let polls = 0
  await run({ sessionId, pause: async () => {}, execute: async () => 'Done.',
    send: async (route, body) => {
      if (!body) return polls++ ? removed : [200, { work, status }]
      if (route === 'answer') answers++
      if (body.state === 'idle' && !idle++) throw Object.assign(Error(), { code: 'ECONNRESET' })
      return [200, {}]
    } })
  assert.equal(idle, 2)
  assert.equal(answers, 1)
})

test('removal during work stops Codex and polling', async () => {
  let signal
  const messages = await simulate([[200, { work, status }], removed], (_, s) => {
    signal = s
    return new Promise(() => {})
  })
  assert.ok(signal.aborted)
  assert.deepEqual(messages('answer'), [])
})

test('failed command closes the request without disclosing diagnostics', async () => {
  const messages = await simulate([[200, { work, status }], [200, { status }], removed],
    async () => { throw Error('private') })
  assert.equal(messages('answer')[0].status, 'failed')
  assert.doesNotMatch(JSON.stringify(messages('answer')), /private/)
})

test('normal shutdown leaves the session', async () => {
  const controller = new AbortController()
  const routes = []
  await run({ sessionId, signal: controller.signal, pause: () => controller.abort(),
    send: async route => {
      routes.push(route)
      return [200, { status }]
    } })
  assert.deepEqual(routes, ['join', 'next?sessionId=' + sessionId, 'leave'])
})

test('Codex receives stdin, resumes only its thread and returns only final text', async () => {
  const { codex } = await import('./client.mjs')
  const { spawn } = await import('node:child_process')
  const calls = []
  const execute = codex((bin, args, options) => {
    calls.push([bin, args])
    return spawn(process.execPath, ['-e', `
      let prompt = ''
      process.stdin.on('data', chunk => prompt += chunk)
      process.stdin.on('end', () => {
        console.log(JSON.stringify({ type: 'thread.started', thread_id: '${sessionId}' }))
        console.log(JSON.stringify({ type: 'item.completed', item: { type: 'agent_message', text: 'progress' } }))
        console.log(JSON.stringify({ type: 'item.completed', item: { type: 'agent_message', text: prompt } }))
        console.log(JSON.stringify({ type: 'turn.completed' }))
      })
    `], options)
  })
  const answer = await execute(work)
  assert.ok(answer.includes(work.brief))
  await execute(work)
  assert.equal(calls[0][0], 'codex')
  assert.ok(calls[0][1].includes('read-only'))
  assert.ok(!calls[0][1].includes('resume'))
  assert.deepEqual(calls[1][1].slice(-3), ['resume', sessionId, '-'])
})
