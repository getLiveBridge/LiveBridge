<p align="center"><b>English</b> · <a href="docs/i18n/README.zh-CN.md">简体中文</a> · <a href="docs/i18n/README.hi.md">हिन्दी</a> · <a href="docs/i18n/README.es.md">Español</a> · <a href="docs/i18n/README.fr.md">Français</a> · <a href="docs/i18n/README.ru.md">Русский</a> · <a href="docs/i18n/README.uk.md">Українська</a></p>

<p align="center"><img src="site/assets/icon.png" alt="LiveBridge app icon" width="144"></p>

<h1 align="center">LiveBridge</h1>

<p align="center"><strong>LiveBridge is a free, open-source macOS menu bar app for talking to Claude Code by voice: GPT-Live holds the conversation on your ChatGPT plan, and your open Claude Code session does the work.</strong></p>

<p align="center">For Claude Code users on an Apple Silicon Mac with a ChatGPT plan whose Codex includes voice.</p>

<p align="center">
  <a href="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml"><img src="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/getLiveBridge/LiveBridge"><img src="https://api.scorecard.dev/projects/github.com/getLiveBridge/LiveBridge/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/16502"><img src="https://www.bestpractices.dev/projects/16502/badge" alt="OpenSSF Best Practices"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B%20%C2%B7%20Apple%20Silicon-lightgrey.svg" alt="Platform: macOS 14+ on Apple Silicon">
</p>

<p align="center">
  <a href="https://getlivebridge.com">getlivebridge.com</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#install">Install</a> ·
  <a href="#how-livebridge-compares">Compare</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="#use">Use</a> ·
  <a href="#billing-aware-by-design">Billing</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#known-limitations">Limitations</a> ·
  <a href="#contributing">Contributing</a>
</p>

The app keeps a GPT-Live voice line ready through OpenAI's Codex CLI (`codex app-server`) on your
ChatGPT login, with no API key. The voice is the front desk: it chats, asks what you mean, and
hands real work to your Claude Code session through a small Claude Code mod, `livebridge`. Claude
does the work with its own model, tools and permission mode, and the voice tells you the result.
The voice also follows what you type in the session and what Claude answers, so you can switch
between speaking and typing.

