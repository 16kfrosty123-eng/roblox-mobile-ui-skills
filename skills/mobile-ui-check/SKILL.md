---
name: mobile-ui-check
description: After any Roblox game UI change, check that nothing overlaps at phone size and fix every clash, not only the reported one. Use after editing HUDs, menus, cards, toasts, build screens or any ScreenGui.
---

# Mobile UI check

Rule from the user: **no UI may overlap on mobile.** Fix every clash found.

The overlap scan is `scan.lua` in this folder (two Client scripts: the overlap scan, then the drawn check).

Steps:
1. Studio device emulator on, landscape phone (750 x 401 or 750 x 381). Switch it from the Edit datamodel with `game:GetService("StudioDeviceSimulatorService"):SetDeviceAsync("iphone_17_pro")` (750 x 381), `"iphone_7"` (666 x 374) or `"ipad_10th_generation"` (1179 x 819). `StopSimulationAsync()` returns to desktop. Start Play, wait until the game is ready, disable any start screen.
2. Run part 1 of `scan.lua` in the Client for each state: normal HUD, HUD with a cash tag, every open menu or panel touched by the change, Build Mode (PC and touch layouts), after closing. Run part 2 (drawn check) in the same state.
3. Take a screenshot too. The scan only compares rectangles and skips clear-background pieces like toasts and notices.
4. Ignore the known false positives below. Anything else is a real clash: fix it.
5. Report what states were checked, then log the run (see Log).

Known false positives:
- The two halves of one thumbstick (`ThumbstickStart` with `ThumbstickEnd`).
- A modal's full-screen backdrop and the panel over it clash with everything under them, on purpose.
- World-space guis (billboards, proximity prompts) move with the camera and can cross the HUD.
- A transparent holder frame the same size as the pill it holds: measure the child label instead.
- Panels placed inside a dock or tray on purpose.
- Pieces that slide or tween in clash for a few frames: rescan after 2 s before fixing.

Scan gaps (check by screenshot or by hand):
- Clear-background pieces (toasts, notices) are skipped.
- Pieces inside one card are not compared with each other.
- A piece placed outside its parent's box is never compared.
- The CoreGui Backpack hotbar is not in PlayerGui.
- World billboards are not drawn by `screen_capture`; check their screen position from numbers.

Emulator limits:
- No notch safe area, so check notch fixes on a real phone.
- `user_mouse_input` clicks do not reach the game in forced touch mode. Open a button with `GuiService.SelectedObject = <button>` then a Return key press. The key press switches the HUD to its keyboard size, so scan before and after.
- `_G` is cleared between Play sessions, so run part 1 again after each restart.

## Log
At the end of each run, append one dated line to `LOG.md` in this folder: new false positives, scan gaps, or steps done by hand.
