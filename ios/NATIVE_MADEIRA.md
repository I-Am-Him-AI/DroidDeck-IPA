# DroidDeck Native — embedded Madeira

Release **DroidDeck-Native.ipa** is Madeira’s FEX + Wine + DXMT/Metal stack, rebranded and packaged so you only install DroidDeck Native (plus games). No separate Madeira or iDeck app.

## How the IPA is built

```bash
ios/packaging/embed-madeira-native.sh ios/build
```

That script downloads the pinned Madeira IPA from `vendor/MADEIRA_PIN.txt`, rewrites bundle id / display name to DroidDeck Native, keeps the JIT + Memory app extensions, and zips `DroidDeck-Native.ipa`.

## On device

1. TrollStore (or jb-signed) install of **DroidDeck-Native.ipa** — keep app extensions when asked.  
2. Enable **JIT** in-app.  
3. Use the in-app library for Steam and other stores, or copy a Windows game folder into the app’s Files container (`wine/drive_c`).  
4. Play.

## Source / license

Corresponding source for the embedded runtime is the Madeira tag in `vendor/MADEIRA_PIN.txt`:  
https://github.com/willfaust/Madeira  

GPL-3.0-or-later. See `vendor/NOTICE-MADEIRA.md` and `licenses/` / `legal/` inside the IPA.

## Remote IPA

Streaming without the embedded runtime: install **DroidDeck Remote** instead.
