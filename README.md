# DroidDeck iOS

A **sideloadable iOS app** that mirrors DroidDeck’s launcher (library, game pages, session chrome, stores/settings). Built from scratch in SwiftUI for iPhone — **not** a website, and **not** a conversion of the Android APK.

Upstream Android app: [Droid-Deck/DroidDeck](https://github.com/Droid-Deck/DroidDeck) (GPL-3.0), release [0.8.0085](https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085). Maintainers cleared a community iOS fork.

## Can it be exactly like Android DroidDeck?

**The launcher UX — yes, that’s what this IPA is for.**  
**On-device Steam + Proton + Windows games — no, not on stock iOS.**

Android DroidDeck runs Linux Steam inside proot, then Proton/FEX with Vulkan. Stock iPhone IPAs (including AltStore / Sideloadly sideloads) cannot do that: no nested Linux Steam session, no FEX JIT, Metal instead of Vulkan. Official FAQ: no iPhone version.

So this project ships the closest honest product people can sideload today:

- DroidDeck-style **Library / Desktop / More** app
- **Play** explains the platform limit and opens **Steam Link** (stream from a PC, Deck, or Android DroidDeck host)
- Session overlay demo (performance / touch controls chrome)

## Build the IPA (Mac required)

Apple only signs iOS apps on macOS with Xcode. This Linux agent cannot emit a finished `.ipa` file.

```bash
cd ios
brew install xcodegen          # once
chmod +x generate-xcode.sh
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

1. **Signing & Capabilities** → your Apple Team  
2. Destination: **Any iOS Device (arm64)**  
3. **Product → Archive** → Distribute → Development / Ad Hoc → export IPA  
4. Install with **AltStore**, **Sideloadly**, or Xcode → Devices  

Free Apple IDs need a re-sign about every 7 days.

More detail: [`ios/README.md`](ios/README.md)

## Repo layout

```
ios/DroidDeckIOS/   SwiftUI app sources
ios/project.yml     XcodeGen project
docs/ARCHITECTURE.md
LICENSE             GPL-3.0
```

## License

GPL-3.0. Steam / Proton are Valve trademarks. Not affiliated with Valve or Apple.
