#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Builds MaxPayne2VR-v<version>-SteamFrame-install.zip: the MIT Frame files only.
#
#   tools/frame-release/package.sh [version] [out-dir]
#
# The zip holds the facade DLL, the ASI patcher, the shader-library installer, the launch
# wrapper, the library entry and the installer. It has no Max Payne 2 files and none of
# evilSheep's mod. To build the facade's export list this script downloads evilSheep's own
# rc.67 release, checks its hash, reads the import list from maxpayne2vr.asi, and throws the
# download away; nothing from it goes in the zip.
#
# Needs: i686-w64-mingw32-gcc (or MINGW32_CC), python3, curl, unzip, zip, shasum or sha256sum.
set -euo pipefail

version="${1:-0.1.0}"
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="${2:-$root/build/frame-release}"
RC67_ZIP_URL=https://github.com/evilSheep/max-payne-2-vr/releases/download/v0.1.0-rc.67/max-payne-2-vr-v0.1.0-rc.67.zip
RC67_ZIP_SHA256=927888c9db1adf432a349b8b320b8673da397b0d98a6de62e9574acc411de180
RC67_ASI_SHA256=3ed679d78f533d83b094f7a4cdcbd391d8456e3ae5660c3a2a7ed7d03ca93339
name="MaxPayne2VR-v$version-SteamFrame-install"
sum() { if command -v sha256sum >/dev/null; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$out"

curl -fsSL "$RC67_ZIP_URL" -o "$work/rc67.zip"
[[ "$(sum "$work/rc67.zip" | cut -d' ' -f1)" == "$RC67_ZIP_SHA256" ]] || { echo "rc.67 download has the wrong hash" >&2; exit 1; }
member="$(unzip -Z1 "$work/rc67.zip" | grep -i '/maxpayne2vr\.asi$\|^maxpayne2vr\.asi$' | head -n 1)"
[[ -n "$member" ]] || { echo "no maxpayne2vr.asi in the rc.67 zip" >&2; exit 1; }
unzip -p "$work/rc67.zip" "$member" > "$work/maxpayne2vr.asi"

"$root/steam-frame/compat/build.sh" "$work/maxpayne2vr.asi" "$RC67_ASI_SHA256" "$work/built"

stage="$work/$name"
mkdir -p "$stage/mp2vr"
cp "$root/tools/frame-release/install-maxpayne2.sh" "$root/tools/frame-release/README.txt" "$stage/"
cp "$root/steam-frame/LICENSE.txt" "$stage/LICENSE.txt"
cp "$work/built/mp2vrcmp.dll" "$root/steam-frame/compat/patch_import.py" "$root/steam-frame/install_shader_libraries.py" \
   "$root/steam-frame/mp2vr-launch.sh" "$root/steam-frame/library/install-library-entry.py" \
   "$root/steam-frame/library/make_art.py" "$stage/mp2vr/"
printf 'Built from %s (%s) with %s\n' "$(git -C "$root" rev-parse HEAD)" "steam-frame/compat/src/mp2vrcmp.c" \
    "$("${MINGW32_CC:-/opt/homebrew/bin/i686-w64-mingw32-gcc}" --version | head -n 1)" > "$stage/mp2vr/SOURCE.txt"
chmod 755 "$stage/install-maxpayne2.sh" "$stage/mp2vr/mp2vr-launch.sh"

# nothing but the Frame files may go in
if find "$stage" -type f | grep -i -E '\.(asi|pak|rmdl|bsp|dds|ogg|wav|bik|exe)$' >/dev/null; then
    echo "refusing to package: found a mod or game file" >&2; exit 1
fi
rm -f "$out/$name.zip"
(cd "$work" && zip -q -r -X "$out/$name.zip" "$name")
(cd "$out" && sum "$name.zip" > SHA256SUMS)
echo "$out/$name.zip"
cat "$out/SHA256SUMS"
