# Codex CLI worker (experimental)

Use LiveBridge to ask Codex about a Git checkout on your Mac. Each worker starts a new
Codex thread on its first request and resumes that thread for follow-ups. The Claude Code
mod can stay connected alongside it.

1. Follow the [app and Codex setup](../../README.md#requirements), sign in to Codex and
   start LiveBridge. You can skip Claude Code and its mod for this worker.
2. Install Node.js 22 or newer. Clone LiveBridge if you have only installed the app.
   The worker uses Node built-ins and needs no npm install.
3. In the Git checkout you want Codex to inspect, run the following with the absolute
   path to this clone.

   ```sh
   node /path/to/LiveBridge/workers/codex/index.mjs
   ```

4. Select **Codex CLI · your-folder** in the LiveBridge menu, start a call and ask
   “What does this project do?” Ask a follow-up to use the same thread.
   Press Ctrl+C in the terminal to leave. Removing the session in the app stops the worker.

For a test app, pass the socket path as the first argument or set the same
`CFFIXED_USER_HOME` as the app. The worker waits for the socket and reconnects after a restart.

## Scope and privacy

The worker passes the request and speech transcript to `codex exec` on stdin. Codex
can read project files and uses your account and local session storage. The folder name,
answer and a short recap of the last exchange go to LiveBridge. See the
[app privacy guide](../../docs/privacy.md). Voice and Codex usage both count toward your plan.

The worker requests the read-only shell sandbox and disables interactive approval requests.
It never submits approval responses. Use a trusted checkout and review your configured
external tools before connecting. Shell sandboxing does not constrain external services.
Start a separate interactive session for changes requiring permission.

Only one request runs at a time. The worker reports a busy or failed request to the app.
It does not provide Claude model checks or usage windows. Some app labels and voice
instructions still refer to Claude Code.

Run `node --test workers/codex/worker.test.mjs` from the LiveBridge root to test offline.
