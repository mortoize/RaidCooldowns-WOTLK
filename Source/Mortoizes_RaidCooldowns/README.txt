## 0.1.6-RC1 – WhisperHelper, 2026-12-04

Közös ?help, ?help dkp / grm / invite súgó és egyetlen emberi whisper-kezelő.
?dkp és ?dkp Karakternév megmarad. ?dkp link Mainnév: DKP-bankkérelem.
?grm main Mainnév / none: main/alt-kérelem; ?profile és ?grm profile: profilkérelem.
?main csak pontosít, nem indít kérelmet. A meglévő jogosultság/note-ack/invite queue megmarad.
Az új súgó nem indít meghívást és nem módosít note-ot. /mwh: opcionális közös ElvUI-katalógus.
A GuildDKP 0.15.0-RC1, GRM 2.8.0-RC1 és MRC 0.1.6-RC1 együtt frissítendő, teljes kliensrestarttal.
Offline ellenőrzés és élő klienspróba külön. Nincs automatikus telepítés vagy WTF-írás.
Részletek: Development/Mortoizes_WhisperHelper/Development/Release_20261204.

## 0.1.5-RC1 — LK első manakör és mana-CD-k, 2026-12-04

LK: P1-ben vár az automatikus mana-támogatás. Az első DBM 1.5 fázisban casterenként / képességenként egy első kérés indul a mana-küszöb fölött is. A 2-es fázis lezárja a nem teljesített első kéréseket; a 2.5-ös átmenet nem indítja újra. Később a beállított mana-% és megfigyelt CD dönt. Wipe / új pull újraélesít, a megfigyelt CD megmarad. A koordinátor és a helyi fallback ugyanazt a kaput használja; hiányzó fázisjelzésnél DBM:GetStage visszaolvasás segít.

Külön kiosztási sor: Hymn of Hope, Shadowfiend, Divine Plea, Arcane Torrent. Hymn: álló caster, egyszerre egy channel, smart célpontok. Shadowfiend: saját mana, támadható ellenfél szükséges; saját panelen olvasható jelzés, nincs hibás saját célpontra kötött secure cast. Divine Plea: saját healer Paladin, jól látható -50% healing figyelmeztetés; a használatot a healer dönti el. Arcane Torrent: ténylegesen ismert mana-variáns, classból nem becsült képesség. LoH mana-tartalék: kézi healer-célpontra, közös LoH CD/foglalás a tankvédelemmel. A normál LoH heal-feladat változatlan.

Az első kör megőrzi az Innervate-kiosztásokat, a Mana Tide subgroupot és az ismert CD-ket. A mana-feladatot csak tényleges SPELL_ENERGIZE / SPELL_PERIODIC_ENERGIZE igazolja; cast önmagában nem jelent sikeres mana-visszatöltést. Megszakadt / nem megfigyelt eset UNKNOWN. Nincs automatikus cast, új háttérpoll vagy SavedVariables-sémaváltás. A Runic Mana Potion és a passzív/buff mana-források nem új automatikus CD-feladatok.

A résztvevők azonos 0.1.5-RC1 vagy újabb verziót használjanak az új spellcsaládokhoz. Teljes kliensrestart szükséges az új TOC-fájl betöltéséhez. Telepítés: a ZIP összes addonmappáját az Interface/AddOns alá másold. WTF / SavedVariables törlés nem szükséges. A csomag készítése nem telepít. Offline teszt és élő klienspróba külön; bizonyíték: Development/ManaRotation_20261204.

## 0.1.4-RC2.2 — 2026-12-04

Javított indulás: az RC2.1 hibásan a SavedVariables TOC-direktívát kérdezte GetAddOnMetadata útján, ezért normál kliensben restart után is leállt. Most a támogatott X-MRC-Premade-Storage: 1 egyéni metadata jelzi az új accounttár regisztrációját. A régi cached TOC továbbra csak teljes kliensrestart után engedi az átállást. A közös Premade-tervek, egyszeri migráció és eredeti mentések megmaradnak.

Teljes ADDON_LOADED regresszió szűrt natív metadata-API-val: friss indulás, régi/ismeretlen marker, jövőbeli séma és régi terv migrációja. Az eredeti RC2.1 ZIP indulási hibája reprodukált. Telepítéshez teljes kliensrestart szükséges; WTF-fájlokat nem kell módosítani.

## 0.1.4-RC2.1 — 2026-12-04

A mentett Premade tervek a WoW-account összes karakterén közösek (realm/guildváltáskor is láthatók). A régi karakterenkénti tervek első belépéskor egyszer átkerülnek; eltérő, ütköző azonosítóknál mindkét terv megmarad. Az eredeti karakterkönyvtár visszaállítási másolatként megőrzött. A kiválasztás, beállítások, MRC composition-template-ek és személyes bosskiosztások továbbra karakterhelyiek. A meglévő realm/guild ellenőrzés és a külön indítandó invite-session megmarad. Más WoW-account között nincs automatikus szinkron.

Új account SavedVariables: MortoizesRaidCooldownsAccountDB. Frissítéshez teljes kliensrestart szükséges; a régi MortoizesRaidCooldownsDB megmarad. Telepítés és WTF-fájlírás nem része a csomagkészítésnek.

## 0.1.4-RC2 – Performance fixes, 2026-12-03

A kész Premade névsora natív rostereseményre frissül, tíz másodperces biztonsági fallbackkel. A függő vagy nem visszaigazolt csoportmozgatás továbbra a normál gyakorisággal ellenőrzött. Újracsatlakozás/GUID-váltás felébreszti a group-ellenőrzést; harci/jogosultsági és visszaigazolási korlátok megmaradnak.

Offline Lua 5.1 ellenőrzés és élő klienspróba külön kezelendő. Ez a csomag nem telepít automatikusan és nem ír WTF-et. A régi kiadások alább történetiek.

## 0.1.4-RC1 — 2026-12-03

A Premade új Group-táblája a MAIN-szerkesztő Groups gombjáról és az AutoInvite-panel Premade gombjáról nyílik. Az invite-session az induláskor mentett tervet használja. A ténylegesen belépő, pontosan tervezett karaktert a megfelelő Groupba teszi; roster-visszaigazolást mutat. Tele Group esetén csak másik, rossz helyen levő tervezett taggal cserél. A teljesülés utáni kézi Group-átállítást nem írja felül. Kilépés és újrabelépés új ellenőrzést indít.

Az AutoInvite-panelen Guild / Whisper, jelszó (például +), küldő- és rankszűrés, minimumszint, létszámhatár és a közelmúlt kéréseinek állapota látszik. Az ismeretlen guild-/szintadat várakozó ellenőrzést kap; a 15 másodperces roster-throttle nem nyeli el a kérést. A legfeljebb 45 másodperces várakozás, jelszó-/beállításváltozás és elutasítás visszajelzést kap. A jelszó és a teljes chatüzenet nem kerül a tevékenységlistába. Az AutoInvite minden belépéskor külön indítandó.

A kiadás teljes kliensrestartot igényel az új TOC-modulokhoz. A csomag elkészítése nem telepíti az addont és nem módosítja a WTF-adatokat. Offline és élő kliensellenőrzés külön kezelendő.

Mortoizes_RaidCooldowns 0.1.3-RC2 — 2026-12-03

Legacy Visual Plan import is owned by MRC; the retired MTR addon is no longer shipped or required. Native MRC library data and newer UIDs are preserved.
RC2 package; native client verification is separate. Previous dated notes follow.

