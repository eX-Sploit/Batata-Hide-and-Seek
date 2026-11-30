---
name: wow-forever-workflow
description: 'Maintain startup, restoration, persistence, packaging, and debugging for Batata Hide & Seek on WoW Forever.'
---

# WoW Forever addon workflow

Read [AGENTS.md](../../../AGENTS.md), the [TOC](../../../Batata%20Hide%20and%20Seek.toc), and [Core.lua](../../../Core.lua).

- Use matching addon directory and TOC names. Keep tests, documentation, and agent skills outside runtime loading.
- Treat the restore snapshot as recovery state. Store it before the first CVar write and clear entries once their original values are in effect. Leave failed entries available for retry.
- Verify that interrupted activation rolls back earlier writes. Check logout and `/reload` separately from returning to the game world and finishing pending combat restoration.
- Start debugging with the build, addon version, combat state, failing CVar or API, and the relevant event. Limit diagnostic collection to this addon's state.
- Run the [toggle tests](../../../tests/toggle_test.lua) and [formatting checks](../wow-addon-api/references/lua-formatting.md). Record client-only checks separately from the mock results.
