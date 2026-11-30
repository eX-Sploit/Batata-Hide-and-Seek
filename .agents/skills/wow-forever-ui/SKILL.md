---
name: wow-forever-ui
description: 'Work on Batata Hide & Seek keybindings, full UI visibility, and minimap blackout on WoW Forever.'
---

# WoW Forever UI

Read [Core.lua](../../../Core.lua), [Bindings.xml](../../../Bindings.xml), and the [API research skill](../wow-forever-api-research/SKILL.md) before changing visibility or key handling.

- Use Blizzard's normal keybinding registration and storage. Escape the ampersand in the XML category attribute. Keep the binding label and command identity consistent with Lua.
- Use `SetUIVisibility` for whole-interface visibility. Inspect Blizzard's `TOGGLEUI` binding and use `UIParent:IsShown()` to check the result.
- Make the blackout an opaque addon-owned layer anchored to `Minimap`. Keep it sized with the map and test that it covers the terrain and markers. Release the cover when leaving the mode.
- Check combat restrictions before hiding the interface. Bring the UI back on exit and resume restricted settings restoration when combat ends.

Verify the keybinding label, press and release behavior, both toggle directions, map coverage, and settings restoration on the target build when the client is available.