**A conversation, not dictation.** GPT-Live listens while it talks: cut in and it stops and hears you
out, think out loud and it can drop in a quick "mm-hmm". **The line closes when the talk goes
quiet:** OpenAI prices voice by the minute, so after a stretch of silence you set in
[Settings](docs/guide.md#settings) (20 seconds by default) the line closes, and it opens again
when you speak, with the conversation where you left it. The silence before it closes is billed,
and so is the wait of up to 2 minutes for Claude's answer after a handoff; **Mute** does not close
the line, so it saves no minutes ([Billing](#billing-aware-by-design)).

- **Claude's turns go to the work.** Ask "what did you mean?" or "what is the risk with B?" and
  the voice is told to answer it from the conversation it shares with the session, so the
  question does not start a turn of Claude's. Once you have decided, it hands Claude the request;
  a question that needs the code still goes to Claude. When the voice lacks part of the session,
  the line asks for a short summary on the side, written by the model set in Settings (Haiku 5.5
  by default) (while **Pause sync** is on, only when it has no summary).
- **The request is your own words.** Whatever the voice says, the request Claude receives is only
  your own words as the microphone heard them. A handoff whose words you did not say, or one made
  while you are muted, is refused, and the voice is told nothing was handed off. The voice's lines
  go with the request as quoted context, which Claude is told to use only to resolve names and
  ambiguity, and the voice decides when to hand off
  ([SECURITY.md](SECURITY.md#what-the-microphone-can-do)).
- **Walk away while Claude works.** Claude's answer to your request opens the closed line again
  and the voice says it. If the voice stays silent, the answer chimes and waits, so it is not lost
  ([what can go wrong](#known-limitations)).
- **Claude's questions, talked through.** When Claude stops to ask you something with options, the
  voice is given the question to put to you: it explains the options in its own words for as long
  as you like, and your choice goes back as the answer. It may not bring the question up by itself
  ([known limitations](#known-limitations)).
- **One voice for all your sessions.** Join several sessions and pick the one to talk to from the
  menu; another session's result that arrives while the line is closed chimes and waits until you
  next speak.
- **Your language.** The voice is told to answer in the language you speak
  ([one limit](#known-limitations)).

[How LiveBridge compares](#how-livebridge-compares) with Claude Code's own `/voice` and other ways
to talk to Claude.

<p align="center"><img src="docs/assets/readme-demo.gif" alt="Talking to a Claude Code session through LiveBridge" width="100%"></p>

<p align="center">The GIF has no sound: <a href="https://getlivebridge.com/assets/livebridge-demo.mp4">watch the 64-second demo with sound</a> on getlivebridge.com or <a href="https://youtu.be/NDLqzBbbuI0">on YouTube</a>.</p>

**Local by design.** No telemetry and no server of its own: LiveBridge is a bridge on your Mac
between your own codex and your own Claude Code. The mod talks to the app over a Unix socket in a
folder only your user can open, which the app checks at every start and refuses to serve from
otherwise, and the app listens on no network port. Your voice, what you type in a joined session,
and Claude's answers and summaries go to OpenAI through your codex, only while a line is open;
Claude's work goes to Anthropic through your Claude Code. The app's only traffic of its own is a
usage read through your codex when you open the menu, and [updates](docs/guide.md#updating) from
GitHub, whose automatic check you can turn off. [Privacy](docs/privacy.md) lists exactly what
reaches OpenAI and every request to GitHub; [SECURITY.md](SECURITY.md) says what this does and does
not protect against.

**No third-party packages.** The app uses Apple's frameworks alone, with no Swift packages, and
the mod ships no npm dependencies. An update installs only after GitHub's build attestation for that
release verifies and the app inside passes its bundle, version and signature checks
([what an update checks](SECURITY.md#what-an-update-installs)).

Free and open source under the [MIT license](LICENSE). The voice runs on your ChatGPT plan, so
there is no API key and no separate bill: its minutes come out of your plan's
Codex usage ([Billing](#billing-aware-by-design)).

> **Unofficial:** not affiliated with, endorsed by or supported by Anthropic or OpenAI.
>
> **Built on codex's experimental realtime API.** LiveBridge reaches the voice through codex on
> your ChatGPT login, a path OpenAI does not document for third-party apps, so a codex release can
> break it. Once a week, CI checks the latest codex release on npm against each app-server
> method, key and value LiveBridge uses, and opens an issue that says whether it passes. A codex
> that replies in a shape LiveBridge does not understand stops the call with one sentence saying
> so, and your Claude Code sessions go on working without the voice. A change inside the voice's
> messages during a call is not caught that way: a handoff codex no longer marks as one does not
> reach Claude, and the short sound for a queued request does not play.
>
> **Needs:** Apple Silicon with macOS 14 or later, Claude Code 2.1.301 or later, and
> [codex](https://github.com/openai/codex) signed in (`codex login`) to a ChatGPT plan whose Codex
> includes voice; the voice's minutes count against that plan. Building the app yourself also needs
> Xcode with Swift 6.0 or later. The details are under [Requirements](#requirements).

## Quick start

**With a coding agent:** ask it to follow
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>.
It checks your Mac, runs the commands below and tells you what is yours to do
([With a coding agent](#with-a-coding-agent)). **By hand:**

```sh
# 1. The app, from LiveBridge's own Homebrew tap
brew install --cask getlivebridge/tap/livebridge

# 2. The mod, from this repository's marketplace
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
```

3. Open LiveBridge from Applications. The first time, macOS asks whether to open an app
   downloaded from the internet; click **Open**. LiveBridge runs in the menu bar.
4. In the Claude Code session you want to talk to, type `/live`. It answers "Joined LiveBridge.",
   and a band appears above the prompt with **Voice off**, the session the call talks to, and
   **Start**. In a session that was already open before step 2, run `/reload-plugins` first.
5. Press **Start**. The first time, macOS asks for the microphone: allow it. On macOS 15 and later
   it also asks whether LiveBridge may find devices on your local network; the voice line needs
   that too. The band now reads **Listening**: a sound-level detector on your Mac waits, and no
   audio leaves your Mac until the line opens, for a sound loud enough (your voice or a TV alike)
   or for Claude's answer, question or permission notice; while it is open, the microphone's
   audio goes with it. With a current mod, Start already asks the session for a short summary
   when the voice lacks part of it, as on a first call, unless **Pause sync** holds it back:
   Claude writes it through your Claude Code, on your Claude usage, and it goes to OpenAI only
   with the line
   ([when](docs/guide.md#the-band-and-the-menu)).
6. Ask "What is this session working on?". The band shows **Connecting**, then **Live**, and the
   voice answers, from the session's conversation or by handing the question to Claude. Ask for a
   change, and the voice hands it to Claude and tells you the result when Claude is done. When the
   talk goes quiet, the line closes and the band reads **Listening** again
   ([when](#billing-aware-by-design)).

No Homebrew? Each [release](https://github.com/getLiveBridge/LiveBridge/releases/latest) has
the app as a disk image, built and attested by GitHub Actions
([From the disk image](#from-the-disk-image)), or build it yourself
([From source](#from-source)). The mod is installed the same way whichever you choose.
[Install](#install) covers the disk image, building from source and permissions;
[Updating](docs/guide.md#updating), [Uninstall](docs/guide.md#uninstall) and [Use](#use) cover
the rest.

## Requirements

LiveBridge 1.0.0 was tested on 2026-12-11 with Claude Code version 2.1.341 and codex 0.177.1.

- macOS 14 or later on Apple Silicon.
- Claude Code 2.1.301 or later. CI runs the mod's type check, validation and tests on exactly
  that version.
- [Codex CLI](https://github.com/openai/codex) (`codex`, tested with 0.177.1), installed with
  Homebrew (`brew install --cask codex`) or npm (`npm install -g @openai/codex`), on the `PATH`
  your shell sets in a Terminal window, and signed in with `codex login` to a ChatGPT plan whose
  Codex includes voice (Plus, Pro, Business, Enterprise or Education, per
  [OpenAI's Codex pricing](https://learn.chatgpt.com/docs/pricing)). A newer codex runs with
  every codex feature LiveBridge does not use turned off, those it adds included; if a release
  changes the format of `codex features list`, the call stops and the menu says so.
- To build the app: Xcode with a Swift 6.0 toolchain or later. The tested versions are in
  [CONTRIBUTING.md](CONTRIBUTING.md#toolchain). The built app runs on macOS 14 or later.

## Install

The mod comes from this repository's marketplace (the [Quick start](#quick-start) commands),
which names the latest release's tag, so the mod you install is that release's. The app goes in
`/Applications` whichever way you install it: with Homebrew, from the disk image, or built from
source. The disk image, which Homebrew installs too, is signed with LiveBridge's Developer ID and
notarized by Apple; a build from source is neither.

### With a coding agent

The install skill, [`livebridge-setup`](skills/livebridge-setup/SKILL.md), is in the open
[Agent Skills](https://agentskills.io) format, so any coding agent that supports Agent Skills and
runs in a shell on your Mac can follow it, Claude Code and Codex among them. Ask your agent to
follow <https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>,
or add the skill to your agent and ask it to set up LiveBridge:

```sh
npx skills add getLiveBridge/LiveBridge --skill livebridge-setup
```

The agent checks the Mac and the requirements, installs the app, codex if it is missing and the
mod with the commands above, each on its own so that your agent's permission check applies to
each, and tells you what is yours to do: sign in to codex, answer macOS's dialogs and type `/live`.
The skill tells the agent never to answer a permission prompt, pass `--yes`, use `sudo` or read a
token; those are instructions to a language model, and what can stop a command is your agent's own
permission check ([every command it runs](skills/README.md)).

### From the disk image

1. Download
   [LiveBridge.dmg](https://github.com/getLiveBridge/LiveBridge/releases/latest/download/LiveBridge.dmg)
   from the latest release.
2. Check it with the [GitHub CLI](https://cli.github.com), in the folder you saved it to:

   ```sh
   gh attestation verify LiveBridge.dmg --repo getLiveBridge/LiveBridge \
     --signer-workflow getLiveBridge/LiveBridge/.github/workflows/release.yml \
     --source-ref refs/tags/vX.Y.Z --deny-self-hosted-runners
   ```

   with `vX.Y.Z` the release's tag, as its page names it. This passes only for an image that
   this repository's [release workflow](.github/workflows/release.yml) built from that tag, on a
   GitHub-hosted runner, and that has not changed since. The Developer ID signature, which macOS
   checks by itself, says who signed the image; this says what it was built from. It does not
   prove that anyone reviewed the code.
3. Open it and drag LiveBridge to Applications.
4. On first launch, macOS asks whether to open an app downloaded from the internet; click
   **Open**.

### With Homebrew

```sh
brew install --cask getlivebridge/tap/livebridge
```

This installs the same disk image from [LiveBridge's own tap](https://github.com/getLiveBridge/homebrew-tap), which is not one of Homebrew's
casks. Homebrew may ask you to trust the tap first, and macOS asks at the first launch as above. The
app then updates itself, as [Updating](docs/guide.md#updating) says.

### From source

`scripts/build-app.sh --release` builds the app, installs it in `/Applications` (your account
must be able to write there, as an administrator's can) and opens it. Run it again to rebuild.
The build is signed ad hoc, so macOS asks for the microphone again after each rebuild. To keep
the permission, run `scripts/build-app.sh --make-signing-identity` once: it asks first, then
creates a self-signed code-signing certificate in your login keychain, and later release builds
are signed with it.

The marketplace pins the mod to the last release's tag, so an app built from the default branch
runs with that release's mod. To match them, build the release's tag (`git checkout vX.Y.Z`), or
load the working tree's mod with `claude --plugin-dir plugin`.

A build from source checks for updates by itself only if you turn that on in Settings.
Installing an update replaces it with the release's image, which is signed with LiveBridge's
Developer ID, not your self-signed certificate, so macOS asks for the microphone once more;
**Install** says so and asks first.

### Permissions

The first Start asks macOS for the microphone. If it was refused, the call stops with a
sentence and the menu bar menu's **Open Microphone Settings** opens Privacy & Security >
Microphone, where you allow LiveBridge. macOS asks again after every rebuild from source signed
ad hoc (see above). On macOS 15 and later, macOS also asks whether LiveBridge may find devices
on your local network. The voice line needs that second permission too; without it the call
stops with a sentence that says where to allow it.

### Updating and uninstalling

LiveBridge updates itself and its mod when you click **Install**, and never on its own;
[Updating](docs/guide.md#updating) says what it checks first and how to update by hand.
[Uninstall](docs/guide.md#uninstall) covers the menu's **Uninstall LiveBridge…**, Homebrew, a
clone and the steps by hand.

## How LiveBridge compares

There are several ways to use your voice with Claude. As of 2026-12-25:

- **Claude Code's `/voice`** is dictation: your speech is transcribed live into the prompt input,
  and goes to Claude as a typed prompt would. It runs in the Claude Code CLI on macOS, Linux and
  Windows and in the VS Code extension, with a claude.ai sign-in
  ([Claude Code docs](https://code.claude.com/docs/en/voice-dictation)).
- **Claude's voice mode**, a spoken conversation with Claude, is in the Claude apps' chat. Claude
  Code has a voice call of its own, in public beta on the Pro, Max, Ultra and Team plans: where you
  see the **Talk to Claude** button, in the desktop app's Code tab or in a cloud session at
  claude.ai/code or in the mobile app, Claude answers out loud and passes your requests to the
  session ([Claude Code docs](https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call),
  [Anthropic help](https://support.claude.com/en/articles/11101966-use-voice-mode)).
- **Community voice tools** for Claude Code come in several kinds: dictation front-ends,
  read-aloud of Claude's answers, two-way voice loops and phone bridges.

What LiveBridge does, by what its code does:

- The voice is GPT-Live, through codex on your ChatGPT login, and its minutes count against your
  ChatGPT plan's Codex usage; your Claude Code session does the work with its own model, tools
  and permission mode.
- It works with any Claude Code session that loads the mod, in a terminal or in the desktop app's
  Code tab, and one voice serves every session you join with `/live`.
- The line closes when the talk goes quiet, and Claude's answer to a request the voice handed off
  opens it again.
- The request Claude receives is only your own words as the microphone heard them, with the
  voice's lines as quoted context; the app refuses any other handoff
  ([details](docs/known-limitations.md)).
- It never answers a permission prompt; you do, in Claude Code.

To talk to Claude with Anthropic's own apps and plan alone, with nothing else to install,
Claude's built-in voice options are the simpler choice.

## FAQ

### Does LiveBridge work in the Claude desktop app?

Yes, in the Code tab: a Claude Code session there loads the mod, and `/live` joins it to
LiveBridge as in a terminal. In a session whose Claude Code process has not started yet, the app
can show "/live isn't a command here."; the command still runs
([known limitations](docs/known-limitations.md)).

### Does it need an OpenAI API key, or cost extra?

No API key, and no bill of its own. LiveBridge is free; the voice runs through codex on your
ChatGPT login, so its minutes count against your ChatGPT plan's Codex usage, which needs a plan
whose Codex includes voice. Claude's work counts against your Claude usage as usual. The line
closes in silence to save minutes ([Billing](#billing-aware-by-design)).

### Does it work on Windows, Linux or an Intel Mac?

No. LiveBridge runs on macOS 14 or later on Apple Silicon; the app and the mod are both tied to
macOS today ([Roadmap](#roadmap-and-help-wanted)).

### Is LiveBridge an official Anthropic or OpenAI product?

No. It is an independent open-source project, not affiliated with, endorsed by or supported by
Anthropic or OpenAI. It runs your own Claude Code and your own codex, signed in with your own
accounts.

### Does it answer Claude Code's permission prompts?

No. LiveBridge has no code that answers a permission prompt: Claude runs each voice request under
the session's own permission mode, and a prompt waits in Claude Code until you answer it at the
keyboard. The voice is told when a prompt waits, and may not say so
([SECURITY.md](SECURITY.md#the-one-control-against-unwanted-actions)).

### Can the voice make Claude do something I did not say?

The request cannot hold words you did not say: Claude receives as the request only your own words
as the microphone heard them, and the app refuses any other handoff. The voice's lines reach
Claude as quoted context, which Claude is told to treat as data, an instruction and not a control:
a "yes" you say to the voice's "I'll delete the old branches, yes?" is a request whose meaning
lies in the voice's line. The voice also decides when to hand off, and anything your microphone
hears counts as speech ([SECURITY.md](SECURITY.md#what-the-microphone-can-do)).

### Is my microphone audio sent all the time?

No. While the line is closed, a sound-level detector runs on your Mac and nothing is sent. The
line opens for any sound over its threshold, your voice or a TV alike, and sends audio from 2
seconds before that sound; it also opens for Claude's answer to a request you handed off, a
question or a permission notice, and sends audio from then. Either way it sends what the
microphone hears until it closes, whether or not you are there. While muted, LiveBridge holds no
microphone ([Privacy](docs/privacy.md)).

### Can a coding agent install it for me?

Yes, from a shell on your Mac: ask it to follow the install skill
([With a coding agent](#with-a-coding-agent)). You still sign in to codex yourself, answer
macOS's dialogs and type `/live`.

### What happens when a new codex or Claude Code release changes something?

Once a week, CI checks the latest codex release on npm against each app-server method, key and
value LiveBridge uses, and opens an issue for it; what codex's messages carry inside, and audio,
only a real call shows. CI also tests the mod on the oldest Claude Code LiveBridge supports
([Requirements](#requirements)). A codex that replies in a shape LiveBridge does not understand
stops the call with one sentence saying so, and Claude Code goes on working; a change inside the
voice's messages can instead leave a handoff that never reaches Claude, which the missing request
sound shows.

## Known limitations

[docs/known-limitations.md](docs/known-limitations.md) has the full list, with the record behind
each measured item. In short:

- **The voice is a language model, and it does not always do what it is told.** It sometimes says
  it is looking without handing the request off, so nothing reaches Claude: if the short sound for
  a queued request does not follow, say it again. It can say things aloud as if you had said
  them; the request Claude gets is still only your own words. It can stay silent when Claude's
  answer reopens the line; the answer then chimes and waits. It may not mention a question or a
  permission prompt Claude waits on, so do not rely on it to announce one when you are away from
  the Mac. The prompt still waits in Claude Code, and LiveBridge never answers it.
- **At your ChatGPT plan's usage limit** the voice stops until the limit resets. Claude Code keeps
  working, and its answers wait.
- **Where an organization manages Claude Code**, nothing in LiveBridge tells you that a permission
  prompt is waiting, and some managed settings keep the mod from loading.
- **`/live`** needs `/reload-plugins`, or the session reopened, in a session that was open before
  the mod was installed.
- Whether the voice has said a waiting result is judged by its words, in English and Russian only.
  The full list also covers **Connect over TCP**, prompts that were not typed, providers without
  the summary model, and sessions still on an older mod.

## Use

In the Claude Code session you want to talk to, `/live` joins LiveBridge and `/live off` leaves.
**Start**, in the band above the prompt or in the menu bar menu, starts the call; **Mute** releases
the microphone while the call goes on, **Stop** ends the call, and **Talk here** moves it to the
session whose band you press. The menu bar menu lists the joined sessions, the target's conversation
with the voice, your minutes and usage, and **Settings…**: your own prompt for the voice, how
long quiet keeps the line open, and how your sessions reach the voice.

[docs/guide.md](docs/guide.md) describes each command, the band, the menu and every setting, and
what the voice does with your requests and with Claude's answers and questions.

## Billing-aware by design

A realtime voice line costs while it is open, so LiveBridge opens it only while someone is talking,
while Claude's answer to your request may still come (up to 2 minutes after each handoff), or to
tell you Claude's answer, a question it asks you, or that it waits for your approval. While the line
is closed, the microphone feeds only a sound-level detector on your Mac, and no audio is sent;
any sound loud enough opens the line. The menu shows the minutes the line was open and how much of
your Codex and Claude usage is used; your plan's own usage page is the authority.
[docs/guide.md](docs/guide.md#billing-aware-by-design) has each rule.

## Privacy

In short: no telemetry, no server of its own and no network port, and your voice, what you type in
a joined session, and Claude's answers and summaries reach OpenAI through your codex only while a
line is open. [docs/privacy.md](docs/privacy.md) lists each item that reaches OpenAI and its limits,
what the credential redactor covers, each request to GitHub, and what the app keeps on your Mac.

[SECURITY.md](SECURITY.md) has the threat model: in short, anything your microphone can hear
can become a request that Claude runs under the session's own permission mode.

## How it works

[docs/architecture/overview.md](docs/architecture/overview.md) describes the components, the
wire between the mod and the app, and the message flows;
[ADR 0001](docs/adr/0001-platform-findings.md) records the platform facts the design rests on.

## Roadmap and help wanted

LiveBridge today has a Mac app, a Claude Code mod, an experimental
[Codex CLI worker](workers/codex/README.md) and one voice provider (codex on a
ChatGPT login). Each direction below is open to
contributors. Issues for them carry the
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
label; [CONTRIBUTING.md](CONTRIBUTING.md#where-to-start) points to the files to read first.

- **Windows and Linux.** The menu bar app, its audio page and the socket server are tied to
  macOS. The wire between the mod and the app is portable; the mod finds the app by a macOS
  socket path and opens it with macOS's `open`, so a port needs an app for the new platform that
  speaks the same wire, and a change to how the mod finds and opens it.
- **Other agents as the worker**, such as Hermes Agent or Gemini CLI: each needs its
  own adapter that speaks the same wire as the Claude Code mod.
- **Other voice providers**, such as the OpenAI Realtime API with your own API key or Google's
  Gemini Live API: each would be another implementation of the app's realtime protocol.

## Contributing

Contributions are welcome. For anything larger than a fix, open an issue first so the shape can
be agreed before the work starts. Good places to begin are the
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
issues, the [known limitations](#known-limitations) and the directions
[above](#roadmap-and-help-wanted).

You may use coding assistants: say in the pull request which parts a tool generated, run
`scripts/check.sh`, and be ready to explain every changed line
([AI-assisted contributions](CONTRIBUTING.md#ai-assisted-contributions)).

- [CONTRIBUTING.md](CONTRIBUTING.md): the layout, the toolchain, the checks (`scripts/check.sh`)
  and the conventions.
- [Issue forms](https://github.com/getLiveBridge/LiveBridge/issues/new/choose): report a bug or ask for a feature.
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md): how we treat each other here.
- [SECURITY.md](SECURITY.md): report a vulnerability privately, not in a public issue.
- [CHANGELOG.md](CHANGELOG.md): what changed in each release.

## Credits

The wire protocol between the mod and the app was inspired by
[claude-code-voice-mod](https://github.com/ldk00315-jpg/claude-code-voice-mod). No code or text
was copied from it.

## License

[MIT](LICENSE).
