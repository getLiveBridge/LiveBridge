---
name: livebridge-setup
description: Install and set up LiveBridge, a free, open-source macOS menu bar app for talking to an open Claude Code session by voice, through GPT-Live on the user's own ChatGPT plan via the codex CLI. Use when the user wants to install, set up or check LiveBridge, or wants to talk to Claude Code by voice, hold a spoken conversation with a coding session, or use a voice assistant with Claude Code on a Mac. It checks the Mac, installs the app with Homebrew, codex if it is missing, and the Claude Code mod; the user signs in to codex and answers macOS's dialogs.
license: MIT
compatibility: macOS 14 or later on Apple Silicon, Claude Code 2.1.301 or later, and Homebrew, from a shell on that Mac. Not for claude.ai chat, Cowork or another operating system.
---

# Set up LiveBridge

LiveBridge is a macOS menu bar app plus a Claude Code mod, `livebridge`. The app keeps a voice
line ready through `codex app-server` on the user's ChatGPT login, with no API key. The voice talks
with the user and hands requests to the Claude Code session the user joined with `/live`; Claude
does the work under that session's own permission mode.

Work through the steps in order. Each one ends with a check. When a check fails, stop, tell the
user what you saw, and give them the link named for that step. Do not guess past a failed check.

The README is the source of truth: <https://github.com/getLiveBridge/LiveBridge#quick-start>.
If it disagrees with this file, follow the README and tell the user.

## Rules

- Run each command on its own, so that each one meets your permission check on its own. Never
  answer or pre-approve a permission prompt. Never edit settings by hand to get past one: no
  `settings.json` edits, no allow rules. The only settings that change are the ones the
  `claude plugin` commands in step 5 record themselves: the marketplace and the enabled mod.
- Never pass `--yes`, `-y` or another flag that answers a question for the user.
- Never run `codex login`. Never read `~/.codex/auth.json` or any other token or credential, and
  never ask the user for a password, a token or a code. The user signs in to codex in their own
  Terminal window.
- Never use `sudo`. Never pipe a download into a shell (`curl … | sh`). Never run the Homebrew
  installer. Never remove the quarantine attribute (`xattr -d com.apple.quarantine`) or get past
  Gatekeeper in any other way.
- Never click or answer a macOS dialog for the user, by script or by controlling the screen.
- Install only from Homebrew, from LiveBridge's tap `getlivebridge/tap`, and from the
  getLiveBridge/LiveBridge repository's marketplace.
- Do not promise more than the README. The voice is not free: its minutes count against the
  user's ChatGPT plan. LiveBridge never answers a Claude Code permission prompt; only the user
  does, at the keyboard.

## 0. Say what will happen, and ask once

Tell the user, in your own words:

