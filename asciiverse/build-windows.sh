#!/bin/sh
# Windows x64 and ARM64 builds of the ASCII edition, cross-compiled on Linux
# (Ubuntu, with fpc 3.2.2 to bootstrap and clang as the ARM64 assembler).
# Free Pascal 3.2 has no aarch64-win64 target, so both are built with the
# same pinned Free Pascal development compiler: its win64 cross compilers,
# RTL and packages are built here from source. Free Pascal links Windows
# programs itself; the result needs no DLLs beyond Windows' own.
# Leaves build/win/<target>/gearhead2.exe and the start program
# build/win/<target>/gearhead2-start.exe (asciiverse/gearhead2-win.pas).
set -eu
CPUS=${CPUS:-x86_64 aarch64}
FPC_COMMIT=d0a14166f127024ea86ab11db6027a0163c67a76
top=$PWD
fpcsrc=$top/build/fpc-src
fpcdir=$top/build/fpc
if ! ls "$fpcdir"/lib/fpc/*/ppcross* >/dev/null 2>&1; then
  rm -rf "$fpcsrc" && mkdir -p "$fpcsrc"
  git -C "$fpcsrc" init -q
  git -C "$fpcsrc" fetch -q --depth 1 https://gitlab.com/freepascal.org/fpc/source.git "$FPC_COMMIT"
  git -C "$fpcsrc" checkout -q FETCH_HEAD
  # the ARM64 Windows target assembles with clang, looked for as
  # aarch64-win64-clang
  mkdir -p "$top/build/bin"
  printf '#!/bin/sh\nexec clang --target=aarch64-pc-windows-gnu "$@"\n' > "$top/build/bin/aarch64-win64-clang"
  chmod 755 "$top/build/bin/aarch64-win64-clang"
  export PATH="$top/build/bin:$PATH"
  for cpu in $CPUS; do
    make -C "$fpcsrc" -j"$(nproc)" crossall CPU_TARGET=$cpu OS_TARGET=win64 FPC=ppcx64 OPT=-gl- >/dev/null
    make -C "$fpcsrc" crossinstall CPU_TARGET=$cpu OS_TARGET=win64 FPC=ppcx64 INSTALL_PREFIX="$fpcdir" >/dev/null
  done
fi
export PATH="$top/build/bin:$PATH"
ppcdir=$(ls -d "$fpcdir"/lib/fpc/*/ | head -1)
units=${ppcdir}units
for t in x86_64-pc-windows-gnu:ppcrossx64:x86_64 aarch64-pc-windows-gnu:ppcrossa64:aarch64; do
  case " $CPUS " in *" ${t##*:} "*) ;; *) continue ;; esac
  target=${t%%:*}; rest=${t#*:}; ppc=${rest%%:*}; cpu=${rest#*:}
  out=build/win/$target; rm -rf "$out" "build/win-obj-$target"; mkdir -p "$out" "build/win-obj-$target"
  set -- -Twin64 -n -Fu"$units/$cpu-win64/*" -FU"build/win-obj-$target" -O2 -Xs
  "$ppcdir$ppc" "$@" -dASCII -o"$out/gearhead2.exe" gearhead2.pas
  "$ppcdir$ppc" "$@" -o"$out/gearhead2-start.exe" asciiverse/gearhead2-win.pas
done
ls -l build/win/*