## 0.1.2-RC5.1 — 2026-12-03

Own death and personal combat exit preserve encounter countdowns and observation while the group/DBM fight continues. Confirmed all-online-members death ends WIPE; own Release ends the local pull immediately even with survivors. Release uses positive native ghost state, with event and periodic recovery; no DBM group wipe or new wire message is sent. A released observer cannot rejoin from stale callbacks/packets, while a genuine later pull after recovery can start. Pair with Raid Fails 0.8.1-RC2.1 for the same local closure and immediate observation stop. Existing RC5 fixes remain. Evidence: Development/RC51/REPORT_HU.md. No live deployment.

0.1.2-RC5 - post-raid event and integration fixes

Post-raid corrections: Ready Check shows the initiator as ready, native responses and final results, and clears results on close. Holy paladins stay on Devotion Aura, including manual matrix controls and AM eligibility. Native Pull repairs local receipt and retries an unacknowledged native packet at most twice with remaining time; unavailable/failed commands do not consume the next click. Boss targeting can release a demonstrably ended stale encounter, while active combat and explicit samples remain protected. Kill/wipe clears encounter contexts, all owned countdown queues and pending pulls; post-encounter buff bars cannot restart until a new pull/combat. Raid Fails integration preserves task/spell/target/instruction and readable unknown reasons. Update Raid Fails to 0.8.1-RC2 for dynamic ICC/RS difficulty agreement and the actual Assignment view. No automatic blame/DKP, dependency, schema or wire change. Evidence: Development/RC5/REPORT_HU.md. No live deployment.

0.1.2-RC4.1 - Viper on/off recommendations
Hunter mana management now requests Aspect of the Viper at low mana and the assigned aspect after recovery. Defaults are 30% / 90%, configurable under EC > Buff watch / cast panel > Hunter aspects > Viper mana recovery. Two separate fixed secure buttons are prepared out of combat; only recommendations change in combat. Observed Viper holds the recovery phase between thresholds. Manual early return above the low threshold is respected, and each continuous need alerts once. Unknown mana/auras stay silent, unlearned Viper is excluded, and sample settings are temporary. Earlier RC4 fixes remain. Offline validation: Development/RC41/REPORT_HU.md. No live deployment.

0.1.2-RC4 - party marks, addonless auras, dynamic N/HC and hunter aspects
Party marks use party-member permissions, independently of ready checks/timers. Every paladin receives a level-appropriate aura plan without peer addons; talent improvements apply, while direct reports and the local spellbook win. ICC/RS dynamic difficulty is captured at pull and retained per boss in mixed N/HC lockouts. Hunter aspects: local per-hunter return assignments (Dragonhawk/Hawk); optional per-boss Nature resistance assigns one Wild by rank/name or manual choice, with a totem coverage option. Viper is accepted below 90% mana. No automatic casts, dependency or wire changes. Offline evidence: Development/RC4/REPORT_HU.md. No live deployment.

0.1.2-RC3.1 - automatic first boss on instance entry
Supported raid/dungeon entry selects the first applicable boss and its existing settings. Normal mode skips heroic-only bosses. Duplicate events retain later manual choices; active encounters take priority. Delayed instance/module data reconcile through existing background updates. No automatic pull or shared destination publication. RC3 blessing priorities, status badges, talent plans, clear-all marks and Calendar API v1 remain. No live deployment.

0.1.2-RC3 - addon-aware blessing priorities and visible presence
Coverage and mandatory tank Sanctuary remain first. Detected MRC/PallyPower users get earlier class blessing priorities; addonless providers receive later work. Both assignment interfaces show red NO MRC/PP badges and manual-delivery advice, with an initial checking state. Known talents alone do not claim addon presence. RC2.1 talent-based learned-spell planning, clear-all marks and Calendar API v1 remain. No live deployment.

0.1.2-RC2.1 - talent-based blessing planning for every paladin
Known active-build talent data from shared InspectData is sufficient for planning. Level-appropriate spells are assumed learned, including Sanctuary when talented; Improved Might/Wisdom affect provider matching. Normal/Greater ranks use original 3.3.5 DBC levels. The local matrix shows the assigned work even if recipients have no MRC/PallyPower. Direct spell reports and the local spellbook retain priority. Earlier RC2 mark clearing and Calendar API v1 are retained. No live deployment.

0.1.2-RC2 - party blessing assignments and clear all raid marks
Party paladins without MRC/PallyPower capability reports receive an explicitly unconfirmed baseline Might/Wisdom/Kings task plan. Real reports override it, including negative capabilities; no Sanctuary, aura, talent or improved strength is invented. Late authenticated MRC presence recovers automatic rows that arrived before presence, preserving real manual edits. The Raid Tools clear button removes all eight markers on every mouse button, with no target required. Calendar API v1 and existing saved data remain supported.

0.1.2-beta1 - optional MRH Calendar API v1
Event-specific candidates, saved revision export and explicit private import/invite preparation. MRC owns Premade/template/invites; MRH never starts an invitation session. Native MRH plan/editor/invite UI and original regression suites are checked offline. No live deployment.

0.1.1-RC1 — ecosystem audit
GLS: ? means partial, ~ means an archived native snapshot, [vN] marks an incompatible computation model. The tooltip retains the evaluated profile, timestamp and source. A planned raid specialization does not relabel the observed score. Model upgrades and completed item/profession input can refresh GLS without a new equipment timestamp. GS and GLS remain separate.

Raid Cooldowns 0.1.0-beta83 / 2026-11-29

beta83: Full own 32px minimap art matching GuildDKP/GearLens, no borrowed Blizzard ring/inset/crop; native broker/dock identity preserved. Twelve configurable gestures and one dispatch path. Untouched old defaults gain a right-click tools menu; custom maps remain unchanged. Visible Premade / Invite toolbar buttons, clear EC Overview and Premade / AutoInvite links. PallyPower is available in a separate /mrc pp window with its own native mover. Visual Plan has no EC entry. Toolbar rows are configurable 1-3, centered together with Buff Watch. Combat Time and Healer Mana use true NoBackdrop templates that do not return to an opaque box on theme refresh.


beta82: Standalone native ElvUI Visual Plan with hierarchical room selection and protected private drafts; Composition report outside EC. /mrc visual, comp, premade, invites, operations, panels. MAIN-first GRM premades use the selected character's spec/GS/GLS; save never starts, explicit Start takes an immutable invitation snapshot. Exact selected online characters only; Role/Assist/MT after joining. Session-only Guild/Whisper autoinvite, shared bounded queue, solo-party-raid conversion and operation previews. New transparent Healer Mana / Combat Time panels with individual native movers. No GRM writes, new inspect loop, live installation or WTF changes. Disable invite sources to stop future work; sent invites remain pending. Existing settings/SavedVariables and Visual sharing protocol preserved.


beta81: Common active-input styling across the complete MRC options tree: native single/multiline textboxes, slider numeric inputs, Visual Plan and MRC-owned ElvUI mover X/Y fields. Blue 76b8e7 focus border, native 0.5s caret blink, exact resting border restore on blur/disable/hide/release; separate widget pools and no new polling/overlay. Native callbacks, input and selection preserved.

beta80: Resolve room suggestions for dungeon navigation loaded after the Visual module initialized. Cache both matching and unsupported encounters; no repeated catalog rebuild. All beta79 raid tools, role corrections, readiness and shared Visual Plan features remain.

