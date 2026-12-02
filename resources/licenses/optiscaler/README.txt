OptiScaler 10.0.0-dev (8802b2b4-azur13) (20261201_222132)
License: GPL-3.0 (see LICENSE in the OptiScaler repository).
Upstream: https://github.com/optiscaler/OptiScaler commit 8802b2b470db0462fa1ed03a125e793a7c06d735
azur13-source.patch is the complete diff from that commit (OptiScaler/ folder) to the shipped build:
Chinese localization, Modulus XeFG compatibility / 2x-6x / HUD / present-stats patches, the Azur panel, and the
Azur Promilia DX11 final-pass HUD-less capture (HUDFixFinalPass) with the hudless format-family check, and the
DX11-over-DX12 swapchain fix for window focus changes (same-size resizes skipped, queues idled before a resize),
and render-size settling for DLSS-NR and XeFG (single frames at another render size are not processed).
Apply with: git apply -p2 azur13-source.patch (inside a checkout of the upstream commit).
