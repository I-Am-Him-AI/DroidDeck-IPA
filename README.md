# DroidDeck iOS

Two separate IPAs — pick one:

| IPA | Device | What Play does |
| --- | --- | --- |
| **DroidDeck Remote** | Sideload (AltStore / Sideloadly) | Steam Link / Moonlight / Xbox Cloud |
| **DroidDeck Native** | Rooted / TrollStore | Opens **iDeck** (Steam) or **Madeira** (other stores) on-device |

## DroidDeck Remote (sideload)

1. Install `DroidDeck-Remote.ipa`
2. Install Steam Link + Moonlight from the App Store
3. Sign in → Library → Play → stream from your PC (or Xbox Cloud)

## DroidDeck Native (rooted)

1. Jailbreak or use a TrollStore-capable device
2. Install `DroidDeck-Native.ipa` with **TrollStore**
3. Install **[iDeck](https://github.com/kuscholar/iDeck/releases)** and/or **[Madeira](https://github.com/willfaust/Madeira/releases)**
4. Enable **JIT** (StikDebug)
5. Library → Play → on-device handoff

Guide: [`ios/NATIVE_MADEIRA.md`](ios/NATIVE_MADEIRA.md)

## Build

```bash
cd ios
brew install xcodegen
./generate-xcode.sh
# Schemes: DroidDeckRemote | DroidDeckNative
```

GitHub Actions packages both unsigned IPAs on every `ios/**` push.

## License

GPL-3.0. Madeira/iDeck are separate GPL projects.