beta79: Raid tools strip, independent 0-120s Pull on all three mouse buttons, separate Stop, minute Break and optional spell-icon Buff Watch. One ElvUI mover for strip+watch, separate Composition and Visual Plan movers. Optional existing LibGroupTalents role evidence plus group role/Main tank correction. Own circular launcher with configurable bindings. Optional load-on-demand native Visual Plan editor/viewer, legacy UID import and bounded complete PARTY/RAID snapshots with assist proposals and real receipt acknowledgements. New sharing requires matching beta79 clients. Install all 42 folders; old-name Visual folder is a data-only migration stub. No game or WTF deployment is performed by development builds.

beta78: Left-click own targeted assignments to cast directly on the displayed named recipient, without changing the selected target. Native secure actions are prepared outside combat. Tricks has separate Pull and In Combat rows. New/changed combat recipients update visually but block the old cast until preparation after combat; new combat-only tasks are read-only. Samples never cast. No new comm or saved-data format. Native dispatch tested offline; live combat/taint/range validation remains required.

beta77: Stable learned provider membership separate from readiness; no stale-negative class resurrection, disabled cooldown does not unlearn spells, last known remote build survives missing inspect. Manual Holy Wrath order/commands/counts/CD with glyph and talent modifiers. Per-druid Innervate healer assignment; no automatic recipient guessing for unassigned Innervate. Mana Tide shows its actual subgroup, without healer pairing. Additive G policy record requires matching beta77 clients for new shared features.

beta76: Combat sync freezes wire fields without copying task evidence/history; backpressure before snapshot/revision work; one queued defensive heartbeat per GUID/slot with fresh send-time values. Event-indexed boss rules, cast-only consumable observer, no SWING amount/spellID collision, cheap countdown eligibility before tank gates. Optional /mrc perf adds addon-message timing, whole-client frame gap and queue peak. Mixed combat/evidence/transport regression against beta75; live raid verification remains separate.

beta75: Raid performance audit: remove unused/repeated transfer aura scans, reuse stable command geometry/callbacks, event-driven learned spell cache and single tank aura scan, own-family filtering, one-boss summary builds and unchanged roster suppression. Spread presentation jobs across ticks without slowing deadline calls. Optional /mrc perf local runtime measurement, off by default. Offline workload reductions are not live FPS proof.

beta74: Encounter bars/spoken countdowns stop on combat exit, kill/wipe and world changes, without stopping independent buff-expiry reminders or native DBM/MRT timers. Targeting a current-raid boss selects/highlights its local preview; live DBM encounter wins. Known Feral without a DPS roster flag is allowed as an explicit Hysteria recipient, never guessed by Auto.

beta73: Known own-assignment recipients refresh before the call, without activating NOW; Hysteria and per-caster MD/Tricks follow live target policy. Flask/elixir/food carried item counts are separate from buff duration and missing coverage. Potion display unchanged.
Missing/expired buffs alert once per continuous missing episode. Time intervals, resource recovery, unknown coverage, panel toggles and recycled widgets never re-arm the same warning. Observed restored coverage re-arms the next real expiry, including within the lead window. Icons remain actionable; timer start stays silent. The old repeat interval now labels only separate pre-pull Soulstone preparation.

Raid Cooldowns 0.1.0-beta71 / 2026-11-27
Raid Composition uses a registered LibDataBroker/LibDBIcon minimap launcher with the standard round border, matching other collected icons. The rectangular panel skin is no longer applied to this launcher. Existing visibility/angle settings and clicks remain; native round fallback needs no new required library. Carbonite owns docked position/size.

Raid Cooldowns 0.1.0-beta70 / 2026-11-27
Provider priority is consistent per ability across bosses. Unrelated ability usage no longer changes ordering. DG/DSAC share priority, edits/resets apply throughout same-size N/HC, and real cooldown/eligibility skips leave the saved priority intact.
MD/Tricks choices carry across every boss of the same raid until edited again, separately per caster and Pull/In Combat field. Normal/heroic of the same raid size share targets; 10/25 and other raids remain separate. Own live preferences remain local; shared edits keep the existing I/L atomic policy transport.
Raid Composition has a draggable native ElvUI minimap launcher: left-click toggles the panel, right-click opens its ElvUI settings. Visibility and angle are saved; EC can hide/reset it. Floating panel visibility is independent.

Raid Cooldowns 0.1.0-beta69 / 2026-11-27
Battle Shout / Commanding Shout show Maintain buff in the RL plan. Assigned shout maintenance already runs through Buff Watch (missing/expiry); optional manual RL requests remain. Timer starts stay silent. No new scheduler, policy or saved-data changes.

Raid Cooldowns 0.1.0-beta68 / 2026-11-27
Hysteria: one recipient on every cast, no Pull/In Combat split; Auto is pinned per encounter. Physical-DPS recipients only. Tricks In Combat accepts eligible physical/caster DPS; neither list accepts healers. Pull tanks remain independently configurable.
Own boss-plan targets can be edited in live mode before combat without RL/Assist, as character-local personalPlanTargets. Other providers and shared policy are unchanged. Follow shared raid plan clears the preference. Sample edits stay isolated.
Provider rotations render one FontString per numbered player with explicit vertical placement; row height includes every provider and all other columns. Native ElvUI profile fonts/skins and compact scrolling are preserved.
Details: Development/RELEASE_0.1.0-beta68_HU.md. Offline checks are separate from live client validation.

Previous release: 0.1.0-beta67 / 2026-11-27
RL plan: each Hunter/Rogue can choose a Pull tank (Auto = assigned main tank). MD keeps its selected tank for repeated casts. Tricks In Combat remains a separate per-rogue choice. Only live eligible tanks are offered; unavailable explicit targets never silently switch. Unresolved targets keep their selector visible.
Provider rotations are explicit numbered lines: one whole player per line, in assignment order, without automatic word wrapping. The provider column grows for long names/profile fonts; other columns keep compact adaptive layout.
Per-caster opening policy adds raidPullTargets and an I edit/snapshot record, preserving prior saved fields and names. Matching beta67 clients are required for synchronized Pull edits. RL/assist-before-combat and sample isolation rules remain. Silent timer starts and configured deadline audio/countdown are unchanged.
Details: Development/RELEASE_0.1.0-beta67_HU.md. Live client rendering/audio/network/secure casts are not verified by offline tests.

Raid Cooldowns 0.1.0-beta66 / 2026-11-27
All scheduled calls start silently. Future task deadlines cannot emit early sound/voice; advance messages stay visual and queued advance/final phases cannot merge audibly. Local DBM/transfer/buff/encounter test buttons and demo launches omit their menu-click sound. Buff reminder bars begin visually during the refresh window; configured countdown occurs near actual expiry, final warning/audio when missing. Early refresh cancels the old bar. This fixes premature Horn of Winter audio.
RL plan now groups Pull / Event / Panic / General, wraps full provider rotations and grows rows within the compact scrolling window. No fixed timestamp is invented for conditional events.
MD/Tricks are independent per-caster recurring tasks. Every opening targets MT; MD stays on MT. Each rogue has a separate In Combat choice: automatic highest eligible observed DPS or manual target. No forced 10-second Tricks queue. Class/spec/role recommendations are marked uncertain when data cannot prove the ranking.
Target arrows edit compatible existing task policies. Event victims stay event-driven. Only RL/assist can edit this window before combat; sample testers edit an isolated plan. Clicks are revalidated for role, target and mode.
Per-rogue choices add raidTricksTargets inside existing saved data and an L policy record; existing targets are retained as legacy defaults, explicit per-rogue Auto takes precedence. Use matching beta66 MRC clients for shared per-rogue edits. SavedVariables names/schema, addon roots and existing command IDs are retained.
Details: Development/RELEASE_0.1.0-beta66_HU.md. Offline checks are distinct from live rendering/audio/network/secure-cast validation.

