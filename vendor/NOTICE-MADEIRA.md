# Embedded runtime notice

**DroidDeck Native** redistributes the [Madeira](https://github.com/willfaust/Madeira) iOS PC-game runtime (FEX-Emu, Wine, DXMT/Metal, Madeira Dock / Steam path) under **GPL-3.0-or-later**, including Madeira’s Converter Exception where applicable.

- Upstream project: https://github.com/willfaust/Madeira  
- Pinned release: see `vendor/MADEIRA_PIN.txt`  
- Corresponding source: the Madeira tag named in that pin (and its submodules)  
- Full third-party notices ship inside the Native IPA under `licenses/` and `legal/`

You do **not** install Madeira or iDeck as separate apps. Install **DroidDeck Native**, enable JIT in-app, then install/play games inside it.

**DroidDeck Remote** does not embed this runtime; it only streams via Steam Link / Moonlight / Xbox Cloud.
