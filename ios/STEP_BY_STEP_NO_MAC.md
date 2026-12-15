# Build a DroidDeck IPA when you don’t own a Mac

The app **runs on iPhone**. A Mac (or a cloud Mac) is only needed to **compile** the IPA once.

**Already set up for you:** private repo https://github.com/I-Am-Him-AI/DroidDeck-IPA  
**Download the IPA:** https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases/tag/v0.2.0-jb  
(Actions → Artifacts also has `DroidDeck-ipa` on each successful build.)

Pick **one** path below if you need to rebuild.

---

## Path A — Free cloud Mac (GitHub Actions) [recommended]

GitHub gives you temporary Macs. You push this project, Actions builds `DroidDeck.ipa`, you download it.

### A1. Make a GitHub account / repo

1. Go to https://github.com/signup and create an account (free).
2. Create a new empty repository, e.g. `DroidDeck-iOS` (do **not** add a README if you’ll push an existing project).
3. On your PC (Windows is fine), install Git if needed: https://git-scm.com/downloads

### A2. Put this project on GitHub

In a terminal, from a copy of this project:

```bash
git remote add github https://github.com/YOUR_USER/DroidDeck-iOS.git
git push -u github HEAD:main
```

(Replace `YOUR_USER` with your GitHub username. Use a Personal Access Token as the password if GitHub asks.)

### A3. Run the Mac build

1. Open your repo on github.com.
2. Click the **Actions** tab.
3. Allow Actions if GitHub asks.
4. Open workflow **Build unsigned IPA**.
5. Click **Run workflow** → **Run workflow**.
6. Wait until it finishes (green check). Usually several minutes.

### A4. Download the IPA

1. Click the finished run.
2. Under **Artifacts**, download **DroidDeck-ipa**.
3. Unzip it — inside is `DroidDeck.ipa`.

That IPA is **unsigned** (normal for this free path). Jailbroken phones often install it with **TrollStore**. For App Store–style signing you’d need a paid Apple Developer account later.

### A5. Install on the iPhone

1. Jailbreak / unlock the phone first (Dopamine / RootHide / etc. — use guides for *your* iOS version; this project does not jailbreak for you).
2. Install **TrollStore** (if your device supports it) or your bootstrap’s IPA installer.
3. Share/copy `DroidDeck.ipa` to the phone and install with TrollStore.
4. Open **DroidDeck** → finish Setup → Steam login → sync → download → play (Steam Link path).

### A6. Give it to DroidDeck developers

Send them:

- Link to your GitHub repo (source), and  
- The `DroidDeck.ipa` artifact (optional but helpful)

Say clearly: **jailbreak / TrollStore unsigned build**, not a stock App Store build.

---

## Path B — Rent a Mac in the browser (paid, simpler UI)

If Actions feels hard, rent a Mac for an hour.

1. Sign up for a cloud Mac (examples people use: MacinCloud, MacStadium, Amazon EC2 Mac).
2. Connect with Screen Sharing / their web desktop.
3. On that Mac:
   - Install **Xcode** from the App Store (large download; wait for it).
   - Install Homebrew if needed: https://brew.sh  
   - In Terminal:

```bash
brew install xcodegen
cd /path/to/this/repo/ios
./generate-xcode.sh
open DroidDeckIOS.xcodeproj
```

4. In Xcode:
   - Select the **DroidDeckIOS** target.
   - **Signing & Capabilities** → check **Automatically manage signing**.
   - Team → **Add an Account…** → sign in with any free **Apple ID**.
   - Choose a simulated or “Any iOS Device (arm64)” destination.
5. Menu **Product → Archive**. When the Organizer opens:
   - **Distribute App** → **Development** or **Ad Hoc** → export IPA  
   - Or for TrollStore: **Product → Build**, then locate the `.app` and wrap it (many TrollStore guides show “IPA from .app”).
6. Download the IPA from the cloud Mac to your PC, then to your phone (Path A5).

Free Apple ID builds usually expire in **7 days** unless you use TrollStore / jb re-sign tooling.

---

## Path C — Ask a friend who has a Mac

Send them this repo + `ios/README.md`. They follow Path B steps 3–5 and send you the IPA.

---

## What you still cannot skip

| Need | Why |
| --- | --- |
| Some Mac somewhere (cloud / friend / Actions) | Apple’s compiler for iPhone apps |
| Jailbroken (or TrollStore) iPhone | Stock iOS won’t keep these entitlements / on-device experiments |
| Steam Web API key | Library sync in the app |

---

## Troubleshooting

- **Actions failed: xcodegen / xcodebuild** — open the red job log; re-run once; ensure you pushed the `ios/` folder.
- **TrollStore won’t install** — device/iOS may not support TrollStore; use your jailbreak’s recommended IPA installer, or re-sign with your bootstrap’s tools.
- **Steam login works but 0 games** — set Steam profile “Game details” to Public; check the API key at https://steamcommunity.com/dev/apikey
- **Play doesn’t run Proton on device** — expected for now; use Steam Link until the on-device runtime milestone exists.
