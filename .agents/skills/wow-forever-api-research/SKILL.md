---
name: wow-forever-api-research
description: 'Verify WoW Forever settings, API declarations, client restrictions, and runtime claims for Batata Hide & Seek.'
---

# WoW Forever API research

The installed executable reports **1.60.1.71037**, checked **2026-11-24**. The matching extracted Blizzard UI files are at commit `734f065329cff4992835b01a84f210a297db91b6`.

## Pinned sources

- Names and nameplate checkbox registration. [Nameplates.lua](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_SettingsDefinitions_Frame/Nameplates.lua)
- WoW Forever conditional nameplate settings. [Camelot NameplatesOverrides.lua](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_SettingsDefinitions_Frame/Camelot/NameplatesOverrides.lua)
- Native UI visibility and key-state handling. [Bindings_Camelot.xml](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_FrameXML/Bindings_Camelot.xml)
- Signatures and declared limitations. [CVar documentation](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_APIDocumentationGenerated/CVarDocumentation.lua), [Game UI documentation](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_APIDocumentationGenerated/GameUIDocumentation.lua)
- Minimap container and how WoW Forever configures its map. [Minimap XML](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_Minimap/Mainline/Minimap.xml), [Camelot Minimap.lua](https://github.com/Gethe/wow-ui-source/blob/734f065329cff4992835b01a84f210a297db91b6/Interface/AddOns/Blizzard_Minimap/Camelot/Minimap.lua)

## Research workflow

1. Record the actual `GetBuildInfo()` result and relevant client context for behavior observed in game.
2. Match each option to its real CVar through the native settings registration, including game-type and regional conditions.
3. Inspect signatures, native callers, and load manifests together. A declaration establishes the signature. A native caller shows how Blizzard uses it in that source revision. Client tests establish addon access in the tested context.
4. Verify visibility and restrictions with the relevant client state, such as combat, reload, or an unavailable regional CVar. Label tests of mocked APIs as such.
