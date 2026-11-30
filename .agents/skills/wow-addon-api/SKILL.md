---
name: wow-addon-api
description: 'Implement, review, and debug Lua, TOC loading, bindings, and API compatibility for Batata Hide & Seek on WoW Forever.'
---

# WoW addon API baseline

Read [AGENTS.md](../../../AGENTS.md), the [TOC](../../../Batata%20Hide%20and%20Seek.toc), and the [API research skill](../wow-forever-api-research/SKILL.md).

- Use Lua 5.1 and the project [formatting conventions](references/lua-formatting.md). Keep implementation state local. Expose the binding handler, binding label, and SavedVariables identifier required by the game.
- Load Lua through the TOC. Check game-type manifests for built-in APIs and XML. WoW discovers `Bindings.xml` by filename.
- Read the original CVar strings before writing settings. Treat a nil read as an unavailable setting and check the effective value after each write. Retain an outstanding restore entry after a failed write.
- Check combat lockdown before hiding the game UI or writing nameplate settings. Keep hardware-triggered toggles on the configured binding path.
- Record the client build for live compatibility claims. Distinguish source inspection, Lua tests with mocked APIs, and measurements in game.

The existing formatting helpers use the parser versions in [requirements.txt](scripts/requirements.txt). Apply base formatting, then [declaration layout](scripts/split_lua_locals.py) and [assignment alignment](scripts/align_lua.py). Use [the naming audit](scripts/check_lua_names.py) to verify local binding names.
