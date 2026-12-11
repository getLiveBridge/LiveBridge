# LiveBridge setup

A skill that sets up [LiveBridge](https://github.com/getLiveBridge/LiveBridge) on a Mac.
LiveBridge is a free, open-source macOS menu bar app for talking to an open Claude Code session by
voice. Its voice is GPT-Live, reached through OpenAI's codex CLI on your own ChatGPT login, with no
API key. It is unofficial: not affiliated with, endorsed by or supported by Anthropic or OpenAI.

Ask your coding agent to set up LiveBridge, or to let you talk to Claude Code by voice. The skill
needs a shell on an Apple Silicon Mac, so it runs in Claude Code or another coding agent in a
terminal, not in claude.ai chat or Cowork; there it gives you the manual steps instead.

## What it installs

- **The LiveBridge app**, from LiveBridge's own Homebrew tap,
  [getlivebridge/tap](https://github.com/getLiveBridge/homebrew-tap). That tap is third-party: it
  is not one of Homebrew's own casks.
- **OpenAI's codex CLI**, with Homebrew, if it is not installed yet.
- **The `livebridge` mod for Claude Code**, from the
  [getLiveBridge/LiveBridge](https://github.com/getLiveBridge/LiveBridge) repository's plugin
  marketplace.

## What it costs

LiveBridge is free. The voice needs a ChatGPT plan whose Codex includes voice, and its minutes
count against that plan's Codex usage. Claude's work counts against your Claude usage as usual.

## Every command it runs

The skill has your agent run each command on its own, so that your agent's permission settings
apply to each one. It reads before it installs, and skips an install when the check before it
shows the item is already there:

```sh
uname -m
sw_vers -productVersion
claude --version
brew --version
command -v codex
brew install --cask codex
codex --version
codex login status
ls -d /Applications/LiveBridge.app
brew install --cask getlivebridge/tap/livebridge
claude plugin list
claude plugin marketplace list
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
open -a LiveBridge
pgrep -x LiveBridge
```

## What it leaves to you

The skill never answers a permission prompt, never writes your settings, never passes `--yes`,
never uses `sudo`, and never reads a token. You sign in to codex yourself (`codex login`, in your
own Terminal) if you have not, answer macOS's dialogs (opening the app, the microphone, the local
network), and type `/live` in the session you want to talk to.

The LiveBridge README is the source of truth for requirements, install, privacy and known
limitations: <https://github.com/getLiveBridge/LiveBridge#readme>. MIT license.
