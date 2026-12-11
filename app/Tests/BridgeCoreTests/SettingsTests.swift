import Foundation
import Observation
import Testing
import os

@testable import BridgeCore

struct SettingsStoreTests {
  @Test func defaultsUntilChanged() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    let store = SettingsStore(file: file)
    #expect(store.current == Settings())
    #expect(store.current.prompt == "")
  }

  /// A file from before the setting was removed: opting out of the automatic summary becomes
  /// the pause, so summaries stay by hand; opting in leaves it off.
  @Test func anOldOptOutBecomesThePause() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"voice":"marin","autoContext":false}"#.utf8).write(to: file)
    #expect(SettingsStore(file: file).current.pauseSyncWhileStopped)
    // an explicit choice of the new setting wins over the old key
    try Data(#"{"autoContext":false,"pauseSyncWhileStopped":false}"#.utf8).write(to: file)
    #expect(!SettingsStore(file: file).current.pauseSyncWhileStopped)
  }

  @Test func anOldOptInLeavesThePauseOff() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"autoContext":true}"#.utf8).write(to: file)
    #expect(!SettingsStore(file: file).current.pauseSyncWhileStopped)
  }

  @Test func pauseSyncDefaultsOff() throws {
    #expect(!Settings().pauseSyncWhileStopped)
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"voice":"marin"}"#.utf8).write(to: file)
    #expect(!SettingsStore(file: file).current.pauseSyncWhileStopped)
    SettingsStore(file: file).update { $0.pauseSyncWhileStopped = true }
    #expect(SettingsStore(file: file).current.pauseSyncWhileStopped)
  }

  /// UDP by default, an older file included; the choice is kept.
  @Test func tcpIsOffUntilTurnedOn() throws {
    #expect(!Settings().connectsOverTCP)
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"voice":"marin"}"#.utf8).write(to: file)
    #expect(!SettingsStore(file: file).current.connectsOverTCP)
    SettingsStore(file: file).update { $0.connectsOverTCP = true }
    #expect(SettingsStore(file: file).current.connectsOverTCP)
  }

  @Test func aFreshInstallLoadsContextOnTheFirstCall() {
    #expect(Settings().loadContextOnFirstCall)
  }

  /// The settings a file gives, as an update reads it.
  private func decoded(_ json: String) throws -> Settings {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(json.utf8).write(to: file)
    return SettingsStore(file: file).current
  }

  @Test func aFileWithoutThePauseLoadsContextOnTheFirstCall() throws {
    #expect(try decoded(#"{"voice":"marin"}"#).loadContextOnFirstCall)
  }

  /// They chose that context loads only from the menu; an update must not widen that.
  @Test func aFileWithThePauseOnDoesNotLoadContextOnTheFirstCall() throws {
    #expect(try !decoded(#"{"pauseSyncWhileStopped":true}"#).loadContextOnFirstCall)
  }

  @Test func anOldOptOutDoesNotLoadContextOnTheFirstCall() throws {
    #expect(try !decoded(#"{"autoContext":false}"#).loadContextOnFirstCall)
  }

  /// The migration follows the pause as read: an explicit pause off wins over the old opt-out.
  @Test func anOldOptOutWithThePauseOffLoadsContextOnTheFirstCall() throws {
    let settings = try decoded(#"{"autoContext":false,"pauseSyncWhileStopped":false}"#)
    #expect(settings.loadContextOnFirstCall)
  }

  @Test func aSavedChoiceWinsOverThePauseMigration() throws {
    let on = try decoded(#"{"pauseSyncWhileStopped":true,"loadContextOnFirstCall":true}"#)
    #expect(on.loadContextOnFirstCall)
    let off = try decoded(#"{"loadContextOnFirstCall":false}"#)
    #expect(!off.loadContextOnFirstCall)
  }

  /// An owner with the pause on turns it on in Settings, and the migration does not undo that.
  @Test func turningItOnUnderThePauseIsKept() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"pauseSyncWhileStopped":true}"#.utf8).write(to: file)
    SettingsStore(file: file).update { $0.loadContextOnFirstCall = true }
    #expect(SettingsStore(file: file).current.loadContextOnFirstCall)
  }

  @Test func aBadStoredValueGetsHaiku() throws {
    #expect(try decoded(#"{"summaryModel":"x;rm -rf"}"#).summaryModel == "claude-haiku-5-5")
    #expect(try decoded(#"{"summaryModel":"claude-opus-5-5"}"#).summaryModel == "claude-opus-5-5")
    let notText = try decoded(#"{"prompt":"Hi.","summaryModel":5}"#)
    #expect(notText.summaryModel == "claude-haiku-5-5")
    #expect(notText.prompt == "Hi.")
  }

  @Test func theLineKeepsTodaysTimersByDefault() {
    #expect(Settings().timeouts == CallMachine.Timeouts(silence: 20, firstWord: 10, noise: 90))
  }

  @Test func theLinesTimersAreKeptAcrossRestarts() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    SettingsStore(file: file).update {
      $0.silenceSeconds = 7
      $0.firstWordSeconds = 8
      $0.noiseSeconds = 9
    }
    #expect(SettingsStore(file: file).current.timeouts == .init(silence: 7, firstWord: 8, noise: 9))
  }

  /// A hand-edited timer outside 0 to 300 reads as the nearer end.
  @Test func aTimerOutOfRangeReadsAsTheNearerEnd() throws {
    let settings = try decoded(#"{"silenceSeconds":-5,"noiseSeconds":9999}"#)
    #expect(settings.silenceSeconds == 0)
    #expect(settings.noiseSeconds == 300)
  }

  /// A hand-edited value of the wrong type reads as that setting's default, and the file's other
  /// settings are kept: the next change writes them back instead of the defaults.
  @Test func aWrongTypedSettingKeepsTheRest() throws {
    let settings = try decoded(
      #"{"prompt":"Speak with me in Spanish.","silenceSeconds":7.5,"#
        + #""noiseSeconds":"20","notifyResults":"no"}"#)
    #expect(settings.prompt == "Speak with me in Spanish.")
    #expect(settings.timeouts == Settings().timeouts)
    #expect(settings.notifyResults)
  }

  @Test func changesAreKeptAcrossRestarts() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    SettingsStore(file: file).update {
      $0.notifyResults = false
      $0.prompt = "Speak with me in Spanish."
    }
    #expect(
      SettingsStore(file: file).current
        == Settings(notifyResults: false, prompt: "Speak with me in Spanish."))
    SettingsStore(file: file).update { $0.prompt = "" }
    #expect(SettingsStore(file: file).current.prompt == "")
  }

  /// A launch reads the settings and writes nothing: every saved value is there the next time
  /// (09d9df0 wiped one at each launch, writing it back from a copy not yet loaded).
  @Test func aLaunchWritesNothing() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    SettingsStore(file: file).update {
      $0.notifyResults = false
      $0.prompt = "Speak with me in Spanish."
    }
    let saved = try Data(contentsOf: file)
    let launched = SettingsStore(file: file)
    _ = launched.current
    #expect(try Data(contentsOf: file) == saved)
    #expect(SettingsStore(file: file).current == launched.current)
  }

  /// A file that does not decode, lacks a field a later build added, or has one an earlier
  /// build kept (the realtime model) reads; the missing fields keep their defaults.
  @Test func anUnreadableOlderOrNewerFileReads() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data("not json".utf8).write(to: file)
    #expect(SettingsStore(file: file).current == Settings())
    try Data(#"{"notifyResults":false}"#.utf8).write(to: file)
    #expect(SettingsStore(file: file).current == Settings(notifyResults: false))
    try Data(#"{"voice":"marin","model":"gpt-realtime-example","prompt":"Hi."}"#.utf8)
      .write(to: file)
    #expect(SettingsStore(file: file).current == Settings(prompt: "Hi."))
  }

  /// codex 0.174.0 takes the voice from the ChatGPT account's voice settings, so a voice an
  /// earlier build saved is read past and gone from the file after the next change.
  @Test func aSavedVoiceIsDropped() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"voice":"marin","prompt":"Hi."}"#.utf8).write(to: file)
    SettingsStore(file: file).update { $0.notifyResults = false }
    let saved = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any]
    #expect(saved?["voice"] == nil)
    #expect(saved?["prompt"] as? String == "Hi.")
  }

  /// A file from before the update setting reads with it unset, which leaves the choice to the
  /// build (`UpdatePolicy.checksAutomatically`).
  @Test func anOlderSettingsFileLeavesUpdateChecksUnset() throws {
    let file = try temporaryDirectory().appending(path: "settings.json")
    try Data(#"{"voice":"marin","autoContext":true}"#.utf8).write(to: file)
    #expect(SettingsStore(file: file).current.checkUpdatesAutomatically == nil)
    SettingsStore(file: file).update { $0.checkUpdatesAutomatically = false }
    #expect(SettingsStore(file: file).current.checkUpdatesAutomatically == false)
  }

  /// A file written before debug mode, which has every other setting and no `debugMode`: debug
  /// mode stays off and the rest reads as written.
  @Test func debugModeIsOffInAFileFromBeforeIt() throws {
    let settings = try decoded(
      #"{"voice":"marin","pauseSyncWhileStopped":true,"loadContextOnFirstCall":false,"#
        + #""notifyResults":false,"confirmHandoffs":false,"prompt":"Hi.","connectsOverTCP":true,"#
        + #""checkUpdatesAutomatically":false,"silenceSeconds":7,"firstWordSeconds":8,"#
        + #""noiseSeconds":9}"#)
    var expected = Settings(
      pauseSyncWhileStopped: true, loadContextOnFirstCall: false,
      notifyResults: false, confirmHandoffs: false, prompt: "Hi.", connectsOverTCP: true,
      checkUpdatesAutomatically: false)
    expected.silenceSeconds = 7
    expected.firstWordSeconds = 8
    expected.noiseSeconds = 9
    #expect(settings == expected)
    #expect(!settings.debugMode)
  }

  @Test func debugModeRoundTrips() throws {
    let on = Settings(debugMode: true)
    #expect(try JSONDecoder().decode(Settings.self, from: JSONEncoder().encode(on)) == on)
  }

  /// The Settings window follows the store: a change is observed where it was read.
  @Test func aChangeIsObserved() throws {
    let store = SettingsStore(file: nil)
    let changed = Flag()
    withObservationTracking {
      _ = store.current.prompt
    } onChange: {
      changed.set()
    }
    store.update { $0.prompt = "Hi." }
    #expect(changed.isSet && store.current.prompt == "Hi.")
  }
}

final class Flag: Sendable {
  private let state = OSAllocatedUnfairLock(initialState: false)
  var isSet: Bool { state.withLock { $0 } }
  func set() { state.withLock { $0 = true } }
}
