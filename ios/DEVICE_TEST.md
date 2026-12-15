# Device test checklist (rooted / jailbroken iPhone)

This environment cannot plug into your phone. After you sideload `DroidDeck.ipa`, run this on the device.

## Install
1. Root/jailbreak the iPhone (or TrollStore-capable privileged install).
2. Install https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases latest `DroidDeck.ipa`.
3. Prefer TrollStore / jb signing so entitlements stick.

## Must pass
1. Open app → finish Setup (Steam optional for smoke test).
2. **More → Jailbreak**
   - Jailbreak detected (or developer override for UI only)
   - **JIT / RWX smoke test = Available / passed**
3. **Install / refresh local runtime** succeeds (path under `/var/jb/...` or app container).
4. Library → any game → **Download locally** → status **Local ready**.
5. **Play locally on iPhone**
   - Full-screen LOCAL session
   - Drag the orb (touch works)
   - Menu → **Re-run JIT smoke test** passes

## Expected limitations
- Full Steam Windows EXE via Proton/FEX is **not** in this build.
- If JIT smoke fails, re-sign with `dynamic-codesigning` / TrollStore; stock 7-day free sideload often strips JIT.

## Report back
Send: iOS version, jb (Dopamine/RootHide/…), JIT smoke result text, whether local orb session worked.
