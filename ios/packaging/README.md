# Jailbreak packaging notes

This app is intended for **already jailbroken** (or TrollStore-privileged) devices. It does not include a jailbreak exploit.

## Entitlements

`DroidDeckIOS/DroidDeckIOS.entitlements` requests:

- `dynamic-codesigning` — JIT / RWX (needed later for FEX-class translation)
- `get-task-allow` / debugger-class keys — common on jb tooling builds
- no-sandbox / platform-application — experimental host privileges

Stock Xcode + free Apple ID **will not** grant these for App Store or normal 7-day sideload. Sign with a jailbreak toolchain, ldid, or TrollStore-compatible pipeline on a Mac.

## Typical flow (high level)

1. Build the `.app` with Xcode on a Mac (`generate-xcode.sh` → Archive or Debug device build).
2. Re-sign / inject entitlements with your jb signing method (`ldid`, `ct_bypass`, etc. — use whatever your device’s bootstrap documents).
3. Install via Sileo/Zebra `.deb`, TrollStore, or your bootstrap’s app installer.
4. Open **More → Jailbreak** in the app and confirm JIT probe = RWX succeeded.

## Debian stub

`debian/control` is a starting point for a rootless `iphoneos-arm64` package. Wire your real payload path (`/var/jb/Applications/DroidDeck.app` or equivalent) when you package a release.

Do **not** ship fake “install jailbreak” buttons or exploit payloads in the app.
