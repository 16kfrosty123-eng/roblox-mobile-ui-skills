# Fix clunky Roblox mobile UI

Two Claude Code skills for Roblox games whose UI looks **clunky on phones**: buttons that are too big, menus that cover the screen, and pieces that overlap each other.

| Before | After |
| --- | --- |
| ![Before: oversized HUD covering the screen](images/before.svg) | ![After: compact HUD with a clear centre](images/after.svg) |
| UI covers about 46% of the screen. A quest card sits in the middle of the play area and the side buttons run into the thumbstick. | UI covers about 8% of the screen. The middle stays clear and every piece has breathing room. |

*The pictures are illustrations drawn to scale on a 750 x 381 phone screen (iPhone 17 Pro size in Studio's emulator). They are not screenshots of a real game.*

## What they do

- **mobile-ui-scale** shrinks UI smoothly across every phone size, so a phone feels airy and PC-like instead of bloated. It sets measurable targets:
  - HUD covers 20% of the screen or less.
  - The middle 50% x 50% of the screen stays clear.
  - At least 8 px between pieces and from the screen edges.
  - Menus fill 84% or less of the width and height.
  - Text stays readable (12 px or more) and buttons stay easy to tap.
  - `scripts/space-audit.lua` measures the coverage, centre, gap, menu-size and desktop-comparison targets for you. Text size and tap size are checked by hand.
- **mobile-ui-check** finds overlaps. After a UI change it scans every visible ScreenGui in Studio's phone emulator for pieces that overlap, and for pieces drawn somewhere other than where they report. `scan.lua` is the scan. It reports every clash, not only the one you noticed.

Use them together: scale first, then check.

## Install

You need:

- [Claude Code](https://claude.com/claude-code) (the desktop app or the CLI).
- Roblox Studio, connected to Claude Code through the Roblox Studio MCP. The skills use its `execute_luau` and `screen_capture` tools.
- [Git](https://git-scm.com/downloads), or use the ZIP option below.

### Windows (PowerShell)

```powershell
git clone https://github.com/16kfrosty123-eng/roblox-mobile-ui-skills.git
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\skills" | Out-Null
Copy-Item -Recurse -Force roblox-mobile-ui-skills\skills\mobile-ui-check, roblox-mobile-ui-skills\skills\mobile-ui-scale "$env:USERPROFILE\.claude\skills\"
```

### macOS / Linux

```bash
git clone https://github.com/16kfrosty123-eng/roblox-mobile-ui-skills.git
mkdir -p ~/.claude/skills
cp -r roblox-mobile-ui-skills/skills/mobile-ui-check roblox-mobile-ui-skills/skills/mobile-ui-scale ~/.claude/skills/
```

### No Git? Use the ZIP

1. On the repo page, click **Code**, then **Download ZIP**, and unzip it.
2. Copy the two folders inside `skills/` (`mobile-ui-check` and `mobile-ui-scale`) into your `.claude/skills` folder:
   - Windows: `C:\Users\<you>\.claude\skills\`
   - macOS / Linux: `~/.claude/skills/`

### Check it worked

Start a new Claude Code session, so it loads the new skills. Then ask: *"Which skills do you have for mobile UI?"* You should see `mobile-ui-scale` and `mobile-ui-check`.

To update later, run `git pull` in the cloned folder and copy the two folders over again.

## Use

Open your game in Studio, then ask Claude in plain words:

- "My HUD is too big on phones. Fix it with mobile-ui-scale."
- "Run mobile-ui-check on the shop menu."

Claude switches Studio's device emulator for you:

| Device | Size |
| --- | --- |
| `iphone_17_pro` | 750 x 381 |
| `iphone_7` | 666 x 374 |
| `ipad_10th_generation` | 1179 x 819 |
| desktop | `StopSimulationAsync()` |

The skills also trigger on their own when you edit a HUD, menu or other ScreenGui.

## Files

```
skills/
  mobile-ui-check/
    SKILL.md        steps, known false positives, scan gaps
    scan.lua        overlap scan + drawn-position check
  mobile-ui-scale/
    SKILL.md        how to scale, targets, readability rules
    scripts/space-audit.lua   coverage, centre, gap, modal and desktop-parity audit
images/             before / after illustrations
```
