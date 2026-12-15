# Packaging — two IPAs

| Artifact | Install path | Entitlements |
| --- | --- | --- |
| `DroidDeck-Remote.ipa` | AltStore / Sideloadly / similar | `Entitlements-Remote.plist` (`get-task-allow` only) |
| `DroidDeck-Native.ipa` | TrollStore / jb toolchain | `DroidDeckIOS.entitlements` (dynamic-codesigning, etc.) |

## CI

`.github/workflows/build-ipa.yml` builds both schemes unsigned and uploads:

- `DroidDeck-Remote-ipa`
- `DroidDeck-Native-ipa`

Re-sign Native with your jb/TrollStore pipeline before install. Remote can use a normal free-dev or AltStore signing flow.

## Manual

```bash
cd ios && ./generate-xcode.sh
xcodebuild -project DroidDeckIOS.xcodeproj -scheme DroidDeckRemote ...
xcodebuild -project DroidDeckIOS.xcodeproj -scheme DroidDeckNative ...
```

Do **not** ship jailbreak exploits in either app.
