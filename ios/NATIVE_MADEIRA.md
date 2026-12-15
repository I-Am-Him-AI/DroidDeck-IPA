# Native IPA — Madeira / iDeck

**DroidDeck Native** is the rooted/TrollStore IPA. It does **not** stream. It hands off to:

| Project | What it is |
| --- | --- |
| [Madeira](https://github.com/willfaust/Madeira) | FEX-Emu + Wine + DXMT/Metal — Windows PC games on iOS |
| [iDeck](https://github.com/kuscholar/iDeck) | Steam Big Picture UI on Madeira |

Those runtimes are separate GPL IPAs. This repo does not vendor Wine/FEX binaries.

## Setup

1. Jailbreak or TrollStore-capable device.  
2. Install **DroidDeck-Native.ipa** with TrollStore.  
3. Install [iDeck](https://github.com/kuscholar/iDeck/releases) and/or [Madeira](https://github.com/willfaust/Madeira/releases).  
4. Enable **JIT** (StikDebug / StikJIT).  
5. Open DroidDeck Native → Native tab → confirm detection → Library → Play.

Steam titles prefer iDeck (`madeira-steamui://`). Other storefronts open Madeira (`madeira://`).

## Sideload / remote

Use **DroidDeck Remote** instead — Steam Link / Moonlight / Xbox Cloud. Do not expect Native IPA remote buttons; they are not in that build.

## Requirements (upstream)

- Madeira may require a recent iOS — check their README.  
- JIT is required for FEX.  
- Game support is experimental.

## Licensing

Madeira and iDeck are **GPL-3.0-or-later**. DroidDeck iOS remains GPL-3.0 and only links out to them.
