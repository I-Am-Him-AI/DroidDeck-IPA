# DroidDeck iOS

Two separate IPAs:

| IPA | Install with | What you need | Play |
| --- | --- | --- | --- |
| **DroidDeck Remote** | AltStore / Sideloadly | Steam Link + Moonlight (App Store) + PC | Streams from PC / Xbox Cloud |
| **DroidDeck Native** | TrollStore / jb | **Only this IPA + games** | On-device via **embedded Madeira** (FEX + Wine + Metal) |

## DroidDeck Native (rooted) — no Madeira/iDeck apps

The Native IPA **embeds** [Madeira](https://github.com/willfaust/Madeira)’s PC-game runtime. You do **not** install Madeira or iDeck separately.

1. Install `DroidDeck-Native.ipa` (TrollStore recommended)
2. Open the app → enable **JIT** (built-in helper)
3. Sign in / add games **inside** the app (Steam, GOG, Epic, EA, itch, or Windows folders in Files)
4. Play on the phone

Pinned Madeira release: `vendor/MADEIRA_PIN.txt` · Notices: `vendor/NOTICE-MADEIRA.md`

## DroidDeck Remote (sideload)

1. Install `DroidDeck-Remote.ipa`
2. Install Steam Link + Moonlight
3. Library → Play → stream

## Download

[v0.9.1-dual-ipa](https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases/tag/v0.9.1-dual-ipa)

## Build

```bash
cd ios
# Remote (SwiftUI sideload app)
brew install xcodegen && ./generate-xcode.sh
# Native (embed Madeira runtime into DroidDeck-Native.ipa)
./packaging/embed-madeira-native.sh ./build
```

## License

DroidDeck iOS: GPL-3.0.  
Embedded Native runtime: Madeira **GPL-3.0-or-later** (and its third-party notices inside the IPA).
