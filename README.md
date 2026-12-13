Act / Pause / Retreat Test 1 (November 4, 2026, testing branch): `//trust pause` retains following and configured Fan Out; `//trust toggle` switches local Act/Pause. `//trust ready` asks others to assist/follow you and Act while preserving your Active/Paused state. `//trust standdown` Pauses everyone and gathers others around you. **`//trust stop` is now party-wide retreat:** disengage and close-follow the assist/party anchor at 0.3 yalms without Fan Out; `stopall [party]` has the same scope. Act releases retreat. Stick takeover uses local Pause and its existing movement release. Install on every participating client; no AHK changes. Host simulations passed; native FFXI acceptance pending. See [current status, installation, rollback and tests](TESTING.md).

AutoEngage Aggro Test 1 (November 4, 2026, testing branch): opt in with `//trust set AutoEngageMode Aggro`; inspect with `//trust aggro`; return with `//trust set AutoEngageMode Always`. Assist leader targets take priority; otherwise defend observed threats to party members and alter egos. Active pulling retains ownership. Always remains the default. Requires the latest Act/Pause + Follow receipts build (`80b46199`); live combat acceptance pending. See the current status and installation/rollback instructions in [TESTING.md](TESTING.md).

Integrated movement Test 1 (October 25, 2026): main menu > Movement offers Send (default) and Ready, enabled/quiet options and Status counters. Replaces the separate trustmovement receiver; unload that addon before testing. Matching personal xivcrossbar sender required. Preserves RC3 Follow me then Assist me actions. See [install and testing](docs/MOVEMENT-SEND-READY-TEST1.md). Native acceptance pending.

Menu layout (October 25, 2026): Config > Menu > Menu layout offers Condensed (default) and Full. Save, close and reopen the menu to apply. Condensed opens job Settings directly, with Modes last and Status hidden. Full restores job landing pages and the hidden Commands/GearSwap/Shortcuts/Language entries, with character tools accessible through jobs. Mode persistence is identical in both layouts.

Character tools (October 25, 2026): in Condensed, Following, Alter Egos and Paths are on the main menu. Follow, Auto Zone and Alter Ego summoning choices persist for the character across job/profile changes. On first load they adopt the current job choices; later saves use addon config. Food, custom Gambits and Pulling remain job-owned. Path recordings stay in data/paths; selecting a job does not start replay.

Menu simplification (October 25, 2026): Condensed main/subjob selections open Settings directly, with Modes last. Status stays on the Full job landing page. Full restores Commands and Config GearSwap/Shortcuts/Language. Gambit descriptions show action before target and conditions.

Fresh preference defaults (October 24, 2026): PartyChatMode Off for every job, sounds Off, menu autosave On, adjacent menus On, IJKL navigation Off. Existing saved preferences are retained. Direct controller menu input does not require IJKL. Follow distance remains 1.

Menu toggle (October 23, 2026): bind `trust menu` as an addon command to open the main menu when closed or save eligible drafts and close all Trust menu levels when open. Invalid drafts keep the editor open. Explicit `trust menu open` and `trust menu close` remain available.

Fresh installation database Fix 1 (October 23, 2026): corrected empty data-directory packaging and startup creation order. SQLite open/copy failures now report the failing path. Use the corrected full package; existing new settings can remain.

Fresh installation batch (October 23, 2026): see [the clean-install guide](docs/FRESH-INSTALL-20261023.md) for Killala and Franklet. Includes all cumulative runtime changes and a reversible folder-backup procedure. Explicit defaults registration and startup mouse guards are included; native acceptance pending.

> Starter defaults Test 1: [setup and behavior](docs/STARTER-DEFAULTS-TEST1.md). Existing profiles adopt explicitly with `//trust defaults apply`; controller update retained. See TESTING.md for current status.

> Controller menu Test 1 (October 22, 2026): paired direct Trust navigation. See [docs/CONTROLLER-MENU-TEST1.md](docs/CONTROLLER-MENU-TEST1.md) and the current status in [TESTING.md](TESTING.md). Native acceptance pending.

# Trust

### Coordinated party commands

`//trust ready` makes receiving party clients assist this character and starts Trust on the other participating clients. This character keeps its current Start/Stop state. It keeps existing following. `//trust standdown` stops Trust actions and has the other receiving party clients follow this character; following while stopped has no Fan Out. Both print one color-coded request acknowledgment. Sending requires IpcMode All/Send; receiving follows each client's existing All/Receive setting. A sent request is not remote confirmation; a client that cannot follow reports its own failure while remaining stopped.

The stick fires once after switching FFXI characters: with the default movement preferences it stops local Trust/following and requests Follow Me. Returning to neutral or visiting the desktop does not rearm it. Mute keeps its explicit leadership handoff. Repeated Start and unchanged Follow requests preserve active walking and formation.

Pet visuals are hidden by default, with automation/tracking unchanged. The compact hourglass/book are more opaque; the existing crystal animation remains.


## Party song gambits test 1 — 2026-10-19

The gambit ability picker now includes beneficial Bard songs under **Add > Self**
when they are in the current job's known spell list. Singing on Self uses the
song's normal party area. Enemy songs such as Requiem retain their target choices.

Add an inverted **Has one or more songs** condition for the selected song, place
song rules ahead of unconditional enemy actions, and avoid scheduling more songs
than your current capacity. For custom-gambit testing, turn AutoSongMode Off to
avoid competition with the dedicated Singer set; keep AutoGambitMode Auto.
See [the song gambit guide](docs/PARTY-SONG-GAMBITS.md) for exact steps, installation
and the alternative dedicated Songs setup. Uploaded character settings were
inspected as context and are kept separate from this runtime package.

One runtime file changes in this batch: GambitEditorStyle.lua. Compatible Test 5
users may copy only that file; the full folder also retains cumulative changes.
The menu status still identifies Menu options Test 5. BUILD.txt identifies this
song batch. Source/static verification does not replace live Windower/FFXI testing.

## Menu options test 5 — 2026-10-18

This full testing folder targets the pinned **Trust 17.7.3** runtime with our
cumulative changes. Back up your existing folder/data and follow
`INSTALL-MENU-TEST5.txt`; the upstream installer instructions
below are retained as historical/general documentation, not this test's update path.

Open **Config > Menu** to control three saved preferences (new defaults are On):

- **Save options on exit:** ordinary toggle, slider and single-choice editors
  apply/save when returning focus to the command menu, backing out, navigating
  to another page or closing the menu. Mixed options/text panels validate the
  completed text too. Modes save to the selected named mode set; widget position
  and layout editors retain their existing storage. Unchanged exits do not save.
  When On, successful slash-command changes to loaded job/addon settings and
  ordinary modes also save, and new eligible options panes open with list focus
  (not an activated field). Off preserves original entry focus and command-specific
  save behavior; it does not disable commands that already save explicitly.
- **Place editor beside menu:** the content panel opens immediately left of the
  right-hand command menu, with an 8px gap where the client window has room.
  Off restores the original separated placement. Bounds are checked on presentation;
  reopen after changing resolution. Oversized custom panels are not automatically scaled.
- **I/J/K/L navigate menus:** I = Up, J = Left, K = Down, L = Right in focused
  Trust menus. Existing arrows still work. Chat and focused text fields retain
  letters; Shift is preserved, other modified letter shortcuts are not remapped.
  Temporary chat-closed native bindings block IJKL from gameplay while a menu
  is open. Text editing keeps literal letters. Bindings are removed when the
  menu closes; no Windows key injection or permanent IJKL bindings are installed.

Escape first leaves an actively selected field using its original behavior;
leaving the enclosing options editor saves its valid draft. A brief `Saved.`
appears in the menu information bar and `Saved menu options.` appears in chat.
Confirm/Save buttons remain available.
If automatic saving is Off, use the explicit Save button to turn it back On.

Profile creation/renaming/selection, structural gambit editors, nested multi-select
pickers, command argument forms and language changes that reload Trust retain
their explicit actions. In particular, exiting the command browser never executes
a command. Automatic saving detects conflicting profile/root/option changes rather
than overwriting a stale draft. A write/callback error retains the dirty editor;
runtime values may already have applied before a failed write, so no success is claimed.

`//trust menu close` saves eligible options and closes the menu immediately.
`//trust menu discard` closes without committing the pending editor draft;
it does not undo earlier saves or already applied runtime changes.
Both commands are permitted while the menu is open. Other existing command
restrictions remain in effect. Autosave does not run merely because chat opens
or Windows focus changes. New ordinary menu behavior does not implement Manual Override.
`//trust menu status` identifies this menu test build and its three saved options.

For save diagnosis, `//trust menu trace on` enables a quiet-by-default diagnostic
session: each meaningful editor/save event prints a `[menu trace]` chat line.
The last 120 events remain in memory. Reproduce the edit/exit/reopen problem,
then `//trust menu trace dump` writes `data/logs/menu-save-<character>.log`.
`off` stops collection, `clear` clears the retained session, and `status` reports
its state. Tracing resets Off on reload; dump before reloading. Trace values are
bounded summaries; write-return events report handler completion, not disk readback.

