# DroidDeck iOS (jailbreak-only)

Community **jailbreak / privileged-install** fork starter for [DroidDeck](https://github.com/Droid-Deck/DroidDeck) (GPL-3.0). Maintainer permission was given to pursue an iOS fork.

**This does not jailbreak your iPhone.** It is an app meant to run *after* the device is already unlocked (Dopamine / RootHide / similar) or installed with TrollStore-class privileges.

## What works in this milestone

| Piece | Status |
| --- | --- |
| DroidDeck-style launcher (Library / Desktop / More) | Yes |
| Jailbreak detection + signal list | Yes |
| JIT / RWX `mmap` probe | Yes |
| Entitlements for jb signing (`dynamic-codesigning`, etc.) | Yes |
| Debian stub for Sileo-style packaging | Stub |
| Linux userspace / FEX / Proton / Steam on-device | **Not yet** |

Stock (non-jb) installs can still open the launcher and use **Steam Link** as a fallback.

## Why jailbreak first

On stock iOS, FEX-style x86 translation cannot get writable+executable memory. Jailbreak (or equivalent) is the first door. After that you still need userspace, a translator, Metal graphics, then Steam/Proton — huge work, done one milestone at a time.

## Build (Mac + Xcode)

```bash
cd ios
brew install xcodegen
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

Sign with a **jailbreak-capable** pipeline so entitlements in `ios/DroidDeckIOS/DroidDeckIOS.entitlements` survive. Then install via TrollStore or a `.deb` (see `ios/packaging/`).

In the app: **More → Jailbreak** → confirm detection and JIT probe.

## Layout

```
ios/DroidDeckIOS/     SwiftUI app + jb probe
ios/packaging/        jb package notes + debian control stub
docs/ARCHITECTURE.md  milestone map
```

## License

GPL-3.0. Not affiliated with Valve or Apple. Steam/Proton are Valve trademarks.
