#!/bin/sh
# macOS ARM64 build on an Intel Mac: GitHub's arm64 macOS runners are often
# unavailable, so the Apple Silicon binary is cross-compiled. Homebrew's
# fpc (x86_64) bootstraps a Free Pascal 3.2.2 aarch64-darwin
# cross compiler, RTL and packages built here from the release source;
# Xcode's tools assemble and link.
#   sh asciiverse/build-macos-arm64.sh
# Leaves ./gearhead2 (arm64); unit files go to build/.
set -eu
FPC_TAG=release_3_2_2
top=$PWD
fpcsrc=$top/build/fpc-src
fpcdir=$top/build/fpc
sdk=$(xcrun --sdk macosx --show-sdk-path)
opt="-gl- -XR$sdk -Fl$sdk/usr/lib"
if ! ls "$fpcdir"/lib/fpc/*/ppcrossa64 >/dev/null 2>&1; then
  rm -rf "$fpcsrc" && mkdir -p "$fpcsrc"
  git -C "$fpcsrc" init -q
  git -C "$fpcsrc" fetch -q --depth 1 https://gitlab.com/freepascal.org/fpc/source.git "refs/tags/$FPC_TAG"
  git -C "$fpcsrc" checkout -q FETCH_HEAD
  make -C "$fpcsrc" -j"$(sysctl -n hw.ncpu)" crossall CPU_TARGET=aarch64 OS_TARGET=darwin FPC=ppcx64 OPT="$opt" >/dev/null
  make -C "$fpcsrc" crossinstall CPU_TARGET=aarch64 OS_TARGET=darwin FPC=ppcx64 OPT="$opt" INSTALL_PREFIX="$fpcdir" >/dev/null
fi
ppcdir=$(ls -d "$fpcdir"/lib/fpc/*/ | head -1)
mkdir -p build
"${ppcdir}ppcrossa64" -n -Tdarwin -Fu"${ppcdir}units/aarch64-darwin/*" -XR"$sdk" -Fl"$sdk/usr/lib" \
  -O2 -Xs -FUbuild -dASCII gearhead2.pas