Menus now permit help/status/version, start/stop/startall/stopall/toggle, and
existing UI commands without requiring a valid draft. Assist/follow, ordinary
`set`/`cycle`, attack controls, basic heal/pull/MB/nuke modes, and target controls
check eligible pending edits before dispatch. Heal alliance and buff/debuff auto/off
are also permitted. Clean Modes and ordinary scalar options editors then refresh
from live state, retaining cursor/scroll position and never replacing dirty drafts.
Grouped/structural editors and replaced settings roots require reopening.
Profile selection/reload and unreviewed structural commands still
require leaving the editor first. Remote recipients apply their own menu guard.
`//trust combat [auto|mirror|off]` reads or changes combat positioning; bare
`//trust combat` reports its mode. It does not implement full Manual Override.

Modes loaded for the current character also accept direct commands:

- `//trust autoraise` and `//trust AutoRaiseMode` cycle AutoRaiseMode.
- `//trust autoraise Auto` and `//trust AutoRaiseMode Off` set its value.
- Mode names and listed values are case-insensitive. Multi-word listed options
  resolve to their canonical spelling; free-form string-mode text retains case.
- Registered commands take priority. `//trust combat` keeps its reporting behavior;
  `//trust CombatMode` cycles. No additional fuzzy abbreviations are guessed.
- Ambiguous aliases are rejected. Invalid values list available options. Modes
  absent from the current job are not invented. Autocomplete includes valid forms.
- Aliases route through existing set/cycle handlers, so mode locks, menu draft
  checks and profile-switch restrictions remain in force. With Save options on exit
  On, the modes actually changed by a successful command save into the current
  named mode set without resetting it or including unrelated temporary mode values.
  With Off, aliases remain runtime-only. A pending valid menu draft may save first.

Command autosaves report `Saved command changes.` (quiet follow/assist stay quiet).
No-op and unsuccessful commands do not trigger new writes. Existing successful
explicit writes are not repeated unless the command changes settings again afterward.
Follow distance (0–50) participates; follow/assist targets and paused-follow state
remain session controls. Profile/scenario loading, lifecycle/UI commands and remote
relays retain their own behavior; receiving clients save their own successful changes.
Failures identify the affected settings owner; other owners may already have saved.
There is no automatic retry or rollback of live actions. The opt-in trace also records
command-save completion/failure. Writer completion is not disk readback verification.

The reported Modes save-on-exit revert remains unresolved pending an in-game trace.
This package also includes the controller conversation's idempotent `//trust menu open`
and existing `//trust menu close`. Matching DirectLink Controls 9.8 provides the
R1+Triangle/R1+Square bindings separately; this package does not install Lua/AHK
controller files. The earlier handoff remains in `docs/R1-SQUARE-TRUST-CLOSE.md`.

Source/mocked regression checks pass; **Windows/Windower/FFXI acceptance is pending**.
See `TESTING.md` for the exact live checklist, compatible baseline and rollback.

Test 5 includes the DirectLink Open addendum below; do not overlay an older
Test 4 MenuCommands.lua onto Test 5. Controller Lua/AHK delivery remains separate.

## DirectLink explicit Open addendum — 2026-10-18

For the R1 controller shortcuts, this source addendum adds `//trust menu open`.
It opens the main menu when closed and preserves an already open submenu/cursor/
draft. `//trust menu close` retains eligible save/validation; invalid edits can
keep the menu open. Menu status includes `explicit open: true`.

Over an existing compatible Menu options Test 4 install, update only
`commands/MenuCommands.lua` and reload Trust. Existing Test 4 BUILD/install
records remain pinned to their original ZIP. This is a source addendum, not a
new full package. The matching XIVCrossbar/Controls 9.8 update supplies R1+Triangle
Open and R1+Square Close. Windows/FFXI acceptance remains pending.

## Summary

