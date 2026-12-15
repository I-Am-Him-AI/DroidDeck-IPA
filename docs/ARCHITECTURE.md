# Dual-IPA architecture

## Products

| Build | Flavor (`DDAppFlavor`) | Install | Play path |
| --- | --- | --- | --- |
| DroidDeck Remote | `remote` | Sideload | Steam Link / Moonlight / Xbox Cloud |
| DroidDeck Native | `native` | TrollStore / jb | iDeck / Madeira URL handoff |

Shared SwiftUI sources; XcodeGen targets `DroidDeckRemote` and `DroidDeckNative` with separate Info plists, entitlements, and bundle IDs.

## Shared pieces

- **OnboardingFlowView** — flavor-specific gate, IPA URL, Steam OpenID + API key  
- **AccountStore + SteamAPI** — OpenID (`droiddeck-remote://` / `droiddeck-native://`), GetOwnedGames  
- **Library / stores** — Android-parity store list; Play sheet gated by `AppFlavor.current`  
- **NativeRuntimeBridge** — Madeira / iDeck detection (Native IPA only)  

## Not in this repo

Embedded FEX/Wine/Proton binaries. Native play is a handoff to Madeira/iDeck IPAs.
