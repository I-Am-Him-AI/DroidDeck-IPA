# Native on-device play (Madeira / iDeck)

DroidDeck iOS keeps **Remote Play** for sideload. For **native** Windows games on the phone, we hand off to the stacks the DroidDeck community pointed at:

| Project | What it is |
| --- | --- |
| [Madeira](https://github.com/willfaust/Madeira) | FEX-Emu + Wine + DXMT/Metal — runs Windows PC games on iOS |
| [iDeck](https://github.com/kuscholar/iDeck) | DroidDeck-inspired Steam Big Picture UI on top of Madeira |

Those runtimes are large GPL projects with their own IPAs. This repo does **not** vendor Wine/FEX binaries (hundreds of MB + Mac toolchains). Instead:

1. Keep using DroidDeck for library / multi-store / remote play  
2. On a **rooted / TrollStore** phone, install Madeira and/or iDeck  
3. In DroidDeck: **More → Native Play** or Play → **Play natively**

## Rooted setup

1. Jailbreak (or TrollStore-capable device).  
2. Install [iDeck release IPA](https://github.com/kuscholar/iDeck/releases) and/or [Madeira release IPA](https://github.com/willfaust/Madeira/releases) with **TrollStore** (preferred for persistent signing).  
3. Enable **JIT** (StikDebug / StikJIT — Madeira/iDeck docs).  
4. Open DroidDeck → Native Play → confirm Madeira/iDeck detected → Open.  
5. Or Library → game → Play → **Play natively**.

## Requirements (from upstream)

- Madeira targets **iOS 26+** today; check their README.  
- JIT is required for FEX.  
- Game support is experimental — see Madeira Discord / issues.

## Licensing

Madeira and iDeck are **GPL-3.0-or-later**. Respect their licenses when redistributing their IPAs. DroidDeck iOS remains GPL-3.0 and only links out to them.
