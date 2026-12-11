import Foundation
import Testing

@testable import BridgeCore

/// A codex release against what LiveBridge needs at launch, for `scripts/codex-watch.sh`, which
/// sets `CODEX_WATCH_BINARY` to the codex it installed and `CODEX_HOME` to an empty folder, so
/// that codex is signed out. Without the variable these tests do not run.
@Suite(.enabled(if: ProcessInfo.processInfo.environment["CODEX_WATCH_BINARY"] != nil))
struct CodexWatchTests {
  let codex = URL(filePath: ProcessInfo.processInfo.environment["CODEX_WATCH_BINARY"] ?? "/")
  /// The codex folder first, then this process's `PATH`, which holds the `node` an npm codex runs on.
  var searchPath: [String] {
    [codex.deletingLastPathComponent().path]
      + (ProcessInfo.processInfo.environment["PATH"] ?? "").split(separator: ":").map(String.init)
  }

  /// `codex features list` reads, and still names the features the voice keeps on.
  @Test func theFeaturesListReads() async throws {
    let listed = try #require(
      try await CodexLaunch.run(
        codex, ["features", "list"], searchPath: searchPath, timeout: .seconds(30)))
    #expect(listed.status == 0)
    let present = try CodexLaunch.presentFeatures(featuresListOutput: listed.output)
    #expect(CodexLaunch.allowed.isSubset(of: present))
  }

  /// The app-server starts with every other feature turned off and the `-c` pins, answers
  /// `initialize` with the experimental API and `account/read`: signed out, the launch stops there.
  @Test func itLaunchesAsTheAppStartsIt() async throws {
    let cwd = try temporaryDirectory()
    await #expect(throws: CodexProblem.notLoggedIn) {
      _ = try await CodexLaunch.launch(codex: codex, cwd: cwd, searchPath: searchPath)
    }
  }
}
