# Threat model

What is protected: conversations, files and commands on the person's computer; the ability to run commands there; and the fact of what they're doing.

| Threat | What stops it | What's left |
|---|---|---|
| Someone on the network | TLS; plain HTTP refused except to the local machine or a private address | Plain HTTP on a private address is readable on that network; Tailscale is the default for this reason |
| The relay operator, or someone who breaks in | Contents encrypted end to end; nothing stored or logged | Can see that an alert was sent, when, to which push token and from which IP address, while it passes; with the relay's keys, could send junk alerts to a phone whose token they know. There is no list of tokens to steal, and the keys can be replaced |
| Apple | Same encryption | Sees that a notification was delivered, as with every app |
| Someone who photographs the pairing code | Single use, two minutes, bound to a secret | Within two minutes, if they're faster than the owner. `hermes dashboard password` ends every sign-in |
| A malicious pairing link | Shows the computer's name and asks first; HTTPS only | The person could agree anyway |
| A web page opening the setup page on the computer | Loopback only, unguessable path, `Host` checked, no framing | None known |
| A prompt-injected agent writing a hostile board | Web links only; buttons show the exact message and ask; no HTML or scripts are run | Misleading text on a board |
| A stolen, unlocked phone | Optional Face ID with a full-screen cover; approvals need device authentication | An unlocked phone without Face ID on |
| A stolen, locked phone | iOS data protection; device-only Keychain; previews can be hidden | Data is readable after first unlock by someone who breaks iOS |
| An iCloud or Finder backup | Caches excluded, secrets device-only | Ordinary settings |
| Two clients refreshing the sign-in at once | Single-flight; the share sheet gets a token it can't renew | None known |
| Spreadsheet formulas in an export | Neutralised | None known |
| Something on the same computer, as the same user | Files readable only by that user | It can already read Hermes itself |
| A supply-chain attack | No third-party packages in the app, plugin or relay | Xcode, Python, Node, and Hermes's own dependencies (the plugin uses Hermes's `cryptography`) |

**Out of scope:** a compromised iPhone or computer, Hermes's own security, and Tailscale's.

Found something? See [SECURITY.md](../SECURITY.md).
