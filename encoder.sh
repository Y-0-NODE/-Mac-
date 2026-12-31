#!/bin/bash
set -eu
export LC_ALL=C MACOSX_DEPLOYMENT_TARGET=12.0
mkdir -p cache
for arch in arm64 x86_64; do
 rm -rf cache/$arch/lame-3.100; mkdir -p cache/$arch
 tar xzf vendor/lame.tar.gz -C cache/$arch
 (cd cache/$arch/lame-3.100
 CC="clang -arch $arch" ./configure --build=$(uname -m | sed s/arm64/aarch64/)-apple-darwin --host=${arch/arm64/aarch64}-apple-darwin --disable-shared --disable-decoder --without-libiconv-prefix CFLAGS="-O2 -fcommon" 
 make -j6)
done
lipo -create cache/*/lame-3.100/frontend/lame -output cache/lame
otool -L cache/lame
