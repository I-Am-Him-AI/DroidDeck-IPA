# Packaging

| Artifact | How | Size (approx) |
| --- | --- | --- |
| `DroidDeck-Remote.ipa` | Xcode scheme `DroidDeckRemote` | ~0.5 MB |
| `DroidDeck-Native.ipa` | `embed-madeira-native.sh` (Madeira runtime) | ~180 MB |

## Native embed

```bash
./packaging/embed-madeira-native.sh ./build
```

Requires network once to fetch the pinned Madeira release. Re-sign with TrollStore / your jb pipeline before install. Keep `*.appex` extensions (JIT + Memory).

## CI

`.github/workflows/build-ipa.yml` builds Remote and embeds Native on every relevant push.
