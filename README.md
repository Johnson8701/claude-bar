# Claude Bar

A native SwiftUI menu-bar monitor for Claude plan usage. Open `Package.swift` in Xcode (File → Open) and run the **ClaudeBar** scheme. The app is an agent-style accessory application: it has no Dock icon and provides a compact MenuBarExtra plus Settings scene.

To inspect the full interface without a provider, add `--preview` under **Run → Arguments Passed On Launch** in Xcode, or run `swift run ClaudeBar --preview` from Terminal. This intentionally displays an orange **Preview data** banner and `Demo` in the menu bar. It uses generated values only, never sends a request or stores credentials, and must not be used to compare against actual Claude usage.

## Data source research

There is currently no documented public Anthropic API for retrieving a Claude Pro / Max subscription's remaining session or weekly quota. Anthropic's documented API usage is usage metering for API billing, which is separate from Claude App subscription limits. Claude Code can authenticate with a Claude App subscription, but its credential material is intentionally protected and must not be copied or reused by another app.

The installed Claude desktop client contains usage-limit UI strings and an authenticated IndexedDB cache, but that cache is an implementation detail rather than a supported integration contract. Reading it would be brittle and accessing its session tokens would weaken the user's security boundary. Accordingly, Claude Bar deliberately does **not** extract browser cookies, Keychain items, or private tokens, and it performs no screen scraping.

`UsageProviding` is the replacement point for an approved future Anthropic endpoint. The shipping `LocalUsageSnapshotProvider` watches only a documented, app-owned JSON handoff location (`~/Library/Application Support/ClaudeBar/usage.json`), suitable for a future signed companion/integration. It never asks the user to type percentages. Until a supported source provides a snapshot, the interface clearly says that usage is unavailable rather than inventing data. `PreviewUsageProvider` supplies sample data exclusively for SwiftUI previews and tests.

See [Claude Code setup](https://docs.anthropic.com/en/docs/claude-code/getting-started) for the supported Claude App authentication model.
