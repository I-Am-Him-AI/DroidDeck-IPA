#!/usr/bin/env bash
# Generates DroidDeckIOS.xcodeproj on a Mac (requires XcodeGen: brew install xcodegen).
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Install XcodeGen first: brew install xcodegen"
  echo "Or in Xcode: File → New → Project → App, then add the Swift files from DroidDeckIOS/."
  exit 1
fi

xcodegen generate
echo "Created DroidDeckIOS.xcodeproj — open it in Xcode, set your Team, Archive to export an IPA."
