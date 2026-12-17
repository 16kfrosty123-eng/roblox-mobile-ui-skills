# Mobile UI skills for Roblox

Two Claude Code skills for checking and scaling Roblox UI on phones.

- **mobile-ui-check**: after a UI change, scans every visible ScreenGui in Studio's phone emulator for overlaps and for pieces drawn away from where they report. Includes `scan.lua`.
- **mobile-ui-scale**: scales UI smoothly across phone sizes so it stays airy and PC-like, with measurable targets. Includes `scripts/space-audit.lua`.

They work together: scale first, then run the check.

## Install

Copy both folders from `skills/` into your Claude Code skills folder:

- Windows: `%USERPROFILE%\.claude\skills\`
- macOS / Linux: `~/.claude/skills/`

Needs Roblox Studio connected to Claude Code through the Roblox Studio MCP (`execute_luau`, `screen_capture`).
