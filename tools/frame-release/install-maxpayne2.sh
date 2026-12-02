#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Sets up Max Payne 2 VR (evilSheep's mod, which you install yourself) to run on a Valve
# Steam Frame through Proton, and adds a "Max Payne 2 VR" entry to the Steam library.
#
#   ./install-maxpayne2.sh                      on the Frame itself (a terminal or SSH)
#   ./install-maxpayne2.sh --frame steamos@frame.local
#                                               from a computer that can SSH to the Frame
#   ./install-maxpayne2.sh --uninstall          puts your original maxpayne2vr.asi back and
#                                               takes the Frame files and the entry away
#
# Options: --title NAME (library name, default "Max Payne 2 VR"), --dir DIR (where the launch
# wrapper and library files go, default ~/.local/share/mp2vr), --game-dir DIR (the Max Payne 2
# folder, default Steam's), --no-library (patch the files, leave Steam's settings alone).
#
# This download holds only the Frame files. It has no Max Payne 2 files and none of the mod:
# you install Max Payne 2 and evilSheep's mod release rc.67 first (see README.txt).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
pkg="$here/mp2vr"
title="Max Payne 2 VR"
install_dir="${HOME}/.local/share/mp2vr"
steam_root="$HOME/.local/share/Steam"
game_dir=""
uninstall=0
library=1
RC67_SHA256=3ed679d78f533d83b094f7a4cdcbd391d8456e3ae5660c3a2a7ed7d03ca93339
OPENVR_SHA256=ab696e4f218a95b3e396bc310f9fe6485df48c99c0969762083212b1e1f025a6
OPENVR_URL=https://github.com/ValveSoftware/openvr/raw/v2.15.6/bin/win32/openvr_api.dll
APPID=12150
BACKUP_NAME=maxpayne2vr.asi.rc67-original
RC67_PAGE=https://github.com/evilSheep/max-payne-2-vr/releases/tag/v0.1.0-rc.67

say() { printf '%s\n' "$*"; }
die() { printf 'install-maxpayne2: %s\n' "$*" >&2; exit 1; }
sha() { sha256sum "$1" | cut -d' ' -f1; }

frame=""
args=("$@")
while (($#)); do
    case "$1" in
        --frame) frame="${2:-}"; [[ -n "$frame" ]] || die "--frame needs the headset's SSH address, like steamos@frame.local"; shift 2 ;;
        --title) title="${2:-}"; [[ -n "$title" ]] || die "--title needs a name"; shift 2 ;;
        --dir) install_dir="${2:-}"; [[ -n "$install_dir" ]] || die "--dir needs a folder"; shift 2 ;;
        --game-dir) game_dir="${2:-}"; [[ -n "$game_dir" ]] || die "--game-dir needs a folder"; shift 2 ;;
        --no-library) library=0; shift ;;
        --uninstall) uninstall=1; shift ;;
        -h|--help) sed -n '3,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "don't know $1 (try --help)" ;;
    esac
done

# ---- from a computer: run it on the Frame ------------------------------------
if [[ -n "$frame" ]]; then
    tmp="/tmp/mp2vr-install-$$"
    remote_args=()
    skip=0
    for a in "${args[@]}"; do
        if ((skip)); then skip=0; continue; fi
        case "$a" in
            --frame) skip=1 ;;
            *) remote_args+=("$a") ;;
        esac
    done
    say "Copying the installer to $frame ..."
    ssh -n "$frame" "mkdir -p $tmp"
    scp -q -r "$here"/. "$frame:$tmp/"
    q=""
    for a in "${remote_args[@]}"; do q+=" $(printf '%q' "$a")"; done
    status=0
    ssh -t "$frame" "bash $tmp/install-maxpayne2.sh$q" || status=$?
    ssh -n "$frame" "rm -rf $tmp"
    exit $status
fi

# ~ and $HOME typed into the options
install_dir="${install_dir/#\~/$HOME}"
[[ -n "$game_dir" ]] && game_dir="${game_dir/#\~/$HOME}"
[[ -d "$pkg" ]] || die "no mp2vr folder next to this script"
command -v python3 >/dev/null || die "python3 is needed"
[[ -d "$steam_root" ]] || die "run this on the Steam Frame (or use --frame steamos@<headset> from a computer)"
[[ -n "$game_dir" ]] || game_dir="$steam_root/steamapps/common/Max Payne 2 The Fall of Max Payne"
prefix="$(cd "$game_dir/../.." 2>/dev/null && pwd)/compatdata/$APPID/pfx"
asi="$game_dir/maxpayne2vr.asi"
backup="$game_dir/$BACKUP_NAME"
wrapper="$install_dir/mp2vr-launch.sh"