Raid Cooldowns 0.1.0-beta65 / 2026-11-27
Composition: green available, red border + muted icon + [0] missing, gold weaker, blue [?] unknown. Semantic borders survive native hover and recycled cards.
Boss RL summary: compact single-line When / Call / Who-order / Target rows, automatic height, full rotation in tooltip. Only eligible enabled calls and available alternatives appear. Boss and general MD/Tricks no longer duplicate; idle manual defense catalogue entries stay out.
MD always targets the assigned main tank. Tricks opens on the main tank, then may use selected/automatic DPS. Mark MAINTANK in the group. One unique known tank is a fallback; ambiguous/dead MT never silently switches to the current boss victim or off tank. Incompatible old opening/MD-repeat choices stay saved but are ignored.
Notifications: fixed shared AceGUI Slider SetMinMaxValues failure by using numeric bounds. Regression runs the installed MerfinPlus Slider with actual ElvUI dialog and strict numeric WoW boundary; prior beta64 generic-slider fixture missed this error.
Details: Development/RELEASE_0.1.0-beta65_HU.md. No live deployment or live rendering/audio test.

Raid Cooldowns 0.1.0-beta64 / 2026-11-27
PallyPower now follows class-wide priority: give the first available priority, then the next uncovered blessing. With four capable providers, every player gets all four distinct blessings, including fourth-priority effects. Automatic Greater defaults are shared by class; normal exceptions are reserved for explicit overrides or missing Greater capability. The tank's own Greater Sanctuary stays first. Planning > Class blessing priority exposes the order; '1 normal' means one recipient exception, never spell rank. Priority coverage and all-four coverage are separate counters.
Raid composition uses compact single-line rows, 18px icons and provider counts. Details are collapsed until selected. Combat Res is always shown with Rebirth, Soulstone preparation and Reincarnation self-res; the remaining 37 cooldowns are optional. Divine Sacrifice is the action label; DG capability still requires the Divine Guardian raid effect/talent.
Notification defaults are contextual: routine buffs/prepot/potions/transfers and other RL calls stay visual/silent; personal/raid defenses use Defensive when a DBM voice pack is selected, otherwise a native warning sound; danger uses the verified carefly clip or DBM3; resurrection/mana/burst get appropriate attention. Timed defensive/burst calls may count down; reactive calls do not invent a timer. Manual overrides remain intact. The countdown uses a whole-second slider (0 = off), bounded by MRC's 5-second support and the selected DBM voice's limit.
Details and verification: Development/RELEASE_0.1.0-beta64_HU.md in the source repository. No live deployment or live rendering/audio test.

Raid Cooldowns 0.1.0-beta63 / 2026-11-27
Raid composition in ElvUI now has categorized icon cards, availability counts, provider details and search. The floating panel shares icon/status/provider cards and uses the ElvUI profile font. All 60 effects and 40 distinct abilities remain available.
PallyPower: N# marks individual normal exceptions in class cells; hover for recipients. A class with normal-only assignments now shows a blessing icon. Current effective coverage and missing blessings are displayed; paladins with no additional useful blessing are marked Aura only. Native normal 0 inherits Greater in the player editor. Turning one player Off preserves other recipients that inherited Greater through a zero entry.
Notifications use a native tree: defaults, class abilities, encounter tasks, buff reminders and utility. Settings keep their existing saved keys and inheritance. Each leaf has separate own/RL DBM test and stop buttons. A timed local test demonstrates advance warning, bar, 3/5-second spoken countdown and final use now after 5 seconds. Reactive tasks test their immediate channels. No pull, network request or PallyPower edit is generated.
Full details: Development/RELEASE_0.1.0-beta63_HU.md in the source repository. Actual in-client rendering/audio remains a separate live check.

Raid Cooldowns 0.1.0-beta62 / 2026-11-27
ElvUI configuration now uses a tree. /mrc help opens the searchable HU/EN reader inside the same configuration; it keeps an already open configuration open.
/mrc comp toggles the current-composition panel: 60 Buffs/Debuffs/Utility/Crowd Control effects, plus 40 distinct existing MRC cooldown/ability casts. Click for providers, hover for details. Unknown talent or pet evidence stays unknown. Capability is not current readiness or active aura coverage. Existing raid planning is unchanged.
EC > Notifications configures each task/call: own and other/RL preferences, warning, DBM sound, voice, advance warning, timer bar and spoken countdown. Task > ability > defaults inheritance. Own calls cannot be disabled; reactive calls need an immediate channel. Other/RL calls may be disabled. Test channels is local and does not send requests.
Boss panel: click a boss to select preview and open its RL summary; right-click opens only the read-only summary. RL plan in the header toggles it. The summary lists current triggers, calls, targets and numbered provider rotations; conditional calls have no invented timestamp.
Paladin automatic allocation compares real spell/talent strength and preserves useful blessings for uncertain DK/Feral roles. Only explicitly maintained adequate alternatives replace Might/Wisdom. Transient observed auras do not remove them. Scarce aura providers, tank Sanctuary/Devotion and known normal/Greater limits are respected. Existing manual holds, native PallyPower authority and combat deferral remain.
DBM integration reserves bar capacity, retries failed/filtered timer starts and warning submissions, accepts distinct simultaneous manual calls, combines simultaneous own warning text and queues other/RL warnings. Native DBM global filters remain authoritative. Diagnostic submission is not proof of rendering/audio playback.
Install all 40 folders together. Full notes and verification: Development/RELEASE_0.1.0-beta62_HU.md in the source repository. Live-client rendering/audio/DBM-MRT pull and secure casts still require in-game validation.

Raid Cooldowns 0.1.0-beta61 / 2026-11-25
The boss panel opens on supported dungeon and raid entry. Grouped visibility includes five-player parties. Zone detection also checks the localized zone name after loading.
All party and raid members can monitor cooldowns. On a cooling-down ability, the icon shows the next recovery time. The party leader or raid leader/assist can send manual requests. Solo controls and sample previews remain available.
In ElvUI select the settings page from the dropdown. Display, position, layout and preview controls are grouped, and the command panel ability list can be filtered by class.

Raid Cooldowns 0.1.0-beta60 / 2026-11-25
General cooldown assignments run on bosses and trash in party and raid instances.
MD and Tricks open on the assigned tank and follow the caster's cooldown. Hysteria uses its physical DPS priorities. A low-health tank can receive a personal defense call followed by external Lay on Hands if its personal defenses are exhausted. Mana support and Rebirth follow the existing thresholds and role priorities.
Each participant shows its own DBM warnings according to Player or RL view. Update all participating MRC clients for party cooldown and tank defense reports.

Raid Cooldowns 0.1.0-beta59 / 2026-11-25
Protection paladins receive their own Greater Blessing of Sanctuary first when known. A normal Sanctuary or another capable paladin can cover the tank when needed. The MRC editor protects the last Sanctuary assignment, including class changes and individual exceptions. Party members still control other blessings. External PallyPower edits that leave a managed tank uncovered are corrected outside combat. Assigned buffs require a player cast.
Install all 40 folders together. See Development/RELEASE_0.1.0-beta59_HU.md in the source repository for the five-client tests.

