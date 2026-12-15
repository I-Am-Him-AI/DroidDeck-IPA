# DroidDeck iOS

Two modes in one IPA:

| Mode | Who | What |
| --- | --- | --- |
| **Remote Play** | Sideload OK | Steam Link / Moonlight / Xbox Cloud — PC (or cloud) runs the game |
| **Native Play** | Jailbreak / TrollStore | Opens [Madeira](https://github.com/willfaust/Madeira) or [iDeck](https://github.com/kuscholar/iDeck) (FEX + Wine + Metal on device) |

## Remote

1. Sideload this IPA + Steam Link + Moonlight  
2. Library → any store → **Play** → remote  

## Native (rooted)

1. Root / TrollStore  
2. Install [iDeck](https://github.com/kuscholar/iDeck/releases) and/or [Madeira](https://github.com/willfaust/Madeira/releases)  
3. Enable JIT (StikDebug)  
4. DroidDeck → **More → Native Play** or Play → **Play natively**  

Details: [`ios/NATIVE_MADEIRA.md`](ios/NATIVE_MADEIRA.md)

## IPA

[v0.8.0-native-bridge](https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases/tag/v0.8.0-native-bridge)

We do **not** bundle Madeira’s Wine/FEX binaries here (huge separate GPL build). This app keeps the multi-store launcher + remote play and hands off to Madeira/iDeck for native EXE play.

## License

GPL-3.0. Madeira/iDeck keep their own GPL licenses.
