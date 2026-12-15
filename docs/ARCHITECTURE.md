# Dual-IPA architecture

## Products

| Build | Flavor | Install | Play path |
| --- | --- | --- | --- |
| DroidDeck Remote | `remote` | Sideload | Steam Link / Moonlight / Xbox Cloud |
| DroidDeck Native | embedded Madeira | TrollStore / jb | In-process FEX + Wine + Metal (no other apps) |

Remote is the XcodeGen `DroidDeckRemote` SwiftUI app. Native release IPAs are produced by `ios/packaging/embed-madeira-native.sh` from the pinned Madeira release (`vendor/MADEIRA_PIN.txt`).

## Not rebuilt here

Compiling Wine/FEX from source (hours + toolchains) stays upstream in Madeira. We redistribute their release IPA under GPL with DroidDeck branding and bundle id.
