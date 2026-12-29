#!/usr/bin/env bash
# Build a device IPA without a team or provisioning profile. No distribution step.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
out="${BITRISE_DEPLOY_DIR:-$root/build/ipados16}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/eternal-device.XXXXXXXX")"
trap 'rm -rf -- "$work"' EXIT

xcodebuild -version
command -v xcodegen >/dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install xcodegen
(cd ios && xcodegen generate)
xcodebuild -quiet -project ios/EternalMonitor.xcodeproj -scheme EternalMonitor \
    -configuration Release -destination 'generic/platform=iOS' \
    -derivedDataPath "$work/device" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= \
    COMPILER_INDEX_STORE_ENABLE=NO build

app="$work/device/Build/Products/Release-iphoneos/EternalMonitor.app"
python3 - "$app/Info.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], "rb") as info:
    p = plistlib.load(info)
assert p["MinimumOSVersion"] == "16.6", p.get("MinimumOSVersion")
assert 2 in p["UIDeviceFamily"] and p["DTPlatformName"] == "iphoneos"
assert p["NSLocalNetworkUsageDescription"].strip()
assert "_eternaldisplay._udp" in p["NSBonjourServices"]
print(p["CFBundleIdentifier"], p["CFBundleShortVersionString"], p["MinimumOSVersion"], p["NSBonjourServices"])
PY
xcrun lipo "$app/EternalMonitor" -verify_arch arm64
xcrun vtool -show-build "$app/EternalMonitor" | tee "$work/version"
grep -Eq 'minos 16\.6(\.0)?[[:space:]]*$' "$work/version"
mkdir "$work/Payload"
ditto "$app" "$work/Payload/EternalMonitor.app"
ipa="EternalMonitor-0.4.0-iPadOS16.6-unsigned.ipa"
(cd "$work" && zip -qry "$ipa" Payload)
cp "$work/$ipa" "$out/$ipa"
(cd "$out" && shasum -a 256 "$ipa" | tee SHA256SUMS.txt)
echo "IPA: $out/$ipa"
