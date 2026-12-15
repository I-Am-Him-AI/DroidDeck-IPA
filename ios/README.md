# DroidDeck iOS — dual IPA

## Remote (Swift)

```bash
brew install xcodegen
./generate-xcode.sh
# Scheme: DroidDeckRemote
```

| | |
| --- | --- |
| Bundle ID | `app.droiddeck.ios.remote` |
| URL scheme | `droiddeck-remote://` |
| Entitlements | `Entitlements-Remote.plist` |

## Native (embedded Madeira)

```bash
./packaging/embed-madeira-native.sh ./build
# → build/DroidDeck-Native.ipa
```

| | |
| --- | --- |
| Bundle ID | `app.droiddeck.ios.native` |
| Runtime | Madeira FEX + Wine + Metal (pinned in `vendor/MADEIRA_PIN.txt`) |
| Install | TrollStore — keep JIT/Memory appexes |

See `NATIVE_MADEIRA.md` and `vendor/NOTICE-MADEIRA.md`.
