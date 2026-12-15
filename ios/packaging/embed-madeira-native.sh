#!/usr/bin/env bash
# Build DroidDeck-Native.ipa by embedding Madeira's FEX+Wine+Metal runtime
# (GPL-3.0-or-later). No separate Madeira/iDeck app install is required.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT_DIR="${1:-$ROOT/ios/build}"
PIN_FILE="$ROOT/vendor/MADEIRA_PIN.txt"
WORK="${OUT_DIR}/madeira-embed-work"
mkdir -p "$OUT_DIR" "$WORK"

if [[ ! -f "$PIN_FILE" ]]; then
  echo "Missing $PIN_FILE" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$PIN_FILE"

IPA_URL="${MADEIRA_IPA_URL:?}"
IPA_SHA="${MADEIRA_IPA_SHA256:?}"
DISPLAY_NAME="${DD_NATIVE_DISPLAY_NAME:-DroidDeck Native}"
BUNDLE_ID="${DD_NATIVE_BUNDLE_ID:-app.droiddeck.ios.native}"
URL_SCHEME="${DD_NATIVE_URL_SCHEME:-droiddeck-native}"

IPA_PATH="$WORK/Madeira-upstream.ipa"
echo "Fetching Madeira runtime IPA…"
curl -L --fail --retry 3 -o "$IPA_PATH" "$IPA_URL"

echo "$IPA_SHA  $IPA_PATH" | sha256sum -c -

rm -rf "$WORK/unpacked" "$WORK/Payload"
mkdir -p "$WORK/unpacked"
unzip -q "$IPA_PATH" -d "$WORK/unpacked"

APP="$(find "$WORK/unpacked/Payload" -maxdepth 1 -name '*.app' -type d | head -n 1)"
if [[ -z "$APP" ]]; then
  echo "No .app in Madeira IPA" >&2
  exit 1
fi

DEST="$WORK/Payload/DroidDeckNative.app"
rm -rf "$WORK/Payload"
mkdir -p "$WORK/Payload"
cp -a "$APP" "$DEST"

python3 - "$DEST" "$DISPLAY_NAME" "$BUNDLE_ID" "$URL_SCHEME" <<'PY'
import plistlib, pathlib, sys

app = pathlib.Path(sys.argv[1])
display, bundle_id, url_scheme = sys.argv[2], sys.argv[3], sys.argv[4]

def load(path):
    with open(path, "rb") as f:
        return plistlib.load(f)

def save(path, data):
    with open(path, "wb") as f:
        plistlib.dump(data, f, sort_keys=False)

info_path = app / "Info.plist"
info = load(info_path)
old_id = info.get("CFBundleIdentifier", "")
info["CFBundleDisplayName"] = display
info["CFBundleName"] = "DroidDeckNative"
info["CFBundleIdentifier"] = bundle_id
info["DDAppFlavor"] = "native"
info["DDEmbeddedRuntime"] = "madeira"
info["DDUpstreamRuntime"] = "Madeira"
# Keep madeira:// for JIT/docs compatibility; add DroidDeck scheme.
schemes = []
for entry in info.get("CFBundleURLTypes") or []:
    for s in entry.get("CFBundleURLSchemes") or []:
        if s not in schemes:
            schemes.append(s)
for s in (url_scheme, "madeira"):
    if s not in schemes:
        schemes.append(s)
info["CFBundleURLTypes"] = [{
    "CFBundleURLName": bundle_id,
    "CFBundleURLSchemes": schemes,
}]
# Background task IDs must match the new bundle id prefix.
info["BGTaskSchedulerPermittedIdentifiers"] = [
    f"{bundle_id}.download.*",
    f"{bundle_id}.pairing.*",
]
save(info_path, info)

plugins = app / "PlugIns"
if plugins.is_dir():
    for appex in plugins.glob("*.appex"):
        p = load(appex / "Info.plist")
        old = p.get("CFBundleIdentifier", "")
        suffix = old[len(old_id):] if old_id and old.startswith(old_id) else f".{appex.stem}"
        if not suffix.startswith("."):
            suffix = "." + suffix.lstrip(".")
        p["CFBundleIdentifier"] = bundle_id + suffix
        # Keep helper display names readable under DroidDeck.
        name = p.get("CFBundleDisplayName") or appex.stem
        if "JIT" in name or "JIT" in appex.stem:
            p["CFBundleDisplayName"] = "DroidDeck JIT Helper"
        elif "Memory" in name or "Memory" in appex.stem:
            p["CFBundleDisplayName"] = "DroidDeck Memory"
        save(appex / "Info.plist", p)

# Drop stale code signature so sideloaders / TrollStore re-sign cleanly.
sig = app / "_CodeSignature"
if sig.exists():
    import shutil
    shutil.rmtree(sig)

notice = app / "DroidDeck-EMBEDDED-RUNTIME.txt"
notice.write_text(
    f"""DroidDeck Native embeds the Madeira PC-game runtime (FEX + Wine + DXMT/Metal).

Upstream: https://github.com/willfaust/Madeira
License: GPL-3.0-or-later (see licenses/ and legal/ in this app bundle)
This IPA is DroidDeck-branded; you do not need a separate Madeira or iDeck install.
Install games inside this app (Steam / other stores / Windows .exe folders).
""",
    encoding="utf-8",
)
print(f"Rebranded {old_id} → {bundle_id} ({display})")
PY

(
  cd "$WORK"
  rm -f "$OUT_DIR/DroidDeck-Native.ipa"
  zip -qr "$OUT_DIR/DroidDeck-Native.ipa" Payload
)

ls -lh "$OUT_DIR/DroidDeck-Native.ipa"
echo "Wrote $OUT_DIR/DroidDeck-Native.ipa (embedded Madeira runtime)"
