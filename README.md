# DroidDeck iOS (jailbreak funnel)

After someone **jailbreaks / roots** their iPhone, this app is meant to walk them through:

1. **Get the IPA** (TrollStore / Sileo / jb-signed install)  
2. **Sign in** (Steam OpenID + Web API key)  
3. **Sync library** (owned Steam games)  
4. **Download** (local install record + assets pipeline)  
5. **Play** (Steam Link / `steam://` today; jb on-device Proton later)

GPL-3.0 community fork path for [DroidDeck](https://github.com/Droid-Deck/DroidDeck). This app does **not** jailbreak the phone.

## What is real vs not yet

| Step | Status |
| --- | --- |
| Setup wizard (jb check → IPA URL → Steam) | Yes |
| Steam OpenID sign-in | Yes |
| Steam library sync via Web API | Yes (needs [API key](https://steamcommunity.com/dev/apikey); library public) |
| Downloads tab + per-game Download | Yes (metadata/install record; not full Steam depots/Proton) |
| Play via Steam Link / `steam://rungameid` | Yes |
| On-device Steam + Proton like Android | **Not yet** (jb gate + JIT probe only) |

## Build IPA (Mac)

```bash
cd ios
brew install xcodegen
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

Sign with a **jailbreak-capable** toolchain so `DroidDeckIOS.entitlements` stick, then install. Point the in-app IPA URL at your release asset when you host one.

## User flow in the app

1. Complete **Setup**  
2. **Library** → sync (toolbar refresh)  
3. Open a game → **Download** → watch **Downloads**  
4. **Play** → Steam Link (working) or arm jb experimental path  

## License

GPL-3.0. Not affiliated with Valve or Apple.