Raid Cooldowns 0.1.0-beta58 / 2026-11-25
Solo/party PallyPower: automatic role priorities and manual edits now work outside raids.
Solo applies locally without addon messages. Any party member may edit; raid requires RL/assist.
Receiving MRC also accepts ordinary party members with native PallyPower installed.
PP-only peers retain their own authority/freeassign rules; delivery is not acknowledged.
Keep the core and its 39 sibling addon folders under Interface/AddOns. Entering a supported zone or selecting it in the editor loads its module. In a city the general assignments work with the core alone.
The 9 Wrath raid packs retain the existing assignment and saved rule IDs. Another 14 packs provide earlier raid boss navigation.
All 16 Wrath heroic dungeons have one boss-specific mitigation or utility assignment, tested against local DBM pull and combat-log events. The dungeon navigation panel covers 65 encounter entries. Normal dungeons retain navigation and pre-pull Soulstone support.
Any party member can edit group assignments before combat. In a raid the leader and assistants can edit. Shared changes apply to the group session. Personal presets and the local Player/RL warning view are independent.
Each MRC renders warnings through its local DBM. The general assignment overview and the personal action panel also show the active heroic dungeon request. A five-player sample can replay it locally.
Install all 40 folders together. Group editors and clients receiving heroic dungeon assignments should use beta58.
Release checks and coverage are documented in Development/RELEASE_0.1.0-beta58_HU.md in the source repository.

Raid Cooldowns 0.1.0-beta57
EC > Raid Cooldowns > Panel test / sync > Encounter event test.
Choose sample raid, 10/25, boss and player using the existing controls. Start a synthetic two-cycle event sequence, or inject the next event now. Toggle simulated casts, or select own-only calls for the next run. Scrollable event/assignment log. Stop or live combat terminates the test.
Uses isolated production assignment/timer/event/observation/DBM code. Not an actual boss timing replay; no real DBM boss-detection, network or health/mana simulation. Navigation-only bosses without templates are rejected. Live state, pull history and RaidFails exports stay untouched. The sample panels remain roster previews; the event test's assignments are in its log.
All MRC special warnings now begin [MRC]; tests begin [MRC] TEST:. DBM's own boss warnings are unchanged.

Raid Cooldowns 0.1.0-beta56
ONE ADDON CLIENT IN THE RAID
Local PallyPower is optional, including for a non-paladin RL. The built-in adapter receives native PLPWR reports and sends authorized edits. Remote paladins need compatible PallyPower or MRC to receive assignment data. No addon can force another player to cast.
Without MRC reports, level-80 raid abilities can use class/spec estimates, marked ~ in the command count and tooltip. Observed casts start their cooldowns. An estimate is not confirmed readiness, a known talent or evidence of a missed cast. Unknown tank personal defenses are not assumed exhausted.
Raid observer mode shows local DBM calls even when the assigned player has no MRC. Remote DBM delivery requires their MRC. Existing full-raid display defaults to raid calls unless My calls was explicitly selected. Pull history now records local warning submission/filter reasons; dbm_submitted is not proof of visible rendering.

23 targeted offline regression checks plus full suite passed; no live installation or rendering test. See Development/AUDIT_RAID_20261124_HU.md.

Raid Cooldowns 0.1.0-beta55
Icon-only boss panel: optional boss name in mouseover tooltip. N/HC plan badge remains visible in icon-only mode. RL/assist edits before combat; members view only. Planned difficulty is separate from observed K:N/K:HC kills and never changes actual instance difficulty or combat timing. ICC/ToC/Halion support heroic planning; Ulduar hard modes are not Heroic difficulty.
Authenticated NH updates and late-join NQ snapshot, 10/25 scoped persistent plans; sample/local/party H packets are isolated. Existing raid selector unchanged.
36 new targeted checks and full Lua 5.1 regression suite passed; no live-client test or installation.

Raid Cooldowns 0.1.0-beta54
ElvUI Transparent boss rows with cropped ability icons, raid heading, selected accent border and N/HC kill status. Separate icon/font/row sizes, columns and icons-only layout. Existing Raid assignments raid selector also drives sample panels and local/party test; no duplicate raid picker or forced ICC reset.
Navigation covers 23 original-client raid instances (WotLK + 14 Classic/TBC lists generated from installed DBM metadata). Existing WotLK CD templates remain; additional boss lists do not invent encounter-specific timing rules. DBM kill mapping supports the additional lists. Icons use a boss-associated DBM spell, with a dragon-head fallback.
99 targeted offline checks and full regression suite; live rendering not tested, no live installation.

Raid Cooldowns 0.1.0-beta53
Observer access: PallyPower read/refresh without officer rank, self/all DBM calls, command readiness/count/cooldown/tooltip independent of rank. Live assignment edits and command requests still require RL/assist.
Raid bosses EC panel: explicit next-boss preview, officer destination sharing, observed N/HC kill markers. No synthetic encounter starts. Saved-instance markers are limited to observed kills; unknown lockouts are session-only.
Panel test / sync EC tab: local serialized receiver or opt-in party peers (party leader sends). 10/25 sample, boss/player selection, PallyPower cell edits, DSAC countdown overlay and DBM call test, receiver acknowledgements. Dedicated MRCTest channel modifies temporary samples only, never native PallyPower or live plans. Both clients must enable party test; stop before combat. This tests panel data exchange, not native PLPWR delivery or actual DBM encounter detection.
No live installation or live-client verification in this release.

Raid Cooldowns 0.1.0-beta52
Consumable role/spec review: tank priority; Blood DK unknown-role tank default, explicit DPS respected; local role override and resolved-profile display. Holy paladin Distilled Wisdom; tank Protection elixir, bear Guru battle elixir; Shadow Wild Magic prepot. Flask coverage requires the selected flask or configured matching elixir pair, not any flask. Manual item choices preserved.

Raid Cooldowns 0.1.0-beta51
Leveling characters use learned class buffs at their learned rank. Added Hawk/Monkey, Frost Armor and Demon Skin fallbacks. Empty locked live command panel is hidden; unlocked anchor has neutral text. Level 80 automatic raid consumables are not suggested below 80; explicit choices remain available.

Raid Cooldowns 0.1.0-beta50
Bidirectional native PallyPower edit synchronization: post-receiver and local editor hooks, manual hold, CLEAR propagation, authoritative empty assignments, outgoing queue self-echo protection. Requires compatible PallyPower loaded for native assignment storage/receiver.

Raid Cooldowns 0.1.0-beta49
Resource-specific HU/EN tooltip reason: mana, rage, energy, focus, runes or runic power. Spell resource type preferred; current player power type fallback.

Raid Cooldowns 0.1.0-beta48
Buff spells only request refresh when usable: resource shortage, unavailable spell or real cooldown suppresses activation, warnings and DBM countdowns. Icons remain visible with the reason in the tooltip; recovery reactivates normally.

Raid Cooldowns 0.1.0-beta47
Solo command panel reuses spell/talent definitions while refreshing live cooldowns. Unchanged capability heartbeats no longer dirty the UI. Consumable warnings/countdowns are silent solo, optional (default off) in party; icons remain. Raid behavior unchanged.

Raid Cooldowns 0.1.0-beta46
Rogue poison buttons: Instant IX main hand / Deadly IX off hand defaults, separate editable item choices, item/spell icons, secure click applies item to slot 16/17. Existing positive shared choice preserved. Sample never casts.

Raid Cooldowns 0.1.0-beta45
Buff watch sample owner fix: default to a sample of your own class, never the first paladin tank. Other classes require explicit test-player selection. Live mode always follows your own character.

