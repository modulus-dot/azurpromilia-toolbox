[English](README.md) | **简体中文**

# 蓝色星原画面工具箱 v1.7.5

在《蓝色星原》中调整 ReShade DLSS5 画质与插帧，按角色管理外观 Mod，用预设切换外观和 Lua 脚本。

[1.7.5 更新公告与 SHA-256](https://github.com/modulus-dot/azurpromilia-toolbox/releases/tag/v1.7.5) · [下载页](https://dl.modulus.top/releases/azur-toolbox/1.7.5/index.html) · [夸克网盘](https://pan.quark.cn/s/2c62a41c3873)

## 下载安装

只需下载一个安装包。仅使用 Mod 或想稍后再装画质包，选**核心版**。想一次装好画质包，按显卡选择**完整版**。

| Windows x64 安装包 | 适用显卡 | 画质包 | 大小 |
| --- | --- | --- | ---: |
| [核心版](https://github.com/modulus-dot/azurpromilia-toolbox/releases/download/v1.7.5/AzurFrameToolbox-1.7.5-Setup-x64.exe) | 所有显卡 | 可稍后下载 | 144.8 MiB |
| [完整版 RTX50](https://github.com/modulus-dot/azurpromilia-toolbox/releases/download/v1.7.5/AzurFrameToolbox-1.7.5-Full-RTX50-Setup-x64.exe) | GeForce RTX 50 系列 | 已包含 | 372.0 MiB |
| [完整版 RTX20-40](https://github.com/modulus-dot/azurpromilia-toolbox/releases/download/v1.7.5/AzurFrameToolbox-1.7.5-Full-RTX20-40-Setup-x64.exe) | GeForce RTX 20、30、40 系列，AMD 或 Intel | 已包含 | 381.5 MiB |

已安装工具箱的用户可在「软件更新」中检查更新。更新工具箱时，已有画质包会保留。

请运行上表中的 `.exe` 安装包。仓库根目录的程序是旧版。GitHub 的「Download ZIP」和「Source code」压缩包均不包含新版安装程序。

## 首次使用

1. 在「开始游戏」确认游戏位置。如果未自动找到，请选择游戏根目录中的 `AzurPromilia.exe`，日服选择 `AzurPromiliaJP.exe`。
2. 如果需要画质增强或插帧，核心版用户可在「软件更新」下载匹配的画质包，再到「DLSS5与帧生成」选择 ReShade DLSS5 或 OptiScaler。反虚化可单独开启。
3. 在「Mod 管理」中启用需要的 Mod，然后选择「以 Mod 启动游戏」。在「预设管理 → Mod 预设」可保存外观 Mod 和 Lua 脚本的开关组合。导出的预设只含清单，换设备时需另行安装 Mod。

「功能 Mod」中可开启奇波蛋提示和奇波超视距。奇波超视距建议在当天第一次登录游戏前开启。

## 1.7.5 工坊下载与整合包

1. **登录并下载**。在「Mod 管理」打开创意工坊，注册或登录 Modulus 账号。点击支持直装的作品最右侧的「站内下载」。可下载的内容取决于账号权益。
2. **管理任务**。点击标题栏的「下载管理」查看进度和速度，也可以暂停、继续、取消或重试。离开「Mod 管理」后仍会下载。退出游戏并回到该页即可完成自动安装，退出工具箱会清空任务列表。
3. **查看本地 Mod**。安装后可直接跳到对应分类。外观 Mod 会按角色归类，Lua 脚本会进入「功能 Mod」。新导入的脚本默认关闭，请确认来源可信后再启用。

**已下载** 标记按游戏目录和作品版本保存在本机。重启后仍保留，作品更新后会重新显示「站内下载」。手动导入和网盘下载不计入。

**本地导入** 支持一次选择多个文件或多个文件夹。退出游戏后，把带有 `modulus-pack.json` 的蓝色星原整合包拖入「Mod 管理」，可以直接使用压缩包或已解压的文件夹。后台解压时可以查看进度或取消。没有清单的包按普通 Mod 处理。

点击工坊顶部的账号名可查看下载权益、使用体验卡与兑换码、管理邀请码和验证邮箱。

## 效果对比

左边是原版，右边开启了 DLSS5。点击图片可进入高清拖动对比页，向右拖露出原版，向左拖露出 DLSS5。

[![中景原版与 DLSS5 效果对比](docs/images/compare-fixed-mid-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#mid-distance)

[![近景原版与 DLSS5 效果对比](docs/images/compare-fixed-near-split.jpg)](https://modulus-dot.github.io/azurpromilia-toolbox/comparison/#close-up)

## 软件主界面

<p align="center"><img src="docs/images/toolbox-main.png" width="100%" alt="蓝色星原画面工具箱主界面"></p>

## 帧率浮窗

下图为此前在 RTX 5080、4K 最高画质下开启 DLSS5 和 Intel XeSS 2 倍插帧时的示例。当时的渲染帧率为 57 FPS，输出为 114 FPS。实际表现随场景、硬件和设置而变化。

<p align="center"><img src="docs/images/fps-overlay.png" width="420" alt="插帧前 57 FPS，插帧后 114 FPS"></p>

浮窗可显示帧率、帧时间曲线和额外延迟，也可将帧率记录为 CSV。请在「快捷键」查看或修改面板和浮窗的按键。

## 常见问题

**面板打不开怎么办？**

在「快捷键」中启用「面板兼容模式」，或改用没有冲突的组合键。

**关闭画质增强后，插帧为什么停了？**

DLSS5 插帧依赖 NR。请在面板中重新开启 NR，也可以切换到独立的 OptiScaler 插帧方案。

**打开插帧后效果不明显怎么办？**

请在 NVIDIA App 里关闭本游戏的 Smooth Motion，避免两种插帧同时运行。在「诊断与日志」里查看运行状态和冲突提示。

**如何还原游戏？**

退出游戏，在「恢复与卸载」中选择「恢复到安装前」。工具箱会按安装记录恢复文件。

## 系统要求与使用提醒

支持 Windows 10 / 11 64 位。建议使用 NVIDIA RTX 显卡。画质增强和插帧功能取决于显卡与相应组件。

本工具由玩家制作，与游戏官方无关。第三方插件可能导致崩溃、违反游戏规则或带来账号风险。请先备份重要文件。

## 致谢与许可

- Lecram 制作的 DLSS5 NR（RenoDX 插件）
- [ReShade](https://reshade.me)
- [OptiScaler](https://github.com/optiscaler/OptiScaler)（GPL-3.0）
- Intel XeSS
- 奇波蛋提示作者 AhKiu69
- MODULUS（模序）
