#!/bin/bash
# Run on a disposable macOS runner.
set -euo pipefail
cd "$1"
shasum -a 256 -c SHA256SUMS.txt
pkgutil --payload-files ./*.pkg | grep -F 'VimTip.app/Contents/MacOS/VimTip'
sudo installer -pkg ./*.pkg -target /
pkgutil --pkg-info io.github.lywcoder.VimTip.pkg
app=/Applications/VimTip.app
codesign --verify --strict "$app"
lipo -verify_arch arm64 x86_64 "$app/Contents/MacOS/VimTip"
"$app/Contents/MacOS/VimTip" --ui-smoke
unzip -tq ./*source.zip
