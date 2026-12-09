# SmartSiphon WORKFLOW.md

## Principles

Good grows. Prefer useful, understandable improvements to FFXI without overriding unrelated behavior. This standalone addon follows the shared development practices described by the current `WORKFLOW.md` in `rerorriM-Mirrorer/xivcrossbar` and the canonical NPCMirror `WORKFLOW.md`.

- Preserve known-good changes; develop untested versions as explicit test builds.
- Use Windower resources and documented APIs. Do not recreate job, spell, or day/weather tables when resource data is available.
- Prefer a small state machine observing the pet and ability recast over fixed multi-command waits. Keep delays only where FFXI action lockout requires them.
- Treat partial completion and interrupted combat as normal diagnosable results; never send an unrelated release or dismiss an unexpected pet.
- Use BattleStations-style chat conventions: colored heading (167), syntax (207), command prefix and arrows (200), separators (140), description (0), no unnecessary console help.
- Provide `help`, `status`, `restart`, `unload`, `cancel`, optional debug, and clear failure messages.
- Static/simulated checks are not in-game validation. Document remaining in-game tests and actual user observations before promoting to a stable branch.
- Preserve the cumulative testing record rather than deleting prior results; keep source, README, and tests aligned.

## Delivery

Testing packages contain `SmartSiphon.lua`, `README.md`, `WORKFLOW.md`, `TESTING.md` and optional `tests` in the installable `SmartSiphon` folder. Keep all client actions local by default, with no automatic IPC or multibox broadcasts. Installation should not change XIVCrossbar's existing native bindings; use a linked custom action in the same slot.
