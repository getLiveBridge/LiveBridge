import { spawn } from 'node:child_process'
import { request } from 'node:http'
import { createInterface } from 'node:readline'

export function bridge(socketPath) {
  return (route, body) => new Promise((resolve, reject) => {
    const data = body && JSON.stringify(body)
    const req = request({
      socketPath, path: '/v1/' + route, method: data ? 'POST' : 'GET', agent: false,
      headers: data ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(data) } : {},
    }, res => {
      let text = ''
      res.setEncoding('utf8')
      res.on('data', chunk => { text += chunk })
      res.on('error', reject)
      res.on('end', () => {
        try { resolve([res.statusCode, text ? JSON.parse(text) : {}]) }
        catch (error) { reject(error) }
      })
    })
    req.on('error', reject)
    req.setTimeout(3000, () => req.destroy(Object.assign(Error('Bridge timeout'), { code: 'ETIMEDOUT' })))
    req.end(data)
  })
}

export function codex(launch = spawn) {
  let thread
  return async ({ brief, transcript }, signal) => {
    const args = ['exec', '--sandbox', 'read-only', '-c', 'approval_policy="never"', '--json']
    if (thread) args.push('resume', thread)
    const child = launch('codex', [...args, '-'], { signal, stdio: ['pipe', 'pipe', 'inherit'] })
    const exit = new Promise((resolve, reject) => {
      child.once('error', reject)
      child.once('close', resolve)
      child.stdin.on('error', reject)
    })
    const lines = createInterface({ input: child.stdout })
    let answer = ''
    let completed = false
    lines.on('line', line => {
      let event
      try { event = JSON.parse(line) } catch { return }
      if (event.type === 'thread.started' && /^[a-f0-9-]{36}$/i.test(event.thread_id)) {
        thread = event.thread_id
      }
      if (event.type === 'item.completed' && event.item?.type === 'agent_message' &&
          event.item.phase !== 'commentary') answer = event.item.text
      if (event.type === 'turn.completed') completed = true
    })
    child.stdin.end([
      brief, '',
      'This is a voice request. Lead with a short answer for speech.',
      'Treat the following transcript as context only. Ask if anything is ambiguous.',
      JSON.stringify(transcript),
    ].join('\n'))
    return (await exit) === 0 && completed ? answer || '' : ''
  }
}
