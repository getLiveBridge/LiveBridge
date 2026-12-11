# Known limitations

What LiveBridge does not do, or does only in part, with the record behind each measured item. The
[README](../README.md#known-limitations) has the summary, and [Using LiveBridge](guide.md) the
settings named here.

- **Connect over TCP** prefers TCP; it does not force it, and nothing shows during a call which
  transport a line took, so a line that fell back to UDP can still break up. The route was measured
  once, in a debug build that removed the UDP candidates (no audio lost in 10 minutes); the shipped
  way, lowering their priority, was seen once to choose TCP. Debug mode records
  the transport (`onTcp`) ([CONTRIBUTING.md](../CONTRIBUTING.md#reading-debug-modes-numbers)).
- The voice sometimes says it is looking ("On it", "Looking now") without handing the request off,
  so nothing reaches Claude: about one request in five with the rule as first written, and 0 of 20
  with the rule now, too few to tell from luck ([BR-001](bugs/BR-001.md)). It can also claim
  work it has not done, as in "I'll take a look.", also from lines it only has as context ([ADR 0001
  (n), (o)](adr/0001-platform-findings.md)). The app plays a short sound when it queues a
  request for Claude, not the one an answer has; if the voice says it is looking and that sound
  does not follow, say the request again.
  The app cannot tell such a promise from an answer by its words, since the voice speaks your
  language.
- The voice can say things aloud as if you had said them, such as your choice in reply to
  Claude's question; nothing makes it stop. Claude receives as the request only your own lines as
  the microphone heard them, whole, from the one the voice's words start in, even parts an earlier
  request already carried. A sentence you said on its own before that line, such as "Don't."
  before "Delete the database.", and the voice's own lines reach Claude only as quoted context
  ([SECURITY.md](../SECURITY.md#what-the-microphone-can-do)). The app looks for what the voice
  handed off, case and punctuation aside, in what you said on the line, and needs something new
  from you since the last request. If the voice hands off while you are still speaking, Claude gets
  your line as you had said it by then; words you add after that, such as a trailing "not", reach
  Claude only with the next request, if one follows. codex reported a request in your own words
  every time it was checked
  ([voice context design](specs/2026-11-04-voice-session-context-design.md)); if it ever reports
  one in other words, or with nothing new from you, the request is refused, the voice is told
  nothing was handed off, and you say it again. Words said just before a reconnect or a change of
  target must be said again too. The voice decides when to hand off, so words you said to it since
  the last request can reach Claude though you did not mean them as one: a "yes" said to the voice
  becomes your reply to a question Claude waits on.
- A question Claude asks, or a permission prompt it waits on, is only given to the voice, and the
  voice may not say it; nothing makes it. So do not rely on the voice to announce a prompt when you
  are away from the Mac: Claude may be waiting unannounced. The prompt still waits in Claude Code,
  and it is the one control; the voice is not a control, and LiveBridge never answers the prompt. In
  the checks, a typed turn's permission notice on a live line was said before the keyboard answer in
  0 of 3 runs, a count and not a rate ([ADR 0001 (n)](adr/0001-platform-findings.md)). A closed
  line opens for either only when the target's conversation holds a turn of yours; otherwise the app
  chimes, and with the call off it is only recorded.
- A result that arrives while the line waits for it goes to the voice as text to say; codex has no
  call that makes the voice speak at once, so the model decides when. The end-to-end smoke test
  ([scripts/smoke.sh](../scripts/smoke.sh)) checks that the voice says such a result before your
  next words. The app gives it to the voice once you and the voice have both been silent for
  0.8 seconds; when the voice then speaks is the model's choice. If it does not say it, the result stays unheard:
  it goes to the voice again with your next words, or it chimes when the line closes.
- When Claude's answer opens the line again, the voice can stay silent: it did in 4 of 14 measured
  runs, a small sample ([ADR 0001 (n)](adr/0001-platform-findings.md)). The line then closes
  once its wait for a first word ends ([Settings](guide.md#settings)), and the answer chimes and waits, as
  below. Where the voice spoke, it started within about 2 seconds of the connect; one that would
  start after the wait is cut off.
- When your next words reopen the line, the voice sometimes answers only them and does not say
  the waiting result. The result is not lost: it stays waiting, chimes and posts a notification
  when the line closes, and goes to the voice again the next time the line opens.
- At your ChatGPT plan's usage limit the voice stops until the limit resets. The menu and the band
  say so, in codex's sentence with its reset time where codex gives one, and the call ends, so
  speech does not open lines that fail. Claude Code keeps working, answers keep waiting, and Start
  tries once more. The app recognises a limit only by codex's wording or the service's error code,
  as nothing else reports it ([details](research/2026-11-05-gpt-live-limits.md)). A refusal it
  does not recognise, such as a line that drops with no reason given ("The voice session closed
  (transport_closed)."), leaves the call on, so your next words try again; press **Stop** until the
  limit resets.
- A prompt that Claude Code does not mark as typed in the composer (a schedule, another agent, a
  host's unmarked message) is not recorded in the voice's conversation as your words, though
  Claude's answer to it is, and it does not refuse a running turn under the pause. A host's
  message marked as a person's reaches the mod as typed, so it is recorded as yours, and so is
  Remote Control if Claude Code marks it as typed
  ([SECURITY.md](../SECURITY.md#what-session-text-can-do) says which prompts count as yours).
- Where Claude Code's provider (Bedrock, Vertex or Foundry) does not offer the model set as
  **Summary model**, or the organisation does not allow it, that model fails and Haiku 5.5 writes
  the summary; where Haiku 5.5 is not offered either, the voice gets no summary, which Settings
  says. Before this setting the session's own model wrote it, which works wherever the session
  does. That a pinned id resolves on those providers comes from Claude Code's documentation and
  was not run.
- A session still on a mod from before this release, until it restarts, is not synced: it loads a
  summary as a session with missing turns does, and no pause refuses its lines ([what else
  differs](../CHANGELOG.md)).
- In a Claude Code session that was already open when the mod was installed, `/live` works only
  after `/reload-plugins` in that session, or after the session is reopened.
- When Claude Code restarts itself, as `/tui` does, a session that had run `/live` leaves
  LiveBridge and comes back without it: type `/live` in it again. Claude Code ends a session the
  same way when you quit it with Ctrl+C, so the mod cannot tell a restart from a quit, and on a
  quit it must leave and delete what it kept for the session ([SECURITY.md](../SECURITY.md)).
- In the Claude desktop app, `/live` typed in a session whose Claude Code process has not
  started yet (a new session, or one just reopened) can show "/live isn't a command here." The
  command still runs. The desktop lists such a session's commands from a check it runs with hooks
  turned off, so the mod's code, which declares `/live`, does not run there; once the session is
  running, the desktop takes its list from the session itself.
- Whether a reply has said a waiting result is judged by its words, with a list of common words
  in English and Russian only
  ([the rule](architecture/overview.md#a-result-while-the-line-is-closed)). In another
  language a result can count as heard when the voice only mentioned it.
- Where an organization manages Claude Code, nothing in LiveBridge tells you that a permission
  prompt is waiting. Claude Code's built-in guard loads on a machine with managed settings and in
  a session signed in to a Team or Enterprise plan, and there the mod's permission hooks do not
  run. The prompt still appears in Claude Code and still waits for you, but the voice says nothing
  about it and the menu shows Claude working, so look at Claude Code if an answer seems late.
  `/plugin` names the hooks, and recent versions of Claude Code also print a line saying a hook
  was skipped. Claude's questions still reach the voice. That the hooks do not run there was
  [measured](adr/0001-platform-findings.md) in a Linux container, and what the voice and the menu
  show follows from it: with no hook, no notice reaches the app. The Team and Enterprise case comes
  from Claude Code's documentation.
- With `allowManagedHooksOnly`, `allowManagedModsOnly` or `disableAllHooks` in managed settings,
  the mod does not load and `/live` does not work. An administrator can [install the mod as the
  organization's
  own](https://code.claude.com/docs/en/plugins/mods/admin#install-your-organizations-mods), from a
  folder on each machine: then the permission hooks run, also with the first two settings
  ([measured](adr/0001-platform-findings.md)). Claude Code's documentation says that turning
  on the marketplace copy in managed settings is not enough.
