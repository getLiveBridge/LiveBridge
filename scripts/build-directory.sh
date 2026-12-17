#!/bin/sh
# Lays out, in a new folder, the plugin that Anthropic's plugin directory lists: the install skill
# alone, as the plugin livebridge-setup, with skills/README.md as its README, the LICENSE and the
# app's icon at .claude-plugin/icon.png, where the directory looks for it. Text and one image only,
# and no dependency on the livebridge mod, so the directory can list it without code to review. The release workflow (.github/workflows/release.yml) commits
# it to the `directory` branch from each release tag.
# Usage: scripts/build-directory.sh VERSION OUT, with VERSION the release's (1.2.3) and OUT absent.
set -eu
version=$1
out=$2
cd "$(dirname "$0")/.."

if [ -e "$out" ]; then
  echo "build-directory.sh: $out already exists" >&2
  exit 1
fi
mkdir -p "$out/.claude-plugin" "$out/skills"
cp -R skills/livebridge-setup "$out/skills/"
cp skills/README.md "$out/README.md"
cp LICENSE "$out/LICENSE"
cp plugin/.claude-plugin/icon.png "$out/.claude-plugin/icon.png"
VERSION=$version node -e '
const manifest = {
  name: "livebridge-setup",
  displayName: "LiveBridge setup",
  version: process.env.VERSION,
  description: "Sets up LiveBridge, a macOS menu bar app for talking to a Claude Code session by " +
    "voice: checks the Mac, then installs the app, codex if it is missing, and the Claude Code mod.",
  author: { name: "getLiveBridge" },
  homepage: "https://getlivebridge.com",
  repository: "https://github.com/getLiveBridge/LiveBridge",
  documentationUrl: "https://github.com/getLiveBridge/LiveBridge#readme",
  supportUrl: "https://github.com/getLiveBridge/LiveBridge/issues",
  privacyPolicyUrl: "https://github.com/getLiveBridge/LiveBridge/blob/main/docs/privacy.md",
  license: "MIT",
  keywords: ["voice", "claude-code", "macos", "setup"],
};
process.stdout.write(JSON.stringify(manifest, null, 2) + "\n");
' >"$out/.claude-plugin/plugin.json"
