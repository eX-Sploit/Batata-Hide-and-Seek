# Batata Hide & Seek contributor guidance

Batata Hide & Seek is a standalone Lua addon for WoW Forever. The TOC targets Interface **16001**. The installed executable reports **1.60.1.71037**, checked **2026-11-24**. The matching Blizzard UI source is pinned in the API research skill.

## Shared guidance for Copilot and Codex

The canonical task-specific skills live in `.agents/skills/`. These skills are adapted from Batata Scanner.

| Task | Skill |
|---|---|
| Lua conventions, bindings, API selection, and TOC loading | [wow-addon-api](.agents/skills/wow-addon-api/SKILL.md) |
| WoW Forever source and runtime evidence | [wow-forever-api-research](.agents/skills/wow-forever-api-research/SKILL.md) |
| UI visibility, minimap, and keybindings | [wow-forever-ui](.agents/skills/wow-forever-ui/SKILL.md) |
| Lifecycle, restoration, and debugging | [wow-forever-workflow](.agents/skills/wow-forever-workflow/SKILL.md) |

## Project behavior

- Keep the toggle in WoW's Keybindings menu. Players opt in by assigning a key in the game's active binding profile.
- Save the current client value of each supported visibility setting before changing any of them. Restore those exact values, including settings that started off.
- Keep the per-character `Batata_Hide_Seek_Restore` snapshot until its settings are restored. Keep it scoped to the CVars that this addon manages.
- Use WoW's native UI visibility function and an addon-owned minimap cover. Verify that the same key is available while the UI is hidden.
- Keep gameplay changes scoped to this addon. Preserve neighboring addons and the user's keybinds.

## Lua and releases

Use Lua 5.1, CRLF, four spaces, descriptive local bindings, and multiline blocks. Keep runtime state local and load runtime files through the TOC, with WoW discovering `Bindings.xml` separately. Follow the [formatting conventions](.agents/skills/wow-addon-api/references/lua-formatting.md) and [.stylua.toml](.stylua.toml).

`## Version` in the [TOC](Batata%20Hide%20and%20Seek.toc) is the release version source. Start at 1.0.0 and bump it once per later release. Use a patch for a compatible fix, minor for a compatible feature, and major for a breaking change.

## Validation

Run the [Lua tests](tests/toggle_test.lua) from the addon root with `lua tests/toggle_test.lua` or the Lua 5.1 runtime in Lupa. Use the formatting and naming checks from the API skill. Report mocked behavior separately from in-game checks of key dispatch, rendering, combat behavior, and persistence.