Raid Cooldowns 0.1.0-beta44
Compact Paladin buff panel: one recommended Seal, tank-only Righteous Fury, assigned aura, class-badged Greater Blessings and recipient tooltips. Redundant normal exceptions omitted. Seal is read-only during combat; use your action bar for phase changes. Other prepared cast buttons remain clickable.

Mortoize's Raid Cooldowns 0.1.0-beta43
WotLK 3.3.5a / Interface 30300 / Lua 5.1
Requires ElvUI and DBM-Core. Optional: InspectData, Raid Fails.


CURRENT beta43 / AKTUÁLIS beta43
Saját kiosztói buffok, más címzetteken is; más class buffját nem teszi a saját panelre.
Egy food gomb: egyéni étel vagy Fish Feast választható, tényleges Well Fed-idővel.
Szerep szerinti, felülírható fogyóeszköz-alapok; flask vagy battle+guardian pár.
Potion: valódi DBM prepot-jelzés, buffidő + CD, harci használati korlát és mana-küszöb.
RoleUISync 0.4.5: mindhárom panel geometriája, új kézi forrásmentés szükséges.
A korábbi 0 / Csak emlékeztető választás megmarad; automatikához használd az alapok gombot.
Own-provider buff tracking includes assigned recipients. One configurable individual-food / Fish Feast button.
Editable role defaults, potion effect + item cooldown, actual DBM prepot timing and combat-use guard.
All three panel geometries require RoleUISync 0.4.5 and a fresh source capture. Item choices remain local.
Offline tested; no live deployment or client test. Restart client for the new Consumables.lua file.

PREVIOUS beta42 / ELŐZŐ beta42
- Buff watch / cast panel: independent Solo, Party and Raid switches, no encounter required.
  Gray while covered, active when missing/expiring; native DBM expiry timer cancels on renewal.
  Eight-second TEST expiry, sample actor selector, no sample casts or messages.
- Paladin casting follows blessing/aura assignments and exceptions; role/boss/phase Seal choice.
  Crusader is a separate travel Aura. Prepared secure spells/targets stay fixed in combat.
- Command panel ready/known counts, named provider tooltip and native cooldown sweep.
- Rebirth: automatic dead tank > healer priority, confirmed ready druid only; DPS by RL/assist.
- Soulstone: BEFORE PULL ONLY, healer default / tank selectable, distinct warlock recipients,
  existing Soulstone respected; creation/application reminder and combat-blocked buff button.
- Per-encounter healer mana settings (LK 70%); leader policy synchronizes overrides.
- RaidFails API2: evidence/revisions/corrections, known local opportunity vs unknown remote data.
- All peers need beta42 for these features. Full client restart after installation loads new files.
- Complete offline suite and 67 new targeted checks passed; live client/raid not tested.
- Details: in-game help chapters 9-10 and Development/RELEASE_0.1.0-beta42_HU.md.

MAGYAR VÁLTOZÁSOK
Buffpanel solo/party/raid helyzetre külön kapcsolható; encounter nélkül is működik.
Bufflejárat: valódi DBM-visszaszámlálás, aktív gomb, újrabuffoláskor leáll és szürkül.
Paladin blessing/aura-kiosztás és játékoskivételek, szerep/boss/fázis szerinti Seal-ajánlás.
Vezérlőpanel: kész/ismert darabszám, kiosztók tooltipben, legkorábbi ismert CD körrel.
Rebirth: tank, majd healer automatikusan, DPS csak RL/assist kérésre.
Soulstone: kizárólag pull előtt; healer az alap, tank választható. Több lock külön címzettet kap.
A már kiosztott SS-t nem kéri újra, harci kérés és buffgomb-használat tiltott.
Mana bossonként állítható (LK 70%); RaidFails API2 bizonyítékalapú eredményküldés.
Új fájlok miatt telepítés után teljes kliensújraindítás. Élő telepítés/próba nem történt.

MAGYAR
/mrc: raid kiválasztása, külön bosspanelek és Általános panel a natív ElvUI-ban.
Játékosonként aktív kapcsoló és sorrend; saját vagy mindenki feladatainak nézete.
Raid/CD: ikon, képesség és játékosok egy kompakt sorban.
10/25 fős minta csak névsort és kiosztást mutat, nem szimulál harci eseményeket.
9 raid, 57 boss, 358 bossfeladat és 2 közös állapotfüggő support.

Minden bosshoz Heroism/Bloodlust feladat. Alap: Marrowgar/Festergut/Rotface
nyitás +10s; Deathwhisper P2, Putricide P3, Sindragosa P2 és Lich King P3 +8s;
Saurfang Frenzy / Anub'arak Leeching Swarm esemény; más bossnál /mrc hero.
A feladatnál módosítható: sablon / pull után 5-300s / vezetői hívás.
/mrc hero: aktív encounterben a vezető 5s múlva hívja a még nem indított burstöt.
Pullonként egy hívás; Exhaustion/Sated mellett nincs kiosztás.
Lana'thel: Fear Ward mindig saját magára, Incite Terror előtt 8s;
nem állítható másra. Tremor alcsoportonként, fear előtt 3s, saját shamanhoz.
A totem hatótávját a játékos biztosítja; nincs automatikus cast vagy dispel.

A beta18 hideg raidtag-szinkronhibája javítva: előzetes kézi élesítés nélkül
fogadja az egyező helyi DBM-pull tervét. A korai időzítő és annak pause/resume
állapota megmarad; wipe utáni késői tervet elutasít. Elavult hívás nem szól.
Minden résztvevőn beta20+ szükséges az új katalógushoz és burst-beállításokhoz.
A kapott vezetői beállítások nem írják felül a saját mentést.

Tank: saját védelmi CD először; external csak frissen igazolt kimerülés után.
Ismeretlen adat nem kimerülés. ES burst-segítség, nem fenntartás; nincs PW:S-jelzés.
Healer mana: encounterenkénti alap, általános felülírással, tank LoH: alap 25% élet; küszöbök 5-80% között állíthatók.
Élő CD-adat csak raidtagság + raidinstance + aktív helyi DBM-encounter mellett.
InspectData közös snapshot, külön inspect-sor nélkül.
UI HU/EN választható; harci warning mindig angol és natív DBM.
/mrc test: 18s DBM-csomag; /mrc done: leállítás; /mrc move: DBM-mozgatók.
Súgó a natív konfigurációban. A beta22 opcionális átlátszó vezérlőpanelt is ad.
Offline tesztek sikeresek; beta19 élő render/FPS és valódi többklienses raidpróba nincs.

ENGLISH
Use /mrc: select raid, then a separate boss panel or General in native ElvUI.
Compact player rows support ordering and individual active switches; My/Everyone views.
Raid/CD shows icon, ability and players on one row. Samples are roster-only.
All 57 bosses have one burst task. Template defaults are opening, DBM phase/event,
or leader command /mrc hero; select After pull for a 5-300 second delay.
The leader command schedules an unused burst task in 5 seconds during an encounter.
One call per pull, respecting Exhaustion/Sated. All peers need beta20+.
Lana'thel: Fear Ward is always self-cast by the assigned priest, 8s before Incite Terror.
The target cannot be changed. Tremor is assigned per subgroup, 3s before fear.
Players must cast manually and ensure totem range; dispelling is not automated.
Cold followers now receive matching locally observed DBM encounter plans without
manual arming. Opening timer evidence survives sync; late post-wipe commits are rejected.
Personal tank defenses precede externals; unknown cooldowns never prove exhaustion.
Healer mana uses per-encounter defaults, tank emergency LoH default 25% health, configurable 5-80%.
Live cooldown telemetry only runs in a raid-instance encounter. Shared InspectData cache.
UI is HU/EN; combat warnings/countdowns use native DBM and always English.
Offline checks passed. Live rendering, FPS and real multi-client beta19 tests remain pending.

