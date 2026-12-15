# DroidDeck iOS (phase 1 shell)

SwiftUI app you build into a sideloaded **IPA** on a Mac. It is **not** a conversion of the Android APK and does **not** run on-device Proton/Steam.

## Requirements

- macOS with Xcode 16+
- Apple ID (free sideload lasts 7 days; paid Developer Program lasts longer)
- Optional: [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Create the Xcode project

```bash
cd ios
chmod +x generate-xcode.sh
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

Without XcodeGen: **File → New → App** in Xcode, bundle id `app.droiddeck.ios`, then add every file under `DroidDeckIOS/`.

## Export an IPA

1. Signing & Capabilities → select your Team  
2. Destination: **Any iOS Device (arm64)**  
3. **Product → Archive**  
4. **Distribute App → Development** (or Ad Hoc) → export IPA  
5. Install with AltStore, Sideloadly, or Xcode → Devices  

CLI sketch (after signing works in the GUI once):

```bash
xcodebuild -scheme DroidDeckIOS \
  -configuration Release \
  -archivePath build/DroidDeckIOS.xcarchive \
  archive

# Edit ExportOptions.plist teamID first
xcodebuild -exportArchive \
  -archivePath build/DroidDeckIOS.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/ipa
```

## What this IPA does

- Explains the iOS fork status  
- Links to Steam Link (realistic play path) and Android 0.8.0085  
- Documents why native DroidDeck cannot run on stock iOS  

## License

GPL-3.0 — same family as [Droid-Deck/DroidDeck](https://github.com/Droid-Deck/DroidDeck).
