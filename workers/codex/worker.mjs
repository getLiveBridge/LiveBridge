import { randomUUID } from 'node:crypto'
import { setTimeout as sleep } from 'node:timers/promises'

// Keep the wire payload bounded without leaving half a surrogate pair for Swift to decode.
function clip(text, limit) {
  return text.slice(0, limit).replace(/[\uD800-\uDBFF]$/, '')
}

export async function run({ send, execute, signal, sessionId = randomUUID(),
  title = 'Codex CLI', pause = sleep }) {
  let joined = false
  let active
  let summary = 'Codex CLI has not completed a request yet.'
  const removed = Symbol('removed')
  const restart = Symbol('restart')

  async function post(route, data = {}) {
    const [code, reply] = await send(route, { sessionId, ...data })
    if (code === 410 && reply.code === 'removed') throw removed
    if (code === 404) throw restart
    if (code === 409 && route === 'answer') return
    if (code !== 200) throw Error(route + ' failed with HTTP ' + code)
  }

  async function handle(work) {
    if (work.kind === 'context') {
      await post('context', { summary, ask: work.ask })
      return
    }
    // Noninteractive Codex never asks LiveBridge for input or permission.
    if (work.kind !== 'request') return
    if (active) {
      await post('answer', { id: work.id, status: 'failed', text: '', reason: 'Codex is busy' })
      return
    }
    const turn = { id: randomUUID(), request: work.id }
    await post('sync', { turn, kind: 'start' })
    await post('activity', { turn, state: 'working' })
    const job = { turn, work, controller: new AbortController() }
    active = job
    execute(work, job.controller.signal).then(
      text => { job.result = clip(text.trim(), 16000) },
      () => { job.result = '' },
    )
  }

  // The bridge records voice answers through /answer. A second /sync would duplicate them.
  async function finish(job) {
    const { work, result } = job
    const answer = result
      ? { text: result, status: result.endsWith('?') ? 'question' : 'ok' }
      : { text: '', status: 'failed', reason: 'Codex ended without an answer' }
    summary = 'Last request: ' + clip(work.brief, 500) + '\nCodex: ' + clip(result || answer.reason, 1500)
    if (!job.answered) {
      await post('answer', { id: work.id, ...answer })
      job.answered = true
    }
    await post('activity', { state: 'idle' })
    active = undefined
  }

  try {
    while (!signal?.aborted) {
      let delay = 1000
      try {
        if (!joined) {
          await post('join', { title, syncs: true })
          joined = true
          if (active) await post('activity', { state: 'working', turn: active.turn })
        }
        if (active?.result !== undefined) await finish(active)
        const [code, reply] = await send('next?sessionId=' + sessionId)
        if (code === 410 && reply.code === 'removed') throw removed
        if (code === 404) throw restart
        if (code !== 200) throw Error('Poll failed with HTTP ' + code)
        if (reply.work && !signal?.aborted) await handle(reply.work)
        if (reply.status.call !== 'off' &&
            reply.status.sessions.some(s => s.sessionId === sessionId && s.isTarget)) delay = 200
      } catch (error) {
        if (error === removed) {
          joined = false
          return
        }
        if (error === restart) joined = false
        else if (!['ENOENT', 'ECONNREFUSED', 'ECONNRESET', 'ETIMEDOUT'].includes(error.code)) throw error
      }
      await pause(delay)
    }
  } finally {
    active?.controller.abort()
    if (joined) await post('leave').catch(() => {})
  }
}
