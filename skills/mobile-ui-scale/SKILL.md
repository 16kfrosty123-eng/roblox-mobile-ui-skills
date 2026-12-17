---
name: mobile-ui-scale
description: Make Roblox UI scale down smoothly across all phone sizes so it feels clean, airy, and PC-like instead of bloated or cramped. Use whenever building, editing, or reviewing any Roblox ScreenGui, HUD, or menu — especially when UI looks too big, bulky, crowded, or cramped on phones, or before running mobile-ui-check.
---

# Mobile UI scale (spacious, PC-like phones)

Passing `mobile-ui-check` only proves nothing overlaps; UI can have zero overlaps and still feel huge and claustrophobic on a phone. This skill keeps phone UI scaled smoothly to whatever screen size the player has so it keeps the open, gracefully spaced feel of PC.

## 1. How to scale (continuous, never one fixed phone number)
Compute scale live from `workspace.CurrentCamera.ViewportSize` and listen to both `ViewportSize` and `workspace:GetPropertyChangedSignal("CurrentCamera")`:

```lua
-- Author baseline (match the game's desktop design size, usually 1280x720 or 1440x810)
local raw = math.min(vp.X / REF_W, vp.Y / REF_H)
local scale = math.clamp(raw, MIN_SCALE, 1) -- desktop stays 1.0; every phone scales smoothly
```

Apply `scale` in one of two ways (never put a plain `UIScale` on a `(1,0,1,0)` root frame — that pulls corner HUD toward the center):
- **Virtual Canvas (best for full HUD/menu ScreenGuis):** wrap children in a transparent `Canvas` Frame (`AnchorPoint = 0.5, 0.5`, `Position = 0.5, 0, 0.5, 0`, `Size = UDim2.fromScale(1 / scale, 1 / scale)`) with a `UIScale` (`Scale = scale`). Edge and corner anchors stay pinned on every aspect ratio while the entire UI scales like a crisp PC screen.
- **Per-cluster `UIScale` (best for existing HUDs):** give each corner/edge group its own `UIScale` named `DeviceScale` with `AnchorPoint` matching its corner/edge, so shrinking pulls it outward toward the edge and opens the center.

Keep pop/hover/open tweens on a separate child `UIScale` (`MotionScale`) so animation never fights `DeviceScale`. Put interactive UI in `CoreUISafeInsets` and edge-to-edge dimmers in `ScreenInsets.None`.

## 2. Spaciousness targets (measure, don't eyeball)
Run `scripts/space-audit.lua` in the Client during Play on desktop (`StopSimulationAsync()`), standard phone (`iphone_17_pro`, 750x381), and small phone (`iphone_7`, 666x374). Fix anything over budget:

Usage: run the file once in the Client (`execute_luau`) to define `_G.spaceAudit`, then call `_G.spaceAudit(desktopSnap)` in each state. The desktop run returns `snap`; paste it as `desktopSnap` on the phone runs (`_G` is cleared between Play sessions). Without `desktopSnap` the parity check is skipped.

- **HUD screen coverage:** ≤ 20% of viewport area during gameplay (excluding Roblox `TouchGui` and topbar).
- **PC proportion parity:** no HUD widget takes > 1.35× the viewport height% or width% it took on desktop. If a pill is 5% tall on PC and 11% tall on phone, it is bloated — scale it down.
- **Open center play window:** the middle 50% × 50% of the screen stays clear of HUD during normal play.
- **Breathing room:** ≥ 8 px between unrelated HUD clusters and ≥ 8 px from safe-area edges (never "barely clearing by 2 px").
- **Modals & menus:** ≤ 84% of safe width and ≤ 84% of safe height so the world/dimmer frames all four sides like a PC window, with internal scrolling for overflow.

## 3. Shrink the chrome, protect readability and taps
Do not revert a bloated panel back to huge just because one label got small:
- **Text floor:** keep primary drawn text (`TextSize * ancestor UIScales`) ≥ 11–12 px and secondary labels ≥ 10 px. If scaling down breaks the floor, trim excess box padding/icon bloat and bump that label's authored `TextSize` inside the sleeker frame.
- **Compact buttons:** visual HUD buttons may draw at 34–40 px on small phones to keep the PC-like look; add a transparent `HitPad` child (up to 44 px where clear of neighbors) so tapping stays effortless.
- **Touch zones:** keep HUD clear of the thumbstick and jump button without cramming the remaining corners.

## 4. Verify & hand off
1. Switch devices in Edit via `StudioDeviceSimulatorService:SetDeviceAsync("iphone_7")`, `"iphone_17_pro"`, and `StopSimulationAsync()`.
2. In each state (normal HUD + each touched menu/modal), run `scripts/space-audit.lua` AND inspect a `screen_capture`. Confirm desktop has 0 regressions.
3. Run `mobile-ui-check` after scaling to verify zero overlaps and no drawn-position bugs.
4. Report before/after HUD coverage %, worst bloated pieces fixed, and devices checked.

## Log
At the end of each run, append one dated line to `LOG.md` in this folder: elements that still looked too big despite passing numbers, target thresholds that felt too strict/loose, or repeated manual steps.
