# Usage-provider contract

Providers conform to `UsageProviding`. They receive no credentials from the UI and return a typed `UsageSnapshot`, or a typed `UsageProviderError`. A provider may use an official, user-authorized API in the future; it must keep secrets in Keychain and never log authorization headers.

The local provider accepts an optional app-owned file at:

`~/Library/Application Support/ClaudeBar/usage.json`

This is a handoff contract for an approved integration, not a manual-entry feature. The JSON is a `UsageSnapshot` encoded with ISO-8601 dates. Invalid or stale data is surfaced as unavailable.
