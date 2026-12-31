#!/bin/bash
set -eu
cd "$(dirname "$0")"
export LC_ALL=C
export CLANG_MODULE_CACHE_PATH="$PWD/cache/modules"
test -x cache/lame || bash encoder.sh
C="dist/音转.app/Contents"
mkdir -p "$C/MacOS" "$C/Resources"
cp cache/lame "$C/MacOS/"
cp vendor/lame.tar.gz vendor/COPYING encoder.sh "$C/Resources/"
cp Info.plist "$C/"
cp Icon.icns "$C/Resources/"
for arch in arm64 x86_64; do
 swiftc -module-cache-path cache/modules -parse-as-library -O -target $arch-apple-macos12 App.swift -o cache/app-$arch
done
lipo -create cache/app-* -output "$C/MacOS/YinZhuan"
codesign -fs - "$C/MacOS/lame"
codesign -fs - "dist/音转.app"
codesign --verify --deep --strict "dist/音转.app"
