#!/bin/sh
# Lays out the av archive in stage/: the start script at the top, and the
# game in lib/ with the data it reads at run time. image/ is left out: it
# is only for the SDL version (the ASCII build does not check for it).
set -eu
# Windows: sh asciiverse/stage.sh <target> after asciiverse/build-windows.sh;
# gearhead2.exe at the top is the start program (asciiverse/gearhead2-win.pas).
rm -rf stage && mkdir -p stage/lib
if [ -n "${1:-}" ]; then
  cp "build/win/$1/gearhead2-start.exe" stage/gearhead2.exe
  cp "build/win/$1/gearhead2.exe" stage/lib/gearhead2.exe
else
  cp asciiverse/gearhead2 stage/gearhead2
  cp gearhead2 stage/lib/
fi
cp -R gamedata series design doc stage/lib/
cp license.txt readme.txt history.txt PATCHES.md stage/
