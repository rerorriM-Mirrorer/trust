# SmartSiphon TESTING.md

## Current test build - 2026-11-25 (`0.1.0-test4`)

**Host verification:** 40 deterministic simulations passed under Lua 5.1. Coverage includes the original 24 scenarios plus pre-Release and pre-cast MP checks, matching and unrelated packet results, opt-in retry and its cap, movement and spell-recast waits, competing input, cancellation and replacement, settings persistence, late Siphon confirmation, Trust queue replacement, same-name pet changes, and partial completion.

**Live checks pending with Trust and Failsafe active:**

1. Reload SmartSiphon and run `//siphon verbose on`. A normal run should show the summon, Siphon result, and Release or restoration.
2. With retry off, move during the spirit cast to interrupt it. Expect an interruption report as soon as the matching event is observed.
3. Enable `//siphon retry on` and repeat. Stop moving and expect at most one SmartSiphon retry. Repeat while continuing to move or pressing another action. The pending retry should expire or yield.
4. Try an ordinary action refusal or a Trust queue delay. SmartSiphon should observe a successful replay or report the unconfirmed step. A named Trust replacement is reported when its chat notice is visible to SmartSiphon.
5. With an avatar out, try Siphon below the chosen spirit's MP cost. The existing pet should remain summoned.

---

## Previous test build - 2026-11-12 (`0.1.0-test3`)

**Source:** Local SmartSiphon working repository, branch `feature/reset-on-press-restore-opt-in`; code/test commit `6dce153` (not pushed; no standalone SmartSiphon GitHub repository found). The ZIP is the complete installable standalone addon; XIVCrossbar itself is not modified.

### Intended behavior

- Every bare `//siphon` immediately discards the previous SmartSiphon sequence before consulting the current character/pet and ability recast; never reject with "Already running". A replaced sequence announces itself in the chat log.
- If Siphon is on cooldown, stop issuing commands; do not release another pet. This intentionally discards any pending old cleanup or resummon as well.
- When ready, score all known and level-appropriate spirits from day/weather, prefer a summoned spirit in a tie, and perform Siphon with the chosen spirit. Release a different avatar or spirit first, even when engaged; do not release unknown pets.
- If the chosen spirit is already out, use Siphon without summoning it again.
- After Siphon, release the chosen spirit and retain **no pet by default**, even if it was the original pet.
- `//siphon restore on` optionally remembers and resummons the original pet. `//siphon restore off` is the **persistent default**; status and help report this clearly.
- Timeouts use wall-clock elapsed time (`socket.gettime` when available, `os.time` fallback), avoiding CPU-time hangs. `//siphon` can be pressed at any time to start a fresh attempt instead of waiting for a timeout.
- No automatic retries, no `/SCH` storms, no XIVCrossbar code changes.

### Static and simulated checks

Run `texlua tests/run.lua` from within `SmartSiphon`, or use a Lua interpreter with `package.preload` support. On 2026-11-12, **24/24 deterministic simulated checks passed**. They cover the original spirit scoring and recast safeguards plus: restoration opt-in and off, persistent saved setting, engaged-pet release without resummoning, existing correct spirit siphoned then released, wrong spirit replaced, repeat during summon and Release, repeat when spirit is already summoned, abort-on-repeat during cooldown, retrigger after canceled/interrupted summon, wall-clock timeout restart, and no inadvertent commands after cooldown appears.

`texlua` successfully parsed/executed the revised Lua code in the simulation. These checks do not establish Windower API compatibility or correct live in-game timing. A Lua 5.1 `luac` binary is not installed in the current execution environment.

### Live-test sequence (not yet performed for test3)

1. Back up any modified character settings, extract this `SmartSiphon` folder into `Windower/addons/`, reload it, and run `//siphon status`. Verify `Restore: off` with the five learned spirits.
2. With no pet and Siphon ready, press Siphon once; expect best learned spirit, Siphon, Release, and no pet afterward.
3. With a matching spirit already summoned, press Siphon; expect no summon spell, Siphon, and Release.
4. With an avatar or incorrect spirit already out (including an engaged avatar), press Siphon; expect Release -> best spirit -> Siphon -> Release, **no resummoning**.
5. Run `//siphon restore on` and repeat with Garuda. Expect Garuda restored after Siphon but no automatic Assault. Then `//siphon restore off` and verify the setting survives `//lua reload SmartSiphon`.
6. Interrupt an elemental-spirit summon, then immediately press `//siphon` again. It must not claim "Already running"; it should re-evaluate and retry. If the previous cast is still executing, FFXI might reject the overlap; report the exact chat messages.
7. Press `//siphon` again between Release and Siphon, and again while the original session is waiting for its spirit to appear; expect an immediate fresh attempt without old-stage commands.
8. During or after Siphon activation, press again when recast is up; expect the old cleanup to be cancelled with a recast message. The spirit **may remain out**; this is an intentional consequence of unconditional reset.
9. Confirm normal XIVCrossbar custom action `siphon` linked to the Elemental Siphon JA still fires and displays its cooldown. No XIVCrossbar source files were changed.
10. Report any Siphon cast/spell interrupts that still timeout instead of announcing a specific interruption immediately; action-result packet handling remains unimplemented.

### User-reported live observations and request

