/// The speech since the last request a session took, word for word, which the next request
/// carries. codex's own `active_transcript` cannot be that: past 4 KiB of speech it moves the
/// finished lines into its thread's history at a line's end and leaves them out of the next
/// handoff (codex 0.172 `take_completed_transcript`), so a long turn reached the session as its
/// tail. The app hears every line, so it keeps them itself.
struct HandoffSpeech: Sendable {
  private var said: [Utterance] = []
  /// What a request took of each line still being said: that line's text at the last handoff.
  /// The next request, the conversation and the menu all leave it out.
  private var taken: [Role: String] = [:]
  /// What the microphone heard the owner say since the line opened, whole, whatever a request
  /// took of it: their finished lines, then the one they are still saying. A line's close clears
  /// the lines still being said, not this: a handoff can land as the voice hangs up.
  private var owners: [String] = []
  private var ownerSaying = GrowingLines()
  /// How many of the owner's words, case and punctuation aside, the last handoff took.
  private var ownerTaken = 0

  /// `speaker`'s line ended as `text`. Returns the words it adds past what a request took; a
  /// final text that neither starts with that part nor is part of it is kept whole, as nothing
  /// tells the two apart. A part that ran on into the next line stays taken of that line.
  mutating func finish(_ speaker: Conversation.Line.Speaker, with text: String) -> String {
    guard let role = speaker.role else { return text }
    if speaker == .owner {
      owners.append(text)
      ownerSaying.finish(.owner, with: text)
    }
    var rest = Substring(text)
    if let part = taken.removeValue(forKey: role) {
      if text.hasPrefix(part) {
        rest = text.dropFirst(part.count)
      } else if part.hasPrefix(text) {
        rest = ""
        let next = part.dropFirst(text.count).drop(while: \.isWhitespace)
        if !next.isEmpty { taken[role] = String(next) }
      }
    }
    let words = rest.trimmingCharacters(in: .whitespaces)
    if !words.isEmpty { said.append(Utterance(role: role, text: words)) }
    return words
  }

  /// The lines still being said (`growing`), without what a request took of them.
  func untaken(_ growing: [Conversation.Line]) -> [Conversation.Line] {
    growing.compactMap { line in
      guard let role = line.speaker.role, let part = taken[role], line.text.hasPrefix(part)
      else { return line }
      let rest = line.text.dropFirst(part.count).trimmingCharacters(in: .whitespaces)
      return rest.isEmpty ? nil : Conversation.Line(speaker: line.speaker, text: rest)
    }
  }

  /// The speech for a request: the finished lines, then what is new of the lines still being
  /// said (`growing`). What follows starts afresh.
  mutating func handOff(with growing: [Conversation.Line]) -> [Utterance] {
    let open = untaken(growing).compactMap { line in
      line.speaker.role.map { Utterance(role: $0, text: line.text) }
    }
    defer { said = [] }
    for line in growing { if let role = line.speaker.role { taken[role] = line.text } }
    return said + open
  }

  /// The owner's `words`, as they come.
  mutating func hear(_ words: String) { ownerSaying.add(words, from: .owner) }

  /// The owner's own words for a handoff of `brief`, which it takes: their whole lines on this
  /// line from the one the brief's words last start in, or from where the last handoff cut that
  /// line, through what they are still saying. nil unless the brief's words, case and
  /// punctuation aside, run in order within theirs and reach past what the last handoff took.
  /// codex fills the brief with the voice's last user input; with nothing new from the owner
  /// that is a line the bridge gave the voice, one seeded from an earlier line, which no
  /// microphone heard on this one, or words a request already took.
  mutating func ownersWords(for brief: String) -> String? {
    let lines = (owners + ownerSaying.lines.map(\.text)).map {
      $0.split(whereSeparator: \.isWhitespace)
    }
    let said = lines.indices.flatMap { line in
      lines[line].indices.flatMap { token in
        Self.words(lines[line][token]).map { (word: $0, line: line, token: token) }
      }
    }
    let asked = Self.words(brief)
    guard !asked.isEmpty, said.count >= asked.count,
      let start = (0...said.count - asked.count).last(where: { start in
        start + asked.count > ownerTaken
          && said[start..<start + asked.count].map(\.word) == asked
      })
    else { return nil }
    let lineStart = said.firstIndex { $0.line == said[start].line } ?? start
    let from = said[(lineStart...start).contains(ownerTaken) ? ownerTaken : lineStart]
    ownerTaken = said.count
    return ([Array(lines[from.line][from.token...])] + lines[(from.line + 1)...])
      .map { $0.joined(separator: " ") }.joined(separator: " ")
  }

  private static func words(_ text: some StringProtocol) -> [Substring] {
    text.lowercased().split { !$0.isLetter && !$0.isNumber }
  }

  /// The line closed: no final text comes for what it was saying.
  mutating func lineClosed() { taken = [:] }

  /// A new line opens: nothing the owner said before it is theirs to hand off on it.
  mutating func lineOpened() {
    owners = []
    ownerSaying = GrowingLines()
    ownerTaken = 0
  }
}
