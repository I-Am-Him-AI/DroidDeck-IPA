# Jailbreak-only architecture

## Decision

Target **already jailbroken / privileged** iPhones first. Stock App Store / free sideload cannot host DroidDeck’s on-device stack.

## Milestone map

1. **Launcher + jb gate + JIT probe** (this repo now)  
2. **Userspace bootstrap** under rootless paths (`/var/jb/...`)  
3. **JIT translator** (FEX-class or equivalent) once RWX is stable  
4. **Graphics** — Vulkan games via MoltenVK or a custom Metal compositor  
5. **Steam + Proton session** — only after 2–4  

## Entitlements

See `ios/DroidDeckIOS/DroidDeckIOS.entitlements`. Critical for later translation work: `dynamic-codesigning` and related debugger / no-sandbox keys. These are for jb toolchains, not App Store distribution.

## What we will not ship

- Jailbreak exploits or “tap to jailbreak” flows  
- Fake claims that Proton already runs  
- APK→IPA converters  

## Upstream

Android reference: [Droid-Deck/DroidDeck](https://github.com/Droid-Deck/DroidDeck) `0.8.0085`, GPL-3.0.