- **2026-11-12:** User reports test2 was "working pretty well" but pressing Siphon again could yield "Already running" / "in the middle of a process" and lock out immediate re-use while the recast was ready.
- **Requested test3 behavior:** Restoration/resummoning of the original summon opt-in, **off by default**. Always release the selected spirit after Siphon in default mode. Every Siphon button press resets the existing addon sequence and makes a new decision from live pet, spells, conditions, and ability recast.

### Risks and open questions

- The addon can cease issuing *future* commands immediately; commands previously delivered to FFXI cannot be recalled. Rapid successive casts may overlap in-game and fail due to the FFXI action lockout.
- `//siphon` on cooldown now intentionally discards any pending cleanup; if the spirit remains summoned, the user can release it manually.
- Interruption packets are not decoded in this test build. Failed summons can still fail by observed timeout. Re-pressing `//siphon` replaces the waiting attempt without requiring cancellation or a timeout.
- In-game tests required before this build can replace the last user-tested version.

---

## Previous test build — 2026-11-02 (`0.1.0-test2`)

### Intended behavior

- Pressing `//siphon` while the original pet is **engaged** deliberately releases it by default. An engaged player is allowed too. The original pet is resummoned after successful Siphon, without automatically re-engaging or restoring its lost TP.
- Determine learned elemental spirit spells from Windower's `get_spells()` using `resources.spells[].en` and SMN job ID 15. The first five owned spells are Ice, Air, Earth, Water, and Light; newly learned Fire/Thunder/Dark join automatically.
- Score all known spirits based on day/weather (+10/-10 day, +10/-10 single weather, +25/-25 double weather), with current spirit and then Earth favored for ties.
- Track completion via pet presence/name and Elemental Siphon recast beginning; wait briefly after the JA before releasing the chosen spirit.
- An original matching spirit stays out. A different previous avatar or spirit is restored. No prior pet means the chosen spirit is released after Siphon.
- Never release an unrecognized pet or a different unexpected pet. On errors/timeouts, stop the sequence and report that recovery might be needed.
- No `/SCH` storm support in this build.

### Automated static/simulated checks

Run `texlua tests/run.lua` from the package folder (or any Lua interpreter supporting the test file). Tests stub Windower and resource functions and simulate game events. As of test2, 13 scenarios pass, including:

1. Firesday, no weather, five learned spells -> Earth neutral -> no pet retained.
2. Darksday, double light weather -> Light +15%.
3. Weather preference with an existing Garuda -> select, siphon, restore Garuda.
4. Matching pre-existing Air Spirit -> use and retain it.
5. Learning Fire Spirit -> choose Fire on Firesday.
6. No known spirits -> no actions.
7. Siphon recast -> no release or casts.
8. **Engaged Garuda, engaged player -> release Garuda, siphon, restore Garuda.**
9. Cancel after initial Release request -> no further commands.
10. Unexpected pet between steps -> no Siphon command.
11. Lightningday without Thunder -> neutral Earth fallback.
12. Thunder double weather with an unavailable Thunder -> safe neutral fallback.
13. Matching engaged spirit -> Siphon directly without unnecessary Release.

**Status:** 13 simulated scenarios passed under `texlua`. This is not actual Windower 4 or live FFXI verification. Static Lua 5.1 parser and live client tests are pending. Source version: `0.1.0-test2`. No git commit or branch reference is claimed for the local package.

### Live-test sequence (pending user observation)

1. On SMN with five known spirits, load `//lua load SmartSiphon`, run `//siphon status` and verify all five listed.
2. While idle without pet, activate `//siphon` on clear Firesday, Lightningday or Darksday; expect Earth as neutral fallback and no retained pet.
3. With an idle Garuda out, use Siphon; expect chosen spirit and Garuda restored.
4. **With Garuda actively fighting**, use Siphon. Expect Release, Siphon, and Garuda restored, but no automatic Assault.
5. With a matching elemental spirit out, use Siphon; expect no Release and spirit retained.
6. Trigger when ability still on cooldown; expect no Release.
7. Test a failed summon or interrupted spell: should time out without issuing unwanted further pet actions.
8. Create linked XVI/XIVCrossbar custom action (`siphon`, linked Job Ability `Elemental Siphon`), bind it to the original slot, and observe icon/cooldown and command dispatch.
9. Test normal XIVCrossbar job abilities elsewhere; no crossbar source files are patched in this build.
10. Report chat traces (`//siphon debug on`) and live observations before calling the build known-good.

## Cumulative development record

- **2026-11-02 test1 (initial unverified draft):** Self-contained scoring, observed pet/recast sequencing, command/status/help/debug, XIVCrossbar linked-custom-action approach, and 10 preliminary simulated checks. Initial guards prevented use with an engaged pet or player.
- **2026-11-02 test2 (current):** User intentionally changed desired behavior: interrupt an engaged pet by default. Removed pet and player combat guards. Corrected Windower spell/resource identifiers and added settling delay after Siphon activation. Extended simulated scenarios to 13. No known in-game tests or live outcomes yet.

## Corrections and retention

Record actual in-game observations with date, character, build, and expected versus observed behavior. Preserve prior reports. If a previous assertion proves wrong, strike it out and record the correction rather than silently deleting history.
