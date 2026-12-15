# DroidDeck iOS — sideload app

SwiftUI iPhone app. Build on a Mac, export an IPA, install with AltStore / Sideloadly.

## Generate Xcode project

```bash
brew install xcodegen
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

Or: Xcode → New → App → add every file under `DroidDeckIOS/`, bundle id `app.droiddeck.ios`.

## Export IPA

1. Set Team (Signing & Capabilities)  
2. Product → Archive  
3. Distribute App → Development or Ad Hoc  
4. Optional CLI after GUI signing works once (edit `ExportOptions.plist` `teamID`):

```bash
xcodebuild -scheme DroidDeckIOS -configuration Release \
  -archivePath build/DroidDeckIOS.xcarchive archive
xcodebuild -exportArchive \
  -archivePath build/DroidDeckIOS.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/ipa
```

## What “Play” does

Opens the capability sheet: on-device Proton is unavailable; Steam Link is the working play path on iPhone.
