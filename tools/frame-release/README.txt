Max Payne 2 VR on Steam Frame
=============================

This download holds only the Frame files for evilSheep's Max Payne 2 VR mod. It has no
Max Payne 2 files and none of the mod. You need to bring both:

  1. Max Payne 2: The Fall of Max Payne from Steam. Set it to Proton 11.0 (ARM64) under
     Properties, Compatibility, run it once and close it.
  2. evilSheep's mod, release rc.67, from
     https://github.com/evilSheep/max-payne-2-vr/releases/tag/v0.1.0-rc.67
     Install it into the game folder as its LINUX-INSTALLATION.txt says, then pick
     MP2VR_FirstPerson once in the game's startup window.

Then run ./install-maxpayne2.sh on the Frame (terminal or SSH), or
./install-maxpayne2.sh --frame steamos@frame.local from a computer that can SSH to it.

It patches your own copy of maxpayne2vr.asi (the original is kept as
maxpayne2vr.asi.rc67-original), adds mp2vrcmp.dll beside it, installs the shader libraries
from the DirectX redistributable Steam already has, fetches Valve's 32-bit OpenVR loader,
sets the game's launch options, and adds Max Payne 2 VR to your library. Steam restarts
once for that, so don't run it while you're playing. Running it again upgrades in place.
Don't share the patched maxpayne2vr.asi; it's your copy of evilSheep's file.

./install-maxpayne2.sh --uninstall puts your original file back and removes the rest.
Options: --title, --dir, --game-dir, --no-library (see --help).

The Frame files are MIT licensed (LICENSE.txt). More about how and why it works:
https://github.com/astromaddie/max-payne-2-vr/blob/steam-frame-support/docs/STEAM_FRAME_VR.md
