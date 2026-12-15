# DroidDeck iOS

Community **iOS fork starter** for [DroidDeck](https://github.com/Droid-Deck/DroidDeck) (SteamOS-style PC gaming on Android). Maintainers cleared an iOS effort under **GPL-3.0**; this repo is that separate fork path — **not** an APK→IPA conversion.

## Straight answer

**You cannot turn `DroidDeck-0.8.0085.apk` into a working IPA.** DroidDeck runs Linux Steam, Proton, FEX, and Vulkan inside an Android host. Stock iPhone cannot host that stack. Official site FAQ: no iPhone version.

What this repo ships instead:

| Piece | What it is |
| --- | --- |
| **Web hub** | Explains blockers, roadmap, and Mac IPA steps |
| **`ios/DroidDeckIOS`** | SwiftUI shell you archive into a sideloaded IPA on a Mac |
| **`docs/ARCHITECTURE.md`** | Why native Proton on iOS is blocked |

## Run the hub locally

```bash
npm install
npm run dev
```

Open the printed `127.0.0.1` URL (port **4317**).

## Build the IPA (Mac + Xcode)

See [`ios/README.md`](ios/README.md). Short version:

```bash
cd ios
./generate-xcode.sh   # needs: brew install xcodegen
open DroidDeckIOS.xcodeproj
# Signing → Team → Product → Archive → export IPA → AltStore / Sideloadly
```

## Upstream

- Source: https://github.com/Droid-Deck/DroidDeck  
- Release targeted: [0.8.0085](https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085)  
- Site: https://droid-deck.dev/  
- License: [GPL-3.0](LICENSE)

Steam, Proton, and related marks belong to Valve. This project is not affiliated with Valve or Apple.

## Next realistic slice

Phase 2 is a **Remote Play / Steam Link–class companion**, not on-device Proton. Native Steam+Proton on stock iOS remains blocked (JIT, sandbox, Metal vs Vulkan, process model).
