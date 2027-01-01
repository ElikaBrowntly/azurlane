# Repository Guidelines

## Project Structure

This repository contains the FreeKill extension `hidden-clouds` (夜隐浮云). Keep edits inside `packages/hidden-clouds`. Treat FreeKill core, LunarLtk, and shared assets outside this package as read-only.

- `init.lua` registers subpackages. Keep `yyfy_mahjong_tiles` registered for client checks. The mode prints its own wall, so adding the card pack to the draw pile would duplicate tiles.
- `functions.lua` provides shared helpers. Check callers across `pkg/` before changing them.
- `pkg/gamemodes/` contains Mahjong and hegemony. Mahjong settings, presets, and gameplay live in `yyfy_mahjong_mode.lua`, `yyfy_mahjong_rules.lua`, and `yyfy_mahjong_engine.lua`, respectively. The rule skill in `rule_skills/` calls `M.Run`.
- Prefix Mahjong generals with `yyfy_mj__`. Register them in `pkg/mahjong_girls/effects.lua` and keep each skill's hooks in its own file under `pkg/mahjong_girls/skills/`.
- `qml/` contains dialogs and `qml/models/` contains their models. Store media in `image/`, `audio/`, and `videos/`.

## Development and Testing

FreeKill loads Lua and QML directly. No separate package build is required. Run these PowerShell commands from `D:\FreeKill-release` using the local Python scripts in Windows Temp.

```powershell
$tempDir = Join-Path $env:LOCALAPPDATA 'Temp'
python "$tempDir/fk_luacheck_dir.py" packages/hidden-clouds
python "$tempDir/fk_run.py" "$tempDir/fk_duel_test.lua"
```

The first command checks Lua syntax with `lua54.dll`. The second runs numbered duel scenarios against a stub engine. Require zero syntax errors and all scenarios passing. Add a numbered regression case describing the action and expected outcome for each rule fix. These scripts are untracked and may need restoring. Keep temporary files in Windows Temp.

Leave game startup to the maintainer after commit and synchronization. Package synchronization can overwrite local edits. Report which QML interactions, AI decisions, and full-game flows still need manual verification.

## Coding Style and Rules

Use two spaces for Mahjong Lua and four for QML. Preserve QML CRLF endings. Follow `yyfy_mj_*` for skill IDs and `YyfyMahjong*Box.qml` for dialogs. Remove debug output before review.

Confirm ambiguous rules and manga differences with the maintainer before changing behavior. Update the mode’s opening rules and translation table together. Check shared presets for effects on classic, three-player, and four-player games.

## Commits and Pull Requests

Use short Chinese commit subjects naming the change, such as `双人麻将的对决模式`. Leave commits and pushes to the maintainer unless explicitly requested. In pull requests, summarize affected modes, list changed files and test results, link relevant issues, and include screenshots for UI changes when available.