game_running() { pgrep -f 'Max Payne 2 The Fall of Max Payne[\\]maxpayne2\.exe' >/dev/null 2>&1; }
game_running && die "Max Payne 2 is running. Quit it first."

# ---- uninstall ---------------------------------------------------------------
if ((uninstall)); then
    if ((library)); then
        python3 "$pkg/install-library-entry.py" --uninstall --yes --name "$title" \
            --home-dir "$install_dir/library" --wrapper "$wrapper"
    fi
    # find a verified rc.67 original: our backup first, then the rollback folder some setups keep
    original=""
    for candidate in "$backup" "$HOME/.local/share/mp2vr/rollback"/*; do
        [[ -f "$candidate" && ! -L "$candidate" && "$(sha "$candidate")" == "$RC67_SHA256" ]] && { original="$candidate"; break; }
    done
    keep_patch=0
    if [[ -f "$asi" && "$(sha "$asi")" != "$RC67_SHA256" ]] && python3 "$pkg/patch_import.py" inspect --patched "$asi" >/dev/null 2>&1; then
        if [[ -n "$original" ]]; then
            cp -p "$original" "$asi.restoring.$$" && mv -f "$asi.restoring.$$" "$asi"
            say "Put your original maxpayne2vr.asi back."
        else
            keep_patch=1
            say "maxpayne2vr.asi is patched and I couldn't find a verified rc.67 original to put back, so I'm keeping it and mp2vrcmp.dll (removing the DLL would break the game). Install rc.67 over it from $RC67_PAGE and run --uninstall again."
        fi
    fi
    [[ -f "$backup" && "$keep_patch" == 0 ]] && rm -f "$backup"
    if ((keep_patch)); then
        say "Removed the library entry and launch wrapper settings; the patch stays."
    else
        rm -f "$game_dir/mp2vrcmp.dll" "$game_dir/mp2vrcmp-stats.log"
        if ((library)); then
            rm -f "$steam_root"/userdata/*/config/shortcuts.vdf.maxpayne2-install.bak "$steam_root"/userdata/*/config/localconfig.vdf.maxpayne2-install.bak
        fi
        say "Done. The shader libraries (D3DX9_43.dll, D3DCompiler_43.dll) and the OpenVR loader are still in place; the game doesn't mind them."
    fi
    rm -f "$wrapper"
    rmdir "$install_dir" 2>/dev/null || true
    exit 0
fi

# ---- the game and the mod ----------------------------------------------------
[[ -f "$game_dir/maxpayne2.exe" ]] || die "didn't find Max Payne 2 in $game_dir
Install it from Steam, set it to Proton 11.0 (ARM64) under Properties, Compatibility, run it once, close it, and run this again.
If your Steam library is somewhere else, use --game-dir."
[[ -d "$prefix" ]] || die "Max Payne 2 has no Proton prefix yet ($prefix). Run the game once from Steam, close it, and run this again."
if [[ ! -f "$asi" ]]; then
    die "the mod isn't in the game folder (no maxpayne2vr.asi).
Get evilSheep's mod, release rc.67, from $RC67_PAGE
and install it as in its LINUX-INSTALLATION.txt, then select MP2VR_FirstPerson once in the game's startup window. Then run this again."
fi

# ---- patch the player's own maxpayne2vr.asi -----------------------------------
current="$(sha "$asi")"
if [[ "$current" == "$RC67_SHA256" ]]; then
    [[ -e "$backup" ]] || cp -p "$asi" "$backup"
    new="$game_dir/maxpayne2vr.asi.patching.$$"
    rm -f "$new"
    python3 "$pkg/patch_import.py" patch "$asi" "$new" --expected-sha256 "$RC67_SHA256" >/dev/null \
        || { rm -f "$new"; die "couldn't patch maxpayne2vr.asi"; }
    mv -f "$new" "$asi"
    say "Patched maxpayne2vr.asi (your original is kept as $BACKUP_NAME)."
elif python3 "$pkg/patch_import.py" inspect --patched "$asi" >/dev/null 2>&1; then
    say "maxpayne2vr.asi is already patched."
else
    die "maxpayne2vr.asi isn't the rc.67 file (its SHA-256 is $current).
Install evilSheep's rc.67 from $RC67_PAGE over it and run this again."
fi
if ! cmp -s "$pkg/mp2vrcmp.dll" "$game_dir/mp2vrcmp.dll"; then
    cp "$pkg/mp2vrcmp.dll" "$game_dir/mp2vrcmp.dll"
    say "Installed mp2vrcmp.dll."
fi

# ---- shader libraries (Microsoft's, from the redistributable Steam already keeps) ----
redist="$steam_root/steamapps/common/Steamworks Shared/_CommonRedist/DirectX/Jun2010"
command -v bsdtar >/dev/null || die "bsdtar is needed to unpack Steam's DirectX redistributable"
[[ -d "$redist" ]] || die "Steam's DirectX redistributable isn't here ($redist). Start Max Payne 2 once from Steam so Steam installs its redistributables, then run this again."
python3 "$pkg/install_shader_libraries.py" --game-dir "$game_dir" --redist-dir "$redist" \
    || die "couldn't install the shader libraries"

# ---- Valve's 32-bit OpenVR loader, which the mod loads from the prefix -------
openvr="$prefix/drive_c/vrclient/bin/win32/openvr_api.dll"
if [[ -f "$openvr" && "$(sha "$openvr")" == "$OPENVR_SHA256" ]]; then
    say "OpenVR loader already in place."
elif [[ -e "$openvr" ]]; then
    say "There's already a different openvr_api.dll in the prefix; leaving it."
else
    command -v curl >/dev/null || die "curl is needed to fetch Valve's OpenVR loader"
    mkdir -p "$(dirname "$openvr")"
    tmpdl="$openvr.part.$$"
    curl -fsSL "$OPENVR_URL" -o "$tmpdl" || { rm -f "$tmpdl"; die "couldn't download the OpenVR loader from $OPENVR_URL"; }
    [[ "$(sha "$tmpdl")" == "$OPENVR_SHA256" ]] || { rm -f "$tmpdl"; die "the downloaded OpenVR loader isn't the file I expected"; }
    mv "$tmpdl" "$openvr"
    say "Installed Valve's OpenVR loader (v2.15.6)."
fi

# ---- launch wrapper, launch options, library entry --------------------------
mkdir -p "$install_dir"
cp "$pkg/mp2vr-launch.sh" "$wrapper"
chmod 755 "$wrapper"
if ((library)); then
    say "Adding $title to the Steam library and setting the launch options (Steam restarts for a moment) ..."
    python3 "$pkg/install-library-entry.py" --yes --name "$title" --home-dir "$install_dir/library" --wrapper "$wrapper"
else
    say "Leaving Steam's settings alone. Set Max Payne 2's launch options to:"
    say "  \"$wrapper\" %command%"
fi

# ---- is Proton 11.0 (ARM64) picked? -------------------------------------------
tool="$(python3 - "$steam_root/config/config.vdf" "$APPID" <<'PY' 2>/dev/null || true
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
m = re.search(r'"CompatToolMapping"\s*\{(.*?)\n\s*\}\s*\n\s*\}', text, re.S)
body = m.group(1) if m else text
for key, label in ((sys.argv[2], "app"), ("0", "default")):
    m = re.search(r'"%s"\s*\{\s*"name"\s*"([^"]*)"' % key, body)
    if m and m.group(1):
        print(label + ":" + m.group(1))
        break
PY
)"
echo
case "$tool" in
    app:*) say "Max Payne 2 is set to the compatibility tool \"${tool#app:}\". The tested one is Proton 11.0 (ARM64)." ;;
    default:*proton*|default:*Proton*) say "Max Payne 2 uses Steam's default compatibility tool (\"${tool#default:}\"). The tested one is Proton 11.0 (ARM64); pick it under Properties, Compatibility if the game misbehaves." ;;
    *) say "Check that Max Payne 2 uses Proton 11.0 (ARM64) under its Properties, Compatibility." ;;
esac
say "If the game waits at its startup window, pick MP2VR_FirstPerson there once; it won't ask again."
say "Done. Set the game to 120 Hz in SteamVR's per-app settings if you like, start SteamVR, then launch $title from your library."
