## Current Development Status — 2026-12-13 (America/Chicago), Mirror1 (Test39)

Branch `test/menu-batch`. STACK: ... -> @69c3d9b (Test36, installed, Live) -> @2f44702 (Test37) -> @5c34bf3 (Test38, delivered) -> @d3b0d84 Mirror1 + this docs commit. installed_base: 69c3d9b. Package Test39 = files changed since 69c3d9b (cumulative over Test37/38).

**A (2026-12-13 08:48).** Mirror triangulation next: Mirror Distance from the member weighted above Combat Distance from the target, so members don't overlap or crowd the enemy.

**What changed (Verified by host tests/reading).**
- New `cylibs/movement/mirror_triangulation.lua`: solve() = weighted alternating projection onto two rings (Mirror ring around the assisted member, Combat ring around the enemy), starting from where this character stands (picks its side); exact intersection when the rings meet, weighted compromise when they don't. plan() reads the member, their target (member.target_index, then ours; enemy alive, spawn_type 16, within 30 yalms of the member), radii via combat_distance.effective (body edges per the Movement setting).
- New `cylibs/conditions/mirror_position.lua` ('move' / 'legacy') and `cylibs/battle/mirror.lua` (RunToLocation to the spot, face the enemy, stuck recovery tagged combat).
- `combat_mode.lua`: Mirror gambit 1 = triangulate; gambit 2 = old catch-up, only when triangulation doesn't apply (toggle Off or no enemy).
- `state.MirrorTriangulationMode` On/Off, default On (E7). `//trust attack triangulate [on|off|<weight>]`; `//trust cycle MirrorTriangulationMode`. Not yet on a menu page (Pending).
- `_addon.build` 'Test39 (Mirror1)'; README section.

**Tunables.** mirror_triangulation.MirrorWeight 3, CombatWeight 1, Iterations 30, TriggerDistance 1.0 yalm, ArriveDistance 0.6 yalm, MaxEnemyDistance 30 yalms.

**Checks.** check_syntax (lupa lua51) PASS on 6 changed/new files; mirror_triangulation_test 20 pass; suite 90 pass / 11 fail, same 11 known.

**Pending.** Live test of Mirror1 (and the Test37/38 tank cure list if not yet tried). Followers assisting the same member may pick the same side (each picks its nearer intersection); watch for overlap. Next: Heal1 (healer claims), Range1, Ailments1, Potency1.

## Current Development Status — 2026-12-13 (America/Chicago), Tank3b (Test38)

Branch `test/menu-batch`. STACK: ... -> @69c3d9b (Test36, installed, Live) -> @2f44702 (Test37, delivered; likely never installed) -> Tank3b + this docs commit. installed_base: 69c3d9b. Package Test38 = files changed since 69c3d9b (cumulative over Test37).

**A (2026-12-13 08:45).** Keep Cure IV: all cures available, tiers moved up.

**What changed (Verified by host tests).** tank_util.CureTiers {50 Cure IV, 65 Cure III, 75 Cure II, 85 Cure}; CureOrder fallback Cure IV, III, II, Cure; Tanker knows Cure IV again. `_addon.build` 'Test38 (Tank3b)'. Everything else as Test37 (block below).

**Checks.** syntax PASS; tank_util_test 33 pass; suite 89 pass / 11 fail, same 11.

**Pending.** Test38 checklist (= Test37 list with the new tiers). Next: Mirror1 (triangulation), then Heal1 (healer coordination, design agreed in chat 2026-12-13).

## Current Development Status — 2026-12-13 (America/Chicago), Tank3 (Test37)

Branch `test/menu-batch`. STACK: ... -> @2032e43 (Test34) -> @f99a256 (Test35) -> @69c3d9b (Test36) -> Tank3 + this docs commit. installed_base: 69c3d9b (Test36, installed and Live per A 2026-12-13 08:31: "working so awesomely"). Package Test37 = files changed since 69c3d9b.

**Live (A, Test36).** Auto Tank Mode on the resolver works very well. A asked: the tank's cure on the attacked member should rank above Banish/Banish II/Banishga (draws more hate), sized Cure/Cure II/Cure III; pets can't be cured by magic; pet rescue as an option, off by default.

**What changed (Verified by host tests/reading).**
- Tank3: tank_util.choose order FirstOrder (Flash, Provoke) -> cure_for(member) -> LaterOrder (Banish II, Banish, Holy) -> Banishga. cure_for: no cure for pets, members at or above CureHpp 85, or beyond CureRange 19; first CureTiers entry the member is under (Cure III < 50, Cure II < 70, Cure < 85) if ready, else any ready of Cure III/II/Cure. Cure IV dropped from the Tanker. Party entries flag pets; loose_enemies skips enemies on pets unless ctx.rescue_pets (state.AutoTankPetsMode 'On'; new global mode Off/On, default Off).
- `_addon.build` 'Test37 (Tank3)'.

**Finding (Verified by reading attacker.lua).** No "out of range -> move closer" adjustment exists: Attacker counts message 4 (out of range) / 5 (unable to see) on the player's own attacks and, with AutoDisengageMode on, disengages after 5. Pending as its own item.

**Tunables.** tank_util.CureTiers {50 Cure III, 70 Cure II, 85 Cure}, CureHpp 85, CureRange 19; FirstOrder Flash, Provoke; LaterOrder Banish II, Banish, Holy.

**Checks.** check_syntax PASS on 3 changed .lua files. Updated: tank_util_test 30, tanker_role_test 17. Full host suite 89 pass / 11 fail, same 11 files.

**Pending.** Test37 checklist. Next candidates: healer coordination (tank cure first on the attacked member, claims), Healing/Ailments efficiency incl. Sneak/Invisible ordering, Mirror triangulation, out-of-range nudge.

## Current Development Status — 2026-12-13 (America/Chicago), Resolver1 + Tank2 (Test36)

Branch `test/menu-batch`. STACK: ... -> @2032e43 (Test34) -> @f99a256 (Test35) -> Resolver1 -> Tank2 + this docs commit. installed_base: f99a256 (Test35; A installing alongside Test36 per 07:18). Package Test36 = files changed since 2032e43 (cumulative over Test35, so A can install it over Test34 or Test35).

**A's ask (07:18).** Include the resolver now; adjust Auto Tank Mode: Banishga only after Flash/Provoke/Holy or applicable cures; any enemy that hits should count; once-a-second checks probably not useful with the resolver. Later: more /BLU tank options; Cover for PLD (move between attacker and member). A turned off Clairvaux's Flash gambit.

**What changed (Verified by host tests/reading).**
- Resolver1: cylibs/util/target_resolver.lua = enemybar2 targetResolver.lua at test/target2-2026-12-13@de1d28a, unchanged except a 3-line header (enemy_targets_test compares the body when the enemybar2 clone is present). cylibs/battle/enemy_targets.lua: EnemyTargets.new(env); observe(act) records the first target of any action by a spawn_type 16 actor (victim id + clock); target_of(mob, candidates) runs resolver.resolve with that hit, the game field when set (status 1, target_index > 0), facing, per-enemy memo; records dropped after ForgetSeconds 30. can_turn assumed true (enemy debuffs not tracked in Trust yet; Inferred small effect).
- Tank2: tank_util.victim(ctx, mob) uses ctx.victim_of (resolver) else target_index; loose_enemies stores mob.victim_index; choose order = single moves (Flash, Provoke, Banish II, Banish, Holy) on the first fresh loose mob in range, then a cure (Cure IV, III, II, Cure) on the member being hit when below CureHpp 85 and within CureRange 19, then Banishga (cluster rule unchanged). Tanker: own EnemyTargets; on_add subscribes WindowerEvents.Action and checks at once when a monster's action lands on anyone but the tank (throttle EventSeconds 0.3); timer backstop at most every PollSeconds 2; ctx party entries carry id/x/y/name and victim_of maps resolver ids to party indexes (pets included); priority ActionPriority.highest (999, Higher); validate also requires the enemy not back on the tank; display_name "<Move> > <target> (for <member>)".
- `_addon.build` 'Test36 (Tank2+Resolver1)'.

**Tunables.** EnemyTargets.Opts (facing_tolerance 0.15 rad, hit_seconds 4, facing_hold 0.6, blank_seconds 1), ForgetSeconds 30. tank_util.CureHpp 85, CureRange 19, CureOrder Cure IV..Cure; RetryDelay 6 s; ranges as before. Tanker.PollSeconds 2, EventSeconds 0.3.

**Checks.** check_syntax PASS on 4 changed/new .lua files. New: enemy_targets_test 9. Updated: tank_util_test 22, tanker_role_test 16 (doubles give party entities ids and positions; monster target_index 0). Full host suite 89 pass / 11 fail, same 11 files.

**Pending.** Test36 checklist. Not built: Cover/positioning between attacker and member; /BLU tank spells; Flank hold, AggroTarget and healers on the resolver; enemy debuff tracking for can_turn.

## Current Development Status — 2026-12-13 (America/Chicago), Quiet2 + Queue7 (Test35)

Branch `test/menu-batch`. STACK: ... -> @9d5e107 (Test33) -> @2032e43 (Test34) -> Quiet2 -> Queue7 + this docs commit. installed_base: 2032e43 (Test34, installed per A 2026-12-13 06:15 with Cioara's debug log). Package Test35 = files changed since 2032e43.

**Live (A, Test33/34).** Cioara's debug lines (Verified in her log): Assault = me category 6 param 88 per use; Retreat 89; Release 90; summon Garuda = me category 8 start, then category 4 param 301; Predator Claws = me category 6 param 595 + pet category 7/13. Queue showed "Garuda (Done)", "Assault (Done)"; one "Assault (Failed)" right after A's own Retreat (A did it on purpose for the log; no change wanted). Running-time counter not useful to A. A turned off Clairvaux's Flash gambit in Auto Tank Mode.

**What changed (Verified by host tests/reading).**
- Quiet2: state.SiphonMessagesMode On/Off (Summoning page, default On); ElementalSiphonAction default env say() drops non-error lines when Off. Skillchains > Settings "Skillchain messages" picker Chat/Party/Off -> chain setting announce local/party/off (shared via set_everywhere).
- Queue7: QueueViewModel.lines no longer appends "(Ns)" to Now (snapshot.now.seconds kept).
- `_addon.build` 'Test35 (Quiet2+Queue7)'.

**Finding (Verified by reading tanker.lua, tank_util.lua; enemybar2 Target2 log).** The Auto Tank Mode helper (Tanker role) picks "loose" enemies only from mob.target_index pointing at a party member; Windower reports target_index 0 for monsters (enemybar2 log, Verified there), so the helper finds no loose enemies and never acts (Inferred). AggroTarget (cylibs/entity/party/aggro_target.lua) already records enemy actions on party members (observe) and can supply that evidence now.

**Checks.** check_syntax PASS on 5 changed .lua files. New: quiet2_test 11. Full host suite 88 pass / 11 fail, same 11 files. Chain coordinator_test PASS (lupa lua51).

**Pending.** Test35 checklist. Next: Tank2 (helper from action evidence, event-driven) proposal to A.

## Current Development Status — 2026-12-13 (America/Chicago), Queue6 + Chain4 + Spirit1 (Test34)

Branch `test/menu-batch`. STACK: ... -> @ba3fa8f (Test32) -> @9d5e107 (Test33) -> Queue6 -> Chain4 -> Spirit1 + this docs commit. installed_base: 9d5e107 (Test33, installed and Live per A 2026-12-13 05:55: targeting "so much better", Skillchain hold reads better, `//trust movement check 5` + enemy-action checks "working great"). Package Test34 = files changed since 9d5e107.

**Live (A, Test33).** Full queue nice but five Last rows not helpful; Holding back to soft yellow; queue makes it easier to see why actions work or fail; Cioara's Assault fired on the elemental spirit during Elemental Siphon; Skillchains sometimes opens with a weapon skill when Cioara lacks MP for the Predator Claws close. Debug lines: on Cioara's log, not yet sent (the uploaded Myrr log has none; it shows several "Step 1 (...) timed out" chain stops).

**What changed (Verified by host tests/reading).**
- Queue6: QueueViewModel.LastRows 1 (at most one Last row); snapshot clears last_outcome/last_outcomes when the player's status changes (engage/disengage), tracked in queue.queue_view_status. HoldText Color.yellow.
- Chain4: coordinator:bp_mp_short(id, player): a pact whose res.job_abilities mp_cost (+ BP_MP_MARGIN 0) exceeds current MP is offered as not ready; so the planner doesn't pick it as a closer or open for it. Inferred: gear/merit cost reductions make the real cost lower, so this can be conservative.
- Spirit1: Summoner:get_conditions_for_ability adds HasPetCondition(Summoner.AvatarNames) for Assault (Default gambits get job conditions as Self conditions via DefaultGambiter). Spirits never match.
- `_addon.build` 'Test34 (Queue6+Chain4+Spirit1)'.

**Tunables.** QueueViewModel.LastRows 1. coordinator.BP_MP_MARGIN 0 MP.

**Checks.** check_syntax PASS on 4 changed .lua files. New: chain4_spirit1_test 13. Updated: queue_view_model_test, queue_widget_test. Full host suite 87 pass / 11 fail, same 11 files. Chain tests PASS under python lupa lua51 (new runner; planner_test + coordinator_test, before and after).

**Pending.** Test34 checklist; Cioara's debug lines for Assault and a summon.

## Current Development Status — 2026-12-13 (America/Chicago), Queue5 + Move5 + Target1 (Test33)

Branch `test/menu-batch`. STACK: ... -> @415b960 (Test31) -> @ba3fa8f (Test32) -> d912e71 Queue5 -> 60e2666 Move5 -> d453260 Target1 + this docs commit. installed_base: ba3fa8f (Test32, installed per A 2026-12-13 03:14: Skillchains list "looks good", condition Escape "works well"; Move Priority Higher on two characters and Highest on a third "feels good so far"). Package Test33 = files changed since ba3fa8f.

**Live (A, Test32).** Skillchains rows good; condition Escape/Circle good; Higher/Highest feel good so far. Reports: "(failed)" on Assault and Garuda though they worked; Cioara's target sometimes snaps back after switching; party members following don't engage (cause Unknown: nothing in attacker.lua checks following; needs `//trust queue` on the follower when it happens).

**What changed (Verified by host tests/reading).**
- Queue5: current action Color.yellow, next actions and Holding white, Last/Idle grey. Outcomes Done / Failed / Interrupted / Timed Out (ActionQueue:cleanup's stale-action clear, timing_out flag) / Skipped. Hold reason without seconds; Skillchain hold = "Holding for Skillchain: <step.name>" (coordinator:holding returns the step; PartyChain passes 'for Skillchain: ...'). manual_input sets queue.manual_now on pass/pass_cancel; snapshot shows it as Now "<name> > <target> (Yours)" during the 'your action' hold. Move labels: runto* -> "Move > Target N.Ny", flankrun* -> "Flank > Target N.Ny". Own block: MaxNext 5, Rows 5, History 5: waiting actions then recent Last rows (at least one unless the queue is full). ActionQueue.last_outcomes (5, newest first). QueueWidget Width 210, MaxChars 40. Party blocks compact (Now/Holding) or full (every row): QueueWidget.PartyView, widgets.queue_view, `//trust queue view full|compact`. `//trust queue debug on|off`: cylibs/actions/action_trace.lua records action packets from self and pet (8, newest first), shown by `//trust queue`.
- Why "failed" (Verified by reading): JobAbility completes on the player's action categories 6/14/15 or 3 with params 66/67/68/260/293; SpellAction on the player's category 4 for its spell id; summon = SequenceAction(SpellAction, Wait 2 s). Without that packet, ActionQueue:cleanup cancels after get_max_duration (5 s default) -> now "Timed Out". Which packet Assault/summons send: Unknown (debug trace to find out).
- Move5: cylibs/movement/resume_positioning.lua: when queue.movement_suspended, control Active/Act, not parked, engaged, and still (< 0.3 yalm) for 2 s, movement_suspended = false (following stays paused). Ticked from Trust.lua prerender. Toggle movement.resume_positioning (default true, Movement menu "Resume positioning after stick"). movement.check_seconds (default 2, 0.5-5) = CombatMode:get_cooldown; `//trust movement check <s>`. CombatMode:on_enemy_action: the current target's actions (categories 1, 4, 7, 8, 11) trigger check_gambits(ignore delay), throttled to 0.5 s.
- Finding (Verified by reading): takeover.is_movement matches gettype '^run'; FlankRunAction's gettype is 'flankrunaction', so Flank runs were never dropped by the stick gate (only RunTo: Auto, Mirror, Flank hold). Left unchanged. Start/Act also lift the stick gate (GeneralCommands resume_running).
- Target1: TargetMismatchCondition returns false on the leader (party assist target is self) while LeaderChoosesTarget (true): the Attacker's "mismatch -> Engage/Target" gambits no longer pull the leader back. Followers unchanged. Inferred cause of the snap-back.
- `_addon.build` 'Test33 (Queue5+Move5+Target1)'.

**Tunables.** QueueViewModel.MaxNext 5, Rows 5, History 5; QueueWidget.Width 210 px, MaxChars 40, PartyView 'compact'. ActionTrace.Size 8. resume_positioning.ResumeSeconds 2 s, StillYalms 0.3. movement_settings check_seconds 2 s (0.5-5). CombatMode.EnemyCheckSeconds 0.5 s. TargetMismatchCondition.LeaderChoosesTarget true.

**Checks.** check_syntax PASS on 17 changed .lua files. New: move5_target1_test 33. Updated: queue_view_model_test, queue_widget_test, queue_share_test, move_interrupt_test, stuck_recovery_wiring_test. Full host suite 86 pass / 11 fail, same 11 files. Chain tests not rerun (lua5.1 unavailable).

**Pending.** Test33 checklist. A's saved widgets.queue_next is 3 (settings.xml): `//trust queue next 5` to list five.

## Current Development Status — 2026-12-13 (America/Chicago), Queue4 + Move4 + Chain3 + Quiet1 + Settle1 + List5 (Test32)

Branch `test/menu-batch`. STACK: ... -> @ac0c8d0 (Test30) -> @415b960 (Queue3, Test31) -> ab77a7b Queue4 -> 98c2058 Move4 -> 37a34cc Chain3 -> 3b4831f Quiet1 -> 0f4a565 Settle1 -> 89fde85 List5 + this docs commit. installed_base: 415b960 (Test31, installed and Live per A 2026-12-13 01:29). Package Test32 = files changed since 415b960.

**Live (A, Test31).** Party queue "works great", no noticeable lag; `//trust queue off` and `//trust queue` work. Tags editing works. Cioara often showed "Holding: you are moving" while standing still flanking (cause below). Settings uploaded: settle_time 0.3 on Cioara/Clairvaux/Myrr; widgets.queue false on Clairvaux and Myrr.

**What changed (Verified by host tests/reading).**
- Queue4: QueueWidget shows no Now:/Next: labels: running action white, queued actions Color.yellow (the menu's "selected" colour), Holding Color.red (soft red) placed where Now would be (under a running action, or first), Last and Idle grey, names light blue. Rows diff on the full labelled line. LastSeconds = math.huge (Last stays). hold_reason no longer reports movement_suspended: takeover.apply sets it after a stick takeover and it only drops Trust's own movement actions (run*) until a follow request; spells/abilities keep running (Verified by reading takeover.lua, action_queue push_action). `//trust queue status` prints a note when it is set.
- Move4: PriorityOptions Low, Normal, High, Higher, Highest. Higher = ActionPriority.highest (999, main-job cures, songs, weapon skills); Highest = new ActionPriority.interrupt 1001 (above manual 1000). ActionQueue:interrupt_for cancels the running action when an interrupt-level action is queued, except the player's own (manual) or another interrupt-level action; Last says "interrupted". Inferred: the move itself stops the in-game cast.
- Chain3: closer rows "Ability (Actor)" with ability icon (FFXIAssetManager.imageItemForAbility); greyed when off or unavailable (picker isEnabled); info line "On/Off, ready now / available / nobody has it right now". Add picker rows "Ability (Member)" with icons.
- Quiet1: should_check_version false (no upstream manifest check); windower.open_url replaced in Trust's Lua state by a chat note; Help menu = Commands (chat list), Debug; main menu = Status, Settings, Help (Donate, Discord, Wiki, Multi-Boxing, Support removed).
- Settle1: recovery SETTLE_TIME 0.3 s overrides saved settle_time; row removed from the Recovery menu.
- List5: in a condition's options, Escape/Circle (DIK 1) returns to the Conditions list in one press; with save_on_exit on and a changed draft it saves first (stays if invalid); off: back without saving.
- `_addon.build` 'Test32 (Queue4+Move4+Chain3)'.

**Tunables.** QueueViewModel.LastSeconds math.huge. ActionPriority.interrupt 1001. recovery SETTLE_TIME 0.3 s.

**Checks.** check_syntax PASS on 12 changed .lua files. New: move_interrupt_test 12, closer_rows_test 7, condition_list_confirm_test List5 5. Updated: queue_view_model_test, queue_widget_test 18, stuck_recovery_wiring_test (Recovery 13 rows), fanout_settle_test (0.3 s; progress case at 0.5 yalm/s). Full host suite 85 pass / 11 fail, same 11 files.

**Not built (planned).** All Blood Pacts on SMN without an avatar out (needs an avatar -> pact table); Queue2 skip reasons + Moving row; siphon pre-staging; AutoApogeeMode; Mirror triangulation; sub-job/universal list design doc.

**Pending.** Test32 checklist.

## Current Development Status — 2026-12-12 (America/Chicago), Queue3 automatic party view (Test31)

Branch `test/menu-batch`. STACK: ... -> @1a95724 (Test28) -> @713451b (Test29) -> @ac0c8d0 (Queue1 fix, Test30) -> Queue3 + this docs commit. installed_base: ac0c8d0 (Test30, installed and Live per A 2026-12-12 22:36: "loaded up well and I can see the queue"). Package Test31 = files changed since ac0c8d0.

**Live (A, Test30).** Loads; Queue window shows. A asked for party queues on the assist target's screen, automatic (A 22:39); Clairvaux and Myrr will keep their Queue windows off.

**What changed (Verified by host tests/reading).**
- New cylibs/trust/queue_share.lua: every character sends "<Name> trustq1\n<assist target>\n<queue lines>" over windower.send_ipc_message on change (checked every 0.5 s) + 3 s heartbeat, whether or not its window is on; Now's "(Ns)" left out so a running action doesn't resend each second; "<Name> trustq1bye" on unload. Respects IpcMode (All/Send to send, All/Receive to receive). IpcRelay sees name + unknown type and ignores it (Inferred harmless: update_connection(name) for a real Trust client).
- Party view: shown when at least one other character heard within 7 s assists this one. Rows: own name, own lines, then each other character's name and its Now/Holding lines (alphabetical); after 7 s silent "<Name> (no update)" (grey), dropped after 30 s.
- QueueWidget: party rows from windower.trust.queue_share:rows (pcall; errors fall back to own rows); name rows light blue.
- Trust.lua: QueueShare built beside control_publish, own 'ipc message' event, ticked in the prerender loop, closed + event unregistered on unload. `//trust queue status` adds "party view on (assisted by ...)" / off and each heard character's assist target and age.
- `_addon.build` 'Test31 (Queue3 party)'.

**Tunables.** QueueShare.SendCheck 0.5 s, Heartbeat 3 s, Stale 7 s, Forget 30 s. QueueWidget.NameText colour (255,120,200,255).

**Checks.** check_syntax (lupa lua51) PASS on 4 changed .lua files. New: queue_share_test 20. Updated: queue_widget_test 14. Full host suite 83 pass / 11 fail, same 11 files.

**Inferred/Unknown.** Minimized clients keep ticking and sending (Inferred; check live). IPC delivery between clients on one PC (Inferred from Trust's existing IPC use).

**Pending.** Test31 checklist.

## Current Development Status — 2026-12-11 (America/Chicago), Queue1 crash fix (Test30)

Branch `test/menu-batch`. STACK: ... -> @1a95724 (Test28) -> @713451b (List4 + Move3 + Queue1, Test29) -> this fix commit. installed_base: 713451b (Test29, installed per A 2026-12-11 13:56). Package Test30 = files changed since 713451b.

**Live (A, Test29).** `collection_view_data_source.lua:273 attempt to index field '?' (a nil value)` when starting/Acting Trust.

**Cause (Verified by host test).** QueueWidget:refresh asked `dataSource:itemAtIndexPath(1, row)` to choose add vs update; on the first draw the data source has no section 1, and itemAtIndexPath indexes `sections[1].items` unguarded. The queue's start/queued events redraw, so Start/Act hit it.

**Fix.** refresh decides add vs update from its own `self.lines` count; no itemAtIndexPath call. queue_widget_test's fake data source now throws like the real one (fails on 713451b, passes on the fix). `_addon.build` 'Test30 (Queue1 fix)'.

**Checks.** check_syntax PASS (2 files). Full host suite 82 pass / 11 fail, same 11 files.

**Pending.** Test29 checklist (unchanged), now on Test30.

## Current Development Status — 2026-12-11 (America/Chicago), List4 + Move3 + Queue1 (Test29)

Branch `test/menu-batch`. STACK: ... -> test/combat-page@74715b4 -> test/menu-batch@6393495 (Menus1, Test26) -> @dd01fb6 (Menus2, Test27) -> @1a95724 (List3/Edit2 + Move2, Test28) -> 963fb46 (List4) -> 2d27eb1 (Move3) -> 7bc8a3a (Queue1) + this docs commit. installed_base: 1a95724 (Test28, installed per A 2026-12-11 13:39). Package Test29 = files changed since 1a95724.

**Live (A, Test28).** Gambit lists: cursor in the list on the first entry. Confirm on an entry opens Conditions. Tags works. Movement opens on its options; otherwise looks good. Reports: in Conditions the cursor was neither in the list nor on the buttons; Tags "doesn't seem to allow edits at least on the buff condition"; Following/Recovery/Paths leave no way back to the Movement options; some lists scroll differently with controller vs keyboard; A considering larger windows for scrolling boxes.

**What changed (Verified by host tests/reading).**
- List4: Conditions list sets its cursor (row 1, or the condition just edited via returnRow) and focusOnOpen + focusOnReturn when it has conditions (empty list: cursor on Add). Confirm (DIK 28) on a condition opens the edit screen (kept as self.editConditionMenuItem, not a button) or prints why not ("Trust sets this condition..." for is_editable false; "no settings to edit" when its (inner, for Not) condition has no config items). Edit button removed: Add, Remove, Invert, Tags. getSelectedCondition and Invert guard a nil cursor. GambitSettingsMenuItem clears the Conditions returnRow when an entry is confirmed.
- Inferred cause of the Test28 report: the list had no cursor, so Edit's enabled check found no condition and refused; the "buff condition" edit failure is most likely that.
- Move3: MovementSettingsMenuItem column = Movement, Following, Recovery, Paths. Movement is a content-only child showing the same options editor (makeEditor), so it comes back after Following (which has no buttons with save-on-exit on and opens in place).
- Queue1: new cylibs/actions/queue_view_model.lua (pure: label, hold_reason, snapshot, lines; ASCII only) and ui/widgets/QueueWidget.lua (Widget "Queue", TextItem rows, redraws only changed rows, refresh timer + queue start/end/queued events). ActionQueue: hold(seconds, reason) keeps hold_reason; current_action.queue_started_at; record_outcome on completion (done/failed) and on the skip path in perform_next_action (skipped). manual_input holds with 'your action', PartyChain with 'chain step'. TrustWidgets adds it as "queue" at (40, 250), width 180. Settings: widgets.queue (true), widgets.queue_next (3), merged into old files. `//trust queue [on|off|status|next <0-8>]`.
- `_addon.build` 'Test29 (List4+Move3+Queue1)'.

**Tunables.** QueueViewModel.MaxNext 3 (rows; //trust queue next), LastSeconds 6 (s), SilenceBuff 6. QueueWidget.RefreshSeconds 0.25 (s), RowHeight 14 (px), MaxChars 34, Width 180 (px).

**Checks.** check_syntax (lupa lua51) PASS on 12 changed .lua files. New: condition_list_confirm_test 14, queue_view_model_test 21, queue_widget_test 10. Updated: stuck_recovery_wiring_test (Movement buttons), manual_input_test 32 (hold reasons). Full host suite (lupa luajit21, fresh runtime per file) 82 pass / 11 fail, same 11 files. Chain tests not rerun (lua5.1 not installed; party_chain only passes a reason to hold).

**Not built.** Scrolling differences controller vs keyboard and larger windows (A: visuals after function). Holding reasons "out of range" and "target gone" are not detected as holds: those actions fail can_perform/validate and show as Last (skipped).

**Pending.** Test29 checklist.

## Current Development Status — 2026-12-11 (America/Chicago), List3/Edit2 + Move2 (Test28)

Branch `test/menu-batch`. STACK: ... -> test/combat-page@74715b4 -> test/menu-batch@6393495 (Menus1, Test26) -> @dd01fb6 (Menus2, Test27) -> 8286c93 (List3/Edit2) -> 1234899 (Move2) + this docs commit. installed_base: dd01fb6 (Test27, installed and Live per A 2026-12-11 06:54). Package Test28 = files changed since dd01fb6.

**Live (A, Test27).** Songs cursor starts on the current set; song editor button order clearer; Confirm on a gambit entry opens Edit ("so far so good"); job Pulling has no modes.

**What changed (Verified by host tests/reading).**
- List3/Edit2: every GambitSettingsMenuItem list sets focusOnOpen + focusOnReturn and opens on row 1. The Edit button is gone. Confirm (DIK 28) on an entry opens the shared Conditions menu item (cursor reset to Add via setMenuIndex(nil)); if the entry's conditions aren't editable, it opens Tags; lists whose style disallows Edit keep the old Confirm. Conditions box label "Ability -> Target" (FFXIPickerView with a TitleBorderView, set like FFXIWindow:setTitle). Conditions buttons: Add, Remove, Invert, Edit, Tags; Tags = the old Edit screen (Confirm, Edit) without its Conditions button. Coming back from Conditions lands on the same entry (returnRow, scrolled into view).
- Menu: Escape/Circle back to a view with focusOnReturn + focusOnOpen and a cursor gives it focus (also Songs).
- Move2: MovementSettingsMenuItem.new(owner, children) with Following, Recovery, Paths buttons in that order; Save and Status removed. TrustHud:getMovementMenuItem builds it in reloadJobMenuItems (both layouts) so Following/Paths follow job changes. Main menu: Following, Recovery, Paths removed from the top level (Condensed: Jobs, Skillchains, Pulling, Alter Egos, Movement, Config; Full: Jobs, Skillchains, Profiles, Commands, Movement, Config). New `//trust movement [status]` prints the receiver status.
- `_addon.build` 'Test28 (List3+Move2)'.

**Checks.** check_syntax (lupa lua51) PASS on 7 changed source + 5 test .lua files. New: gambit_entry_conditions_test 18, movement_status_command_test 5. Updated: menu_test (+2 Escape focus), menu_simplify_test (Move2 menus), stuck_recovery_wiring_test (Movement buttons). Full host suite (lupa luajit21, fresh runtime per file) 79 pass / 11 fail, same 11 files.

**Inferred.** The cursor lands on Add (not in the Conditions list) because Menu:showMenu requests focus after the view is presented, as in the Songs report before Bard2. The box label's look (font, centring) is not host-tested.

**Pending.** Test28 checklist. Movement options now save only on exit; with "Save options on exit" off there is no Save button on Movement (Inferred: A has it on).

## Current Development Status — 2026-12-11 (America/Chicago), Menus2 (Test27)

Branch `test/menu-batch`. STACK: ... -> test/combat-page@74715b4 -> test/menu-batch@6393495 (Menus1, Test26) -> 31d34be (Menus2) + this docs commit. installed_base: 6393495 (Test26, A 2026-12-11 05:50). Package Test27 = files changed since 6393495.

**Live (A, Test26).** Bard job menu good; no white flash ("much rarer"), feels better with remote input; song set cursor switching sets right away is wanted; Following and Pulling pages "much better, cleaner"; Config condensed. Reports: Songs opens with the cursor on Create, not the current set. A testing Valor Minuet IV as Pianissimo song (Jobs: PLD) and as Song 3; Myrr keeps resinging Pianissimo songs (design question, not changed).

**What changed (Verified by host tests/reading).** Song Sets list: focusOnOpen + new Menu focusOnReturn, so the cursor starts in the list on open and on return. Song editor buttons: Pianissimo, Marcato, Clear. Edit1: Enter/Confirm (DIK 28) on an entry in any GambitSettingsMenuItem list opens its Edit child when enabled (Edit button kept). Page2: job Pulling has no modes page; with shared pulling on, TrustHud uses the Actions list itself as the job's Pulling. `_addon.build` 'Test27 (Menus2)'.

**Checks.** check_syntax PASS on 10 changed .lua files; updated menu_simplify_test, shared_preferences_menu_test, brd_song_slots_test (focus flags). Full host suite 77 pass / 11 fail, same 11 files.

**Pending.** Test27 checklist. Edit1 has no host test of the key wrapper (Pending live).

## Current Development Status — 2026-12-11 (America/Chicago), Menus1 (Test26)

Branch `test/menu-batch`. STACK: ... -> test/ward-wait@98b74c3 -> test/combat-page@74715b4 (Dummy1, Live) -> test/menu-batch (Bard1 466ba64, List2 4d54fa4, Page1 15cca48, Flash1 ca1c26f, label/README 4106769, this docs commit). installed_base: 74715b4 (Test25, Live A 2026-12-11). Package Test26 = files changed since 74715b4.

**What changed (Verified by reading/host tests).**
- Bard1: Songs is inserted first in the Bard job menu. Song Sets list opens on state.SongSet; cursor moves set the current set quietly (`SongSet:set(name, true)`, sing-loop warning once per visit) and move the check mark; Enter/Confirm (DIK 28) or a non-programmatic selection opens the set's editor. Edit and Modes buttons removed. Config page = Resing Threshold, Resing Missing Songs, Dummy Song Threshold, then AutoSongMode, AutoClarionCallMode, AutoNitroMode, AutoPianissimoMode; owner adapter (changed modes via handle_set, settings saved once); Confirm only without save-on-exit. Song editor rows: Song 1-5 then Dummy Songs; `setSaveOnExit(true)`; validator checks songs against the saved dummy list. Delete of the current set switches to Default (or the first remaining set) first.
- List2: Conditions picker gets setNeedsLayout/layoutIfNeeded after sizing (Inferred cause: ScrollView clips rows from the previous layout's positions).
- Page1: new `ui/settings/menus/ModesPage.lua` (settings rows then mode pickers; saves only changes). Following = distance, fan_out, auto_pause, AutoFollowMode, AutoZoneMode (no Modes button). Main-menu Pulling page = shared Distance, Delay, then AutoPullMode, AutoCampMode, PullActionMode, reloaded from the shared store on open; Config button removed. Job Pulling opens on its three modes; Modes button removed.
- Flash1: Render counts frames; ImageView holds an image hidden in the frame its path was set and shows it next frame. `//trust menu flashfix [on|off]` (session, default ON). Tunable: ImageView.DeferShow = true.
- `_addon.build` 'Test26 (Menus1)'.

**Not built (waiting on A).** Gambit lists Confirm-on-entry: handoff has two versions (Buffs/Debuffs Conditions with cursor on Add vs every list opens Edit), marked "review before building".

**Checks.** check_syntax (lupa lua51) PASS on 19 changed .lua files. New: bard_menu_test 15, modes_page_test 11, flash_fix_test 7. Updated: brd_song_slots_test (row order, save-on-exit, stored-dummy validation, list cursor/Confirm), shared_preferences_menu_test, shared_ignore_refresh_test, follow_formation_test. Full host suite (lupa luajit21, fresh runtime per file) 77 pass / 11 fail, same 11 files. Chain tests not rerun (no chain files changed; lua5.1 not installed this session).

**Pending.** Test26 checklist.

## Current Development Status — 2026-12-11 (America/Chicago), Dummy1

Branch `test/combat-page`. installed_base: b332ade (Test24, A 2026-12-11). Package Test25 = files changed since b332ade.

**Live (A, Test24).** List1 works (toggle stays, move scrolls). `//lua u trust` + `//lua l trust` on Cioara works (XIris off via `//xiris off`). Dummy songs still revert: Clear All -> Confirm prints "Your choices have been updated.", Esc -> old three shown. Save trace (data/logs/menu-save-Myrr.log): the Songs editor is "explicit save required" (no save on exit); one "applying explicit" at picker Confirm with two settings writes; no write from the picker's own save.

**What changed (Verified).** SongSettingsMenuItem: Dummy Songs picker confirm -> writeDummySongs(picked): validates against the set's songs, writes SongSettings.DummySongs, mirrors the page copy, records trace stage `dummy-songs-write`, saves. The page's onConfigChanged writer no longer writes DummySongs. Build label Test25.

**Checks.** check_syntax PASS; brd_song_slots_test updated (picker write, conflicting dummy refused, stale page copy not written back); full suite 74 pass / 11 fail, same 11 files.

**Inferred.** Why the old picker save didn't write is not pinned down; the new path doesn't depend on it.

**Live (A 2026-12-11 03:23, Test25).** Clear All -> Confirm -> leave -> reopen: cleared. Picking 1-3 dummy songs saves, and the picks survive unload/load. Trace shows `dummy-songs-write songs=none` + one settings write. Next (A): the Songs page should save without an explicit Confirm (Bard menu batch).

## Current Development Status — 2026-12-11 (America/Chicago), List1

Branch `test/combat-page`. installed_base: 6b75928 (Test23, A 2026-12-11). Package Test24 = files changed since 6b75928.

**Live (A, Test23).** Loads on Cioara via `//lua u trust` then `//lua l trust` (no crash); `//lua r trust` was what crashed (XIris graphics off then too); Myrr/Clairvaux `lua r` fine. Echo Drops entries present on Cioara and Myrr (WHM sub); A removed self Silena, turned Echo Drops on for Myrr. Reports: toggling an Ailments entry jumps the list to the top; Move Up/Down past the visible rows doesn't scroll; Conditions list doesn't fill its box; Pianissimo > Jobs crash (SongSettingsMenuItem.lua:275 nil index); dummy songs can't be changed.

**What changed (Verified).** PickerView:reloadKeepingPosition / scrollRowIntoView; used by GambitSettingsMenuItem Toggle and Move Up/Down, GambitConditionSettingsMenuItem Invert. Pianissimo Jobs disabled without a selected song, guarded. Build label Test24.

**Dummy songs (Verified reading, not changed).** The Dummy Songs picker allows 0-3 and opens with the saved songs selected (possibly off the visible page). Adding 2 to 3 saved -> 5 -> Confirm refused ("You must select between 0 and 3 item(s).") -> nothing saved. Clear All -> Confirm path saves an empty list in brd_song_slots_test; A's report of Scop's Operetta coming back after that is Unknown -> need the chat lines shown on Confirm.

**Checks.** check_syntax PASS; list_position_test 6; full suite 74 pass / 11 fail, same 11 files.

## Current Development Status — 2026-12-11 (America/Chicago), Test23 load fix

Branch `test/combat-page`. installed_base: ca39214 (Test22, A 2026-12-11). Package Test23 = files changed since ca39214.

**Live (A, Test22).** Trust failed to load on Cioara: `cylibs/battle/abilities/blood_pact_ward.lua:49 attempt to index global 'ConditionalCondition'`; opening the menu then gave `trust.lua:861 attempt to index global 'hud'`. Separately: with XIris graphics off, a Trust reload again crashed only Cioara's client (Myrr, Clairvaux fine) -> XIris graphics ruled out as the sole cause; Unknown.

**What changed (Verified).** BloodPactWard:get_default_conditions requires Condition, ConditionalCondition, NotCondition, HasBuffsCondition, HasPetCondition locally (ConditionalCondition is never a global; every other user requires it). Scan: no other file uses ConditionalCondition without a local require. Build label Test23.

**Checks.** check_syntax PASS; silence_batch_test 19.

**Pending.** Test22 checklist on Test23.

## Current Development Status — 2026-12-11 (America/Chicago), Silence1 batch

Branch `test/combat-page`. STACK: ... -> test/ward-wait@98b74c3 -> test/combat-page (Combat1 ec1b25b, Move1 4ffde97, trace save 41e91f8, this batch). installed_base: 41e91f8 (Test21, A 2026-12-11). Package Test22 = files changed since 41e91f8.

**Live (A, Test21).** Cioara reload did not crash with XIris graphics off (Myrr/Clairvaux already off). Edges look good (Myrr Mirror beside Cioara on Flank, no overlap). Move Priority High set on all three, working so far. Replace Avatar Off solved "avatar replaced immediately". Rendertrace saved (Cioara): no untextured shows; all 1584 shows happen the frame the texture path is set on new images (Confirm ~36, Back ~19 new images; gaps up to 0.24 s) -> white flash candidate.

**What changed (Verified).** Spell default conditions include silence. SMN: check_avatar and start_siphon return while silenced (is_silenced); BloodPactWard default conditions: not silenced OR ward avatar already out. WHM/SCH defaults + Migration_Fork_EchoDrops1: Self silence -> UseItem Echo Drops (ItemCount >= 1), disabled, inserted before self Silena. MirrorDistance min 0; combat_distance.effective floors at MinimumCentre 0.2. Chain grace default 0, saved files bumped once via timing_version (not a default), `//trust chain grace <0-3>`. GearSwap warning appends the echoed command. `_addon.build` 'Test22 (Silence1)'.

**Not changed.** Dummy songs: the picker already allows 0 and the save path works in brd_song_slots_test; cause of A's "cleared dummy songs still show" Unknown, need where it shows.

**Checks.** check_syntax PASS (14 files), luac5.1 -p on migrations/chain files; silence_batch_test 18; planner 32; coordinator 31 (grace test updated); full suite 73 pass / 11 fail, same 11 files.

**Pending.** Test22 checklist. **Inferred:** UseItem works under StatusRemover like the library item gambits.

## Current Development Status — 2026-12-11 (America/Chicago), rendertrace save

Branch `test/combat-page` (Move1 4ffde97 + this). installed_base: ec1b25b (Test19). Package Test21 = files changed since ec1b25b (Move1 + this; supersedes Test20, which was not installed).

**Live (A, Test19).** `//trust menu rendertrace save` failed: "not enough memory". Reloading Trust crashed Cioara again with no Windows Application Error entry; Myrr and Clairvaux reloaded fine.

**What changed (Verified).** `cylibs/ui/diagnostics/menu_trace.lua` save writes header + events in SaveChunk (200) line chunks with a collectgarbage first, instead of one string of up to 30000 lines; write errors are reported. `save` keeps recording, `off` stops and saves. Messages name `//trust menu rendertrace`. `_addon.build` = 'Test21 (Move1, trace save)'.

**Checks.** check_syntax PASS; menu_trace_test 24; new menu_trace_save_test (1005 events, 12 writes); full suite 72 pass / 11 fail, same 11 files.

**Pending.** Trace capture; Move1 checklist. Cioara reload crash: Unknown cause; A will try XIris effects off before reloading.

## Current Development Status — 2026-12-11 (America/Chicago), Movement edges + Move Priority

### Move1

Branch `test/combat-page`. STACK: ... -> test/party-chain@f3ac879 -> test/ward-wait@98b74c3 -> test/combat-page (Combat1 ec1b25b, Move1 this). installed_base: ec1b25b (Test19, A installing 2026-12-11). Package Test20 = files changed since ec1b25b.

**Why.** A 2026-12-11: put following edge to edge in the Movement menu, have "measure from body edges" apply to Mirror Distance too, and add the movement priority setting. Also: menutrace command not recognized; is there a version/Test command.

**What changed (Verified).** New `cylibs/movement/movement_settings.lua` reads addon `movement.edge_distance` (default true) and `movement.move_priority` (Low/Normal/High, default Normal), missing keys = defaults. Follower `get_reach`: Follow Distance + both model sizes when edges on (not Path, Retreat, or Fan Out slots). CombatMode: Mirror uses CombatDistanceCondition(beyond_only) + RunTo with edges; Auto/Flank read the same setting live (profile EdgeDistance no longer read); `get_priority()` = Move Priority (low 0 / default 1 / high 3; only reorders waiting actions, never interrupts the running one). Movement menu: rows 'Measure from body edges' and 'Move Priority' appended. `_addon.build = 'Test20 (Move1)'` shown by `//trust version`, load message and `//trust menu status`.

**Found (Verified).** The trace command is `//trust menu rendertrace [on|mark|save|off|status]` (commands/MenuCommands.lua); there is no `//trust menutrace`. The earlier Combat1 reply/checklist named the wrong command.

**Checks.** check_syntax PASS on 11 files; new move_settings_test 9 checks; follow_formation_test and stuck_recovery_wiring_test updated (get_reach stub; two new Movement rows); full suite 71 pass / 11 fail, same 11 files.

**Live.** None. **Pending.** Test20 checklist. **Inferred:** a party member's get_mob() has model_size like other mobs.

## Current Development Status — 2026-12-11 (America/Chicago), Combat page

### Combat1

Branch `test/combat-page` (from `test/ward-wait` 98b74c3, docs-only after bc7c016). STACK: ... -> test/party-chain@f3ac879 -> test/ward-wait@98b74c3 -> test/combat-page (this). installed_base: bc7c016 (Test18, Ward1 Live). Package contains files changed since bc7c016.

**Why.** A 2026-12-11: Combat should open the combined Config + Modes page immediately: Auto Engage Mode, Combat Positioning Mode (renamed), Combat Distance (0 default), Mirror Distance, Engage Distance (30 default); remove Measure from body edges from the menu and keep it on; question whether Confirm/Save are still needed. Next in line: movement priority setting on this page.

**What changed (Verified).** `ui/settings/menus/CombatModeSettingsMenuItem.lua` rewritten: the Combat item's own content is a ConfigEditor over a view table (AutoEngageMode, CombatMode pickers; Distance 0-30, MirrorDistance 0.2-10, EngageDistance 5-30 sliders) with an owner whose save calls handle_set for changed modes and writes changed distances into CombatSettings (trustSettings:saveSettings). Buttons: Reset (distances 0 / 0.5 / 30, modes unchanged); Confirm only when menu save_on_exit is off (default on, so leaving saves). Row help in the info bar. `combat_mode.lua`: EdgeDistance on unless saved false; CombatMode description 'Combat Positioning Mode'. `settings/default/*.lua` (24 jobs): Combat Distance 2 -> 0 for new profiles. EdgeDistance never applied to following or Mirror (Verified: only combat_mode reads it).

**Checks.** check_syntax (lupa lua51) PASS; new `tests/menu_options/combat_page_test.lua` 9 checks (row order, label, only changed modes set, distances saved once, no-op save, Reset, Confirm only without save-on-exit). Full host suite 70 pass / 11 fail, same 11 files.

**Live.** None. **Pending.** Combat1 checklist; then movement priority. **Inferred:** ConfigEditor save-on-exit applies to this owner (it qualifies by having an owner and only picker/slider items).

## Current Development Status — 2026-12-11 (America/Chicago), Ward1 Live

Branch `test/ward-wait` (bc7c016, Trust-17.7.3-Test18). **Live** 2026-12-11, A: "It's been working pretty well! ... Avatar summoned more regularly." installed_base is now bc7c016 (A's word). A reported 2026-12-10 that reloading Trust crashed Cioara's client twice (suspects XIris); cause Unknown, Event Viewer faulting module requested; workaround: restart the client instead of `//lua reload Trust`. Next: combat positioning review.

## Current Development Status — 2026-12-10 (America/Chicago), Ward Wait

### Ward1

Branch `test/ward-wait` (from `test/party-chain` f3ac879). STACK: ... -> test/smn-summoning@6411b19 -> test/party-chain@f3ac879 -> test/ward-wait (this). installed_base: f3ac879 (Test17) by A's word 2026-12-10 ("Seems to be working pretty well. Skillchains going off"). **Live:** Chain1 party skillchains fire (A 2026-12-10); Chain2 menu used, no problems reported. Package contains files changed since f3ac879.

**Why.** A: Cioara still doesn't summon the Auto Avatar Mode avatar; Garuda only appears to refresh Hastega. Verified cause: `check_avatar` returned whenever AutoBuffMode was on and any enabled Blood Pact: Ward buff was missing (defaults: Reraise II, Crimson Howl, Hastega II, Crystal Blessing, Ecliptic Howl), usable or not, so the check almost never ran; the Buffer's ward sequence was the only thing summoning avatars.

**What changed (Verified).** `siphon_logic.ward_to_wait_for(wards, since, now, wait)`: waits only for a missing ward that is usable now, at most `wait` s per missing spell (timer resets when the buff lands or the ward stops being usable). `SummonerTrust:ward_to_wait_for()`: usable = Blood Pact: Ward recast 0, MP >= ward cost, ward's avatar summon learned. New mode `AutoAvatarWardWaitMode` ('Ward Wait': 15 s default; 0/5/10/30/60 s) in the Summoning menu after Replace Avatar.

**Checks.** luac5.1 -p on changed files PASS; `siphon_test.lua` 61 checks (+8 ward cases); full host suite 69 pass / 11 fail, same 11 files.

**Live.** None for Ward1. **Pending.** Ward1 checklist. **Inferred:** buff_util.buff_for_job_ability returns the ward buffs for these pacts (it did before; unchanged).

## Current Development Status — 2026-12-09 (America/Chicago), Skillchains menu

### Chain2

Branch `test/party-chain` (Chain1 fbdfb2b + Chain2). STACK: ... -> test/smn-summoning@6411b19 -> test/party-chain (this). installed_base: d4a0ebf (Siphon1, A's word); Test16 (Chain1) delivered, install not confirmed, so the package stays cumulative since d4a0ebf.

**What changed (Verified).** Coordinator party catalog: each client sends `cat|<name>|<abilities>` (chain-capable weapon skills not filtered as AoE + current pet's pacts) when it changes (checked every `CATALOG_CHECK` 2 s) and every `CATALOG_RESEND` 20 s; lists older than `CATALOG_MAX_AGE` 60 s are dropped; `party_catalog()` and `closer_state(closer)` = ready (ready in the last poll's offers) / available (in a catalog) / unavailable. New `ui/settings/menus/skillchains/PartyChainMenuItem.lua`: main menu Skillchains (Condensed: between the job buttons and Pulling; Full: after the job buttons) with the closer rows "[On] Cioara: Predator Claws (ready)", Add (multi-pick from the catalog minus listed entries, appended), Toggle, Remove, Move Up, Move Down (redraw keeps the cursor row), Settings (ConfigEditor over enabled, fallback Hold for closers/Any chain, hold3, allow_aoe, hold_queue; save sends changed keys with set_everywhere). `//trust chain` status uses closer_state. `tests/menu_options/menu_simplify_test.lua` expects the new main menu orders.

**Checks.** luac5.1 -p and check_syntax (lupa lua51) PASS on changed files. `lua5.1 tests/chain/coordinator_test.lua` 31 pass (+ catalog/closer states); planner 32 pass. Full host suite 69 pass / 11 fail, same 11 files.

**Live.** None (Chain1 also Pending). **Pending.** Chain1 + Chain2 checklist. **Inferred:** picker rows render the row text; ConfigEditor with a plain owner table saves via its Save button and save-on-exit.

## Current Development Status — 2026-12-09 (America/Chicago), Party skillchains with closers

### Chain1

Repository `rerorriM-Mirrorer/trust`, branch `test/party-chain` (from `test/smn-summoning` 6411b19). STACK: ... -> test/arc-recovery@ce805c7 -> test/smn-summoning@6411b19 -> test/party-chain (this). installed_base: d4a0ebf (Siphon1, Test15) by A's word 2026-12-09 (6411b19 adds docs only). Package contains files changed since d4a0ebf.

**Why.** A (2026-12-09): avatars should close skillchains with their strongest pacts (or a chosen one), others open for them; physical closers too; an ordered, toggleable closer list; fall back to any chain or hold for closers; hold for 3-step; AoE off by default; Trust's own weapon skill/skillchain settings untouched and off; closers win over bursts; Boom keeps magic bursts. Also: avatar came back late (Verified cause: Act gate refused the summon between fights).

**What changed (Verified).** New `cylibs/trust/chain/`: `planner.lua`, `protocol.lua`, `coordinator.lua`, `chain_data.lua` ported from Boom 0.2.4-test9 (test/aoe-ws 2e6a4dc), plus `party_chain.lua` (settings `data/chain_settings.xml`, IPC, action packets, 0.25 s tick, Failsafe line, window hold). Planner: `closers` (ordered; a plan whose last step is a higher closer wins first, then target, opener, pacts, level, steps), `closers_only` (hold with "Waiting for closer X"; any chain only when no listed closer is in anyone's offer; a member at solo_tp 3000 still releases alone), closer wins the slot among interchangeable abilities. Coordinator: IPC prefix `trustsc ` (space keeps ipc_relay from erroring on it), default off, no burst reservation, polls/steps only while Trust's queue runs, `manual_input.expect(name)` before each command, `holding()`; party_chain holds Trust's queue (`queue:hold(0.35)` each frame, queued actions wait, manual presses still go) while this character's step is coming up. `manual_input.decide` returns 'own' for expected names (4 s). `//trust chain [status|on|off|closer add <Member:Ability|Ability> [pos]|closer remove|toggle|up|down <n>|fallback closers|any|hold3 on|off|aoe on|off|list|add|remove|reset|hold on|off|debug on|off]`. `cylibs/trust/data/SMN.lua`: avatar summon/release sequences act_exempt.
Tunables (data/chain_settings.xml, shared by `//trust chain` over IPC): enabled false, closers '', closers_only true, hold_for_three false, hold_max_tp 3000, max_steps 3, min_tp 1000, allow_bp true, mixed true, allow_aoe false, prefer_bp true, grace 1.0 s, poll_window 0.5 s, ack_window 0.7 s, step_margin 0.4 s, step_timeout 6 s, retry_interval 1.0 s, retry_delay 1.5 s, solo_tp 3000, hold_queue true, debug false, announce local. PartyChain.HoldSlice 0.35 s.

**Checks.** Lua 5.1 compile: 12 files PASS (check_syntax.lua under lupa lua51) and `luac5.1 -p` on the new/changed modules. `lua5.1 tests/chain/planner_test.lua`: 32 pass (Boom's 25 + 7 closer cases). `lua5.1 tests/chain/coordinator_test.lua`: 30 pass (Boom's 26 with the burst-reservation case replaced by closers-win, + closers setting, list round-trip, window hold, Trust paused). Full host suite (lupa luajit21 runner): 69 pass / 11 fail, same 11 files as before.

**Live.** None. **Pending.** Chain1 checklist; Skillchains main-menu entry and closer list editor (batch 2). **Inferred:** `/pet "<pact>" <mob id>` and `/ws "<name>" <mob id>` behave as in Boom (Live in Boom earlier for the coordinator flow); IPC reaches all three clients (same PC).

## Current Development Status — 2026-12-09 (America/Chicago), Siphon1 Live

Branch `test/smn-summoning` (d4a0ebf, package Trust-17.7.3-Test15). **Live** 2026-12-09, A: "The trust siphon is working great! All of the new changes are wonderful, it's working so smoothly!" Covers the Summoning menu, Avatar Min MP / Replace Avatar / Auto Siphon MP, `//trust siphon` and the automatic siphon. installed_base is now d4a0ebf (A's word). Not yet promoted to main. A's backlog: maybe an MP setting for Auto Restore Mana Mode later (affects other jobs; on hold). Next: skillchain design (Boom planner into Trust).

## Current Development Status — 2026-12-08 (America/Chicago), Summoning menu + Elemental Siphon

### Siphon1

Repository `rerorriM-Mirrorer/trust`, branch `test/smn-summoning` (from `test/arc-recovery` ce805c7). STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states@c968b95 -> test/setnames-errfix@b8c6b0d -> test/manual-input@ac5a407 -> test/engage-with-action@17d4a64 -> test/arc-recovery@ce805c7 -> test/smn-summoning (this). installed_base: ce805c7 (Arc1) by A's word 2026-12-08 ("seems likely", Recovery menu shows Arc start angle). Package contains files changed since ce805c7.

**Why.** A's logs 2026-12-07/08 (Cioara): SmartSiphon's commands were held and resent by Trust's Manual1 (13 of 22 siphons), the one manual slot let steps replace each other, three retry systems collided ("replaces", "did not start", "Previous attempt cancelled"), held Release resent as `/ja "Release" 720983` failed with "A command error occurred", and the first Siphon after the spirit appeared was refused almost every time even after SmartSiphon's 0.8 s wait (Verified from logs). Trust's own siphon was a fixed Release -> day spirit -> 2 s -> Siphon script with no recast, weather or learned-spell checks, and Auto Avatar Mode could resummon mid-siphon (Verified, SMN.lua). A: Trust decides when; SmartSiphon logic moves into Trust; Summoning menu with only useful modes.

**What changed (Verified).** SmartSiphon 0.1.0-test4 imported unchanged under `extras/SmartSiphon`. New `cylibs/trust/smn/siphon_logic.lua` (pure: spirit scoring/selection as SmartSiphon, percent modes, `should_auto_siphon`, `avatar_decision`). New `cylibs/actions/elemental_siphon.lua` (ElementalSiphonAction): Release other pet -> wait gone + 0.6 s -> summon -> wait for the spirit as pet -> `SettleSeconds` -> Siphon -> resend once after `RetrySeconds` if no result and recast still 0 -> `AfterSiphonSeconds` -> Release spirit; one summon retry after an interruption; refuses unknown pets, low MP, recast; act_exempt, priority high, own_names so Manual1 treats its packets as Trust's own. `cylibs/trust/data/SMN.lua`: modes AutoAvatarMode renamed 'Auto Avatar Mode'; new AutoAvatarMinMPMode ('Avatar Min MP', 20% default; 0-50%), AutoAvatarReplaceMode ('Replace Avatar', On/Off), AutoSiphonMode ('Auto Siphon MP', 20% default; 10-70%, Off); check_mp uses should_auto_siphon (every 2 s; needs AutoRestoreManaMode Auto, SMN 50 main, Siphon ready, not in town); check_avatar skips while a siphon is queued/running, honours Avatar Min MP and Replace Avatar, and runs right after a siphon ends; 'Release' avatar mode no longer falls through to a summon attempt. New `cylibs/trust/commands/SMN.lua`: `//trust siphon [status|cancel|settle <s>|retry <s>]`. `ui/TrustHud.lua`: SMN 'Blood Pacts' -> 'Summoning' (top) opening ModesMenuItem with AutoAssaultMode, AutoBuffMode, AutoAvatarMode, AutoAvatarMinMPMode, AutoAvatarReplaceMode, AutoSiphonMode, AutoRestoreManaMode; SMN has no generic Modes button. `cylibs/trust/manual_input.lua`: held presses aimed at self/pet resend with `<me>`/`<pet>`; `action_names` reads `own_names`.
Tunables (ElementalSiphonAction): SettleSeconds 1.5 s, RetrySeconds 1.2 s, MaxSiphonSends 2, AfterSiphonSeconds 1.5 s, ReleaseSettleSeconds 0.6 s, ReleaseResendSeconds 2.0 s, SummonRetries 1, ReleaseSpirit on.

**Checks.** Lua 5.1 compile (check_syntax.lua under lupa lua51): 8 changed files PASS. New `tests/menu_options/siphon_test.lua` 53 checks pass (selection incl. Lightningday-without-Thunder -> Earth, decisions, fake-game runs: summon/settle/siphon/release, refusal resend capped at 2, release resend/timeout, recast/unknown pet/low MP send nothing, interrupt retry, own_names). `manual_input_test.lua` 30 pass (+3 token checks). Full suite, plain lupa luajit21 runner: 69 pass / 11 fail, the same 11 files as ce805c7 (68 / 11).

**Live.** None. **Pending.** Siphon1 checklist. **Inferred:** `/ja "Release" <me>` and `/pet "Release" <me>` both work natively; 1.5 s settle clears the first refusal; Failsafe may still retry a refused Siphon (capped by the recast check). **Unknown:** follow/walk queue moving Cioara during the summon cast (would interrupt; one retry).

## Current Development Status — 2026-11-30 (America/Chicago), smooth arc recovery

### Arc1

Repository `rerorriM-Mirrorer/trust`, branch `test/arc-recovery` (from `test/engage-with-action` 17d4a64). STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states@c968b95 -> test/setnames-errfix@b8c6b0d -> test/manual-input@ac5a407 -> test/engage-with-action@17d4a64 -> test/arc-recovery (this). installed_base: 17d4a64 by A's word ("I believe" Test13 is installed, 2026-11-30; check `//trust engagewith status`). To be safe the package is cumulative since ac5a407 (also carries Test13's files).

**Why.** A (2026-11-30): try a smooth arc before the other positioning changes. The left/right alternation sometimes sends a character further away; the 45-degree back detour (following) did slightly better but has its own issues; 3 yalms longer per attempt is too much, use 1.

**What changed (Verified).** `cylibs/movement/stuck_detector.lua`: with `arc` on, each stuck attempt is a curve instead of a straight run out and back. It starts `arc_angle` degrees off the goal direction (110 = slightly back and to the side) and sweeps to the goal direction over its length; the steering point is 2 yalms ahead along that heading every frame. A blocked arc (moved under 0.3 yalm in 0.6 s, after 0.4 s grace) flips side straight away as the next attempt. An arc that runs its whole length (or times out) hands back to straight steering on the same side; if still stuck, the next arc keeps that side and is longer. First side: the way the character slid sideways while stuck (>= 0.15 yalm over 1.5 s), else the side that last worked for that goal (an arc ending 1 yalm closer, or progress that refills attempts), else left. Applies to following, pulling, paths and combat (one shared detector). Near-goal following (within 2 yalms: no detours, Fan Out settle) unchanged. Arc off = the older shapes (side for pulling/paths/combat, 45-degree back for following). `cylibs/movement/recovery.lua`: new settings, detour lengths from `detour_first`/`detour_step` (interval stays 1 s, hardcoded), chat says `arc N left|right (X yalms)`. Recovery menu gains four rows; older settings files gain the keys on load.
Settings (Recovery menu, per character): `arc` Smooth arc detours (default on), `arc_angle` Arc start angle (degrees, 110, range 45-150), `detour_first` First detour length (yalms, 3, 1-6), `detour_step` Each further detour longer by (yalms, 1, 0-3). Code tunables (`stuck_detector.lua` ARC table): lookahead 2 yalms, grace 0.4 s, block_time 0.6 s, block_move 0.3 yalm, gain 1 yalm, slide_min 0.15 yalm, slide_window 1.5 s.

**Checks.** Lua 5.1 loadstring (python lupa lua51) OK on the four changed source files and the new test. New `tests/menu_options/arc_recovery_test.lua` 18 pass (blocked arcs flip, lengths 3..8, 110-degree start, wall open left / open right / slide-picks-side simulations, full-length arc keeps side and widens, arc off = straight 3,4, hold drops arc, adapter defaults and clamps). Updated for the intended changes: combat_recovery_test (budgets for 3,4,5 yalms), stuck_recovery_test (old-message block runs with arc off), stuck_recovery_wiring_test (14 menu rows). Full suite, plain lupa luajit21 runner: same 11 known failing files as 17d4a64, no new failures.

**Live.** None. **Pending.** Arc1 checklist. **Inferred:** the simulation has no terrain height or slopes; how arcs feel around real doors, pillars and crowded mobs needs your eyes.

## Current Development Status — 2026-11-24 (America/Chicago), engage together with the next action

### EngageWith1

Repository `rerorriM-Mirrorer/trust`, branch `test/engage-with-action` (from `test/manual-input` ac5a407). STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states@c968b95 -> test/setnames-errfix@b8c6b0d -> test/manual-input@ac5a407 -> test/engage-with-action (this). installed_base: ac5a407 (Test12, Manual1; Live in part: "is next" lines and a manual Flash seen by A). Package contains only files changed since ac5a407.

**Why.** A: engaging and an action in the same moment works in game, and Trust should keep trying to engage with each action until engaged instead of casting first and engaging later.

**What changed (Verified).** New `cylibs/trust/engage_with_action.lua`, called by a new `ActionQueue.before_perform` hook just before the main queue starts an action. If the action (or the action inside its wait sequence) targets a monster claimed by a party member or pet, the character is idle (status 0), and AutoEngageMode is Always, Defensive or Aggressive, Trust injects the same engage packets EngageAction uses (target cursor 0x058 + 0x01A category 2) right before the action. At most once per `MinInterval`; repeats with later actions until engaged. Mirror and Off are left to the existing Attacker gambits. Pulls (unclaimed monsters) are not included yet. Engage and disengage actions themselves are skipped.
Tunables: `engage_with_action.Enabled` (default on), `engage_with_action.MinInterval` (s, default 1.0). Command: `//trust engagewith [on|off|status]`.

**Checks.** Lua 5.1 loadstring OK on engage_with_action.lua and action_queue.lua (Trust.lua and GeneralCommands.lua fail only at the pre-existing quoted-string methods). New `engage_with_action_test.lua` 12 pass; `manual_input_test.lua` 27 pass. Full suite (plain lupa luajit21 runner): 67 pass / 11 fail, the same 11 files as before.

**Live.** None. **Pending.** EngageWith1 checklist. **Inferred:** a ranged attack or WS cannot follow engage until engaged; Trust's existing condition checks still decide whether those fire.

## Current Development Status — 2026-11-24 (America/Chicago), your own actions go first

### Manual input first (Manual1)

Repository `rerorriM-Mirrorer/trust`, branch `test/manual-input` (from `test/setnames-errfix` b8c6b0d). STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states@c968b95 -> test/setnames-errfix@b8c6b0d -> test/manual-input@4a04627. installed_base: b8c6b0d (Test11, ActPull1; A's word 2026-11-24). Package contains only files changed since b8c6b0d.

**Why.** A: actions pressed from xivcrossbar, the game menu with a subtarget (Echad Ring, Horde/Foe Lullaby) or the console usually got a "too busy" message and then nothing, unless timed between Trust's actions (or Failsafe retried them). Cause (Verified): the player's own actions never entered Trust's queue, and the queue starts its next action the moment the last one ends.

**What changed (Verified).** New `cylibs/trust/manual_input.lua` watches outgoing 0x01A (spell, ability incl. /pet, weapon skill, ranged) and 0x037 (item) packets, target already chosen. Trust idle: untouched, then Trust holds its next action `HoldSeconds`. Trust walking (main queue): walk cancelled, packet goes through. Trust running its own action: if the packet matches that action's ability it is Trust's own and untouched; otherwise the packet is held and a `ManualAction` (`cylibs/actions/manual.lua`) goes first: priority `ActionPriority.manual` = 1000, skips max size and the Act gate, one manual slot (a newer press replaces an older waiting one; Trust's other waiting actions stay). Chat: `Trust: <action> -> <target> is next.` (or `(replaces <older>)`); `Trust: <action> did not start.` if the game never starts it. When its turn comes it resends the same command as chat input (GearSwap still swaps). Unreadable running action types are left alone (packet passes).
Tunables: `manual_input.Enabled` (default on), `manual_input.HoldSeconds` (s, default 1.0), `ManualAction.StartTimeout` (s, default 2.5), `ManualAction.FinishTimeout` (s, default 15). Command: `//trust manual [on|off|hold <seconds>|status]`.

**Checks.** Lua 5.1 loadstring: manual.lua, manual_input.lua, action_queue.lua OK; action.lua, GeneralCommands.lua, Trust.lua fail only at the pre-existing Windower quoted-string methods (same as before). New `tests/menu_options/manual_input_test.lua` 27 pass. Full host suite (python lupa LuaJIT 2.1, menu_options + aggro): 66 pass / 11 fail; the same 11 files fail on b8c6b0d with this runner (65 / 11), so no new failures.

**Live.** None. **Pending.** Manual1 checklist. **Inferred, check live:** Failsafe may also retry a press that Trust queued (the one-slot rule should absorb it); with GearSwap on, a held press already got its precast swap.

## Current Development Status — 2026-11-23 (America/Chicago), Act pulls

### Pulls pass Act's fight gate (ActPull1)

Repository `rerorriM-Mirrorer/trust`, branch `test/setnames-errfix` (same branch as SetNames1). STACK: test/autohide-engaged@d5228fd -> ... -> test/widget-states@c968b95 -> test/setnames-errfix (6be37ac, b72e95c, cbbffc6 SetNames1; this commit ActPull1). installed_base: b08dcf0 Live (Widget1-Test7); Test8-Test10 install not reported (Inferred). Package cumulative since d5228fd.

**Why.** A: in Act, Cioara never started pulling until she was engaged, and then only pulled her own target. Cause (Verified): Act's gate only lets actions into the queue once a fight is live, and pulls go through the same queue. A chose: pulls skip that rule.

**What changed (Verified).** The queue gate now receives the pushed action (`action_queue.gate(action)`; `push_actions` unchanged). `act_gate.lua`: actions with `act_exempt` always pass; when the gate closes at a fight's end, exempt actions are kept (others cleared as before; a plain clear when no exempt action is queued or running); new trigger 4 `pull`: the last mob this client pulled successfully (`queue.act_pulled_id`) opens the gate while it is alive and claimed (forgotten once gone or dead), so a puller in Always/Mirror engage can still engage what it pulled. `puller.lua`: pull attempts and the return-to-camp action set `act_exempt`; a successful pull records `act_pulled_id`.

**Checks.** Lua 5.1 loadstring: act_gate, action_queue, puller, act_state_test OK; Trust.lua fails only at line 872 (pre-existing Windower string method, same before). act_state_test 58 pass (was 46; new: exempt pass, keep-on-close, running pull not cancelled, plain clear without pulls, pull trigger open/close). aggressive_test 22 pass. Full host suite 67 pass / 9 fail, same 9 files.

**Live.** None. **Pending.** ActPull1 checklist (Cioara in Act with AutoPullMode Auto).

## Current Development Status — 2026-11-23 (America/Chicago), set/cycle short names + console error fixes

### Short names for `//trust set` / `//trust cycle`; pather and skillchainer console errors (SetNames1)

Repository `rerorriM-Mirrorer/trust`, branch `test/setnames-errfix` (from `test/widget-states` c968b95). STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states@c968b95 -> test/setnames-errfix (6be37ac, b72e95c). installed_base: b08dcf0 Live (Widget1-Test7); Test8/Test9 install not reported (Inferred). Package cumulative since d5228fd.

**Why.** A typed `//trust set skillchainassistant off` and got `Set: Unknown field [skillchainassistant]`; the full name in lowercase worked but the reply repeated the lowercase name. A's console.log (2026-11-23) showed Trust repeating `pather.lua:101: attempt to index field 'path_target' (a nil value)` (about 3,600 times in one burst) and `skillchainer.lua:317: attempt to index a nil value`.

**What changed (Verified).** `cylibs/util/States.lua`: `handle_set` / `handle_cycle` resolve the name through the same three tiers as direct mode commands (new `mode_aliases.find`, which ignores command names because `set` already means a mode) and reply, and fire the state-change event, with the real mode name. Unknown names still report as typed. The `field == nil` check now runs before `field:lower()`. `pather.lua`: the path timer callback ignores ticks once `stop()` cleared or replaced the path. `skillchainer.lua get_starter_ability`: no starter (nil) when there is no step-1 gambit or no usable weapon skill set; callers already handle nil.

**Checks.** Lua 5.1 loadstring on changed files: OK (skillchainer.lua fails only at line 372, the pre-existing Windower quoted-string method `"...":format`). New `tests/menu_options/set_shortnames_test.lua` 9 pass. `control_state_test.lua` updated for the new path-tick opener plus a tick-after-stop check: 46 pass. Full host suite (python lupa, tests/menu_options + tests/aggro): 67 pass, 9 fail; the same 9 files fail on c968b95.

**Live.** None yet. **Pending.** SetNames1 checklist. **Not in this batch.** The TargetSC/Wards native hook crash (see project doc `claude/ffxi-scenehook-unload-crash-finding-2026-11-23.md`); Trust's Act pull gate (pulls blocked until a fight starts).

## Current Development Status — 2026-11-23 (America/Chicago), menu rendertrace

### `//trust menu rendertrace` — one file with keyboard + controller input and menu drawing (Trace1)

Repository `rerorriM-Mirrorer/trust`, branch `test/widget-states`. STACK: test/autohide-engaged@d5228fd -> ... -> test/party-broadcast-noparty@3749d55 -> test/widget-states (Widget1 b08dcf0, Widget2 d3e22db, Trace1). installed_base: b08dcf0 Live; Widget2-Test8 install not yet reported (Inferred). Package cumulative since d5228fd. Host simulation only.

**Why.** A asked for an xivcrossbar-style rendertrace that includes controller and keyboard input, so A can reproduce the controller-only menu flashing and cursor jumps and the agent can read what happened from one file.

**What changed (Verified).** New `cylibs/ui/diagnostics/menu_trace.lua`, modeled on xivcrossbar `ui/render_trace.lua`: off by default; `on` installs hooks, keeps lines in a 30000-line memory ring, writes only on `save`/`off` to `data/menutrace-<name>.txt`. Records: `key` (every keyboard event: DIK, name, down/up, flags, blocked), `ctl` (every `__controller` command: sequence, action, age, mode, accepted or rejected with reason token/sequence/age/action/closed/paused/text), frames and `frame-gap` (>0.05 s), `context` (menu open, focused view, controller mode) on change, `focus` request/resign, `cursor` (view, section:row, x, y, shown/hidden, recreated) and `scroll` (offset) on change, and Windower images while tracing: `img.new` with the three nearest Trust source lines that created it, `img.show`/`img.hide`/`img.path`/`img.pos`/`img.size`/`img.alpha`/`img.color`/`img.destroy` on change. `img.show ... UNTEXTURED` = shown with no texture and no colour (Windower draws that as a plain box). `off` restores the images library and unregisters the keyboard hook. Hooks: controller_menu `trace` option (rejection checks unchanged, now named), CollectionView:moveCursorToIndexPath, ScrollView:setContentOffset, FocusManager request/resign/resignAll, Trust.lua prerender. `//trust menu trace` (save trace) unchanged.

**Tunables (menu_trace).** capacity 30000 lines, gap 0.05 s.

**Host verification.** New `menu_trace_test.lua` 24 pass (off = no hooks/no lines, on installs image + keyboard hooks, key down/up lines, frame gap, UNTEXTURED only for the bare image, unchanged repeats coalesced, show/hide/destroy, controller accepted + rejected sequence/age/token with counts unchanged, cursor and scroll only on change, mark/header/totals, save, off restores images and unregisters, ring keeps newest, wiring). `shared_pull_refresh_test.lua` stub taught the trace module (it runs the real prerender block). Full suite: same 9 host failures. Lua 5.1 compile pass.

**Inferred, to confirm live.** Windower's images library resolves methods through its module table, so wrapping `images.<method>` sees every call; `on` reports `(images)` when hooks install, and the saved file's `# calls.img.*` totals show whether calls were seen.

**Pending.** A's capture (controller and keyboard, same list), then diagnosis.

---

## Current Development Status — 2026-11-23 (America/Chicago), later

### BRD song note + re-sing timer in the compact Trust widget; Bard widget hidden by default (Widget2)

Repository `rerorriM-Mirrorer/trust`, branch `test/widget-states`. STACK: test/autohide-engaged@d5228fd -> ... -> test/party-broadcast-noparty@3749d55 -> test/widget-states (Widget1 b08dcf0, then Widget2). installed_base: b08dcf0 (Widget1-Test7, Live: A says the look and fade are good). Package stays cumulative since d5228fd. Host simulation only for Widget2.

**Why.** A: move the song note into the compact widget under the party count with a timer like the in-game status icons (under 1 min counts 59s down; otherwise Xm in whole minutes), and hide the Bard widget like the pet widget.

**What changed (Verified).** New `ui/widgets/CompactSongTimer.lua` (format, re-sing seconds). `TrustStatusWidget`: song note (icon_singing_light.png, lit while singing, dim otherwise) and timer text under the count, read every 0.5 s from the existing compact tick; shown only when a song source is set and only in compact. `BRD.lua get_widget`: unless `widgets.hide_bard = false`, the Bard widget is not built and the Trust widget gets a source (soonest song expiry minus the singer's expiring_duration, the same number the old widget showed as 00:00:00; nil when main job is not BRD). Default `hide_bard=true`. `//trust widget song <x> <y>` moves the row (session only).

**Lost with the Bard widget hidden (Inferred).** Clicking the Bard widget opened Song Sets; use the Trust menu instead. The song-set name is no longer on screen.

**Tunables (CompactSongTimer.tunables).** x 4, y 13 (`//trust widget song`), icon 10 px, gap 1 px, lit_alpha 255, dim_alpha 110, poll 0.5 s.

**Host verification.** New `compact_song_test.lua` 19 pass (format 59s/0s/1m/14m, soonest-minus-threshold, row placement, hidden without source, dim note with no songs, lit + 3m, poll throttle, 45s, nil/error/full mode hide, BRD factory hides Bard widget and feeds the host, non-BRD nil, default setting). widget_states_test 45 and party_widgets_test pass. Full suite: same 9 host failures. Lua 5.1 compile pass.

**Live.** Widget1 look and fade (A, 2026-11-23). **Pending.** Widget2 checklist; Widget1 alignment commands not yet reported.

**Next.** A's live test of the song row; controller menu observations (see conversation 2026-11-23).

---

## Current Development Status — 2026-11-23 (America/Chicago)

### Compact widget states: book + hourglass/crystal per control state; widget left|right (Widget1)

Repository `rerorriM-Mirrorer/trust`, branch `test/widget-states`. STACK: test/autohide-engaged@d5228fd -> test/act-state@1bca258 -> test/control-publish@f2edfe5 -> test/mode-shortnames@5949503 -> test/engage-aggressive@a0a0a42 -> test/party-broadcast@8f92fbc -> test/party-broadcast-noparty@3749d55 -> test/widget-states. installed_base: d5228fd is the last Live-confirmed install; NoParty1-Test6 (3749d55) was being installed (Inferred), so the package stays cumulative since d5228fd. Host simulation only.

**Why.** A asked for one layer stack in the compact Trust widget: the book is always the background; Stop = hourglass over the book with a red tint; Pause = no tint, hourglass fades in and out; Act = crystal fades in and out, green halo while queued actions play; Start = crystal steady. Changes should cross-fade. A also wanted commands to set Left/Right alignment without the menu.

**Before (Verified, old code).** Only two inputs: Trust on/off and whether an action was playing. Off (Stop, Pause and Retreat alike) showed a dim hourglass instead of the book; Idle showed the book; an action playing showed book + green halo + pulsing crystal in both Start and Act. Act and Start looked the same; Stop and Pause looked the same.

**What changed (Verified).**
- New `ui/widgets/CompactTrustLook.lua` (pure): control_state -> look (Parked=stop, Paused/Retreat=pause, Act=act, Active=start), per-layer targets, linear cross-fade, pulse.
- `ui/widgets/TrustStatusWidget.lua`: new hourglass layer; book always shown; red tint layer used for Stop; one 0.05 s timer runs while compact (polls `action_queue.control_state`, fades, pulses; alpha only re-set when it changes) and is cancelled in Full mode. Green halo only in Act/Start while an action plays.
- `//trust widget look stop|pause|act|start [acting]` previews a look; `//trust widget look off` returns to live. `//trust widget fade <ms>` sets the cross-fade (0 = instant, E7 toggle), session only.
- `//trust widget left|right` (also `widget align left|right`) arranges like Widgets > Layout. Menu and command share new `ui/WidgetLayout.lua` (same 16 px margin, 5 px gap).

**Tunables (CompactTrustLook.tunables, defaults).** book_alpha 230, hourglass_alpha 220, crystal_alpha 220, pulse_floor 0.11, pulse_period 2.4 s, red_alpha 70, red_rgb 170/30/30, green_outer_alpha 18, green_inner_alpha 24 (unchanged halo), fade 0.25 s (`//trust widget fade`), tick 0.05 s.

**Host verification.** New `tests/menu_options/widget_states_test.lua` 45 pass (mapping, targets per state, fade partial/clamp/instant/no fade-in on load, pulse range, widget draws per state, red fades out, pulses move only in Pause/Act, Start steady, preview overrides live and off returns, commands left/right/align/fade/look and refusals, menu uses WidgetLayout). `party_widgets_test.lua` updated for the new look, passes. Full `tests/menu_options/*_test.lua` + `tests/aggro`: 9 host failures before and after under this runner (lupa default runtime); no new failures. Changed files compile on Lua 5.1 (check_syntax.lua, lupa.lua51).

**Live.** None. **Pending.** All of the checklist (Widget1-Test7). Whether the full-size hourglass reads well over the book.

**Next.** A's live look test; then tune alphas/fade or revisit layer sizes.

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Party requests work without a party, like startall (NoParty1)

Repository `rerorriM-Mirrorer/trust`, branch `test/party-broadcast-noparty`, on top of Broadcast1 (`8f92fbc`); installed_base `d5228fd`. Host simulation only.

**Why.** A corrected the Broadcast1 finding: the other characters were not in the party (see the correction there). Under Broadcast1, receivers rejected a sender not in their party, so without a party actall/stopall would still do nothing. A wants these to work like startall, which needs no party.

**What changed (Verified).** `handle_party_request`: `park` (stop/stopall) is applied without any party check. When the sender is not in this client's party, `act` still Acts, `ready` still Starts and `standdown` still Pauses; only assisting/following the sender is skipped (it needs a party member). `retreat` still needs the sender in the party. When the sender is in the party, behaviour is unchanged.

**Host verification.** `act_state_test.lua` 46 pass (no party: Act set with no assist; park applied; party leader park applied). Full `tests/menu_options` + `tests/aggro`: same 11 host-Lua failures. Changed files compile on Lua 5.1.

**Live.** startall/pauseall reach all clients without a party (A). **Pending.** NoParty1 checks, with and without a party. **Next.** A's live check.

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Party requests broadcast like startall (Broadcast1)

Repository `rerorriM-Mirrorer/trust`, branch `test/party-broadcast`, on top of Engage1 (`a0a0a42`); installed_base `d5228fd`. Host simulation only for this fix.

**Live finding (A, 2026-11-21, Engage1 package installed, ~~other characters in the in-game party~~).** `//trust actall` printed "local Act only; no other party clients"; `//trust ready` printed "no other party clients; local Act/Pause unchanged"; `//trust stopall` stopped only the sender; `//trust startall` and `//trust pauseall` reached all clients. ~~So the party-list sends (`party_util.get_party_member_names` + filters, per-name IPC) found no names, while untargeted IPC broadcasts work. Why the list came back empty is not known (Pending; not needed for the fix).~~ *Correction 2026-11-21 14:43 (A): the other characters were not in the party. The party list was correct; the party-list commands simply need a party, while startall/pauseall do not. A prefers the broadcast for all of them; see NoParty1.*

**What changed (Verified, read this session).** New `GeneralTrustCommands:broadcast_party_request(operation, leader)` sends `trust partyrequest <op> <leader>` with no target, used by `request_party_state` (ready, act, standdown) and `handle_stop` (park). Receivers already reject a sender not in their Trust party; `park` now gets the same check (before, park was applied without it). Sender messages now say "requested on all clients; remote state unconfirmed" / "Stopped - Parked locally; requested on all clients." or "IPC sending unavailable". The optional `party` scope of startall/pauseall still uses the party list (Inferred: likely has the same problem).

**Host verification.** `act_state_test.lua` 46 pass (actall and stop broadcast once with no target; outsider act/park rejected; party leader park applied). `control_state_test.lua` updated to the broadcast and passes. Full `tests/menu_options` + `tests/aggro`: same 11 host-Lua failures as before. Changed files compile on Lua 5.1.

**Inferred risk.** The receiver's party check (`trust:get_party():get_party_member_named`) was never exercised live, because no request reached a receiver before. If it fails, the receiver prints "Party leader <name> is unavailable".

**Live.** Startall/pauseall reach all clients (A). **Pending.** Broadcast1 checklist. **Next.** A's live check; later, the duplicate-code review A mentioned.

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Auto Engage Defensive (was Aggro) and Aggressive (Engage1)

Repository `rerorriM-Mirrorer/trust`, branch `test/engage-aggressive`, on top of Names1 (`5949503`), Publish1 and Act1; installed_base `d5228fd`. Host simulation only; **no live FFXI test.**

**What changed (Verified, read this session).**
- AutoEngageMode values: Always, Off, Mirror, **Defensive** (renamed Aggro, same behaviour), **Aggressive** (new). `legacy_values = {aggro='Defensive'}` on the mode; `Modes.lua` set, the profile loader in `Trust.lua` and the command alias resolver map Aggro to Defensive.
- `aggro_target.lua` `select(assist_index, now, options)`: with `options.aggressive`, the assist step needs the assist target engaged (A, 2026-11-21: engaged, not targeting), then a new step picks an enemy any party member is engaged with (keeps the chosen one, else lowest id; valid/claim rules unchanged), then the existing threat step. Defensive path unchanged.
- `party_target.lua`: threat watching and selection run in Defensive and Aggressive; passes `aggressive` and whether the assist target is engaged.
- `attacker.lua`: new Aggressive engage gambit (after Mirror's), same idle/distance/claim/valid conditions; like every attacker gambit it also gets the default Aggroed condition (Verified: `get_default_conditions`). No disengage gambit for Aggressive (A: keep fighting while any step has an enemy).
- `act_gate.lua`: the Aggro step now applies to Defensive and Aggressive.
- Finding: "use combat distance instead of mirror distance" needs no change; Mirror Distance belongs to Combat Mode Mirror (`combat_mode.lua`), not to Auto Engage. Positioning after engaging is Combat Mode's.

**Host verification.** New `tests/aggro/aggressive_test.lua` 22 pass (selector tiers, claims/dead, wiring, Act gate, legacy set, options list). `attacker_test.lua` 12 pass (gambit count 7), `party_target_test.lua`, `aggro_test.lua`, `act_state_test.lua`, `mode_shortnames_test.lua` updated to Defensive and pass. Full `tests/menu_options` + `tests/aggro`: same 11 host-Lua failures as before. Changed files compile on Lua 5.1.

**Inferred risks.** Aggressive with several party fights picks one and stays on it until it ends. Pulling (AutoPullMode not Off) still owns the target, as with Defensive.

**Live.** None. **Pending.** Engage1 checklist. **Next.** Rename internal states to match commands; then CombatMode -> BattleMode.

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Shorter mode commands (Names1)

Repository `rerorriM-Mirrorer/trust`, branch `test/mode-shortnames`, on top of Publish1 (`f2edfe5`) and Act1 (`1bca258`); installed_base `d5228fd`. Host simulation only; **no live FFXI test.**

**What changed.** `cylibs/trust/commands/mode_aliases.lua` (the existing alias resolver at the top of `addon_command`) gets a third name tier: after the exact name and the name without `Mode`, a name without `Auto` and `Mode` (Verified, read this session). First tier with a match wins; within a tier, two matches are refused as ambiguous (unchanged rule). Registered commands still win (unchanged). Autocomplete lists the new names only where they resolve to that mode. `//trust set` / `//trust cycle` and saved profiles still use full names (not touched).

**Collision check (Verified against the 72 modes declared in source).** 42 Auto...Mode modes get a working short name (e.g. engage, raise, magicburst, skillchain, pet, roll, song, tank, food, camp). Shadowed by existing commands, so the short name keeps running the command: buff, debuff, follow, heal, nuke, pull, statusremoval, target. One closer-tier win: `maneuver` = ManeuverMode, `automaneuver` = AutoManeuverMode (PUP). Job-specific command groups registered at runtime are checked live by the resolver (Inferred: same rule applies).

**Host verification.** New `tests/menu_options/mode_shortnames_test.lua` 14 pass; existing `mode_aliases_test.lua` 74 pass. Full `tests/menu_options` + `tests/aggro`: same 11 host-Lua failures as before. Changed files compile on Lua 5.1.

**Live.** None. **Pending.** Checklist delivered with Names1. **Next.** New engage mode (compare with Aggro first).

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Control state for xivcrossbar toggles (Publish1)

Repository `rerorriM-Mirrorer/trust`, branch `test/control-publish`, on top of Act1 (`1bca258`, `test/act-state`); installed_base `d5228fd`. Host simulation only; **no live FFXI test.**

**What changed.** New `cylibs/trust/control_publish.lua` writes `data/control-state-<server>-<id>.txt` = `trust-control1`, character id, state (act/start/pause/stop/retreat, named after commands), intent (last party-wide request from this client: act/start/pause/stop/none), `os.time()` stamp, `END`. Checked 4 times a second, written on change and every 5 s, removed on unload or character change (Verified, read this session). `party_intent` is set by `actall` (act), `ready` (start), `standdown` and `pauseall` (pause), `startall` (start), `stop`/`stopall` (stop). Behaviour of every command is unchanged. Files: `cylibs/trust/control_publish.lua` (new), `Trust.lua`, `commands/GeneralCommands.lua`, README.

**Host verification.** New `tests/menu_options/control_publish_test.lua` 20 pass (format, throttle, change and heartbeat writes, every state name, character change, unload removal, intent sources, wiring). Full `tests/menu_options` + `tests/aggro`: same 11 host-Lua failures as before. Changed files compile on Lua 5.1 (`check_syntax.lua`, lupa).

**Interface (new).** Trust -> xivcrossbar: xivcrossbar `libs/trust_control.lua` reads `addons/trust/data/control-state-<server>-<id>.txt`, ignores it when the id differs or the stamp is over 15 s old.

**Live.** None. **Pending.** Act1 checks plus the toggle checks delivered with xivcrossbar `feat/trust-toggles-20261121`. **Next.** Mode-name shortening.

---

## Current Development Status — 2026-11-21 (America/Chicago)

### Act waits for a fight (Act1)

Repository `rerorriM-Mirrorer/trust`, branch `test/act-state`, installed_base `d5228fd` (`test/autohide-engaged`). Source change plus host simulation only; **no live FFXI test of this batch.**

**What changed.** `act` is its own control state instead of an alias for Start (Verified, read this session). Act turns Trust on like Start, but the main action queue only accepts new actions while a fight trigger is live: this character engaged, the assist target engaged, or with AutoEngageMode Aggro, any party member engaged or Aggro threat evidence (`defense:` decision). When the trigger closes, queued actions are cleared; the character stays in Act. Following uses the separate walk queue and is never gated. `actall` now assists the sender and Acts on every participating client including the sender (new `partyrequest act`), with no follow request and no `party` argument. `start`, `startall`, `pause`, `pauseall`, `stop`, `stopall`, `ready`, `standdown` unchanged. Start's all-clients message now says "Start" instead of "Act". Files: `cylibs/trust/act_gate.lua` (new), `cylibs/trust/control_state.lua`, `cylibs/actions/action_queue.lua`, `Trust.lua`, `commands/GeneralCommands.lua`, `cylibs/ui/chat/command_message.lua`, README.

**Host verification.** New `tests/menu_options/act_state_test.lua` 40 pass (Control.set Act/Start/Pause/un-park; gate closed with no fight, opens on self/assist engaged, party engaged only in Aggro, threat evidence only in Aggro, assist merely targeting does not open, fight end clears once; both push paths gated; enable relay keeps Act; act/partyrequest act/actall sender and IPC requests). `control_state_test.lua` and `act_resumes_movement_test.lua` updated to load the shared `resume_running` and pass. Full `tests/menu_options` + `tests/aggro`: no new failures (same 11 host-Lua failures as before the change, e.g. Windower quoted-string methods, `unpack`, `sqlite3`). Changed files compile on Lua 5.1 via `tests/menu_options/check_syntax.lua` (lupa). Not simulated: the Gambiter loop, real engage/disengage, IPC delivery.

**Inferred risks.** Roles that act outside the main action queue (for example the reacter's own queue, or any direct `send_command`) are not gated by Act. Pulling under Act will not start a fight on its own, because nothing is engaged yet. The stick takeover still moves the driven client from Act to Pause (existing behavior, kept on purpose).

**Live.** None. **Pending.** All live checks in the delivered checklist. **Next.** xivcrossbar Ready/Stand Down and Start/Stop toggles bound to these commands; then mode-name shortening.

---

## Current Development Status — 2026-11-20 (America/Chicago)

- Docs sync to canon 2026-11-20.1 (`agents_shared_version` and `workflow_version`); project-specific lines moved to the AGENTS REPO block: none; no runtime change, no FFXI test.

---

# Autohide2: widget autohide Off / On / Show When Engaged (Layout menu) - 2026-11-19

Branch `test/autohide-engaged`, on top of Edge1 (`e094f5bd`). Source change plus host simulation only; **no live FFXI test of this batch.**

**Edge1 live note (user, 2026-11-19).** Still testing, but "it seems to be working great."

**User request.** An option in the widgets menu, under Layout: "Autohide widget" with Off, On, and a third setting that is the same as autohide except that it stays visible while engaged with an enemy.

**Changes.**
- `ui/WidgetAutohide.lua`: modes Off / On / Show When Engaged (setting `widgets.autohide_mode`; the older `widgets.autohide` true/false stays in step, and still decides when no mode is saved). In Show When Engaged, being engaged holds the widgets up like an open menu (status shows "paused: engaged"); the idle time restarts when the fight ends. On hides during fights as before. `set_mode`; turning on keeps Show When Engaged; a duration keeps the current mode. `//trust autohide engaged` (or `combat`) selects the new mode; describe/status say "shown while engaged".
- `Trust.lua`: passes `engaged` (player status 1) to the controller.
- `ui/settings/menus/widgets/WidgetSettingsMenuItem.lua`: Layout gains **Autohide widget** (Off / On / Show When Engaged). A confirm that only changes Autohide leaves the widgets where they are; changing Alignment (or confirming with nothing changed) arranges them as before.
- `commands/GeneralCommands.lua`, `settings/TrustAddonSettings.lua`: usage/help text and settings comment.

**Host verification.** New `tests/menu_options/widget_autohide_engaged_test.lua` 18 pass (older settings map to On/Off; engaged command and save; hidden when idle out of combat; engaging shows; stays the whole fight; idle time restarts after the fight; On still hides while engaged; on/off/seconds keep or set the mode; unknown mode rejected; usage; without an engaged hook it behaves like On). Existing `widget_autohide_test.lua` still passes. Full run: no new failures (same 10 pre-existing). Changed files compile (Lua 5.1). Not simulated: the Layout menu itself.

**Live checks.** (1) Widgets > Layout: Autohide widget shows your current setting (On if autohide was on). (2) Choose Show When Engaged and confirm: widgets don't move. (3) Idle out of combat: they hide after the idle time. Engage: they appear and stay up all fight. After the fight they hide again after the idle time. (4) On: hides during fights too. Off: never hides. (5) `//trust status` / `//trust autohide` report the mode; survives reload.

Install: cumulative `Trust-Autohide2-20261119.zip` (replaces Edge1).

# Edge1: combat positioning measured between body edges (option) - 2026-11-19

Branch `test/edge-distance`, on top of Flank3b (`9c940663`). Source change plus host simulation only; **no live FFXI test of this batch.**

**User request (2026-11-19).** After a fight with a large enemy: try combat positioning as model radius to model radius instead of centre to centre. (Earlier plan: following and Mirror edge to edge first. Combat came first instead. Following and Mirror are unchanged in this batch.)

**Changes.**
- New `cylibs/util/combat_distance.lua`: edge to edge = Distance + target model_size + own model_size as the centre distance; Auto's band rules unchanged (under 4: only too far; 4 and up: plus or minus 1), decided by the configured Distance.
- New `cylibs/conditions/combat_distance.lua` (CombatDistanceCondition): per-target band check. It replaces the fixed DistanceCondition pair in CombatMode for Auto and for Flank's Auto-like hold. Centre mode gives the same results as before.
- `cylibs/battle/run_to.lua`: optional edge function (4th argument). With it on, run-in and back-off use Distance + sizes. Saved gambits have none (always centres). `copy` keeps it.
- `cylibs/battle/flank.lua`, `cylibs/conditions/flank_position.lua`: Flank's spot and band use Distance + sizes when on. Flank's close try was already edge to edge 0.
- `cylibs/trust/roles/combat_mode.lua`: reads `CombatSettings.EdgeDistance` (default off); passes it to all of the above.
- `ui/settings/menus/CombatModeSettingsMenuItem.lua`: Combat > Config gains **Measure from body edges**; Combat Distance minimum lowered from 1 to 0 (0 = touching with edges on). Per job settings like Distance.
- `commands/FlankCommands.lua`: `//trust flank status` adds the current target's model size, yours, and the centre and edge distances, for tuning.
- Not changed: Mirror Distance (assist target), following.

**Host verification.** New `tests/menu_options/edge_distance_test.lua` 16 pass (sizes; off unchanged; on = Distance + sizes; band too far/too close/in band for centres and edges; RunTo run-in/back-off distances, saved-gambit RunTo stays centre, copy; Flank spot 4.5 yalms with Distance 1 against size 3 + 0.5). Full `tests/menu_options`: no new failures (same 10 pre-existing). Changed files compile (Lua 5.1).

**Unknowns.** Windower's `model_size` is a rough body size; how it relates to melee reach is not known. With edges on, the same Distance puts you farther out, so lower it (start around 0.5-1) or auto-attacks may be out of range. Use the `//trust flank status` numbers against a small and a large enemy.

**Live checks.** (1) Combat > Config: turn on Measure from body edges and set Combat Distance to about 1 on a melee job. (2) Large enemy: you should stand about as close to its body as you do to a small one. (3) Auto-attacks still land; if "too far away" appears, lower Distance. (4) Flank: the spot opposite the ally keeps the same body gap. (5) With it off, positioning is exactly as before.

Install: cumulative `Trust-Edge1-20261119.zip` (replaces Flank3b).

# Flank3b: tank announcement fix; queue makes room for priority; Holy; Recovery switch removed - 2026-11-19

Branch `test/flank3-fix`, on top of Flank3 (`074514e6`): `6ba10237` (tank announcement), `a632b4b3` (queue, Holy), `8d7679fb` (Recovery switch), `6749e18b` (tests). Source change plus host simulation only; **no live FFXI test of this batch.**

**Flank3 live result (user, 2026-11-19).** "The flanking seems to be working very well already!" But `//trust flank status` showed no tank, and starting Trust on the other characters printed the `//trust flank tank <name> <on|off>` usage line.

**Cause.** TrustCommands passes the command word (`tank`) as the first argument, so the handler read `tank` as the name and the name as on/off: every announcement failed (errors always print, even with `--quiet`) and no tank was ever registered. Flanking worked because, without a tank, Flank anchors on whichever ally the enemy hits. Flank3's tests called flank_state directly and missed the dispatcher.

**Other user observations and requests.**
- Clairvaux spent time on other buffs/debuffs instead of pulling hate off allies: Flash was on cooldown but Banish II and Banish were available. Asked for Holy on the list as a last resort.
- Remove Recovery's master Off/Detour/Pause switch entirely; keep the per-situation switches.
- AutoFaceMobMode set Off (it wasn't conflicting with truetargetlock anyway).
- Left/right detour alternation: leave it for now (it sometimes sends a character further, but recovery is working well; a smooth arc might be better later).

**Changes.**
- `commands/FlankCommands.lua`: `handle_tank(_, name, value)`.
- `cylibs/actions/action_queue.lua`: the main queue holds 5 waiting actions and used to drop every new one when full, whatever its priority. Likely cause of the tank observation: a high-priority Banish lost behind queued buffs/debuffs. (The tanker's 6 s per-enemy wait after an attempt may also play a part: after a Flash that didn't take hate, the next tool waits 6 s.) Now a higher-priority action replaces the lowest-priority waiting one; equal or lower is still dropped; the running action is never touched. This applies to every role: e.g. cures and weaponskills can now displace queued buffs when the queue is full.
- `cylibs/util/tank_util.lua`, `cylibs/trust/roles/tanker.lua`: order Flash, Provoke, Banish II, Banish, **Holy** (PLD 55; range 19).
- Recovery: master switch removed (`recovery.lua` forces it on, so saved `mode` values, including Off or Pause, are ignored; menu item and factory default removed; status shows the last result). `follower.lua` clears a stale recovery pause when both following and path recovery are off (it used to check mode Off).
- Tests: new `tank_announce_queue_test.lua` 12 pass (announcement through the real TrustCommands dispatcher, quiet, on/off, usage error; full-queue eviction and its limits; Holy last). `stuck_recovery_test.lua` uses one detour attempt instead of Pause mode (longer simulated waits; same guarantees); `stuck_recovery_wiring_test.lua` expects 10 Recovery items and no master switch; `movement_defaults_test.lua` expects no factory `mode`. Full run: no new failures (same 10 pre-existing). Changed files compile (Lua 5.1).

**Live checks.** (1) Load/reload Trust on all characters: no usage line. With Clairvaux on Auto Tank Mode, `//trust flank status` on Myrr and Cioara lists `clairvaux`. Flank then lines up only when the enemy hits Clairvaux. (2) Clairvaux with Flash on cooldown and an add on an ally: Banish II, then Banish, then Holy, ahead of queued buffs. A cast already under way still finishes first. (3) Watch for anything that now seems skipped under heavy load (lowest-priority actions get displaced). (4) Recovery menu: no Recovery Off/Detour/Pause line; each per-situation switch still turns its recovery off.

Install: cumulative `Trust-Flank3b-20261119.zip` (replaces Flank3).

# Flank3: event-driven Flank (opposite the ally being fought; tank announcement) - 2026-11-19

Branch `test/flank3`, on top of Recovery2 (`5180d355`). Source change plus host simulation only; **no live FFXI test of this batch.**

**Recovery2 live notes (user, 2026-11-19, following only so far).** The 45-degree back-and-to-the-side detour is "kind of working." The left/right alternation doesn't seem to make sense; the user suggested trying whichever side is toward the target when facing it directly (to be clarified, not changed in this batch). Combat recovery not yet seen live.

**User decisions (2026-11-19).**
- Flank acts like Auto until the target auto-attacks any ally; then stand opposite that ally. Reposition only when the target hits a different ally and this character is outside the 120-degree rear cone, or when outside the combat distance (still going to the flank spot).
- If a party member has Auto Tank Mode on, ignore hits on other allies; flank only when the target hits the tank and this character is outside the cone. Count only the target's auto-attacks.
- Tank known by the Auto Tank Mode character announcing itself quietly; also repeated on Act.
- Flank spot unreachable: settle after 1 s if within the 180-degree rear half; otherwise one attempt at edge to edge 0, then settle. Try again after this character's own movement (not the tank's).

**Changes.**
- `cylibs/movement/flank_state.lua` rewritten (Flank2 timers retired: 3 s check interval, 5 s settle, 3 s reach timeout, 9 s pause, 3 moves in 9 s). Per-enemy record of auto-attack targets (category 1 only; spells and TP moves ignored), with a sequence number per change of target and a separate tank sequence. Pure `decide()` returns hold (act like Auto), move (with the spot) or stay. The cone is measured around the enemy against the spot opposite the anchor ally. Settled state blocks moves until this character moves 1 yalm or more on its own, a trigger needs a move, or the enemy is more than Distance + 4 away. `announce_tank()` sends `trust flank tank <name> on|off --quiet` (only with IPC Send/All). `//trust flank status` now lists known tanks and moves/settles.
- `cylibs/conditions/flank_position.lua` rewritten: builds allies (party and alliance members incl. alter egos, plus their live pets; a pet is never the tank) and asks `flank_state.decide`. 'hold' = decide is hold; 'move' = decide is move; neither while in position, settled or mid-run.
- `cylibs/battle/flank.lua`: FlankRunAction commits the trigger when the run starts, watches progress (0.1 yalm within 1 s), then settles (rear half) or tries once against the enemy (edge to edge 0: centre distance = both model sizes, at least 0.5) and then settles. 9 s cap. No stuck-recovery detours for this run. `Flank:to_action` asks the same decision.
- `cylibs/trust/roles/combat_mode.lua`: listens to `WindowerEvents.Action` for enemy (spawn_type 16) melee rounds; announces Auto Tank Mode on load and on every change. Flank mode description updated.
- `commands/GeneralCommands.lua`: Act repeats the announcement (best effort, cannot break Act).
- `commands/FlankCommands.lua`: new `//trust flank tank <name> <on|off>` (sent between clients). `cylibs/trust/commands/trust_commands.lua`: the flank group now honours a trailing `--quiet`, like follow/assist, so the announcement prints nothing.
- Tests: `flank_mode_test.lua` and `flank_run_action_test.lua` replaced with Flank3 versions (the Flank2 timer tests no longer apply).

**Host verification.** `flank_mode_test.lua` 30 pass (spot and cone geometry; hold before any ally hit; spells/TP moves ignored; first hit moves opposite the ally; same ally stays; new ally outside/inside the cone; distance band; enemy on me / targeting me / my tank mode hold; announced tank: others ignored, return to the tank moves, a pet is never the tank; settled stays, small drift stays, own 1.5 yalm move re-arms, new trigger re-arms; mid-run stays; announcement on/off/IPC off; status). `flank_run_action_test.lua` 9 pass (start commits trigger; arrive faces; blocked outside the rear half tries against the enemy at 1.6 yalms (sizes 1.2 + 0.4), then settles; blocked inside the rear half settles at once; progress keeps running; destroy releases; never performed). Full `tests/menu_options`: no new failures (same 10 pre-existing host-Lua failures). Lua 5.1 (lupa/LuaJIT); changed files compile. Not simulated: real action packets, IPC delivery, the Gambiter loop.

**Live checks.** (1) Flank character, no tank announced: it holds at Auto distance until the enemy swings at someone, then runs opposite that person and stays while the enemy keeps hitting them. (2) Enemy switches targets: it moves only if more than 60 degrees off the new spot. (3) Clairvaux with Auto Tank Mode on: `//trust flank status` on the others should list `clairvaux` under tanks (after load, mode change or Act). Hits on others are then ignored; Flank moves only when the enemy returns to Clairvaux and it's out of the cone. (4) Spot behind a wall: within about 1 s it settles (or first tries standing right against the enemy). It stays until you steer it, or the enemy turns to someone who needs a move. (5) Enemy on the flanker: it holds at Auto distance. (6) Watch for the announcement printing anything (it shouldn't).

Install: cumulative `Trust-Flank3-20261119.zip` (replaces Recovery2).

# Recovery2: combat positioning recovery; hardcoded 1 s check and 3 + 3 yalm detours - 2026-11-19

Branch `test/combat-recovery`, on top of FanOut1 (`8bc51c99`). Source change plus host simulation only; **no live FFXI test of this batch.**

**FanOut1 live result (user, 2026-11-19).** With Fan Out settle time at 0.3 s, settling "is actually seeming to work pretty well." (Default left at 1 s; say if 0.3 should become the default.)

**Requests and decisions (user, 2026-11-19).**
- Combat positioning (Auto, and the same runs Mirror and Flank use) should use recovery detours and, while engaged, never give up after the set number of tries; only pause for queued actions and spells as elsewhere. Combat first, before Flank3.
- First detour a hardcoded 3 yalms, each further attempt 3 yalms longer. Remove the Detour distance setting.
- Remove the Stuck interval setting; hardcode 1 s.
- Maximum detour attempts: user will set 6 for now.
- 45-degree back-and-to-the-side detours for following only, to try it out; pulling, paths and combat keep side to side.

**Changes.**
- `cylibs/movement/stuck_detector.lua`: detour n reaches `detour_distance + detour_step x (n - 1)` (3, 6, 9 ... yalms). `shape='back'` aims 45 degrees back and to the side; otherwise the existing shape (sideways, slightly forward). Time allowed to reach a detour: max(2, 1 + yalms / 4) s (was 2 s).
- `cylibs/movement/recovery.lua`: interval 1 s, first detour 3 yalms and step 3 yalms are hardcoded (saved `interval`/`detour_distance` from older settings files are ignored). Near-goal direct-steering range for following kept at 2 yalms (it was tied to Detour distance), so Fan Out settle is unchanged. New kind `combat` with toggle `combat` (default on). When detours run out while engaged, combat starts a new cycle with a fresh queue time budget; when not engaged it cancels. The queue time budget now covers growing detours (about 54 s for 6 attempts). Following uses the back shape.
- `cylibs/battle/run_to.lua`: combat RunTo/RunAway sequences (Auto; Mirror; Flank's Auto-distance hold) are tagged `combat`. A puller's own pulling tag still replaces it for pulls.
- `cylibs/actions/runaway.lua`: backing away now takes part in recovery, with its goal just past the distance on the far side from the target.
- Not in this batch: Flank's run to the back (FlankRunAction) is not tagged, because Flank2's 3 s reach timeout would cut detours short. Flank3 will take this over.
- Settings/menu: Recovery menu loses Stuck interval and Detour distance; gains **Recover combat positioning**. Maximum detour attempts range 1-8, default 6 (an existing saved value is kept; set it in the menu). Defaults in `settings/TrustAddonSettings.lua` match. Menu description updated.

**Host verification.** New `tests/menu_options/combat_recovery_test.lua` pass (detours 3/6/9/12/15/18; first check after about 1 s; side shape alternates and leans forward; back shape exactly 45 degrees; saved interval/detour ignored; budget 21.75 s for 2 attempts and over 50 s for 6; engaged combat renews cycles and never cancels; not engaged cancels; cast pending holds; combat toggle; RunAway goal). `stuck_recovery_test.lua` simulated waits lengthened for the 1 s check (same assertions); `stuck_recovery_wiring_test.lua` expects the new 11-item Recovery menu. Full `tests/menu_options` run: no new failures (same 10 pre-existing host-Lua failures). Lua 5.1 (lupa/LuaJIT); changed files compile. Not simulated: the Gambiter path that builds RunTo in a live fight.

**Live checks.** (1) Set Recovery > Maximum detour attempts to 6. (2) Following blocked by an obstacle: about 1 s after stopping, the follower steps back and to one side 3 yalms, then tries again; next attempts go 6, 9 ... yalms, alternating sides. Fan Out settling against a wall should be unchanged. (3) Auto in combat with a rock or pillar between you and the target: after about 1 s, side steps of 3, 6, 9 ... yalms; it keeps cycling while engaged and stops when the fight ends. With Distance 4 or more, backing away into a wall should also detour. (4) While casting, no detours. (5) Pull blocked: still skips the mob after the attempts (now up to 6 attempts with longer detours, so a skip takes longer). (6) Watch whether auto face-target fights the detour direction in combat.

Install: cumulative `Trust-Recovery2-20261119.zip` (replaces FanOut1).

# FanOut1: Fan Out settles short of an unreachable slot - 2026-11-19

Branch `test/fanout-settle`, on top of FollowZone1 (`c2d3eed5`). Source change plus host simulation only; **no live FFXI test of this batch.**

**User observation (2026-11-18).** Clairvaux kept trying to get into his Fan Out slot behind Cioara near a wall and never settled.

**Cause (source reading).** Within max(radius, Detour distance = 2 yalms) of its slot, recovery switches to direct steering without detours (so slot corrections never swing wide) and resets the stuck detector. A slot inside or behind a wall could therefore never fail or settle: the follower pushed toward it until the leader moved. Arrival needs 0.15-0.35 yalm.

**User decision.** "When it's near the slot but hasn't made progress for about a second, accept where it's standing and stop."

**Changes.**
- `cylibs/movement/recovery.lua`: in that near-slot range, a Fan Out (formation) run that gains less than 0.1 yalm for **Settle time** (new setting, default 1 s, 0.3-5) while its slot holds still (moves less than 0.3 yalm) stops running and completes. The settled spot is remembered per leader. A moving leader keeps moving the slot, so walking along never settles. Ordinary following, paths and pulling are unchanged. New `clear_settle`/`is_settled` helpers; a completed run never steers again.
- `cylibs/trust/roles/follower.lua`: no new slot run while settled, until the slot has moved 1 yalm or more from the settled one. A new follow target clears it.
- `commands/FollowCommands.lua`: a stick handoff (follow request for the leader already being followed) clears the settle, so steering the leader always re-arms followers. The live destination is still not reset.
- `cylibs/movement/follow_formation.lua`: a fresh formation takes its heading from the leader's facing until the leader has moved, instead of assuming due east (could give an odd first step after a pause).
- Settings: `movement.recovery.settle_time = 1` (addon default and `TrustAddonSettings`); Recovery menu item **Fan Out settle time** after Pull target cooldown.

**Host verification.** New `tests/menu_options/fanout_settle_test.lua` pass (settles after 1 s blocked 0.8 yalm short; a completed run never steers; small slot moves stay settled, 1 yalm re-arms; steady progress, a walking leader and ordinary following never settle; different leader never matches; handoff clears; heading seeded from facing). `follow_formation_test.lua`, `stuck_recovery_test.lua`, `stuck_recovery_wiring_test.lua` (now 12 Recovery items) and `party_commands_test.lua` pass after adding the new helpers to their stand-ins. Full `tests/menu_options` run: no new failures (the same 10 tests already failed under this host Lua before the change, e.g. `quiet_test.lua` lacks a `register_event` mock). Lua 5.1 (lupa/LuaJIT); changed files compile.

**Live checks.** (1) Park the leader with a follower's slot against a wall (the Clairvaux/Cioara spot): the follower should push for about a second, stop, and stay put. The Trust diagnostics log should show "following settled ... from slot". (2) Leader steps a little (under 1 yalm): follower stays. Leader walks off or you push the stick: follower moves again normally. (3) Ordinary Fan Out travel in the open: no stopping while the leader walks; followers still reach their slots. (4) After Pause and resuming, the first Fan Out step should go behind the leader, not east.

Install: cumulative `Trust-FanOut1-20261119.zip` (replaces FollowZone1).

# FollowZone1: follow requests skip other-zone clients - 2026-11-18

Branch `test/follow-zone-filter`, on top of Flank2 (`dade5c7`), commit `c2d3eed5`. (Recorded here on 2026-11-19; the FollowZone1 package was delivered without this entry or copies of WORKFLOW.md/TESTING.md.)

**User observation.** Characters parked in another zone printed "<leader> is not a valid party member or is not in range" on every stick push (99 times in Myrr's 2026-11-18 log). Asked whether it caused a processing hangup: no, each was one party lookup, one chat line and one IPC reply.

**User decision.** Of the options offered (follower-side de-duplication, clearer message text, sender-side zone filter), only the sender-side filter.

**Changes.** `commands/FollowCommands.lua`: party/alliance members the party list shows in another zone are left out of the stick movement handoff, follow receipts and `//trust follow me`. `follow me` now sends a targeted `trust follow <leader>` to each same-zone client instead of a broadcast (same command text). Unknown zone: still sent. Typed summaries add " - other zone: X, Y". New `tests/menu_options/follow_zone_filter_test.lua`.

**Live result (user, 2026-11-18).** Working. Myrr and Cioara parked together followed each other; Clairvaux in another zone caused no spam on the other two clients, and vice versa. Pushed to the fork.

# Flank2: calmer Flank; tank helper priority high - 2026-11-16

Branch `test/flank-mode`, on top of Tank2 (`f02dd05`). Source change plus host simulation only; **no live FFXI test of this batch.**

**Tank2 live result (user, 2026-11-16).** "Seems to be working well." Asked whether tank actions should take priority over other actions, with healing still first.

**Flank1 live issue (user).** In some fights the Flank leader moved back and forth while the tank was gathering hate; near obstructions it should give up for a while, like Fan Out.

**User decisions.** Tank helper priority `high`. Flank: check every 3 s; tolerance >66 degrees; settle after arriving; if the back is not reached within 3 s, stop for about 9 s; if Flank moved 3 times in 9 s, stop for about 9 s. Aiming "behind" from the attacked character's position instead of the mob's facing (option 1) deferred until this is tried.

**Changes.**
- `cylibs/trust/roles/tanker.lua`: priority `medium` -> `high` (3). Ahead of buffs, gambits (default) and medium/high cures queued at the same moment; emergency cures, weaponskills and skillchain steps (`highest`) still go first. The action queue only orders waiting actions; a cast in progress always finishes.
- New `cylibs/movement/flank_state.lua` (per client): CheckInterval 3 s between move starts; SettleTime 5 s after arriving (cut short only when more than 135 degrees off, i.e. nearly in front, or further than Distance + 1); ReachTimeout 3 s; PauseTime 9 s; BurstCount 3 within BurstWindow 9 s (pause starts when the 3rd move ends). While paused Flank acts like Auto. A run destroyed by a queue clear releases the moving flag; a run that never reports back is released after 5 s.
- `cylibs/util/flanking_util.lua`: ReturnAngle 50 -> 66.
- `cylibs/conditions/flank_position.lua`: `move` also needs `flank_state.can_start`; `hold` also true while paused and not running.
- `cylibs/battle/flank.lua`: the flank move is now a `FlankRunAction` (RunToLocation subclass) that records its start when it really begins, faces the target on arrival, and cancels itself after 3 s.
- New `//trust flank status` (`commands/FlankCommands.lua`, registered in `Trust.lua` and `commands/Trust-Commands-Include.lua`): last event and age, remaining pause/settle, moves and pauses since load.
- Observation, not changed: Settings "Priorities" (`RoleSettings.Priority`, `RolePrioritySettingsMenuItem.lua`) is read only by its own menu; nothing found that orders roles by it.

**Host verification.** `flank_mode_test.lua` 30 pass (66-degree tolerance, check interval, settle and its front/too-far exceptions, reach-timeout pause and Auto hold, 3-in-9 pause, 2 moves 10 s apart not paused, stale-run release, status text); new `flank_run_action_test.lua` 6 pass (start, arrive/settle/face, 3 s timeout pause, destroy mid-run, never performed); `tank_util_test.lua` 15 pass; `tanker_role_test.lua` 10 pass (priority high). Lua 5.1 (lupa); changed files compile. The full older suite (Lua 5.4+) was not run here.

**Live checks.** (1) The fight where the leader went back and forth: it should now move at most every 3 s, sit still after arriving, and after 3 moves in about 9 s stand still (Auto distance) for about 9 s. `//trust flank status` should show "paused 9s: 3 moves in 9s". (2) Flank next to a wall that blocks the back: within about 3 s `//trust flank status` should read "could not reach the back in 3s", and it should hold Auto distance for 9 s before trying again. (3) Ordinary single-tank fight: still gets behind and stays. (4) Clairvaux: loose-enemy Flash should not wait behind buffs.

Install: cumulative `Trust-Flank2-20261116.zip` (replaces Tank2).

# Tank2: Banish fallbacks; pets count as party - 2026-11-16

Branch `test/flank-mode`, on top of Tank1 (`f302a35`). Source change plus host simulation only; **no live FFXI test of this batch.**

**Tank1 live result (user, 2026-11-16).** "Already working pretty damn good" on Clairvaux (PLD).

**Requests.** Banish and Banish II as fallbacks for Flash on PLD; count party members' pets and trusts as party for hate grabbing.

**Changes.** Single-target order is now Flash, Provoke (WAR sub), Banish II, Banish (`tank_util.SingleOrder`; Banish ranges 19). Provoke stays ahead of the Banishes because it builds much more hate; say if the Banishes should come first. Alter egos (trusts) were already included: Windower lists them as party members. Each party member's pet (`mob.pet_index`, alive) is now added to the protected set, so an enemy attacking a pet is loose; its id also counts for the claim check. Alliance members are still not included.

**Host verification.** `tank_util_test.lua` 15 pass (adds Provoke-before-Banish, Banish II, Banish), `tanker_role_test.lua` 10 pass (adds enemy on a party member's pet, Banish II when Flash is unavailable), `flank_mode_test.lua` 18 pass. Lua 5.1 (lupa).

**Live checks.** (1) Flash on cooldown, no WAR sub, add on a party member: Banish II (then Banish when II is also down). (2) An enemy on a pet (avatar, wyvern, puppet, luopan...) gets Flashed. (3) An enemy on a trust gets Flashed.

Install: cumulative `Trust-Tank2-20261116.zip` (replaces Tank1).

# Tank1: PLD pulls loose enemies off the party - 2026-11-16

Branch `test/flank-mode`, on top of Flank1 (`ca9f9aa`). Source change plus host simulation only; **no live FFXI test of this batch.**

**Flank1 live result (user, 2026-11-16).** Working well: the leader on Flank moved behind the tank's target and shifted a little as hate moved between the two tanking characters; the Mirror character joined her behind the target.

**Request.** Make the tank proactive about pulling hate: Flash or Provoke an enemy attacking another party member, Banishga when several are, without moving the party deeper and while staying on the leader's target. User chose a dedicated tank helper (option 2) over a new gambit target type, PLD first.

**Design.** New role `Tanker` (`cylibs/trust/roles/tanker.lua`), added to PLD only (`cylibs/trust/data/PLD.lua`), active while `AutoTankMode` is `Auto` and the PLD is engaged. Decisions in `cylibs/util/tank_util.lua` (pure, tested):
- Loose enemy: live monster (`spawn_type` 16, HP > 0, status 0/1) whose `target_index` is a party member other than the tank, unclaimed or claimed by the party, within 20 yalms. Ordered by the attacked member's HP%, then distance.
- Retry delay: 6 s per enemy after any attempt.
- Banishga when 2+ loose enemies are within 7 yalms of a centre enemy (centre within 19 of the tank) and no uninvolved monster (alive, not attacking the party, not party-claimed) is within 11 of the centre. Radii are conservative guesses, not measured.
- Otherwise Flash (19 yalms) on the first loose enemy, else Provoke (16 yalms; needs WAR sub). Out of range: skipped, never approached.
- Readiness: known (`is_valid`), recast ready (ability conditions), and MP for spells. Aimed by index, so the engaged target does not change. The queued action re-validates just before firing (enemy alive and not already on the tank). One tanker action queued at a time, priority medium, re-checked each second; paused while a pull is in progress.
- Existing PLD gambits (Flash on the engaged target under Auto Tank Mode) are unchanged.
- Note: Spell actions stop movement before casting (existing behavior), so a following PLD pauses briefly when it casts.

**Host verification.** New `tests/menu_options/tank_util_test.lua` (12 pass: loose detection incl. other-party claim, dead, out of range, NPC; HP ordering; Flash/Provoke fallback and ranges; retry delay; Banishga clustering and the uninvolved-monster block) and `tanker_role_test.lua` (8 pass: idle does nothing; engaged queues Flash at the loose enemy with identifier/priority; validate flips when the enemy turns to the tank; retry delay; mode Off; no MP). `flank_mode_test.lua` still 18 pass. Lua 5.1 (lupa); changed files compile.

**Live checks (Clairvaux PLD, Auto Tank Mode Auto, GearSwap loaded).** (1) One add hits Myrr or Cioara: Clairvaux should Flash it without changing ~~her~~ his target (correction: Clairvaux is male) or moving. (2) Flash on cooldown with WAR sub: Provoke. (3) Two adds bunched on the party, nothing else nearby: Banishga; with an idle monster close by: Flash instead. (4) An add beyond ~19 yalms: nothing. (5) Watch for spam: the same enemy should not be hit again within ~6 s. (6) Auto Tank Mode Off: none of this. Report any wrong pick, Banishga catching something it shouldn't, or casts refused as out of range (ranges may need tuning).

Install: cumulative `Trust-Tank1-20261116.zip` (replaces Flank1).

# Flank1: Flank combat mode - 2026-11-16

Branch `test/flank-mode`, on top of Fix6 (`39553d5`, live-confirmed). Source change plus host simulation only; **no live FFXI test of this batch.**

**Request (user, 2026-11-16).** An option to move behind the enemy so a character stays out of the way while a tank holds hate; a Mirror character assisting that character should then end up behind too; Auto Tank Mode ignores Flank. Asked whether Flank belongs as an on/off toggle or as a CombatMode value next to Auto and Mirror.

**Design choice.** Flank is a fourth **CombatMode** value (`Off, Auto, Mirror, Flank`), because CombatMode is the positioning choice and the three are mutually exclusive. Found while reading: upstream already declares `state.FlankMode` (`Off/Back/Left/Right`) and `cylibs/util/flanking_util.lua`, but its only use in `combat_mode.lua` is commented out. FlankMode stays as it is (saved in every modes file, so removing values would raise "has no value" errors on load) and is still unused; Flank always goes behind. Side selection (Left/Right) is a possible follow-up.

**Behavior.**
- Goal: the point behind the target (opposite its facing) at Combat Distance measured centre to centre, like Auto (`mob.distance`). Upstream's helper adds model sizes, which would put a flanker further out than Auto at the same setting; the new helpers do not.
- Move only when engaged and either more than Distance + 1 from the target or more than 50 degrees around it from the back spot; then run to within 0.6 yalms of the spot and face the target. Re-checked by the normal CombatMode cycle (2 s cooldown).
- Hold (acts like Auto with the same distance band) when the target's `target_index` is this character, or `AutoTankMode` is `Auto`.
- Mirror is unchanged: it runs to within Mirror Distance of the assisted character, so it follows a flanking leader around.

**Files.** `cylibs/trust/roles/combat_mode.lua` (mode value, description, two gambits), new `cylibs/battle/flank.lua` (gambit action: RunToLocation to the spot, then face), new `cylibs/conditions/flank_position.lua` (`move`/`hold`), `cylibs/util/flanking_util.lua` (new `forward`, `flank_point`, `angle_off`, `flank_needed`; upstream function untouched), `ui/settings/menus/CombatModeSettingsMenuItem.lua` (Distance description mentions Flank).

**Host verification.** New `tests/menu_options/flank_mode_test.lua`: facing convention (east facing 0, north facing -pi/2, matching `player_util.face`), back/left/right points, angle measure, 50-degree hysteresis, too-far rule, no move while targeted, condition `move`/`hold` with Auto Tank Mode. 18 pass under Lua 5.1 (lupa). Changed files compile under Lua 5.1. The facing convention is taken from `player_util.face` and upstream's comment, not observed in game.

**Live checks.** (1) Two characters: the tank (or one with Auto Tank Mode Auto) engages; set the other to Flank. It should move to the back of the mob and face it, and not move again for small turns. If it goes to the front or a side, the facing sign is wrong: record which. (2) Let the mob turn to face the flanker (pull hate with it): it should stop circling and hold distance like Auto. (3) Turn Auto Tank Mode on for the flanker: it should behave like Auto. (4) Leader on Flank, a second character on Mirror assisting the leader: the second should end up near the leader behind the mob. (5) Change Combat > Config Distance while flanking: the next reposition uses the new distance. (6) Note whether the straight run through the mob looks wrong or gets caught on large mobs.

Install: cumulative `Trust-Flank1-20261116.zip` (Fix6 files plus this batch; replaces Fix6).

# Fix6: engaged battle menu no longer blocks stick takeover or pulls; melee pull hysteresis - 2026-11-16

Branch `test/autorun-and-settings-fix`, on top of Fix5. Source change plus host simulation only; **no live FFXI test of this batch.**

**Evidence (user's Cioara chat log, 2026-11-16, read in full).** Movement > Status in combat: `received 143 | accepted 79 | ignored 64 | current: game menu | last: game menu`, later 149/79/70, all `game menu`. Pull lines: repeated `waiting: Windower menu_open=true` right after kills (2.2-12.6y away), several `pull released after 3s blocked: Windower menu_open=true`, plus `chat input open` and `Trust menu open` blocks (those two are real and stay). Many melee pulls flapped `approaching Approach range` / `in melee range; waiting for claim` 5-10 times before the claim.

**Cause.** Windower's `menu_open` stays true while the character is engaged (the battle command menu). The stick receiver's `blocked` check (`Trust.lua`) treated any `menu_open` as "game menu", so every stick move while engaged was refused: Trust never paused and kept acting and pulling (the user's in-combat report). Recovery's readiness check (`cylibs/movement/recovery.lua`, used by pulls) already excused the battle menu, but only with a live, alive `<t>` mob, so right after a kill (dead target still selected) the next pull waited up to 3 s and was then released: the 3-4 s delay.

**Change.** New `Recovery.battle_menu(character)`: engaged (status 1) and no sub-target cursor (`<st>`) open. Both the stick receiver and pull readiness use it; idle `menu_open`, a sub-target cursor, chat input and the Trust menu still block. Melee pulls (`pull_attempt.lua`) now approach to 1.7 yalms (0.3 inside the 2-yalm range) and, once settled, only re-approach when the mob is beyond 2.5; spell pulls are unchanged. **Trade-off to watch:** while engaged, a stick move with a spell/ability list open now counts as a takeover (Windower cannot tell that menu from the battle menu); if navigating combat menus with the stick pauses Trust, record it.

Host verification: new `tests/menu_options/pull_hysteresis_battle_menu_test.lua` (production `pull_attempt.lua`: melee approach limit, settled hold, re-approach; production `battle_menu`; receiver ordering). `pull_attempt_test.lua` passes before and after when run with a `math.atan2` shim (Lua 5.5 lacks it; that is why it is in the baseline failures). Whole suite 50 pass, the same 9 fail. Changed files parse under Lua 5.1.

**Live result (user, 2026-11-16):** Fix5 confirmed (after Pause then Act, the character ran back into combat range). Fix6 working: pulls start promptly after a kill, and stick movement pauses Trust in combat. Myrr's raw-ID `...A command error occurred.` casts were GearSwap being unloaded during the chat-message investigation (Trust relies on GearSwap to resolve target IDs unless Config > GearSwap is Off). Missing addon chat on Myrr persists with Battlemod and FastTarget unloaded; still open.

Install: cumulative `Trust-Autorun-Menu-Fix6-20261116.zip` (replaces Fix5; adds `cylibs/movement/recovery.lua` and `cylibs/actions/pull_attempt.lua`).

# Fix5: Act resumes movement after a stick takeover - 2026-11-16

Branch `test/autorun-and-settings-fix`, on top of Fix4 (`8f65874`). Source change plus host simulation only; **no live FFXI test of this batch.** The menu flash work is on hold at the user's request.

**Cause found (from source).** A stick takeover sets the main queue's `movement_suspended` gate (`cylibs/movement/takeover.lua`). While it is set, `ActionQueue:push_action` silently discards every `run*` action: the combat role's RunTo (closing to the combat Distance, e.g. 2 yalms), flanking moves and return to camp. Only an explicit follow command (`//trust follow <name>`, follow start) cleared it; Act did not. Pull attempts move with direct `windower.ffxi.run` calls outside the queue, so a gated character still ran to mobs and pulled but never closed to combat range afterwards. This matches both user reports: Cioara not closing when Clairvaux (Aggro engage mode) hit her pull target first, and not returning to 2 yalms after being moved out of range with Trust on Act.

**Change (user's choice: Act resumes following too).** `GeneralTrustCommands:handle_start` (Act/start, also reached by the IPC `trust start` and by movement handoffs with Request others act) now, when the result is Active, clears `movement_suspended`, resets recovery, clears the follower's `manual_pause`/`recovery_paused` and starts following. A park released by Act is lifted the same way. Pause and the stick takeover itself are unchanged.

**Stick takeover ignored in combat (user live result, cause pending).** On the moved character in combat, Movement > Status showed received and ignored both increasing; Trust stayed Active (widget) and kept acting and pulling. So the signal arrives but the receiver refuses it: either a `blocked` reason (unfocused, Parked, chat input, game menu, event, Trust menu) or an error inside the takeover. **Needed:** the `current:` and `last:` fields of that Status line read right after a refused combat stick move. That text names the reason.

**Missing chat lines on Myrr (third client now).** The user reports lines from other addons missing too, with `/echo` working, which points at a Windower-level filter (an addon's incoming-text handler) on that client, not at Trust. `//lua list` output is itself among the hidden lines; use the Windower console (`~` key) to read it.

**Pulling delay (pending logs).** Two candidates in `cylibs/actions/pull_attempt.lua`: a readiness blocker holds a pull up to 3 s before releasing it, and melee pulls treat 2 yalms centre distance as in range, then wait for the claim. `data/movement/pulling-<name>.log` (diagnostics on by default) records each step and reason.

Host verification: new `tests/menu_options/act_resumes_movement_test.lua` (production `handle_start` slice: gate lifted and following resumed after takeover, after a park, and left alone when the result is not Active). `party_widgets_test.lua` had a stale assertion (it expected the widgets defaults line to end after `hide_pet=true`; the autohide keys added on `test/widget-autohide` broke it at the installed base); updated to match. Whole suite 49 pass, 9 fail (the same 9 as before; they need a fuller Windower environment). `GeneralCommands.lua` parses under Lua 5.1 after the usual literal-method normalization.

Install: cumulative `Trust-Autorun-Menu-Fix5-20261116.zip` (replaces Fix4).

# Fix4: Left re-enters options; menu flash diagnostic - 2026-11-15 (late)

Branch `test/autorun-and-settings-fix`, on top of Fix3 (`64ac18a`). Source change plus host simulation only; **no live FFXI test of this batch.** User feedback on Fix3: autorun works well and is cancelled responsively by another character's Trust movement; autorun messages are good on the main character; the dialogue conflict was handed to the XIVCrossbar conversation and seems fixed; the cursor now draws over the menu items correctly. Open: (a) no Trust chat messages at all on two subordinate characters, (b) white box flashes when the controller moves the cursor or backs out.

**Left re-enters the option list (requested).** After Circle/Escape returns the cursor to the menu column, Left there focuses the option list again (the old behavior, kept only for entering). Inside the list, Left/Right still change the values and never leave it. Save in the menu column also still returns to the list. Note a held or double Left can re-enter and then toggle the first option; tell me if that is annoying.

**Missing Trust messages on two clients (analysis, no fix).** Every Trust message, including `Loaded Trust v...`, `Trust is up to date` and the settings-saved line, is one `windower.add_to_chat(0, ...)` call (`Trust.lua` `addon_system_message`, `cylibs/ui/chat/command_message.lua`). Nothing in Trust wraps, filters or gates that call, and nothing in Fix1-Fix4 touches it, so startup messages vanishing points at those two clients not displaying addon chat (game or Windower side), not at Trust logic. Checks on an affected character, in order: (1) type `/echo test` in chat: if it does not show, the game's chat log or filter is hiding things for that character; (2) open the Windower console and run `//trust status`: the line should appear in the console history if Trust ran it, and any red error lines are the next lead; (3) `//lua list`, then unload other chat-related addons one at a time (anything that filters or redirects chat) and reload Trust; (4) compare the character's chat window/log filter settings and any per-character Windower profile with the working client. If `/echo` works but Trust lines do not, record that: it would mean mode-0 output specifically is filtered on that client.

**Controller menu flash (investigated; cause not found by reading).** Controller input arrives as `//trust __controller` and calls the focused view's `onKeyboardEvent` (press, then an immediate release); keyboard input reaches the same focused view through the keyboard event. Both land on the same cursor and focus code, and the only difference found is timing (the controller's press and release share one call; `isScrolling`, which that changes, only gates sounds). One suspect is mine: Fix3 re-creates the cursor image each time it appears, and if the controller path hides and re-shows the cursor on every step, that would re-create it per step. To settle it, `//trust menu cursorfront [on|off]` switches that behavior (default on, not saved, resets on reload), and `//trust menu status` and `//trust menu cursorfront` report `re-created N times`. Test: open the menu, `//trust menu cursorfront`, move the D-pad down five options, run it again. If N rose by about five, the controller path is re-creating the cursor per step. Then `//trust menu cursorfront off` and repeat the D-pad and Circle/X runs: if the flash disappears it was this change (the cost is that the cursor may again be covered by a rebuilt menu); if it remains, it predates Fix3 and I need to look elsewhere (menu button cells, content-view rebuild on cursor move, or the XIVCrossbar side). Please also say whether the flash appears on the first menu level only or in submenus, and whether it happens with the keyboard when the I/J/K/L option is on.

Host verification: `editor_input_model_test.lua` (Left re-entry) and `cursor_front_test.lua` (switch and counter) updated; whole suite in the Lua 5.5 harness 44 pass, 9 fail, identical to after Fix3 (the same 9 need a fuller Windower environment than the harness provides, so they are not evidence either way). Changed files parse under Lua 5.1.

Install: cumulative `Trust-Autorun-Menu-Fix4-20261115.zip` (replaces Fix3).

# Autorun fix, Movement and main menu rework, option-list input model - 2026-11-15

Branch `test/autorun-and-settings-fix` (same delivery line as the entries below), base `test/widget-autohide` `5549371`. Source change plus host simulation only; **no live FFXI test has been run.** User feedback that prompted this batch: the shared-settings fix worked live (Cioara's values survived another client's saves; her personal entries appear only when they differ from `<global>`, which is expected), but with Keep autorun on there were no `[Trust] Autorun on/off.` messages and stick movement still cancelled autorun.

**Autorun finding and fix (read from Windower's documentation, not observed in game).** The Windower docs list `get_player().autorun` as a table `{x, y, z}` (the autorun direction), not a boolean. The first version of `autorun.lua` required a boolean, so in game it always read "unavailable", never preserved anything and never printed a message. `read()` now returns false when the field is absent or all components are zero, true when any component is non-zero, false while a native `/follow` target is set (`follow_index` > 0), and nil only when there is no player. A plain boolean is still accepted. Movement > Status now prints the raw vector, e.g. `autorun now on (x 0.00 y 1.00 z 0.00)`, and the movement "last" line says `(autorun kept)` when the native cancel was deliberately skipped. **Still unverified:** that skipping `windower.ffxi.follow()` is what actually preserves autorun (if autorun still stops with Keep autorun on and Status showing `autorun now on`, something else cancels it; record the Status line), and whether the vector is zeroed or left stale when autorun stops (the Status numbers will show it; stale numbers would make Off messages never appear).

**Movement menu (per the user's request).** Order and wording: Pause on movement (default On), Request follow (On), Request assist (Off), Request others act (Off), Request feedback (Off), Automatic lock-on when engaging (Off), Keep autorun on stick movement (Off), Autorun on/off messages (Off). Request others act is now Off by default (it was On); characters that already store a value keep it (the five stored On in the backup stay On until toggled). Request feedback is a new key, `feedback`, replacing the inverted `quiet` (Quiet movement follow feedback); defaults version 3 copies each character's existing choice across (`feedback = quiet == false`) so nobody's behavior changes, and the one-time version-1 migration (characters that never migrated) now sets Request others act Off. **Delivery policy (advanced)** is removed from the menu. The AHK sender (`companions/xivcrossbar/movement_signal.ahk`) skips any lease file without a `policy=` line, so the receiver still writes `policy=Send` and ignores any stored `Ready` (the backup stores `Send` everywhere); the RC3 fallback receiver in the sender is unchanged. `policy` and `quiet` remain in the defaults only as legacy keys so old files load.

**Main menu and Config.** Main menu order is now Job, Subjob, Pulling, Following, Alter Egos, Movement, Recovery, Paths, Config (Full layout keeps Config last after Movement and Recovery; Following/Alter Egos/Paths live inside the job menu there). "Disable sound effects for this installation" moved from Config > Sounds (removed) to the end of Config > Menu. It is still stored in the shared installation file for all characters; the Menu editor works on a private copy and a small adapter writes menu options to this character's settings and the sound switch to the shared owner, so the sound flag never leaks into per-character menu settings.

**Option-list input model (ordinary option editors only; gambit, mode, profile and picker editors keep their behavior).** The cursor stays visible and nothing needs to be "selected" first. Left/Right toggle a boolean, adjust a slider immediately, or cycle a single-choice picker (Shift jumps 50 as before); Confirm (X/Enter) toggles a boolean and, on a slider or choice, only saves. Up/Down save the option you leave if it changed (when "Save options on exit" is on, as before), then move; a failed validation keeps the cursor in place. Circle/Escape saves if changed and returns the cursor to the menu column (a second press goes back a menu level as before). Left/Right no longer move between the menu column and the options. Entry to an option list now happens on opening the menu (regardless of "Save options on exit", which now only controls autosaving) and when you press Save in the menu column. **Open question for the user:** after Circle, the only way back into the options is Save (or reopening the menu); say if another route is wanted. Multi-select pickers and text fields keep Confirm-to-open/edit.

**Cursor drawing.** Windower draws images in creation order, and the menu column rebuilds its images when you return to it, so the cursor created earlier could sit underneath them. The cursor image is now re-created each time it appears (once per appearance, not per frame), which makes it the newest image. This is inferred from the creation-order model, not observed; if the cursor is still clipped, record where.

**Controller / dialogue question (analysis only, nothing changed).** Trust publishes the controller lease mode `paused` whenever the character's status is Event (NPC dialogue or a cutscene) and rejects every controller action, including Back and Close, while paused (`cylibs/ui/input/controller_menu.lua`, `Trust.lua` context). The `//trust menu` command itself has no Event check and is allowed while a menu is open. So both symptoms (the L1+Triangle bind not closing the menu, and Circle not leaving the dialogue) are decided before input reaches Trust, in the XIVCrossbar controller bridge, whose source is not in this repository. Handoff for the XIVCrossbar conversation: while the lease says `paused`, pass every pad button through to FFXI (Circle must cancel the dialogue) and keep crossbar binds, including the bind that runs `//trust menu`, firing. A possible Trust-side addition, if wanted: accept the `close` action while paused.

Host verification: new `editor_input_model_test.lua` (real `ConfigEditor` and `Menu` key code against stubs), `config_menu_sound_test.lua`, `cursor_front_test.lua`; updated `autorun_test.lua`, `movement_defaults_test.lua`, `movement_receiver_test.lua`, `movement_integration_test.lua`, `stuck_recovery_wiring_test.lua`, `menu_simplify_test.lua`, `shared_preferences_menu_test.lua`, and `shared_settings_clients_test.lua` (its second control now uses Pause on movement, because Request others act's default now matches `<global>`). Whole suite in my Lua 5.5 harness: 44 pass, 9 fail; the same 9 fail on the commit before this batch (they need a fuller Windower environment than the harness provides), so they are not evidence either way. Changed files parse under Lua 5.1; `Trust.lua` uses Windower's `"text":format()` shorthand that my checker cannot parse, as before.

Live checks: (1) Movement > Status while autorunning: should say `autorun now on (x .. y .. z ..)`; stop autorunning and note whether it returns to `off` with zeros. (2) Keep autorun on, autorun, steer with the stick and send the movement message: autorun should continue and Status "last" should say `(autorun kept)`. With it off, autorun should stop as before. (3) Autorun on/off messages on: one `Autorun on.` and one `Autorun off.` per change. (4) Movement menu shows the new order; Delivery policy is gone; the stick still hands off (sender still sees `policy=Send`). (5) Existing characters: Request feedback matches the old Quiet setting inverted; Request others act is unchanged. (6) Config > Menu ends with the sound switch; toggling it on one client updates the others, Sounds is gone from Config. (7) Option lists: Left/Right/X on booleans, sliders (Following > Follow distance) and choices (Alter Egos > Alter Ego 1); Up/Down save; Circle returns to the menu column; the cursor stays visible and draws above neighbouring menus. (8) XIVCrossbar binds with a Trust menu open outside of dialogue.

Install: part of the cumulative `Trust-Autorun-Menu-Fix3-20261115.zip` (replaces Fix2). Unload Trust on every client, merge the `trust/` folder over your installation, reload. No settings payload. Roll back by restoring the previous package's files.

User materials and requests recorded: the 2026-11-15 test report (settings fix works; autorun and messages do nothing), the menu input model, cursor draw-order note, controller/dialogue conflict observation, main menu order, Movement menu renaming/reordering/defaults, moving the sound option, and removing Delivery policy. The "preferred menu restructuring, previously discussed" has no earlier record in this repository or the project documents; the list in the user's message was taken as the full specification.

# Cutscene during Trust startup - 2026-11-15

Branch `test/autorun-and-settings-fix` (same delivery as the keep-autorun and shared-settings entries below), base `test/widget-autohide` `5549371`. User report: loading Trust on Cioara failed with `Trust.lua 774, attempt to index field 'main_job' a nil value`; the user suspected she was in a cutscene.

**Finding (read from source; reproduced in a host test, not in game).** Not caused by the keep-autorun or shared-settings patches: the same line exists in the user's 2026-11-15 backup (line 759) and was not touched by them. `loaded()` calls `handle_status_change` once near its start (`Trust.lua` line 109) with the character's current status, but `player.trust.main_job` is only assigned much later (line 139). When the status is Event (cutscene), the handler indexes `player.trust.main_job:role_with_type("follower")` and fails.

**Change.** In `handle_status_change`, the Event branch now clears `action_queue` and, only if the main job trust and its follower role exist, the follower's walk queue. During normal play the behavior is identical (both queues cleared); at startup only the main queue is cleared, and the follower's queue starts empty when it is created. No other status is affected.

Host verification: new `tests/menu_options/cutscene_startup_test.lua` slices the production handler out of `Trust.lua`. It fails against the previous code with the reported error, then passes: Event at startup with no job trust, with no `player.trust` at all, during play with a follower (main then walk queue cleared in order), with a job lacking a follower role, and an Idle status unchanged. All previously passing suites still pass; `Trust.lua` parses under Lua 5.1 after Windower literal-method normalization. Real Windower startup in a cutscene is NOT tested.

Live check: log Cioara into a cutscene (or reload Trust while one is playing) and load Trust: it should load without the error. During a cutscene, confirm queued walking/actions stop as before, and that following resumes afterwards. Note the load-time status check only runs once, so a character who is already in a cutscene when Trust loads will not have its queues cleared again until the status changes.

Install: part of the cumulative `Trust-Autorun-and-Settings-Fix2-20261115.zip` (replaces Fix1; adds the single `Trust.lua` change). Roll back by restoring `Trust.lua` from the previous package.

# Shared settings.xml overwrites - 2026-11-15

Branch `test/autorun-and-settings-fix`, based on `test/widget-autohide` `5549371`, together with the keep-autorun entry below. ~~Branch `fix/shared-settings-clobber`, based on `feature/autorun-steering` `bf17fc8`, which is based on `test/movement-handoff` `a001b83`.~~ **Correction:** wrong base branch; see the correction in the keep-autorun entry. User report: "Others act on movement" saves but after `//am all reload trust` stays the same or resets to On on other characters, with no pattern; suspected a save-on-unload problem. User ran the experiment below on their three-client setup and **confirmed** it: after turning Others act Off on Clairvaux and saving something unrelated from a second client loaded earlier, Clairvaux's `<start_others>true</start_others>` came back.

**Findings (read from Windower's `addons/libs/config.lua`, dev branch, fetched 2026-11-15; not run).** Trust does not save on unload, so unload is not involved. (1) `config.save` does not re-read the file; it merges this character's values into the cache of the whole file parsed at load/reload and rewrites the entire file from that cache, so each save restores every other character's section to this client's older copy. (2) `parse` builds each character's cached section from the table's current contents (the defaults at load) overlaid with that section, not from `<global>`, then diffs against `<global>`. The backup's `<global>` holds an older Off for `start_others` and `stop_on_movement` while today's code default is On, so a character whose section simply omits the key (it inherits Off; Myrr in the backup) is cached as the default On, differs from `<global>`, and is written back as an explicit On by anyone's next save. The five other characters in the backup are stored as an explicit On, which this mechanism and the one-time defaults migration are both consistent with. Neither cause needs unload.

**Change.** `settings/TrustAddonSettings.lua`: every save (including the one-time defaults migration) goes through `save_with_fresh_file`. It keeps one private writer table registered with the config library, resets it to the defaults, reloads it once with `windower.ffxi.get_player` temporarily reporting nobody (so it becomes defaults + `<global>`, the correct baseline), reloads it again normally (so every character's section is current and compared against that baseline), copies this character's live values onto it and calls `config.save(writer)`. The live settings table is not modified, so menu editors holding its inner tables keep working. `get_player` is always restored, even on error. If `config.load`/`config.reload` are unavailable or error, the previous direct `config.save` is used so a change is never lost. No settings, defaults, commands or UI change. The stale `<global>` is deliberately not rewritten or wiped (the library's `config.save(t,'all')` would erase every character's section).

**Unverified assumptions (need a live answer).** (1) The real library behaves as the model in the test does; the library itself was not executed (an attempt to run it in a simulation was blocked by an automated safety check, so verification is against a model written from its source). (2) Temporarily replacing `windower.ffxi.get_player` works in the Windower runtime (takeover.lua already replaces `windower.ffxi.run` the same way). (3) The two-pass reload leaves `<global>` unchanged apart from keys newly added by code updates. (4) Concurrent saves from different clients within the same few milliseconds can still race; the window is now one reload-and-write instead of the whole session.

Host verification: new `tests/menu_options/shared_settings_clients_test.lua` runs the production `TrustAddonSettings.lua` for three characters against a model of the library (whole-file cache per table, save rewrites the whole file from it, reload re-parses using the table's contents as baseline, character sections built from that baseline and diffed against global). Two control runs without the refresh reproduce the reported behavior (Clairvaux's Off undone by Myrr's unrelated saves; Myrr flipped to On by a single client's save), then the fixed code keeps all three characters' values through saves in both directions, leaves `<global>` at the defaults, never replaces the live settings tables, restores `get_player`, reloads to the last saved values, and falls back to the direct save when reload fails. All 42 previously passing suites still pass (43 with this one); the six suites that need Windower string-literal normalization pass on a normalized copy; `pull_attempt`, `shared_file_backend` and `movement_quiet/quiet_test.lua` still fail identically before and after and are not claimed. Changed Lua parses under Lua 5.1 (lupa). Real Windower, real XML round trips and live FFXI are NOT tested.

Live checks: (1) Reload Trust on all three clients (`//am all reload trust`). Back up `data/settings.xml`. (2) Repeat the confirmed experiment: on Clairvaux set Others act on movement Off in the Movement menu; on another client that was loaded before that change, run `//trust fan` twice. Open `settings.xml`: Clairvaux must still have no `<start_others>true</start_others>`. (3) Compare `<global>` before and after: it should not gain one character's values (new keys such as `keep_autorun` may appear with their defaults). (4) Save changes from each of the three clients in different orders, then `//am all reload trust` and confirm each character kept its own Others act setting. (5) A character that previously had no `start_others` entry (Myrr in the backup) should still have none and still read Off. (6) Repeat with menu saves (Config options) from two clients at once and note any lost change. Record outcomes here, including any character that changed unexpectedly.

Install: Trust unloaded on participating clients, copy the changed files (cumulative zip delivered with this batch, containing the keep-autorun files too), reload. No settings payload; the existing `settings.xml` is kept and is only rewritten by the next save. Roll back by restoring `settings/TrustAddonSettings.lua` from the previous package and deleting the new test; the file the fix writes is ordinary Windower settings XML either way.

User materials and requests recorded: the 2026-11-15 `trust-known-good-backup-2026-11-15.zip` (settings.xml inspected: sections archdiocesan, cioara, clairvaux, killala, lionstag, myrr; `<global>` Off for start_others/stop_on_movement; defaults_version 2 everywhere) and the confirmed experiment result. The user noted they may also clean `<global>` and per-character values by hand, and want per-character settings to remain possible; this fix keeps per-character overrides working.

# Keep autorun on stick movement - 2026-11-15

Branch `test/autorun-and-settings-fix`, based on `test/widget-autohide` `5549371`, the branch the user's 2026-11-15 backup matches (all but three job-default files, `settings/default/BLM.lua`, `BRD.lua`, `SMN.lua`, which this batch does not touch and does not ship). ~~Branch `feature/autorun-steering`, based on `test/movement-handoff` `a001b83`.~~ **Correction:** that earlier base was the wrong branch. `feature/autorun-steering` and `fix/shared-settings-clobber` remain on the fork for history but must not be installed, and the delivered `Trust-Autorun-Steering1-20261115.zip` is withdrawn: it carried older copies of `Trust.lua`, `GeneralCommands.lua`, `TrustAddonSettings.lua`, `ui/TrustWidgets.lua` and `ui/widgets/Widget.lua`, which would have removed the widget autohide changes. If it was unzipped, restore the known-good backup first. User request (rough notes): the stick movement message cancels `/run` and also the player's own autorun; FFXI's native autorun lets a slight left/right steer the character without cancelling, so add a Movement setting, default Off, that stops the message from cancelling autorun, and investigate whether `[Trust] Autorun on.` / `Autorun off.` can be reported if Windower or Lua exposes the state.

**Findings (read from source, not observed in game).** The movement message is the XIVCrossbar/AHK sender's DIK `0x7B` key, consumed by `movement_receiver.lua` and routed to `takeover.apply`. Trust does not read stick input itself and uses no autorun state anywhere. During takeover, run releases are deliberately coalesced (`windower.ffxi.run=function(value,...) if value~=false ...`), and `run(false)` is sent only when Trust owned a run action. The one unconditional native cancel is `windower.ffxi.follow()` with no argument. This batch's premise (**inferred, unconfirmed**) is that this call is what drops the player's native autorun; if autorun survives with the call removed it is confirmed, if it still stops, something else cancels it and the fix is incomplete.

**Change.** New `cylibs/movement/autorun.lua`: `read()` (true/false from `windower.ffxi.get_player().autorun`, nil when the field is missing or non-boolean; an active native `/follow` target reads false), `should_preserve(enabled, owned)` and `monitor()` for notices. `takeover.apply` takes an optional sixth argument `keep_autorun`; when it is true, Trust owns no run and autorun is positively detected, the native `follow()` is skipped. Everything else is unchanged: gates, pause, target retention, recovery reset and the ownership-aware `run(false)`. New settings `movement.keep_autorun` and `movement.autorun_messages`, both false and merged into existing characters without a defaults-version bump. Menu: Movement lists both. Command: `//trust keepautorun [on|off]` (bare toggles, explicit values idempotent, usage error otherwise; menu policy `commit`). `//trust` Movement Status reports `keep autorun`, `autorun msgs` and `autorun now on/off/unavailable`. Notices: two matching 0.25 s samples required, first sample after enabling is a silent baseline, nothing while Trust owns movement, one `Autorun state is not available from Windower.` notice if the field is absent. Not changed: Fan Out, follow recovery, formation, the sender, Pause/Act semantics and the default takeover.

**Unverified assumptions (need a live answer).** (1) ~~`windower.ffxi.get_player().autorun` exists and is a boolean; it was NOT confirmed (the Windower documentation lookup was unavailable in this session).~~ **Correction (same day):** the Windower documentation lists it as a table `{x, y, z}`, not a boolean, which is why this version did nothing in game; fixed in the entry above. (2) `get_player().follow_index`, when present, is nonzero during native `/follow`. (3) Skipping `follow()` leaves native autorun running. (4) Native stick steering continues to work after the takeover. (5) A Trust Fan Out run does not read as autorun when Trust owns it, and gaps between Trust run actions do not produce false notices.

Host verification: new `tests/menu_options/autorun_test.lua` passes on Lua 5.5 (production `autorun.lua` and `takeover.lua` against Windower doubles; production `handle_keep_autorun` slice and dispatch policy; real `TrustAddonSettings` defaults and saved opt-in; receiver status). Changed runtime Lua files and the test parse under Lua 5.1 (via lupa); `Trust.lua` and `GeneralCommands.lua` use Windower literal-method syntax and parse under Lua 5.1 only after the same normalization used for the suites below. All 41 suites that passed before still pass, plus the new one (42 passing). Nine suites fail in the unmodified baseline under this runner; on a normalized copy six of them (approach_responsiveness, command_settings, fan_commands, movement_stop, party_commands, trace_commands) pass identically before and after, while `pull_attempt`, `shared_file_backend` and the older `movement_quiet/quiet_test.lua` fail identically before and after and are not claimed. Native Windower loading, the real `follow()`/`run()` calls, real IPC and live FFXI are NOT tested.

Live checks: (1) Unchanged default: with both options Off, autorun on, send the movement message and confirm autorun still stops as before. (2) `//trust keepautorun on`, enable Autorun on/off messages, then toggle autorun with the game key: `[Trust] Autorun on.` / `Autorun off.` appear once each; Movement > Status shows `autorun now on/off` (if it says `unavailable`, record that and stop: assumption 1 is false). (3) Autorun with keep on, send the movement message from a client that was not Trust-controlled: autorun continues, a slight left/right steers, Trust shows Paused, followers of this client still follow. Repeat with keep off and compare. (4) With Trust following (Fan Out on and off), send the message: the Trust run stops, no stuck run, no false autorun notice. (5) Native `/follow <name>` then message: follow is cancelled with the setting on. (6) Backward stick still cancels autorun natively. (7) Reload Trust and confirm both options persist and default Off on a character that never opened the menu. Record each outcome here, including `unavailable`.

Install: Trust unloaded on participating clients, copy the changed files from the branch (files: `Trust.lua`, `commands/GeneralCommands.lua`, `cylibs/movement/autorun.lua` (new), `cylibs/movement/takeover.lua`, `cylibs/ui/input/movement_receiver.lua`, `cylibs/ui/menu/menu_command_policy.lua`, `settings/TrustAddonSettings.lua`, `ui/settings/menus/MovementSettingsMenuItem.lua`, `README.md`, `WORKFLOW.md`, `TESTING.md`), reload; no AHK/XIVCrossbar change and no settings payload. Roll back by restoring those files from `a001b83` and deleting `autorun.lua`; saved `keep_autorun`/`autorun_messages` values are harmless if left in the settings file.

User materials and requests recorded: rough note of 2026-11-15 describing the autorun cancel, the native steering behavior, a default-Off Movement setting and optional `[Trust] Autorun on.` / `Autorun off.` status messages. No logs, packet captures or in-game observations were supplied.

# Widget autohide Test 1 - 2026-11-14

Branch `test/widget-autohide`, based on `test/movement-handoff` (`a001b83`). **Not `main`:** `main` lacks CompactWidget, the reworked widgets and the stick/controller signal path this feature depends on. Source change only; **no live FFXI test has been run.**

**Installation.** Unload Trust on every client you test. Merge the `trust/` folder from the patch ZIP over a `test/movement-handoff` build (`a001b83`); five code files are replaced whole (`Trust.lua`, `commands/GeneralCommands.lua`, `settings/TrustAddonSettings.lua`, `ui/TrustWidgets.lua`, `ui/widgets/Widget.lua`) or added (`ui/WidgetAutohide.lua`), so do not overlay a build that has other edits to those files without comparing first. `widget-autohide.patch` is the same change for `git apply`. Rollback: restore the previous copies of those files and delete `ui/WidgetAutohide.lua`; the new `widgets.autohide*` settings can stay harmlessly.

**What it adds.** One global setting hides every Trust widget together after a period without player input, and shows them again on the next input. Off by default, so current behavior is unchanged.

| Command | Effect |
| --- | --- |
| `//trust autohide` | Toggle on/off |
| `//trust autohide on` / `off` | Idempotent set |
| `//trust autohide <seconds>` | Hide after N seconds (1-600); also turns it on |

`//trust status` reports `Widget autohide:` with state, pause reason, last activity source and counters. Settings: `widgets.autohide` (false) and `widgets.autohide_seconds` (5), merged into existing settings files without touching `hide_pet`.

**Design decisions (SOURCE-CONFIRMED unless stated).**
- `ui/WidgetAutohide.lua` is a dependency-injected state machine (`off` / `awake` / `hidden`). It hides the `TrustWidgets` container, not each widget, so Full/Compact state and per-widget logic are untouched and any widget added later participates automatically. `View` visibility is inherited by descendants, and `ScrollView:updateContentView` restores descendant visibility on the next layout while visible.
- Activity that restarts the timer: keyboard and mouse (only while this client has window focus, so an idle second client still hides), `__controller` commands, regaining window focus, and the player's own movement.
- Movement is detected by sampling the player's position every 0.25 s (0.05-10 yalms counts). It is ignored while Trust owns movement (`takeover.is_movement` on the action queue and the follower's walk queue), so follow/path automation cannot keep widgets awake. If that check errors, movement is treated as automated.
- The countdown pauses, and widgets are shown, while the Trust menu or a Trust view is open, or a widget is being dragged, edited or has keyboard focus.
- Hidden widgets no longer answer `hitTest` (`TrustWidgets` and `Widget`), so invisible UI cannot take clicks.

**Differences from the ChatGPT proposal (corrected here, not silently).**
- ~~Built on `main`.~~ `main` is about 284 files behind `test/movement-handoff`; this batch is based on the latter.
- ~~"Any analog movement-stick input resets the timer."~~ Trust never sees the analog stick itself. XIVCrossbar's AHK companion samples it and sends discrete key signals that Trust's keyboard hook already observes (`movement_receiver.lua`): SC07B (first movement after switching clients, follow handoff), SC079 (local-only pulse; with XIVCrossbar's Neutral arming, one per movement after the stick has been below .16 for 100 ms and then reaches .24 or more) and SC077 (mute handoff). So a fresh stick movement wakes the widgets through the existing keyboard hook (user confirmed the Neutral behavior 2026-11-14; SOURCE-CONFIRMED that the receiver reads the same keyboard event; not live-tested here). Holding the stick sends no repeats, so sustained walking beyond the delay is covered by the position sampling below, which is **inferred, not yet observed live**. ~~"once per client switch"~~ applies only to Client arming.
- ~~"Autohide shouldn't fight a deliberate `hide` or `show` command."~~ No widget `hide`/`show` command exists in this fork (`//trust widget` only sets full/compact), so there is nothing to conflict with yet.
- **Fade is not in this batch.** The view system has no alpha propagation (only background views, a few cells and the compact icons set alpha), so a real fade means touching shared UI code used by every menu. Hide/show comes first; fade (400 ms out, 200 ms in as proposed) is a separate batch once hide/show is confirmed live.

**Verification.**
- Static: all 7 changed or new Lua files compile on Lua 5.1 (via `tests/menu_options/check_syntax.lua`).
- Simulated: `tests/menu_options/widget_autohide_test.lua` passes on Lua 5.1 (defaults, command parsing and idempotence, timer, each wake source, focus gating, suspension, automated-movement filter, zone-jump and jitter filters, save failure, close). Four deliberate mutations (drop the automation check, the focus gate, the suspension, the timeout) each make it fail.
- Regression: the 50 existing Lua test files run through the same harness give identical results before and after this change (19 pass, 31 fail both times; the new autohide test is the 20th pass). The 31 baseline failures need the project's own test runner or stubs, so they are **not** evidence either way.
- **Not verified:** that hiding the container hides every drawable (including TrustStatusWidget's compact icon, crystal pulse and name strips) and that everything returns correctly; real keyboard/mouse/controller activity; manual stick movement versus Trust movement; the countdown pause with menus open.

**Pending live tests (PENDING).**
1. `//trust autohide 5`, wait: Trust, Party and Target widgets (Full and Compact) all disappear together, nothing left behind or drawn at the old position.
2. Press a key / move the mouse / press a controller button: all return, in their previous layout and Full/Compact state, then hide again after 5 s.
3. Walk with the stick, idle with Trust following, and have a second client walk: confirm the first stays visible only for the client being driven by hand and hides while following.
4. Open the Trust menu and drag a widget: neither hides while in use; the timer restarts afterwards. Click a Full-mode widget (it takes keyboard focus) and note whether autohide stays paused until Esc.
5. Two or more clients: the unfocused client hides, the focused one wakes on input; switching clients wakes the newly focused one.
6. `//trust autohide off`, `//trust status`, restart Trust and relog: setting persists; an existing settings file loads without errors.
7. Zone change and Trust restart with widgets hidden: they come back.

# Neutral stick takeover and parked Stop - 2026-11-12

Branch `test/movement-handoff`, based on published `f5a2b08e` (yellow-message fix). User reports XIVCrossbar Neutral gestures work well, requests independent Follow/Act/Assist options (Assist off by default), quiet counts, and approves parked Stop and explicit Assist Me waking resting clients. Sender remains unchanged: DIK 0x7B, with Client/Neutral arming in XIVCrossbar. Send/Ready remains an advanced delivery policy; rejected requests are not replayed. The all-slots wrapper issue is deferred by user; normal directinput wrapper reportedly works. Recovery configuration/algorithms are not redesigned here.

Movement menu: Request follow on movement; Quiet movement follow feedback; Pause my Trust on movement; Act others on movement (existing value preserved); Request assist on movement (new, default false); automatic engagement lock-on; advanced Send/Ready; Status. Settings belong to the issuer. Follow off disables party requests, not local takeover. Quiet successful requests do not create receipt-count sessions or emit acknowledgments; ordinary explicitly requested Follow Me retains its count response, with quiet receipt sessions also suppressed through asynchronous completion. Errors remain visible. Follow, Assist and Act are ordered receiver-side and optional flags are independent. Repeated same-leader follow and already-Active Act avoid rebuilding queues/relays. Requests target player party clients only.

Local takeover installs movement-producer gates before clearing work, cancels native follow, remembers follow/enemy/path targets, pauses path-position tracking and cancels the current main queue. With Pause enabled it leaves job automation paused; with Pause off job automation remains permitted but future run-containing actions/sequences are rejected until a fresh follow request. Existing synchronous run(false) cancellation calls are coalesced; only an active Trust run action triggers a native input release. Disposing a rejected, unstarted movement action does not call native run(false). This uses a narrowly scoped run wrapper restored even on cancellation errors; verify in-game that native stick motion remains uninterrupted. This is not proof of every third-party addon movement interaction.

Stop/Stopall now parks party clients: actions/movement cancelled, disengage requested, avatar Retreat/BST Heel requested where applicable, no close-follow retreat. Parked automatic handoffs are discarded including optional Act; explicit Pause/Act clears park but keeps movement suspended until a fresh follow request. Remembered destinations are not cleared. Bare Stop is still party-wide, scoped to real party names. Private legacy retreat helper remains for compatibility but is no longer the public Stop route. Explicit Assist Me uses a receiver wake handler: only if currently resting (status 33) it sends /heal after a successful Assist assignment. Ordinary stick Assist does not invoke that explicit wake handler.

Host verification: 48 Lua menu/movement/pull/Aggro suites pass using Lua 5.4 and Windower literal-method normalization. Updated production root-wiring tests exercise independent request flags, quiet/no-count routing, repeated fresh gestures, menu/IPC/park guards and follow-disabled local takeover. New production takeover/control/handoff tests cover gate-before-cancel, target retention, coalesced owned release, no release for repeated unowned gestures/unstarted actions, parked Pause transitions and resting-only /heal. Prior movement/control tests were updated where public Stop and the follow toggle intentionally changed. Existing receipt count tests, party Ready/Standdown, formation, pull, Stealth and message-color tests remain. Changed Lua compiles; whitespace check passes. Native input, server combat/disengage, pets, active paths and packet timing are not live-tested; Lua 5.1 unavailable.

Install with Trust unloaded on all participating clients; merge trust/ over f5a2b08e, reload all clients. No settings payload or XIVCrossbar changes included. README/WORKFLOW/TESTING and source manifest are inside trust/. Roll back all changed runtime files to f5a2b08e together and remove the new unused takeover helper if desired. Do not mix old receivers with new movementhandoff senders.

Live checks pending: (1) test all Follow/Assist/Act combinations across three issuer profiles, verify quiet on has no Following count or success spam and quiet off gives one issuer request notice; (2) repeatedly center/move while already following the same leader and verify paths stay stable; (3) take over engaged approach, Fan Out, recorded path and recovery detour, with Pause on/off, confirming no snap-back and remembered targets; (4) Stop while moving/engaged, verify party disengage and pets, then send repeated automatic Act handoffs and confirm clients remain parked; (5) explicit Pause/Act must release park without starting old follow, fresh requests must work; (6) Assist Me wakes resting clients once, does not make standing clients rest; (7) check zone crossings and both delivery/arming policies for discarded requests/no late replay. Preserve logs showing sender/receiver status for failures. Earlier Davoi bounce remains an observation, not claimed diagnosed or fixed.

# Restore original message colors - 2026-11-11

Branch `test/restore-message-colors`, based on `b4293a2b`. User reports that the command-feedback batch changed deliberately yellow loading/mode/save notices to white. Restore system-message color 122 and honor explicit nonzero addon_message colors in both root and alternate States helpers. Keep [Trust] labels, existing fragment colors, errors and ordinary command state formatting. No movement, settings or action behavior changes.

Host: production helper/dispatcher regression passes on Lua 5.4 with Windower literal-method normalization. Covers yellow loading/mode/save notices, caller color 207, neutral command state colors, errors and quiet calls. Whitespace checks pass; live FFXI color verification pending. Install with Trust unloaded by merging trust/ over the latest testing build. Restore the four runtime files from b4293a2b to roll back. README/WORKFLOW/TESTING included inside trust/.

# Party stealth preparation - 2026-11-11

Branch `test/party-stealth`, based on published `df779de44dce4ef2fe81030e8e22d4d32f04be97` (`test/subjob-singing`). User approved a one-shot party Sneak/Invisible routine using available magic/abilities before items, with Sneak before Invisible and actual coverage reporting. This batch adds `//trust sneak`, `//trust invisible`, `//trust stealth`, `//trust stealth status` and `//trust stealth cancel`. Work is separated into planner/regressions, runtime integration/regressions, and documentation commits, followed by a small expired-request guard; the delivered PATCH-BUILD.json identifies the published commits and exact source tree. No saved character settings or song choices are changed. The unresolved backwards-running/stick-takeover incident remains separate and is not claimed fixed here.

Current behavior:

- The issuer snapshots real party players (excluding alter egos), obtains participating clients' capabilities and buffs over party-scoped IPC, then serializes actions. Participating clients need this patch and IpcMode All. A 3-second collection window tolerates absent clients; absent clients cannot act, but may receive in-range party spells and have coverage confirmed through existing party buff tracking.
- Methods: Accession + Sneak/Invisible when already in Light Arts/Addendum: White with an available charge and sufficient MP; ordinary Sneak/Invisible; Monomi: Ichi and Tonko: Ni/Ichi on self; Spectral Jig; Silent Oil and Prism Powder. Ninja tool checks use Sanjaku-Tenugui/Shinobi-Tabi and NIN-main Shikanofuda. Usable inventory/temporary items only. No automatic arts switching, purchases, equipment/event items, dismounting or movement toward recipients. Hide/Camouflage are not treated as Invisible.
- Magic is preferred, including waiting through known spell recasts of at most 30 seconds. A ready equivalent caster is preferred over one waiting on recast. A caster applies Invisible to others before self. Area methods are used only if every uncovered member is within 9 yalms in the same zone; individual spells plan within 20 yalms. Receiver rechecks eligibility, party target, range and session before dispatch. Spectral Jig with Sneak already active is skipped; it does not correctly reapply the pair in that state.
- Existing protection is preserved. In particular an already-invisible provider is not asked to act and lose Invisible. If that leaves Sneak missing, the summary names the member rather than silently cancelling their protection. Sneak-stage methods are exhausted before the combined request proceeds to Invisible, so partial Sneak failure does not prevent preparing Invisible on other eligible members.
- Preparation pauses ordinary job work and holds follow/path/zone walking through a separate temporary follower gate. It uses the existing ActionQueue and Spell/JobAbility/UseItem adapters in a dedicated worker queue while the normal queue is disabled. Prior Act/Pause and manual-follow state are restored only when no later Control transition superseded the lease. Manual takeover remains paused; an ordinary Pause during preparation releases the hold and allows ordinary following. Combat, zone/job change, cancellation and unload retire owned work. Cleanup occurs before Trust roles are destroyed.
- A worker waits for actual target buff observation and queue completion (or a 15-second attempt limit). Delayed buffs do not count merely because an action was dispatched. The issuer refreshes observations between attempts and reports `[Trust] Stealth: Covered X/X - Missing: Name (effect)`. Attempts are bounded once per provider/method/target; stale or duplicate session messages cannot reissue completed work. Hold timestamps are checked against the session lifetime even after the short replay cache is purged. Issuer timeout is 180 seconds, disconnected receiver lease timeout 190 seconds. A retreating/mounted/engaged issuer cannot start; a receiver owned by another preparation or interrupted by new control is excluded from further assignments. There is no ongoing maintenance while travelling.
- Normal chat stays concise. Existing logging (`//trust log`, `//trust log filter PartyStealth`) records provider/method/target, skipped unavailable work, observed/unobserved effects and interruptions. `//trust stealth status` identifies the current provider and target when waiting on an attempt. Lost IPC can defer a remote client's restoration until its lease expires; this is bounded, not a guaranteed instantaneous all-client cancellation.

Mechanics references checked during implementation: https://ffxiclopedia.fandom.com/wiki/Accession (Sneak/Invisible compatible), https://ffxiclopedia.fandom.com/wiki/Invisible_(Status_Effect) (acting can remove Invisible and Hide is distinct), and Spectral Jig notes at https://www.ffxiah.com/forum/topic/27566/the-last-dance-ii-the-dnc-encyclopedia/ plus existing NIN tool helpers. These support planning rules, not a claim of live verification.

Host verification: all 47 menu/movement/pull/Aggro suites pass on Lua 5.4 with existing Windower literal-method normalization; changed Lua parses and `git diff --check` passes. New planner checks cover priority, self-last casting, area/range/zone restrictions, existing effects, recast waits and bounded attempts. The production coordinator/receiver/Control harness simulates IPC, queue completion, delayed buffs, spell recasts, mixed magic/Jig/item parties, failed casts with fallback, partial coverage, unresponsive clients, cancellation, duplicate holds/stale actions, lost-release lease expiry, prior cast completion, ninja tools, mounted rejection, and control-state restoration. Production follow regressions additionally confirm preparation blocks formation/path/zone walking. Spell/ability/item execution and server packets are mocked in this harness. Lua 5.1 and live FFXI are not available; no in-game test is claimed.

Install/rollback: unload Trust on all participating clients, back up the addon, merge the delivered `trust/` over the current `df779de4` testing build, then reload all clients. This is a patch, not a fresh installation. README.md, WORKFLOW.md and this cumulative TESTING.md are inside `trust/`, alongside runtime files and regression tests. To roll back, restore all changed pre-existing runtime files listed in PATCH-BUILD.json from `df779de4`; the new unused `cylibs/trust/stealth/` files can then be removed. Do not roll back only GeneralCommands while leaving the new initialization/control/follow hooks installed.

Live checks pending:

1. Nearby unmounted WHM/BRD plus a client without spells: run `//trust stealth` once from the party leader. Verify missing Sneak is cast on everyone before Invisible, the caster receives Invisible last, and the summary agrees with real buff icons. Confirm ordinary recast time does not trigger premature item consumption.
2. Repeat with Sneak-only and Invisible-only requests, then repeat while already covered; verify no unnecessary actions. Give one character existing Invisible but no Sneak and verify its protection is preserved and any missing Sneak is reported accurately.
3. Test DNC Spectral Jig with neither effect, then with Sneak already present; test NIN main/sub with and without specific/universal tools, and an item-only member with oil/powder. Verify no tool/item is consumed without a matching usable method. No item purchases or bag moves should occur.
4. Test SCH/main and /SCH already in Light Arts/Addendum: White, with zero/one/multiple charges and adequate/low MP; compare a tightly grouped party against one member beyond 9 yalms. Confirm actual area buff observations and sensible single-target fallback. Recheck invisible-last behavior after partial/no-effect casts.
5. Begin from mixed Active/Paused clients and confirm original state and follow behavior return. During preparation issue ordinary Pause, Act, Stop, stick takeover, cancel, zone or engage. Verify new control wins, there is no late queued action, and no follower remains stuck with the temporary hold. Follow Fan Out, ordinary pathing and Retreat outside preparation should be unchanged.
6. Unload or disable IPC on a receiver, move someone beyond 20 yalms, and interrupt a cast. Verify no overlapping provider work, truthful partial coverage, bounded cleanup and no persistent travel upkeep. For problems, record all clients' PartyStealth logs, job/subjob, mode, positions, initial buffs and available methods/items.

---

# BRD support-job singing - 2026-11-11

Branch `test/subjob-singing`, based on published `9b54e0bb`. User reports Myrr sings neither idle nor engaged and asks about BRD subjob. Inspection finds a concrete subjob blocker: PartyMember song count/list/capacity/presence and NumExpiringSongsCondition resolve only the main-job Singer. A BRD support-job Singer exists, but capacity reports zero, rejecting even song one. A shared lifecycle-safe resolver now finds an initialized main or subjob Singer. All five lookups use it, restoring capacity, tracking and expiry checks without changing mode, song choices or order.

The BRD capacity method now returns one for the support job. Reference checked: https://ffxiclopedia.fandom.com/wiki/Bard_Support_Job and https://ffxiclopedia.fandom.com/wiki/Bard describe the one-song limit without an instrument. Main-job capacity logic remains unchanged. This prevents the support-job singer trying to maintain two competing songs after resolving the zero-capacity bug. Existing first-nonempty-slot priority applies. Spells still require eligible song modes, learned/recast-ready spells, standing time and other existing conditions. No combat-only requirement is added or removed.

Host: all 45 menu/movement/pull/Aggro suites pass on Lua 5.4 with existing Windower literal-method normalization. New production-method regression covers BRD main/sub resolution, actual capacity gates (first subjob slot allowed, later ones rejected), song count/list/presence, expiring-song refresh and missing/uninitialized roles. Changed Lua files compile and whitespace checks pass. Live Myrr settings and game behavior have not been observed; this establishes a code-level subjob defect, not proof that every instance of silent singing has the same cause. Lua 5.1 unavailable. Upstream weapon-database port remains deferred while singing is investigated.

Install with Trust unloaded: back up the addon, merge trust/ over the latest testing build and reload. Runtime files: party_member.lua, num_expiring_songs.lua, BRD.lua and the new singer_util.lua. No saved character settings are included. README.md, WORKFLOW.md and this cumulative TESTING.md accompany the patch inside trust/. PATCH-BUILD.json identifies the published source. Restore the three changed existing Lua files from `9b54e0bb` to roll back; the unused helper may remain or be removed.

Live check: on /BRD with Trust Active, Sing Songs Auto and a learned first nonempty song in the active set, stand still and verify a missing song starts outside combat. Confirm it refreshes and does not alternate through later slots as if two-song capacity existed. Repeat engaged. On BRD main, verify existing two-song and higher-capacity behavior. If Myrr remains silent, collect her current Trust debug log plus active job/subjob, song mode and active set; main-only lookup does not explain a main-BRD failure.

# Readable command feedback - 2026-11-11

Branch `test/command-feedback`, based on published `e2858bd8`. The shared command dispatcher no longer prepends internal class names (GeneralTrustCommands, AssistTrustCommands and job command classes) to successful returned messages. It no longer appends a period to failures, preventing doubled punctuation and handling missing failure text with Command failed. Existing quiet scopes still suppress successes and leave failures visible.

Trust's normal/system/error chat helpers now use a shared renderer with [Trust] in label color 200. Heading/value messages use heading color 167 and neutral-white values; Active/ON are green 158 and Paused/OFF are red 167. Error text uses the error color with the same [Trust] label. Existing fragment-formatted text is preserved. The alternate States.lua helper uses the same renderer so load order cannot restore Trust: prefixes. Plain handler return values/control flow are retained for callers that inspect them. Custom direct-formatted Fan Out/Autosuggest/Mount/Following count/Ready/Standdown messages are unchanged.

Common wording is shortened for Act/Pause and group scope, Assist/Follow and distances, combat positioning, healing alliance state, Magic Burst elements, paths, pull randomization/return position, sound/log filters, warp/send requests, skillchain settings/spam TP and BRD/GEO/SCH/BLU/PUP/WHM job responses. All remaining returned command messages also gain the shared class-free label. State reports remain distinct from requested remote actions. Names and forwarded command text are retained, and generated separators use ASCII hyphens. No command execution, target selection, IPC routing, settings or combat/follow behavior is intentionally changed.

Host verification: all 44 menu/movement/pull/Aggro suites pass on Lua 5.4 with existing Windower literal-method normalization. The new test invokes actual root helpers and the production command dispatcher, checking labels, name/state colors, class-name removal, failure punctuation/fallback, no success for nil messages, nested quiet success suppression and visible quiet errors. It also exercises the alternate States.lua helper. Existing coordination/follow receipt/mount command tests pass. Changed Lua files compile and whitespace checks pass. These are host simulations/static checks; actual FFXI font/color rendering and multiclient chat frequency remain pending. Lua 5.1 was unavailable.

Install with Trust unloaded: back up the addon, merge trust/ over the latest testing build, then reload participating clients. The new command_message.lua helper must accompany Trust.lua, States.lua and trust_commands.lua. This patch includes all changed command modules and tests plus README.md, WORKFLOW.md and cumulative TESTING.md inside trust/. PATCH-BUILD.json identifies the published source. Restore this patch's runtime files from `e2858bd8` to roll back; keep data/.

Live checks: Act/Pause/Toggle; Assist a named member; named Follow and follow start/pause/distance; combat positioning and distances; MB element switches; sound/logging toggles; and the relevant BRD/job commands. Confirm no internal class names, readable white names/values and green/red states. Exercise Ready/Standdown/stick-follow/Mount all and verify their existing custom summaries remain single messages. Trigger an invalid command argument and check one labeled error without added punctuation. Check status/help output and native FFXI encoding.

# Fan Out without height cutoffs - 2026-11-11

Branch `test/fan-height`, based on published `96ec065f`. User requests no elevation cutoff while Fan Out is on. Always-follow travel with Fan Out enabled now keeps its formation destination across any height difference, removing the former one-yalm formation cutoff. Its direct-follow fallback (for example missing formation membership) also bypasses the former six-yalm height cutoff. The 35-yalm horizontal range is unchanged. Fan Out off, recorded Path mode and Retreat retain their existing height behavior; Retreat still suppresses Fan Out. No settings/defaults or pulling/combat behavior changes.

This changes destination eligibility, not terrain navigation. It continues using existing running/formation/recovery behavior. Historical descriptions of the one/six-yalm limits below apply to the earlier batches; the six-yalm limit still applies outside active Fan Out travel.

Host: all 43 menu/movement/pull/Aggro suites pass on Lua 5.4 with existing Windower literal-method normalization. The production follower regression covers positive/negative heights of 6 and 20 yalms, continued formation movement, direct-follow fallback and retained fan-off/Path/Retreat behavior. Updated height regression fails against the former follower. Both changed Lua files compile and whitespace checks pass. Live ledges/stairs, mounted travel and native FFXI movement remain pending; Lua 5.1 was unavailable.

Install: unload Trust, back up the addon, merge trust/ over the latest follow-recovery testing build, then reload. Only follower.lua changes at runtime. The regression, README.md, WORKFLOW.md and cumulative TESTING.md are inside trust/. PATCH-BUILD.json identifies the published source. Restore follower.lua from `96ec065f` to roll back; keep data/.

Live check: with Fan Out on, walk the leader down a traversable drop and across stairs while followers remain within horizontal range; confirm following continues through the elevation difference. Repeat mounted and unmounted. Compare Fan Out off and verify normal flat travel, Pause, Retreat and recorded paths retain their prior behavior.

# Recoverable ordinary follow - 2026-11-11

Branch `test/follow-recovery`, based on published `e61c7f96`. User-provided `recovery-Myrr.log` contains 260 entries over November 1-11: 129 detour entries, 17 permanent follow-pause entries and 42 detours starting less than one horizontal yalm from their logged destination. Latest logged detour at 03:32:02 starts 0.63 yalms away. This confirms recovery can contribute to apparent doubling back and explicitly stopped following, but the log does not identify Fan Out state or prove every observed reversal has this cause. Original log is retained as supplied; timestamps are its own recorded values.

Ordinary following now steers directly when horizontal distance is within max(arrival radius, configured detour distance), avoiding a sideways recovery step larger than the remaining correction. This preserves the actual arrival tolerance and still honors input/cast/status blockers. Farther obstruction retains bounded detour attempts. Exhaustion now holds the existing action/target briefly for the configured recovery interval, then retries the current goal; movement of the goal by at least max(min_movement, arrival radius) releases the wait early. Intentional cast/menu/status holds do not consume the retry interval. The action's timeout budget is renewed for the next attempt cycle. Ordinary following no longer sets recovery_paused or cancels itself solely because recovery attempts were exhausted, including recovery Pause mode (which still performs no detours). Pulling cooldown/cancellation and recorded-path hard-pause behavior are unchanged.

Existing recovery diagnostics additionally record near-goal direct-steering entry (formation flag, distance, radius, goal), blocker/resume reasons and wait/retry events. Near-goal/blocker entries are file-only; existing verbose control governs recovery retry chat. No full per-frame formation/heading trace is added. These logs still cannot capture every possible stop or stale-destination reversal.

Height investigation: follower.lua allows Fan Out only below 1 vertical yalm and ordinary follow destinations only below 6 vertical yalms, within 35 horizontal yalms. The absolute height difference applies upward and downward. Thus a steep leader drop can stop new destinations even though horizontal range is adequate. That guard is unchanged in this recovery-only patch; no cliff/terrain navigation capability is implied. The earlier stale ordinary-follow destination queue remains a separate potential contributor and is not changed here.

Host verification: all 43 menu/movement/pull/Aggro suites pass on host Lua 5.4 with existing Windower literal-method normalization. New production-adapter regression first failed against the old code for the 0.63-yalm case, then passed for no near-goal detours, retained far-obstruction action/target, renewed timeout budget, goal/timed retry and cast guards. Existing pull/path, mounted following and formation tests pass. Both changed Lua files compile and whitespace checks pass. These are simulations/static checks; live Windower movement, collision and rendering remain pending. Lua 5.1 was unavailable.

Install: unload Trust, back up the addon, merge trust/ over the latest testing build and reload. Only recovery.lua changes at runtime; the regression and README.md, WORKFLOW.md and this cumulative TESTING.md are inside trust/. PATCH-BUILD.json identifies the published source. Reload clears any old session recovery_paused state. Restore recovery.lua from `e61c7f96` to roll back. Keep data/.

Live checks: repeat ordinary and Fan Out travel, mounted/unmounted, with short stops/turns near the leader. Verify small corrections do not initiate large sideways steps. With a safe obstruction, confirm farther attempts transition to waiting/retrying and following resumes when the leader changes position; no manual follow start should be needed because of exhausted ordinary-follow attempts. Check cast pause preference, manual takeover, follow Off and pull ownership. Retain recovery-Myrr.log with approximate incident times. Separately note any steep drop with a height difference >=6 because that guard remains.

# Mount-all convergence - 2026-11-11

Branch `test/mount-all-toggle`, based on published `fa6a8f22`. Bare `//trust mount all` now chooses one explicit desired state from the issuer's current status: Mount/Chocobo means dismount; otherwise mount Raptor. `//trust mount all Raptor` (or another resource mount name, including multiword names) always requests mounting, regardless of issuer state. `//trust mount dismount all` always requests dismounting. Recipients receive the internal `trust mount request mount <name>` or `trust mount request dismount` command and never toggle or rebroadcast. Already-mounted clients keep their current mount; clients already on foot do nothing for a dismount request.

The group request is sent independently of local eligibility. Local unlearned mount/status/Mog House/incapacitation failures are reported without preventing eligible recipients from acting. Learned names are checked case-insensitively with refreshed unlocks; unknown resource names are rejected without relaying. Existing local named/random/default/dismount forms remain available. Mount/dismount still use the existing action queue and packet actions. No new packets or retry/acknowledgment scheme is introduced. Success feedback says requested, not mounted: late server rejection (for example a restricted zone) still relies on native game feedback. The existing all-client broadcast scope includes nonparty receiving Trust clients. IPC Off/Receive-only applies locally and states local-only scope.

Normal group feedback is [Trust] Mount <name> - Requested on all clients. or [Trust] Dismount - Requested on all clients. Recipients stay quiet on success/no-op and retain normal failure reporting. Mount commands may commit eligible menu drafts before acting. No character settings, following behavior or movement defaults change.

Host: 43 menu/movement/pull/Aggro suites pass on Lua 5.4 with existing Windower literal-method normalization. The new test invokes the real constructor/dispatcher and replays the exact relay text on mounted, foot, Chocobo and engaged clients. It covers issuer-based choice, explicit override, multiword/case-insensitive names, no rebroadcast, already-correct no-ops, local failure isolation, unlearned/unknown mounts, Mog House/incapacitation, IPC scope and existing local forms. Changed Lua files compile and whitespace checks pass. Live Windower/FFXI mounting, queue timing and native rejection feedback remain pending; Lua 5.1 was unavailable.

Install with Trust unloaded, back up the addon, merge this ZIP's trust/ over the current testing build, then reload all participating clients. Both runtime files (MountCommands.lua and menu_command_policy.lua) must be installed on recipients too. WORKFLOW.md, this cumulative TESTING.md and README.md are inside trust/. PATCH-BUILD.json identifies the published source. Restore the two runtime files from `fa6a8f22` to roll back. Keep data/.

Live checks: start with a mixed group and an issuer on foot, run bare mount all, and confirm mounted clients stay mounted while eligible foot clients mount Raptor. Repeat with the issuer mounted and confirm everyone dismounts. From a mounted issuer explicitly request mount all Raptor; from a foot issuer request mount dismount all. Test an unlearned mount on one recipient and a client unable to mount in its zone. Verify one issuer request message and useful recipient failure/native rejection feedback. Repeat with IPC sending disabled to confirm local-only messaging.

# Autosuggest command and follow feedback - 2026-11-11

Branch `test/autosuggest-command`, based on published `7f46ed94`. Adds `//trust autosuggest [on|off]`: bare toggles locally; explicit states are idempotent. Feedback is [Trust] Autosuggest ON/OFF with green ON/red OFF. Changes save per character through the existing settings owner/event, so Off hides an existing popup and skips matching immediately. Menu policy commits eligible drafts first, preventing an older Autosuggest editor draft from overwriting the command. Help discovers the command through its registration.

The prior factory setting was true, inherited from upstream (`cdb00256` introduced the existing default). It is now false for new/missing settings, preserving explicit saved true/false preferences. The user saw Cioara's suggestions enabled again; the cause is not established. No profile reset or forced override of Cioara's saved setting is included. Run `//trust autosuggest off` to set the existing profile explicitly.

User follow feedback: Myrr doubled back again while mounted after the mounted-follow patch. Mounted travel permission and follower oscillation are separate issues; the latter remains unresolved and no follow movement logic changes in this batch. Git history places the former mounted rejection in the movement-recovery addition `493260b7` on November 1, 2026, rather than the original follower. The guard omitted Chocobo/Mount until `2f443865`.

Host verification: all 42 menu/movement/pull/Aggro suites pass on host Lua 5.4 with existing Windower literal-method normalization, including command dispatch, toggle, repeated explicit values, invalid arguments, formatted feedback, menu policy and Off default. Existing autocomplete tests verify Off skips matching/UI updates and saved-setting events hide the popup. Changed Lua files compile and whitespace checks pass. Live command/menu synchronization and persistence after actual Windower reload remain pending. Lua 5.1/runtime FFXI testing was unavailable.

Install: unload Trust, back up addon/settings, merge trust/ over the latest testing build and reload. Runtime files are GeneralCommands.lua, menu_command_policy.lua and TrustAddonSettings.lua. No saved character files are included. README.md, WORKFLOW.md and this cumulative TESTING.md accompany the patch inside trust/. PATCH-BUILD.json identifies its published source. Restore those three runtime files from `7f46ed94` to roll back.

Live check: run autosuggest off while a popup is visible and verify it vanishes. Reload and confirm Off persists. Run on, repeated on, bare toggle and invalid arguments. With the Autosuggest settings menu open, change its draft then run the explicit command and confirm the requested final value survives reopening. Repeat on a disposable new profile to verify the Off factory default.

# Mounted following - 2026-11-11

Branch `test/mounted-follow`, based on published `92fd4fcc`. The movement adapter previously accepted only Idle/Engaged status and the formation gate accepted only Idle. Windower's current Resources `resources_data/statuses.lua` (blob `504e81b4704656a0bb974042d56019915ab81148`) identifies status 5 as Chocobo and 85 as Mount. These statuses now pass movement recovery only for following. Mounted ordinary following shares idle travel's native-menu/chat/Trust-menu exceptions and honors the existing cast pause preference. Fan Out accepts both mounted statuses. Mounting and dismounting restart Always following through the existing status-change handler.

Pulling and recorded-path status guards are unchanged. Explicit follow Off/manual pause, pull movement ownership, death/resting/event/crafting status and incapacitating buffs still block their existing movement paths. Retreat keeps its close-follow behavior and does not fan out. No settings/defaults or BRD code change in this batch. The broader peaceful-travel double-back investigation remains unresolved.

Host verification: all 41 menu/movement/pulling/Aggro suites pass on Lua 5.4 with existing Windower syntax normalization. Added regression covers both mounted status IDs, Fan Out and ordinary follow, overlays, opt-in cast pause, Bind, other blocked statuses, pull/manual ownership and mounting/dismounting follow restarts. Both new mounted test extensions fail against their previous runtime files, then pass with the patch. All four changed Lua files compile and whitespace checks pass. These are host simulations/static checks; live mounted movement and native FFXI status transitions remain unverified. No Lua 5.1 runtime was available.

Install with Trust unloaded, back up the addon, merge trust/ over the current testing build and reload. Only recovery.lua and follower.lua change at runtime. The two regression files and README.md, WORKFLOW.md and this cumulative TESTING.md are included inside trust/. PATCH-BUILD.json identifies the published source. Restore the two runtime files from `92fd4fcc` to roll back. Keep data/.

Live check: establish following, mount both leader and follower, and travel with Fan Out on and off. Mount/dismount the follower while the leader keeps moving. Repeat with chat/native inventory/Trust menu open and while Paused. Check manual stick takeover still releases movement. If available, repeat with a rental Chocobo. Confirm ordinary unmounted following and Retreat retain their behavior.

# BRD picker and Filter polish - 2026-11-11

Branch `test/brd-picker-polish`, based on published `59e194a3`. This follows the user's report that confirming Mage's Ballad and Advancing March in Dummy Songs did not change the main song list and reopening often highlighted Scop's Operetta. Dummy Songs is a separate shared list, not the main five-slot songset. A dummy that overlaps a main song's buff is still rejected. That remains intentional. The exact live sequence behind the reported highlight has not been captured.

Confirmed code issues: multi-picker cells changed their displayed selection before validation; page rebuilding reused selected row indices and emitted deselection callbacks against refreshed values. Rejected choices now restore the prior cell value. Fast-picker paging/filtering separates logical selected values from visual row rebuilds, guards missing deselection indices, and preserves selections outside the filtered page. Dummy picker rows show song names directly and its title identifies the shared scope. An accepted dummy choice still saves through the named editor's existing writer.

The BRD editor removes the Help/Reset children and exposes Clear. Clear sets only the selected main Song 1-5 slot to None, saves it and reopens at that slot. It is unavailable on the Dummy Songs row. It does not clear the entire set or restore factory songs. Preview, Pianissimo, Marcato and existing song choices/order are unchanged. The Config refresh threshold range is now 1-180 seconds; existing values/defaults are retained. This is seconds remaining before refresh, not a singing delay. Historical Reset instructions below apply to older batches.

Filter uses a 260-pixel field in a 300-pixel window, a 24-character query bound and Enter/Escape instructions. Shared text fields accept printable characters rather than keyboard names, preserve typed letter case, reject Ctrl/Alt typing shortcuts as text, constrain rendered text/caret to the artwork and remove the duplicate vertical text offset. Enter applies the query; Escape cancels the pending search edit. Matching is case-insensitive and literal. Paging/filter changes retain selected values even when hidden. Native text rendering and keyboard release behavior still require Windower testing.

Host: 41 menu/movement/pull/Aggro suites pass on Lua 5.4 with Windower literal-method normalization. New production-method tests cover arrows/modifiers not becoming text, character case, Backspace, query limits, submit/cancel callbacks, paging selection preservation, rejected/accepted multi-picker choices and Clear affecting one slot. Existing BRD save/reopen and compact-capacity tests pass. Changed Lua files compile, whitespace checks pass, and the production shared-settings writer passes against real host SQLite. No live FFXI/UI rendering or Lua 5.1 runtime verification was available.

Install this patch over the BRD optional-song batch (`59e194a3`), with Trust unloaded and a backup of addon/settings. Merge trust/ and reload; keep data/. PATCH-BUILD.json identifies the published source. WORKFLOW.md, TESTING.md and README.md are inside trust/. Restore the changed files from the previous batch to roll back; no settings migration is introduced.

Live checks:
1. Open Dummy Songs, Clear All, choose two songs with buffs different from the main set and Confirm. Reopen and verify those exact selections. Repeat while paging and filtering. Try a conflicting dummy and confirm a visible validation error with the old value retained.
2. Select a main Song slot, use Clear, and verify just that slot becomes None and remains selected. Reopen/reload and check other slots, dummy choices and other sets remain unchanged.
3. Filter by ballad and BALLAD, use Backspace, then Up/Down/modifier keys. Confirm no key names appear in the query. Enter applies; Escape cancels a new edit. Type a long query and inspect text, caret, field alignment and native input isolation.
4. Set the refresh threshold to 1, confirm/reopen, then restore the desired value. Verify Preview, Pianissimo and Marcato retain their prior behavior.

# BRD optional song slots and named editing - 2026-11-11

Repository `rerorriM-Mirrorer/trust`, branch `test/brd-empty-songs`, based on published `ef0d2d21`. The testing delivery identifies its published commit in PATCH-BUILD.json. No character profiles, default song choices or song order are changed by installation. Follow double-back investigation remains separate and unresolved.

The editor offers None in each of its five real-song slots. Repeated None slots and zero dummy songs are valid. Saved empty slots use the literal string 'None' so a missing table entry cannot accidentally truncate later slots or be mistaken for a missing default. Runtime also tolerates nil holes and compacts only the active singing list in numeric slot order. Normal singing and missing-song Pianissimo use the compact ordinal for capacity checks. With no dummy songs, real songs no longer wait on the dummy activation threshold. Existing dummy behavior remains when configured. An entirely empty set queues no singing abilities. The specialized four-real/two-dummy gear rehearsal reports its requirements instead of indexing absent songs.

The edited songset name appears in the editor window header and menu information title. The songset list initially focuses the active set, remembers the set being edited on return, and binds each open editor's save callbacks to that named set. Confirmed song-field edits and dummy-picker confirmations save the draft without moving focus out of the editor. Dummy choices remain shared across sets, as before. Reset still intentionally restores factory settings; it is not a clear operation. To remove dummy songs, deselect all in Dummy Songs and Confirm.

Host verification: 40 menu/movement/pulling/Aggro suites passed, including a new production-menu-callback and singer-builder regression. The regression covers nil holes, None anywhere, empty and preserved dummy lists, duplicates and conflicting dummy buffs, named window title, save/reopen isolation, initial and remembered songset selection, song priority, compact capacity gates, missing-song Pianissimo and an entirely empty set. It fails against the old mandatory-five-song validator. Changed Lua files compile on host Lua 5.4 with existing Windower literal-method normalization. The production shared settings writer also passed against host SQLite. These are simulated/static checks, not live FFXI or native UI tests. Lua 5.1 and Windower rendering were not available here.

Install: unload Trust, back up the current addon and character settings, merge this ZIP's trust/ folder over the latest testing installation, then reload. Keep data/. All six runtime Lua files, including the new helper, must be installed together. WORKFLOW.md, this cumulative TESTING.md, README.md and the new regression are included inside trust/. To roll back, restore the backed-up files and any profiles edited to contain None, since older singing code cannot consume those placeholders.

Live checks:
1. Edit a non-Default set. Confirm its name at the top, change one song, return to the set list and reopen Edit. Confirm both the selected set and saved song remain correct. Check Default is unchanged and repeat after reload.
2. Clear every dummy selection and Confirm. Reopen to verify None. Re-add a dummy on a disposable profile, save a real-song change and confirm the dummy remains selected.
3. In a disposable set, use Mage's Ballad, Valor Minuet and Army's Paeon II with other slots None, including a None between songs. Verify the first two are sung with two-song capacity and the third only when the existing capacity detector permits three. Do not change live character order as part of installation.
4. Verify an all-None set is quiet, ordinary full songsets retain dummy behavior, and empty slots can be revisited without errors. Check keyboard/controller focus and optional missing-song Pianissimo.

# Fan relay and feedback fix - 2026-11-10

The user saw Usage errors on fanall recipients because the new general fan handler rejected the relay's trailing --quiet flag. The handler now accepts that flag only with an explicit on/off state. Recipient success stays quiet. The issuer prints [Trust] Fan Out ON/OFF - Requested on all clients., with green ON and red OFF and standard label colors. IPC-disabled feedback states local-only scope.

The original test only inspected outgoing text and missed recipient parsing. Regression now executes the actual TrustCommands dispatcher with the exact fan on --quiet arguments and checks quiet application and formatted feedback. Host checks pass. Live multiclient acceptance is pending. Install GeneralCommands.lua over the current testing build and reload on every receiving client. Compare fanall off and fanall on and confirm both actual formation settings and one issuer message. Earlier peaceful-travel observation: Myrr rejoined the group after Fan Out was disabled; the underlying oscillation cause remains under investigation.

# Idle following with input overlays - 2026-11-10

Based on 772e6ce5, branch `test/idle-follow-input`. Idle following now continues while chat input or Trust's menu is open. Its cast event wait honors Follow settings' Pause for Spells and Abilities (follow.auto_pause), whose factory default is false. Other movement kinds retain their input and casting guards. Existing saved auto_pause values remain effective. This affects movement; moving can still interrupt a cast. The leader can stop to allow casting.

Host recovery regression passed for chat, Trust menu, cast pause on/off and non-idle scopes. Live Windower/FFXI validation is pending. Compare ordinary following and Fan Out while typing and viewing Trust's menu. With auto_pause Off, start a cast while the leader keeps moving; with it On, verify walking pauses and resumes after completion/interruption. Install recovery.lua over the latest Fan command batch and reload. Restore it from 772e6ce5 to roll back.

# Fan Out commands - 2026-11-10

Branch `test/fan-commands` starts at `737ea965`. The user has observed the follower backtracking during peaceful travel and wants a quick way to compare Fan Out on and off. This batch adds `//trust fan [on|off]` and `//trust fanall [on|off]`. Bare fan toggles the local saved preference. Bare fanall chooses the inverse of the issuer's preference and sends that explicit state to every receiving Trust client, including clients outside the current party. Explicit on/off are idempotent. The existing settings event updates live followers. If IPC sending is disabled, fanall applies locally and reports local scope. Remote requests are unconfirmed. Both commands commit eligible menu drafts before changing the saved setting.

Host command regression passes for legacy default, toggle, repeated explicit settings, invalid arguments, relay state and IPC/menu guards. Live FFXI behavior is pending. Run fanall off during peaceful travel, compare the reversal, then fanall on. Record whether it happens near turns, stairs, or shortly after the leader moves. Changes to the backtracking logic are outside this diagnostic comparison.

Install the changed GeneralCommands.lua and menu_command_policy.lua over the current Trust testing install, unload/reload participating clients, and keep data. To roll back, restore both files from 737ea965. The Fan Out preference is saved per character.

# Follow response ASCII punctuation - 2026-11-10

The user reported that the em dash in rejected responses renders as a Japanese character in FFXI. Both rejected and unconfirmed separators now use an ASCII hyphen. Only commands/FollowCommands.lua changes at runtime. The partial-response host regression passes. Live FFXI text rendering remains pending.

# Follow response message — 2026-11-10

Branch `test/follow-response` starts at `237fdbff`. One runtime file, `commands/FollowCommands.lua`, removes the immediate travel Follow me/requested message and formats the existing final receipt as `[Trust] Following: X/X`. Partial responses append rejected or unconfirmed names. Counts cover other party player clients, excluding alter egos. A receipt means the client accepted the follow destination. Solo travel reports 0/0, while IpcMode Send reports unconfirmed because it cannot receive receipts.

Host command regression and syntax checks passed. Live stick travel and IPC checks are pending. Switch characters and move once, check there is one final response, then repeat with an unavailable recipient. Keep the existing bounded retry and timeout. Install the one-file overlay over the all-job menus batch, unload/reload Trust, and keep data. Roll back by restoring FollowCommands.lua from 237fdbff.

# All-job role and Gambit menus — 2026-11-07

Testing branch `test/all-job-gambit-menus` starts at WHM Focus Test 2 (`9f732c7d`). The earlier WHM one-confirm role pickers now apply across jobs that expose those roles. Buffs start with Self-eligible choices and support compatible Self, Ally and Both in Edit. Debuffs, Nukes and Pulling Actions use the Enemy picker. Healing and Ailments go straight to their presets and retain role-specific configuration and blacklist controls. Dedicated role lists omit the Shortcuts button.

Gambits Add shows the allowed targets and Browse together. Browse is a flat list of eligible presets with category labels. One confirm appends an item, selects the new row and returns input to the command column. Edit opens with editor focus. Condition Add uses the target-specific condition picker and returns to the commands with the newly added condition selected. Shared Job gambits and character-local Custom gambits keep their existing settings owners.

Host verification: 38 menu, movement, pull and Aggro suites passed on Lua 5.4 with existing Windower syntax normalization, plus the real SQLite settings writer. Windower/controller and live FFXI checks are pending.

1. On BRD, add an enemy debuff and check the new row and right-column focus. Check Add, Edit, Remove, Copy, Move Up, Move Down, Toggle, Reset and Modes.
2. On RDM and WHM, check the dedicated Buffs, Debuffs, Healing and Ailments lists. Verify spell and preset restrictions and save/reload.
3. In Custom Gambits, add a learned Self song and a Browse preset. Confirm one row per press, right-column focus, and automatic focus when opening Edit. Check a shared Job gambit on a disposable install and try Browse in Reactions.
4. Add a condition using the keyboard and controller, then immediately Edit or Invert it from the right. Verify the action applies to the new condition. Back out of a picker to verify cancellation. Repeat on lists long enough to scroll.

# White Mage menu focus Test 2 — 2026-11-07

Branch `test/whm-menu-focus-t2` starts at White Mage menu Test 1 (`9f914308`). The user reported `collection_view_delegate.lua:328` after adding Protect III, Shell and Haste and then opening their options. Reset hid Move Down and produced the missing vertical scrollbar error. Backing out of Ailments also left a missing job-menu row between Weaponskills and Gambits.

A closed picker now removes itself from the focus stack during disposal. The previous live owner can recover focus and a disposed collection no longer receives cursor moves. Fixed-height command lists skip scrollbar operations. View IDs are unique within the addon session so sibling rows cannot collide during a rebuild. The disappearing rows still need to be checked in Windower. The one-confirm Add behavior, saved buff settings and existing reset semantics are preserved.

Install `Trust-WHM-Menu-Focus-Test2-<commit>-Patch.zip` over `9f914308`. Unload Trust, back up the existing addon, merge the archive's `trust/` folder and reload. Keep `data/`. To roll back, restore the five Lua files from the Test 1 backup. No controller companion updates are required by this patch.

Verification on host Lua 5.4: all six changed Lua files compiled using the existing Windower syntax normalization, all 38 menu/movement/pull/Aggro suites passed, and the shared settings writer passed against host SQLite. The new regression exercises production methods for focus restoration after disposal, nested and locked focus, sibling row IDs, retired cursor moves and fixed-menu scrolling. Live FFXI confirmation is pending.

1. Add Protect III, Shell and Haste. After each addition, move to the command list and open Edit on the new row. Confirm the same buff is selected and inspect its Ability target.
2. On a disposable profile, use Buffs Reset, which restores the factory list. Navigate the full button column in both directions and check Move Down remains visible.
3. Open Ailments and its Add picker, back out, then navigate between Weaponskills and Gambits. On the standard WHM main-job layout the row between them is Food. Repeat with keyboard and mouse and check that the displayed menu and cursor remain in sync.

# White Mage menu Test 1 — 2026-11-07

Repository `rerorriM-Mirrorer/trust`, branch `test/whm-menu-t1`, based on published `d658249f` (Act / Pause / Retreat plus the latest pull and idle follow fixes). The fresh install ZIP is `Trust-WHM-Menu-Test1-<commit>.zip` and identifies its exact source in `trust/FRESH-BUILD.json`. Unload Trust, back up the existing addon folder, then extract `trust/` into `Windower/addons`. For a clean test, keep the old folder aside. To test an existing profile, merge the addon files over the backed-up installation while keeping `data/`. Roll back by restoring the backup, including WHM profiles saved before using Both.

| White Mage menu | Add opens | Initial target |
| --- | --- | --- |
| Buffs | Self-eligible buff picker | Self |
| Debuffs | Enemy debuff picker | Enemy |
| Healing | Heals presets | Preset-defined |
| Ailments | Ailments presets | Preset-defined |
| Nukes | Existing nuke picker | Enemy |
| Pulling → Actions | Existing pull action picker, including Approach and Ranged Attack | Enemy |

The picker opens on the first result. Press Enter with a row focused or click the row to append it and return to the list with the new bottom row focused. Healing and Ailments copy the original preset conditions. Buffs shows Add, Edit, Copy, Remove, Move Up, Move Down, Toggle, Reset and Modes. Edit's Ability target offers the compatible choices from Self, Ally and Both for the selected buff. Both saves one list row. At runtime the Buffer evaluates Self first, then eligible party slots in order, using target-specific default conditions and the existing action queue. Explicit custom conditions keep their assigned condition targets. The WHM menu scope includes a WHM subjob menu when present. In Full layout, the job's existing Settings step remains in the path. Gambits and other jobs retain their existing flows. Pulling target lists and pull modes retain their existing behavior.

Host verification passed. All ten changed Lua files compiled on Lua 5.4 with Windower string-literal method syntax normalized where needed. All 37 menu, movement, pull and Aggro suites passed, including the direct Add, profile-save failure, row selection, WHM scope and Both ordering regressions. The shared settings writer passed against host SQLite. Native Windower rendering, controller input and live FFXI behavior are pending.

1. Start on WHM and open Buffs. Verify the button order, the initial picker cursor, and that mouse click or Enter appends exactly one buff with Self selected. Try adding to an empty list and to a list long enough to scroll. Verify Copy, Move Up, Move Down, Toggle and Remove act on the highlighted row.
2. Add a party-capable buff such as Protect. In Edit change Ability target to Ally, then Both. Verify the spell stays the same after confirming and reloading. With two eligible allies missing the buff, verify Self receives it first and allies follow in party-slot order. Check that existing buffs, range, custom conditions and a disabled row are respected. Check that a self-only spell offers only valid targeting.
3. Add a heal and an ailment preset. Check that their thresholds and status conditions are retained after saving and reloading. Add Dia to Debuffs and Pulling → Actions, and an available spell to Nukes. Verify the new rows land at the bottom of their own lists. With Auto pulling and Dia configured, verify the pull still works.
4. Cancel Add without selecting a row. Check that no row was added. Repeat the navigation with a controller, and compare the Gambits New/Browse flow and a non-WHM job.

# Idle followers and native menus — 2026-11-05

Baseline 23f3bb1 on test/act-pause-retreat-t1. Native inventory menus no longer hold idle ordinary following through movement recovery. Chat, casting, Trust's own menu, status effects and other movement kinds retain their existing checks. Host guard simulation, syntax and pull lifecycle tests passed. Live test pending: leave Sack open on an idle follower and walk the leader out of follow distance.

# Battle menu compatibility — 2026-11-05

Clairvaux's live pulling log confirms the generic Windower menu flag blocked pulls. The relevant check now treats an engaged character with a living monster selected and no subtarget as a battle-menu candidate. This is a heuristic because the flag carries no menu identity. Item menus opened while the same enemy cursor remains active may look identical. Check both the battle panel and Items during combat in-game, including item selection with a subtarget. Idle menu gating remains in effect.

# Dia pull readiness follow-up — 2026-11-05

Baseline: `54087a02`, `test/act-pause-retreat-t1`. Clairvaux's live log showed successful Dia pulls followed by an attempt stuck before cast dispatch. Spell pulls now approach and cast before requesting engagement. A continuous gameplay readiness blocker releases the pull after three seconds. The first blocked state and release record the actual gate and distance in `data/movement/pulling-<character>.log` by default.

Host simulation passed for approach, cast-first ordering, a 9-yalm target after a brief blocker, and release after sustained blockage. Lua syntax and whitespace checks passed. In-game test pending. With PullActionMode Auto and Dia configured, check a nearby unclaimed Mandragora and an out-of-range target. If it stalls, capture the new pulling log. The previous chat log did not identify the exact readiness gate.

# Current Development Status — November 4, 2026 — Act / Pause / Retreat Test 1

- Repository: `rerorriM-Mirrorer/trust`; new working branch `test/act-pause-retreat-t1`, starting published checkpoint `03b874e92abe7e038a8fd72172aea3b5f040f2e9` (Aggro Test 1). Main and the prior Aggro branch are unchanged. Runtime: Trust on Windower Lua; no companion/AHK changes required. Final published SHA is reported with delivery, not embedded as this file's own hash.
- User-authorized command split: Pause stops automated job/reaction actions while retaining ordinary following **and configured Fan Out**, without forced disengage. Act/Start releases Pause/Retreat and enables eligible automation. Toggle switches only local Act/Pause. Stick travel and local/mute takeover use local Pause plus the existing explicit movement/follow release; they never call the new party retreat Stop. First-movement-after-client-switch policy is unchanged.
- Ready now requests **assist issuer -> follow issuer -> Act** on every other participating party client, preserving the issuer's Active/Paused state. A failure before Act is reported and does not start a paused recipient. Standdown Pauses the issuer and other participants, then asks the others to follow the issuer with configured Fan Out. The issuer's old follow target is cleared for both coordinated commands to prevent circular following. Repeated unchanged follow requests keep their existing no-reset behavior.
- Bare Stop now deliberately means **party-wide retreat**, not a local pause: choose a current living in-zone player assist leader, else party leader, else self; set the local/receiving client's session-only Retreat state before cancellation; disable automation, retire prior follow/path destination and native motion, request `/attack off` when engaged, and close-follow the chosen anchor at a temporary 0.3-yalm distance without Fan Out. Retreat also cancels outstanding follow receipts and rejects conflicting named-follow requests so an older retry cannot steal the retreat destination. Ready/explicit handoff release Retreat before assigning a new follow leader. The anchor clears its own follow destination and remains free to move manually. SMN avatar Retreat/BST Heel are requested when the corresponding pet is present. Alter egos are not IPC clients; their native reaction to the summoner/party disengaging needs live validation.
- Stop sends one targeted `partyrequest retreat <anchor>` per unique valid other party player; receivers apply locally without rebroadcast. Stopall [party] is now a compatibility spelling of this same party retreat; it no longer expands Stop to nonparty clients. Pauseall and Actall/Startall retain their existing all-client vs explicit party scope, with party names validated/deduplicated and NPCs excluded. IPC Off/Receive-only Stop still applies locally and truthfully reports no remote request. Other clients must have this updated patch and existing receiving participation enabled; acknowledgments do not prove physical arrival or remote execution.
- Session-only `action_queue.control_state` is Active, Paused or Retreat; `//trust status` includes it. Gates are set before relay callbacks can restart movement. Paused Fan Out actions are permitted in the separate follower queue; Retreat bypasses Fan Out and temporarily uses 0.3 yalms without changing saved Fan Out/distance. Active pulling, casting/action locks, incapacitation, range, zone and existing follower safety gates still apply. Paused path timers no longer advance waypoints; retreat destination replacement disposes the old active path. Act does not replay a canceled retreat path. Internal death/zone/timeout Stop guards remain local safety pauses and do not broadcast retreat; an established Retreat is not downgraded by them.
- Messages: **[Trust] Stand ready!** and **[Trust] Stand down!**, with assist/follow/Act or Pause/follow request details and remote-state-unconfirmed wording. Stop uses **[Trust] Retreat!** with anchor and truthful scope. Menu policy permits Act/Pause/all variants and the party controls immediately without committing editor drafts. Movement menu/status now says Pause; saved `stop_on_movement` field remains compatible.
- Automated verification: **33** menu/movement/formation/pulling/recovery/preferences/control suites passed on host Lua 5.4 using a temporary copy that only normalizes Windower string-literal method syntax. The new control suite includes **49** assertions (production transition/command methods with game/IPC doubles); existing party suite now checks exact Ready assist/follow/Act ordering and failure-before-Act; formation and movement suites check Pause versus Retreat and stick routing. All **43** Aggro assertions and the actual host SQLite writer/persistence suite pass. Nine changed runtime files compile on host Lua 5.3 with only dialect normalization. Diff whitespace check passes.
- Limits: native Lua 5.1/LuaJIT, Windows/Windower loading, real IPC, actual disengage/pet command acceptance, cast-in-progress behavior and physical close-follow/Fan Out are **PENDING**. Existing older `tests/movement_quiet/quiet_test.lua` still has its previously documented incomplete Follow-receipt mock and is excluded, not claimed passing. Most recent relevant user-confirmed Trust live behavior remains the earlier Fan Out feedback; no new live confirmation was provided for Aggro or these control changes.
- Next: live acceptance below. Manual-action priority and the complete Auto/Manual ownership layer remain proposed; this batch establishes command/control semantics first. No automatic per-action handover or flanking change is included.

## Act / Pause / Retreat Test 1 — delivery and live acceptance

Package: `Trust-Act-Pause-Retreat-Test1-Patch-20261104.zip`. Cumulative small overlay on the latest Act/Pause + Follow receipts install (`80b46199`) or Aggro Test 1 (`03b874e9`); prior Aggro runtime files are included unchanged. Unload Trust on **all participating clients**, back up matching files, merge `trust/`, reload everywhere. No AHK/assets/personal data files are supplied. README, WORKFLOW, cumulative TESTING and production-module tests are inside trust/. Rollback to Aggro Test 1: restore the control batch runtime files from `03b874e9`, remove the new `cylibs/trust/control_state.lua`, and reload; saved follow distance and Fan Out preference were not replaced.

**Correction to earlier records:** ~~Pause is an exact alias for Stop; Stop is local and suppresses Fan Out.~~ As explicitly requested November 4, Pause now keeps configured Fan Out, while public Stop is the stronger party retreat override. Earlier dated entries describe their historical packages and are retained intact. Existing follow stop/clear remain explicit local movement controls.

All live tests **PENDING**; record package/source SHA, characters, jobs, client count, modes, commands, actual output and observations:
1. On one client, Act -> Toggle -> Toggle and explicit Pause/Act. Paused character keeps configured Fan Out and normal following; Fan Out Off remains Off. No forced disengage from Pause. Repeated Pause doesn't reset walking. Check status and menu-open controls, including dirty editors.
2. From a started and a paused issuer, Ready: issuer state unchanged; recipients assist/follow issuer and Act in order. From different issuers, Standdown: everyone Paused, other clients follow issuer in configured formation. No self/circular follow; repeated requests preserve an established destination. Confirm `[Trust] Stand ready!` / `[Trust] Stand down!` request messages.
3. Switch clients and move once, both while Active and Paused: local Pause and explicit release, others receive existing follow request. No party retreat/disengage. Same-client neutral/desktop round-trip must not rearm; mute and local-only takeover preserve their previous scopes. Updated movement menu says Pause, old saved option values remain respected.
4. With multiple engaged clients and a SMN avatar/BST pet, Stop from a follower and from the assist anchor. Updated clients stop job/reaction/pull/positioning actions, request disengage and converge to the established assist leader without Fan Out. Anchor remains free to run. Verify pet Retreat/Heel and alter-ego behavior in game. No fight rearming from Aggro, action/status events or old queue callbacks. Casting, Bind, death, menus, terrain or unavailable targets can prevent immediate physical movement; record any refusal rather than treating request dispatch as successful retreat.
5. Verify assist-leader -> party-leader -> self fallback, synthetic target locks, dead/out-of-zone members, one unavailable follower, one unloaded/older/Receive-disabled client and IPC Off. Available clients should act independently; errors identify failure, sender says unconfirmed or local only, and no recipient rebroadcast occurs. All clients must be updated for the new semantics.
6. Repeat Stop while already retreating: unchanged destination stays intact; retry disengage request if still engaged. Pause converts Retreat to ordinary paused formation; Act/Toggle restores eligible automation and saved distance/Fan Out. An explicit follow stop/manual takeover remains authoritative until released. Generic zone/death guards must not silently release an established Retreat.
7. Pause a recorded path near a waypoint: cursor remains fixed until Act. Stop while pathing: path is retired and retreat destination takes over; Act must not resurrect it. Exercise active pull approach/cast/claim/recovery and higher-priority reactions; main/reaction queues remain disabled during Pause/Retreat while ordinary following remains eligible.

Repeat key checks from repository root: `python tests/menu_options/run_shared_file_backend_test.py`, host Lua 5.4 `tests/menu_options/control_state_test.lua` (game/IPC simulated), the updated party/movement/formation suites, and all three `tests/aggro/*_test.lua`. Existing suite normalization requirements remain as recorded above.

---

# Current Development Status — November 4, 2026 — AutoEngage Aggro Test 1

- Repository: `rerorriM-Mirrorer/trust`; branch: `test/autoengage-aggro-t1`. Starting published source checkpoint: `80b46199` on `downloads/trust-act-pause-follow-receipts-20261104`. This includes the latest Act/Pause and Follow receipts development, rather than the older main branch. Main is unchanged. Final publication SHA is supplied with the delivery; this file cannot contain its own final commit hash.
- Runtime: Trust/Windower Lua; no AHK or companion changes. `Always` remains the first/default AutoEngageMode, and saved modes are not migrated. New opt-in `Aggro` keeps valid assist-leader enemies first and supplies a lower-priority party defensive target when none exists. The original Always engage requirements, Mirror/Off behavior and existing queues remain in use.
- Threats: current engaged enemy targeting of a living party member (including alter egos), or a recent observed monster attack/cast/ability against such a member. Existing MobTracker and party-target event paths are reused. Local event memory lasts 8 seconds and records actor ID/index and victim ID; selection is stable while evidence remains valid, with lowest entity ID as deterministic initial tie-break. Self-assist ignores the cursor target produced by its own defensive selection so it cannot perpetuate expired evidence.
- Guards: targetable living monster within 30 yalms, claim explicitly unclaimed or owned by a current party member. Unknown/nonparty nonzero claim owners are rejected. Merely nearby, tracked, claimed or engaged enemies are insufficient defensive evidence. Active pulling or explicit ignore-assist ownership bypasses the resolver entirely, including a puller's deliberate nil target. Zone/assist reset, KO, claim/range/validity loss and expired evidence clear defensive eligibility. No new native disengage action is introduced when evidence disappears.
- Resolver polls every 0.5 seconds of wall time; assist-target events resolve immediately. Party-target changes use existing role updates and queue cleanup. Repeated unchanged targets emit no target-change event. `get_current_party_target()` exposes the same resolved target to initial role/widget consumers. Existing subtarget protection defers target publication while the user has a subtarget open.
- Diagnostics: `//trust aggro` reports Test 1, mode, last decision (`assist`, `defense`, `no-threat`, `inactive`, `puller-owned`), target name/ID, memory count, range/TTL and rejection counts when evaluating defense. It is read-only. Existing logger notices record decision transitions when logging is enabled. No normal-mode per-tick chat output.
- Verification: 43 assertions in three new production-module simulations pass (22 selector, 14 party-target integration, 7 attacker mode/gambit construction) under host Lua 5.3; all three also pass under host Lua 5.4. Five runtime files compile under host Lua 5.3 with temporary normalization of existing Windower string-literal method syntax in GeneralCommands. Thirty-two existing menu/movement/pulling/formation/recovery/preferences suites pass under host Lua 5.4 using a temporary source copy with only that dialect normalization. Actual host SQLite writer/persistence suite passes through the existing LuaSQLite3 API bridge.
- Verification limitations: direct standard-Lua runs of six existing suites fail on unchanged Windower string-literal method syntax; they pass after normalization. The separate older `tests/movement_quiet/quiet_test.lua` remains blocked after normalization because its mock lacks `windower.register_event`, now used by unchanged Follow receipts. This is not counted as passing. Lua 5.1/LuaJIT, Windows, AHK, Windower loading and actual FFXI combat are **PENDING**, not simulated passes.
- Most recent relevant user-reported live result: Fan Out looked/felt good (see November 2 record). No user-confirmed live result exists for this Aggro implementation. Next step: opt-in one-client Aggro acceptance, then a multibox party with alter egos. Manual-action priority, flanking, recorded-path improvements and cutscene widget hiding remain separate requests; none is implemented here.

## AutoEngage Aggro Test 1 — installation and acceptance

Delivery: `Trust-AutoEngage-Aggro-Test1-Patch-20261104.zip`. Small overlay for the latest Act/Pause + Follow receipts checkpoint above. It is not a full Trust install and is not cumulative from main. Unload Trust, back up the five runtime files below, merge `trust/` into the existing addon folder, then reload. Keep assets, data/settings, custom gambits and AHK files. Rollback: restore those files from source checkpoint `80b46199` and remove the new `aggro_target.lua`; choose `Always` before rollback if Aggro was saved to a profile.

Changed runtime payload: `commands/GeneralCommands.lua`, `cylibs/entity/party.lua`, `cylibs/entity/party/party_target.lua`, new `cylibs/entity/party/aggro_target.lua`, `cylibs/trust/roles/attacker.lua`. Matching README/WORKFLOW/TESTING and repeatable tests are inside `trust/`. Existing WORKFLOW was read directly from the branch and compared with NPCMirror main's current canonical guidance; its newer final review/status/publication sequence is followed here without overwriting project history.

Enable: `//trust set AutoEngageMode Aggro`. Inspect: `//trust aggro`. Return: `//trust set AutoEngageMode Always`. Existing normal mode/profile saving controls determine persistence; this patch never forces a profile save.

All live cases below are **PENDING**. Record date, characters/client count, jobs, profile/modes, package SHA, target IDs, diagnostics and actual outcome:

1. **Baseline/regression:** with Always, Off and Mirror, reproduce the existing assist/engage behavior. Reload an unchanged saved profile and confirm its mode remains unchanged; a fresh mode declaration starts at Always. Verify Stop/Pause, Start/Act, Ready, Standdown, close follow, Fan Out and a recorded path still work.
2. **Primary priority:** in Aggro, have the selected assist leader target a valid enemy while a different enemy attacks another party member. Follow the leader's enemy. Clear/change the leader to a friendly or dead target: defend the threatening enemy. Restore a valid leader enemy: switch promptly through the usual shared party-target path.
3. **Threat evidence:** test enemies attacking self, another player and an alter ego; include spell/TP windup and missing/stale `target_index` if observable. Test two threats and confirm no nearest-enemy oscillation. Merely selecting/tracking a nearby unrelated engaged enemy through another party member must not create defensive evidence.
4. **Rejection/lifetime:** unrelated monsters, unknown or foreign claims, friendly NPCs, dead/untargetable/despawned/out-of-range threats, departed/dead victim and KO/zone reset. Where live target observation is absent, event-only evidence should expire after eight seconds without a new hostile observation. Repeat self-assist after expiry: its own selected cursor must not recreate evidence. Party pets are not an additional protected-victim category in Test 1; alter egos are included.
5. **Queues/roles:** WHM/support gambits, melee weaponskills, pet actions and existing positioning should consume the same party combat target; a repeated unchanged defense target should not clean queues repeatedly. Open/close subtargeting, change assist leader/profile/mode, Stop and restart. No direct attack packet or separate action queue is added.
6. **Pull ownership:** Auto, Aggroed and All pulling, including PullActionMode Target, in-range/out-of-range approach, claim handoff, retry, failure and a deliberate nil pull target. Aggro must not steal pull ownership. Switch pulling Off and verify defensive selection resumes normally.
7. **Multibox/stability:** test two then four clients including alter egos; clients use their own observable evidence, not shared omniscient hate. Record divergences, target churn, load cost and unobserved enemies. A manual re-selection of the exact same self-generated defensive cursor is indistinguishable from automatic cursor feedback; select a different enemy or use a remote assist leader to give an explicit new primary target.

Repeat offline checks from repository root:
- `luatex --luaonly tests/aggro/aggro_test.lua`
- `luatex --luaonly tests/aggro/party_target_test.lua`
- `luatex --luaonly tests/aggro/attacker_test.lua`
- `luatex --luaonly tests/menu_options/check_syntax.lua commands/GeneralCommands.lua cylibs/entity/party/aggro_target.lua cylibs/entity/party/party_target.lua cylibs/entity/party.lua cylibs/trust/roles/attacker.lua`

---

# Current Development Status — November 4, 2026 — Act/Pause Aliases + Follow Receipts 1

- Repository `rerorriM-Mirrorer/trust`, testing branch `test/starter-defaults-20261023`. Source commits `afbe319afbbe5c00dd4f34eceb62cea84b6adea9` (four aliases) and `c67a7f69575420f4f7eb61472779171219895b99` (Follow receipts). This batch is unverified in live FFXI; do not treat it as a main-branch or live-tested release.
- `//trust act` / `actall [party]` use the exact Start/Startall handlers; `//trust pause` / `pauseall [party]` use the exact Stop/Stopall handlers. Existing Start/Stop, Toggle, Ready, Standdown, recorded paths, manual takeover, Follow Stop/Clear and Fan Out behavior are unchanged. Stop/Pause disable automated job actions but retain ordinary Always following at close distance without Fan Out. `//trust follow stop` and `//trust follow clear` remain explicit movement/target controls.
- Follow Me keeps its original IPC broadcast for compatibility, then (in IpcMode All) sends a quiet targeted receipt request to each other player character listed in local party slots, excluding self and known NPC alter egos. A receiver invokes the existing named-follow handler and replies `accepted` or `failed`; the sender counts those responses, retries unconfirmed recipients once after approximately 2 seconds, and reports missing responses after approximately 5 seconds. Repeated identical named-follow requests preserve active formation when not paused. Only the latest outstanding request is reported; late duplicates are ignored.
- `[Trust] Follow responses -> X/Y accepted; rejected: ...; unconfirmed: ...` reports acceptance of the follow destination, **not guaranteed walking**, and no response does not prove failure. If a sender is in IPC Send mode it retains legacy Follow Me behavior but cannot receive confirmations. A receiver in IPC Receive mode follows but cannot reply. Confirmation requires participating updated clients to use IPC All; older builds follow the broadcast but cannot confirm. Bare Follow's existing immediate 'requested' message still only confirms local dispatch.
- Existing party commands Ready/Standdown and their IPC request-only acknowledgments remain unchanged; this receipt protocol currently applies only to Follow Me/bare Follow. No AutoEngage Aggro, positioning/flank or manual-action arbitration changes in this batch.
- Changed installable runtime files: `commands/GeneralCommands.lua`, `commands/FollowCommands.lua`. README and these cumulative development documents updated, preserving all earlier testing records. Install the matching branch versions on **every participating FFXI client** for full receipt behavior. Keep personal settings and AHK files; no changes to them.
- Static verification: exact alias-to-existing-handler registration and source delta checks passed before source push; Follow command registrations, original broadcast preservation and existing travel/named-follow dispatch anchors checked; GitHub compare showed only the intended two runtime files before this documentation update. **Lua 5.1/LuaJIT compilation, full simulated suites, Windows/AHK, Windower and live FFXI checks were not run for this batch.** Receipt timing and IPC command ordering still need live confirmation.

Live acceptance — PENDING:
1. On at least three updated multibox clients with IPC All, run `//trust pause`, `//trust act`, `//trust pauseall party`, `//trust actall party`, and `//trust toggle` while following. Confirm paused clients close-follow without combat gambits/Fan Out and activated clients restore configured Fan Out. Verify Start/Stop and Startall/Stopall continue to behave as before.
2. Initiate `//trust follow me`, then bare `//trust follow` from different clients (and controller-stick travel handoff). Expect an immediate local request notice plus one per-request acceptance summary identifying participating clients. Confirm original following and assist states are preserved, repeated requests do not reset formation, and acknowledgments do not imply physical walking while engaged.
3. Repeat with one recipient unloaded, IPC Receive-only/Off, zoning, or out of range: expect unconfirmed/rejected reporting after a bounded retry rather than a false success. IPC Send-only initiator should still send legacy follow without pretending to confirm anyone. Verify ordinary follow from an older client still works without receipts.
4. With summoned alter egos in party, ensure no receipt is expected from NPCs. Test /follow stop, follow clear, manual movement handoff, Ready/Standdown, and duplicate late receipts for regressions. Record actual output and any client that did not accept or follow.

---

# Current Development Status — November 2, 2026 — Travel Follow 1

- Repository `rerorriM-Mirrorer/trust`, branch `test/starter-defaults-20261023`, baseline published `f0c838dc4205ff8ccf1760b954fb9b58fa24d0c1` / local `0d27a998`. User authorized bare `//trust follow` as the exclusive travel takeover command, also invoked directly by AHK stick-message receiver.
- Bare Follow Stops local Trust with manual movement pause, explicitly cancels native follow/run even if already stopped, clears local follow/path target through existing Follow Me, and sends quiet Follow Me to other participating IPC clients. One local BattleStations-style `[Trust] Follow me -> requested` acknowledgment appears even when movement feedback is quiet. Other clients retain assist and Start/Stop state, saved distance and formation preference; existing unchanged-destination guard preserves their active walking/formation.
- Explicit `//trust follow me` remains the simple target request; `//trust follow <name>` remains local named following. Stick receiver calls the exact same travel handler without a queued console command, retaining focus/menu/chat guards and once-per-client-switch sender latch. Mute, Ready (others only), Standdown, widgets and AHK sender are unchanged. The special travel operation always Stops locally; the older Stop-my-Trust preference still governs mute/legacy local-only takeover, not this explicit travel command.
- Verification: production travel handler simulation covers bare dispatch, release ordering, already-stopped repeat, quiet remote request, one acknowledgment, IPC send guard and receiver route. Full 33 simulated suites pass under host Lua 5.4 with temporary Windower syntax normalization. Native Windower/FFXI acceptance PENDING.
- Delivery `Trust-Travel-Follow1-Patch-20261102.zip`: requires current Party Commands + Ready Others Only patches. Unload Trust on all clients, merge trust/, reload. Runtime files Trust.lua and commands/FollowCommands.lua; README/WORKFLOW/TESTING inside trust/. No AHK/assets/settings replacement. Rollback restore these two runtime files from preceding packages.

Live acceptance — PENDING:
1. Type bare Follow while local Trust Started and while already Stopped: local movement/follow/path releases, others follow, one request acknowledgment. Named Follow and Follow Me retain prior behavior.
2. Switch FFXI client and move once: same operation/acknowledgment. Neutral does not rearm. Others retain assist and Start/Stop state; repeating while they already follow does not reset formation. Mute remains explicit leadership.

---

# Current Development Status — November 2, 2026 — Ready Others Only 1

- Repository `rerorriM-Mirrorer/trust`, branch `test/starter-defaults-20261023`; baseline published `7e6e0ef5626f7a06148561b2cd2cd36d98cfd374` / identical local tree `b8c1c62a`. User requested Ready to Start only everyone else. Assist leadership and acknowledgment remain; only the local Start is removed. Initiator retains both an existing Started or Stopped state without firing its relay.
- Recipients retain ordered assist-then-Start, party/IPC participation rules, idempotence and failure reporting. Ready without other party members now explicitly reports no recipients and unchanged local Start/Stop state. Standdown, mute, stick, following, widgets and settings are unchanged. Previous batch's local Ready Start description below is historical and superseded by this entry.
- Delivery `Trust-Ready-OthersOnly1-Patch-20261102.zip`: requires preceding Party Commands / Focus Stick / Widgets build. Unload Trust on participating clients, merge trust/ (one runtime file: commands/GeneralCommands.lua), reload. README/WORKFLOW/TESTING are inside trust/. No AHK/settings/assets replacement. Rollback restore previous GeneralCommands.lua from preceding cumulative package.
- Verification: production Ready/Standdown simulated suite passes, including stopped and started initiators retaining state with zero relay writes; recipient assist/Start, repeat requests, scope/validation/partial failure and follow preservation still pass. Host Lua 5.4 with temporary Windower syntax normalization; native FFXI acceptance PENDING.

Live test — PENDING:
1. Initiator Trust Stopped: run Ready. It stays Stopped; other receiving party clients assist it and Start. One truthful request acknowledgment.
2. Initiator Started: Ready leaves it Started. Repeat while others are walking; no formation/queue reset. Standdown still stops local and remote actions and arranges following.

---

# Current Development Status — November 2, 2026 — Party Commands / Focus Stick / Widgets 1

- Repository `rerorriM-Mirrorer/trust`, branch `test/starter-defaults-20261023`; baseline published `fb85d594debbaba2b6f2f0e6178953293829cb40` (identical local tree `52d88745`). User approved coordinated Ready/Standdown and widget adjustments, then explicitly retained whole-Trust Stop on stick takeover and removed neutral rearming. Movement-only takeover is DEFERRED, not implemented. Mute behavior remains the existing explicit handoff.
- `//trust ready`: initiator assists itself and starts; one targeted ordered request per unique other current party name asks the receiving Trust to assist the initiator and Start. Following is not changed by Ready, except existing assist-target fallback behavior if a follower has no destination. `//trust standdown`: initiator Stops and clears its own follow target; each recipient Stops then follows initiator. Ordinary following while stopped has no Fan Out, using saved distances. No explicit in-game Disengage is added.
- Uses existing CommandMessage/IpcRelay routing and IpcMode gating. Sending requires All/Send; receiving requires existing All/Receive participation. Only current party names are addressed, excluding self/empty/invalid/duplicate entries; this does not force participation, contact nonparty clients, start remote services or wait for confirmations. Missing Trust/Receive-disabled clients ignore requests. Receiver checks current party membership; invalid/out-of-party payloads do nothing. If a legitimate member cannot follow due to range/zone/validation, Standdown still Stops and reports that follow failure. Ready does not Start a receiver if assist setup fails. Partial success is allowed and reported locally on failing clients.
- One initiating chat acknowledgment: heading “Party standing ready” / “Party standing down” with BattleStations fragment colors (prefix/arrow 200, heading 167, detail neutral 0); explicitly says request sent and remote state unconfirmed, or local only. Remote successes stay quiet, errors remain visible through existing error dispatch. Commands work while a menu is open without forcing a dirty-editor commit or saving tactical mode changes.
- Repeated Start/Stop no longer fire the main ValueRelay when state already matches. Identical active follow destination in Always mode does not reset Recovery, the walking queue, or formation heading. Explicit follow while manually/recovery paused can still resume it. Party assist assignment already compares member IDs; mirror-mode requests now skip an unchanged Mirror setting. Repeated Ready/Standdown still dispatch one request per party name to recover missed delivery, with no disruptive receiver reinitialization.
- Stick sender now fires only once after switching to a different FFXI client. Neutral, held movement, and a desktop round trip do not rearm it; switching away to another FFXI client and back does. First movement follows the existing Stop-my-Trust preference (On default), cancels local Trust/follow/movement, and requests others follow without changing their assist or Started/Stopped states. Existing Send/Ready guards and immediate-ignore/no-delayed-retry semantics remain. Mute retains SC077 full handoff and acknowledgment; it consumes the current client's movement latch as before. No other AHK file or L1 binding changed.
- Pet widget default hidden via `widgets.hide_pet=true` with missing-value fallback. SMN/PUP widget factories return before constructing visuals/gauges/subscriptions; no compact pet layer is created. Pet job automation and entity tracking code is unchanged. Explicit existing/custom `hide_pet=false` can restore the original full widget; no new menu is added. Compact hourglass alpha 155/255 (was 75), book 230/255 (was 185); crystal animation, compact Off priority and other visual behavior preserved.
- Code commits: local `b1eac27b` (commands/idempotence/menu policy), `6654b3c3` (focus-only stick), followed by widget/documentation commit identified in Git history and delivery report. Earlier batch records below are retained as historical behavior, superseded where this entry differs.
- Verification: 33 simulated Lua suites pass on host Lua 5.4 with temporary Windower quoted-string normalization, including production command methods/IPC doubles, duplicate request handling, partial follow failure, tactical menu policy, follow no-op/resume, hidden pet factories, alpha/Off/Idle/Active pulse transitions. Actual sender branches translated to JS pass; six companion lexical/helper checks pass. Existing SQLite writer/save checks pass using the host LuaSQLite3 API bridge. Diff whitespace review passes. Lua 5.1/LuaJIT, native AHK/Windows/Windower/FFXI checks unavailable here and remain PENDING.
- Delivery: `Trust-Party-Commands-Focus-Stick-Widgets1-Cumulative-20261102.zip`, cumulative overlay on existing Trust installation, with README/WORKFLOW/TESTING inside trust/. Stop wrapper and unload Trust on ALL participating clients, merge trust/ plus ONLY xivcrossbar/movement_signal.ahk, then restart both. No assets, personal settings, job factory files or other AHK scripts supplied. Rollback restore preceding Stick Travel / Mute Leadership cumulative code and previous movement_signal.ahk together; hide_pet saved field may remain harmlessly.

Live acceptance — PENDING:
1. Run `//trust standdown` from the intended traveler: its local following clears, other receiving party clients Stop and follow it closely without Fan Out. Switch traveler and move once: local Stop/clear and follow-me request work. Let stick return neutral and move several times on same client: no additional stop or party request. Desktop round trip stays latched; different FFXI client rearms.
2. Run `//trust ready`: initiator and receiving party clients Start; others assist it. Existing following remains; enabled Fan Out resumes as appropriate. One initiating request acknowledgment, no remote success spam. Repeat Ready while walking: no waypoint/formation reset. Repeat Standdown while stopped/following: no interruption.
3. Receive-disabled/unloaded client, nonparty client, zoning/out-of-range follower: verify participation boundaries and truthful acknowledgment; eligible clients still work. Failed Standdown follow reports Stop plus failure. No remote completion claim is made.
4. Mute and existing L1 controls retain prior mapping. Test Ready/Standdown with menu open and dirty editor; action applies without implicit draft commit. No L1 bindings are modified in this package.
5. SMN/PUP with/without pet in Full and Compact: no pet widget/gauges/hit area; pet automation still operates. Check hourglass/book visibility and animated active crystal, Off priority, job changes and reload.
6. Original Stop Keeps Following and responsive pull live tests below remain relevant; this batch does not change pulling or combat positioning. Record native observations here when available.

---

# Current Development Status — November 2, 2026 — Stick Travel / Mute Leadership 1

- Repo `rerorriM-Mirrorer/trust`, branch `test/starter-defaults-20261023`; baseline published `54a24e6da176c52aee2905736ac767f49297d005` / identical local tree `015ed2ac`. User authorized separating travel following from explicit leadership.
- First stick movement after switching FFXI characters sends follow only. Other clients retain assist target and Trust Started/Stopped state. Existing Stop my Trust on movement preference governs local Stop; local follow target is cleared by follow-me. Later neutral-rearmed movements retain local-only cancellation. No automatic repeat while holding input.
- Mute now sends distinct SC077 signal; SC07B is first-stick follow, SC079 is local cancellation. Receiver retains focus/menu/chat/IPC guards, immediate ignore and no delayed retry. With Start others enabled mute retains follow -> assist -> Start handoff. When disabled mute retains follow/assist only and does not claim to have started anyone. Accepted mute request prints one local BattleStations-style acknowledgment even with movement quiet enabled; it confirms request dispatch, not receiver success.
- Only bundled `companions/xivcrossbar/movement_signal.ahk` changes; latest personal controls and other five AHK files stay untouched. Also removed that sender's invalid out-of-scope `states.moveX/moveY` access in its diagnostic line; key/time/window diagnostics remain.
- Delivery `Trust-Stick-Travel-Mute-Leader1-Cumulative-20261102.zip`: unload Trust on all clients and stop wrapper, merge trust/ plus ONLY xivcrossbar/movement_signal.ahk, restart both. Do not replace newer personal_controls/other AHK companions with older copies. Existing addon assets/settings required; no personal settings included. Rollback restore previous Stop Keeps Following code and previous movement_signal.ahk together.
- Verification: 31 simulated Lua suites pass; translated production sender branches pass for follow/local/mute split, neutral/hold/focus, Ready/Send gates; six companion lexical/helper-closure checks pass. Whitespace review passes. Native AHK v2/Windows/Windower/FFXI acceptance PENDING.

Live tests — PENDING:
1. On stopped followers, switch client and move: everyone follows chosen traveler, remains stopped with no Fan Out; assist target unchanged. Repeat on started followers: they remain started, with Fan Out preference unchanged.
2. Same-client movement after neutral cancels local follow/run again, without party broadcast. Holding movement sends once. Menus/chat/cutscenes still block receiver.
3. Mute requests full handoff with Start others On; one local acknowledgment per press, no repeated requests while held. Test Off preference preserves stopped receiver state and follow/assist acknowledgment. Switch back and repeat.
4. Confirm newer XIVCrossbar pet/bank behavior survives replacing only movement_signal.ahk. Confirm no movement diagnostic error from undefined states.

---

# Current Development Status — November 2, 2026 — Stop Keeps Following 1

- Repository `rerorriM-Mirrorer/trust`, branch `test/starter-defaults-20261023`; starting published `0b9fa3b7c1966ea72293d3290ef0de8685c84b50` (local equivalent `2007f18f`). User reports Fan Out looks/feels good in game. New request: Stop pauses Trust actions while ordinary following continues, without Fan Out; Start restores enabled Fan Out.
- Main/reaction queues still stop and active movement/recovery is canceled before the separate ordinary-follow queue restarts. While stopped only Always following (including existing zone assistance) may run; recorded Path mode remains paused. Existing follow distance, status/range/height checks, Fan Out saved preference, and recovery pause remain respected. This does not force follow On or invent a target.
- Manual movement/mute takeover uses a distinct manual pause before stopping Trust, preventing transient follow restart; existing takeover target clearing remains. Start or explicit follow start releases that gate. No new command/option or AHK changes.
- Package `Trust-Stop-Keeps-Following1-Cumulative-20261102.zip` is a cumulative overlay with WORKFLOW.md/TESTING.md/README.md inside trust/. Unload Trust on every client, merge trust/, reload. Existing installation/assets/settings required; no personal settings included. Roll back using preceding Fan Out 1 overlay.
- Verification: all 31 simulated Lua suites pass under host Lua 5.4 with temporary Windower syntax normalization; actual SQLite writer/save checks pass through the existing LuaSQLite3 API bridge. Diff whitespace check passes. These do not replace native Windower/FFXI tests, which remain PENDING.

Live tests — PENDING:
1. Follow leader, Stop while fanned out: cancel offset movement and settle on ordinary follow distance; walk/stop/turn and confirm close following continues with Trust visibly Off. Job actions/reactions/pulling remain stopped.
2. Start: offsets return when Fan Out enabled; saved Fan Out Off remains Off. Repeat stop/start and party-wide commands; recorded paths stay paused while stopped.
3. Move controlled character after neutral while started and already stopped; verify no tug/restart. Mute hands leadership over with local following canceled; Start restores eligible following. Check combat/cutscene/death gates and zone following.

---

# Current Development Status — November 1, 2026 — Follow Fan Out 1

- Trust repository rerorriM-Mirrorer/trust; branch test/starter-defaults-20261023. Starting local afe6789ea54a8bbb0458ab81efdf879201c6d516 / published c735038301417bd1f92c0092fc529a2a772d6b1f. User authorized optional cosmetic fanning with On default after pulling test delivery. Last user-confirmed live result remains mute handoff convenience; responsive pulling and new formation native acceptance pending.
- Following > Fan Out (both editor paths) saves follow.fan_out in existing character-wide addon config. Default true for fresh/missing settings; saved false is respected without a forced migration. Other follow distances, .1y steps and preferences preserved. Runtime missing flag also means enabled.
- For ordinary Always following while idle on roughly the same level (<1y height difference), form five small slots: left/rear, right/rear, rear, then slightly farther left/rear and right/rear. Radius uses each character's follow distance; outer pair 1.2 times that radius. No minimum spacing guaranteed at tiny radii. No peer repulsion/triangulation, navmesh or terrain collision detection added. Existing Recovery still applies; Off restores ordinary following if offsets are inconvenient.
- Deterministic ascending party member IDs (including any alter egos present), excluding the selected follow leader, assign the slots consistently across clients. This is a stable party roster order, NOT literal client-local p1/p2 labels or join order: every client's p0 is itself. Missing leader/self in local party falls back to plain following. Different rosters may have temporary differing slots until membership converges. Party changes can reassign slots; changing selected leader resets heading.
- Heading follows leader displacement accumulated over .3y; standing jitter does not rotate heading, nor does turning in place. Until travel is first observed use a common +X world heading, rather than each follower guessing a different orientation. Zone/leader change resets observation; displacement >16y updates anchor without inferring a teleport heading. Offset remains at leader Z; stairs/large height differences use ordinary following.
- Arrival tolerance .15–.35y plus .15y restart margin lets followers settle. While walking, mutate the current formation action's point/vector rather than queueing stale destinations. Switching to a fallback destination cancels the old slot first. Settings toggle restarts eligible following through existing gates. Existing Stop, recovery pause and active-pull ownership block rearming; recorded paths and combat positioning retain their original behavior. Pulling code and AHK companions unchanged this batch.
- Verification: 31 simulated Lua suites pass, including pure geometry/heading/scaling/consistent-slot tests and actual Follower check/coalescing/fallback wiring. Coverage: saved-off path, Path/engaged/pull/Stop bypass, height fallback, hysteresis, default and both menu entries. Four runtime sources parse with temporary Windower normalization; whitespace review passes. Native Windows/Windower/controller/FFXI tests PENDING. Simulated geometry is not proof of game stopping precision or terrain access.
- Cumulative overlay carries responsive pulling, tenths, neutral takeover and mute handoff. Existing installation/assets/settings required. If on previous package, update only trust/ with Trust unloaded on every client; AHK files are identical. Rollback restore previous code; fan_out saved field can remain harmlessly. No personal data or factory job files supplied.

Live tests — PENDING:
1. With multiple controlled characters, ordinary follow at 1y: move straight, stop, turn in place. Followers should settle left/right/rear without circling from rotation. Repeat turns, short movements and .5/1/1.5y distances; tiny radii may visually overlap within stopping tolerance.
2. Following > Fan Out Off: confirm ordinary following immediately and Off survives reload/job changes. Reenable; keep existing distances/auto_pause choices. Test leader reassignment with mute and differing local p0 views; no literal p-number mapping is claimed.
3. Enter combat, pull, Stop and explicit Start; ensure offsets never take control from pull/combat or restart stopped movement. Recorded path endpoints/zone crossing retain existing behavior. Test stairs and other height changes, party joins/leaves and leader zone changes.
4. Obstructed offsets use existing recovery and may pause following; this is not terrain-aware formation pathfinding. Use Fan Out Off for ordinary follow while tuning. Inspect recovery logs if movement fails.

---

# Current Development Status — November 1, 2026 — Responsive Pull Attempts 1

- Trust repository rerorriM-Mirrorer/trust; branch test/starter-defaults-20261023. Starting local 65de66630497a910117ea3e01668e8fb6f38dce1 / published 525ca25158d2e1650dcaa1211bb23d44dd0d3d24. User authorized pulling first, leaving follow orientation for later. Latest user-confirmed live result: PS5 mute makes leader reassignment easier. New pulling code is simulated/static verified only; no diagnosis of the historical live idle action was established.
- Remove Puller five-second scan cooldown (ordinary scan timer remains about 1s). Auto/All use a bounded PullAttempt: choose first known/eligible configured action at detection range, omit only autogenerated standing requirements for planning, approach intended ability range with .5y safety margin, settle/check original execution conditions, perform and observe party/alliance claim, then release to combat positioning. Explicit custom conditions, MP/recast/job conditions, target/exclusion lists and detection distance remain. Default range filtering in Auto/All now uses configured detection range so a spell-only pull list can select an out-of-cast-range target. Aggroed retains previous action construction, with cooldown removed.
- Approach/Target choices in Auto/All now close to melee claim (2y) rather than waiting for an engagement acknowledgment before moving. Engagement uses the existing EngageAction packet path in parallel within 29y; already engaged correct target sends nothing. Failure to acknowledge engagement cannot block approach or spell execution. No new packet type/field injection. No automatic lock-on unless existing option explicitly enabled. Drawing weapons does not substitute for approach completion.
- One active pull owns movement: stops the separate follower walk queue, blocks follower rearming and CombatMode positioning/facing during the attempt. Pull action priority high=3 moves ahead of queued routine work, retiring one lower-priority queued item if the five-slot queue is full; never evicts higher-priority healing or interrupts an already running cast. A currently running combatmode_action is canceled only after the pull is successfully admitted. Queued higher-priority healing yields approach/settling; ongoing pull cast/ability finishes before yielding. Main-job healer already uses priority 999, so this applies to its eligible heals rather than a newly invented emergency classifier.
- Claim handoff is checked on .1s attempt ticks. A running pull action completes before handoff even if another member claims mid-cast. Spell pulling omits only the existing trailing fixed 2s sequence wait; ordinary spell use retains it, and existing main queue 2–3s post-action recovery spacing is observed before the next pull action. Timers support readiness settling, two-second engagement retry / failure backoff, two-second successful-action claim confirmation, eight-second prerequisite wait and a 45s attempt cap; no blanket five-second rescan delay. Repeated attempts are not a guarantee of game acceptance.
- Existing Recovery.step operates on the pull's intended range/goal and can detour/skip/cancel it. Gameplay/chat/menu/cast/status/buff guards hold steering, including when recovery is otherwise Off. Target ID replacement/loss, foreign claim, mode/target changes, local Stop and recovery exclusions release the attempt. Mode changes recognized within attempt tick. Existing movement takeover Stop remains authoritative and cancels child actions without advancing them. On failed attempt, a local per-target 2s retry backoff applies; never edits shared exclusions.
- Transition feedback uses the current Recovery verbose/diagnostics preferences: [Trust] Pulling messages for approaching, readiness/recovery/queue waits, executing and claim handoff; per-character data/movement/pulling-NAME.log. No per-frame chat logging. Whole-addon message-format migration remains pending. Follow orientation/formation is not implemented; follow-distance tenths and prior neutral/mute changes carried forward unchanged.
- Verification: 30 simulated Lua suites including new production pull lifecycle, planning/queue admission and normal-vs-pull spell sequence tests; changed Lua source parses with temporary Windower normalization, existing AHK companion checks and whitespace review. Native Windows/Windower/FFXI tests PENDING. Existing shared-save backend checks retained as prior evidence; no persistence algorithm changes.
- Cumulative overlay includes all prior Trust changes and identical matched AHK companions. If already on Follow-Tenths, only Trust code changed in this batch. Unload Trust on all clients before replacing trust/; stop wrapper if replacing included xivcrossbar files. Existing installation/assets/settings required; no personal data or factory job defaults replaced. Restore previous code to roll back; no profile/settings migration.

Live tests — PENDING:
1. Auto/All, Auto actions Dia then Approach: target beyond 30y within detection radius. See approach to Dia range, engagement request while closing, brief standing readiness, Dia, then prompt combat-distance movement after claim. Repeat already engaged at 23.7y. Approach must not mask an available Dia merely because Dia began out of range.
2. Unlearned/unavailable/recast/low-MP Dia must fall back to the next eligible action. Preserve custom user conditions. Spell-only list must approach from beyond cast range. Explicit Approach/Target should close and claim without acknowledgment stalls.
3. Another party claims -> abort; own party/alliance claims -> release to combat; claim during cast -> finish cast then release. Target moves out of range -> keep approaching/reassess; failed spell -> visible specific retry. Existing CombatMode Off still means no automatic combat positioning after handoff.
4. Routine buffs queued and five-slot queue full: pull receives priority; higher-priority healing stays available. During current spell, wait for its completion; during approach, eligible higher-priority healing interrupts. Stop/mute/neutral takeover cancels immediately; explicit Start may retry after local backoff. No child sequence advances during cancellation.
5. Recovery obstruction: detours target intended ability range, then skip after budget. Confirm blacklist remains honored in All and shared preferences survive. Test AutoPull Off/job switch/zone change/menu/chat/cutscene/death and ensure no stale target or movement survives.
6. Inspect visible phase/wait reasons and pulling-NAME.log if any unexplained pause remains. These logs should establish the current step rather than infer a cause from elapsed time alone.

---

# Current Development Status — November 1, 2026 — Follow Distance Tenths

- Starting local a7cf447723ca5d6b367d90fe506c0960b2e5a99a; published parent fb480e0253f0bc04070a2a369113599574771ce2 on test/starter-defaults-20261023. Both Following editor constructors now expose 0.1–18 yalms in 0.1-yalm steps and display one decimal. Existing distance/default values and character-wide save scope unchanged. Follower already consumes numeric distance without integer rounding; Path mode retains its separate fixed 1-yalm threshold.
- Very close distances need live tuning: position-update latency and movement stopping precision mean .1-yalm selections do not promise .1-yalm physical accuracy. Different distances change stopping radius, not direction; they do not implement lateral formation or guarantee separation. Combat MirrorDistance remains separate and unmodified. Proposed formation uses stable leader-relative slots before considering peer separation; not implemented.
- Pulling cooldown/priority/action choreography unchanged. Agreed direction remains removal of blanket cooldown, intended-action-range approach, early engagement alongside pull action, bounded active-pull movement priority through party claim with emergency/manual interruption, specific retry/timeouts and wait-reason diagnostics. Final implementation still pending discussion; no evidence identifies the live idle queue blocker yet.
- Verification: parse changed menu, inspect both editor paths and numeric follower usage; existing menu/routing and movement suites. Native save/reload of 0.8/1.1/1.4 and physical close following PENDING. No new AHK change; cumulative delivery retains prior neutral takeover/mute companions.

---

# Current Development Status — November 1, 2026 — Neutral Takeover and PS5 Leader Button

- Trust repository rerorriM-Mirrorer/trust, branch test/starter-defaults-20261023; starting local a11d857f, previous published 7ff7bed6b7b3845505c850f89ec308559c9e9fd2. Trust upstream version remains 17.7.3; companion movement version 0.2.1-neutral-takeover1. First-focus movement previously live-confirmed; new same-client takeover and mute behavior await native acceptance.
- After a movement episode, observed stick magnitude below .16 for 100ms rearms; a new magnitude >=.24 sends one local-only SC079 pulse. Holding stick does not repeat. First movement after changing FFXI client keeps SC07B follow/assist/start handoff. Desktop visits/disconnection do not reset client identity; absent observations do not themselves rearm. Explicit mute handoff also sets the first-focus latch. Send consumes an ignored episode without deferred retry; Ready retains its existing readiness/context gating. Repeat takeover requires receiver capability in a fresh lease; old receivers retain first-focus behavior.
- Local-only receiver honors enabled and stop_on_movement, focus/chat/game/Trust menu/cutscene guards, and can stop with IPC sending disabled. Calls existing whole-addon Stop, explicitly cancels native follow/run even if already stopped, clears local follow target, and sends no party commands. Explicit Trust Start resumes eligible automation. This is whole-addon Stop, including automated casting, not a new movement-only layer. No new pulling cooldown/priority/engage behavior or whole-addon message-color migration is included.
- PS5 Extended mute (Joy15), fresh edge after wrapper readiness, requests the existing SC07B leader handoff in gameplay/crossbar contexts before either bank path. It uses current movement settings (default local Stop + others follow/assist/start); it does not change FFXI party leader designation. Held mute does not repeat and menu/chat/cutscene presses are not deferred. XInput has no mute source.
- Companion provenance: six coherent AHK v2 files extracted from delivered XIVCrossbar-AHKv2-PetActions1-Cumulative.zip, Library libfile_74e07801e97081919807b0e93b266458. Only movement_signal.ahk, ffxi_directinput.ahk movement status version, and personal_controls.ahk mute route changed. Snapshot tracked under companions/xivcrossbar in Trust so this integration delivery is reproducible; no claim of publication to the separate XIVCrossbar development branch. Installable copies go to xivcrossbar/, not trust/companions. Other three scripts unchanged byte-for-byte.
- Tests: production Trust receiver/wiring/Stop, menu routing, suggestions, and Recovery tests; sender decision branches executed using narrow AHK-to-JS translation, six-file lexical and helper-closure checks. Native AHK parsing, actual PS5 button numbering/event delivery, native cancellation, and repeated Trust Start/takeover cycle PENDING. Source-to-JS checks do not emulate Windows or replace native testing.
- Install cumulative Trust overlay plus all six bundled xivcrossbar AHK companions over existing personal installations. Stop the AHK wrapper and unload Trust on every client before copying; restart wrapper and reload Trust. Existing assets/settings/bindings remain required. No personal data supplied. Menu changes from a11d857f are included; message formatting and pulling redesign remain pending. Rollback restores backed-up code in both folders.
- Live sequence: first client-switch movement -> others follow/assist/start; hold -> no repeated requests; neutral >=100ms -> move -> local Stop with no party handoff; explicitly Start then repeat on same client; mute -> one leader request; hold mute -> no repeats. Repeat in menu/chat, desktop, other client, IPC Receive/Off, local Stop disabled and Ready mode; verify no deferred Send takeover and explicit Start restores configured movement. Do not infer improvement to idle pulling pauses from this separate change.

---

# Current Development Status — November 1, 2026 — Movement Menu Access

- Move Movement and Recovery to the bottom of the main menu in both layouts; remove their Config routes. Rename Command Suggestions to Autosuggest and keep Sounds last in Config, including reload. Saved settings and ownership remain unchanged.
- Three simulated Lua suites pass: menu_simplify_test, suggestions_test, stuck_recovery_wiring_test. Whitespace check passes. Native menus pending; no new ZIP delivered in this discussion turn.
- User confirms AutoDisengage Off on all clients; earlier suggested AutoDisengage loop does not diagnose the observed pauses. Engaged idle at 23.7y and spell pull remaining sheathed are reported, not reproduced. Pull cooldown is independent of Approach completion and resets even after a scan selects nothing. Queue ownership/live wait reason still unknown. No pulling behavior or message-format migration changed in this commit.

---

# Current Development Status — November 1, 2026 — Exclusions Refresh and Visible Recovery

- Requests: investigate pull ignore not appearing in Exclusions, make recovery visibly verbose by default for testing, and report whether all Trust messages follow BattleStations conventions. Parent published `729f282425fa5a4b8b231e352dc427c0f464ef42`; branch `test/starter-defaults-20261023`.
- Reproduced command/menu mismatch: long-lived shared Pulling menus captured an owner snapshot at construction; ignore could save successfully while the later-opened Exclusions picker still read the older empty snapshot. New shared-owner reloadSettings refreshes source/root when opening Targets, Target IDs, Exclusions, Exclusions Add, or Config. Active drafts retain their old source until deliberately reopened; stale-save rejection remains. Root order is unchanged. This demonstrates a possible explanation for the reported blank menu, not proof the user's earlier command saved successfully (old writer failures/Legacy routing remain possible).
- pull ignore reconstructs a proper Windower L{} list so Legacy edits maintain internal length. Feedback explicitly identifies shared vs legacy job scope and distinguishes duplicates from additions. `//trust pull ignore list` (or bare ignore) reads the current saved authority and lists entries/count/scope. It does not enable pulling. Legacy edits still target the active job owner, while main Exclusions displays shared data; scope feedback makes that distinction visible.
- Recovery gains Show recovery messages (verbose), default true and enabled once on existing characters by defaults version 2. Upgrading from version 1 changes only verbosity, preserving later movement opt-outs; subsequent verbosity Off persists. Announces bounded detour direction/distance and retry of original destination, plus existing terminal skip/pause feedback. Disk diagnostics remain independently controlled. No per-frame chat spam; important terminal messages still show with verbose Off.
- New recovery chat uses a reusable BattleStations-style helper: [Trust] and ASCII -> fragments color 200, Recovery heading 167, text neutral 0; chat-only. Full addon-wide message conversion has NOT been completed: older handlers, help/status and author messages remain mixed. This request asked for current status, not a full rewrite.
- Verification: 27 Lua 5.4 suites plus actual-host-SQLite backend test pass. New end-to-end fixture runs production ignore + shared store + long-lived menu with physical Windower n metadata, including another-client edits, fresh Exclusions/Add/Config, scoped list feedback, Legacy length and stale-draft protection. Verbosity tests cover visible detour/retry, opt-out, color fragments and version-1 upgrade preserving settings. Changed Lua parses with temporary dialect normalization; whitespace checks pass. Native Windower visual/log acceptance PENDING.
- Install `Trust-Exclusions-Refresh-VerboseRecovery-Cumulative-20261101.zip`: unload Trust on all clients, merge included trust folder into existing personal installation, reload. Includes all prior shared-save fixes, menu/defaults/Approach/handoff/recovery updates; no personal files or AHK replacement. The migration enables only the newly requested verbose flag for characters already on movement defaults v1. Rollback: restore previous code/config backups as appropriate.

Live checks — PENDING:
1. Run `//trust pull ignore <t>` or a literal name, then `//trust pull ignore list`. Confirm scope and saved entry. Open main Pulling > Exclusions without needing Reload; shared entries must appear. Repeat while menus were built before the command and after another same-installation client edits the list.
2. In Legacy source verify explicit legacy job feedback, proper job-list length and persistence; do not confuse the shared main Exclusions view with that separate list. Invalid/stale writes must still fail visibly.
3. Trigger recovery on a simple obstruction. See one [Trust] Recovery message per detour and retry, then skip/pause on failure. Turn Show recovery messages Off and confirm only terminal messages remain. Diagnostic file logging stays independent.
4. Update a character with movement preferences already changed after v1 defaults. Only verbosity should enable; other choices must remain. Turn verbosity Off and reload to verify no repeated forced enabling.

---

# Current Development Status — November 1, 2026 — Responsive Approach and Movement Defaults

- User authorized improving the observed engaged-before-moving pull hesitation and making new movement behaviors defaults: no automatic engage lock-on, Stop self/Start others on movement, Recovery Detour for pulling/following/paths, diagnostics enabled. Also asked whether pull/ignore name lists are case-sensitive. Parent published `fbfe9c1d5d4506ff1cba745cd60e04a047cc17bf`; branch `test/starter-defaults-20261023`.
- Approach removes its unconditional two-second WaitAction. Outside 25y it immediately closes to 25y, then requests engagement and follows until the claim condition, as before. Inside 25y it requests engagement immediately. Spell-pulling choreography was not added: Approach remains a melee-claim method; selecting it ahead of Dia does not guarantee Dia will be cast. Existing five-second pull-gambit cooldown and ability/spell post-action waits remain.
- EngageAction now completes without sending another request if the character already has the intended target and is engaged (or cursor-only selection already matches). Otherwise register observation before injection; an incoming cursor selection cannot suppress the outgoing engage/switch request. Observe actual selected target plus engaged status, with a 0.1s check and a five-second acknowledgement timeout. Invalid/blocked targets and cancelled actions remain rejected. Explicit automatic lock-on is respected only when true; omitted/false means no Trust request. Existing packet IDs/categories reused without adding new injection types.
- Defaults: movement enabled, Send policy, quiet feedback, stop_on_movement=true, start_others=true, auto_lockon=false; Recovery Detour, pulling/following/paths true, diagnostics true; existing numeric recovery starting values retained (2s interval, .5y displacement, 2y offsets, 2 attempts, 30s mob cooldown). A versioned one-time config migration applies requested flags to each existing character on load and saves them. Later opt-outs persist; custom numeric tuning is preserved. Preferences remain character-wide; this is not live sharing across characters. Command Suggestions preference is unchanged.
- Target/exclusion matching was case-sensitive in TargetNamesCondition and Auto candidate selection. Both now use literal whole-name case-insensitive matching; target priority sorting also ignores capitalization. Ignore command duplicate checks already ignored case. Original spelling/order and IDs remain stored unchanged; no wildcard or substring matching added. Because TargetNamesCondition is shared, ordinary gambits using this condition also gain case-insensitive name matching.
- Verification: 26 Lua 5.4 regression suites plus real-host-SQLite writer test. New tests exercise actual fresh/existing addon defaults migration, later opt-out/tuning retention, production Approach action ordering, already-engaged idempotence, cursor-only behavior, synchronous selection-event ordering, outgoing engage/switch category, status confirmation, bounded timeout/cancellation, explicit lock-on and name matching/order. Changed Lua parses with temporary Windower dialect normalization; whitespace check passes. Native Windower/FFXI responsiveness and defaults uptake PENDING.
- Package `Trust-Responsive-Approach-MovementDefaults-Cumulative-20261101.zip`: unload Trust on all clients, merge into existing personal installation and reload each. Includes Recovery Config/Suggestions, both shared-save fixes, pulling menu changes, recovery and handoff; no personal files or AHK replacements. The one-time migration WILL save the requested movement flags for existing characters. Rollback: restore previous code and config backup if restoring earlier preferences too.

Live checks — PENDING:
1. On each reloaded client inspect Config > Movement and Config > Recovery: requested flags must be set. Change one preference Off, save/reload, confirm it stays Off after the version is applied. Check existing numeric tuning remains.
2. Pull a near/far mob with Approach and an already-engaged target. No fixed two-second stand should precede closing. Verify ordinary engage, target switch, cursor-only target selection and stop/cancel during confirmation. If a pause remains, capture the current action and target/range rather than attributing all waits to the removed delay.
3. All/Auto pulling: add a lowercase exclusion, confirm the matching proper-case mob is excluded. Lowercase target whitelist names should work in Auto and retain configured priority. Near-matching names must not be excluded accidentally.
4. Movement handoff: first movement after switching clients stops self, requests follow/assist and starts other eligible receivers. Whole-addon Stop pauses casts as intended; same-client stick movement still does not emit another handoff signal. Native game autoattack/manual lock state is not forcibly removed by Stop.
5. Recovery Detour and diagnostics On: reproduce a simple obstruction and check bounded offsets plus the per-character transition log; verify manual Stop immediately cancels movement and normal following/path resume still works.

---

# Current Development Status — November 1, 2026 — Recovery Config and Command Suggestions

- User requests: rename Stuck Recovery to Recovery, move it from Movement to the main Config area, investigate Off/Detour persistence, and expose a switch for the typing suggestion box/hitch. Parent published `f30adb66c285a71fe067dcdb72bac820fa2b09de`; branch `test/starter-defaults-20261023`.
- Recovery is now a separate Config child in Full and Condensed layouts. Its picker initializes from saved movement.recovery.mode rather than constant Off. Movement policy likewise initializes from saved Send/Ready rather than constant Send. No schema, scope, defaults or recovery behavior change. Existing saved Detour/Pause selections are used; no migration/reset needed.
- Config > Command Suggestions exposes existing autocomplete.visible (current default retained). Off short-circuits keyboard matching before chat/trie processing, avoids list reconstruction, and immediately hides an already visible popup on settings change. Reenable resumes on the next keyboard event. Old completer subscriptions are disposed on command rebuild and native unload. Tests exercise the production callback and root wiring, including no repeated UI work while disabled; live hitch reduction is not claimed yet.
- User material: uploaded `data-trust(1).zip` (Library libfile_f2fed02da56c8191ab5cad12270b2cb3), inspected relevant Lua/XML entries in place; raw personal settings/resources DB were not copied into source or package. Cioara's character XML explicitly saves Recovery Detour and diagnostics true, while global default remains Off. Thus the shown Off was a picker-initialization bug, not evidence the save failed. Shared distance is saved as 50 with empty target/ID/exclusion lists. Cioara's handoff Stop-self/Start-others are both true and engage lock-on false.
- Saved SMN profile: AutoPullMode All, PullActionMode Auto, AutoEngageMode Always, CombatMode Auto, combat distance 2.5, pull list Dia then Approach; normal DebuffSettings.Gambits empty. BLM profile: saved AutoPullMode Off; configured pull order Burn, Stone, Dia, Approach. These saved files do not establish active main/subjob, learned spells/levels or session changes.
- Source-grounded explanation: first eligible pull gambit wins. Dia requires normal spell readiness/range/standing checks; Approach can become eligible instead and its engage/follow-until-claim sequence occupies the main queue. All default pull gambits require Unclaimed, so claim by attack/pet can rule out a later Dia pull attempt. Normal combat debuff list does not contain Dia in the supplied SMN profile. Separately, movement handoff explicitly stops Cioara's whole Trust on the first moved focus-switch event, so engaged-without-casting can be intended until restarted. No job rules, learned-action checks, five-second pull cooldown or action timings were changed by this batch.
- Verification: 24 Lua 5.4 regression suites plus actual-host-SQLite backend bridge pass. Updated production menu wiring checks saved Recovery Detour/Pause/Off and Movement Ready initialization, direct Config Recovery/Suggestions entries, disabled matching/UI, live popup hiding and listener disposal. Changed Lua parses with temporary Windower dialect normalization and whitespace checks pass. Native Windows/Windower menu/suggestion-hitch acceptance remains PENDING.
- Install `Trust-Recovery-Config-Suggestions-Cumulative-20261101.zip` with Trust unloaded on all clients; merge the trust folder into the existing personal installation, reload. Includes all previous shared save fixes, pulling-menu ordering, handoff and recovery. No personal data, factory Job overrides or AHK replacement. Rollback: restore previous code backup; saved settings remain compatible.

Live checks — PENDING:
1. Open Config > Recovery: previously saved Detour must display Detour. Choose Pause, back out/reopen, reload and verify Pause; repeat with Detour. Overall default stays Off for characters without overrides.
2. Movement must no longer contain a Recovery submenu; Config has Recovery directly in Full and Condensed. Saved Ready policy should display Ready.
3. In Config > Command Suggestions turn visibility Off. Type usual //trust commands; popup/info hint must remain hidden. Reenable and type again; suggestions return. Test job switch/reload without duplicate responders and compare typing hitch.
4. Cioara: distinguish addon stopped by handoff from active Approach waiting/claiming. Record active job, AutoPullMode, PullActionMode, Trust started/stopped status and approximate target range when Dia is skipped. No automatic user-data edits were made.

---

# Current Development Status — November 1, 2026 — Pulling Menu Config First

- User request: make Config the first item in main-menu Pulling; hide Config from job-specific Pulling for now. Parent published `7a766349a467cbaafeb2cd1d767ca9f3fbe84dcb`; branch `test/starter-defaults-20261023`.
- Main shared Pulling explicitly orders Config, Targets, Target IDs, Exclusions, Source, Import Job, Clear Targets, Reload. Rebuild/Reload preserves order. Job Pulling omits Config from button list and child routes in shared and legacy modes; Actions/Modes remain, and legacy targets/IDs/blacklist remain. Dormant config constructor/data retained for restoration. RandomizeTarget is still job-owned and accessible by existing pull randomize command. No save scope/default/mode/action-timing changes.
- Scope clarification: Movement handoff/recovery/lock-on options live in the existing character config XML, persist across job changes, and are NOT shared automatically. Detour on Cioara does not enable it on others. Shared Pulling lists/distance/delay and Sounds remain installation-wide via shared-preferences.lua; job pull actions remain job/profile-specific. Main-menu placement does not change ownership.
- Cioara pause investigation: current code has a five-second Puller gambit cooldown, ~one-second gambit checks, ~two-second forced waits after local JA/WS/ranged actions, ~three seconds after spell completion/interruption, a two-second explicit wait inside Approach, and standing >=.3s / <=21y conditions for spells. These use code timing clocks and are not party-wide turns. PullActionMode Approach uses the built-in Approach chain; Auto uses configured pull gambits; Target engages. The first eligible pull gambit is chosen, not every listed action. Pull defaults require Unclaimed; an autoattack claim can therefore make a later Dia pull rule ineligible. These are possible explanations, not a diagnosis of Cioara's current data, which has not been supplied in this request.
- AutoEngage Always applies to an idle player's eligible battle target without requiring the assist player to be engaged; Mirror also requires the assist player engaged and has a rule to disengage when they idle. Claim/range/target/aggro-related conditions still apply. Pulling Approach/Target can request engagement independently. CombatMode governs positioning separately.
- Verification: four targeted menu/navigation regression suites pass, including actual Config-first order after rebuild and absence of job Config in shared/legacy constructors and reload. Changed Lua sources parse; whitespace checks passed. Native menu confirmation PENDING.
- Install `Trust-Pulling-Menu-ConfigFirst-Cumulative-20261101.zip` over the existing personal installation with Trust unloaded on all clients, then reload. Includes both shared-save fixes, stuck recovery, handoff and preceding shared settings changes; no user data or AHK replacements. Rollback: restore previous code backup.

Live checks — PENDING:
1. Open main-menu Pulling: Config first, opens detection distance/delay; Reload and reopen preserve order.
2. Open main-job Pulling: Actions/Modes accessible, Config absent; no change to saved randomization or job actions. Check Full and Condensed layouts and Source selection if using legacy job lists.
3. Set Movement > Stuck Recovery > Detour on Cioara; reopen/reload on Cioara and confirm it persists, while another character's selection remains independent.
4. To diagnose Cioara's pauses, inspect her active job profile PullSettings, AutoPullMode, PullActionMode, AutoEngageMode and CombatMode, plus the corresponding action/recovery log. No delay reductions are included without establishing which action/condition is waiting.

---

# Current Development Status — November 1, 2026 — Shared Save Compatibility Fix 2

- User report after Fix 1: `settings/shared_preferences.lua:20 Invalid list index` while saving pull detection distance. Confirmed against Windower's upstream `addons/libs/lists.lua` (`dev`, blob `e393b75782cd53a29178999ad6cabcea2744eac0`): L(t) adds a physical `n` length field to the input table. The shared schema's numeric-key-only validation rejected that normal metadata. Previous plain-table test doubles did not reproduce it. No shared-file deletion/reset is required; this failure occurs before backup/staging/replacement.
- Parent published `60741262b18f431ef7147e5e89250cab9b0b6172`; branch `test/starter-defaults-20261023`. Runtime fix is confined to shared_preferences.lua. Normalize Targets, TargetIds and Blacklist into plain dense arrays, ignoring valid internal n bookkeeping; preserve target names, Id/Name records and unrelated saved preferences. Keep validation of malformed entries, unknown string keys, malformed metadata and sparse lists. Menu editors still receive normal Windower lists; shared storage does not retain internal length metadata.
- Tests now model Windower L{}'s physical n on empty and nonempty lists, including owner save, distance 50, ID/name preservation, another store reading changes and rejection of malformed/sparse input. The actual SQLite-backend end-to-end test also uses metadata-bearing lists. All 23 regression suites + real-host-SQLite backend test pass; changed Lua sources parse, whitespace checks pass. Lua 5.4 host tests are not native Windows/Windower acceptance.
- Package `Trust-Shared-Save-Fix2-Cumulative-20261101.zip` includes Fix 1, stuck recovery, handoff and prior shared-setting changes. Unload Trust on all clients, merge the trust folder into the existing personal installation, reload all clients, reopen the Pulling editor and retry Distance 50 (or `//trust pull distance 50`). Preserve existing settings; do not remove shared-preferences.lua or its backups. No AHK changes. Rollback: previous code backup.

Live checks — PENDING:
1. Save pulling distance 50 from Cioara's menu, reopen, reload, and check another same-installation client adopts it.
2. Add/remove a target name and an ID entry, edit exclusions, and save an empty target list. Confirm no invalid-list-index error and entries/order survive.
3. Confirm sounds still persist and stale-editor protection remains. Capture the exact error if another operation fails.

---

# Current Development Status — November 1, 2026 — Shared Save Compatibility Fix 1

- User report: changing Cioara's shared pull detection distance to 50 fails with `Shared saving requires Windows LuaJIT file support`. The previous shared writer incorrectly required FFI from this Windower 4 session. This is a writer compatibility failure, not distance validation. Source parent published `493260b702bdbc458305e2ac71a4c3e2de7337f4`; branch `test/starter-defaults-20261023`.
- Replace FFI-dependent mutex with nonblocking SQLite `BEGIN IMMEDIATE` using Trust's existing `sqlite3` module. Each shared file gets a small `.lock.sqlite3`/`.job-gambits.lock.sqlite3` sidecar. No extra module installation or AHK change. Locks release on close/connection loss. Upgrade/reload Trust on ALL clients before editing; mixed older FFI-lock writers do not share this new mutex.
- FFI/Win32 atomic rename remains optional when available. Standard Lua fallback preserves the previous complete file as `.shared-previous`, moves the verified candidate into place, verifies new bytes, then removes the previous copy. Reads during a rename gap fall back to the previous complete file; after interruption, the next locked writer restores it. Failed staged rename restores original bytes; failed restore leaves fallback bytes readable and returns an error. Unlike Win32 MoveFileEx, this fallback is not a single atomic overwrite or a power-loss durability guarantee. Existing independent `.bak`/`.job-gambits.bak`, stale-draft guards and source validation remain.
- The shared backend serves Pulling (including distance), Sounds and shared Job gambits, so this one runtime fix covers all three. It does not alter scopes, existing targets, factory rules or defaults.
- Verification: 23 existing regression suites plus a dedicated production-backend test against real host SQLite connections through a LuaSQLite3 API bridge, with FFI absent and Windows destination-exists rename behavior simulated. Tests cover writer exclusion, idempotent release, connection loss, save/replace, read-during-rename, interruption recovery, failed stage/restore, stale editor rejection and real shared Distance=50 save/readback by another store. Optional Win32 replacement wiring remains mocked. Syntax/whitespace checks passed. Repeat the host backend check with `python3 tests/menu_options/run_shared_file_backend_test.py` (Python standard library + host liblua5.4). Windows/Windower native acceptance PENDING.
- Package `Trust-Shared-Save-Fix1-Cumulative-20261101.zip` overlays the existing personal installation. Includes all changes since integrated Movement Test 1: shared Job/Pulling/sounds, movement handoff and stuck recovery. Unload Trust on every client, merge included trust folder, reload on every client. No personal settings, lock databases or factory Job edits are shipped. Rollback: restore prior code backup; retained `.shared-previous` must not be discarded if a save was interrupted.

Live checks (PENDING):
1. Reopen Config/Pulling after reload and set Distance to 50, or run `//trust pull distance 50`. Confirm save succeeds, value survives reopening/reload and another same-installation client adopts it.
2. Toggle sounds and edit one shared Job gambit, checking persistence and previous-file backups. Preserve personal/shared rule backups before changing the Job list.
3. Open the same shared editor on two clients; save one, then attempt the stale save on the other. Stale save should be refused. Reopen to adopt the saved value.
4. Confirm no FFI/LuaJIT requirement and existing Movement/menus remain intact. If another save error occurs, retain exact message and `.shared-previous`/backup files.

---

# Current Development Status — November 1, 2026 — Stuck Recovery Test 1

- Branch `test/starter-defaults-20261023`; parent published `65469b7534c0cf101c5ee20b1373a25d2e7b16a2` (Movement Handoff). Commit recorded in Git history. Trust-only cumulative overlay; no AHK changes or user data.
- Config > Movement > Stuck Recovery: Off / Detour / Pause; independent Pulling / Following / Paths switches; interval 2s, minimum displacement .5y, detour distance 2y, maximum attempts 2, pull cooldown 30s, diagnostics Off. Overall recovery defaults Off. Pause uses the failure response without detours: skip a blocked pull mob temporarily, or latch a following/path pause.
- Shared displacement detector runs only from actual tagged movement actions. Goals are zone/mob ID or follower/path-waypoint keys. Request gaps >.75s and casting/chat/game-menu/Trust-menu/event/status/debuff guards suspend observation; detours stop during a guard. Goal approach is reevaluated using the target's latest position. Arrival uses 3D range; horizontal displacement supplies the obstruction test. No collision map or terrain route finding is inferred. Tiny lateral oscillations/very slow movement can trigger; large circles are not detected by this first displacement test.
- Detour offsets alternate left/right with a small forward component; each is bounded by configured distance and a two-second timeout. The original steering is suppressed while detouring; the original destination is retried afterward. Meaningful approach progress can replenish the attempt budget. Tagged movement/root sequence timeouts are extended to allow the configured finite experiment. Untagged movement and recovery Off retain existing limits.
- Failed pulling publishes a client-local zone/mob-ID cooldown before cancelling its parent action. Existing immediate disengage action is used if currently engaged to that same mob. Pull eligibility, gambit scheduling/queued validation and EngageAction recheck the exclusion so they cannot immediately restart that pursuit. The puller chooses another eligible target on its normal tick. This can also temporarily exclude an aggressive mob; it does not remove that mob's aggro. No shared species exclusions or persistent profile changes are made. Cooldowns expire and clear on job reload/unload.
- Failed following/path sets a pause latch and disables its walk queue without clearing the follow/path destination. Resume with `//trust follow start` or existing `//trust path start`. Stop/Start clears the latch on an actual restart. Turning recovery Off does not itself issue a resume command; follow start works afterward. An explicit new follow command clears the latch. A puller's active tagged sequence takes precedence over concurrent follower steering while recovery participates.
- Movement handoff Stop and ordinary Stop cancel running movement and reset observation. Native unload/job-rebind disposes casting subscriptions. Physical movement on the same focused client is NOT separately detectable by this patch: the existing AHK signal remains first movement after switching clients. No new AUTO/MANUAL input transport is claimed.
- Optional transition log: `data/movement/recovery-<Character>.log`; contains timestamp, scope, goal identifier, detour number/positions and terminal outcome. No per-frame disk log. Stuck Recovery Status shows mode/current observation result. Terminal skip/pause emits one local message even with diagnostics Off.
- Verification: 23 simulated regression suites including pure detector, actual adapter exclusion/disengage ordering/expiry/zone scoping/casting lifecycle, production pull/gambit/engage gates, actual run/follow/location steering hooks and nested config constructor. Changed Lua parse under Lua 5.4 with temporary inherited Windower syntax normalization; whitespace review. Native LuaJIT/Windower/FFXI acceptance remains PENDING.
- Install `Trust-Stuck-Recovery-Test1-20261101.zip`: unload Trust on every client, back up previous code/settings, merge included `trust` folder into the existing personal addon, reload. Cumulative since integrated Movement Test 1, includes shared Job/Pulling/sounds and movement handoff. No AHK replacement, user files, resource DB or factory job-gambit overwrite. Rollback: restore previous code backup; extra saved recovery keys are ignored by the previous version.

Live checks — all PENDING:
1. With recovery Off, confirm normal pulling, player following, path replay, controller menus and Movement handoff remain as before.
2. On one character, set Detour and diagnostics On. In a controlled flat spot, approach a wall/corner. Expect about two seconds with <.5y displacement, a bounded offset, return toward original destination, opposite-side retry, then temporary mob skip or a latched follow/path pause.
3. Repeat while the destination moves. Ordinary pursuit that produces displacement should not trigger. A trapped character should still trigger even if the mob keeps moving. Verify fresh approach after 30s cooldown and no immediate re-engage of the skipped ID in All/Auto pulling.
4. Follow another player and replay a path; verify each scope toggle; after failure verify destination retained and follow start/path start resumes. Do not skip a waypoint implicitly.
5. During a detour, run Stop and perform movement handoff. Verify movement stops immediately and cannot restart until requested. Native engagement is only removed on terminal failed pull of that same mob.
6. Open chat/menus, cast normally, change zones/jobs, and reload/unload during movement. Verify no detour during guards, no accumulated timeout-triggered recovery on resume, no leftover motion/subscriptions. Test stairs/slopes and tune minimum movement/interval if necessary.
7. Confirm diagnostic log has short transition records, status is readable, and no noisy frame-by-frame output. Send the per-character recovery log with observed scenario if adjustments are needed.

---

# Current Development Status — November 1, 2026 — Movement Handoff Test 1

- Working branch: `test/starter-defaults-20261023`, based on published `cf97adbaf4c0adbd86a0a4e024799a4fb4bbcd8b`. Commit recorded in Git history. No AHK changes; use the existing personal DirectLink/AHK v2 wrapper.
- Stop now cancels main and follower walking queues, cancels native run/follow, and stops independent reaction queues. Follower start/distance/zone callbacks and reactions cannot rearm while the main queue is disabled. Sequence cancellation cancels the currently executing child before it can advance to the next action. Start resumes configured following/path following; destinations and modes are retained unless follow-me/handoff explicitly clears them.
- Config > Movement adds **Stop my Trust on movement** (Off), **Start others after follow/assist** (Off), and **Automatic lock-on when engaging** (On). Existing enabled, Send/Ready and quiet settings remain. Options save in existing addon config. Lock-on preference affects future EngageAction lock-on requests, including pulling Approach; it does not remove an already active or manually selected lock.
- Enable both new handoff switches to stop the moved client's Trust, clear its follow target, and send one `trust handoff <name>` operation to other IPC receivers. Each receiver sets following, sets assist, then starts only after both succeed. Normal follow/assist command effects remain, including disabling pulling when assisting another character. IPC still follows existing relay membership/mode rules; no cross-PC transport added. Sender acceptance means a request was sent, not acknowledgements from every client.
- Existing signal remains once per switch to a different FFXI client, with the existing chat/menu/session guards. This does not detect every later stick movement on the same client. Stop is whole-addon Stop, including automated heals/buffs; game autoattack/engagement and existing lock-on are not forcibly removed. No focus-away automatic resume, movement-only state, or detour recovery added.
- Verification: focused production-method mocks exercise Stop relay, follower gates, sequence active-child cancellation, ordered receiver setup/failure, both lock-on preferences and optional root handoff dispatch. All 21 regression suites passed under Lua 5.4 with temporary Windower syntax normalization; changed Lua sources parse and whitespace checks pass. Disabled queue completion is explicitly gated against advancing to another action. Native Windows/Windower/FFXI live tests pending.
- Install `Trust-Movement-Handoff-Test1-20261101.zip` as an overlay into the existing personal Trust install (folder `trust`); unload Trust on all clients first, back up code/settings, merge, reload. Cumulative patch includes prior shared Job gambits/Pulling/sounds since integrated Movement Test 1. No user data or resource databases included. Rollback: restore previous code backup; new config keys can remain unused.

Live checks (all PENDING):
1. With new switches Off, verify original follow/assist on first movement, Send/Ready guards and controller menus.
2. While following a player, pulling with Approach, and replaying a path, run `//trust stop`. Movement should cease and stay stopped across target movement/status changes. Run `//trust start`; retained eligible following/path should resume. Repeat Stop while already stopped.
3. Enable both handoff switches, switch clients, and move. Local Trust stops; others follow/assist the moved character and start. Test an unavailable receiver and invalid target; no failed setup should start a stopped receiver. Check local quiet Off for diagnostic feedback.
4. Turn automatic lock-on Off, unlock an existing lock manually, then engage/pull. Targeting/engagement still work without Trust requesting a new lock. Turn On and retest; validate facing and approach behavior in game.
5. Test Stop during nested action sequences, zoning-follow callbacks and a movement reaction. Confirm no action advances after cancellation and ordinary Start works afterward.

---

# Current Development Status — October 31, 2026 — Shared Pulling/sounds Test 1

- Branch test/starter-defaults-20261023, starting 96314920c6c8ccaab3e89e80585b40042e040c62. Trust-only cumulative patch over integrated Movement Test 1; includes Shared Job editor changes, no AHK/runtime transport changes. Main/public branches untouched.
- Installation-wide data/shared-preferences.lua owns targets/IDs/exclusions/distance/delay and sounds. Empty lists, 30-yalm search, zero delay, sounds Off by default; no automatic legacy import. Individual shared-vs-legacy preference saved in addon config. Job actions/randomization and per-client modes remain separate; original legacy lists are never overwritten by shared edits. Updates poll roughly once per second and refresh pull roles on next tick, preserving original job settings across mode/source changes.
- Main Pulling has shared list/config editors, Source, explicit Import, Clear and Reload. Condensed root order is Main/Sub/Pulling/Following/Paths/Alter Egos/Config; Movement and Profiles in Config. Full retains legacy extras. Shared Job editor and prior subjob cleanup remain included.
- Commands: pull target add/remove/clear, pull distance, shared/legacy ignore/delay routing. Existing pull add/remove ability commands preserved. Target add enables only this client's pulling after successful save. Sound command/menu share saved authority; other clients adopt automatically. New supported commands use existing menu draft-commit guards. Busy/stale/failed shared writes do not silently succeed.
- Twenty suites pass under Lua 5.4 mocks/temporary Windower syntax normalization, including real shared-file persistence/failure checks, overlays, exact root order, actual shared menu/puller refresh/root sound wiring and prior regressions; changed-source parse and whitespace pass. Review corrected target-ID validation to preserve Id/Name records, reached the HUD-local sound player from the global poll, and fixed the exclusions Remove guard to use exclusion count. Native Win32/FFI, actual cross-client refresh, game/UI source switching and sound acceptance pending. Menu-order and callback-extraction test fixtures were corrected and rerun. Prior movement/menu live reports remain accepted history, not new shared-preference acceptance.
- See docs/SHARED-PULLING-SOUNDS-TEST1.md. Next: two-client shared/Legacy/sound checks; then inaccessible-target recovery/Pathfinder and flanking. AutoDisengage defaults/threshold, SMN behavior and combat remain unchanged. Known prior PLD/WAR delayed-Provoke question is not diagnosed/fixed by this batch.

---

# Current Development Status — October 26, 2026 — Shared Job gambits Test 1

- Branch test/starter-defaults-20261023; source 9735e9665b076c375b2ec2b89b055a57f5f2bb34. Trust-only patch over integrated Movement Test 1; no AHK change. User confirms the full previous combined bundle fixed the Cioara AHK mismatch; Condensed menu and movement following work in game. Ready/blocked-context edge cases are not thereby accepted.
- Full editor for the named Job list now saves shared factory Default.GambitSettings.Default. Job first, Custom below; titles/descriptions expose shared installation vs character/job/profile scope. Existing Custom-before-Job runtime priority remains. Current owner refreshes; others reload. Original factory source, other settings and Custom rules preserved; previous-file backup, exclusive writer, stage validation/verification, atomic Win32 replacement and stale-content rejection. Job Reload discards a stale draft. Legacy per-character Job caches remain migration-managed.
- AutoUnloadOnDeathMode starts Disable and all 22 factory mode sets use Disable. Existing saved profiles are preserved. Correction to earlier chat expectation: previous shipped factory mode sets were Auto. Food/Pulling/full Modes removed from subjob Settings in both layouts; main Pulling can route to the active subjob-owned role without changing storage ownership.
- FlankMode left available/unchanged per request. AutoDisengage/pathing and Pathfinder interaction deferred; no behavioral changes to them. Factory job files omitted from patch to preserve shared edits. Read docs/SHARED-JOB-GAMBITS-TEST1.md before installation and future full updates.
- Sixteen suites pass under Lua 5.4 with temporary inherited Windower syntax normalization, including actual shared writer/menu adapter, real temporary-file roundtrip and failure cases, Win32 calls mocked, both menu layouts, all factory death defaults and prior regression suites. Changed-source parsing and whitespace checks pass. Native Windows LuaJIT/FFI save, cross-client reload/conflict and game/UI acceptance pending; no native result inferred.

---

# Current Development Status — October 25, 2026 — integrated Movement Test 1

- Trust branch test/starter-defaults-20261023, starting published 2ff0542cfb61a769ec87bd8aa03fd6b720daa40f. Paired personal xivcrossbar branch test/trust-movement-20261025 starts from development/directlink 7959a99d9871b00e18bd3faaf4b3946c85595fc1. Main/public beta unchanged.
- Integrated RC3 movement receiver with main-menu Send/Ready choice, Send default; enabled/quiet defaults On and Status counts. Immediate internal Follow me then Assist me, no Start/Stop/path-stop additions or deferred retry. Same private keyboard transport 0x7B; sender now reads integrated policy/readiness and retains Ready-only legacy fallback. Unload old trustmovement to avoid duplicate receivers.
- Cumulative Trust payload includes defaults, Full/Condensed menus and character-wide Follow/Auto Zone/Alter Ego mode persistence queued in prior entries. No new shared Pulling architecture, BRD short-song editor, or historical skillchainer repair claimed.
- Fourteen Trust suites and changed Lua parsing pass under Lua 5.4 mocks/temporary Windower syntax normalization; nine JS suites execute actual AHK functions with native/file observations mocked. AHK lexical/includes and whitespace checks pass. Native AHK/Windower/FFXI acceptance pending. Prior user-confirmed controller behavior retained as history, not acceptance of this new batch.
- See docs/MOVEMENT-SEND-READY-TEST1.md for install, counters, exact actions, rearming, limitations and rollback. Next: two-client Send/Ready native comparison before developing further AUTO/MANUAL policies.

---

# Full / Condensed menus — October 25, 2026

- Config > Menu > Menu layout selects Condensed (factory default) or Full. Save and close/reopen the menu to apply. Rebuild is deferred until the old menu is closed, avoiding destruction during editor-save validation.
- Condensed goes directly to job Settings with Modes last and no Status entry. Full restores job Status/Settings/Help/Donate/Discord landing pages, main Commands, Config GearSwap/Shortcuts/Language, Modes first and job-local access to Following/Alter Egos/Paths. Character-wide mode persistence is unchanged by layout; Full restores navigation rather than old storage ownership. Action-first gambit descriptions remain in both layouts.
- Corrects the previous unsolicited relocation of Status into job Settings: Status remains only on the Full landing page. Earlier implementation records below are preserved as history.
- Six menu/command suites pass under Lua 5.4 mocks, including Full/Condensed construction, reopening in the other layout, owner routing, status placement, toggle/save validation, character-mode persistence and controller regression checks. Changed Lua parse/whitespace checks pass; native layout switch acceptance pending. Queued for the next cumulative package.

---

# Character-wide follow and Alter Ego modes — October 25, 2026

- Following, Alter Egos and Paths moved from job Settings to the main menu, rebuilt with live roles after job changes. Food and custom Gambits remain job-owned. The job Settings list ends with Status then Modes; Status was retained from the bypassed landing page.
- AutoFollowMode, AutoZoneMode and AutoTrustsMode now persist under character_modes in addon config (data/settings.xml), alongside existing follow options and battle.trusts. Path recordings remain separate resources in data/paths; there is no separate path mode. Path replay uses AutoFollowMode Path. Profile switching does not automatically restart a path or restore an old follow target.
- One-time adoption takes the first loaded job's saved values (or current defaults), then character values override all later job-profile values. Old files remain readable; subsequent job-mode saves omit character keys. Explicit mode saves and command autosaves route character changes to addon config. Ordinary temporary mode changes retain their existing runtime-only behavior until explicitly saved. The job all-Modes list excludes these three; Following/Alter Egos provide their editors.
- Starter defaults apply now saves AutoTrustsMode Off at character scope, with updated feedback. Other starter choices remain selected-job/profile scope. No Pulling ownership changes yet. Recorded paths are shared files within this installation, not embedded in character config.
- Seven menu/command suites passed under Lua 5.4 mocks, including actual mode-writer routing, first adoption, conflicting job/profile values, subsequent loads, main-menu placement and correct role rebuilding. Changed-source parse and whitespace checks pass. Native migration/job switch/reload acceptance pending.
- Located current movement_signal.ahk on xivcrossbar development/directlink; readiness-based sender still present. Send/Ready movement integration remains a separate pending patch, not shipped here.

---

# Menu simplification — October 25, 2026

- Main/subjob choices now construct Settings directly with their own owners; all-mode editor is the last entry. Status retained before Modes. Removed Commands from main menu and GearSwap/Shortcuts/Language entries from Config; underlying features/settings remain available in code. Gambit descriptions show action first, then target and conditions, using an ASCII separator.
- Direct Settings construction/owner routing/Modes-last check, explicit menu open/toggle checks, 103 menu assertions and controller regressions pass under Lua 5.4 with mocked APIs. Changed UI sources require Windower quoted-string normalization for parse checks. Native menu acceptance pending.
- Character-wide candidates investigated in docs/CHARACTER-WIDE-CANDIDATES-20261025.md; no persistence migration made. Movement Send/Ready integration and main-menu option pending the latest running AHK sender/includes. No movement implementation or install package claimed in this commit.

---

# Party-chat factory default — October 24, 2026

- PartyChatMode defaults Off in the built-in mode and all 22 factory job mode sets, including former Private overrides for BRD/DRK/PUP. Existing saved profile choices remain authoritative. Explicit local-only messages and command/error feedback retain their existing behavior; this changes the ordinary chatter mode, not all addon output.
- Small source patch queued for future cumulative deliveries; no new installation package requested. Factory values and Lua syntax verified; native acceptance pending. Starter adoption command retains its previous explicit scope and does not migrate party-chat settings.

---

# Fresh preference defaults — October 24, 2026

- Sounds disabled and IJKL menu navigation disabled in factory addon settings. Autosave on exit and adjacent menus already default On and are retained. Direct controller actions use their own receiver and do not depend on the IJKL setting. Existing saved preferences are preserved by normal configuration loading.
- Follow distance stays 1. Runtime accepts numeric distances, but the current command accepts only integers 0-50; the menu offers integers 1-18. Path following explicitly uses 1 regardless of that preference. Fractional following and character-specific values are investigation/design topics, not shipped in this batch.
- Hunting Targets/Blacklist/Distance remain inside each character/job named settings set. Shared hunting configuration is planned, not implemented. No pull distance changes in this batch.
- Verification: diff/whitespace review and Lua parse check for the changed factory settings passed. Prior menu/controller tests remain historical; no native preference-default acceptance claimed. Cumulative full package retains all preceding changes and required empty data directories.

---

# Menu toggle — October 23, 2026

- Bare //trust menu now opens when hidden or calls the validated close-all path when visible, including nested editors. Named menu shortcuts retain their existing route. Explicit open/close commands remain available. Bind the addon command trust menu to the desired bank button; no xivcrossbar configuration is shipped or overwritten.
- Based on published database Fix 1 source 1114a813af3f9924fc8dea14dcba4d5e3b9b26b4. Full cumulative package retains empty data directories and resource database. Existing user settings remain intact.
- Actual dispatcher/HUD test covers repeated bare toggles and invalid-draft refusal. Menu and controller regression suites pass with mocked APIs under Lua 5.4. Native L1+Down binding and save-on-toggle acceptance pending.
- Cioara_2026.10.23.log shows PS5 ready, Controls 9.16-messages1, Messages input; Trust paused accepted 0/rejected 0. No direct-action sent counter appears in the supplied status. Controller navigation failure remains under investigation; this toggle does not claim to fix that handoff.

---

# Fresh installation database fix — October 23, 2026

- User reports orm.lua lines 70/78 attempting to index nil db on fresh load. Previous ZIP omitted the data directory completely. SQLite cannot create a missing parent directory; reproduced with real SQLite. Nested Windower directory creation had depended on the old root data folder existing. Exact native failing path is not supplied, so the directory failure is supported by the package/code audit rather than a native path capture.
- Corrected startup creates data before data/temp and its character subdirectory. ORM also ensures the writable database parent exists, reports path/open errors immediately, stops after a failed resource copy, and tolerates repeated close/destroy calls. Resource seed resources/resources.db is included and passes SQLite quick_check.
- Full corrected package explicitly includes empty data/, data/temp/, data/modes/ and data/settings/ directories, without personal settings or databases. Merge this corrected package into the new fresh installation; do not restore old data. Existing new settings need not be deleted. Earlier fresh-install instructions remain valid.
- Ten menu/database regression scripts pass using Lua 5.4 with mocked APIs; actual ORM missing-parent creation, failed-open path diagnostics, missing resource source and repeated cleanup tested. Changed Lua syntax and whitespace checks pass. Resource seed integrity uses real SQLite; native Windower/FFXI loading remains pending. The previous fresh-install delivery is superseded by Fix 1. Prior records preserved below.

---

# Fresh installation batch — October 23, 2026

- Complete cumulative Trust installation requested for Killala and Franklet; no existing personal data included. See docs/FRESH-INSTALL-20261023.md. Rename the old addon folder for a reversible clean baseline; do not merge its data back for this test. Shared-install scope is explicit in the guide.
- Based on published starter defaults source 62f08233ca9e513e59b4ed008ecf9629a6a653ef. Latest console(20261023-200235).log: DefaultsCommands global missing at startup twice, followed by 274 mouse currentView errors. Earlier errors in the accumulated console remain historical. Mixed installation was suggested but not established.
- Explicit require at defaults registration removes the dependency on an include-created global. Mouse router returns unhandled before HUD construction and skips an absent command overlay. Existing controller/compact drag paths otherwise unchanged.
- Nine menu/command scripts pass with mocked APIs under Lua 5.4, including missing/incomplete HUD, missing overlay, normal view routing and explicit registration checks. Three changed/new Lua sources parse after temporary Windower syntax normalization; whitespace check passes. Native fresh-install/FFXI acceptance pending.
- Factory starter choices and all prior cumulative changes retained. No automatic shared-profile architecture, pull-list command additions, Dummy-song repair or historical skillchainer repair claimed. Previous records follow unchanged.

---

# Current Development Status — October 23, 2026 (starter defaults Test 1)

- Repository rerorriM-Mirrorer/trust, branch test/starter-defaults-20261023. Starting published source 1662a07479ba2ec52007c930a2dec37724223dcc (controller delivery record); unchanged controller implementation retained. Native runtime remains 17.7.3; defaults command reports Starter defaults Test 1.
- User live feedback: controller navigation works on Cioara and Franklet after files were transferred; no visible xivcrossbar menu interference reported. Saving on exit worked in the user's test. This supersedes the earlier pending status for those tested cases without claiming every editor/client combination accepted. Earlier records follow unchanged.
- Requested pass: all 22 factory job mode sets now engage Always, heal Emergency, buff Auto, skillchains/Trust summoning/shooting Off; SMN avatar Carbuncle. Engagement/healing/buff built-in fallbacks match. All 24 job PullSettings templates have empty target names; the legacy addon battle-target factory list is empty. Positioning, following, pulling modes, distances and job pull actions are preserved.
- Existing saved profiles are not silently overwritten. New //trust defaults [status] reports the baseline; //trust defaults apply validates and sets requested modes, explicitly saving only those keys into the selected job/mode profile even with autosave Off. Unrelated profile keys and existing pull lists remain. Locked/invalid mode contexts reject before mutation; menu policy commits eligible drafts first.
- Verification: eight Trust menu scripts pass under Lua 5.4 with mocked APIs (existing 267 counted assertions, explicit-open/controller tests and the new starter suite). All 22 factory mode sets checked against the starter policy; all 24 factory pull target lists empty; all 55 changed/new Lua files parse with temporary Windower-syntax normalization. Git whitespace check passes. Native Windows/Windower/FFXI acceptance pending for this defaults pass. No new xivcrossbar/AHK changes or tests claimed.
- Emergency healing audit: same rule HP thresholds as Auto, ordinary cooldown four seconds vs 0.5; HP dirty-event checks may bypass delay. Corrected its misleading description, not the behavior. Songs/buff controller unification, pull list clear/load/add/remove, 30-yalm/shared hunting settings, Approach fallbacks and shared preference/job architecture remain deferred.
- Delivery: cumulative full Trust runtime, no personal data or xivcrossbar payload. Back up/merge/reload; run defaults apply only on existing profiles desired for adoption. See docs/STARTER-DEFAULTS-TEST1.md. Next: verify one-job adoption and reload, then the next small hunting/config change.

---

# Current Development Status — October 22, 2026 (controller menu Test 1)

- Repository rerorriM-Mirrorer/trust, branch test/controller-menu-20261022. Starting baseline d63baae74543d653868e0881c28682c02c5068ec; published runtime source bbe08c310016cd2ca40e44de6d64045160220cb3. Paired xivcrossbar source d85bb136259acb2678bb645b02b72f85ab88dd4a, runtime directlink1-trustmenu1, shared Controls 9.15-trustmenu1. Main and prior development branches remain unchanged.
- Request: direct controller navigation using xivcrossbar's existing AHK button receiver and menu input suppression. Added a focused Trust adapter, ephemeral server/character-specific menu lease, internal direct-action entry point and menu-status counters. Existing menu controls, draft validation and autosave policy perform the actions. No native navigation keys are generated for this direct route.
- Guards: focus/session changes, sequence/age validation, text/chat/background contexts, original-control release delivery and validated Close All. Ordinary physical keyboard input remains on its existing path. Matching xivcrossbar and AHK files are required for the direct route.
- Verification: all seven Trust menu scripts pass under Lua 5.4 with mocked UI/I/O (267 existing counted assertions plus explicit-open and new controller adapter checks). Changed Trust Lua files parse after temporary Windower quoted-string normalization. Paired xivcrossbar: 63 top-level Lua regression scripts, 146 parsed Lua sources, seven JavaScript AHK-routing suites, AHK structural/layout checks and whitespace review passed. Actual root lease reader/physical callback/context publication exercised with mocks; native Windows/AHK/Windower/FFXI unavailable.
- Live acceptance pending: single taps/repeat, no native target/menu movement, nested focus/sliders/text, R1+Square close across held R1 and validation, chat/client handoff, reload/wrapper restart and ordinary controls after closing. See docs/CONTROLLER-MENU-TEST1.md. No new live success inferred. Earlier adjacent placement has positive user feedback; the earlier Modes save-on-exit failure remains unresolved.
- Delivery: paired ZIP includes full cumulative Trust runtime and cumulative xivcrossbar code-only files for an existing DirectLink Cleanup 1 or newer install, with docs inside each addon folder and no personal data/artwork replacement in xivcrossbar. Back up, unload both addons on all clients, stop shared AHK, merge, then test one client after starting Controls 9.15 once.
- Deferred user command/menu requests recorded in docs/PENDING-USER-NOTES-20261022.md. No pull defaults, distance commands, job-role changes, menu reordering, shooter repair or empty-skillchain fix included. Next: live accept controller navigation before expanding the patch.

---

# Party song gambits Test 1 publication and package verification — 2026-10-19

Published/fetched source: `1e42f3589b8805185a1966a3c8f5748a70e83e0f`.
Full package: Trust-PartySongGambits-Test1-Full.zip, 1,475 members. CRC, every
member byte, SHA manifest and user-data exclusion checks passed. See
[the delivery record](docs/PARTY-SONG-GAMBITS-TEST1-DELIVERY.md).
One runtime file changes; native Windower/FFXI checks remain pending.
This note is later than the package pin. Historical records follow.

---

# Current Development Status — 2026-10-19 (party song gambits test 1)

- **Repository / branch:** `rerorriM-Mirrorer/trust` /
  `test/menu-exit-save-20261017`; starting source
  `a1df85b8fd080dbd86d718047da15dc3b8f655fb`.
- **Request:** Myrr can select Foe Requiem as a custom gambit, but beneficial party
  songs are absent. Make those songs available for user-authored gambits.
- **Cause:** inherited GambitEditorStyle.getAbilitiesForTargets explicitly returns
  false for every BardSong whose resource targets contain Self. The same exclusion
  is present in the pinned Trust 17.7.3 source. Enemy Requiem bypasses that exclusion.
- **Change:** remove that exception. Existing job spell/level and target matching
  then list beneficial Self songs alongside ordinary spells. No target-mask expansion,
  changes to cast/condition logic or automatic song-set selection are introduced.
- **User materials:** supplied data-trust.zip inspected in place. BRD profile has
  the reported Requiem gambit; active SongSet is NewSet with Honor March, Blade
  Madrigal and Minuets III/IV/V, NumSongs 4, AutoSongMode Auto and AutoGambitMode Auto.
  The archive does not establish learned spells, current levels or equipment.
  Character data remains user-owned and is not included in the public source/package.
- **Setup:** use Gambits > Add > Self; add an inverted Self HasSongs condition for
  the selected learned song. Put it ahead of unconditional enemy actions. For a
  custom-gambit trial, disable AutoSongMode to avoid competing song lists and use
  a pair that fits current capacity. Detailed steps: docs/PARTY-SONG-GAMBITS.md.
- **Verification:** source review confirms existing spell-list and target filters
  are retained, along with the Trust-summon exclusion and Geomancy handling.
  PASS: the changed runtime file compiles via the available Lua 5.3 runner;
  Git whitespace/diff review passes. No Lua 5.1/Windows/Windower run is claimed.
  Package verification is recorded at delivery.
  Previous 291-check suite results remain historical; no new live result is claimed.
- **Live FFXI status:** PENDING song visibility, actual casts, party-area effects,
  condition/recast behavior, order and expiry. Exact song tracking after reload or
  zoning may need checking for custom songs outside the dedicated song set.
  The earlier Modes save-on-exit failure remains unresolved; adjacent menu placement
  has the user's positive report. User also reports progression with ranged attacks,
  Requiem and Carbuncle; no broader live acceptance is inferred.
- **Next:** install on one Bard client and check the new song choices, then a
  guarded song pair. Main remains the live-accepted branch.

Earlier status and testing entries follow unchanged.

---

# Current Development Status — 2026-10-18 (attribution normalization)

- **Repository / branch:** `rerorriM-Mirrorer/trust` / `test/menu-exit-save-20261017`; starting source `e784e6eccea9b0bf3c53dbca8c392712400d7945`.
- **Change:** Normalize collaborative author references to the agreed name **A** in comments, source headers, delivery notes, and the cumulative testing record. Original upstream contributors and all testing observations remain intact.
- **Verification:** All 18 prior references removed; exact-word search, strict substitution-only diff review, and Git whitespace check passed. No runtime logic, defaults, data files, or packaged test artifacts are changed.
- **Live FFXI status:** No new in-game testing; Test 5 acceptance remains pending as documented below.
- **Next:** Retain the existing Test 5 live checks; verify the published branch head after the attribution-only commit.

---

# Test 5 publication and full-package verification — 2026-10-18

Published/fetched source: `b98b8a20905e09d74854f9294daef4d087a49ab7`.
The full ZIP passed CRC, SHA manifest and all 1,474 member-byte comparisons
against that snapshot/generated metadata. See [the delivery record](docs/MENU-OPTIONS-TEST5-DELIVERY.md).
The concurrent explicit Open addition is included. All new live acceptance is
pending. This publication note is later than the package pin.

---

# Menu options Test 5 — October 18, 2026

Author: A. Repository: rerorriM-Mirrorer/trust.
Branch: `test/menu-exit-save-20261017`, based on Test 4 delivery
`31245d39fce64847db755e7c900d6bf111624c07`. Main is unchanged.
Also incorporates controller Open addendum `17d0f9cc1e8dd400c70ae8411e4ff805d9868129`
published concurrently; its original records are preserved below. Test 5 includes
both Open and Close Trust handlers, not the separately delivered controller files.
Package: `Trust-MenuOptions-Test5-Full.zip`, full cumulative Trust 17.7.3 folder.
BUILD.txt pins its exact published source. Preserve existing data; no personal
settings/logs or controller files are shipped.

## Implemented request

1. With Config > Menu > Save options on exit On, successful slash-command changes
   to loaded main/sub/weapon/addon settings persist. Ordinary mode deltas merge
   into the selected named mode set, not a snapshot of unrelated temporary modes.
   This path does not reload/reset TrustMode. In-memory inheritance follows the
   resulting file semantics. Existing explicit writes are recorded and not repeated
   unless there is a later mutation. The first handled return remains compatible;
   root dispatch now also receives the actual success return from command handlers.
2. No-op/failed commands do not trigger new writes. Existing explicit save behavior
   is retained when autosave is Off. Follow distance updates its existing addon
   option only when On (valid range 0-50; missing/invalid input is rejected).
   Targets and role-local paused-follow state remain transient. Profile/scenario,
   lifecycle/UI and remote relay commands retain their own behavior. Each receiving
   client handles persistence. Selector/root replacement prevents stale implicit saves.
3. Clean Modes and ordinary scalar option editors refresh after permitted tactical
   commands. Refresh does not write, preserves cached ordinary controls and cursor/
   scroll, and works with autosave Off. Dirty drafts remain untouched; normal
   conflict checks still apply. Grouped/structural editors and replaced roots are
   intentionally not rebuilt; reopen them. Heal alliance and buff/debuff auto/off
   are additional reviewed menu-safe verbs; structural verbs remain guarded.
4. With autosave On, newly entered eligible options panes focus the settings list,
   not its field. Off retains original entry focus. Chat, command browsers, profile
   forms and structural editors are excluded. Returning to existing parent menu
   levels does not deliberately steal focus back into their options.

Command-save successes use a short chat notice; quiet follow/assist do not gain
success chatter. Failures identify the affected owner and distinguish applied
runtime values from persistence. Writes are per owner, not atomic across files:
partial success is possible. No blind retry or action rollback is added. Trace has
command completion/failure events; writer returns are not disk readback verification.
Ordinary command handlers are not wrapped in pcall, preserving their yield behavior.

## Verification

PASS: **291 simulated assertions**: 103 menu/input/layout/save, 17 Modes flow,
43 trace/command policy, 71 mode aliases, 33 new command persistence and 24 quiet
movement. New tests use the actual root dispatcher, command base, TrustSettings,
TrustAddonSettings and TrustModeSettings writers with game/filesystem mocked.
They cover successful/invalid/no-op/failed commands, named-set deltas, duplicate
writes, mutation after explicit save, notification-only save, Off behavior,
root/selector replacement, save-failure feedback, quiet saves, Default inheritance,
write failure retaining stored model, follow distance, clean/dirty scalar refresh,
focus exclusions and scroll retention.
PASS: the incoming menu_open_test.lua also runs on Lua 5.3 against the combined
command base/MenuCommands/HUD paths, covering idempotent Open and guarded Close.
Its assertions are additional to the 291 counted checks above.

PASS: 16 changed/new Lua files compile with Lua 5.3 and Windower literal-method
normalization; diff/whitespace review passed. Final package-byte checks are recorded
at delivery. These checks do not establish Lua 5.1/Windows/Windower compatibility.
All new in-game acceptance is PENDING. The original Modes save-on-exit revert and
real controller IJKL capture remain unresolved; adjacent placement has positive
user feedback from Test 4. No AHK/R1+Square patch is installed by this package.

## Live checklist (one client first)

1. Back up/unload Trust, merge this full folder without replacing personal data,
   reload and check `//trust menu status` identifies Test 5.
2. With autosave On, open Modes and ordinary Combat/Follow/Config options pages:
   list should already have focus, no value should change merely by opening.
   Confirm/Save, Escape/back, right-to-command-menu and full close remain usable.
   Check command browser/profile/structural forms keep original navigation.
3. With a clean Modes page open, issue `//trust autoraise <valid displayed value>`
   or `//trust set AutoRaiseMode <value>` if that mode exists. Display should follow;
   reopening and reload should retain the value in the same named mode set.
   Check `//trust combat` still reports rather than cycling. Test non-Default too.
4. Try `//trust follow distance 3` and an existing attack-distance command; view
   should update, reopening/reload should retain values, and unchanged repetition
   should not add a new autosave notice/write. Restore original distances afterward.
   Follow/assist targets and pause remain session controls, not saved identities.
5. Turn autosave Off using explicit Save. Clean display refresh should still work;
   fresh panes should use original focus. Command-only mode/follow-distance changes
   should not auto-persist. Existing explicitly-saving commands still save. Pending
   manual drafts must not disappear when commands run; conflicted saves should warn.
6. Re-enable with explicit Save. Test invalid values and mode locks, quiet movement,
   stop/start, heal alliance and buff/debuff modes where available. Confirm failures
   never claim Saved. Watch for repeated notices or changed focus/scroll positions.
7. Trace the original menu edit/exit/reopen revert: `//trust menu trace on`, reproduce,
   `//trust menu trace dump`, then `//trust menu trace off`. Dump before reload.
   Dumps still replace the same character log; share it explicitly if desired.
8. Recheck compact widgets, adjacent placement, physical/controller IJKL versus
   gameplay bleed-through, literal chat/text and full close. Controller binding is
   separate. To roll back, unload and restore the full backed-up folder and data.
   Also test Open from closed, repeated Open in a submenu without losing its draft,
   and valid/invalid Close using the separately updated R1 controller shortcuts.

Earlier entries below are preserved as cumulative history. Test 4's runtime-only
alias description documents that earlier build; Test 5 intentionally changes it
when Save options on exit is On.

---

# Explicit menu Open for DirectLink — October 18, 2026

Author A. Branch test/menu-exit-save-20261017; base
31245d39fce64847db755e7c900d6bf111624c07. Small source addendum over the compatible
Menu options Test 4 install. This entry is later than the existing Test 4 ZIP/
BUILD pin; no new full Trust ZIP is claimed by this controller conversation.

The user requested R1+Triangle -> trust menu open and R1+Square -> trust menu close.
Close already exists. Open was not registered and fell through to the default
menu handler. Add an explicit idempotent open using the existing HUD openMenu
method, leaving a visible submenu/cursor/draft intact. It executes immediately;
the old bare menu handler retains its existing schedule and behavior. Close/save/
validation/discard, menu preferences and mode persistence are unchanged.

Only commands/MenuCommands.lua changes at runtime. Copy that file into the
compatible existing Test 4 Trust folder and reload Trust. //trust menu status
now includes explicit open: true. Existing BUILD.txt/Test 4 installer files still
identify their original full-package snapshot. This addendum is coordinated with
XIVCrossbar development/directlink Controls=9.8-r1-menus; Lua and AHK must both be
updated on that side. It does not install or edit AHK from the Trust folder.

PASS: new tests/menu_options/menu_open_test.lua executes the actual command class,
the actual HUD open method and actual base command dispatcher (including case
folding). It checks closed->open once, repeated Open preserving the current
submenu/draft, Close behavior, rejected close with invalid draft, reopening after
close and capability status. UI/state/services are controlled doubles. Syntax and
execution use Lua 5.4 through the controller project's documented runner; no
native Lua 5.1/Windower result is claimed. The broad prior 247-assertion Trust
suite was not rerun from this minimal source addendum; its prior result remains
historical below. No changes to those source paths are made.

PENDING live: Open from closed; repeated Open deep in an editor; Close with valid
and invalid drafts; both controller release orders; native menus alongside Trust;
focus/chat/text guards. Confirm that no ordinary face key or unused R1-release R
leaks from the matching controller build. Close covers Trust menus only.
Main remains unchanged. Historical records follow unchanged.

---

# Test 4 publication and full-package verification — 2026-10-18

Published/fetched source: `6d0b4713089edd370020fc78300c07233fb01c33`.
The full ZIP passed CRC and all 1,473 member-byte comparisons against its source
snapshot. See [the delivery record](docs/MENU-OPTIONS-TEST4-DELIVERY.md).
All new live acceptance remains pending. This note is later than the package pin.

---

# Menu options Test 4 — October 18, 2026 (America/Chicago)

Author: A. Repository: rerorriM-Mirrorer/trust.
Branch: `test/menu-exit-save-20261017`, based on `88fbe2b3013fa60ef32a9e6cd1956946a4afd471`.
Package: `Trust-MenuOptions-Test4-Full.zip`, full cumulative Trust 17.7.3 folder.
Exact published source is pinned in BUILD.txt; no personal settings/data/logs shipped.

## Request and implemented behavior

The user requested systematic direct mode commands and dropping the `Mode` suffix
where it does not conflict with existing commands. Both forms are now resolved
from the loaded mode registry: `//trust AutoRaiseMode` or `//trust autoraise`
cycles; adding a value delegates to existing `set`. Registered command groups and
default command words win. Exact mode names win over shortened mode names.
Ambiguous identifiers or case-folded options are rejected instead of guessed.
The existing `//trust combat` reports its mode; `//trust CombatMode` cycles it.

Listed values are validated before menu preflight and matched case-insensitively
while retaining canonical spelling. Multi-word option tokens are joined only
after resolving a mode. Boolean mode values use existing on/off/true/false
spellings. Free-form string modes require a value and retain text case. Modes
not loaded for the character are unavailable. No broader abbreviations or stripping
of the `Auto` prefix is added. Autocomplete includes valid full/short forms and
options without advertising aliases that conflict with existing commands.

The root rewrites aliases to existing `set`/`cycle` before the menu command policy.
Existing mode locks remain in those original handlers. Named settings/profile
selectors retain their menu restrictions through both full/short spellings.
Invalid alias values do not commit pending edits. Aliases remain runtime changes;
they do not introduce implicit profile persistence. Earlier eligible menu drafts
may save during tactical-command preflight, retaining Test 3 behavior.

The user positively reported adjacent menu placement as more fluid. This is live
feedback about that layout, not acceptance of all menu/save/input changes.
Repeated trace dumps still replace `data/logs/menu-save-<character>.log` in this
build; unique timestamped snapshots have not been implemented. Trace dump is not
an upload and does not automatically share logs with A.

## Verification

PASS: 71 new assertions use the real Modes library, state lock/set/cycle handlers,
alias resolver, autocomplete generator and root dispatcher. UI/OS are mocked.
Coverage includes conflicts, exact-name precedence, invalid/ambiguous values,
multi-word options, boolean/string modes, job absence, mode locks, menu draft
rejection, profile guards and existing commands. PASS: 176 prior assertions
(93 menu/input, 43 trace/commands, 16 Modes flow, 24 movement): **247 total**.

PASS: four changed/new Lua files compile via Lua 5.3 with documented Windower
literal-method normalization. No Lua 5.1 or Windows/Windower execution is claimed.
Diff/whitespace review passed. Package verification is recorded in delivery docs.

PENDING: all Test 4 live FFXI acceptance, original Modes save-on-exit revert and
actual controller IJKL capture. R1 + Square remains a controller-conversation
handoff; no AHK/XIVCrossbar file changes here. Main remains unchanged.

## Next live checks

1. Back up and unload Trust; merge this full folder preserving existing data.
   Reload one client; `//trust menu status` must say Test 4.
2. Confirm the mode exists with status, then try `//trust autoraise`, the full
   `//trust AutoRaiseMode`, and a valid value displayed for that mode. Test mixed
   casing, invalid values and autocomplete. Do not assume every job loads every mode.
3. Verify `//trust combat` reports while `//trust CombatMode` cycles. Check ordinary
   stop/start/assist commands retain their meaning. Check mode locks still reject
   forbidden changes and direct/short profile selectors remain guarded in menus.
4. With a menu edit pending, a valid tactical alias should check it first; an invalid
   alias value should leave the draft alone. Recheck mode view refresh.
5. Trace the unresolved save-on-exit revert using Test 3's on/reproduce/dump/off
   procedure; dump before reload. Recheck adjacent layout, compact widgets,
   physical IJKL/chat/text and quiet handoff. Full rollback restores the backup.

Earlier entries below are retained as cumulative history.

---

# Test 3 publication and full-package verification — 2026-10-17

Source `43645774f780848b77821034f21aaebd3dd833dc` is published and fetched.
The 1,472-member full-folder ZIP passed CRC and exact member-byte checks.
See [the delivery record](docs/MENU-OPTIONS-TEST3-DELIVERY.md) for checksum and scope.
All live acceptance remains pending; source-only success does not resolve the
reported Modes revert. This note is later than the embedded package snapshot.

---

# Menu options Test 3 — October 17, 2026 (America/Chicago)

Author: A. Repository: rerorriM-Mirrorer/trust.
Branch: `test/menu-exit-save-20261017`, based on Test 2 delivery `e6576f3b39739926499d0f0f149e5f7e10d8babe`.
Package: `Trust-MenuOptions-Test3-Full.zip`, one full Trust folder assembled from
this fork's source snapshot, retaining its pinned Trust 17.7.3 baseline and all
cumulative changes. Source identity is in `trust/BUILD.txt`. No personal profiles,
character settings, trace output or user data are included. Windower dependencies
remain external. Previous packages were overlays; use this package's install guide.

## Request and observed controller mapping

The user selected save tracing and useful command access while menus are open,
and asked whether R1 + Square could close all menus from any level.

Current `xivcrossbar/development/directlink` source was read directly: the AHK
R1 layer explicitly maps normalized buttons 5/7/8 to Enter/Escape/Ctrl+NumpadAdd;
it has no dedicated Square/button-6 action. Square can continue into the ordinary
active-window transport. The requested close binding needs to consume Square and
send `//trust menu close`, avoiding ordinary Square and a later bare-R1 action.
No controller file is changed here because that shared AHK file is being developed
in the XIVCrossbar conversation. The concrete handoff is included in this package.
Close means all Trust menu levels; NPC dialogue and other addon menus are separate.
Invalid drafts still keep Trust open with feedback; discard remains explicit.

## Implemented

- `//trust menu trace [on|off|status|dump|clear]`: Off by default, prints labeled
  meaningful events when On, retains the last 120, exports on explicit dump to
  `data/logs/menu-save-<character>.log`. No background file writes. Export includes
  bounded option summaries and settings destinations; no general chat/input capture.
  Dump before reload; reload resets the in-memory session and disables tracing.
- Trace includes editor construction/policy, field completion, departure reason,
  changed scalar values, current named sets, explicit Modes destination, skips,
  conflicts, validation errors, applying, save returns and failures. Job/Modes
  writers record requested paths and return boundaries. A return is not readback
  verification of persisted bytes. No speculative autosave algorithm fix is claimed.
- Root menu command policy distinguishes immediate controls/read-only/UI commands,
  reviewed tactical verbs requiring an eligible pending-edit check, and profile/
  reload/unreviewed structural operations still blocked during menu editing.
  Stop/stopall are always accessible even with invalid drafts, using their existing
  behavior; this does not establish all-movement Manual Override. Assist/follow,
  attack controls, ordinary mode set/cycle, basic heal/pull/MB/nuke and target
  controls are available. Existing send/sendall remain; recipients enforce guards.
- `//trust combat [auto|mirror|off]` provides an explicit CombatMode shorthand;
  bare invocation reports mode. Unsupported values leave the mode unchanged.
- Clean Modes editors refresh after reviewed tactical commands and refresh their
  conflict snapshot. Immediate/read-only commands do not rebuild the editor;
  dirty drafts are never replaced by that refresh. The expanded test uncovered
  uncached-row removal/reload errors; cache lookups now tolerate unrendered rows.

## Verification

PASS: 93 existing menu/save/layout/input assertions, 16 expanded Modes flow
assertions (including actual trace events and sparse cache refresh), 43 trace/
command assertions (including the actual root dispatcher extracted from Trust.lua),
and 24 quiet-movement assertions: **176 total simulated assertions**.
OS, rendering, live mode state and persistence are mocked where documented.

PASS: 14 changed/test Lua files compile with the available Lua 5.3 runner after
normalizing Windower quoted-literal method syntax. No native Lua 5.1/Windower
execution is claimed. Diff/whitespace review passed. Source/package checksums and
full archive verification are in the Test 3 delivery record.

PENDING: all actual Windows/Windower/FFXI acceptance. The user's Modes revert
and end-to-end AHK IJKL/gameplay suppression remain unresolved until live testing.
R1 + Square is a ready-to-wire controller handoff, not an installed binding here.

## Short next in-game test

1. Back up the complete existing addon folder/data. Unload Trust. Merge this full
   package's `trust` contents into the existing compatible addon folder; preserve
   your `data` directory. Test one client first. Status must identify **Test 3**.
2. Run `//trust menu trace on`. Change one ordinary mode in the long Modes page,
   finish the selected field, back out, reopen and check the value. Run
   `//trust menu trace dump`, then `off`. Preserve the trace if the value reverts.
   Reload only after dumping; check disk persistence separately.
3. With a menu visible, try `//trust status`, `//trust stop`, `//trust start`,
   `//trust assist <party member>`, `//trust combat mirror`, and ordinary mode
   controls. A pending valid edit should save before tactical changes. Status
   and stop should work even when an edit cannot validate. Test stopall with
   other participating clients upgraded, respecting existing IPC scope settings.
4. Profile selection/reload/structural commands should explain that the menu
   must be closed. A failed validation must preserve the draft. Check a clean
   Modes page updates after commands without losing cursor/scroll usability.
5. Use `//trust menu close` deep in a submenu. Test physical IJKL, arrows, chat,
   text, held keys during close and resumed gameplay. Independently updated AHK
   input and the proposed R1 + Square chord need their own live acceptance.
6. Recheck compact widgets, adjacent layout, manual Save/Confirm and quiet handoff.

Rollback: unload and restore the backed-up complete folder/data. Do not rely on
an older overlay to remove new modules. Main and XIVCrossbar are unchanged.
Earlier testing history below is preserved and remains subject to later reports.

---

# Test 2 publication and package verification — 2026-10-17

Published source: `8b087f5329c40d2462cea54bba4de162bf007d4a`.
The cumulative ZIP passed CRC and source/doc byte comparison against the fetched
published tree. See [the delivery record](docs/MENU-OPTIONS-TEST2-DELIVERY.md).
All live Test 2 checks are pending; the reported Modes revert remains unresolved.
The embedded TESTING is pinned to the source snapshot before this publication note.

---

# Menu options Test 2 — 2026-10-17 (America/Chicago)

Author: A. Repository: `rerorriM-Mirrorer/trust`.
Branch: `test/menu-exit-save-20261017`; previous published head `1a0cdab89092a096e56f2429e18d32210db28151`.
Package: `Trust-MenuOptions-Test2-Cumulative.zip`, an overlay for the same compatible
Trust 17.7.3 baseline as Test 1. No profile/data files included. Source SHA is in
`trust/BUILD.txt` inside the ZIP. Main remains unchanged.

## User observations and unresolved issues

- The user reports XIVCrossbar-generated IJKL neither navigates Trust's menu nor
  prevents native targeting behind it. Source inspection of XIVCrossbar
  `development/directlink` at `a9b2486937ec3bbeacd545ec505d9920e0381f75`
  shows ordinary gameplay D-pad IJKL is issued by Lua via `setkey`; R1+D-pad
  arrows use AHK SendEvent. Test 1 tested the receiving Lua callback only, not
  this actual producer-to-consumer path. It did not add native IJKL binds.
- The user reports editing the first entry in the long Modes list (believed
  AutoRaiseMode, Off to On; exact displayed value not confirmed), backing out,
  seeing no saved message, and finding Off again when reopening. This is a
  live failure report, not a passing acceptance. Exact installed files/build,
  exit sequence and save preference have not yet been observed.
- Expanded simulation using the real ModeConfigEditor and ConfigEditor
  constructors, picker model, data source, Luvent and menu departure hook
  applies, saves and reopens a mode successfully. Rendering, live mode state,
  persistence and the OS are still mocked. This does not reproduce or resolve
  the user's report. No speculative mode-save algorithm change is shipped.

## Changes in Test 2

- Arrows/Enter retain scoped native menu blocking. IJKL adds unmodified and
  Shift variants when its preference is On. Native binds explicitly require
  closed chat (`%`); they are suspended for chat and removed on menu close.
  Event translation now also requires an active menu, so focused widgets alone
  cannot turn gameplay letters into directions.
- Text fields retain literal letters and their existing broad keyboard block.
  Leaving text entry restores menu arrow/IJKL binds after broad text unbinding.
  Preference changes refresh active menu bindings. Unchanged keyboard events
  do not issue repeated bind commands.
- Successful changed-editor saves emit `Saved menu options.` in chat as well as
  `Saved.` in the info bar; navigation can immediately replace the info-bar text.
  `//trust menu status` identifies Test 2 and reports editor state: pending
  changes, unchanged, disabled, nested picker, or explicit save required.
- XIVCrossbar and AHK are unchanged here. See
  [the keyboard handoff](docs/KEYBOARD-HANDOFF-20261017.md) for coordination.
  Real AHK IJKL navigation plus gameplay suppression remains unverified.

## Verification and next live checks

- PASS: 93 mocked menu/save/layout/input assertions, including native bind
  lifetime, preference/chat transitions, text departure and non-menu focus.
- PASS: 10 expanded Modes flow assertions with real editor constructors,
  data source, picker model, event dispatch and menu exit; state/storage/rendering
  mocked. This supplements the previous adapter-only tests.
- PASS: 24 existing quiet-movement integration assertions.
- Syntax/diff/package results are recorded in the delivery record. Available
  interpreter is Lua 5.3 via `luatex --luaonly`; no native Lua 5.1/Windower run.
- PENDING: Windows/FFXI testing of ALL Test 2 changes. Autosave failure unresolved.

When next at the PC, back up/unload Trust and merge this cumulative overlay into
its existing compatible folder, then reload one client. `//trust menu status`
must say **Test 2**. Keep other clients on their previous version until checked.

1. Before AHK changes, try physical IJKL and arrows in Trust menu lists, selected
   pickers and sliders. Check gameplay targeting stays still, letters type in
   chat/text fields, and gameplay keys return when Trust's menu closes.
2. In the long Modes editor, change one ordinary mode and finish its selected
   field. While the editor is still displayed, `//trust menu status` should
   say `save on exit: true` and `editor: pending changes`. Back out of the
   enclosing editor, check chat for `Saved menu options.`, and reopen it.
   Test `//trust menu close` separately, then reload to check disk persistence.
   Preserve the exact status and any error if it reverts. Do not toggle AutoRaise
   merely for diagnosis if a different ordinary mode is easier to inspect.
3. With the independently updated AHK route, repeat controller tests including
   held directions, text entry, closing menus while held and returning to gameplay.
   This package alone makes no promise about Lua `setkey` interception.
4. Recheck compact widgets, menu placement, manual Confirm/Save, named profile
   switching, validation failures and quiet movement handoff.

The earlier entries below are preserved as the historical delivery record. Their
pending live acceptance is qualified by these subsequent failure reports.

---

# Publication and package verification — 2026-10-17

Menu options Test 1 source is published at `73aaa3839b66ae698bc692cdf9ac721add354565`.
The cumulative ZIP passed CRC and exact source/doc-byte verification against the
fetched published tree. See [the delivery record](docs/MENU-OPTIONS-TEST1-DELIVERY.md)
for the manifest, checksum and package link. All new live acceptance remains pending.
The embedded TESTING is pinned to the packaged source snapshot; this publication
entry is a later documentation addition. Main was not changed or merged.

---

# Menu options Test 1 — 2026-10-17 (America/Chicago)

**Author:** A. **Repository:** `rerorriM-Mirrorer/trust`.
**Working branch:** `test/menu-exit-save-20261017`, based on the cumulative
quiet/UI candidate `9c7134166f36d99fb0fd21ab35f9eb41e534c210`.
**Original compatible runtime:** Trust 17.7.3 at
`575bf583ef41e0018f05b922c6673ab89b54af95`.
**Package:** `Trust-MenuOptions-Test1-Cumulative.zip`; exact delivery source SHA
and manifest are recorded in its `trust/BUILD.txt` and `trust/INSTALL-MENU-TEST1.txt`.
It is an overlay for an existing compatible install, not a complete upstream addon.
No character data, settings, paths or profiles are shipped or replaced.

## Request and implemented scope

The user selected menu work first: optional automatic confirm/save when leaving
ordinary options editors, an editor panel immediately left of the main menu,
and I/J/K/L directional input in Lua.

- Config > Menu supplies `save_on_exit`, `adjacent`, and `ijkl`. New defaults are
  On; existing explicit values are preserved. With autosave disabled, use Save
  to re-enable it. Confirm/Save buttons remain available; menu-entry removal is deferred.
- Ordinary toggles, sliders, single-choice options, scalar groups and mixed
  options/text panels validate before applying. Editor-to-command focus return,
  Back, page departure and explicit close commit once when changed. Callback
  requests for the same owner's save are coalesced into one final write.
- Mode edits use the named set selected when opening the editor; external mode,
  profile, root-settings and conflicting option changes block stale saves.
  Widget position/layout retain their existing persistence. Sound application
  runs from its change handler as well as the existing explicit Save action.
- Profile creation/renaming/selection, structural gambit/condition/action edits,
  command forms, language reload and nested multi-select pickers remain explicit.
  Opening chat or changing Windows focus is not treated as finishing an editor.
  A field's first Escape retains its existing deselect/finish behavior; departure
  from the enclosing editor is the save boundary. Reset/Clear/Delete/Import
  actions do not implicitly save the pending draft before running.
- Editor placement uses actual view width with an 8px gap to the command menu,
  clamped to client bounds. Presentation and parent restoration recalculate the
  position; reopen after resolution changes. Oversized custom views are not scaled.
- I/J/K/L feed Up/Left/Down/Right scan codes to focused Trust UI only. Text cells
  and chat keep letters; Shift is preserved, other modified letters are untouched.
  Owned releases return to their original recipient or are dropped if it was
  destroyed. No OS key injection or permanent IJKL bindings are added.
- `//trust menu close`, `discard`, and `status` work while the menu is visible.
  Discard closes without applying the pending editor draft; it does not undo
  already saved changes or runtime changes applied before an I/O failure.
  Other existing command restrictions are unchanged.

## Verification performed here

- **PASS:** 84 assertions executing edited Lua methods with Windower, UI rendering,
  I/O and hardware mocked: dirty/no-op saves, combined option commit, validation,
  write/callback failure and retry, owner save restoration/coalescing, settings/profile
  conflicts, actual Modes adapter, keyboard event routing, text/chat/modifier
  exclusions, held release after close, menu action guards and explicit discard.
- **PASS:** existing 24 Trust quiet-movement integration assertions.
- **PASS:** 21 changed/new Lua files compile with the available Lua 5.3 parser;
  upstream Windower quoted-literal method syntax is parenthesized for this check
  only. New code uses Lua 5.1-compatible constructs, but **no Lua 5.1/Windower
  execution is claimed**. Available runner: `luatex --luaonly`.
- **PASS:** whitespace/diff review. Main and older test branches are unchanged.
- Package manifest/source-byte and ZIP CRC verification are recorded at delivery.
- **PENDING:** all actual Windows/Windower/FFXI acceptance for this batch. Earlier
  positive compact UI/movement reports do not certify these new menu behaviors.

## Installation, rollback and live acceptance

1. Back up the complete existing compatible `Windower/addons/trust` folder,
   including its settings/data. Unload Trust on participating clients before
   extracting. Copy this ZIP's `trust` contents into the existing `addons/trust`
   folder, preserving paths; do not create `trust/trust`. No AHK/wrapper update.
2. Load/reload one client first. `//trust menu status` must identify Menu options
   Test 1 and report all three preferences. Check prior compact visuals and quiet
   handoff before adding more clients.
3. In Config > Menu, change adjacent placement Off/On and leave the editor.
   Reopen and confirm persistence. Check small and 4K resolutions, keyboard/mouse/
   controller focus, selected row/scroll state, and reopening after resolution change.
4. In widget position or combat Config, change 2–3 options. Finish the selected
   field, leave the editor using Back/Right, close and reload Trust. Check that
   **all** edited values persisted without selecting Confirm/Save. Repeat with
   a mouse menu action and `//trust menu close`; unchanged exits should be quiet.
5. In Modes, edit ordinary modes, leave and reload. Verify the selected named
   set. Switch profiles separately and confirm no cross-profile writes. Check
   an external conflicting mode change yields a clear error; use discard/reopen.
6. Test I/J/K/L against arrows on command lists, option lists, sliders and pickers;
   Shift+J/L should retain the picker's faster stepping. Type words containing
   ijkl in chat and a text editor. Test modifier shortcuts and release after close.
7. Turn autosave Off and confirm the original explicit workflow. Turn it back On
   using Save. Test an invalid ordinary text value and confirm it blocks save.
   `//trust menu discard` must close it without executing an unrelated action.
8. Enter command forms, nested multi-selects, profile/gambit creation and language
   settings without confirming. Back out and verify none executed/saved/reloaded
   merely from leaving. Check Reset remains explicit and ordinary menus still work.
9. Repeat accepted cases across multiple clients. Verify current book/crystal/name
   placement, follow/assist quiet behavior and startup IPC guard remain unchanged.

**Rollback:** unload Trust, restore the pre-install complete folder backup, then
load again. Alternatively overwrite source files from the pinned pre-test snapshot
using the manifest; restore user settings only if deliberately reverting values.
The test writes preferences and any settings the user intentionally saves in-game.

**Live observations:** all rows above pending; record character, client count,
resolution, steps and actual result. No in-game test performed by the assistant.

## Guidance reconciliation and historical corrections

Adopted main's current AGENTS.md and WORKFLOW.md, verified against the canonical
NPCMirror workflow. This branch previously lacked AGENTS.md. Historical package-
root statements below are superseded: put WORKFLOW.md and TESTING.md **inside the
installable addon folder**, alongside README/code. Retired DESIGN/AGATHOS references
below remain historical; the current WORKFLOW.md contains the consolidated text.
Earlier local-only/publication notes remain intact as delivery-time history.

---

# Publication record — 2026-10-15

Source, tests and documentation are published on `test/movement-quiet-20261015`.
Earlier local-only/push-blocked notes below describe their delivery-time status
and are retained as history. Runtime code is unchanged by publication.

---

# Trust movement — quiet update, 0.1.1 (2026-10-15)

User live report on Test 1: "IT WORKED"; movement-generated messages from both
TrustMovement and Trust are the next requested refinement. That confirms the
working handoff, but does not individually certify every earlier checklist row.

This update leaves the proven AHK files byte-for-byte unchanged. Overlay only
addons/trust and addons/trustmovement for an existing Test 1 install. Reload
Trust with `//lua reload trust`, then `//lua reload trustmovement`, in each
participating client. Saved mode is retained; new quiet setting defaults on.
No wrapper restart is needed. Read README.md for fresh installation/rollback.

## Current checks

- PASS: 57 mocked receiver assertions, including quiet default, saved-setting
  migration, quiet on/off, idempotent settings, diagnostics, status and guards.
- PASS: 24 Trust integration assertions executing edited command/role methods,
  including IPC flag propagation, unchanged control effects, manual feedback,
  visible errors, path notices, literal arguments in other command groups,
  nested quiet scopes and cleanup after exceptions.
- PASS: Lua 5.1 syntax checks for 10 source/test files. Existing Windower
  quoted-string method syntax is normalized only for standard-parser tests.
- PASS: whitespace/diff review; original AHK wrapper/helper unchanged.
- PENDING: live quiet handoff with all recipients patched; manual commands and
  deliberate invalid-target feedback; //tm quiet off restores acknowledgments.

## Delivery register

TrustMovement 0.1.1 Quiet: cumulative movement package plus a targeted Trust
source overlay. BUILD.txt records both local source commits. Source remains
local; no new GitHub push is attempted. Rollback contains the Test 1 receiver
and unmodified Trust baseline files, plus the originally uploaded wrapper.
Trust baseline: 89939a7a26522bb92670bd000a771b235230b77d.

---

# TESTING.md — Trust

Private, cumulative development and testing record. Keep this file at the **repository root** and at the **root of every testing package**. Read it first before testing or preparing a patch batch. Exclude this internal record from public release packages unless the collaborators agree otherwise.

**Reference conventions:** [NPCMirror WORKFLOW.md](https://github.com/rerorriM-Mirrorer/ffxi-NPCmirror/blob/main/WORKFLOW.md), [DESIGN.md](https://github.com/rerorriM-Mirrorer/ffxi-NPCmirror/blob/main/DESIGN.md), [AGATHOS.md](https://github.com/rerorriM-Mirrorer/ffxi-NPCmirror/blob/main/AGATHOS.md). Apply the smallest responsible change, protect known-good states, document corrections using strikethrough plus explanation, and remove historical entries only by mutual agreement.

## Research and live feedback — 2026-10-15: Menu safety, autosave, Manual Override

- **User live confirmation:** The active-crystal pulse and widget target placement look great on current client(s). Previous ledger records listing those exact effects as untested are now superseded **for the character(s) observed**, not necessarily all four characters. No UI changes requested.
- **Read-only source audit:** [Manual Override and Menu Interaction Audit](docs/MANUAL-OVERRIDE-MENU-AUDIT-20261015.md). Reviewed broad command blocker, menu focus/escape, 0.2-second scheduled opener (original rationale unknown), ConfigEditor draft/Confirm/Save path, Modes temporary Confirm vs profile Save, job-vs-mode persistence, and upstream movement cancellation limitations. No runtime files changed.
- **Priority selected:** Prototype AUTO/MANUAL movement ownership first. Later: test command-effect classification instead of category allowlist, immediate menu close, valid-change autosave to the selected named set, pending draft/profile transitions, and menu timing. Controller detection should instrument actual PS5 analog input through XIVCrossbar's existing AutoHotkey DirectInput bridge; it currently observes gamepad buttons/POV, not analog stick takeover.
- **Status:** Design/research only. No manual control or autosave implementation, no in-game test of such functions.

---

## Current testing delivery — 2026-10-15: Trust 17.7.3 cumulative overlay (Cioara and companions)

**Purpose:** One install package for compatible **Cyrite Trust 17.7.3** addon folders, regardless of which earlier incremental Trust test patches were installed. The literal `_addon.version = '17.7.3'` line stays unchanged across these test patches; this version string **cannot** identify patch status. The user reported this exact header on Cioara and three companion clients.

**Source baseline:** pinned original commit `575bf583ef41e0018f05b922c6673ab89b54af95` (Trust 17.7.3). **Patch source snapshot:** `2aa54f0cad8ad4a2aa2a59c5f799bd83f68adda4`, branch `test/compact-trust-title-20261008`. No 2026-10-13 Manual Override, custom waypoint recorder, or Gambit Inspector implementation is included; those are **discussion and research only**.

**Package name:** `testing-packages/Trust-Cumulative-17.7.3-20261015.zip`. Planned overlay manifest (18 live files) from exact baseline comparison: `Trust.lua`; `assets/icons/menu_maphp_crystal.png`; `assets/icons/menu_mapsg_book.png`; `commands/GeneralCommands.lua`; `cylibs/Cylibs-Windower-Events.lua`; `cylibs/paths/path_recorder.lua`; `cylibs/trust/commands/trust_commands.lua`; `cylibs/ui/input/autocomplete/chat_auto_completer.lua`; `cylibs/ui/input/autocomplete/command_trie.lua`; `cylibs/ui/input/mouse.lua`; `ui/TrustHud.lua`; `ui/TrustWidgets.lua`; `ui/settings/menus/widgets/WidgetSettingsMenuItem.lua`; `ui/widgets/CompactWidget.lua`; `ui/widgets/PartyStatusWidget.lua`; `ui/widgets/TargetWidget.lua`; `ui/widgets/TrustStatusWidget.lua`; `ui/widgets/Widget.lua`. Documentation: `INSTALL-CUMULATIVE.txt`, `TESTING.md`, `WORKFLOW.md`. These docs are not addon runtime components.

**Published artifact:** [`Trust-Cumulative-17.7.3-20261015.zip`](testing-packages/Trust-Cumulative-17.7.3-20261015.zip), published in test-branch commit `415850754ebb584175eb84f692747fe88d535f47`. ZIP **318,758 bytes**, 21 entries (18 live source/assets, `TESTING.md`, `WORKFLOW.md`, `INSTALL-CUMULATIVE.txt`). Uploaded Git blob SHA-1: `29977a2785a3972e3d808fe331a64b8c4b0fe172`; whole-file CRC32 `0xb855dd44`. The remote GitHub upload was fetched again and fully checked: ZIP EOCD, exact central and local headers, all 21 member CRC32 values, names and paths, complete manifest, and exact byte equality against the 18 pinned source files and both pinned documentation files. **All passed.** This is not an in-game smoke test. Because the archive embeds the build-time `TESTING.md`, that copy still lists CUM-01 as pending; this online ledger contains the later, verified result.

**Major cumulative patches:** compact Trust/Party/Target widgets with shared slot, book/crystal icons and animation candidates, command execution and autocomplete case folding, multi-client IPC reload guard, configurable widget/drag input refinements, menu CPU profiling behind `//trust menuperf on`, newly recorded paths defaulting to `auto_reverse = true`. Existing path files remain intact.

**Install:** Back up the **entire** existing `addons/trust` directory (including `data/`), close or unload Trust, extract the overlay into that same folder (the directory already containing `Trust.lua`), preserve hierarchy and allow replacement of the 15 modified live files. The three added live files are two PNGs and `ui/widgets/CompactWidget.lua`. The ZIP intentionally does not include the source installation's unchanged dependencies or any saved profile/settings/path files. Start with one character (prefer Cioara), then roll out the identical package to the companions. To restore prior behavior, use the backed-up folder; restore only the source files if intentionally keeping newer user data.

| Test | Expected | Status |
| --- | --- | --- |
| CUM-01 | ZIP local headers, central directory/EOCD, CRC32, manifest and uploaded artifact match source snapshot | **PASS — POST-UPLOAD STATIC / ARCHIVE VERIFICATION** |
| CUM-02 | One client loads; known prior case-insensitive commands and menu/UI interactions work | **PENDING IN-GAME** |
| CUM-03 | Crystal pulse and anchored target names work in actual active Trust state | **PENDING IN-GAME** |
| CUM-04 | Autocomplete works with mixed case; menu performance timings available only when enabled | **PENDING IN-GAME** |
| CUM-05 | Three companion clients load independently; no IPC reload race; independent character data unaffected | **PENDING IN-GAME** |
| CUM-06 | Existing recorded paths not changed; any newly recorded path defaults to reverse; path stop/clear semantics unchanged | **PENDING IN-GAME** |

**Compatibility limitation:** This is an overwrite-only overlay for Trust source based on the specified original snapshot. It cannot automatically remove obsolete files or guarantee compatibility with unrelated modified forks. Static ZIP integrity is not an in-game success claim. `main` remains unchanged by this delivery.

---

## Research audit — 2026-10-13: Gambit/condition capabilities for low-level characters

Source-only investigation during FFXI maintenance. [Read the complete Gambit capability audit](docs/GAMBIT-CAPABILITY-AUDIT-20261013.md) and its full 93-condition / 41-low-level-action / 50-battle-module inventories. **No game/automation code changed; no claim of successful live gambit testing.** Findings: 53 conditions are in the picker; 11 condition modules imported but unlisted; 29 modules neither imported in the main conditions include nor listed; the user-facing action chooser is much narrower than the underlying low-level action directory. Generic gambits are evaluated in priority order, usually on a 1-second role timer; missing OR/ally comparator editors and some condition serializers limit safe exposure. Current BLM, WHM, WAR and MNK default job gambits are notably oriented to higher-level play. Recommended order: read-only gambit diagnostics, beginner-level templates based on learned abilities and job roles, carefully selected condition exposure, then OR/priority composition. Existing path-follow recovery remains the subsequent project priority; party-wide profile aliases stay deferred.

---

## Packaging standard — cumulative testing overlays (adopted 2026-10-13)

**Decision:** All **future** Trust test ZIPs are cumulative over a single pinned original baseline, rather than depending on a sequence of old patch ZIPs. The baseline is original `main` commit `575bf583ef41e0018f05b922c6673ab89b54af95` (Trust 17.7.3). Git `main` itself is protected and remains last live-tested. Each ZIP is still an **overlay for an installed compatible Trust**; it is not a complete standalone copy of upstream Trust.

**Composition and compatibility**
1. Compare the selected testing-branch snapshot against that pinned baseline. Include **every added or modified live addon source and asset file** from the comparison, preserving exact addon-root paths (e.g. `Trust.lua`, `commands/`, `cylibs/`, `ui/`, `assets/`). At adoption time the comparison reports **18 live files**, including two new PNGs and `ui/widgets/CompactWidget.lua`. Do **not** assemble a package by simply layering previous ZIPs because those may be older or malformed.
2. Exclude earlier `testing-packages/` artifacts, generated logs, cache, and all untouched/private `data/`, `settings/`, `profiles/`, saved paths and user customization files. Include a short root `INSTALL-CUMULATIVE.txt` with the pinned baseline SHA, target testing commit SHA, exact file list, install and rollback guidance, and the link to this cumulative `TESTING.md`. This test ledger stays in the repo (avoid re-embedding a giant history file if it makes the ZIP fragile).
3. **Idempotent extraction:** The latest overlay can be applied once or repeatedly on a matching original or previously patched install. Replacing files with the same bytes has no new effect beyond normal reload. Never silently delete installed files, change user data, or assume extraction solves an older incompatible upstream installation.
4. **Deletions and migrations:** Overwrite-only ZIPs do not remove obsolete files; if an actual source deletion, rename, or settings migration becomes necessary, call it out explicitly and provide a separate, reversible migration/cleanup step. Do not auto-delete a user's files.
5. **Verification:** Re-fetch the uploaded GitHub artifact, verify ZIP local headers, central-directory/EOCD, complete manifest and each member's CRC32, and ensure contents match the testing-branch source snapshot. If the archive fails, **do not ship the link**; replace it and verify again. This confirms archive integrity, **not** live in-game correctness.
6. Install by backing up the addon folder, extracting the latest ZIP to the existing folder containing `Trust.lua`, preserving paths, then `//lua r trust` on one client before multiclient. Rollback should use the pre-install backup or a separately pinned previous cumulative version. **Never merge to main** until accepted in-game.

**Historical deliveries:** Earlier incremental C1/C2/C3/command/diagnostic ZIPs remain documented for provenance; they are not the new distribution format. Future fixes and features produce **one cumulative ZIP** each. File-level and commit-level granularity is retained for code review and regression isolation, not as a prerequisite install chain.

---

## Current testing batch — 2026-10-12: Case-insensitive command lookup and menu-open hitch diagnostics

**User live report:** The previous command dispatcher case-insensitivity works well; the book/compact icons look good. The crystal's Active animation and anchored target name have not yet been observed during live action and remain pending. Preserve this difference between confirmed and untested states.

### Autocomplete — case-insensitive lookup (candidate)

- **Source inspection:** `cylibs/ui/input/autocomplete/chat_auto_completer.lua` previously checked only lowercase `//trust` or `// trust` as raw substrings. Its `CommandTrie` stores exact characters as keys, so case-mismatched prefixes such as `//TRUST FOLL` or `//trust wIdGeT` do not match. This is separate from the command execution dispatch (already user-confirmed).
- **Small change:** Index and search trie nodes with lowercase lookup keys while storing each leaf's original command string for display. Recognize the case-insensitive `//TRUST` prefix only at start of the chat input, and pass the suffix in its original case to the trie. No change to command execution, profile names, path filenames, or existing capitalization in suggestions.
- **Source files:** `cylibs/ui/input/autocomplete/command_trie.lua` and `cylibs/ui/input/autocomplete/chat_auto_completer.lua`. Case folding is limited to prefix matching.
- **Patch:** [`testing-packages/Trust-Case-Insensitive-Lookup-20261012.zip`](testing-packages/Trust-Case-Insensitive-Lookup-20261012.zip). Requires previous command-dispatch patch; may be installed independently of the menu diagnostics. Root TESTING.md is the source of historical results.

| Lookup test | In-game expected | Status |
| --- | --- | --- |
| LOOKUP-01 | `//TRUST WID` suggests normal widget commands, preserving display case | **PENDING** |
| LOOKUP-02 | `//tRuSt fOlLoW`, `// TRUST SET auto`, and lowercase forms match the same set | **PENDING** |
| LOOKUP-03 | Names/values remain canonical in suggestion and selecting one inserts a valid command | **PENDING** |
| LOOKUP-04 | Unrelated chat lines containing `//trust` no longer show popup; no odd behavior with autocomplete when chat closes | **PENDING** |

### Menu hitch — evidence and opt-in CPU probe (candidate)

- **First-open source finding:** `ui/TrustHud.lua:getMainMenuItem()` lazily creates the root `MenuItem`, immediately runs `reloadJobMenuItems()` to build main/sub-job settings, and creates the full Commands menu. Job settings eagerly construct role menus and Gambits submenus. These allocations can generate a first-open CPU spike; **cause not proven without timings**.
- **Every-open source finding:** `TrustHud:toggleMenu()` calls `Menu:closeAll()` then `Menu:showMenu()`; the latter creates a new `MenuView` when the previous was destroyed, populates cells, sets up FFXI backgrounds/layout, presents it, and plays the menu sound. Even when the menu tree is cached, the view is rebuilt. This is a plausible repeat-open hitch, not confirmed as causal. `MenuCommands:handle_toggle_menu()` schedules menu opening after a 0.2-second coroutine delay; that delay alone is not the graphical stall.
- **No speculative optimization yet.** Instrument `TrustHud:toggleMenu()` with opt-in `os.clock()` phase timing for `close`, `build`, `show`, and total, noting first vs cached. Use `//trust menuperf on` to enable, `//trust menuperf off` to disable (or no argument to report status). Normal menu opens have no log and only a constant flag check. Timings represent Lua CPU time, not GPU presentation or render-frame duration; if a visible hitch persists with small numbers, follow-up renderer/frame diagnostics are needed.
- **Source files:** `commands/GeneralCommands.lua` and `ui/TrustHud.lua`. Does not change the menu's appearance, creation strategy, keybindings, or menu actions.
- **Patches (both required):** [`Trust-Menu-Profiler-Command-20261012.zip`](testing-packages/Trust-Menu-Profiler-Command-20261012.zip) registers the diagnostic command and [`Trust-Menu-Profiler-HUD-20261012.zip`](testing-packages/Trust-Menu-Profiler-HUD-20261012.zip) instruments menu opens. Both are independent of the autocomplete patch. Root TESTING.md is the source of historical results. The earlier combined profiler ZIP failed ZIP verification and is removed; do not install it.

| Menu test | In-game steps | Status |
| --- | --- | --- |
| MENU-01 | Enable `//trust menuperf on`, then close/reopen menu 3 times and copy the timings | **PENDING** |
| MENU-02 | Reload and measure first opening vs subsequent openings; compare if hitch only on first | **PENDING** |
| MENU-03 | Note whether hitch is limited to visually drawing menu, navigating job Settings/Gambits, or both | **PENDING** |
| MENU-04 | Disable probe; confirm old menu navigation, no timing logs, no unexpected cursor/focus issues | **PENDING** |

**Installation/rollback:** Each small ZIP contains its changed Lua files plus installation notes; the authoritative cumulative TESTING.md stays linked in the testing branch root. The originally uploaded ZIPs containing the long record **failed post-upload CRC validation and must not be used**; they are replaced with newly verified compact archives. Extract at Trust root after a backup, preserving the paths. Roll back lookup by restoring the two autocomplete files; roll back the CPU probe by restoring `commands/GeneralCommands.lua` and `ui/TrustHud.lua`. Install both small profiler ZIPs before testing `//trust menuperf on`. `main` stays unchanged.

**Archive verification (2026-10-12):** The uploaded autocomplete ZIP (`Trust-Case-Insensitive-Lookup-20261012.zip`) and two small diagnostic ZIPs (`Trust-Menu-Profiler-Command-20261012.zip`, `Trust-Menu-Profiler-HUD-20261012.zip`) were re-fetched from GitHub and passed per-entry CRC32, ZIP central-directory/end-record, and file-list checks. The earlier large malformed diagnostic archive was removed; the earlier large malformed lookup archive was overwritten. The new archives deliberately link to this authoritative cumulative `TESTING.md` instead of embedding it. **Package integrity is confirmed, but no new live tests have yet been reported.**

**Priority:** Measure the hitch before restructuring menu construction. Later project priorities remain the action/gambit capability audit and then path/follow recovery; party-wide aliases are deferred by agreement.

---

## Previous testing batch — 2026-10-12: C3 sprites and case-insensitive command dispatch

**Heading correction (2026-10-12):** ~~Current testing batch — 2026-10-12: C3 sprites and case-insensitive command dispatch~~. The source tests remain recorded below. User subsequently confirmed case-insensitive execution and the appearance of the basic compact icons; live Active crystal and Target-name behavior are still pending.

**Two separate change sets, each independently reversible.** Baseline: test branch `test/compact-trust-title-20261008`, including successful earlier IPC startup guard and C2 shared compact slot/edge alignment. `main` remains unmerged.

### C3 — Original book/crystal compact visual (SOURCE PATCHED, LIVE TEST PENDING)

- **User-supplied authentic sprites, 32×32 RGBA:** `55_menu-mapsg(2).png` (open book) committed byte-for-byte as `assets/icons/menu_mapsg_book.png`; `54_menu-maphp.png` (blue crystal) committed byte-for-byte as `assets/icons/menu_maphp_crystal.png`. SHA-1 Git blobs: `5ebcad212e9acdb7c6e724c1e827e9f66b120f2e` and `8d6707b60ab12849c14d419c5eb7ab0107925839`, checked against local uploaded PNGs. Existing hourglass remains `assets/icons/icon_timer.png`.
- **Visual states:** Trust Off = same faint 32px hourglass alpha 75; Idle = the book sprite alpha 185; Active = **same book underneath** plus crystal on a separate `ImageView` pulsing alpha 24–220. A restrained green halo remains active behind the sprite; the old filled tint is disabled. The period is **2.4 seconds** with a smooth sinusoidal opacity curve and updates at ~10 Hz.
- **Lifecycle:** `Timer.scheduledTimer(0.1)` is attached to TrustStatusWidget's existing dispose bag and **starts only in compact Active**, cancelling for Idle/Off/Full. The item background doesn't reload each animation frame, only on state transitions; image alpha itself is applied by `ImageView:layoutIfNeeded()`.
- **Party badge:** Show the small numeral in the slot's top-left only when the local party count is **2 or more**; when solo, show no numeral and no red glow. The target name still uses the existing Left/Right-aligned label on the lower sprite edge only when a target exists. Click remains inert, dragging moves one unified control.
- **C3 source changed:** `ui/widgets/TrustStatusWidget.lua` plus two new image assets. No changes to movement, combat, AutoEnable, state definitions, saved positions, Target/Party data trackers, or underlying path default.
- **C3 ZIP:** [`testing-packages/Trust-C3-Book-Crystal-20261012.zip`](testing-packages/Trust-C3-Book-Crystal-20261012.zip). Extract over the installed C2+edge shared-slot build, backup `ui/widgets/TrustStatusWidget.lua` first. Contains 1 Lua, two assets, this document and `INSTALL-C3.txt`.

| C3 test | In-game check | Expected | Result |
| --- | --- | --- | --- |
| C3-01 | Trust stopped | Faint hourglass (no book or crystal) | **PENDING** |
| C3-02 | Trust enabled and idle | Stable translucent book, no crystal | **PENDING** |
| C3-03 | Active main action followed by idle | Crystal fades smoothly above visible book and disappears when idle | **PENDING** |
| C3-04 | Toggle Full/Compact, zone, reload, multiple clients | No extra timer callbacks, stale overlays, crashes or sprite flicker | **PENDING** |
| C3-05 | Solo vs party of 2–6 | Number invisible solo, small upper-left number for 2–6 | **PENDING** |
| C3-06 | Acquire/clear targets, choose Layout Left/Right, drag | Name on correct edge; no duplicate or missing label, one drag surface | **PENDING** |

### CMD — Case-insensitive command words (SOURCE PATCHED, LIVE TEST PENDING)

- **Scope:** In `Trust.lua`, lowercase only the root command category (e.g. `WIDGET`, `FOLLOW`, `PROFILE`, `SET`). In `cylibs/trust/commands/trust_commands.lua`, case-insensitively match a **registered subcommand** (e.g. `STOP`, `CLEAR`, `CREATE`, `START`) and pass its canonical lowercase spelling to the original handler. Unknown first arguments to `default` handlers are **not modified**. Complete multiword registered command names can be matched case-insensitively, without rewriting arbitrary payloads. Full vararg count preserved.
- **Existing support discovered:** `cylibs/util/States.lua:get_state()` already searches state names case-insensitively, and `cylibs/util/Modes.lua:M:set()` already accepts list-mode values case-insensitively. Thus commands like `//trust SET autoengagemode off` should work through the existing mode code without extending scope.
- **Preserve case:** Do not modify player names, free-form item names, profile names being created, path filenames, message payloads or IPC forwarded commands. This batch **does not** implement fuzzy/case-insensitive filesystem path lookup or aliases for party-wide profile maps.
- **CMD source changed:** `Trust.lua`, `cylibs/trust/commands/trust_commands.lua`. No new commands, no change to underlying permission/menu restrictions, job actions, stored profiles or settings.
- **CMD ZIP:** [`testing-packages/Trust-Case-Insensitive-Commands-20261012.zip`](testing-packages/Trust-Case-Insensitive-Commands-20261012.zip). Extract over same baseline, backup both files first; includes this document and `INSTALL-COMMANDS.txt`.

| CMD test | Command and expectation | Result |
| --- | --- | --- |
| CMD-01 | `//trust STOP`, `//trust StArT`, `//trust WIDGET FULL`, `//trust widget COMPACT` work as lowercase | **PENDING** |
| CMD-02 | `//trust FOLLOW STOP`, `//trust follow START`, `//trust PROFILE CREATE ExampleCase` recognize subverb without mangling `ExampleCase` | **PENDING** |
| CMD-03 | `//trust SET autoengagemode off`, `//trust CYCLE AutoEngageMode` and mixed-case enum values behave like canonical settings | **PENDING** |
| CMD-04 | `//trust PATH save MySpecificPath` retains filename casing; `//trust sendall /echo MixedCase` retains forwarded text | **PENDING** |
| CMD-05 | Unknown verbs, menu-open restrictions, autocomplete, IPC messaging and all lower-case commands behave as before | **PENDING** |

**Installation/rollback:** Treat these as independent overlays. Back up the existing Trust folder, apply C3 and/or CMD ZIP(s) to the folder containing `Trust.lua`, preserving paths, reload one client before multiclient. To roll back C3, restore only `ui/widgets/TrustStatusWidget.lua` (unused new PNGs may remain). To roll back CMD, restore only `Trust.lua` and `cylibs/trust/commands/trust_commands.lua`. Keep your prior IPC reload guard.

**Next after C3 and CMD:** 5) inventory of existing action/gambit classes vs exposed menus; 6) safe diagnostics for stuck following/path replay. Party-wide profile aliases explicitly deferred by user.

---

## Previous testing batch — 2026-10-12: IPC follower lookup startup/reload guard

**Heading/status correction (2026-10-12):** ~~Current testing batch — 2026-10-12: IPC follower lookup startup/reload guard (candidate)~~. After installing the guard, the user reported Trust **loading smoothly across multiple clients**. This confirms multi-client startup/reload success at that time. Follow-target fallback during missing-mob IPC, low-resolution behavior and other regression checks remain pending. Keep the original failure report and diagnosis below.

- **User live failure:** Reloading two Trust instances after installing the new compact Target name alignment patch produces `cylibs/Cylibs-Windower-Events.lua:660: attempt to index field 'trust'`. Treat this as an observed runtime exception; no success has been reported yet.
- **Source-confirmed cause:** In the `MobUpdateMessage` IPC handler, if `windower.ffxi.get_mob_by_name()` returns `nil`, the code unconditionally calls `player.trust.main_job:role_with_type('follower')`. During startup/reload, `player = {}` precedes settings and job creation, so `player.trust` or `player.trust.main_job` can be absent while other clients publish IPC messages. The unsafe line is **identical on `main` and the testing branch before this patch**; it is not caused by the compact visual changes.
- **Smallest change:** `cylibs/Cylibs-Windower-Events.lua`: `local main_job = player and player.trust and player.trust.main_job`; `local follower = main_job and main_job:role_with_type("follower")`. Existing follow-target and position-change dispatch logic remains unchanged when roles exist. When they do not, only the optional unavailable-mob follower fallback is skipped until ready. No new logging or globals.
- **Code commit:** [`da9e69f3`](https://github.com/rerorriM-Mirrorer/trust/commit/da9e69f3231ea1444194bba8fbfd35edf38c9258) on `test/compact-trust-title-20261008`. The `main` branch remains unchanged.
- **Minimal patch ZIP:** [`testing-packages/Trust-IPC-Reload-Guard-20261012.zip`](testing-packages/Trust-IPC-Reload-Guard-20261012.zip) with only the changed Lua file, this cumulative TESTING.md and INSTALL-IPC-GUARD.txt. This is an overlay for the **existing** Trust install, not an addon distribution and not a replacement for the prior compact/edge patches.
- **Install:** Back up `cylibs/Cylibs-Windower-Events.lua` on each client. Unzip at Trust addon root, replacing only that code file, and `//lua r trust` on one client, then the next. With multiple instances running simultaneously, stagger reloads and repeat concurrent IPC as a regression test. Restore only this Lua file to roll back.
- **Static verification:** Guarded source code reviewed. No actual Windower 4/FFXI runtime test has been performed by the assistant. **Live test pending.**

| Test ID | Steps | Expected | Live status |
| --- | --- | --- | --- |
| IPC-01 | Reload Trust on one client while another is running and sending follow/position IPC updates. | No `attempt to index field 'trust'` during initialization. | **PENDING** |
| IPC-02 | Reload two Trust instances close together, including another active IPC sender. | Both initialize without a Lua error. | **USER CONFIRMED PARTIAL PASS:** Trust now loads smoothly across multiple clients after installing the guard. Exact simultaneous IPC conditions not separately instrumented. |
| IPC-03 | After full init, follow another player and observe position updates. | Normal follower fallback still works when game mob lookup returns nil. | **PENDING** |
| IPC-04 | Repeat startup on low-resolution client using latest compact Target patch. | Widgets continue to render and update without changing position/saved settings. | **PENDING** |

**Separate startup finding:** The local `ImportAction` invokes `require()` for bundled modules during boot, rather than downloading a remote automation engine. `check_version()` makes a delayed HTTPS manifest request to **check for updates only**. This is independent of the reported IPC exception.

---

## Previous testing batch — 2026-10-12: Compact target-name edge anchoring (candidate)

**Heading correction (2026-10-12):** ~~Current testing batch — 2026-10-12: Compact target-name edge anchoring (candidate)~~. The new IPC startup guard is an independent candidate; all prior Target alignment tests and observations are retained unchanged.

- **User observation:** The centered target name at the bottom edge of the shared 40×40 compact slot was visually unsatisfactory. Requested: **Left** widget-layout preset makes the target name begin at the lower **left edge of the 32×32 sprite**; **Right** preset makes the name end at the lower **right edge** of that sprite. The name is still drawn only when Trust has a target, and the entire compact assembly remains draggable.
- **Source adjustment:** `ui/widgets/TrustStatusWidget.lua` now places the name at x=4 (Left) or uses Windower `texts:right_justified(true)` and compensates for the screen-width coordinate origin to **end at x=36 (Right)**, relative to the 40px hitbox. This uses the native text renderer rather than estimating variable-width glyphs. The additional drag hitbox uses `texts:extents()` for actual rendered width, with a safe estimate as fallback. Both positions are relative to the original 32px artwork inset 4px inside the 40px field; visual verification on clients/fonts remains pending.
- **Layout picker wiring:** `ui/settings/menus/widgets/WidgetSettingsMenuItem.lua` calls `TrustStatusWidget:setCompactAlignment('Left'|'Right')` when the preset is confirmed, and the picker reflects the most recently chosen in-session value instead of always starting at Left. This does **not** change the positions of other widgets beyond existing layout behavior.
- **Initialization:** `ui/TrustWidgets.lua` calls `restoreCompactAlignmentFromPosition()` **after** WidgetManager restores the saved Trust widget X position. Since the existing Layout picker persists only widget X/Y, not a distinct Alignment key, a saved position on the left/right half of the current screen is used to infer the intended side after reload. Dragging does not automatically switch the anchor; explicitly selecting Left/Right does.
- **Files changed vs. preceding C2 ZIP:** `ui/widgets/TrustStatusWidget.lua`, `ui/TrustWidgets.lua`, `ui/settings/menus/widgets/WidgetSettingsMenuItem.lua`, and this cumulative `TESTING.md`. No sprite, path recorder, combat, gambit, or command dispatch modifications. The new book/crystal overlay scheme and hiding party numeral for solo were **discussed proposals, not coded as part of this batch**.
- **Other checks on 2026-10-12:** Previous source patches remain present: old Target rows suppressed in hosted compact mode (earlier duplicate-name issue), click-to-toggle removed, and new recorded paths use `auto_reverse=true`. These are source-confirmed; full multi-client regression and recorded-path replay tests remain pending.
- **Startup finding:** `Trust.lua:loaded()` schedules six actions through `loading/Trust-Init-Include.lua`: import `includes/*` via local `require`, load settings, language, globals, logger and theme. `ImportAction:perform()` schedules sequential `require` calls. Only after initialization does the addon create Trust role instances, widgets, commands, and event handlers. A **separate** delayed updater `check_version()` requests a manifest over HTTPS, checks version, and prints an advisory; it is not a remote code loader. Full startup behavior was inspected from source, not profiled live.
- **Build:** [`testing-packages/Trust-Target-Name-Edge-Alignment-20261012.zip`](testing-packages/Trust-Target-Name-Edge-Alignment-20261012.zip). Incremental patch for the preceding [C2 shared-slot ZIP](testing-packages/Trust-Shared-Compact-Slot-20261010.zip); no separate C1 install required if already on current combined+C2 build. Unmerged testing branch `test/compact-trust-title-20261008`. `main` is unchanged.

### Installation / live checks

Back up the addon and extract into the folder containing `Trust.lua`, overwriting the three specified Lua files while keeping the other C2 files and assets. Reload `//lua r trust`. For rollback, restore just the three files from the preceding C2 version and reload.

| ID | Steps | Expected | Status |
| --- | --- | --- | --- |
| C2-EDGE-01 | Set Widgets → Layout → Left and acquire/change a long Trust target | Name begins at the lower-left of the sprite (x=4), not centered; no extra window | **PENDING** |
| C2-EDGE-02 | Set Widgets → Layout → Right and acquire/change targets | Name **ends** at sprite lower-right (x=36) and visually grows leftward; no screen-edge clipping | **PENDING** |
| C2-EDGE-03 | Drag the shared compact control; click without movement; change target | All layers move as one; clicks don't expand; single name updates without duplicated HP or ghost text | **PENDING** |
| C2-EDGE-04 | Reload on saved right-hand layout and reopen layout picker | Right-hand anchor recovered from saved X; picker displays Right; no unintended repositioning | **PENDING** |
| C2-EDGE-05 | Switch Full ↔ Compact with commands; test small/high resolutions and multiclient | Original Full widget contents still work and compact has no extra independent Party/Target window | **PENDING** |

**Known uncertainty:** Right-side text uses Windower's native right justification, but has not yet been visually tested. The old preset doesn't retain a durable separate `Alignment` setting; the saved X position infers the side on reload. Treat any font-specific discrepancy or nonstandard screen placement as a test result; do not silently mark it passed.

---

## Previous testing batch — 2026-10-10: Shared single-slot compact control (candidate)

**Heading correction (2026-10-12):** ~~Current testing batch — 2026-10-10: Shared single-slot compact control (candidate)~~. This layout remains the base; only the target-name alignment is superseded. Prior C2 observations and pending tests below are historical, not erased.

- **User layout decision (2026-10-09 evening):** Replace the three independently positioned compact widgets with **one overlapping, draggable display**. Party numeral stays **small at upper-left** of a single 32×32 asset within a 40×40 hitbox; target name uses Trust's actual yellow bold italic Arial 9pt styling **centered on the lower edge of the same slot (not underneath)**. Target name visible only when Trust's party target exists.
- **Trust state visual:** Stopped/Off = original hourglass sprite with **very low alpha**; enabled and no active main-queue action = original `item_slot_background.png` with partial opacity; active main-queue action = same partially translucent item slot with modest green tint and halo. The number remains legible in the upper-left; status is *not* inferred from follower movement alone. No new PNG files.
- **Source design:** `ui/widgets/TrustStatusWidget.lua` owns the sprite, count text, target text and all compact dragging. `ui/widgets/PartyStatusWidget.lua` continues local-party counting but relays updates to Trust, and `ui/widgets/TargetWidget.lua` continues target/debuff tracking but relays name changes. Their **standalone compact views are hidden while hosted**. `ui/TrustWidgets.lua` wires the host on creation; previously stored positions for Party and Target remain available in Full mode but no longer affect the compact group.
- **Interaction change:** A mouse click without dragging must do **nothing**; clicking a title must not switch these three widgets between compact and full. The existing explicit commands `//trust widget full`, `compact`, `toggle` (and scoped variants) remain. Shared compact pointer capture and draggable target-name overflow still belong to Trust only.
- **Rendering:** Trust's compact slot is still 40×40 with 32×32 artwork inset by 4px. The party numeral is intentionally toward the **top-left**, not centered. Name anchors around y=25 in the same 40px box, roughly centered using existing 9px bold italic style, and may slightly overhang horizontally while remaining in Trust's click/drag region. No separate target border, no compact HP/HPP, no debuff icons in this newer compact representation.
- **Files changed vs. previous combined ZIP:** `ui/TrustWidgets.lua`, `ui/widgets/TrustStatusWidget.lua`, `ui/widgets/PartyStatusWidget.lua`, `ui/widgets/TargetWidget.lua`, `ui/widgets/CompactWidget.lua`, and `ui/widgets/Widget.lua` (small optional title-toggle guard; other widgets retain defaults). No database schema, art, combat, or path-recorder behavior changes.
- **Preserved behavior:** Three original Full widget views, player party count and Trust party-target tracking; earlier path `auto_reverse = true` default remains on this branch. Original detailed target debuff rendering is still available in Full mode.
- **Branch:** [`test/compact-trust-title-20261008`](https://github.com/rerorriM-Mirrorer/trust/tree/test/compact-trust-title-20261008). `main` stays last live-tested. This is a **new candidate**, not proof of live success.
- **Proposed drop-in overlay:** [`testing-packages/Trust-Shared-Compact-Slot-20261010.zip`](testing-packages/Trust-Shared-Compact-Slot-20261010.zip), layered over the prior `Trust-Combined-Patches-20261009.zip` installation. Contains the six updated code files, this TESTING.md and a short readme.

### Test instructions — all pending

1. Back up the installed Trust addon before replacing the **six** changed Lua files; install only on one character/client first. Keep existing assets and prior combined base files, and run `//lua r trust`.
2. Check Off, Idle and Active in actual gameplay: faint hourglass Off; semi-transparent slot Idle; green-tinted slot Active. Verify the number is small and top-left (including Off), and correctly reflects local party size after changes.
3. Acquire/clear a Trust party target: name appears **across the slot's bottom edge**, not below; no additional Target strip/window appears in compact mode. Test long names and fresh target changes; no duplicate name or residual HP text. The name should vanish on target clear.
4. Press and release on the slot **without moving**: no expansion or UI mode changes. Drag from the slot and then from any overhanging part of the visible name, release and reload: all three layers move together and position is saved once. Test near screen edges / low resolution.
5. `//trust widget full` restores all three independent detailed widgets and `//trust widget compact` restores one shared control. Test `//trust widget full target` separately and ensure no duplicated hosted name.
6. Test Trust menu clicks, other widgets, and combat actions. Compact drag routing must not intercept menu/command overlay clicks.
7. Existing **known unresolved issue**: saved positions may put widgets off-screen on some client resolutions; Widgets → Layout → Right was a user-confirmed workaround, **not a fix**.

| Test | Expected | Observed |
| --- | --- | --- |
| C2-01 | One shared 40×40 compact control; no extra Party/Target compact windows | **PENDING** |
| C2-02 | Off hourglass faint; Idle slot translucent; Active slot visibly green and still translucent | **PENDING** |
| C2-03 | Correct upper-left party count through party changes | **PENDING** |
| C2-04 | Single name centered along bottom only when party target exists; clear removes it | **PENDING** |
| C2-05 | Click alone never changes widget mode; drag saves unified position | **PENDING** |
| C2-06 | Full/compact commands restore detailed Full views and hosted compact | **PENDING** |
| C2-07 | Resolution, multi-client, menu and ghost-text regression checks | **PENDING** |

**Rollback:** Restore the six replaced files from the previous Combined-Patches ZIP or a local backup. Do not restore the entire addon settings database unless needed. Reload Trust and verify old layout. This patch is not merged to main.

---

## Previous testing batch — 2026-10-09: Combined Trust installation for Frank's PC (candidate)

**Heading correction (2026-10-10):** ~~Current testing batch — 2026-10-09: Combined Trust installation for Frank's PC (candidate)~~. The existing combined ZIP remains a pinned code snapshot for the earlier visual design; this test begins a newer, reversible compact overlay design. Preserve all earlier observations and bugs.

- **User requested a single drop-in ZIP** combining all source patches so far rather than applying individual historical overlays in order. **Source baseline:** `main` commit `575bf583ef41e0018f05b922c6673ab89b54af95`; current testing branch `test/compact-trust-title-20261008`; do not merge into `main` before live acceptance.
- **Archive:** [`testing-packages/Trust-Combined-Patches-20261009.zip`](testing-packages/Trust-Combined-Patches-20261009.zip). Complete incremental addon-source patch: exactly eight changed/new Lua files, root `TESTING.md`, and a short `INSTALL-COMBINED.txt` describing installation/rollback. **Not a complete Trust addon installation.** No old package ZIPs or duplicate paths inside.
- **Included changes:** `Trust.lua` (widget command enabled while menus open); `commands/GeneralCommands.lua` (full/compact/toggle all/one); `cylibs/paths/path_recorder.lua` (`auto_reverse=true` on *new recordings only*); `cylibs/ui/input/mouse.lua` (compact drag capture); `ui/widgets/CompactWidget.lua` (new, required); `ui/widgets/TrustStatusWidget.lua` (32px gold hourglass in 40px compact field, blue Idle, green Active, dimmed Off); `ui/widgets/PartyStatusWidget.lua` (32px item-slot with local party count); `ui/widgets/TargetWidget.lua` (264×24 white-outline single row, target name + existing seven debuff slots, no compact HP/distance).
- **Art:** Requires existing addon assets `assets/icons/icon_timer.png` and `assets/backgrounds/item_slot_background.png`, which already exist in this repo and were NOT modified by these patches.
- **Scope/compatibility:** This batch is intended for a compatible copy of the same Trust fork. Installing it over an unknown/different fork or outdated Trust version can cause missing module/API errors. Check addon baseline, back up the ENTIRE existing Trust folder, and do a one-client smoke test first.
- **Archive validation (2026-10-09):** Generated a 10-entry ZIP (eight Lua files, this TESTING.md and INSTALL-COMBINED.txt), inspected the uploaded archive, verified every member's CRC32, central directory/end record, and that the eight Lua paths match **all** Lua changes relative to main. This is an archive integrity check, **not a live FFXI test**.
- **Live status:** User confirmed smaller appearance, excellent right-aligned icon layout after manually selecting Menu Layout Right, and attractive blue/green hourglass fields. Original load placed icons completely off-screen, compact dragging was difficult, and original Target compact showed duplicate name and HP/HPP: these were **real failures**, not erased by later unverified candidate fixes. Later mouse-capture and Target row changes, and the new reverse default, still await in-game verification.
- **Docs rule:** Earlier C0/C1 test results and pending items remain in this file. The combined archive references the current cumulative testing record; it is not evidence that any pending behavior now works.

### Installing combined batch — Frank's PC

1. Confirm the target folder contains a compatible Trust install with `Trust.lua`, `commands/`, `cylibs/`, `ui/`, `assets/`. Back it up as a whole before overwriting files. Do not delete/replace settings, character profiles or existing saved paths.
2. Extract the ZIP **into the addon root**, not a nested `Trust-Combined-Patches` folder. Allow overwriting eight existing/new Lua source paths; preserve all unlisted addon files.
3. Run `//lua r trust`. If the addon will not load, restore the backup and collect the error message. If it loads, select Widgets → Layout → Right if icons appear out of view; this was a previously reported workaround, not a verified permanent fix.
4. Verify `//trust widget full`, `//trust widget compact`, and `//trust widget full target`. Check click/drag and save/reload of each widget; check target name is singular, no compact HP text, and debuff icons appear to the right. Test the Off/Idle/Active status change and changing party count.
5. Save a **new** harmless path and inspect its serialized `auto_reverse = true` before experimenting with replay. Confirm an older saved path retains its existing setting. Try only in a safe area.
6. Record resolution, character and observations. Do not proceed to all clients or merge `main` until smoke tests pass.

### Combined-batch validation status

| Test | Expected | Status |
| --- | --- | --- |
| CB-01 | Package contains eight source Lua files in correct paths plus TESTING.md and installation notes; no unrelated files | **PACKAGE VERIFIED:** 10 entries; 8 Lua files matched branch diff, all file CRC32 values passed, ZIP headers/directory verified. Live install still pending. |
| CB-02 | Loads/reloads without Lua runtime errors on Frank's PC | **PENDING** |
| CB-03 | Icons align, click, drag and persist after reload | **PENDING**; prior placement/drag issues observed |
| CB-04 | Compact Target outlined single row with one name and debuffs, no HP/HPP | **PENDING**; prior duplicate/HP issue observed |
| CB-05 | Old Full widget functionality remains available | **PENDING** |
| CB-06 | New recordings default reverse, old path files unaffected | **PENDING** |
| CB-07 | Multi-client and low/high resolution regression | **PENDING** |

---

## Previous testing batch — 2026-10-08: C1 Target compact outlined row fix (candidate)

**Heading correction (2026-10-09):** ~~Current testing batch — 2026-10-08: C1 Target compact outlined row fix (candidate)~~. Superseded by combined-installation testing batch below; target-only test status remains pending and its details are preserved.

### New path-recorder default — 2026-10-09 (SOURCE COMMITTED, LIVE TEST PENDING)

- **User request:** Make newly recorded paths save `auto_reverse = true` by default; user also tried editing a local copy but requested that we commit the fix upstream in their fork.
- **Code commit:** [`e28d6a37`](https://github.com/rerorriM-Mirrorer/trust/commit/e28d6a37cc47152565c7f302b2d5e143f68d48a3) on `test/compact-trust-title-20261008`. Only `cylibs/paths/path_recorder.lua` modified for this behavior: `Path.new(zone, actions, true, 0)` instead of `false`, plus explanatory comments.
- **Scope:** This changes the default only for future files saved by PathRecorder; it does **not** rewrite previously saved paths or change `Path.from_file`, `Path.new`, the replay menus, or `reverse_delay` (still zero).
- **Path-related follow-up discussed earlier, not part of this patch:** Source-observed stuck-path behavior, bounded recovery diagnostics, possible safe detours. Do not conflate with `auto_reverse`, which only reverses a completed path.
- **Test PATH-01:** Back up existing paths, record and save a short new path, read its generated `.lua` to check `auto_reverse = true`; play it somewhere safe to confirm it retraces at the end. **PENDING.**
- **Test PATH-02:** Load a previously saved path with `auto_reverse = false` and confirm it stays false. **PENDING.**
- **Test PATH-03:** Compare the manual replay once/repeat behaviors against the previous addon version; defaults must not force an unrelated replay command. **PENDING.**
- **Rollback:** Restore just `cylibs/paths/path_recorder.lua` from your prepatch backup. The `main` branch is untouched.



- **Branch:** [`test/compact-trust-title-20261008`](https://github.com/rerorriM-Mirrorer/trust/tree/test/compact-trust-title-20261008). Unmerged; `main` remains the last live-tested baseline.
- **USER LIVE FAILURE:** Compact Target name appears doubled, and unwanted HP/HPP and distance text from the original widget remains visible. The transparent, vertically stacked Target name/debuff design does not meet the requested presentation.
- **USER REQUEST:** A single **white-outlined rectangular field** with no filled background: exactly one Target name and its debuff icons **to the right on the same row**. Keep the field draggable, preserve Full mode and prior Trust/Party icon successes.
- **SOURCE DIAGNOSIS:** Original FFXI rows use independent Windower `texts` renderers. The generic compact view hides the content parent *after* reflow, leaving some separately rendered full-view text in place. Target had a second compact name cell, causing apparent duplication. This diagnosis matches the reported symptoms; the proposed fix is not yet verified live.
- **C1 Target-only patch:** `ui/widgets/TargetWidget.lua` changes the compact hitbox to **264×24**; draws a transparent four-line **1px white outline**; places a 120px-wide name beginning at (8,3) and the existing seven debuff slots starting at (140,5), arranged horizontally. The compact name is truncated to 15 characters if needed; Full mode retains original text and HP/distance info. Explicitly suppresses all four old Full rows (including external text renderers) during compact redraws and restores those rows on Full.
- **Scope:** One modified Lua file, **no changed assets, no changes to Trust's blue/green hourglass, Party number, mouse dispatcher, combat, or underlying target/debuff tracking.** The 7-icon limitation remains for now.
- **Static review:** Source assertions for row geometry, four white border edges, Full-mode retention, hidden old cells and drag offset restoration passed; a structural delimiter check passed. **Not a Lua 5.1 parse or in-game render test.**
- **User-facing overlay:** [`testing-packages/Trust-C1-Target-Row-Fix.zip`](testing-packages/Trust-C1-Target-Row-Fix.zip), containing `ui/widgets/TargetWidget.lua` and a copy of this `TESTING.md`. This ZIP is an **incremental overlay** on the previous C1 installation, not a fresh-install replacement.

### Installation and rollback

1. Back up your current `ui/widgets/TargetWidget.lua`. Leave the five other compact-related Lua files and the C1 mouse drag fix installed.
2. Extract `Trust-C1-Target-Row-Fix.zip` directly into the Trust addon root, preserving `ui/widgets/`; replace the existing Target widget file.
3. Run `//lua r trust`. If there is a Lua error or display regression, restore your original `ui/widgets/TargetWidget.lua`, then reload Trust.
4. For Full/Compact comparison use `//trust widget full target` and `//trust widget compact target`. No changes are intended for `//trust widget full party` or `full trust`.

### Target-specific live checks — ALL PENDING

| Test | Action | Expected | Actual |
| --- | --- | --- | --- |
| C1-TARGET-01 | Acquire a Trust party target with no tracked debuffs. | Exactly one visible name within 1px white outlined 264×24 rectangle; no HP/HPP, distance, action text, title, filled background or duplicate name. | **PENDING** |
| C1-TARGET-02 | Inflict and remove 1–7 tracked debuffs. | Debuffs appear **on same row to the right** of name; no wraps or stale icons. | **PENDING** |
| C1-TARGET-03 | Change/clear Trust's party target and target again. | Correct name; old icons and text fully vanish on switch/clear, no ghost text. | **PENDING** |
| C1-TARGET-04 | Click-drag the outlined field across the screen, including past its original bounds. | Outline, one name and debuffs move together without changing compact mode; release saves position. | **PENDING** |
| C1-TARGET-05 | Switch to Full Target then back to Compact Target. | The old full view retains HP/HPP, distance, action, information and debuffs; Compact hides them again. | **PENDING** |
| C1-TARGET-06 | Observe while skills/target info update rapidly; reload and change resolution. | No original row reappears, no duplicate or clip; saved position remains visible if in bounds. | **PENDING** |
| C1-TARGET-07 | Look at Trust and Party icons before and after patch. | Blue/green hourglass and party slot unchanged. | **PENDING** |

**Outstanding:** User-confirmed prior failures must remain recorded as failures of the **previous** C1 build until C1-TARGET tests pass. Drag reliability and initial off-screen placement are separate unresolved C1 issues.

---

## Previous testing batch — 2026-10-08: C1 three-widget compact layout (candidate)

**Heading correction (2026-10-08):** ~~Current testing batch — 2026-10-08: C1 three-widget compact layout (candidate)~~. The underlying artwork and two other widgets remain in the last C1 installation; Target compact presentation is under a focused replacement test below. All original observations, delivery notes, and pending tests remain retained.

- **Branch:** [`test/compact-trust-title-20261008`](https://github.com/rerorriM-Mirrorer/trust/tree/test/compact-trust-title-20261008); **unmerged**, keep `main` as last live-tested.
- **User-supplied assets (2026-10-08):** exact 32×32 gold hourglass `icon_timer.png` and gray `item_slot_background.png`, byte-for-byte confirmed as the existing repo assets by their Git blob hashes (`50a7568c…` and `9313124d…`). The same assets already exist; no icon image files need copying or replacing. Earlier assistant illustrative search result was **not** the real timer sprite.
- **Change C1a:** Trust status in compact view is a 40×40 timer sprite with translucent blue square halo for **Idle**, green for **Active**, and a dimmed hourglass without a halo for **Off**. It is a visual placeholder, not a claim that Trust exposes an exhaustive three-state API. **Off wins over stale action queue events; Active represents a running main-queue action (not follower locomotion alone).**
- **Change C1b:** Party in compact view is a 32×32 existing item-slot background with a numeral for actual members in local FFXI party `p0`–`p5` (including player and summoned alter egos). It is **not** the number of simultaneous Trust-addon multibox clients or everyone in the alliance.
- **Change C1c:** Target in compact view is a **transparent draggable 148×38 hitbox** showing Trust's party-target name and its existing tracked debuff icons. No HP/distance/action text, window background, title, or border. Existing seven-icon cap stays unchanged in this batch; >7 remains a later proposal.
- **Shared interaction:** Each compact view can be clicked to return **only that widget** to Full; drag >3px and release should save position with existing WidgetManager. `//trust widget full|compact|toggle [all|trust|party|target]` manages all three (defaults to all). An all-widget toggle aligns states according to Trust's current mode. The command is permitted while Trust's menu is open, with other menu restrictions unchanged.
- **Drop-in test package (2026-10-08):** [`testing-packages/Trust-CompactWidgets-C1-drop-in.zip`](testing-packages/Trust-CompactWidgets-C1-drop-in.zip), generated from the branch's six Lua source files at code snapshot `13c66c3b9c1a8b8f7a0d549c8440c3ddf8651e50`. The archive has **no enclosing folder**, so extract directly into the existing Trust addon root. ZIP contains only required six Lua files; the new `ui/widgets/CompactWidget.lua` is mandatory. The source tree's root `TESTING.md` remains the test reference, omitted from the minimal user-requested code-only ZIP by exception. Exact ZIP contents validated after upload: six entries; no extra paths. **No runtime test implied.**
- **Changed source from `main`:** `Trust.lua`, `commands/GeneralCommands.lua`, `ui/widgets/CompactWidget.lua` (new), `ui/widgets/TrustStatusWidget.lua`, `ui/widgets/PartyStatusWidget.lua`, `ui/widgets/TargetWidget.lua`. `TESTING.md` records test instructions. No EnemyBar2 or automation behavior changes.
- **Source-check status:** Read source and reviewed target/party update events, icon state priority, drag route and overlay offsets. **Not yet demonstrated in Windower; no live C1 result and no FFXI smoke test.** Do not mark implementation as working until tested.

### Installation / rollback

1. Confirm your installed Trust matches this fork's baseline. Back up **all five existing Lua files**: `Trust.lua`, `commands/GeneralCommands.lua`, `ui/widgets/TrustStatusWidget.lua`, `ui/widgets/PartyStatusWidget.lua`, `ui/widgets/TargetWidget.lua`.
2. Obtain the current testing branch's versions of these files **and new** `ui/widgets/CompactWidget.lua`. Use the six Lua files together; the shared new module is required. The two original PNG assets are already in the source tree.
3. Reload with `//lua r trust`. To restore original-sized widget presentations without reverting files: `//trust widget full`. If addon load or input fails, restore the backed-up files, remove only the newly added `CompactWidget.lua`, then reload. Keep a screenshot/log of any error.
4. On live success, test again on multiple clients; do not install on all six simultaneously before single-client smoke passes.

### C1 mouse drag recovery — 2026-10-08 (UNTESTED PATCH)

- **USER LIVE OBSERVATION:** "Having trouble dragging icons." This follows the separate live reports that the three compact designs look excellent, the hourglass's blue and green fields look good, and the **Layout Right** preset restores initially off-screen icons. The exact drag failure mode (no movement, jump, drop/collapse, etc.) has not yet been specified. Do not claim pointer fix success without user verification.
- **SOURCE DIAGNOSIS / HYPOTHESIS:** `cylibs/ui/input/mouse.lua` routes input recursively through other views each event. This can interfere with tiny compact hitboxes and pointer continuation; source review suggests a targeted pointer capture, but does not establish that this is the only cause.
- **C1-DRAG-01 candidate:** On left click of a visible compact Trust/Party/Target widget, capture that widget as the drag receiver; route mouse movement and release directly to it, including when the cursor leaves its icon. Do not intercept non-compact widget events or clicks while a menu/command overlay is open. Release the capture when the left button is released.
- **New file to replace:** `cylibs/ui/input/mouse.lua` ONLY. The previous six-file C1 package remains the baseline. Make a backup before replacing. **No changes to artwork, compact sizes, position data schema, automation, or main.**
- **C1-drag delivery:** [`testing-packages/Trust-C1-Drag-Fix.zip`](testing-packages/Trust-C1-Drag-Fix.zip) is a *follow-up overlay* for users already running the six-file C1 build. Extract into the Trust addon root; it contains just the updated `cylibs/ui/input/mouse.lua` plus this root `TESTING.md`. Do not substitute it for the original six-file package.
- **Preliminary check:** Source reviewed for captured pointer lifecycle, compact-only hit test and menu bypass; **full Windower game test PENDING**.

| ID | Test steps | Expected | Actual |
| --- | --- | --- | --- |
| C1-DRAG-01 | Close Trust's menu, press and hold the blue hourglass, move 50px, release. | Smooth drag; hourglass remains compact; "Widget settings saved." appears once on release. | **PENDING** |
| C1-DRAG-02 | Repeat on the Party count slot. | Slot and numeral move together without expanding. | **PENDING** |
| C1-DRAG-03 | Repeat on visible Target name/debuff strip, dragging beyond its 148px invisible bounds. | Name and debuff row move together, even after pointer leaves strip. | **PENDING** |
| C1-DRAG-04 | Short-click each widget without movement, then `//trust widget compact`. | Click expands; command returns to compact; no drag on short click. | **PENDING** |
| C1-DRAG-05 | Reload Trust after placing the icons and retest on small resolution. | Saved positions restore visibly; no unexpected jumps or off-screen regressions. | **PENDING** |
| C1-DRAG-06 | Open Trust menu or command picker and interact normally. | Menu/command interactions are not stolen by compact icons. | **PENDING** |

**Rollback:** Restore original `cylibs/ui/input/mouse.lua` from the last good addon backup or from the previous C1 ZIP snapshot, then `//lua r trust`. The original full/compact commands and appearance remain available.

---

### Live FFXI test record (C1 — PARTIAL USER OBSERVATIONS)

**Status correction (2026-10-08):** ~~C1 — ALL PENDING~~. The user has now tested the drop-in in FFXI and reported a positive compact layout appearance after repositioning. Click/drag, Off/Idle/Active transitions, party-count accuracy, target-debuff accuracy, menu commands, persistence, multiple clients and resolutions have **not yet been explicitly confirmed**.

**User-confirmed color check (2026-10-08):** Both the blue and green hourglass fields look good in actual gameplay. This verifies their appearance, but not every state transition or Off behavior.

**User live observation — 2026-10-08, C1 package:** "LOOKS AMAZING SO FAR." On opening the addon, the widgets/icons initially appeared shifted completely off-screen; using Trust's in-game menu to select **Menu Layout Right** brought the compact icons back into sight, neatly aligned along the right. This is a **successful visual workaround** but an unresolved initial-placement/repositioning defect. The resolution, number of clients, precise prior coordinates, and cause are not yet known. Do not attribute it to an old saved position or the compact renderer without evidence.

**Additional live observation — 2026-10-08 (C1):** User reports that the blue and green fields on the timer/hourglass look good in FFXI. **Visual appearance PASS (user-observed)** for the two colors. Automatic state transitions, correct queue mapping and Off-state appearance still need separate tests.

**Follow-up diagnostic:** If convenient, note whether the icons remain visible and aligned after `//lua r trust` or changing resolution. Check saved widget X/Y, screen bounds, and layout presets only after capturing reproduction details; ensure menu placement does not mask an off-screen hitbox.



| Test ID | Procedure | Expected result | Actual |
| --- | --- | --- | --- |
| C1-01 | Load on one low-resolution client. | 40×40 hourglass, 32×32 party item slot, transparent Target strip only when a Trust party target exists. | ~~PENDING~~ **PARTIAL USER OBSERVATION:** Compact icons look excellent and align at right after selecting *Menu Layout Right*, but startup positions were completely off-screen. Exact sizes, resolution and target behavior not verified. |
| C1-02 | `//trust stop`, `//trust start`, run an actual queued action, then let action end. | Off dimmed/unlit, Idle blue, Active green, back to Idle. Following alone may remain Idle. | **PARTIAL USER OBSERVATION:** Blue and green fields look good. Automatic Idle/Active transitions, Off rendering and mapping remain **PENDING**. |
| C1-03 | Solo and then party with 2–6 members; add/remove an alter ego or player. | Numeric local party count updates, including player. | **PENDING** |
| C1-04 | Set a Trust party target with no debuffs, then with one/multiple, then change/clear it. | Correct name and only tracked debuff icons; no stale icon/name or invisible retained hitbox. | **PENDING** |
| C1-05 | Short-click each compact widget separately. | Only clicked widget expands; `//trust widget compact` restores all three. | **PENDING** |
| C1-06 | Drag each icon/strip at least 20px, release, and reload. | Moves without expanding; internal sprite/text/icon spacing preserved; position saves. | **PENDING** |
| C1-07 | `//trust widget full`, `compact`, `toggle`; try `full target` and `compact party`. | All/full and individual commands work, and original Full controls still work. | **PENDING** |
| C1-08 | Change targets, action queue state, party composition while compact. | Compact overlays remain visible, no old body/borders popping into view, no gameplay stalls. | **PENDING** |
| C1-09 | Repeat on larger resolution and 2+ clients. | No misaligned pointer targets, repeated drawings or overlap; other addons unaffected. | **PENDING** |

### New placement issue identified (2026-10-08)

- **C1-POS-01 — USER OBSERVATION:** Immediately after addon load, compact widget positions were outside the viewable area. Preset **Menu Layout Right** repositioned them into a good-looking right-side arrangement. Treat placement as a remaining bug despite visual success.
- **Next test:** Reload using the right-side preset and check whether the widgets remain visible. If they leave the screen again, capture resolution, widget positions and whether previously saved positions predate the compact dimensions. Do not overwrite existing position settings automatically before establishing causation.
- **Design option (not implemented):** On compact-size transitions and first placement, clamp positions to reachable screen bounds or offer a one-command reset/center/preset recovery. Preserve intentional offscreen placement only if user preference explicitly calls for it.

### Known caveats to verify, not silent assumptions

- Glow is intentionally two translucent **square** halo layers behind Trust's original gold hourglass, not an externally generated smooth blur. Adjust softness after screenshots.
- Target name/debuff strip is transparent; the **rectangle is the invisible 148×38 mouse hitbox**. It only appears when Trust has a target.
- The target still tracks at most seven debuff IDs, and its source is the party target, **not necessarily the client's selected target**.
- Full mode remains accessible but is **not yet saved across reload**. All three start compact after reload. The compact mode does not repair inaccurate full-view job/level values.
- The status may remain Idle while a follower is moving, because follower movement uses a separate queue.
- All 32×32 assets are existing repo copies; there are **no new PNG dependencies or sprite-file installation requirements**.

---

## Previous testing batch — 2026-10-08: C0 iteration 2, compact click/drag recovery

**Heading correction (2026-10-08):** ~~Current testing batch — 2026-10-08: C0 iteration 2, compact click/drag recovery~~. Superseded as current by the three-widget visual experiment below; C0 user failures, repairs, and instructions are retained as historical reference.

- **Branch:** [`test/compact-trust-title-20261008`](https://github.com/rerorriM-Mirrorer/trust/tree/test/compact-trust-title-20261008). `main` remains last trusted live-tested code.
- **Code commits:** [`831b1fc3`](https://github.com/rerorriM-Mirrorer/trust/commit/831b1fc3647d8152c1aee96077a367d6777db939) (compact click/drag), [`122564e9`](https://github.com/rerorriM-Mirrorer/trust/commit/122564e973130432f2b36cb7053a00947ece1151) (commands), [`3da6873c`](https://github.com/rerorriM-Mirrorer/trust/commit/3da6873cb215398f279683aba0210f0e18e156c3) (menu command exception).
- **Changed files:** `ui/widgets/TrustStatusWidget.lua`, `commands/GeneralCommands.lua`, `Trust.lua`, and this `TESTING.md` (documentation only). No Party/Target/EnemyBar2 or automation-behavior changes.
- **USER LIVE REPORT on C0 iteration 1:** Compact footprint is noticeably improved and liked; **click did not expand**, **dragging was difficult/nonfunctional**. Resolution, input method and screenshots were not supplied. Preserve as failed tests; do not claim iteration 1 passed interactive tests.
- **SOURCE-CONFIRMED issue:** Base `Widget:onMouseEvent` starts a drag only when `isExpanded()` is true. Compact mode inherited that restriction; the original title click was not a safe sole recovery method. `//trust menu` opens Trust's menu but **does not expand** the widget.
- **Current candidate fix:** Custom compact `hitTest` and `onMouseEvent` distinguish click vs movement beyond 3 pixels, allow dragging the title tab, save position on release, and expand on short click. Full mode keeps the upstream mouse code. Add `//trust widget full`, `//trust widget compact`, `//trust widget toggle` (or `//trust widget`), permitted even while the menu is open.
- **Live status:** **PENDING.** Do not report runtime success until the user tests the revised files. No changes to the originally desired small 104×14 default.

### Install / rollback

1. Back up these **three** installed source files: `Trust.lua`, `commands/GeneralCommands.lua`, and `ui/widgets/TrustStatusWidget.lua`. Check that the installed Trust matches this repository's base before replacing source; this is a candidate fork branch, not a public release.
2. Replace all three using the files from the **same branch revision**. Reload with `//lua r trust`. If something breaks, restore all backups, then reload again.
3. The full display can now be requested with `//trust widget full`; return to the small tab with `//trust widget compact`. The regular `//trust menu` still opens the settings menu.

### Test plan (all new results PENDING)

1. **C0-7 command escape:** Run `//trust widget full`, `//trust widget compact`, `//trust widget toggle` and `//trust widget`. Verify reliable size changes, no automation state changes, and a clear usage error on invalid arguments.
2. **C0-8 compact short click:** Click tab once without moving; verify Full returns without double-click or focus anomalies. To recover if click fails, use `//trust widget full` and capture the result.
3. **C0-9 compact drag:** Hold on the tab, drag at least 20 pixels, release. Check that it moved rather than expanded; reload to confirm position was saved.
4. **C0-10 bounds and multi-resolution:** Test moving past the original narrow rectangle during drag; repeat at the laptop's small resolution and a large one. Report any drag loss, offsets or off-screen behavior.
5. **C0-11 full regression:** Return to Full and verify original row functionality and dragging. Confirm other widgets are unchanged.
6. **C0-12 menu coexistence:** With settings menu open, run `//trust widget full` and `compact`; verify they are not blocked, and other command restrictions remain as before.

### Candidate hazards

- Interacting with the shared mouse input/focus routing may interfere with compact clicks; source review cannot demonstrate Windower behavior. Test on one client before multiple.
- With a 3-pixel movement threshold, subtle pointer jitter may sometimes count as drag; measure before modifying threshold.
- Commands are available only after **all three source files** are updated and Trust is reloaded. An old `Trust.lua` or `GeneralCommands.lua` will not recognize them.

---

## Previous testing batch — 2026-10-08: Trust title-only compact placeholder (candidate)

**Heading correction (2026-10-08):** ~~Current testing batch — 2026-10-08: Trust title-only compact placeholder (candidate)~~. Superseded by C0-iteration 2 below; candidate code and all original test steps retained for history.

- **Status:** TEST C0 candidate committed on a testing branch; **no live FFXI results reported**. This is a deliberately narrow visual experiment, not the complete Compact mode described later in this record.
- **Branch:** [`test/compact-trust-title-20261008`](https://github.com/rerorriM-Mirrorer/trust/tree/test/compact-trust-title-20261008), branched from `main`. Do not merge into `main` until live-tested.
- **Code commit:** [`f7c82c81`](https://github.com/rerorriM-Mirrorer/trust/commit/f7c82c81b556bc07b38bc01cdfc677340c5c9646).
- **Modified source:** `ui/widgets/TrustStatusWidget.lua` only. No Party, Target, EnemyBar2, combat, follower or settings schema changes.
- **Change:** Trust widget begins as a 104×14 title-only tab reusing its existing "Trust" title border. The default title-click callback toggles back to the full widget and back again. The body rows and bottom border are suppressed while compact. This is a **placeholder tab**, not yet a true 20×20 icon; the existing four fixed-width title-border pieces make an icon-width shrink unsafe without changing the renderer.
- **Deferred:** Gray/blue/green state tint, persistent Full/Compact setting, Party hiding, debuff overlays, menu UX and other requests remain pending as documented below. The action queue and its current state tracking are untouched.
- **Static check (2026-10-08):** New Lua methods loaded with `texlua` (Lua syntax check). An isolated mock test passed compact → full → compact switching, size selection and visibility calls. These checks do **not** exercise the real Windower renderer, mouse dispatch or Lua 5.1 environment. Full-addon parsing, smoke and live tests remain **PENDING**.

### Live installation and test instructions (all PENDING)

0. Make a backup of your existing `Windower/addons/Trust/ui/widgets/TrustStatusWidget.lua` (actual Windower folder may differ). Only copy the **candidate branch's** replacement file if the local Trust version matches the examined fork; do not replace the rest of the addon. Reload Trust with `//lua r trust`. If the layout breaks, restore the backup and reload again.
1. **C0-1 — Startup:** Verify there is only a narrow `Trust` title tab, no job/level/profile/action rows and no dangling body/bottom border. Record screen resolution and observed dimensions. **Result: PENDING.**
2. **C0-2 — Toggle:** Click/tap the `Trust` title: full window should return; click again: title-only tab. Repeat several times. Confirm no blank widgets or stuck keyboard focus. **Result: PENDING.**
3. **C0-3 — Activity:** In compact mode, run `//trust stop` then `//trust start`, and perform a normal action. Confirm automation still runs and the title remains compact. **Result: PENDING.**
4. **C0-4 — Position and reload:** Drag when full, collapse, change resolution, reload, and observe tab placement and recovery. The current patch has **no new persistence code**, so compact-on-reload is intentional but positions follow existing widget settings. **Result: PENDING.**
5. **C0-5 — Multi-client:** If single-client passes, inspect the title tab on one small-resolution client and one larger client, then several clients. Do not infer multiclient success from source review. **Result: PENDING.**
6. **C0-6 — Regression:** Ensure Party and Target windows and menus behave as before. Those widgets are **not** hidden by this particular experiment. **Result: PENDING.**

### Candidate hazards to watch

- Whether shrinking the base widget and reusing its title-border cells causes flicker, misplaced artwork, a ghost bottom border, or an unexpectedly large mouse hitbox.
- Whether hiding the content view is undone by action-queue updates, and whether restoring Full reveals every original row correctly.
- Whether clicking the title works in compact mode with controller/mouse and across window focus changes. If not, restore the backup; no independent command toggle was added in this experiment.
- Because compact is the **default on each load**, Full is currently session-only. State colors are not yet implemented; don't mistake this placeholder for the final icon.

---

## Previous testing batch — 2026-10-08: UX and integration proposals

**Historical heading preserved:** ~~Current testing batch — 2026-10-08: UX and integration proposals~~. It was a documentation-only baseline; it is now superseded as *current*, but its source observations, proposals, and notes are retained below.

- **Package / batch:** Documentation-only baseline. No testing package.
- **Repository:** `rerorriM-Mirrorer/trust`, default branch `main`; baseline examined at commit `9a7de430c622b8565edcf3667e72b4d5ca317e46`. Source identifies itself as Trust 17.7.3. Verify baseline again before coding.
- **Status:** Code inspected; issues and desired changes recorded. **No implementation, static test, automated runtime test, or live FFXI test conducted for this entry.**
- **Files affected by this batch:** `TESTING.md` only. No behavioral changes; no change to EnemyBar2, XIVCrossbar, or installed game files.
- **Purpose:** Make Trust quieter and faster to operate; provide an almost invisible compact UI; explore debuff rendering through EnemyBar2; shorten the settings-commit workflow; and prepare safe follow/path troubleshooting.
- **Read before testing:** All new menu, widget, and integration behavior below is a **proposal**, not an installed feature.

### Evidence and status language

- **USER OBSERVATION** = user-reported experience in live FFXI, not independently reproduced by the developer.
- **SOURCE-CONFIRMED** = verified by reading a named code path, not necessarily working as intended at runtime.
- **HYPOTHESIS** = possible cause, awaiting instrumentation/controlled reproduction.
- **PROPOSAL** = desired behavior or candidate implementation, not yet coded.
- **PENDING** = test not run. Do not mark an observed symptom as a passing implementation test.
- Record test date, character/client count, resolution, profile, steps, actual outcome, screenshots/logs if available, regression notes, and commit/package reference.

### User observations / requests (2026-10-08)

1. **Chat:** `//trust set PartyChatMode Off` is an acceptable no-code workaround for repetitive “I can't find you. Whatever happened to no Trust left behind?” and related conversational chat, provided it works in-game. No chat rewrite requested for now.
2. **Command browser and menus:** The command browser is jarring on opening and visibly hitches when drawn. Other Trust menus also hitch; consider restrained fade-in/out like XIVCrossbar's autohide animation. Do not assume a fade eliminates rendering cost.
3. **Trust widget:** Displayed main/subjob levels are often incorrect. In **Compact** mode show **only one icon**, colored **gray Off**, **blue Idle**, **green Active**, using the previously discussed palette. No additional proposed “Moving / Attention / Error” colors in this compact design.
4. **Party widget:** Hide the entire Party window in Compact mode. At most place a small count of in-party Trust members beside the Trust icon. Clarify later whether “Trust members” means multibox clients running the addon, summoned alter egos, or another subset; do not silently substitute total party size.
5. **Target widget:** Keep a small transparent/floating target indicator + target name + visible debuff icons; remove redundant HP% and distance in Compact mode because EnemyBar2 covers these. More than seven/eight icons if supported cleanly. No enclosing background; emulate the restrained appearance of FFXI status icons.
6. **EnemyBar2 integration:** Link Trust's *party combat target* to EnemyBar2 by **entity ID**, not by name. When the Trust target matches the current game target, draw debuff icons above/below/alongside EnemyBar2's **main target** bar; when different, draw them at an EnemyBar2 **focus-target** bar. Avoid duplicated HP/name/distance. Alternatively first test standalone EnemyBar2 debuff icons using its existing tracking/assets, then integrate Trust's fuller tracking. Preserve the possibility that the compact Trust Target widget remains as an independent icon/name strip.
7. **Menu editing:** Current settings may require leaving an editor, navigating to Save, saving separately, and closing the menu before issuing commands. Desired behavior: change list/toggle selections without repeatedly pressing Enter; a single **Enter** commits *all* pending edits in the current editor, persists them to the correct settings/profile, and returns **one menu level**. No deep backtracking. Verify behavior with controller, keyboard, validation errors, and unchanged fields.
8. **Commands with menu open:** Prior observation: blocking most commands when a menu is visible discourages use of the menu. Essential Stop/Hold/menu-close should remain reachable. Prevent contradictory edits rather than imposing a blanket prohibition.
9. **On-demand automation:** Interested in adjusting individual buffs/heal frequency or temporarily overriding unsuccessful gambits in play, not necessarily building elaborate permanent party patterns. Distinguish temporary override, one-shot action, and persistent profile edit.
10. **Following/pathing:** Followers can remain caught on terrain. Investigate stuck detection using position/progress when out of combat, then a bounded, reversible side-step/arc/spiral-like recovery with retry; monitor only before enabling autonomous corrections.
11. **Documentation:** Keep `TESTING.md` at the repository/testing-package root and maintain observations, hypotheses, tests, previous records, corrections and delivery history.

## Source-confirmed baseline (not live-tested here)

| Area | Current source behavior | File / reference |
| --- | --- | --- |
| Party chat | `PartyChatMode` has `Private`, `Party`, `Off` values. The warning passes `follower_follow_failure` with a 30-second throttle. `Off` suppresses ordinary party-chat messages; separate logger/system errors may remain. | [party_chat.lua](cylibs/chat/party_chat.lua); [follower.lua](cylibs/trust/roles/follower.lua) |
| Trust status | The widget observes addon enabled/disabled and the **main action queue**; empty action text becomes `Idle`, disabled shows `OFF`, and active action text shows the specific action. This is **not an explicit three-value status enum**; following uses a separate queue. | [TrustStatusWidget.lua](ui/widgets/TrustStatusWidget.lua); [follower.lua](cylibs/trust/roles/follower.lua) |
| Job levels | `setJobs()` reads `windower.ffxi.get_player().main_job_level` and `sub_job_level`. It is invoked during construction, player-level events and zone changes. Whether stale Windower data, update timing, or missed events explain incorrect values remains **unknown**. | [TrustStatusWidget.lua](ui/widgets/TrustStatusWidget.lua) |
| Party window | Clicking player/member rows opens player or member menus, and highlighting a member can show buff icons. It also provides alliance navigation and assist/command operations. These functions must remain accessible in Full mode. | [PartyStatusWidget.lua](ui/widgets/PartyStatusWidget.lua) |
| Trust target | `TargetWidget` receives `party:on_party_target_change` and target-tracker events; it does not directly use the client's `get_mob_by_target('t')` to decide the displayed target. Party assist-target tracking and game events feed this state. | [TargetWidget.lua](ui/widgets/TargetWidget.lua); [party_target.lua](cylibs/entity/party/party_target.lua) |
| Debuff icons | Trust has `self.maxNumDebuffs = 7`. It renders tracked debuff IDs from its monster/debuff tracker and responds to gain/loss events. | [TargetWidget.lua](ui/widgets/TargetWidget.lua) |
| Existing EnemyBar2 | [EnemyBar2 fork](https://github.com/rerorriM-Mirrorer/enemybar2) supports target/subtarget/focus/aggro bars and `//eb ft`; its `show_debuff` currently covers selected crowd-control status icons, **not** Trust's multi-icon tracked debuff row. | [enemybar2.lua](https://github.com/rerorriM-Mirrorer/enemybar2/blob/master/enemybar2.lua); [bars.lua](https://github.com/rerorriM-Mirrorer/enemybar2/blob/master/bars.lua) |
| Widget visibility | Widget settings database contains a `visible` field, but the manager initializes widgets visible; Party and Target logic can show them again on updates. Persistent visibility must be respected by render/update flows, not patched by a one-off hide. | [settings/settings.lua](settings/settings.lua); [WidgetManager.lua](ui/widgets/WidgetManager.lua); [PartyStatusWidget.lua](ui/widgets/PartyStatusWidget.lua); [TargetWidget.lua](ui/widgets/TargetWidget.lua) |
| Browser/menu hitch | The command-menu system dynamically creates menu items/editor views. The code suggests possible layout or creation cost, but the actual hitch cause is **unverified**. | [CommandsMenuItem.lua](ui/settings/menus/commands/CommandsMenuItem.lua); [menu.lua](cylibs/ui/menu/menu.lua); [TrustHud.lua](ui/TrustHud.lua) |
| Menu saving | `ModeConfigEditor` applies changes on confirmation; `ModesMenuItem` has a separate explicit `Save` action to persist modes to the selected profile. Other ConfigEditor instances may save owning settings when confirming. Save semantics differ between editors. | [ModeConfigEditor.lua](ui/settings/editors/config/ModeConfigEditor.lua); [ConfigEditor.lua](ui/settings/editors/config/ConfigEditor.lua); [ModesMenuItem.lua](ui/settings/menus/ModesMenuItem.lua) |
| Menu command restriction | Trust refuses nearly all addon commands when `hud.trustMenu:isVisible()`, except `assist`, `send`, `sendall`. Reason for this rule is **undocumented in the inspected code**. | [Trust.lua](Trust.lua) |
| Pathing | `RunToLocationAction` keeps steering directly toward a point and defines a 10-second max duration. `Pather` advances to its next waypoint when within roughly one yalm. No dedicated stuck/recovery planner was identified in the inspected path. | [runtolocation.lua](cylibs/actions/runtolocation.lua); [pather.lua](cylibs/trust/roles/pather.lua) |
| Healing | `AutoHealMode` includes `Auto`, `Emergency`, `Off`. An explicit FIXME in `Healer:get_cooldown()` notes that Emergency does not yet consistently implement a separate HP threshold and instead uses a longer cooldown in that path. | [healer.lua](cylibs/trust/roles/healer.lua) |

### Clarifications / corrections kept in the record

- ~~Trust exposes an explicit three-state `Off` / `Idle` / `Active` status enum.~~ **Correction (2026-10-08):** Those are the *proposed compact labels derived from* addon-enabled state and the action queue. Preserve Off's priority over late action-end events; do not claim they enumerate all automation activity.
- ~~Trust Target displays up to eight debuff icons by default.~~ **Correction (2026-10-08):** Source sets `maxNumDebuffs = 7`. Increasing the limit, layout, data completeness, and performance require tests.
- ~~A slow fade fixes the opening hitch.~~ **Correction (2026-10-08):** A fade can improve perceptual transition but may not reduce synchronous work. Profile render/layout cost independently.

## Proposed UX design and acceptance tests

### A. Menus, command browser, smooth appearance

**PROPOSAL:** Make opening and dismissing menus visually gentle (brief fade-in, perhaps 120–180 ms initially; fine-tune live), without delayed key handling or interaction. Consider incremental/lazy construction, caching, or prewarming to address real hitch. No new animation during gameplay cutscenes, and avoid unnecessary per-frame work with six clients.

**Test A1:** On one client, record open/close behavior for regular menu and `//trust commands`; note frozen frames, control responsiveness, transient blank/white regions, and memory/CPU impact. Repeat several times to separate first-open cost from repeated-open cost.

**Test A2:** Repeat at a small laptop resolution and a larger modern resolution; repeat with four and six clients. Compare baseline against **fade only**, **construction optimization only**, and **both**, where feasible.

**Pass criteria:** Menus appear/disappear smoothly; keyboard/controller focus works immediately; no uncommanded click, input capture, major repeated hitch, or animation when hidden. Performance claims require observed timings/frame data, not impressions alone.

### B. Enter-to-commit and faster settings navigation

**PROPOSAL:** For an editor with editable rows, arrows/selection changes adjust **staged values** without an additional Enter per toggle. A single Enter validates and commits **all** staged changes, persists to the correct file/profile, and returns to the immediately preceding menu. Support a clear outcome on invalid edits. The mode editor must handle both runtime state and saved profile, instead of retaining the current surprise separation of Confirm vs Save.

**Design questions to resolve during implementation:** Define Escape when edits are dirty (discard/confirm/cancel); distinguish text editing's Enter from editor-wide commit; choose whether intentional *temporary* changes need a separate “Apply temporarily” command; avoid overwriting unsaved edits when another controller/client issues changes.

**Test B1:** Change 2–3 independent settings including boolean, list/picker, and numeric; press Enter once. Verify all changes survive addon reload/relogin and focus returns exactly one level.

**Test B2:** Attempt invalid value, Escape, a no-op Enter, and rapid repeated Enter; verify no partial save or duplicate event, and no keybind remains captured.

**Test B3:** Repeat in Mods/Modes, gambit, healing, and other representative editors. Ensure pre-existing, separately persistent per-job and per-profile settings stay correctly scoped.

### C. Compact status / Party widget

**PROPOSAL:** Add `Full` and `Compact` visual modes, persisted per character or an explicitly chosen scope. In Compact show *only* the Trust icon: **gray Off**, **blue Idle**, **green Active**. No job/level/profile labels. Prioritize Off over queue updates; Active means the main action queue currently executes an action, not that a follower is moving. Provide tooltip/help and at least one non-color indicator for accessibility if possible.

**Party:** Hide Party window in Compact, with **optional** unobtrusive numerical count beside Trust icon only once its meaning is agreed. Full mode retains member-menu/assist/buff interactions.

**Test C1:** Start, stop, queue/complete a combat action, follow someone while otherwise Idle, zone, die, and reload. Verify status transitions and consistent Off priority.

**Test C2:** Check that Full/Compact changes neither automation nor Party controls; switching back restores position and access. Verify profile persistence and appearance at different UI scales.

**Test C3 (job level bug):** Record displayed values and compare with FFXI status window + `windower.ffxi.get_player()` values at login, job change, subjob change, level gain, zone, and UI-mode switch. Identify whether display is stale or data itself incorrect before choosing a fix. **The compact icon simply removes the misleading labels; it does not fix the underlying bug.**

### D. Minimal floating target and debuff icons

**PROPOSAL:** Compact Trust Target becomes a transparent floating row: target icon + short target name + up to configurable number of debuff icons, with no HP%, distance or enclosing panel. Preserve detailed target/skillchain info in Full mode, or in an explicit expanded view. Support more than seven icons, using wrapping or a configurable cap rather than clipping or crossing screen bounds.

**Test D1:** Zero, one, seven, eight, twelve and sixteen simultaneous trackable debuffs (if safely reproducible); check icon order, icon fallbacks, wrapping, update events, and target switches. Do not invent absent debuffs.

**Test D2:** Compare client's direct FFXI target to Trust party target while assisting another player, solo, in a party, with multiple enemies, after enemy KO, zoning and Trust reload. Confirm the label is driven by the party target, not merely by local selection.

**Test D3:** Test transparent overlay, hover/click/hitboxes, cutscene hiding, full/compact transitions, overlapping XIVCrossbar, and small resolutions.

### E. EnemyBar2 integration (independent repository; no changes yet)

**First experiment (low risk):** In EnemyBar2 alone, prototype a transparent row of actual status/debuff icons over or below its main target bar. Reuse its current mob-ID tracking and assets only where suitable; its existing `tracked_debuff` is not guaranteed to supply the same complete set as Trust. Evaluate accuracy and performance before adding a dependency.

**Second experiment (optional integration):** Expose Trust's party target and tracked debuffs as a *read-only optional source* (or a small shared adapter); EnemyBar2 resolves **mob ID** to:
- Trust target ID == live selected target ID → icons attached to EnemyBar2's **main target bar**.
- Trust target ID != selected target ID → icons on the **focus-target bar** for Trust's party target (do not take over the user's manually selected focus silently; define override policy).
- No valid Trust target / Trust unloaded / cross-zone stale data → no orphan overlay; EnemyBar2 standalone functions normally.

**Test E1:** Exact ID comparisons including index→ID conversion, despawn/reuse, multiple mobs with the same name, and party-assist changes. Never match only by name.

**Test E2:** Trust unloaded, EnemyBar2 unloaded/reloaded, either addon missing, target change during cast/debuff, selected target not equal party target, pre-existing user focus target, and multiple clients with different targets.

**Test E3:** Compare Trust's known debuff icons with EnemyBar2's crowd-control status indicators; distinguish confirmed, expired, resisted, overwritten, and unavailable effects. No false “all debuffs known” promise.

**Ownership:** Any EnemyBar2 code change belongs in `rerorriM-Mirrorer/enemybar2` with **its own** root `TESTING.md`/commit and an explicit cross-link here; don't mix repository changes in Trust's test package.

### F. Commands with menu open; on-demand gambit/buff/heal changes

**PROPOSAL:** Make emergency Stop/Hold and menu close work while a menu is open; restrict only genuinely conflicting editor operations. Keep controls reversible, scope command to the correct character, and report partial success across clients.

**Candidate one-shot/temporary behavior:** Briefly lower healing activity, request a specific available buff on a valid recipient, or temporarily disable/replace a problematic gambit. Do **not** persist temporary changes unless requested. The existing `heal`/`buff`/`debuff` command handlers support mode changes and gambit list/add/remove/enable/disable; some **persist** edits and are not equivalent to temporary overrides.

**Test F1:** Open each major menu while issuing Stop, a safe status command, an edit to the currently displayed setting, and a cross-client command. Record which are blocked and whether queued actions continue.

**Test F2:** For a future override, verify spell/ability recast, target validity, job availability, rollback/revert behavior, profile stability, and one concise explanation on failure. Test separately from permanent gambit edits.

### G. Stuck-path diagnostics (no autonomous recovery in first test)

**PROPOSAL:** Observe recent position, distance-to-waypoint and movement request while not in battle, cutscene, zone transition, or manual override. Report “possible stuck” only after a configurable interval with insufficient **net progress toward the goal**. Suppress repeats; keep first batch diagnostic-only.

**Later experimental recovery:** Suspend the competing path/follow command before a short, bounded lateral step or arc (spiral-like if safely constrained); retry the same waypoint. Limit attempts and displacement, avoid ledges/hazardous terrain as far as feasible, and give up with one clear message. No unlimited oscillation. Distinguish following another player vs replaying a recorded path.

**Test G1:** Deliberately walk into flat wall, corner, obstacle, harmless tight turn and normal slow movement. Check false positives, time-to-detection, action-queue arbitration, and no effect while stationary by intention.

**Test G2 (only after diagnostic tests pass):** Try single-client opt-in recovery; preserve original path index; disable on combat/cutscene/manual movement; guarantee finite retries and a stop command; then test multiclient behavior.

## Immediate baseline checks (no code patch required)

| ID | Procedure | Expected / question | Result |
| --- | --- | --- | --- |
| B-01 | On one client run `//trust set PartyChatMode Off`; reproduce failed follow; check local/other-client messages. | Conversational warning suppressed; system/error messages remain. Other clients may need their own mode setting. | **PENDING** |
| B-02 | Run `//trust status` before and after chat setting; inspect `PartyChatMode`. | Verify value and whether it survives reload/profile changes. | **PENDING** |
| B-03 | Open regular Trust menus and `//trust commands`; repeat open/close and note visual hitch. | Baseline reproduction with resolution/client count and load timing. | **USER OBSERVATION; structured reproduction PENDING** |
| B-04 | Compare Trust job/subjob levels with FFXI status and Windower data. | Is issue refresh/timing or incorrect source data? | **USER OBSERVATION; structured reproduction PENDING** |
| B-05 | Open Modes editor, alter multiple modes, Confirm, then save profile, reload. | Record which changes are immediate, temporary, or persistent. | **USER OBSERVATION; structured reproduction PENDING** |
| B-06 | Compare visible Trust target and current game target; use `//eb ft` in EnemyBar2. | Determine correct target ID and focus behavior; do not change persistent focus unexpectedly. | **SOURCE PATH IDENTIFIED; live reproduction PENDING** |
| B-07 | Have a follower become stuck on terrain while safe; capture position/goal over time. | Establish positive and negative cases for detector. | **USER OBSERVATION; controlled trace PENDING** |

## Delivery and test ledger

**2026-10-12 lookup/menu:** User likes the now case-insensitive command execution and compact icons; awaiting live Active crystal and Target label observations. New lookup casefold patch prepared, plus opt-in menu CPU timing to investigate first-open lazy settings/gambit menus and per-open view reconstruction. Neither new patch live-tested yet. Previous confirmed IPC multi-client reload remains passed.


**2026-10-12 C3/CMD:** User confirmed smoother Trust loads across multiple clients after the IPC fix. Separate source commits for original book/crystal sprite pulse + solo count hidden and case-insensitive registered commands. Both **await FFXI visual/command tests**. Next priorities: gambit/action menu audit, then path recovery; party-wide profile aliases deferred.


**2026-10-12 IPC reload guard:** User reproduced `Cylibs-Windower-Events.lua:660` nil `player.trust` when reloading two clients. Source bug existed unchanged on main. Guard added in testing branch commit `da9e69f3`; one-file install overlay planned. **Live retest pending.**


**2026-10-12 edge alignment:** User requested compact Target name left/right anchored to the icon artwork according to Widgets → Layout Left/Right. Three targeted Lua changes committed, archive planned. Previous fixes for click-to-expand, duplicate target row and new path auto-reverse remain in source. **Live visual confirmation pending.**


**2026-10-10 C2 design test:** User requested one shared draggable 40×40 compact slot that morphs from faint hourglass when Off to translucent item slot when On, green tinted on Active. Party numeral upper left; name over lower edge only with a Trust target; clicking no longer expands. Six-code-file testing candidate, **no live test yet**. Earlier C1 visual success and failures retained.

**2026-10-09 combined install batch:** User requested one consolidated source overlay for Frank's PC. Eight Lua files from testing branch; root TESTING.md + install notes. Baseline code preserved; **live verification not yet performed**.

**2026-10-09 recorder default:** One-line behavior change in `cylibs/paths/path_recorder.lua` (plus intent comments), commit `e28d6a37`; new recordings should default to `auto_reverse = true`. **Live test pending; existing paths unchanged.**

**C1 Target row follow-up (2026-10-08):** User reported doubled target name, HP/HPP leakage in compact mode, and requested a 1px white outlined single row with debuffs after the name. Target-only code patch and cumulative test record prepared. **All new C1-TARGET live checks pending.**

**C1 mouse drag follow-up (2026-10-08):** User reported difficulty dragging compact icons; captured-pointer change committed on testing branch in `cylibs/ui/input/mouse.lua`. Previous C1 appearance feedback remains valid. **In-game verification pending.**

**C1 addition (2026-10-08):** Candidate three-widget compact visual branch; six Lua sources including one new shared helper, no modified art assets, **live outcome pending**. Previous delivery rows remain below.

**C1 package delivery (2026-10-08):** `testing-packages/Trust-CompactWidgets-C1-drop-in.zip`; six code files, verified ZIP structure and byte sizes; installation and live validation **PENDING**. Minimal-package exception: the `TESTING.md` record is maintained in the test-branch root and linked separately instead of inserted into this code-only archive.

| Date | Batch / artifact | Type | Reference | Outcome |
| --- | --- | --- | --- | --- |
| 2026-10-08 | Initial Trust `TESTING.md` | Documentation only | This file; commit available in Git history | Created from user feedback and source inspection; **no behavioral tests or installation package** |
| 2026-10-08 | Trust title-only compact placeholder | Source change on untested branch | [`f7c82c81`](https://github.com/rerorriM-Mirrorer/trust/commit/f7c82c81b556bc07b38bc01cdfc677340c5c9646) | Only `TrustStatusWidget.lua`; **live results pending**, no packaged release |
| 2026-10-08 | C0 iteration 1 user result | Live observation | This conversation | **Footprint improved; expand click FAILED; compact drag FAILED**; original code preserved in Git history |
| 2026-10-08 | C0 iteration 2 interaction and command candidate | Source changes on testing branch | `831b1fc3`, `122564e9`, `3da6873c` (commits linked above) | Mouse and commands updated; **live test pending** |
| — | Subsequent Trust patch | Not yet prepared | — | No claims of implementation |
| — | EnemyBar2 debuff prototype | Not yet prepared | Separate repository | Not started |

## User-provided materials and prior findings

**C1 user input (2026-10-08):** User supplied exact 32×32 `icon_timer.png` and `item_slot_background.png` images and requested hourglass blue/green status glow, item-slot party numeral, and transparent draggable target name/debuff strip. Source asset matches were found; no image-file changes needed.

| Date | Item | Origin / reference | Preservation note |
| --- | --- | --- | --- |
| 2026-10-08 | Compact icon colors and three simple labels; Party removed in compact; transparent target name/debuff icons | Current project conversation | Desired design; do not expand the icon's state/color scheme without agreement |
| 2026-10-08 | Urgent small-resolution Trust widget footprint; request to reuse existing top Trust title border as first compact icon | This conversation | Implement separately as reversible candidate C0; later features remain pending |
| 2026-10-08 | Command browser/menu visual hitch; inaccurate displayed job levels; single-Enter auto-commit, navigation improvements | Current project conversation | User observations requiring controlled tests |
| 2026-10-08 | EnemyBar2 link by target ID; main vs focus debuff overlays; optional EnemyBar2-only prototype | Current project conversation; [EnemyBar2](https://github.com/rerorriM-Mirrorer/enemybar2) | Cross-repository idea; no integration implemented |
| 2026-10-08 | Quiet-mode workaround; follower warnings; manual behavior overrides; path-stuck recovery | Current and previous Trust discussion | Some source behaviors confirmed; live behavior remains to be measured |
| 2026-10-07 | Shared workflow/testing conventions | [NPCMirror root documents](https://github.com/rerorriM-Mirrorer/ffxi-NPCmirror) | Cumulative records, testing-package roots, strikethrough corrections; historical deletion only by agreement |

## Next development sequence (not authorization to implement everything at once)

1. **Baseline and diagnostics:** reproduce the browser hitch, level mismatch and menu persistence; keep a known-good snapshot.
2. **Menu UX patch:** fix the most reproducible render hitch separately from fade; single-Enter staged commit/save/back with regression tests; minimal command exceptions while editing.
3. **Compact Trust UI:** icon + optional agreed count; Party hidden; minimal transparent Target row; preserve Full mode functionality.
4. **EnemyBar2-first debuff test:** in its own repository, trial floating icons on the main bar; afterward evaluate optional Trust target/debuff adapter and focus fallback.
5. **Behavior controls and movement:** add only demonstrated-needed one-shot overrides, then diagnostic-only stuck detection; recovery after safe live validation.

**Before delivering any future test package:** update this record with package name, branch/commit, changed files, rollback procedure, exact test instructions, static/smoke results, expected outcomes, and blank spaces for live observations. Include the document at package root; omit it from public release artifacts until agreed otherwise. Correct inaccurate entries using ~~strikethrough~~, a dated note, and replacement text; do not erase history unilaterally.
