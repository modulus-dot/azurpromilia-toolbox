**English** | [简体中文](README.zh-CN.md)

# Azur Promilia Graphics Toolbox v1.7.7

Adjust ReShade DLSS5 and frame generation in Azur Promilia. Organize appearance Mods by character and save your favorite combinations of outfits and Lua scripts as presets.

[Release notes and SHA-256](https://github.com/modulus-dot/azurpromilia-toolbox/releases/tag/v1.7.7) · [Download page](https://dl.modulus.top/releases/azur-toolbox/1.7.7/index.html) · [Quark mirror](https://pan.quark.cn/s/2c62a41c3873)

## Download and install

[Download v1.7.7 Core · Windows x64 · 149.0 MiB](https://github.com/modulus-dot/azurpromilia-toolbox/releases/download/v1.7.7/AzurFrameToolbox-1.7.7-Setup-x64.exe)

This release provides one core installer for all GPUs. Download an optional quality pack from **Updates**. Existing quality packs are kept.

Already installed? Check for updates under **Updates**.

Run the `.exe` installer above. The executable in this repository is an older build. GitHub’s automatic ZIP archives do not include the current installer.

## Mod tags and quality packs in 1.7.7

Enter tags in Mod details and press Enter to save. Separate multiple tags with commas. Edits stay on this device. If a quality pack is missing, download the pack for your GPU directly from DLSS5 & Frame Gen.

## Mod overlay and outfit switching

- Set your game folder, then press `Alt+W` or open **Mods → Mod overlay**, even with the game closed. Click a cover for details or toggle an outfit directly. `Esc` closes details first, then the overlay.
- **Single select** is off by default and saved per category. The next outfit you enable turns off others in that category, including filtered items. Uncategorized Mods are unaffected.
- Workshop details show hotkeys for the selected version. For enabled local Mods, use **Apply** in the overlay when live control is ready. Manage Lua Mods in the main window.
- Offline changes take effect at the next launch with Mods. If prompted, press `F10` in game to reload. Change or disable the shortcut under **Hotkeys → Mod overlay**.

## First launch

1. Check the game path on **Play**. If detection fails, select `AzurPromilia.exe` in the game folder or `AzurPromiliaJP.exe` for the Japanese version.
2. For graphics enhancements or frame generation, Core users can get the matching quality pack from **Updates**. Select ReShade DLSS5 or OptiScaler under **DLSS5 & FG**. Deblur is optional.
3. Enable your Mods on **Mods**, then select **Play with Mods**. Save combinations of appearance Mods and Lua scripts under **Presets → Mod presets**. Exported presets contain a list only. Install the Mods separately on another PC.

Find **Kibo eggs** and **Kibo range** under **Function Mods**. For best results, enable Kibo range before your first login of the day.

## Workshop downloads and mod packs

1. **Choose a Mod.** Open the Workshop from **Mods** and sign in or create a Modulus account. Select **Direct download** on the far right of an eligible card. Access depends on your account.
2. **Track the download.** Open **Downloads** in the title bar to check speed and progress, pause, resume, cancel or retry. Downloads continue when you leave **Mods**. Close the game and return to **Mods** to finish installation. Quitting the toolbox clears the queue.
3. **Select View local Mod** to open the installed item’s category. Appearance Mods are grouped by character. New Lua scripts start disabled under **Function Mods**. Check their source before enabling them.

The **Downloaded** label is saved for each game folder and Mod version. It survives restarts and changes back to **Direct download** when a new version appears. Manual imports and cloud downloads do not count.

**Local imports.** Select **Import Mod** to choose multiple files or folders. To install an Azur Promilia mod pack, close the game and drop its archive or folder onto **Mods**. The toolbox reads `modulus-pack.json` and shows extraction progress with a cancel option. Packages without a manifest are imported as regular Mods.

Select your Workshop username to check download access, use access cards and redemption codes, manage invites or verify your email.

## Visual Comparisons

The left side shows the original game, and the right side shows DLSS5 enabled. Click an image to view it at full resolution.

[Open the interactive comparison page](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/). Drag the divider right to reveal the original image, or left to reveal the DLSS5 image.

[![Mid-distance scene, original vs DLSS5](docs/images/compare-fixed-mid-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#mid-distance)

[![Close-up scene, original vs DLSS5](docs/images/compare-fixed-near-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#close-up)

## Main Interface

<p align="center"><img src="docs/images/toolbox-main.png" width="100%" alt="Azur Promilia Graphics Toolbox main interface"></p>

## Frame rate overlay

This earlier example used an RTX 5080 at 4K with maximum settings, DLSS5 and Intel XeSS 2× frame generation. The game rendered 57 FPS and displayed 114 FPS at that moment. Performance varies with the scene, hardware and settings.

<p align="center"><img src="docs/images/fps-overlay.png" width="420" alt="57 FPS rendered and 114 FPS displayed"></p>

The overlay shows frame rates, frame times and added latency. You can also record frame rates to CSV. Check or change panel and overlay shortcuts under **Hotkeys**.

## Troubleshooting

**The panel will not open.**

Enable **Panel compatibility mode** under **Hotkeys**, or choose a different shortcut.

**Frame generation stops when I turn off image enhancement.**

DLSS5 frame generation depends on NR. Turn NR back on in the panel or switch to OptiScaler for independent frame generation.

**Frame generation appears to have no effect.**

Turn off Smooth Motion for this game in the NVIDIA App to avoid running both systems together. Check **Diagnostics** for status and conflicts.

**How do I restore the original files?**

Close the game and select **Restore → Restore to original**. The toolbox uses the installation record to restore files.

## Requirements and notice

Use 64-bit Windows 10 or 11. An NVIDIA RTX GPU is recommended. Graphics and frame generation options depend on your GPU and installed components.

This is an independent, player-made tool. Third-party plugins can cause crashes, violate game rules or put your account at risk. Back up important files before making changes.

## Credits and license

- DLSS5 NR, a RenoDX plugin by Lecram
- [ReShade](https://reshade.me)
- [OptiScaler](https://github.com/optiscaler/OptiScaler), licensed under GPL-3.0
- Intel XeSS
- Kibo eggs by AhKiu69
- MODULUS (模序)
