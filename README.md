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
| Play **locally on iPhone** (jb/rooted only) | Yes — JIT smoke test + local interactive session |
| Full Windows EXE via FEX/Proton like Android | **Not yet** — next runtime packs |
| Device test steps | [`ios/DEVICE_TEST.md`](ios/DEVICE_TEST.md) |
| Steam Link remote fallback | Yes |

## Build IPA (you don’t need to own a Mac)

**Step-by-step:** [`ios/STEP_BY_STEP_NO_MAC.md`](ios/STEP_BY_STEP_NO_MAC.md)

Short version:

1. Push this repo to **GitHub**
2. Actions → **Build unsigned IPA** → Run workflow
3. Download the **DroidDeck-ipa** artifact
4. Install on a **jailbroken** iPhone with TrollStore (or your jb installer)

Latest prebuilt: [v0.3.1-jb release](https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases/tag/v0.3.1-jb) (`DroidDeck.ipa`).

Or rent/borrow a Mac and use Xcode (same doc, Path B).

## User flow in the app

1. Complete **Setup**  
2. **Library** → sync (toolbar refresh)  
3. Open a game → **Download** → watch **Downloads**  
4. **Play** → Steam Link (working) or arm jb experimental path  

## License

GPL-3.0. Not affiliated with Valve or Apple.
