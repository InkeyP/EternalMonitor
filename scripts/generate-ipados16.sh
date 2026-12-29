#!/usr/bin/env bash
# Intel macOS does not have a Homebrew bottle. Use XcodeGen's universal release.
set -euo pipefail
cd "$(dirname "$0")/../ios"
# Xcode 26 ships the shader compiler as an optional component.
if ! xcrun --sdk iphoneos metal --version >/dev/null 2>&1; then
    xcodebuild -downloadComponent MetalToolchain
    xcrun --sdk iphoneos metal --version
fi
if command -v xcodegen >/dev/null 2>&1; then
    exec xcodegen generate
fi
work="$(mktemp -d "${TMPDIR:-/tmp}/eternal-generator.XXXXXXXX")"
trap 'rm -rf -- "$work"' EXIT
curl -fLsS --retry 3 --max-time 90 -o "$work/xcodegen.zip" \
    https://github.com/yonaskolb/XcodeGen/releases/download/2.49.1/xcodegen.zip
echo "85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b  $work/xcodegen.zip" | shasum -a 256 -c -
ditto -x -k "$work/xcodegen.zip" "$work"
"$work/xcodegen/bin/xcodegen" generate
