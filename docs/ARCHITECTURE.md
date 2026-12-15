# DroidDeck on iOS — architecture reality

## Goal people ask for

“Exactly like DroidDeck, but an IPA I can sideload.”

## What Android DroidDeck is

1. Kotlin Android shell  
2. proot Linux userland  
3. Valve ARM64 Steam client  
4. ARM64 Proton + FEX (JIT) for Windows games  
5. Vulkan via Turnip/KGSL on Adreno  

## What a normal sideloaded IPA can be

A SwiftUI (or UIKit) app with the same **launcher UX**, plus optional **streaming** to a host that runs the real stack (PC, Steam Deck, or Android DroidDeck).

It **cannot** embed the Android runtime by converting the APK, and stock iOS will not allow FEX JIT + nested Steam/Proton the way Android does.

## This repo’s slice

| Layer | Status |
| --- | --- |
| Library / game detail / more / settings | Implemented (SwiftUI) |
| Session menu chrome | Demo overlay |
| On-device Proton games | Impossible on stock iOS |
| Steam Link handoff | Linked from Play |

Jailbreak-only research still needs a full Metal graphics stack rewrite and is outside normal sideload distribution.
