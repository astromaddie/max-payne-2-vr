## Steam Frame

Max Payne 2 VR runs on the Steam Frame, standalone, as the normal Steam game. The mod is evilSheep's PC VR mod and I didn't change it. Proton 11.0 (ARM64) runs the Windows game and the mod, FEX emulates the 32-bit x86 code, and DXVK draws through Vulkan.

The Frame files aren't part of evilSheep's official release. They have their own [release for the Frame](https://github.com/astromaddie/max-payne-2-vr/releases/tag/frame-v0.1.0), and the source is on the [`steam-frame-support`](https://github.com/astromaddie/max-payne-2-vr/tree/steam-frame-support) branch of this fork, under `steam-frame/`:

- a small `KERNEL32` facade, `mp2vrcmp.dll`, and a patcher that points your own copy of `maxpayne2vr.asi` at it. Under Proton on ARM64 the mod otherwise doesn't install its hooks
- a script that installs Microsoft's D3DX9_43 and D3DCompiler_43 from the redistributable Steam already has, so levels load
- a launch wrapper for Steam, and an optional library entry

### Install

Download `MaxPayne2VR-v0.1.0-SteamFrame-install.zip` from the [Frame release](https://github.com/astromaddie/max-payne-2-vr/releases/tag/frame-v0.1.0). It only holds my Frame files, not the mod. You need your own Steam copy of Max Payne 2 set to Proton 11.0 (ARM64) and run once, plus evilSheep's rc.67 from [its release page](https://github.com/evilSheep/max-payne-2-vr/releases/tag/v0.1.0-rc.67), installed into the game folder as its `LINUX-INSTALLATION.txt` says. Unzip it and run this on the Frame (terminal or SSH):

```sh
./install-maxpayne2.sh
```

Or run `./install-maxpayne2.sh --frame steamos@frame.local` from a computer that can SSH to the Frame. It patches your own copy of `maxpayne2vr.asi`, keeps the original next to it, and adds Max Payne 2 VR to your library. Steam restarts once. `--uninstall` puts your original file back. The release notes have the rest.

### Build from source

To build the facade yourself, you need:

- a Steam Frame
- your own Steam copy of Max Payne 2, English version
- the official rc.67 mod release
- a Linux, macOS or WSL machine with `i686-w64-mingw32-gcc`, once, to build the facade

The facade only works with the rc.67 ASI. Don't share the patched ASI, it's your own local copy.

The [Frame setup guide](https://github.com/astromaddie/max-payne-2-vr/blob/steam-frame-support/docs/STEAM_FRAME_VR.md) has the details. The build step for the facade is in the [compat README](https://github.com/astromaddie/max-payne-2-vr/blob/steam-frame-support/steam-frame/compat/README.md).

```sh
git clone --branch steam-frame-support https://github.com/astromaddie/max-payne-2-vr.git
cd max-payne-2-vr
```

What doesn't work well yet:

- It doesn't hold 90 fps. At 1800 x 1800 per eye I measured 15.2 ms per frame on average, and the emulated main thread is the limit.
- The menu pointer sits a bit low against the controller.
- The stereo cutscenes (Shift+F12) don't feel right, so leave them on the flat screen.
- I haven't tried the German build, levels after Part I, Chapter 1, or other ARM devices.

The mod is evilSheep's, under the terms in [LICENSE.txt](LICENSE.txt). My files in `steam-frame/` are MIT. This is community support and not part of the mod, so please don't ask evilSheep about it. I'm not promising support.

The original PC VR mod README follows.

---

# Max Payne 2 VR

☕ Support on Ko-fi: [https://ko-fi.com/evilsheep](https://ko-fi.com/evilsheep)

[Download the latest release](https://github.com/evilSheep/max-payne-2-vr/releases)

[YouTube channel](https://www.youtube.com/@1EvilSheep1)

**A free PC VR mod for Max Payne 2: The Fall of Max Payne.**

Play as Max and Mona with tracked hands, physical weapons, manual reloading and bullet-time combat in VR.
Please note this is a mod for a 20+ year old game... there will be bugs and jank. That said, I do plan on regular releases and bug fixes as needed.

## Features

- Full stereoscopic VR with head tracking, motion controls and roomscale movement.
- Max and Mona support, with a visible body or optional hands-only view.
- Independent aiming and dual wielding, physical jacket holsters and an optional shoulder holster for long guns.
- Manual magazine, slide, pump and shell reloading, plus physical painkiller use.
- Bullet time and shoot dodges, with smooth or snap turning.
- Punches, gun melee, enemy disarming, and grabbing and throwing ragdolls.
- Catch and throw back live grenades, or bat airborne guns and grenades with a weapon.
- Physical rifle scopes with an optional eye-lock setting.
- Wrist HUD, weapon ammo displays and a virtual screen for menus and cutscenes.
- In-game VR settings for world scale, rendering resolution, grip modes, comfort vignette, HUD placement and more.

## Melee

- You must swing hard enough for enemies to react to melee hits.
- Standard enemies take 5 hits to kill unarmed, 3 hits to kill if using a weapon.
- A 3 hit unarmed combo (2 hits with a weapon) will stagger an enemy, at which point you can disarm them by grabbing their weapon.
- You can also disarm an enemy while shoot dodging, throwing a weapon at them to stagger them, or if they are knocked over.

## Holsters

- Gun holsters are located on your lower chest on either side.
- Ammo can be grabbed from either hip.
- Painkillers can be grabbed from the mid upper chest, bring to your mouth to consume.
- Grenades are located in shoulder holsters.
- Check the VR options, there are more configurations as well as an optional shoulder holster for long guns.

## Requirements

- Your own installed copy of **Max Payne 2: The Fall of Max Payne**. Setup supports the **English Steam version** and the verified **German Steam 1.1.102.0** executable; other builds are not verified.
- A Windows 10/11 gaming PC with SteamVR installed.
- A PC-connected VR headset and two tracked controllers. Development testing used **PSVR2** and **Quest 3 through PC VR**. This is not a standalone Quest application.

PSVR2 adaptive triggers use the optional **PSVR2 Toolkit**, installed separately. Standard controller vibration does not require the toolkit.

## Download and install

Download the mod ZIP from evilSheep's [Releases page](https://github.com/evilSheep/max-payne-2-vr/releases), the upstream mod's, not the Frame release above. The **Code → Download ZIP** button downloads the documentation, not the installer.

1. Install the game, run it once, then close it.
2. Extract the entire mod ZIP. Keep the `setup-files` folder beside **Max Payne 2 VR Setup.exe**.
3. Run **Max Payne 2 VR Setup.exe**, select your game's `maxpayne2.exe`, and click **Install / update**. Wait for installation to finish; it can take a few minutes.
4. Start SteamVR, launch Max Payne 2 from Steam, and select **MP2VR_FirstPerson** in the game's startup window.
5. Ensure that **D3D Hardware T&L** is selected for Acceleration. Click Play

Open **VR Settings** from the main menu to customize the experience. See the [installation guide](INSTALLATION.md) and [controller guide](CONTROLS.md) for details.

You can also [set VR resolution in the INI before launching](INSTALLATION.md): edit `RenderResolution` under `[VR]` in `maxpayne2vr_settings.ini` beside the game executable. For example, `1800` renders **1800 x 1800 per eye**. Resolution changes require restarting the game.

To update, run Setup from the new release. To remove the mod, run Setup and choose **Uninstall**. The installer preserves saves and user settings.

## Reporting problems

Use this repository's **Issues** page. Include the mod version, headset, PC VR connection method, level, what happened and how to reproduce it. For performance problems, include your CPU, GPU and VR resolution.

## Credits and distribution

Mod by **evilSheep**. Third-party software credits and license notices are included in [LICENSE.txt](LICENSE.txt) and [licenses](licenses/).
Codex AI was used during development to assist with coding, debugging, research, and documentation. **evilSheep** directs the project and tests the mod in-game, with community feedback helping identify issues across different headsets and PC setups. **evilSheep** is responsible for what ships, including any bugs.

The download contains mod software and licensed dependencies. Required game-derived assets are generated on your computer from your own game installation during Setup; game assets are not included in the release. FPS Mod is not required or bundled.

This repository hosts documentation and releases; the VR runtime development source is not included. This is an unofficial fan project, not affiliated with or endorsed by Remedy Entertainment, Rockstar Games or Take-Two Interactive. Game names and trademarks belong to their respective owners.
