#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${1:-$PWD/build}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
app="$tmp/payload/VimTip.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
cp Info.plist "$app/Info.plist"
flags=(-mmacosx-version-min=13.0 -fobjc-arc -fmodules -Os -Wall -Werror=implicit-function-declaration)
frameworks=(-framework Cocoa -framework Carbon -framework ApplicationServices -framework IOKit -framework ServiceManagement -framework QuartzCore)
clang -std=c11 -Wall -Wextra -Werror tests/keys.c -o "$tmp/keys"
"$tmp/keys"
clang "${flags[@]}" tests/adapters.m HID.m Input.m "${frameworks[@]}" -o "$tmp/adapters"
"$tmp/adapters"
clang "${flags[@]}" tests/events.m Engine.m Input.m HID.m "${frameworks[@]}" -o "$tmp/events"
"$tmp/events"
clang "${flags[@]}" -arch arm64 -arch x86_64 Main.m Engine.m HID.m Input.m "${frameworks[@]}" -o "$app/MacOS/VimTip"
lipo "$app/MacOS/VimTip" -verify_arch arm64 x86_64
if [[ -f Artwork.icns ]]; then
    cp Artwork.icns "$app/Resources/VimTip.icns"
else
    mkdir "$tmp/VimTip.iconset"
    python3 icon.py "$tmp/Windows.ico"
    swift Icon.swift "$tmp/VimTip.iconset" "$tmp/Windows.ico"
    iconutil -c icns -o "$app/Resources/VimTip.icns" "$tmp/VimTip.iconset"
fi
plutil -lint "$app/Info.plist"
codesign --force --sign - --identifier io.github.lywcoder.VimTip "$tmp/payload/VimTip.app"
codesign --verify --strict --verbose=2 "$tmp/payload/VimTip.app"
pkgbuild --analyze --root "$tmp/payload" "$tmp/components.plist"
/usr/libexec/PlistBuddy -c 'Set :0:BundleIsRelocatable false' "$tmp/components.plist"
pkgbuild --root "$tmp/payload" --component-plist "$tmp/components.plist" --install-location /Applications \
    --identifier io.github.lywcoder.VimTip.pkg --version 0.1.0 "$out/VimTip-0.1.0-macOS-universal.pkg"
mkdir -p "$tmp/source/VimTip-macOS/tests"
cp *.h *.m *.swift *.plist *.py *.sh *.md "$tmp/source/VimTip-macOS/"
cp tests/*.c tests/*.m "$tmp/source/VimTip-macOS/tests/"
cp "$app/Resources/VimTip.icns" "$tmp/source/VimTip-macOS/Artwork.icns"
ditto -c -k --keepParent "$tmp/source/VimTip-macOS" "$out/VimTip-0.1.0-macOS-source.zip"
(cd "$out" && shasum -a 256 *.pkg *source.zip > SHA256SUMS.txt)