Beta20: Putricide Gaseous Bloat (red ooze) assigns Hand of Protection to the observed non-tank target, with a named native DBM warning. All peers need beta20+.
Beta20: Putricide piros ooze célpontjára HoP-feladat, tényleges debuff-célpont alapján. A boss paneljén sorrend és aktív kapcsoló állítható.

Beta21: natív PallyPower lap az ElvUI-ban. Több paladin, role/spec prioritások,
Greater class-alap + egyéni normál kivételek. Tankpaladin: fix Devotion és Sanctuary.
Encounterválasztás vagy boss célzása harc előtt váltja az auratervet; combat alatt
nincs PallyPower-írás. A paladinok továbbra is kézzel buffolnak/aktiválnak aurát.
Az aktuális raidvezető a natív PLPWR protokollon állítja a társak PallyPowerét is.
Kompatibilis PallyPower itt és a paladinoknál szükséges; a fogadó paladinoknak
nem kell Raid Cooldowns a PallyPower-üzenetekhez. Natív v3.2.20-val ellenőrizve.
Képességek: PallyPower-jelentések; szerep/talent: közös InspectData, saját inspect nélkül.
Ismeretlen vagy hiányzó kapacitás látszik. Általános prioritás, nem gear-optimalizáló.
Másik aktív BlessingCommander esetén írás szünetel. Nincs háttér-polling;
eseményekre összevont újratervezés, csak változott beállítások, ütemezett küldés.
Az offline saját/valódi PP-fogadó teszt sikeres; beta21 élő render/raidteszt nincs.

Beta21: native ElvUI PallyPower panel, multiple paladins, role/spec priorities,
Greater class defaults and individual normal exceptions. Protection paladins keep
Devotion and mandatory first-priority Sanctuary. Pre-pull target/encounter selection
changes aura plans; no PallyPower writes in combat and no automatic spellcasts.
The raid leader configures peers through native PLPWR. Compatible PallyPower is
required; receiving paladins do not need Raid Cooldowns for these assignments.
No independent inspect or idle polling; coalesced events and paced differential writes.
See the bilingual in-game PallyPower help for priorities, exceptions and limitations.

Beta22: EC > Raid Cooldowns > Vezérlőpanel. Átlátszó, mozgatható képességikonok
és sorba rendezett kattintható játékosok. RL/assist kérése a kijelölt játékosnál
angol natív DBM-warning: Divine Sacrifice - use now! / Heroism / Bloodlust - use now!
Externalhoz a kívánt raidtag legyen a célpont; tanknál a saját CD-k elsőbbsége marad.
Saját tank-CD-sorok is bekapcsolhatók a Képességek között (alapból rejtettek).
Nincs auto-cast. A kézi kérés nem lépteti/foglalja az automatikus feladatsort.
Kéréshez mindkét oldalon beta22+, DBM-Core és helyben megfigyelt közös encounter kell.
EC: megjelenési feltétel, RL/assist nézet, méretarány, láthatóság, ikon-/névméret,
soronkénti létszám, képességszűrő, rögzítés és pozíció-visszaállítás.
Előnézet: 10/25 -> ikon/név kattintása: helyi TEST DBM-warning, nincs raidüzenet.
Előnézet vége / valódi raid visszaállítja az éles névsort. Valódi pull leállítja a próbát.
DBM-Core továbbra is kötelező TOC-függőség. PallyPower csak pull előtt tervez újra.
Offline suite sikeres; beta26 élő render/raidpróba és telepítés még nem történt.

Beta22: EC > Raid Cooldowns > Command panel. Transparent movable spell-icon rows
with ordered clickable players. RL/assist requests produce native English DBM
warnings on the selected caster. External requests use the officer's raid target;
personal tank defenses still take precedence. Optional personal defense rows.
Configure visibility, size, opacity, columns and movement in EC. Preview 10/25
creates local TEST warnings only: no raid communication, encounter or automatic cast.
Both ends need beta22+ and a matching local DBM raid-instance encounter.
Manual requests do not advance/reserve the automatic rotation. Live testing pending.

Beta23: PallyPower icon matrix with native scrolling tabs; authorized peer edits survive automatic refresh until scope change or explicit apply. Command icon left/right, handle top/bottom/left/right; tight panel bounds. Offline tested, live render pending.

Beta24: EC > Vezérlőpanel > Mozgatófogantyú megjelenítése. Kontrasztos húzósáv, feloldva raiden kívül is látható. Képességoszlopok 1–8; játékosnevek kikapcsolhatók. Ikon az első friss, CD nélküli jelöltet kéri; ismeretlen CD nem kész. Hero/BL: bármely élő online raidtag Exhaustion/Sated állapota tiltja, ismeretlen láthatóság szintén; küldő/fogadó ellenőrzés. Nincs új háttérpoll.

Beta25: ha minden jelölt CD-n van vagy nem igazoltan elérhető, az ikon szürke és tiltott. Kattintáskor újraellenőrzés, kérés nélkül. Elérhető jelöltnél visszaszíneződik.

Beta26: megszakított panelhúzás nem blokkolhatja a visszatérést; halott/offline jelöltek szürkén megmaradnak. PallyPower minden jelen lévő classhoz minden ismert képességű kezelt paladinnak blessinget oszt, ismétlődést is engedve. Üres normál kivétel az örökölt blessing ikonját mutatja; natív tooltip teljes spellnévvel.
Hand of Freedom: célzott panelkérés és tíz encounter automatikus tankfeladata; öt külön kézi template. Kérésekhez mindkét MRC kliensen beta26+ kell. Részletes 57-encounter audit: Development/FREEDOM_AUDIT_HU.md. Élő telepítés/render ebben a kiadásban nem tesztelt.

Beta27: csak hasznos és nem duplikált blessing; üres csak további hasznos buff hiányában. Saját Sanctuary és tank-spec spellbook/talent alapján is felismerve. Egy kiválasztott játékos, közvetlen blessingválasztó, külön kis tervezőlapok. Három térköz-csúszka. Solo saját képességek; partyban kézi kérések (beta27 mindkét oldalon), automatikus bossidőzítés nélkül. Party CD-lekérdezés csak látható panelnél, 8 másodpercenként; rejtve nincs kezdeményezett forgalom. A beta26 ismétlődő blessing-szabályát ez felülírja.
Beta27: useful unique blessings; empty only when no additional useful blessing is available. Local Sanctuary/spec verified from the spellbook/talents. One-player editor and small planning tabs; three spacing controls. Solo self prompts and manual party requests (beta27 on both clients), without automatic boss timing. Visible party panels query cooldowns every 8 seconds; hidden panels initiate no queries. Offline verified; live game testing pending.