Trust is a Windower 4 addon for FFXI that turns your character into a Trust. It works for all [22 jobs](https://github.com/cyritegamestudios/trust/wiki/Trusts) and can attack, nuke, pull, skillchain, follow, roll, sing, and more, consolidating the functionality of EasyFarm, Cure Please, Rollbot, FastFollow and [many others](https://github.com/cyritegamestudios/trust/wiki#why-use-trust) into a single add-on. これは日本語でも機能します!

![image](https://github.com/user-attachments/assets/176fdd32-3d10-4664-8941-93f5c2887e73)
![image](https://github.com/user-attachments/assets/dd62282d-3424-4a34-9842-d33bd2049cb5)


## Donate
:star: Trust is a completely free addon maintained as a hobby project. If you're enjoying using Trust, consider [**donating**](https://www.buymeacoffee.com/cyrite) to show your support and keep it going! :star:

--------------------------------------------------------------------------------

## Support

Get help or request a feature in the [Cyrite Game Studios Discord](https://discord.gg/CfPxDy759J). Do NOT ask questions about Trust in game.

## Setup
You will need the latest version of [Trust](https://github.com/cyritegamestudios/trust) in order to use Trust.

### Recommended
1. Download and launch the Trust [installer](https://github.com/cyritegamestudios/trust/blob/main/Setup/TrustInstaller.zip). If you running Trust v10.0.8+, the installer should be in your `addons/trust/Setup` folder already. **Please move it to your Desktop. If you run the installer from within the Trust folder it will not work.**
2. If a Windows security popup appears, click "More Info" and "Run Anyway".
3. **Unload Trust from all characters (// lua unload trust).**
4. Follow the instructions in the installer.
5. To update, launch the installer again.

![image](https://github.com/user-attachments/assets/06b59159-b92e-483e-8f3e-7d9b5c32026d)


### Manual
1. Download the latest release of [Trust](https://github.com/cyritegamestudios/trust/releases) from GitHub (trust.zip under `Assets` at the bottom of the release page).
2. Unzip `trust.zip`, right click the `trust` folder, copy it and paste it into the `Windower/addons` folder. Note that this will *not* override your entire existing `trust` folder, only changed files.
3. If you have downloaded multiple copies of `trust`, the name of your folder might be `trust (2)`, `trust (3)`, etc. Rename this folder to be **Trust** if needed.
4. To update your version of Trust, repeat steps 1-3 above.

### Git
1. Create a folder named `Trust` in your `Windower/addons` folder.
2. Run `git clone git@github.com:cyritegamestudios/trust.git .` in that folder.
3. To update, do a `git pull`.

## Dependencies

Trust also requires the following addons, which can be installed through [Windower](https://docs.windower.net/addons/). **After installing all dependencies, run the `// lua list` command and ensure both appear in the list of loaded addons**:
* [Gearswap](https://docs.windower.net/addons/gearswap/) (vanilla or Selendrile)

If you are multi-boxing, you also need the following plugins:
* [dgVoodoo](https://www.bg-wiki.com/ffxi/DgVoodoo_Setup_Guide)
* [Sandbox](https://docs.windower.net/plugins/sandbox/)

## Post Install
1. Double check that the `Windower/addons/trust` folder exists.
2. Run `// lua r trust` and you're ready to get started!
3. _**You can configure your Trust through the menu by pressing down Control and the Numpad+ buttons.**_

## 日本のゲームクライアント
日本語版のGearSwap（`set_language('japanese')`）を使用している場合は、Config > GearSwapの下にある言語を日本語に更新し、保存してください。

![image](https://github.com/user-attachments/assets/e59c6cca-dc68-4828-94ac-e0453af15cb3)

Trustを日本語に翻訳したい場合は、Config > Languageの下で言語を日本語に更新し、保存してください。

![image](https://github.com/user-attachments/assets/e15a9bd1-bd9e-42b4-a7ff-c130eaa23e7a)


### Optional

6. Override [job settings](https://github.com/cyritegamestudios/trust/wiki/Job-Settings) to customize what your trust does using the [menu](https://github.com/cyritegamestudios/trust/wiki/Menu).

### Commands
See [Windower Commands](https://github.com/cyritegamestudios/trust/wiki/Commands), [Shortcuts](https://github.com/cyritegamestudios/trust/wiki/Shortcuts)

## User Guide

![image](https://github.com/user-attachments/assets/2824d737-d4f3-4f23-8c35-8527916bd175)

**NEW!** Trust documentation is now available at the [**Wiki**](https://github.com/cyritegamestudios/trust/wiki).

* [**Getting Started**](https://github.com/cyritegamestudios/trust/wiki/Getting-Started)
    * [**Menu**](https://github.com/cyritegamestudios/trust/wiki/Menu)
    * [**Commands**](https://github.com/cyritegamestudios/trust/wiki/Commands)
    * [**Shortcuts**](https://github.com/cyritegamestudios/trust/wiki/Shortcuts)
* [**How To**](https://github.com/cyritegamestudios/trust/wiki/How-To)
  * [Multi-Boxing](https://github.com/cyritegamestudios/trust/wiki/Multi-Boxing)
* [**Settings**](https://github.com/cyritegamestudios/trust/wiki/Settings)
    * [**Job Settings**](https://github.com/cyritegamestudios/trust/wiki/Job-Settings)
    * [**Conditions**](https://github.com/cyritegamestudios/trust/wiki/Conditions)
* [**Modes**](https://github.com/cyritegamestudios/trust/wiki/Modes)
  * [AutoEngageMode](https://github.com/cyritegamestudios/trust/wiki/AutoEngageMode)
  * [AutoBuffMode](https://github.com/cyritegamestudios/trust/wiki/AutoBuffMode)
  * [AutoFaceMobMode](https://github.com/cyritegamestudios/trust/wiki/AutoFaceMobMode)
  * [AutoDebuffMode](https://github.com/cyritegamestudios/trust/wiki/AutoDebuffMode)
  * [AutoSilenceMode](https://github.com/cyritegamestudios/trust/wiki/AutoSilenceMode)
  * [AutoSleepMode](https://github.com/cyritegamestudios/trust/wiki/AutoSleepMode)
  * [AutoDispelMode](https://github.com/cyritegamestudios/trust/wiki/AutoDispelMode)
  * [AutoEnableMode](https://github.com/cyritegamestudios/trust/wiki/AutoEnableMode)
  * [AutoFoodMode](https://github.com/cyritegamestudios/trust/wiki/AutoFoodMode)
  * [AutoAvoidAggroMode](https://github.com/cyritegamestudios/trust/wiki/AutoAvoidAggroMode)
  * [AutoFollowMode](https://github.com/cyritegamestudios/trust/wiki/AutoFollowMode)
  * [AutoHealMode](https://github.com/cyritegamestudios/trust/wiki/AutoHealMode)
  * [AutoDetectAuraMode](https://github.com/cyritegamestudios/trust/wiki/AutoDetectAuraMode)
  * [AutoMagicBurstMode](https://github.com/cyritegamestudios/trust/wiki/AutoMagicBurstMode)
  * [AutoNukeMode](https://github.com/cyritegamestudios/trust/wiki/AutoNukeMode)
  * [AutoPianissimoMode](https://github.com/cyritegamestudios/trust/wiki/AutoPianissimoMode)
  * [AutoPullMode](https://github.com/cyritegamestudios/trust/wiki/AutoPullMode)
  * [AutoRaiseMode](https://github.com/cyritegamestudios/trust/wiki/AutoRaiseMode)
  * [AutoRestoreManaMode](https://github.com/cyritegamestudios/trust/wiki/AutoRestoreManaMode)
  * [AutoRollMode](https://github.com/cyritegamestudios/trust/wiki/AutoRollMode)
  * [AutoShootMode](https://github.com/cyritegamestudios/trust/wiki/AutoShootMode)
  * [AutoSongMode](https://github.com/cyritegamestudios/trust/wiki/AutoSongMode)
  * [AutoSkillchainMode](https://github.com/cyritegamestudios/trust/wiki/AutoSkillchainMode)
  * [AutoStatusRemovalMode](https://github.com/cyritegamestudios/trust/wiki/AutoStatusRemovalMode)
  * [AutoAftermathMode](https://github.com/cyritegamestudios/trust/wiki/AutoAftermathMode)
  * [AutoTankMode](https://github.com/cyritegamestudios/trust/wiki/AutoTankMode)
  * [AutoTargetMode](https://github.com/cyritegamestudios/trust/wiki/AutoTargetMode)
  * [AutoTrustsMode](https://github.com/cyritegamestudios/trust/wiki/AutoTrustsMode)
  * [AutoZoneMode](https://github.com/cyritegamestudios/trust/wiki/AutoZoneMode)
  * [CombatMode](https://github.com/cyritegamestudios/trust/wiki/AutoCombatMode)
  * [FlankMode](https://github.com/cyritegamestudios/trust/wiki/FlankMode)
  * [IpcMode](https://github.com/cyritegamestudios/trust/wiki/IpcMode)
  * [SkillchainPropertyMode](https://github.com/cyritegamestudios/trust/wiki/SkillchainPropertyMode)
* [**Trusts**](https://github.com/cyritegamestudios/trust/wiki/Trusts)
    * [Bard](https://github.com/cyritegamestudios/trust/wiki/Bard)
    * [Beastmaster](https://github.com/cyritegamestudios/trust/wiki/Beastmaster)
    * [Black Mage](https://github.com/cyritegamestudios/trust/wiki/Black-Mage)
    * [Blue Mage](https://github.com/cyritegamestudios/trust/wiki/Blue-Mage)
    * [Corsair](https://github.com/cyritegamestudios/trust/wiki/Corsair)
    * [Dancer](https://github.com/cyritegamestudios/trust/wiki/Dancer)
    * [Dark Knight](https://github.com/cyritegamestudios/trust/wiki/Dark-Knight)
    * [Dragoon](https://github.com/cyritegamestudios/trust/wiki/Dragoon)
    * [Geomancer](https://github.com/cyritegamestudios/trust/wiki/Geomancer)
    * [Monk](https://github.com/cyritegamestudios/trust/wiki/Monk)
    * [Ninja](https://github.com/cyritegamestudios/trust/wiki/Ninja)
    * [Paladin](https://github.com/cyritegamestudios/trust/wiki/Paladin)
    * [Puppetmaster](https://github.com/cyritegamestudios/trust/wiki/Puppetmaster)
    * [Ranger](https://github.com/cyritegamestudios/trust/wiki/Ranger)
    * [Red Mage](https://github.com/cyritegamestudios/trust/wiki/Red-Mage)
    * [Rune Fencer](https://github.com/cyritegamestudios/trust/wiki/Rune-Fencer)
    * [Samurai](https://github.com/cyritegamestudios/trust/wiki/Samurai)
    * [Scholar](https://github.com/cyritegamestudios/trust/wiki/Scholar)
    * [Summoner](https://github.com/cyritegamestudios/trust/wiki/Summoner)
    * [Thief](https://github.com/cyritegamestudios/trust/wiki/Thief)
    * [Warrior](https://github.com/cyritegamestudios/trust/wiki/Warrior)
    * [White Mage](https://github.com/cyritegamestudios/trust/wiki/White-Mage)
* [**Roles**](https://github.com/cyritegamestudios/trust/wiki/Roles)
    * [Attacker](https://github.com/cyritegamestudios/trust/wiki/Attacker)
    * [BloodPacter](https://github.com/cyritegamestudios/trust/wiki/BloodPacter)
    * [Buffer](https://github.com/cyritegamestudios/trust/wiki/Buffer)
    * [CombatMode](https://github.com/cyritegamestudios/trust/wiki/CombatMode)
    * [Debuffer](https://github.com/cyritegamestudios/trust/wiki/Debuffer)
    * [Dispeler](https://github.com/cyritegamestudios/trust/wiki/Dispeler)
    * [Eater](https://github.com/cyritegamestudios/trust/wiki/Eater)
    * [Evader](https://github.com/cyritegamestudios/trust/wiki/Evader)
    * [Follower](https://github.com/cyritegamestudios/trust/wiki/Follower)
    * [Healer](https://github.com/cyritegamestudios/trust/wiki/Healer)
    * [Nuker](https://github.com/cyritegamestudios/trust/wiki/Nuker)
    * [Puller](https://github.com/cyritegamestudios/trust/wiki/Puller)
    * [Raiser](https://github.com/cyritegamestudios/trust/wiki/Raiser)
    * [Roller](https://github.com/cyritegamestudios/trust/wiki/Roller)
    * [Shooter](https://github.com/cyritegamestudios/trust/wiki/Shooter)
    * [Singer](https://github.com/cyritegamestudios/trust/wiki/Singer)
    * [Skillchainer](https://github.com/cyritegamestudios/trust/wiki/Skillchainer)
    * [Sleeper](https://github.com/cyritegamestudios/trust/wiki/Sleeper)
    * [StatusRemover](https://github.com/cyritegamestudios/trust/wiki/StatusRemover)
    * [Tank](https://github.com/cyritegamestudios/trust/wiki/Tank)
    * [Targeter](https://github.com/cyritegamestudios/trust/wiki/Targeter)
    * [Truster](https://github.com/cyritegamestudios/trust/wiki/Truster)




## Movement handoff quiet update (2026-10-15)

Follow/assist commands accept an optional trailing `--quiet`, for example
`//trust follow me --quiet` and `//trust assist me --quiet`. This suppresses
routine success acknowledgments locally and propagates quiet to IPC recipients.
Normal commands retain feedback; validation/IPC errors remain visible. Install
on each participating client. TrustMovement 0.1.1 enables quiet by default and
provides `//tm quiet off` for troubleshooting. Source/API behavior otherwise
remains unchanged; see TESTING.md for verification and the live-testing status.

TrustMovement's source is maintained with the controller transport in the
[XIVCrossbar fork](https://github.com/rerorriM-Mirrorer/xivcrossbar), under
`companions/trustmovement/`. Its movement bridge is `movement_signal.ahk` beside
the shared AHK wrapper. At installation, `trustmovement`, `xivcrossbar` and
`trust` are sibling folders under `Windower/addons`. Trust owns the optional
quiet follow/assist API; the companion owns movement-triggered invocation.

## Party Sneak and Invisible (testing)

Run one command on one party client:

- `//trust sneak` prepares Sneak.
- `//trust invisible` prepares Invisible.
- `//trust stealth` prepares Sneak first, then Invisible.
- `//trust stealth status` shows preparation state.
- `//trust stealth cancel` cancels preparation; on the issuer it releases the party.

Install the same testing patch on your participating clients and use IpcMode All
(`//trust set IpcMode All`). Stand nearby, unmounted and out of combat. Trust
briefly holds participating clients still and pauses job automation, restoring
their previous Act/Pause and follow behavior afterward. Stick takeover and newer
control commands take precedence. This is a one-shot preparation, with no ongoing
travel upkeep. It does not purchase items, dismount, approach distant members or
cancel existing protection.

Available methods are Accession with Sneak/Invisible when already in Light Arts
or Addendum: White, individual Sneak/Invisible, self Monomi/Tonko, Spectral Jig,
and finally Silent Oil/Prism Powder from inventory/temporary inventory. Normal
spell recasts up to 30 seconds are allowed to finish before using items. Ninja
tools must be available; universal tools require NIN main. Spectral Jig is skipped
when Sneak is already active. Hide and Camouflage are distinct effects and are
not substituted for Invisible. Other event/equipment consumables are not included.

Existing buffs are skipped. A caster covers others before themselves. Area
casting is chosen only when every uncovered recipient is within a conservative
9-yalm radius of the caster. Individual spells use a 20-yalm planning range.
An already-invisible character is not asked to act and lose that protection;
missing Sneak may therefore need a different caster or a manual adjustment.
Unresponsive party members may receive spells, but cannot be asked to use their
own items/abilities. Alter egos are excluded from travel preparation.

The final `[Trust] Stealth: Covered X/X` response counts observed buffs and names
missing coverage. Individual attempts are bounded at 15 seconds, the issuer
stops at 180 seconds, and a receiver releases a lost session at 190 seconds.
`//trust log` toggles existing diagnostics; `//trust log filter PartyStealth`
limits them to provider, method, target and buff-observation messages. In-game
behavior remains to be tested.

## Fork development changelog

- **2026-10-19 — Party song gambits test 1:** remove the inherited beneficial-song
  exclusion from the ordinary gambit picker; use existing job spell/target filters.
  Add setup guidance for self-area singing, song conditions and gambit priority.
- **2026-10-18 — Menu options test 5:** successful command settings/mode autosaves
  under the existing preference, named-set/runtime preservation, duplicate-write
  avoidance and quiet feedback; clean scalar editor refresh and options-list entry
  focus; preserve explicit structural/profile actions and manual drafts.
- **2026-10-18 — Menu options test 4:** full and suffix-free mode aliases with
  existing-command precedence, option validation and autocomplete. Preserve
  set/cycle locks, menu/profile guards and runtime persistence semantics.
- **2026-10-17 — Menu options test 3:** bounded opt-in save trace and export;
  menu-aware runtime command policy; combat positioning shorthand; clean Modes
  refresh after tactical commands; guard removal/reload of uncached list rows.
  Full source folder package; original autosave failure awaits live trace.
- **2026-10-17 — Menu options test 2:** scope native IJKL blocking to open menus,
  alongside arrows; restore menu bindings after text entry; add durable save
  feedback and editor draft state to menu status. Reported Modes save-on-exit
  failure remains under investigation; real AHK controller delivery is unverified.
- **2026-10-17 — Menu options test 1:** optional save-on-exit with validation,
  named-set/conflict guards and one owner write per changed departure; adjacent
  editor placement; text-aware IJKL directional input; menu close/discard;
  cumulative overlay retains earlier compact UI and quiet handoff support.
- **2026-10-15 — Quiet movement API:** opt-in quiet follow/assist flags across IPC;
  preserve ordinary command feedback and meaningful errors (details above).

- **2026-10-18 — DirectLink explicit Open:** add idempotent menu open for controller callers; preserve visible editors and existing close validation. Source addendum; native tests pending.


### October 22, 2026 — controller menu Test 1

Added paired direct controller navigation for Trust, contextual native-input suppression, session/release guards and status diagnostics. See docs/CONTROLLER-MENU-TEST1.md.


### October 23, 2026 — starter defaults Test 1

Consistent factory modes, SMN Carbuncle, empty factory hunting lists, explicit current-profile defaults adoption, and accurate Emergency-healing description. Existing saved profiles remain intact.


### October 23, 2026 — fresh installation batch

- Require the starter command explicitly during registration; tolerate an incomplete HUD or missing command overlay in mouse routing.
- Provide complete cumulative fresh-install instructions, preserving the old folder as a rollback backup.


### October 23, 2026 — fresh installation database Fix 1

- Create the writable data directory before opening databases and nested temporary directories.
- Stop on failed database copies/opens with path diagnostics; make database cleanup idempotent.
- Include empty runtime data directories in the complete ZIP without personal data.
# Shared Job gambits Test 1 — October 26, 2026

Job gambits now have a full editor with shared installation scope; Custom stays
local to the character's job profile. Job appears first, while Custom retains
execution priority. Death factory defaults now Disable. Subjob Settings omit
Food, Pulling and full Modes. See docs/SHARED-JOB-GAMBITS-TEST1.md for installation,
shared-file backups/conflicts, reload and native tests still pending. Flanking,
AutoDisengage and Pathfinder work remain deferred. No AHK change in this batch.
# Shared Pulling and sounds Test 1 — October 31, 2026

Main-menu Pulling shares targets/exclusions, 30-yalm detection and delay across
the installation; job actions and individual pulling modes remain separate.
Sounds are saved once for the installation. Movement and Profiles are inside
Config in Condensed menus. Shared/Legacy source choice preserves old lists;
import is explicit. See docs/SHARED-PULLING-SOUNDS-TEST1.md for patch installation,
commands, shared-save behavior and native acceptance still pending. No AHK change.


### Personal development: Movement Handoff Test 1 (2026-11-01)

Config > Movement offers **Stop my Trust on movement** and **Start others after follow/assist**, both Off initially. Enable both to steer the moved character with its Trust stopped while other IPC receivers follow/assist it and start. Existing first-movement-per-client-switch semantics and guards remain; no AHK update is required. Stop includes walking/native follow and current sequence movement. Start resumes eligible configured following. Whole-addon Stop pauses automated healing/buffs too and leaves game engagement unchanged.

**Automatic lock-on when engaging** defaults On; turn Off to suppress future Trust EngageAction lock-on requests, including Approach pulls. An existing lock must be removed separately. Movement Status reports all three preferences. `//trust handoff <party member name>` applies follow, assist and Start locally in order, refusing Start after setup failure. See TESTING.md for pending in-game tests.


### Personal development: Stuck Recovery Test 1 (2026-11-01)

Open **Config > Movement > Stuck Recovery**. Recovery starts **Off**; choose **Detour** to try it. Starting values: two seconds with less than half a yalm of displacement, two-yalm detours, two attempts, thirty-second pull-target cooldown. Pulling, Following and Paths each have a scope switch. **Pause** goes straight to the failure response without a detour.

After failed recovery, pulling skips that individual mob locally for the cooldown; following/path movement pauses with its destination retained. Use `//trust follow start` or `//trust path start` to retry a paused follow/path. Stop cancels recovery; the existing movement handoff still works. Enable diagnostics for short transition records in `data/movement/recovery-<Character>.log`; Stuck Recovery > Status reports the active mode/result. This is a bounded direction-change experiment, not terrain-aware pathfinding. See TESTING.md for installation and pending in-game checks.


### Personal development: Shared Save Compatibility Fix 1 (2026-11-01)

Shared Pulling, Sounds and Job gambit saving now uses Trust's existing SQLite module for writer locking and no longer requires LuaJIT/FFI. Unload/update/reload Trust on every client before editing. Standard-Lua replacement preserves a complete `.shared-previous` copy until the new file is verified; leave that copy in place after an interrupted save so recovery can restore it. Existing backups and stale-editor protection remain. Retry `//trust pull distance 50` or reopen the Pulling menu after installing.


### Personal development: Shared Save Compatibility Fix 2 (2026-11-01)

Shared Pulling saves now accept Windower lists' internal length metadata. This fixes `Invalid list index` when saving menu edits such as Distance 50. Existing names, target IDs, exclusions and other preferences are preserved; no settings reset is needed. Reopen the editor after updating and retry the save. Includes the SQLite compatibility fix from Fix 1.


### Personal development: Pulling menu Config first (2026-11-01)

Main-menu Pulling now opens with Config at the top; job-specific Pulling hides Config while keeping Actions and Modes. Existing saved values remain. Movement options are character-wide across jobs, including stuck recovery, and do not propagate to other characters; shared Pulling lists/distance/delay and Sounds remain installation-wide.


### Personal development: Recovery Config and Command Suggestions (2026-11-01)

Recovery is now directly under Config. It displays the saved Off/Detour/Pause selection correctly; existing settings are retained. Movement also displays its saved Send/Ready policy. Config > Command Suggestions exposes the existing visibility setting: turn it Off to hide suggestions and skip command matching/list rebuilding while typing. These preferences remain character-wide across jobs.


### Personal development: Responsive Approach and Movement defaults (2026-11-01)

Approach no longer waits two seconds before engaging/closing. Already-engaged requests for the same target finish immediately; new requests observe confirmation and time out if it never arrives. Pull target/exclusion names and their priority order now match without regard to capitalization, using whole names only.

The requested movement defaults are applied once as each character reloads: Stop self and Start others On, automatic engage lock-on Off, Recovery Detour for pulling/following/paths and diagnostics On. Later changes are preserved. Existing numeric recovery tuning remains. These settings still belong to each character across jobs; all clients adopt on their own next load rather than through live preference sharing.


### Personal development: Exclusions refresh and visible Recovery (2026-11-01)

Shared Pulling views now refresh when reopened, so command/other-client changes appear in Exclusions without rebuilding the whole menu. `//trust pull ignore list` shows the saved exclusions with scope/count; ignore feedback identifies shared vs legacy job storage. Legacy list length is maintained correctly.

Config > Recovery > Show recovery messages starts On for this testing batch and announces detours/retries. Turn it Off for quieter recovery; disk diagnostics are separate. New recovery messages use the BattleStations-style Trust prefix and fragment colors. Existing Trust messages have not all been converted.

- November 1, 2026: Movement and Recovery are at the bottom of the main menu; Config uses Autosuggest and places Sounds last. Settings storage is unchanged.

- November 1, 2026: Controller movement rearms after 100ms of neutral for local Trust Stop; first movement after switching clients retains party handoff. PS5 Extended mute requests that handoff explicitly. Requires matched AHK companions and Trust receiver. Stop on movement remains configurable; Trust Start resumes automation.

- November 1, 2026: Following distance supports 0.1–18 yalms in 0.1-yalm steps, displayed to one decimal. Saved distances/defaults are preserved; this adjusts stopping radius, not formation.

- November 1, 2026: Auto/All pulling now selects an available action before approaching its range, requests engagement alongside movement/action, and hands movement to combat on party claim. The blanket five-second pull cooldown is removed. Active pulls prioritize routine queued work while retaining higher-priority healing and manual Stop. Pull transitions use Recovery verbosity/logging preferences; see TESTING.md for native acceptance checks. Follow formation remains proposed.

- November 1, 2026: Following > Fan Out starts On and assigns small stable left/right/rear spots around the chosen follow leader, scaled by each character's follow distance. Last observed travel direction is retained while standing. Turn Off for ordinary following; saved Off persists across jobs/reloads. Recorded paths and combat positioning are unchanged.

- November 2, 2026: `//trust stop` pauses job/pull/reaction actions while ordinary following continues without Fan Out, using the saved follow distance. Start restores Fan Out when enabled. Manual movement/mute takeover still cancels local following; Start or follow start resumes it. Recorded paths remain paused while stopped.

- November 2, 2026: First stick movement after switching characters requests follow only, preserving others' assist target and Start/Stop state. Mute retains explicit leadership (follow/assist/Start when Start others is On) and prints a local request acknowledgment. Later stick episodes remain local takeover. Requires the matching movement_signal.ahk; other AHK companions are unchanged.

- November 2, 2026: Added coordinated Ready/Standdown party requests with a single truthful request acknowledgment, state-aware Start/Follow, once-per-client-switch stick takeover (no neutral rearm), hidden pet widget by default, and compact hourglass/book alpha 155/230. Mute retains its existing handoff. Requires the matched movement_signal.ahk only; other AHK and L1 bindings unchanged.

- November 2, 2026: Ready now starts only the other participating party clients; the initiating character keeps its current Start/Stop state. Assist leadership and the request acknowledgment remain. Standdown, mute, stick and widgets are unchanged.

- November 2, 2026: Bare `//trust follow` is travel takeover: Stop local Trust, cancel local following/path/run, ask other IPC clients to follow, and print one formatted request acknowledgment. The client-switch stick signal calls this same handler. Explicit Follow Me/named Follow retain their prior meanings; no AHK change.

- November 4, 2026: Added `//trust act`, `//trust pause`, `//trust actall [party]`, and `//trust pauseall [party]` as direct aliases for Start/Stop. Stop still disables job actions but preserves close ordinary following without Fan Out; Toggle still switches Start/Stop. `//trust follow me` and bare `//trust follow` keep their established broadcasts and now request per-player follow receipts in IpcMode All. Replies distinguish accepted, rejected, and unconfirmed targets; one bounded retry can recover a missed initial request. A receipt confirms that the follow destination was accepted, not that the character physically moved. No changes to saved settings, AHK, combat targeting, or positioning.


### November 4, 2026 — AutoEngage Aggro Test 1

- Added opt-in defensive party combat targeting with assist priority, party/alter-ego evidence, bounded event memory, stable selection and claim/validity checks. Existing combat role/queue paths and pull ownership remain in use. Always remains the default.
- Added read-only `//trust aggro` diagnostics and selector, integration and attacker regression simulations. No personal settings, assets, AHK or positioning changes. Native FFXI acceptance pending; see TESTING.md for exact host verification and known test-harness limits.


### November 4, 2026 — Act / Pause / Retreat Test 1

- Split local Pause (following and configured Fan Out retained) from party-wide retreat Stop (disengage request, canceled combat/path work and temporary close-follow). Toggle only uses Act/Pause; stick/mute takeover uses local Pause and existing motion release.
- Ready now orders assist/follow/Act on others; Standdown Pauses everyone and follows the issuer. Added labeled “Stand ready!” / “Stand down!” request acknowledgments, session control status, menu access and Pause movement labels.
- Preserved saved follow distance/Fan Out and existing command aliases where compatible; Stopall now shares party-retreat scope. Added production-method regression coverage; paused path waypoint progression is gated. Native disengage, pet and multibox acceptance remain pending.


### November 7, 2026 — White Mage menu Test 1

- White Mage Buffs, Debuffs, Healing, Ailments, Nukes and Pulling Actions open their relevant picker from Add. One confirmation appends the selection and returns focus to the new row.
- Buffs default to Self. Edit offers compatible Self, Ally and Both targets. Both checks Self first, followed by eligible party members in party order.

- White Mage menu Test 2 fixes focus teardown after selecting a buff, guards fixed command menus from missing scrollbars, and gives sibling views unique IDs during menu rebuilds.

- All-job menu test extends the direct role pickers and adds one-confirm Gambit and condition picking with command-column focus on return.

- Travel following now reports only the final [Trust] Following: X/X acknowledgment count.

- Added //trust fan [on|off] for local Fan Out and //trust fanall [on|off] to request the same setting across receiving clients. Bare commands toggle from the issuer's current setting.

### November 11, 2026 - BRD optional songs

- Song slots accept None anywhere and dummy songs can be cleared completely. Singing skips blanks in slot order and respects capacity; an empty set uses no singing abilities.
- Song editing shows the set name in its window header, remembers the edited set and saves confirmed choices to that set. Dummy songs remain shared across sets. Clear dummy selections to remove them; Reset still restores factory settings.
- Existing song choices and character settings are unchanged by installation. Back up settings before testing, since older builds do not support saved None slots.

### November 11, 2026 - BRD picker polish

- Clear replaces factory Reset in song editing and clears only the selected main-song slot. Removed the editor's Help action. Refresh threshold now allows 1-180 seconds.
- Dummy selections remain separate from main songs and shared across sets. Picker selections survive paging/filtering; invalid confirmations retain the prior value.
- Filter uses printable text input, bounded field/caret layout, Enter to apply, Escape to cancel and case-insensitive literal matching.

### November 11, 2026 - Mounted following

- Ordinary following and Fan Out support Mount and Chocobo status, including idle travel's input-overlay behavior. Mounting/dismounting resumes Always following. Pulling/path status restrictions and movement ownership are preserved.

### November 11, 2026 - Autosuggest command

- `//trust autosuggest [on|off]` toggles or explicitly sets saved local command suggestions. New settings default to Off; existing explicit preferences are preserved.

### November 11, 2026 - Mount all

- `//trust mount all` chooses from your state: mounted requests dismount everywhere; on foot requests mounting Raptor. Clients already in the desired state do nothing.
- `//trust mount all Raptor` always requests mounting; `//trust mount dismount all` always requests dismounting. Names with spaces are supported. All means receiving Trust clients, including clients outside the party.
- Group requests continue when the issuer cannot comply locally. Known local failures are reported; request feedback does not claim confirmed server completion.

### November 11, 2026 - Recoverable follow

- Ordinary following avoids recovery detours for small destination corrections and retries after farther obstruction instead of permanently pausing. Recorded-path and pull failure behavior is preserved.
- Recovery diagnostics record near-goal steering and follow blocker/retry transitions. Existing steep-drop height limits remain unchanged.

### November 11, 2026 - Fan Out elevation

- Always-follow travel with Fan Out on no longer has a vertical cutoff for formation or direct-follow fallback. The horizontal range remains 35 yalms. Fan Out off, recorded paths and Retreat keep their existing height behavior.

### November 11, 2026 - Command feedback

- Command responses use [Trust] labels instead of internal command class names, with heading/value separation and readable state colors. Errors retain their punctuation and quiet coordinated successes remain suppressed.
- Shortened common control, assist/follow, combat, magic burst, path, logging/sound, remote-request and job-command wording. Existing custom summaries and command behavior are preserved.

### November 11, 2026 - BRD support-job singing

- Song tracking/capacity/expiry conditions find the main- or support-job Singer. BRD subjob uses one-song capacity; main-BRD capacity behavior and saved song order are unchanged.

### November 11, 2026 - Party stealth preparation

- Added one-shot party Sneak, Invisible and combined Stealth commands, plus status/cancel. Coordinated magic/ability methods precede oil/powder fallback; real buff observations determine coverage.
- Preparation temporarily holds follow movement separately from manual takeover and restores prior control only if no newer control command supersedes it. No settings or ongoing travel upkeep are added.

### November 11, 2026 - Restore original notice colors

- Restored yellow system notices and explicitly requested message colors while retaining [Trust] labels and ordinary command formatting.

### November 12, 2026 - Movement handoff and parked Stop

- Movement settings independently request Follow, Act and Assist; Assist defaults off, existing Act preference remains. Quiet movement feedback includes asynchronous follow counts. Client/Neutral arming stays in XIVCrossbar; advanced Send/Ready remains delivery policy.
- Fresh stick signals take over local movement while retaining targets. Pause my Trust controls job automation; Follow off disables only party requests. Active movement is cancelled with ownership-aware input release.
- Stop/Stopall parks party movement/actions and requests disengage, replacing close-follow retreat. Automatic handoffs cannot unpark. Explicit Pause/Act releases park; fresh Follow is required to resume travel.
- Explicit Assist Me stands up resting recipients with /heal; standing clients are not toggled into rest. Install the same test patch on participating clients. Live verification remains pending.

### November 14, 2026 - Widget autohide

- `//trust autohide [on|off|<seconds>]` hides all Trust widgets together after a period without keyboard, mouse, controller or manual-movement input, and shows them again on the next input. Off by default; the default delay is 5 seconds (1-600). Trust's own follow and path movement does not count as activity. The delay pauses while a Trust menu is open or a widget is being dragged or used. `//trust status` reports the state.
- Hide/show only for now; a fade is planned separately. Source change only; live testing is pending (see TESTING.md).
### November 15, 2026 - Keep autorun on stick movement

- New Movement options, both Off by default: **Keep autorun on stick movement** (`//trust keepautorun [on|off]`) and **Autorun on/off messages**. With Keep autorun on, a stick takeover no longer sends the native `windower.ffxi.follow()` cancel while you are autorunning yourself, so you can keep steering left/right as FFXI normally allows. Trust still pauses itself, remembers its targets and releases anything it was running; a Trust-owned run and a native `/follow` of another character are still cancelled.
- With Autorun on/off messages on, Trust prints `[Trust] Autorun on.` / `Autorun off.` when your autorun changes (two matching samples, silent while Trust itself is running the character, silent baseline when enabled). Movement > Status now also reports both options and the autorun state Windower exposes.
- If Windower does not expose autorun on `windower.ffxi.get_player()`, Trust behaves exactly as before and says so once. Live FFXI behavior is pending; see TESTING.md.

### November 15, 2026 - Shared settings no longer overwrite each other

- Fixes "Others act on movement" (and any other saved Trust setting) flipping back after saves or `//am all reload trust` when several characters share one `data/settings.xml`. Two causes in Windower's config library: a save rewrote the whole file from the copy this client loaded at startup, undoing newer saves by other clients; and a character that only inherited an older `<global>` value (this file's `<global>` still says Off for Others act and Pause on movement) was rewritten as an explicit On.
- Saves now refresh from the file first and compare against `<global>`, then write. Nothing to configure; no new settings. Your existing `settings.xml` is not rewritten until a client next saves, and `<global>` is not edited by hand or wiped. Characters keep the values currently stored for them; the five characters stored as On in the backup stay On until you change them once more.
- Live behavior with the real Windower library is still pending; see TESTING.md.

### November 15, 2026 - Loading Trust during a cutscene

- Fixes `Trust.lua: attempt to index field 'main_job' a nil value` when Trust is loaded while a character is in a cutscene (Event status): the startup status check ran before the job trusts existed. No settings or behavior change otherwise.

### November 15, 2026 - Autorun detection fixed; Movement and main menu reworked; new option-list controls

- **Keep autorun** and **Autorun on/off messages** now read Windower's autorun direction (it is a direction, not a yes/no value, which is why the first version did nothing). Movement > Status shows the raw direction. Still pending a live check that the stick no longer stops autorun.
- **Movement menu** is reordered and renamed: Pause on movement, Request follow, Request assist, Request others act, Request feedback, Automatic lock-on when engaging, Keep autorun on stick movement, Autorun on/off messages. Request others act now defaults Off (characters with a stored value keep it); Request feedback replaces Quiet movement follow feedback with the opposite meaning, carrying over your current choice. Delivery policy (advanced) is removed; Trust always uses Send.
- **Main menu** order: Job, Subjob, Pulling, Following, Alter Egos, Movement, Recovery, Paths, Config. **Disable sound effects for this installation** moved from Config > Sounds to Config > Menu (still shared by every character).
- **Option lists:** the cursor stays visible; Left/Right and X change an on/off option, Left/Right adjust sliders and choices immediately, Up/Down save and move, Circle/Esc returns to the menu column. Left/Right no longer jump between the menu and the options. The cursor is redrawn on top of neighbouring menus.

- Left in the menu column goes back into the option list after Circle/Esc. New `//trust menu cursorfront [on|off]` diagnostic (and a re-creation count in `//trust menu status`) for investigating the controller menu flash.
- 2026-11-16 (Fix5): Act now lifts the stick-takeover movement gate and resumes following, so combat positioning (closing to combat distance) and return to camp work again after you steer a character.
- 2026-11-16 (Fix6): the stick takeover and pulls no longer treat the engaged battle menu as an open game menu (stick now pauses Trust in combat; no 3 s pull stall after kills); melee pulls stop flapping at the 2-yalm edge.

### November 16, 2026 - Flank combat mode

- New **Combat Mode: Flank** (Job > Combat > Modes, or `//trust set combatmode flank`). The character stands behind its target at the Combat > Config **Distance**, the same distance Auto uses. It only repositions once it has drifted about 50 degrees around the target, so it doesn't shuffle every time the target turns.
- While the target is attacking this character, or **Auto Tank Mode** is Auto, Flank acts exactly like Auto (keeps the distance, doesn't chase the back).
- A character on **Mirror** that assists a Flank character follows it behind the target, because Mirror stands near the assisted character.
- Live FFXI behavior is pending; see TESTING.md.

### November 16, 2026 - PLD pulls loose enemies off the party (Auto Tank Mode)

- With **Auto Tank Mode** on and engaged, a PLD now watches for enemies attacking other party members and pulls them back: **Banishga** when two or more are bunched together and no uninvolved monster is near enough to get caught, otherwise **Flash** on the enemy hitting the lowest-HP member, or **Provoke** if Flash isn't ready (needs a WAR subjob). It never runs toward an enemy (out-of-range enemies are skipped), never changes its engaged target, and leaves each enemy alone for 6 seconds after an attempt.
- PLD only for now. Live FFXI behavior is pending; see TESTING.md.
- Tank2: **Banish II** and **Banish** are now fallbacks after Flash and Provoke. Enemies attacking a party member's pet or a trust count as loose too.

### November 16, 2026 - Flank2: calmer Flank; tank helper priority

- Flank now moves at most every 3 seconds, allows 66 degrees of drift, and settles for 5 seconds after arriving. If it can't reach the back within 3 seconds (wall, obstruction), or moves 3 times within 9 seconds, it acts like Auto for 9 seconds before trying again.
- `//trust flank status` shows what Flank last did and why.
- The PLD tank helper's actions now run at high priority (ahead of buffs, gambits and ordinary cures; emergency cures, weaponskills and skillchains still first).

### November 18, 2026 - Follow requests skip characters in other zones

- Steering a leader, follow confirmations and `//trust follow me` are no longer sent to characters the party list shows in another zone, so parked characters stop printing "not a valid party member or is not in range". Typed `follow me` summaries list who was skipped.

### November 19, 2026 - Fan Out settles near walls

- A Fan Out follower whose slot is behind a wall now stops after about a second without getting closer, and stays put until the leader moves on or you steer the leader again. New Recovery setting **Fan Out settle time** (default 1 second).
- A fresh formation starts from the way the leader is facing instead of assuming east.
- Live FFXI behavior is pending; see TESTING.md.

### November 19, 2026 - Recovery in combat; longer detours

- Combat positioning (Auto, Mirror, and Flank when it holds Auto distance) now tries detours when something blocks it, and keeps trying for as long as you're engaged. Casting still holds it. New Recovery setting **Recover combat positioning** (on).
- Detours are checked every second. The first is 3 yalms and each one after is 3 yalms longer. The Stuck interval and Detour distance settings are gone; Maximum detour attempts now goes up to 8 (default 6).
- Following tries its detours 45 degrees back and to the side; pulling, paths and combat still step side to side.
- Live FFXI behavior is pending; see TESTING.md.

### November 19, 2026 - Flank3: Flank follows the fight, not the timer

- **Flank** now waits until the target auto-attacks one of your allies, then stands opposite that ally at your Distance. It moves again only when the target starts hitting someone else and you're more than 60 degrees off the new spot, or when you're out of distance. Spells and TP moves don't count. Until the first swing, and while the target is on you, it acts like Auto.
- With a party member on **Auto Tank Mode**, Flank ignores hits on everyone else and lines up only against the tank. Tanks announce themselves to the other characters quietly when Trust loads, when the mode changes, and on Act; `//trust flank status` lists them.
- If the spot can't be reached, Flank settles after about a second (trying once right against the target if needed) and stays until you move it yourself or the fight changes.
- The old 3-second checks, 5-second settle and 9-second pauses are gone. Live FFXI behavior is pending; see TESTING.md.

### November 19, 2026 - Flank3b: tanks announce properly; hate tools jump the queue; Holy

- Fixed: Auto Tank Mode announcements were rejected (the other characters printed a usage line and never learned who the tank is). `//trust flank status` now lists the tank.
- When Trust's action queue is full, a more important action (the PLD tank helper's Flash/Banish, an urgent cure) now replaces the least important waiting one instead of being dropped.
- The PLD tank helper uses **Holy** as a last resort after Banish.
- Recovery no longer has an Off/Detour/Pause switch; use the per-situation switches (pulling, following, paths, combat).

### November 19, 2026 - Combat distance from body edges (option)

- Combat > Config has **Measure from body edges**. When it's on, Auto and Flank keep Combat Distance between your body and the enemy's instead of between centres, so big enemies get the same gap as small ones. Lower Combat Distance when you turn it on (it can now go down to 0, which means touching).
- `//trust flank status` shows the target's size and yours, plus the centre and edge distances.
- Live FFXI behavior is pending; see TESTING.md.

### November 19, 2026 - Autohide that stays up in fights

- Widgets > Layout has **Autohide widget**: Off, On, or **Show When Engaged**. That last one hides the widgets when you're idle, like On, but keeps them on screen while you're engaged; the idle timer starts again when the fight ends. Also `//trust autohide engaged`.

### November 21, 2026 - Act waits for a fight; Actall

`//trust act` is now its own state instead of another name for Start. Under Act, Trust runs normally (following, Fan Out, Aggro watching), but job actions only enter the queue while a fight is on: you are engaged, your assist target is engaged, or, with Auto Engage Mode set to Aggro, a party member is engaged or an enemy is threatening the party. When the fight ends, leftover queued actions are cleared and the character keeps waiting in Act for the next one. With Auto Engage Mode set to Mirror, the assist target engaging is what lets the Mirror engage through. `//trust actall` assists you and puts every participating party client in Act, you included; it no longer sends Start and no longer takes a `party` argument. `//trust start` and `//trust startall` are unchanged: always acting, including healing and buffing between fights. Pause, Stop, Ready and Standdown are unchanged. Moving the stick still pauses the client you are driving, as before.

### November 21, 2026 - Crossbar toggles can see Trust's state

Trust now keeps a tiny file, `data/control-state-<server>-<character id>.txt`, saying this character's state (act, start, pause, stop or retreat) and the last party-wide request sent from this character (actall, startall, pauseall/standdown, stop/stopall). xivcrossbar reads it to switch its Ready / Stand Down and Start / Stop slots. The file is rewritten when something changes and every 5 seconds, and removed when Trust unloads. Nothing else changes in how Trust behaves.

### November 21, 2026 - Shorter mode commands

Modes named Auto...Mode can now be typed without both words: `//trust engage mirror` sets Auto Engage Mode to Mirror, `//trust raise` cycles Auto Raise Mode. The longer forms still work (`//trust autoengage mirror`, `//trust AutoEngageMode Mirror`, `//trust set AutoEngageMode Mirror`). Existing commands always win, so `follow`, `pull`, `buff`, `debuff`, `heal`, `nuke`, `target` and `statusremoval` keep their own commands; use `//trust autofollow off` and so on for those modes. On PUP, `maneuver` means Maneuver Mode (the set) and `automaneuver` means Auto Maneuver Mode. Names that could mean two modes are refused with both names listed. Autocomplete shows the short names.

### November 21, 2026 - Auto Engage: Defensive and Aggressive

Auto Engage Mode **Aggro** is now called **Defensive** and works the same: follow the assist target's enemy, otherwise defend the party from enemies attacking it. Saved profiles and commands that say Aggro still work and become Defensive.

New **Aggressive**: join the assist target's fight once the assist target is engaged (just targeting is not enough); otherwise join any enemy a party member is fighting; otherwise anything attacking the party. Characters keep fighting while any of these still has an enemy, even if the assist target disengages; Stop still disengages everyone. As with every Auto Engage setting, the enemy must already be in combat, and positioning after engaging is Combat Mode's job (Auto uses Combat Distance). `//trust engage aggressive`, `//trust engage defensive`. Act's fight check counts party fights and threats in both modes.

### November 21, 2026 - Party requests go to every client

`//trust actall`, `//trust ready`, `//trust standdown` and `//trust stop`/`stopall` now send their request to every Trust client on this PC, the same way `startall` and `pauseall` always have. Like startall, they work without a party: Stop always parks, and Ready, Act and Stand Down still set the state; assisting or following you only happens on clients that have you in their party. (Before, these four sent only to names in the in-game party list, so they needed a party.) The optional `party` word on `startall`/`pauseall` still uses the party list.

### December 8, 2026 - Summoning menu and Elemental Siphon (Siphon1)

On Summoner, **Settings > Summoner > Summoning** (was Blood Pacts) is now the top entry and opens the modes straight away: Auto Assault Mode, Buff Self and Party, Auto Avatar Mode, Avatar Min MP (default 20%: below this MP the avatar check is skipped), Replace Avatar (On: release a different pet to summon the Auto Avatar Mode avatar; Off: only summon when no pet is out), Auto Siphon MP (default 20%, or Off) and Auto Restore Mana Mode. Summoner no longer shows the full Modes list; other modes still work with `//trust set`.

Elemental Siphon now uses A's SmartSiphon logic inside Trust: it picks the best spirit you know for the day and weather, releases the current pet, summons the spirit, waits until it is out plus 1.5 s, uses Elemental Siphon (sending it once more if the game refused it), then releases the spirit; Auto Avatar Mode brings your avatar back. Trust does this on its own when MP drops below Auto Siphon MP (Auto Restore Mana Mode on, Siphon ready, not in town). `//trust siphon` does it now; `//trust siphon status|cancel|settle <s>|retry <s>`. The standalone SmartSiphon addon is kept in `extras/SmartSiphon` for reference; unload it when using this.

### December 9, 2026 - Party skillchains with closers (Chain1)

Trust can now plan skillchains for the whole party, using the planner from A's Boom addon. Each character's Trust shares its TP, weapon skills and ready Blood Pacts with the others (same PC), one of them plans a chain, and each character fires its own step from Trust. Characters with a step coming up pause their other Trust actions until it starts, so nobody starts a song in the middle of a window.

**Closers**: an ordered list of the abilities you want to finish chains, for example `//trust chain closer add Cioara:Predator Claws`, then `//trust chain closer add Clairvaux:Savage Blade`. The planner prefers a chain that ends with the highest closer it can reach and picks whoever is ready to open into it. `//trust chain fallback closers` (default) holds TP for a listed closer and makes other chains only when none of your closers is available at all; `//trust chain fallback any` makes the best other chain while closers are on recast. `//trust chain hold3 on` saves TP for a 3-step chain. AoE weapon skills are never used unless `//trust chain aoe on`.

It is off until `//trust chain on` (one client turns it on for all). Keep Trust's own Skillchains (`//trust sc`) off and Boom's skillchain coordinator off (`//boom sc off`); Boom keeps magic bursting. `//trust chain` shows the settings, your closers (ready, available or not seen) and the last plan.

Also: Summoner's Auto Avatar Mode summons between fights in Act now (before, it waited for the next fight).

### December 9, 2026 - Skillchains menu (Chain2)

The main menu has **Skillchains** (above Pulling; in the Full layout right after the job buttons). It shows your closer list, best first, each marked ready, available (someone has it right now) or unavailable. **Add** lists what the party can use right now (everyone's weapon skills and their current avatar's pacts; each Trust shares its list every few seconds); new closers go to the bottom. **Toggle** turns one off without removing it, **Remove**, **Move Up** and **Move Down** edit the order, and **Settings** has Party Skillchains on/off, When no closer is ready (Hold for closers / Any chain), Hold TP for 3-step chains, Allow AoE weapon skills and Pause other actions before my step. Every change reaches all your clients.

### December 10, 2026 - Ward Wait (Ward1)

Summoner's Auto Avatar Mode no longer stands aside for every missing Blood Pact: Ward in your Buffs list. It now waits only for a missing ward that can actually be used right now (Blood Pact: Ward ready, enough MP, its avatar learned), and only for **Ward Wait** seconds (Summoning menu, default 15 s; 0 s never waits). After that, or when the ward lands, your Auto Avatar Mode avatar is summoned as usual.

### December 11, 2026 - Combat page (Combat1)

Choosing **Combat** in a job's settings now opens one page right away: Auto Engage Mode, Combat Positioning Mode (the old Combat Mode), Combat Distance, Mirror Distance and Engage Distance. Changes save when you leave the page; **Reset** sets the distances back to 0, 0.5 and 30 yalms (modes stay). "Measure from body edges" is no longer in the menu and is on (Auto and Flank combat distance; following and Mirror still measure centre to centre). New profiles start with Combat Distance 0.

### December 11, 2026 - Movement: body edges and Move Priority (Move1)

The **Movement** menu has two new rows at the bottom. **Measure from body edges** (on) now covers Follow Distance, Mirror Distance and Combat Distance, so each is the gap between bodies rather than between centres; Path, Retreat and Fan Out slots still use centres. **Move Priority** (Low / Normal / High, default Normal) decides where combat positioning moves (Auto, Mirror, Flank) wait in Trust's queue: High puts them ahead of ordinary queued actions, Low lets everything else go first. Nothing that is already running gets interrupted. `//trust version` and the load message now show the test package (e.g. Test20).

### December 11, 2026 - Menu trace save fix

`//trust menu rendertrace save` (and `off`, which also saves) now writes the trace in small pieces instead of building it all in memory first, which failed with "not enough memory" on long captures.

### December 11, 2026 - Silence, Echo Drops, Mirror 0, chain timing (Silence1)

Trust no longer tries spells while silenced. On Summoner it also leaves the avatar alone (no summon, release or ward swap) and won't start Elemental Siphon until silence wears off. WHM and SCH Ailments get **Self: Silence > Echo Drops**, off by default; turn it on to use Echo Drops when you have some. Mirror Distance can go down to 0 (bodies touching with "Measure from body edges" on). Party skillchain steps now fire as soon as the window opens; `//trust chain grace <seconds>` sets a delay if you want one. The "GearSwap not detected" warning now shows the command that triggered it.

### December 11, 2026 - Bard menu, Following and Pulling pages, Conditions list, white flash (Menus1)

**Songs** is now the first entry in the Bard menu. It opens on your current song set; moving the cursor to another set makes that set current (the check mark moves with it), and Confirm on a set opens its songs. The Edit and Modes buttons are gone: the Bard modes (Auto Songs, Clarion Call, Nitro, Pianissimo) sit at the bottom of the **Config** page, under the resing and dummy-song settings. The song editor lists Song 1-5 first and Dummy Songs at the bottom, and it saves when you leave it, like other option pages. Deleting the current set switches to Default first.

**Following** and **Pulling** now open one page each, like Combat, with their modes at the bottom. Following: Follow Distance, Fan Out, Pause for Spells and Abilities, then Follow and Auto Zone. Main-menu Pulling: the shared Detection distance and Delay between pulls, then this character's pulling modes; Targets, Target IDs, Exclusions and the rest stay as buttons. A job's own Pulling opens on its pulling modes. Changes save when you leave the page.

The **Conditions** list now lays out its rows to fill its box. New menu pictures wait one frame after their picture is set before they show, to stop the white flash when a menu opens; `//trust menu flashfix off` turns that off for the session.

### December 11, 2026 - Songs cursor, Confirm opens Edit, job Pulling straight to Actions (Menus2)

**Songs** now always puts the cursor on your current song set, both when you open it and when you come back from a set. The song editor's buttons are Pianissimo, Marcato, Clear. In any gambit-style list (Gambits, Buffs, Debuffs, Healing, Ailments, Nukes, Pull Actions), **Confirm on an entry opens its Edit screen**; the Edit button is still there for now. A job's own **Pulling** (with shared pulling on) now opens straight into its pull Actions list; the pulling modes are on the main menu's Pulling page.

### December 11, 2026 - Confirm opens Conditions, Tags button, Movement holds Following/Recovery/Paths (List3/Edit2, Move2)

In any gambit-style list (Gambits, Buffs, Debuffs, Healing, Ailments, Nukes, Pull Actions), the cursor now starts **in the list on the first entry**. **Confirm on an entry opens its Conditions** straight away: the box is labelled with the entry ("Cure IV -> Ally"), the cursor starts on Add, and the buttons are Add, Remove, Invert, Edit and the new **Tags**, which opens the full editor (ability, target, tags). The list's Edit button is gone. Backing out of Conditions puts you back on the same entry. Songs also takes the cursor again when you back out of a set with Escape/Circle.

**Movement** now holds **Following, Recovery and Paths** as buttons on the right of its options; they are no longer on the main menu's top level (either layout). Movement's Save and Status buttons are gone: its options save when you leave the page, and the movement receiver status is now `//trust movement status` (or just `//trust movement`).

### December 11, 2026 - Conditions cursor and Confirm-to-edit, Movement button, Queue window (List4, Move3, Queue1)

**Conditions** now opens with the cursor **on the first condition**. **Confirm on a condition opens its edit screen**, so the Edit button is gone (buttons: Add, Remove, Invert, Tags). A condition Trust sets for a list (for example a Buffs entry's "doesn't have this buff") or one with nothing to set says so in chat instead. Backing out of a condition's edit screen puts you back on that condition.

**Movement** has a **Movement** button at the top of its column. Following opens in place under the same column; the Movement button brings the Movement options back.

New **Queue** window: what Trust is doing on this character right now, the next few actions in the order they'll run, why nothing new is starting (**Holding**: off, parked, you are moving, your action, chain step, Act waiting for a fight, silenced), and what just ended (**Last**: done, failed, or skipped). It only reads the queue; it changes nothing. Drag its title to move it (saved per character). `//trust queue` prints the same in chat; `//trust queue off` / `on` hides or shows the window (saved, on by default); `//trust queue next <0-8>` sets how many waiting actions it lists (default 3).

Test30: fixed an error (`collection_view_data_source.lua:273`) the new Queue window raised on its first draw when Trust started or entered Act.

### December 12, 2026 - Party view in the Queue window (Queue3)

Every character now sends its queue to the others. The character the others **assist** (your leader) shows their queues in its Queue window, under each character's name: what each one is doing **Now** and why it's **Holding**. It turns on by itself when someone assists that character and off when nobody does. A character that goes quiet for a few seconds shows "(no update)" and drops off after 30 seconds. Characters keep sending even with their own Queue window off, so you can run `//trust queue off` on the others. `//trust queue` now also says who assists you and who it hears from.

### December 13, 2026 - Queue colours, Move Priority Higher/Highest, Skillchains rows, quieter Trust (Test32)

**Queue window:** no more "Now:" and "Next:" labels. The running action is white, queued actions are soft yellow (the menu's selected colour), **Holding** is soft red and sits where the running action would be, and **Last** stays until the next action ends. Moving your character with the stick no longer shows as "Holding: you are moving": Trust only stops its own movement after a stick takeover, and `//trust queue` says so.

**Move Priority** has two new settings. **Higher** ranks combat positioning with main-job cures, songs and weapon skills. **Highest** ranks it above everything and stops whatever Trust is doing (a cast included) to move; your own actions are never cancelled.

**Skillchains:** each closer shows its icon, the ability, then who uses it. Closers that are off, or that nobody in the party has right now, are greyed out. The info line says On/Off and whether it's ready.

**Quieter Trust:** no "newer version" check after load, and Trust no longer opens web pages. Help has Commands (listed in chat) and Debug; the Donate and Discord buttons are gone.

**Recovery:** Fan Out settle time is fixed at 0.3 seconds and left the menu.

**Conditions:** Escape/Circle while editing a condition goes straight back to the Conditions list (saving a change first when "Save options on exit" is on).

### December 13, 2026 - Queue clarity, positioning after the stick, leader keeps its target (Test33)

**Queue window:** the current action is soft yellow, queued actions and Holding are white, finished ones grey. Results read **(Done)**, **(Failed)**, **(Timed Out)** (Trust stopped waiting for the game's confirmation), **(Interrupted)** or **(Skipped)**. A skillchain hold reads "Holding for Skillchain: <ability>". Your own actions show as the current action with "(Yours)". Moves say where and how far ("Flank > Crab 3.2y"). Your block shows up to five rows: what's waiting, then the most recent finished actions. The window is a bit wider. `//trust queue view full` shows every row for the other characters (`compact` goes back). `//trust queue debug on` records your and your pet's action packets so we can see what a pet command or summon really sends.

**Positioning after the stick:** once you're engaged and have stood still for about 2 seconds, Trust's combat positioning comes back on its own (Movement > "Resume positioning after stick", on by default). Following stays paused. Positioning is also checked whenever the enemy you're fighting acts, and `//trust movement check <seconds>` sets how often it checks otherwise (default 2).

**Targets:** on the party's leader (the character the others assist), switching targets no longer gets pulled back to Trust's old target.

### December 13, 2026 - One Last row, pacts need MP, Assault only with an avatar (Test34)

**Queue window:** at most one **Last** row, and it clears when you engage or disengage. **Holding** is soft yellow again.

**Skillchains:** a Blood Pact closer only counts as ready when the summoner has the MP for it, so the party no longer opens a chain the pact can't close.

**Summoner:** Assault is only used with an avatar out, never with an elemental spirit called for Elemental Siphon.

### December 13, 2026 - Quieter Siphon and skillchain messages, no queue timer (Test35)

**Summoner:** a new **Siphon Messages** option on the Summoning page. Off hides Elemental Siphon's progress lines; problems still show.

**Skillchains:** Settings has **Skillchain messages**: Chat (as before), Party (also in party chat), or Off. It's shared with every client.

**Queue window:** the current action no longer shows a running-time counter.

### December 13, 2026 - Auto Tank Mode sees who enemies are hitting (Test36)

**Auto Tank Mode** now knows whom each enemy is after, using the same target reader as EnemyBar2 (who it just hit, whom it's turning to face, and the game's own target field when it has one). The moment an enemy hits someone other than the tank, the tank reacts: **Flash, Provoke, Banish II, Banish or Holy** on that enemy first, then a **cure** on the member being hit if they're below 85% HP, and **Banishga** only when none of those can be used. Rescues rank with main-job cures. If the enemy has already gone back to the tank, the move is skipped. In the Queue window they read like "Flash > Crab (for Myrr)".

### December 13, 2026 - Tank cures first, pets optional (Test37)

**Auto Tank Mode:** after Flash and Provoke, the tank's next move is a **cure on the member being hit** when they're hurt (it draws more hate than a Banish): Cure IV below 50% HP, Cure III below 65%, Cure II below 75%, Cure below 85% (Test38). Then Banish II, Banish, Holy, and Banishga last. Pets can't take cures, so they're never cured. Enemies attacking **pets** are only pulled off with the new **Auto Tank Pets** mode set to On (Off by default).


### December 13, 2026 - Mirror stands between the member and the enemy (Test39)

**Mirror** combat positioning now triangulates. Instead of running straight at the party member you assist, a Mirror character heads for the spot that is Mirror Distance from that member and Combat Distance from the enemy they're fighting, on whichever side it already stands. When both can't be true at once (say the member is standing well back), Mirror Distance counts three times as much as Combat Distance, so you stay with your member and lean toward the enemy. It moves once the spot is more than 1 yalm away and stops within 0.6. With no enemy to measure from, Mirror works as before. `//trust attack triangulate` toggles it (also `on` / `off`, or a number to set the Mirror weight until Trust reloads); `//trust cycle MirrorTriangulationMode` works too. On by default.