- **What gets installed:** the LiveBridge app, from LiveBridge's own Homebrew tap
  (`getlivebridge/tap`, which is not one of Homebrew's own casks); OpenAI's codex CLI, with
  Homebrew, if it is missing; and the `livebridge` mod for Claude Code, from the
  getLiveBridge/LiveBridge repository's plugin marketplace.
- **What it costs:** the voice runs through codex on the user's ChatGPT login. It needs a ChatGPT
  plan whose Codex includes voice, and the voice's minutes count against that plan's Codex usage
  ([Billing](https://github.com/getLiveBridge/LiveBridge#billing-aware-by-design)).
- **What it is:** free and open source under the MIT license, and unofficial: not affiliated with,
  endorsed by or supported by Anthropic or OpenAI. It uses codex's experimental realtime API,
  which a codex release can break. Once a week, LiveBridge's CI checks the latest codex release
  against the app-server calls LiveBridge uses, and a codex whose replies LiveBridge does not
  understand stops the call with one sentence saying so, while Claude Code goes on working.
- **What the user does:** decides on each command wherever their agent asks first, signs in to
  codex in their own Terminal if needed, and answers macOS's dialogs.

Check: the user says to go on. Otherwise stop.

## 1. Check the Mac

You need a shell on the user's Mac. If you have none (claude.ai chat, Cowork, a cloud sandbox,
another operating system), stop: give the user the
[Quick start](https://github.com/getLiveBridge/LiveBridge#quick-start), and say they can also run
this setup from a coding agent in a terminal on their Mac.

These three commands only read:

```sh
uname -m
sw_vers -productVersion
claude --version
```

Check:

- `uname -m` prints `arm64` (Apple Silicon).
- `sw_vers -productVersion` is macOS 14 or later: its first number is at least 14.
- `claude --version` prints Claude Code 2.1.301 or later. If Claude Code is missing or older, the
  user installs or updates it.

If any of these fails, stop and give the user the
[Requirements](https://github.com/getLiveBridge/LiveBridge#requirements).

## 2. Check Homebrew

```sh
brew --version
```

Check: it prints a version. If Homebrew is missing, stop. The user can install it from
<https://brew.sh> themselves, or follow the
[disk image](https://github.com/getLiveBridge/LiveBridge#from-the-disk-image) route, which needs no
Homebrew for the app.

## 3. codex

```sh
command -v codex
```

If it prints nothing, install codex:

```sh
brew install --cask codex
```

Then check the version and the sign-in. Both commands only read:

```sh
codex --version
codex login status
```

Check: `codex --version` prints a version, and `codex login status` says it is logged in using
ChatGPT. If it says anything else (not logged in, or logged in with an API key), ask the user to
run `codex login` in their own Terminal window, sign in with the ChatGPT account whose plan
includes voice in Codex, and tell you when it is done; then run `codex login status` again. You
cannot check that the plan includes voice: say so. Codex questions:
[Requirements](https://github.com/getLiveBridge/LiveBridge#requirements).

## 4. The app

```sh
ls -d /Applications/LiveBridge.app
```

If it prints the path, the app is installed: go to step 5. Otherwise:

```sh
brew install --cask getlivebridge/tap/livebridge
```

Homebrew may ask the user to trust the tap first. That question is the user's: if the command
waits for an answer, stop and ask the user to run it in their own Terminal.

Check: `ls -d /Applications/LiveBridge.app` prints the path. If not:
[With Homebrew](https://github.com/getLiveBridge/LiveBridge#with-homebrew).

## 5. The mod

```sh
claude plugin list
claude plugin marketplace list
```

If the first lists `livebridge@livebridge`, the mod is installed: go to step 6. Otherwise add this
repository's marketplace, unless the second already shows `livebridge`, then install the mod:

```sh
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
```

Check: `claude plugin list` shows `livebridge@livebridge`, enabled. If not:
[Install](https://github.com/getLiveBridge/LiveBridge#install).

## 6. Open the app

```sh
open -a LiveBridge
```

Tell the user: the first time, macOS asks whether to open an app downloaded from the internet;
they click **Open**. LiveBridge then runs in the menu bar, with no window.

Check: this prints a process id, and the user sees LiveBridge's icon in the menu bar.

```sh
pgrep -x LiveBridge
```

If macOS blocked it, stop and give the user
[From the disk image](https://github.com/getLiveBridge/LiveBridge#from-the-disk-image), step 4.

## 7. Join a session and start

You cannot type these for the user. Tell them:

1. In the Claude Code session they want to talk to: if it was open before the mod was installed
   (this one is, if you run in Claude Code), type `/reload-plugins`. If `/live` is still not
   found after that, reopen the session.
2. Type `/live`. It answers "Joined LiveBridge.", and a band appears above the prompt with
   **Voice off**, the session the call talks to, and **Start**.
3. Press **Start**. The first time, macOS asks for the microphone: allow it. It may also ask
   whether LiveBridge may find devices on the local network; the voice line needs that too.
4. Ask "What is this session working on?". The band shows **Connecting**, then **Live**, and the
   voice answers.

Check: the user hears the voice answer. If not, ask what the band or the menu bar menu says:
when the call cannot start or stops, it gives the cause in one sentence, such as codex not being
signed in. Then give them the
[known limitations](https://github.com/getLiveBridge/LiveBridge#known-limitations) and the
[guide](https://github.com/getLiveBridge/LiveBridge/blob/main/docs/guide.md).

To remove LiveBridge later:
[Uninstall](https://github.com/getLiveBridge/LiveBridge/blob/main/docs/guide.md#uninstall).
