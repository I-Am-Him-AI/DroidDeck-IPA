# Why DroidDeck cannot be “converted” from APK to IPA

Upstream: [Droid-Deck/DroidDeck](https://github.com/Droid-Deck/DroidDeck) (GPL-3.0), release **0.8.0085**.

## What the Android app actually is

DroidDeck is not a thin UI wrapper. On device it hosts:

1. A **Kotlin/Android** shell (UI, input, storage, session control)  
2. A **proot Linux userspace**  
3. Valve’s **ARM64 Steam** client (Big Picture / gaming mode)  
4. **ARM64 Proton** + **FEX** for Windows x86/x64 games  
5. **Vulkan** via Turnip/KGSL on Adreno (and experimental paths elsewhere)  
6. Optional desktop (KDE), stores, XR, NPU frame-gen, etc.

The public FAQ on [droid-deck.dev](https://droid-deck.dev/) states there is **no iPhone version**.

## Why APK → IPA tools fail

| Layer | Android | Stock iOS |
| --- | --- | --- |
| App package | APK / ART + `.so` | IPA / Mach-O + SwiftUI/UIKit |
| Nested Linux Steam | proot userland | Sandbox forbids this model |
| x86 games | FEX JIT | No third-party JIT |
| Graphics | Vulkan (Turnip) | Metal only |
| Process tree | Many helpers (already fights Android’s phantom killer) | Far stricter |

Online “APK to IPA converter” sites do not port this stack. At best they produce junk or malware-adjacent sideload packages.

## Maintainer guidance (community)

Permission was given to pursue an iOS effort: check licensing, fork for iOS, optionally PR or ship a separate artifact (as other contributors ship specialized APKs). This repository is that **separate iOS fork starter**, not a binary conversion of `DroidDeck-0.8.0085.apk`.

## Feasible roadmap

1. **Shell IPA** (this repo) — honesty UI + sideload packaging on Mac  
2. **Remote Play companion** — stream from PC / Deck / Android host (Steam Link–class)  
3. **Native Proton on iOS** — blocked on stock devices without major Apple policy / platform changes (or a jailbreak-only research path that still needs a Metal graphics rewrite)

## License note

Any redistributed binary must comply with **GPL-3.0**: ship corresponding source, preserve notices, and keep Valve / Apple trademarks accurate (no false affiliation).