Beta28: Sanctuary normál és Greater spellbook-felismerése; kézi blessingváltás a többi kiosztó átrendezésével, duplikáció nélkül. Class-szintű Greater előnyben, szükséges normál kivételekkel. Saját Greater hiánya esetén normál kiosztás; a távoli natív PallyPower-jelentés a blessingcsaládot igazolja, a két változatot nem különbözteti meg. Egyéni nézet ismét teljes classlistás táblázat, 10/25 minta minden PP-lapon azonos. Mana Spring / Battle Shout kézi panelkérés és eseményes, címzettenként megfigyelt maximumrank buffhelyettesítés; ismeretlen erősség nem vált ki talentelt blessinget. Élő klienspróba nincs.
Beta28: normal/Greater spellbook recognition, conflict-resolving manual blessing changes, class-wide Greater preference and necessary normal exceptions. Full player tables by class; consistent 10/25 sample across PP tabs. Mana Spring / Battle Shout panel requests and observed recipient-specific buff coverage. Native remote PP reports do not distinguish normal vs Greater capability. Offline checks passed; live testing pending.

Beta29: szabad kézi blessingkiosztás öt állapottal: Ki → Might → Kings → Wisdom → Sanctuary. Nincs kézi szűrés/átrendezés; az automatikus terv külön marad. Egyéni Ki valóban kikapcsol, más címzett buffja megmarad. Panel: fel/le növekedés fix bal alsó/felső élről, középről méretezés nélkül. Offline tesztelt; élő próba nincs.
Beta29: manual blessings always offer Off, Might, Kings, Wisdom and Sanctuary, without filtering or rearranging other paladins. Automatic planning remains separate. Individual Off preserves others. Panel grows up/down from a fixed bottom/top-left edge. Offline tested; live pending.

Beta30: alapminta Protection paladin + Blood DK tankkal; 10 fő 2/3/5, 25 fő 2/5/18 tank/heal/DPS. Sanctuary/Devotion automatikusan kiosztható. A mintabetöltő gomb a bekapcsolt vezérlőpanelt automatikusan megnyitja, kattintás csak helyi TEST DBM, kikapcsolt panel nem nyílik ki. Valódi raid visszaállítja az éles megjelenítési feltételeket.
Beta30: balanced sample compositions with Protection paladin and Blood DK tanks, automatic Sanctuary/Devotion. Sample loading automatically opens the enabled command panel in isolated TEST mode. Real raid clears preview mode. Offline tested, live pending.

Beta31: a Pozíció rögzítése húzás/lenyomott egér mellett is azonnal elrejti a fogantyút. A mozgatógomb második kattintásra befejezi a mozgatást. Mintamódban is működik.
Beta31: locking immediately stops dragging and hides/disables the handle even with the mouse held down. The move button toggles movement off on the second click, including samples.

BETA32: MD / Tricks / Hysteria per-boss opening + recurring assignments, automatic DPS targets, real-CD DBM countdown, command-panel requests and isolated countdown test. All peers need beta32+. Raid roster changes and instance entry rebuild assignments; 10-player G1-2 / 25-player G1-5 only. Manual settings persist. See EC Help and Development/RELEASE_0.1.0-beta33_HU.md for limitations and test evidence.

BETA33: Agreed guild ICC samples: 10 = 2/2/6, 25 = 2/4/19, exact groups. Alternative ability/tank presets stay separate. Hysteria spec priority (Feral first), corrected TEST target, separate warrior shout assignments, manual enemy-target Mark of Blood. New utility requests need beta33 on sender and receiver. See Development/RELEASE_0.1.0-beta33_HU.md.

BETA34: My spell buttons: secure click-to-cast prepared before pull, frozen in combat; dynamic recipients require selecting the DBM target first. Sample player/spec selector, no test casting. Real tank sample pairs, explicit assigned-vs-known shout labels, eight HU/EN help chapters, ElvUI title/color/group ordering matching GearLens. See Development/RELEASE_0.1.0-beta34_HU.md.

BETA35: Own-panel startup enabled (one-time beta34 default migration), explicit Test 10/25 and End test, sample-only actor selector. Shared-style size/scale/opacity, separate gaps, columns, fixed-edge growth and four handle sides. Empty assignment explanation; ACP X-Part-Of: ElvUI in this addon TOC. Secure combat restrictions unchanged.

BETA36 (supersedes beta34/35 casting-panel behavior): My assignments is transparent and NON-CLICKABLE, with an icon and named target. Gray while waiting; colored only during a called task window, gray after cast/completion/expiry. Live = own character and automatically detected boss; sample-only encounter/player selectors and a five-second activation preview. No casting or secure action buttons.
BETA36: Saját feladatok átlátszó, NEM KATTINTHATÓ ikon + célpont. Várakozáskor szürke, csak saját aktív kérés időablakában színes. Élőben automatikus boss és saját karakter, csak mintában encounter/szerepválasztás. Nem castol. Ez felülírja a beta34/35 spellgomb-leírását.
Location preview: exact ICC room names and single-boss floors 3/4/6/7/8; EOE/OS/ONY main boss. Shared floors and other raids require boss-unit or DBM evidence; no guessed coordinate boundaries. Closed-map reads are throttled to two seconds, only when needed by the visible preview; open map is not moved. No new inspect/network/combat timers. Offline tests only; live room/floor validation pending.

BETA37: Saját panel pozíciójavítás: húzás után valódi képernyőpozíció mentése méretarány-helyesen, periodikus állapotfrissítés nem állítja újra az anchort. Rögzítés/elrejtés közben is ment, a fogantyú elrejtése nem tolja el a tartalmat. Offline regresszió: beta36 hiba reprodukálva, 51 célzott ellenőrzés. Élő próba nincs.
BETA37: Personal display drag position normalized to its actual screen edge and scale; idle refresh does not reanchor. Lock/hide ends and saves dragging, hiding the handle preserves content position.

BETA38: Üres saját panel 120x22 (skálázás előtt), rövid Nincs feladat felirat. A fogantyú elrejtése nem mozdítja a panel mentett élét: az ikonok elfoglalják a felszabadult helyet. Ez felülírja a beta37 tartalompozíció-kompenzációját.
BETA38: Empty personal panel is 120x22 before scaling. Hiding the handle keeps the panel edge fixed; icons reclaim its space. Supersedes beta37 content-position compensation.

BETA39: Általános védelmi tartalékfeladatok minden encounterhez: Pain Suppression, Guardian Spirit, Hand of Sacrifice/Protection, Divine Sacrifice/Guardian, Aura Mastery, Earth Shield. A meglévő Lay on Hands állapotfüggő feladat megmarad. Saját panelen csak ismert és engedélyezett képesség, várakozáskor szürke. EC Általános panelen sorrend/kizárás/kikapcsolás. Nincs hozzáadott automatikus időzítés vagy Earth Shield-fenntartás.
BETA39: Shared defensive reserve assignments on every encounter, with normal eligibility/exclusions and gray waiting icons. Existing state-based Lay on Hands remains. No fabricated timers or Earth Shield maintenance.

BETA40: Név előtt ismert célpontszerep: Tank / Alacsony életű tank / Kevés manájú healer; Mana Tide saját group megjelöléssel. Konkrét kéréskor tényleges név, lezáráskor szerepfelirat. A szerep nem számít feloldott célpontnak és nem aktivál ikont.
BETA40: Known target role is shown before a name is available; real requests replace it with the player name. A role label alone never activates an assignment.

BETA41: Egy képesség = egy saját ikon, DG/DSAC összevonva. Saját védelmeknél Saját magam, nem Tank01/02. Várakozáskor szerepfelirat, csak aktív kérésnél konkrét név; használt/lejárt feladat nem takarja a következőt. Kézi tervcélpont ettől nem módosul.
BETA41: One personal icon per ability; self defenses say Self. Waiting uses role labels, active requests use the actual recipient; cast/expired tasks no longer mask subsequent requests.
