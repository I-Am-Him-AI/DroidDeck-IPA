# DroidDeck iOS — dual IPA

```bash
brew install xcodegen
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

| Scheme | Bundle ID | URL scheme | Entitlements |
| --- | --- | --- | --- |
| `DroidDeckRemote` | `app.droiddeck.ios.remote` | `droiddeck-remote://` | Sideload-friendly (`Entitlements-Remote.plist`) |
| `DroidDeckNative` | `app.droiddeck.ios.native` | `droiddeck-native://` | Jailbreak / TrollStore (`DroidDeckIOS.entitlements`) |

Flavor is selected at build time via `DDAppFlavor` in `Info-Remote.plist` / `Info-Native.plist`.

Packaging: `packaging/README.md` · Native runtime: `NATIVE_MADEIRA.md`
