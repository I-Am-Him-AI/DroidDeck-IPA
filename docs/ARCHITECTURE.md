# Funnel architecture (jailbreak iOS)

## Product promise for this milestone

Rooted/jailbroken phone → install IPA → log into Steam → see games → download → play.

## Implementation

- **OnboardingFlowView** — jb gate, IPA URL, Steam OpenID + API key  
- **AccountStore + SteamAPI** — OpenID (`droiddeck://`), GetOwnedGames / GetPlayerSummaries  
- **DownloadManager** — queue, progress, install markers (depot/Proton payload not packaged yet)  
- **Play** — `steam://rungameid/{appid}` or Steam Link; jb experimental arm for future runtime  

## Still required for Android-parity play

Userspace bootstrap → FEX JIT → Metal/MoltenVK → Steam/Proton session host.

Until then, **Play** is Remote Play / Steam Link class, not on-device Proton.
