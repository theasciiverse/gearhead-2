# Changes from upstream

This is the Asciiverse packaging of [GearHead 2](https://github.com/jwvhewitt/gearhead-2)
by Joseph Hewitt, the second game in the GearHead roguelike mecha RPG
series, built in its ASCII mode (`fpc -dASCII`, no SDL). Upstream is the
`upstream` remote; this build is upstream's `master` at `2f1f38b`
(2024-11-10), release 0.701 plus the commits since. The `asciiverse`
branch carries the changes below.

## Licence

LGPL-2.1-or-later: the source files say "either version 2.1 of the
License, or (at your option) any later version", and `license.txt` holds
the LGPL 2.1 text. The GearHead universe is copyright 2005 Joseph Hewitt.

## Code

- **Settings folder made in full.** On first start the game makes its
  settings folder (`~/.config/gearhead2`) and the `savegame` folder in it
  with `MkDir`, which makes one level only: with no `~/.config` yet it
  stopped with "EInOutError: File not found". `gears.pp` now uses
  `ForceDirectories`, which makes the missing parents too.
- **`Random` with a byte-sized argument** (`locale.pp`, four lines that
  place a team in a quadrant of the map): `Random( LongInt( ... ) )`.
  Free Pascal 3.3, which builds the Windows versions, has more `Random`
  overloads and could not choose one for an expression of the map's byte
  dimensions; the cast picks the one Free Pascal 3.2 already used, so
  the Linux and macOS builds are as before.

## Packaging (new files)

- `asciiverse/build.sh`: the ASCII build with Free Pascal 3.2; fully
  static on Linux (Free Pascal's own runtime, no libc).
- `asciiverse/gearhead2`, `asciiverse/stage.sh`: av's start script and
  the archive layout (binary and its data folders in `lib/`; the game reads
  them from the current folder, so the start script changes into `lib/`).
  `image/` is left out: only the SDL version uses it.
- `asciiverse/nfpm.yaml`: .deb, .rpm, .apk and Arch packages, installed in
  `/usr/lib/gearhead2` with `/usr/bin/gearhead2` a link to the start script.
- `asciiverse/record-preview.sh`, `asciiverse/drive.py`: the catalog
  preview, played by a script in a tmux pane.
- Windows x64 and ARM64 (since v0.701+20241110-av.3), the same ASCII
  build, which draws in the Windows console through Free Pascal's
  Video and Keyboard units (upstream's own code also has Windows
  settings: `%USERPROFILE%\gearhead2` by default):
  - `asciiverse/build-windows.sh` cross-compiles both on Linux. Free
    Pascal 3.2 has no ARM64 Windows target, so it builds a Free Pascal
    development compiler (3.3.1, pinned by commit) from source, with its
    win64 cross compilers for x86-64 and AArch64, RTL and packages
    (clang is the AArch64 assembler); Free Pascal links Windows programs
    itself, and they import only `kernel32` and `user32`.
  - `asciiverse/gearhead2-win.pas`: the start program, `gearhead2.exe` at
    the top of the archive, doing what `asciiverse/gearhead2` does: it
    changes into `lib\` and starts the game there, with
    `%APPDATA%\gearhead2` as its settings and save folder (the game's
    first argument names it).
  - `asciiverse/stage.sh <target>` lays out the Windows archive.
- macOS ARM64 on the Intel runner (since v0.701+20241110-av.3; GitHub's arm64 macOS
  runners were often not available): `asciiverse/build-macos-arm64.sh`
  builds a Free Pascal 3.2.2 aarch64-darwin cross compiler, RTL and
  packages from the release source with Homebrew's fpc and Xcode's
  tools, then `gearhead2` with it. No source change.
- `.github/workflows/release.yml`: builds all of it on a tag.

## Not built

- The SDL (graphical) version.
