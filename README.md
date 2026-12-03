# Handheld for Hermes Agent

**A private, native iPhone app for [Hermes Agent](https://hermes-agent.nousresearch.com), the AI agent that runs on your own computer.**

Give it work, watch every step, approve what it does, and keep its results on live boards, from anywhere. No account, no analytics, no server that can read your data.

![Handheld](docs/pro-screens.png)

## Why it exists

An agent that works on your computer for an hour is only useful if you find out when it finishes, can answer when it asks, and can find the result later. In a mobile browser, iOS suspends the page, alerts stop and results get lost in the chat history.

## How it fits together

```mermaid
flowchart LR
    subgraph phone [iPhone]
        App[Handheld app]
        NSE[Alert unlocker]
    end
    subgraph computer [Your computer]
        Hermes[Hermes gateway]
        Plugin[handheld-push plugin]
        Files[(Boards and settings)]
    end
    App <-- "HTTPS + WebSocket over Tailscale" --> Hermes
    Hermes --> Plugin
    Hermes --> Files
    Plugin -- "AES-256-GCM, locked" --> Relay[Relay: no storage, no logs]
    Relay --> Apple[Apple push]
    Apple -- "still locked" --> NSE
```

The app talks only to your Hermes. Alerts are encrypted by your computer and opened on your phone; the relay and Apple carry something they can't read. [Architecture](docs/ARCHITECTURE.md) · [Threat model](docs/THREAT_MODEL.md) · [Privacy](docs/PRIVACY.md)

## How the hard parts work

| Part | How | Where |
|---|---|---|
| Connection | Sequence-numbered replay after a drop, a full snapshot when replay is cut short, heartbeat, backoff with jitter | [Socket](HandheldKit/Sources/HandheldKit/Socket.swift), [Transcript](HandheldKit/Sources/HandheldKit/Transcript.swift) |
| Sending | Outbox on disk, ids fixed at creation, one message at a time, de-duplicated by Hermes | [ChatStore](App/Model/ChatStore.swift) |
| Alerts | Encrypted end to end and padded. The relay is stateless: the address a phone gets is its own push token, encrypted | [relay](relay/core.mjs), [Alerts](HandheldKit/Sources/HandheldKit/Alerts.swift) |
| Pairing | The QR code holds a one-time PKCE code that lasts two minutes, never a password | [pair.py](bridge/handheld-push/pair.py), [Pairing](HandheldKit/Sources/HandheldKit/Pairing.swift) |
| Live work | Gateway events become steps, plans, helpers and thoughts in one value type, fuzzed with random events | [Transcript](HandheldKit/Sources/HandheldKit/Transcript.swift), [Work](HandheldKit/Sources/HandheldKit/Work.swift) |
| Shared data | One writer per file. Edits are laid over a board by row | [phone.py](bridge/handheld-push/phone.py), [Board](HandheldKit/Sources/HandheldKit/Board.swift) |
| Board rules | Written in Swift and Python, kept the same by one set of test cases | [Watch.swift](HandheldKit/Sources/HandheldKit/Watch.swift), [watch.py](bridge/handheld-push/watch.py), [vectors](bridge/tests/watch_vectors.json) |
| Privacy | A check that fails the build if tracking, logging or an unknown address appears | [privacy-check](tools/privacy-check.sh), [PrivacyView](App/Views/Settings/PrivacyView.swift) |
| Speed | A 1,500-row board went from 1.4 s on the main thread to 37 ms off it. The tests hold it there | [SpeedTests](HandheldKit/Tests/HandheldKitTests/SpeedTests.swift) |

## What's in here

- **`App/`** SwiftUI, iOS 26+, Swift 6 strict concurrency, no third-party code. Widgets, Live Activity, Siri and Shortcuts, share sheet, StoreKit 2.
- **`HandheldKit/`** the logic, as a package with no user interface.
- **`bridge/`** the Hermes plugin (Python, standard library): durable alerts, board rules, and the `hermes handheld` setup command.
- **`relay/`** the alert relay (about 110 lines, no dependencies). Runs on Cloudflare Workers or any Node host.

## Checks

```
tools/privacy-check.sh     nothing can track, log or phone home
tools/test.sh              logic and plugin tests
node --test relay/*.test.mjs         relay tests
tools/storetest.sh         purchase tests against Apple's simulated store
tools/uitest.sh            UI flows, random taps and Apple's accessibility audit
tools/build.sh             the app, with no warnings
```

The logic tests also run end to end against a throwaway Hermes gateway when `HANDHELD_LAB` points at one.

**Not covered by automation:** camera, Face ID, real push delivery, widgets on a Lock Screen, and Windows or Linux hosts. See [testing notes](docs/ARCHITECTURE.md#testing).

[Set it up or build it](docs/SETUP.md) · [Contribute](CONTRIBUTING.md) · [Report a security problem](SECURITY.md)

## License

[Mozilla Public License 2.0](LICENSE): use it, read it, change it, and publish your changes to these files if you distribute them. The name and icon are [not included](TRADEMARKS.md). Pro in the App Store version pays for the work and the relay; building it yourself is free.

Made by [Alemam Alrefaei](https://github.com/alemam-alrefaei). Handheld is independent and not affiliated with Nous Research.
