**English** | [简体中文](README.zh-CN.md)

<div align="center">

# Azur Promilia Graphics Toolbox v1.6.1

**Enable DLSS5 image enhancement, frame generation, and blur removal for Azur Promilia.**

Azur Promilia edition · DLSS5 · Intel XeSS · OptiScaler · Mods · 中文 / English

[Download v1.6.1](https://github.com/modulus-dot/azurpromilia-toolbox/releases/tag/v1.6.1) · [Quark share](https://pan.quark.cn/s/2c62a41c3873)

The universal installer supports all GPUs. Download the matching quality pack from the Updates page. Full installers include the quality pack. Choose RTX50 for RTX 50 GPUs, or RTX20-40 for RTX 20/30/40, AMD and Intel GPUs.

## What's New in 1.6.1

- Added the built-in Kibo eggs function Mod by AhKiu69 (v0.1.11), off by default. It shows nearby wild Kibo eggs and their distance while exploring.
- Updated the built-in Kibo range Mod to v0.1.3. Special Kibo are marked at a distance while the Mod is enabled, without V or 9 hotkeys.
- Added a one-time notice for new or updated built-in function Mods. Release notes now follow the interface language and scroll inside their panel.

In 1.5.5, NVIDIA recording could stop after switching windows when starting with Mods and OptiScaler frame generation, and some PCs could freeze. OBS or starting without Mods were suggested for recording.

</div>

---

## Visual Comparisons

The left side shows the original game, and the right side shows DLSS5 enabled. Click an image to view it at full resolution.

[Open the interactive comparison page](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/). Drag the divider right to reveal the original image, or left to reveal the DLSS5 image.

[![Mid-distance scene, original vs DLSS5](docs/images/compare-fixed-mid-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#mid-distance)

[![Close-up scene, original vs DLSS5](docs/images/compare-fixed-near-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#close-up)

## Main Interface

<p align="center"><img src="docs/images/toolbox-main.png" width="100%" alt="Azur Promilia Graphics Toolbox main interface"></p>

## Frame Rate Test

Test system: **NVIDIA GeForce RTX 5080**, **4K resolution with all settings at maximum**, DLSS5 and Intel XeSS frame generation enabled at 2x.

Gameplay typically stays around **80–100 FPS**. At the moment shown below, the game rendered 57 FPS and output **114 FPS** after frame generation.

<p align="center"><img src="docs/images/fps-overlay.png" width="420" alt="Frame rate overlay showing 114 FPS after frame generation and 57 FPS before"></p>

The built-in frame rate overlay appears in the upper-left corner. It shows frame rates before and after frame generation, a frame-time graph, and added latency. You can toggle it at any time.

## How to Use

The unpacked application in this repository is the older 1.5.5 build. Use the release download above for 1.6.0. To clone the repository, install Git LFS and run `git lfs pull` after cloning.

1. **Download and run** the Windows installer. For the portable ZIP, extract it and run **AzurFrameToolbox.exe**.
2. **Locate the game.** The toolbox automatically searches for Azur Promilia and its official launcher. If it cannot find them, click “Browse…” and select AzurPromilia.exe.
3. **Click “Install Frame Generation Components.”** Installation takes about one or two minutes, and original files are backed up automatically.
4. **Click “Launch Game.”** The toolbox opens the official launcher. Start the game there as usual.
5. **In game,** press **Home** to open the DLSS5 panel and **Ctrl+F10** to toggle the frame rate overlay.

To remove the changes, open “Restore and Uninstall” and select **Restore to Pre-Install State**. The game directory is restored file by file using the installation record.

## Features

- **Two frame generation options you can switch between**
  - **DLSS5:** image enhancement plus Intel XeSS frame generation at 2x. With the DLSS frame generation runtime installed on an NVIDIA GPU, 2x–6x is available.
  - **OptiScaler, Azur Promilia edition:** XeFG frame generation from 2x to 6x, independent of DLSS5 image enhancement. The in-game panel is translated into Chinese, and changes are saved automatically.
- **Frame rate overlay:** three styles, four corner positions, multiple sizes, and optional frame rate CSV recording.
- **Custom hotkeys:** press the key combination you want to use.
- **Diagnostics and feedback:** reads game logs to report whether frame generation is running and why it may not be, with one-click feedback package export.
- **Optional blur removal:** replaces the game’s blur resources and can be reverted at any time.
- **Safe restoration:** files are backed up before changes are written, and failures roll back automatically. In-app updates verify signatures and file hashes, and full downloads are available in the browser.

## FAQ

**The panel does not appear when I press Home.**
Open “Panel Compatibility Mode” under “Hotkeys,” or choose a key that does not conflict with another binding.

**Frame generation stops when image enhancement (NR) is disabled in game.**
DLSS5 frame generation depends on NR. Re-enable NR in the DLSS5 panel. You can also enable “Frame Generation” in the toolbox, which enables NR at the same time and takes effect after restarting the game. To avoid this dependency, switch the frame generation source to OptiScaler.

**Frame generation is enabled but does not seem to work.**
Disable Smooth Motion for this game in the NVIDIA App because driver frame generation conflicts with DLSS5. The “Diagnostics and Logs” page also reports this issue.

**How do I restore the original game?**
Open “Restore and Uninstall” and select “Restore to Pre-Install State.”

## System Requirements

- 64-bit Windows 10 or 11
- An NVIDIA RTX GPU is recommended. Testing has focused mainly on RTX 40 and 50 series.

## Notice

This is a third-party tool made by players and is not affiliated with the game’s official publisher. Third-party plugins may violate the game rules, cause crashes, or put your account at risk. Use them at your own discretion.

## Credits and License

- DLSS5 NR, a RenoDX plugin, by Lecram
- [ReShade](https://reshade.me)
- [OptiScaler](https://github.com/optiscaler/OptiScaler), licensed under GPL-3.0.
- Intel XeSS
- Made by MODULUS (模序)
