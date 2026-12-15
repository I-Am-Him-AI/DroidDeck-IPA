# DroidDeck iOS — jailbreak funnel build

```bash
brew install xcodegen
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

URL scheme: `droiddeck://` (Steam OpenID return).  
Entitlements: `DroidDeckIOS/DroidDeckIOS.entitlements`  
Packaging: `packaging/README.md`

Flow: Setup → Steam login + API key → Library sync → Download → Play (Steam Link).
