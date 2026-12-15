export const ANDROID_RELEASE = {
  version: "0.8.0085",
  apkUrl:
    "https://github.com/Droid-Deck/DroidDeck/releases/download/0.8.0085/DroidDeck-0.8.0085.apk",
  releaseUrl: "https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085",
  sourceUrl: "https://github.com/Droid-Deck/DroidDeck",
  siteUrl: "https://droid-deck.dev/",
  license: "GPL-3.0",
} as const;

export const blockers = [
  {
    title: "Different OS, different binaries",
    detail:
      "An APK is Android Dalvik/ART + native .so libraries. An IPA is iOS Mach-O + UIKit/SwiftUI. There is no converter that turns one into the other for a real app.",
  },
  {
    title: "proot Linux userland",
    detail:
      "DroidDeck runs Valve’s ARM64 Steam client inside a Linux userspace on Android. Stock iOS sandboxes forbid spawning that kind of nested Linux runtime for games.",
  },
  {
    title: "FEX needs JIT",
    detail:
      "Windows games go through FEX (x86/x64 → ARM). FEX relies on JIT. Apple blocks writable+executable memory for third-party App Store / sideloaded apps on stock iOS.",
  },
  {
    title: "Vulkan → Metal",
    detail:
      "Graphics go through Turnip/KGSL Vulkan on Adreno. iPhone GPUs speak Metal. DXVK/VKD3D and the compositor would need a full Metal rewrite, not a repack.",
  },
  {
    title: "Process model",
    detail:
      "Steam, Proton, gamescope and helpers spawn many child processes. iOS kills or forbids that pattern; Android already needs a developer-option workaround for the same reason.",
  },
] as const;

export const phases = [
  {
    id: "1",
    title: "Shell IPA (this repo)",
    status: "In progress",
    summary:
      "SwiftUI launcher shell you can build on a Mac into a sideloaded IPA. Honest status UI, links to the official Android APK, and GPL-3.0 compliance.",
  },
  {
    id: "2",
    title: "Remote Play companion",
    status: "Next realistic slice",
    summary:
      "Stream from a PC, Deck, or Android DroidDeck host. Same idea as Steam Link — playable on iPhone without pretending Proton runs on-device.",
  },
  {
    id: "3",
    title: "Native Proton on iOS",
    status: "Blocked on stock iOS",
    summary:
      "Would need Apple policy changes (or a jailbreak-only path) for JIT, unrestricted process trees, and a Metal graphics stack. Not something an APK can be “converted” into.",
  },
] as const;

export const buildSteps = [
  {
    title: "Mac + Xcode",
    body: "Open ios/DroidDeckIOS in Xcode 16+, set your Team for signing, pick a free or paid Apple ID.",
  },
  {
    title: "Archive",
    body: "Product → Archive, then Distribute App → Ad Hoc / Development, or export an IPA for AltStore / Sideloadly.",
  },
  {
    title: "Sideload",
    body: "Install with AltStore, Sideloadly, or Xcode directly to a paired iPhone. Free accounts resign every 7 days.",
  },
] as const;
