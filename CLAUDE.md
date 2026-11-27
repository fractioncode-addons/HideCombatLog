# HideCombatLog

Shared WoW Forever rules: ../CLAUDE.md (if present locally).

Hides the Combat Log chat tab (ChatFrame2) permanently. Beta until confirmed in game.

## Files
- `HideCombatLog.toc`, `HideCombatLog.lua` (all logic, ~100 lines).

## SavedVariables `HideCombatLogDB`
- `hidden` (default true).

## Behaviour to keep
- Hides via undock + SetChatWindowShown(2, false) + Hide, and hooksecurefunc on
  ChatFrame2 / ChatFrame2Tab Show to re-hide.
- On login/zoning only enforce hiding (`Enforce`); never redock when the user chose to show it.
- Combat log events must keep firing (damage meters).

## Slash: `/hidecombatlog`, `/hcl` — toggle, show, hide.
