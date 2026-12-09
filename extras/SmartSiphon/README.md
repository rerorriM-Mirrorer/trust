# SmartSiphon - 0.1.0-test4

A standalone Windower 4 addon for Summoner's Elemental Siphon. Scores the spirits you have learned against the current Vana'diel day and weather, chooses the best available one, and performs Siphon using observed pet/recast changes instead of a fixed macro chain. No `/SCH` or GearSwap dependency; GearSwap may still handle Siphon gear swaps.

## Install or update

Extract the `SmartSiphon` directory into `Windower/addons/`, replacing the previous test build's addon files. **Do not delete your existing `Windower/addons/SmartSiphon/data/` directory**, where Windower may keep your saved settings.

Load with `//lua load SmartSiphon` or reload a running copy with `//lua reload SmartSiphon`.

## What pressing `//siphon` does

**Every press abandons the previous SmartSiphon attempt** and examines the character's *current* state, even if the previous attempt was waiting for a spell or animation. It never says "Already running". It checks whether Siphon is ready before releasing a pet or casting a spell.

- If Siphon is **on recast**, nothing else is issued. The previous SmartSiphon attempt is still discarded, even if that attempt had not yet finished releasing the spirit or restoring a pet.
- If the **best available spirit is already out**, Siphon uses it directly; no additional summon is necessary.
- If **another spirit or avatar is out**, the addon releases it, summons the selected spirit, and uses Siphon. It releases engaged avatars too.
- If **no pet is out**, it summons the selected spirit, then uses Siphon.
- After successful Siphon, the selected spirit is **released by default**, including when it was already out before the command. No pet is retained by default.
- **Optional:** `//siphon restore on` records the pet present at the start of the attempt and resummons it after Siphon, including when that pet was the chosen spirit. Default is **off**, and the setting persists.

SmartSiphon reports confirmed interruptions, insufficient MP, an unconfirmed action, and partial completion. It checks summon MP before releasing the current pet and again before casting. A Siphon result packet can report the MP restored. A recast change alone leaves the MP return unconfirmed.

## Interruptions and retries

`//siphon verbose on` shows action requests, cast starts, pet changes, and retry decisions. `//siphon retry on` allows one new cast after a confirmed interruption of the selected spirit. The retry waits up to four seconds for the spell recast and a brief stationary interval. It checks Siphon readiness, MP, and pet state again. Another action request, a new Siphon press, or cancellation supersedes the pending retry.

Failsafe can still retry temporary refusals. SmartSiphon watches for the expected result within the current step's deadline. When Trust queue messages are visible to SmartSiphon, verbose mode can show when Trust queues its action, and the sequence can report a named replacement. Generic refusal messages serve as hints. Cancellation stops future SmartSiphon commands. Actions already sent or held by Trust or Failsafe can still run.

## Commands

| Command | Behavior |
| --- | --- |
| `//siphon` | Cancel old attempt and start fresh from the live pet, day/weather, and recast |
| `//siphon status` | Show learned spirits, preferred spirit, running stage, last result, and settings |
| `//siphon restore on` | Save pet-restoration option ON for future attempts |
| `//siphon restore off` | Save pet-restoration option OFF (**default**) |
| `//siphon restore` | Display current restoration setting without changing it |
| `//siphon cancel` | Stop the active sequence; leaves current pet as-is |
| `//siphon verbose on\|off` | Save plain-English progress messages (**default off**) |
| `//siphon retry on\|off` | Save the one-retry option for interrupted spirit summons (**default off**) |
| `//siphon debug on` / `off` | Extra decision and stage messages |
| `//siphon help` | Show command reference in chat |
| `//siphon restart` / `unload` | Reload or unload this addon |

The restore setting is captured when each sequence starts. Changing it does not retroactively alter an already-running sequence; the next `//siphon` press uses the new value.

## Spirit selection

The routine checks the character's learned and level-appropriate spells. Current spells Ice, Air, Earth, Water, and Light work now; Fire, Thunder and Dark are included automatically when learned. Bonuses: matching day +10%, opposing day -10%, matching single weather +10%, opposing single weather -10%, matching double weather +25%, opposing double weather -25%. Ties favor an already-summoned spirit and otherwise Earth, Air, Water, Ice, Light, Fire, Thunder, Dark. `/SCH` storms are intentionally deferred.

The addon does not release unrecognized pets. If the currently selected spirit disappears or an unexpected pet appears, the attempt aborts rather than releasing a pet it didn't summon.

## XIVCrossbar binding

No XIVCrossbar source modification is needed. Create a **Custom Action** in the XIVCrossbar binder using:

- Name: `Smart Elemental Siphon`
- Alias: `Elemental Siphon` (or `Siphon`)
- Command: `siphon` (**without `//`**)
- Linked action: `Elemental Siphon`, category **Job Ability** (`ja`)
- Icon: use the native Elemental Siphon icon

Bind this custom action over the ordinary Elemental Siphon slot. The action fires SmartSiphon but borrows the real job ability's display metadata, including recast. Load SmartSiphon separately on any character that should respond to the binding. This addon does not broadcast commands to other clients.

## Live-test precautions

Try a safe area first, especially while testing repeated presses. An engaged pet is deliberately released; it loses TP, and restoring it does **not** re-engage it automatically. If an attempt is replaced during cleanup and Siphon is already on recast, the selected spirit may remain out because the old cleanup was deliberately cancelled. You can release it manually, or wait for the next available Siphon. GearSwap or equipment scripts continue to operate independently.

## Changelog

- **2026-11-25 - 0.1.0-test4:** Track summon starts, interruptions and Siphon results, check MP before Release, report partial completion, and add verbose progress and an opt-in interrupted-summon retry.
- **2026-11-12 - 0.1.0-test3:** Every Siphon press resets old addon state; recast checked before issuing actions; defaults to releasing the chosen spirit and leaving no pet; persistent `restore on|off` option, default off; existing matching spirit now released after Siphon; true elapsed-time deadlines; short previous-Release settle protection; updated chat/status/help and 24 simulated scenarios.
- **2026-11-02 — 0.1.0-test2:** Engaged pet interruption ON by default, including when the player is engaged; fixed Windower `en` spell labels and numeric SMN job level lookup; added a settling buffer after Siphon before Release; expanded simulated tests.
- **2026-11-02 — 0.1.0-test1:** First independent addon, spell-based selection, day/weather scoring, timed state machine observing pet/recast state, preservation/restoration, chat formatting, status/debug/help and XIVCrossbar instructions. Unverified in FFXI.
