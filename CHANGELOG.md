## 0.1.19-RC8 · Magic name lookups

Ready, Magic and Buff Watch reuse resolved Amplify Magic and Dampen Magic names during each pass. Every target keeps its own aura checks. Missing names are retried.

## 0.1.19-RC7 · Combat log and raid workloads

Compare combat log fields in batches. Reuse verified roster comparisons, store only expiry in private Watch scans and reduce Ready and Magic work without carrying results to later refreshes.

## 0.1.19-RC6 — 2027-01-02

- Buff Watch reuses the current eligibility result for its countdown and checks expiry before querying group state. Each panel refresh reads eligibility again.

## 0.1.19-RC5 — 2027-01-02

- Buff Watch resolves each combat Seal choice once per entry and avoids redundant count visibility updates. Alert deadlines and secure actions are unchanged.

## 0.1.19-RC4 — 2027-01-02

- Buff Watch writes the final timer and count once, skipping labels whose current text already matches. Coverage, alerts and secure clicks remain unchanged.

## 0.1.19-RC3 — 2027-01-02

- Buff Watch shares resolved spell names and the player name within one panel refresh. Failed lookups are retried. Unit visibility, aura duration and protected actions keep their existing checks.

## 0.1.19-RC2 — 2027-01-02

- Lua Lab can time Buff Watch coverage, uncached aura scans, refresh decisions and visual updates separately. Player name lookup is shared within each coverage pass. No additional aura reads or changes to protected actions.

## 0.1.19-RC1 — 2027-01-02

- Opt-in Lua Lab measurements for Ready Buffs, Buff Watch, Mage buffs and combat log callbacks. No new cache or native pilot activation. Legacy behavior is preserved.

## 0.1.18 — 2027-01-02

- Stable release based on 0.1.18-RC1. Includes the tested addon behavior with updated version metadata and installation links.

## 0.1.18-RC1 - 2027-01-02

- Plan Amplify Magic and Dampen Magic by encounter and difficulty. Coordinate Tranquilizing Shot by enemy GUID with backup calls and verified dispels. Live raid testing pending.

## 0.1.14-RC1 - 2026-12-17

## 0.1.17-RC1 — 2026-12-26

- Dispatch support recovery by task kind. A living Rebirth target cancels an uncast request without claiming a resurrection; reject unknown thresholds and stale unit identity.
- Actual source/installer transition tests run on Lua 5.1 and LuaJIT. Native gameplay acceptance remains separate.

## 0.1.16-RC1 — 2026-12-26

- Repair audited Hungarian authoring text; preserve original English game names, technical tokens and user/native data.
- Verify actual locale routes in Lua 5.1 and LuaJIT; reject stale reviewed translations and invalid extraction bindings where a catalog is used.
- Native rendering and live raid/server acceptance remain separate.

- Embed the pinned LibMortoizeWrathAPI-1.0 API1/minor1 helper and route actual combat-log callbacks through its guarded native/legacy adapter.
- Preserve complete callback arity, payloads, duplicate events, context ordering, task evidence, capability messages and legacy fallback; native-only ingress remains unqualified.
- Add portable Lua5.1/LuaJIT full-TOC and actual-installer consumer tests. Native raid/FPS acceptance remains separate.

## 0.1.13-RC1 - 2026-12-17

- Adapt EC navigation and topic pages to ElvUI 7; retain setting owners and operational controls.
- Reviewed core: 2026.12.17-Mortoize-RC4; capability-based fallback. Native acceptance pending.

## 0.1.12-RC1

ElvUI7 cohort adapters and compatibility documentation. Ingame acceptance pending.

## 0.1.10-RC2 - 2026-12-14

Adds mandatory Lua 5.1 and LuaJIT 2.1 compiler checks for installer Lua and inline XML scripts, with separate per-function constant budgets and required compiler backends. Existing gameplay behavior, data ownership and runtime compatibility contracts are preserved. This release carries the accepted compatibility task's build safeguards; no new native raid/server or quantitative performance acceptance is claimed.

## 0.1.10-RC1 - 2026-12-11

Reduces repeated premade/policy generation, paces transfer completion and auxiliary fairness, removes empty task iterators and memoizes bounded font signatures. Existing wire protocol, evidence, ACK, task ownership and operational controls remain intact. RC release of the previously installed performance candidate PerformanceS33_20261211_1. The user reports a game test without errors. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.1.9 - 2026-12-10

Fix protected Main Tank assignment during Premade invite/reinvite using an explicit secure click with roster acknowledgement. Preserve subgroup placement and a single Main Tank. Read effective Loot Master context from optional GuildDKP capabilities without changing saved plans or taking over native loot writes. Secure assignment and optional-partner regressions run in mandatory CI. Original WoW 3.3.5a (12340), Lua 5.1. Offline regression evidence is separate from native raid/combat/render acceptance.

## 0.1.8 - 2026-12-09

Stable release of the latest maintained 0.1.7-RC12 candidate, with audited documentation and installer metadata. Original-WotLK APIs, storage ownership, protocols and optional capability contracts are preserved; addon release labels may differ. Required interoperability and product regressions are rerun for this release. Native server/raid/render acceptance is documented separately.

# 0.1.7-RC12 - Whisper help and bridge repair, 2026-12-09

Expanded read-only whisper help, canonical GRM spec/profession input and lossless GS; bounded outcome send completion and recoverable diagnostics. ABI1 minor5 optional capabilities. Local candidate; native client/server acceptance pending.

# 0.1.7-RC10 - remaining raid audit repairs, 2026-12-09

## 0.1.7-RC11 (local candidate)

Unified product display colors in configuration, runtime headings and addon labels; preserve original names, locales and profile fonts.

Validation: portable Lua 5.1 and product CI; native-client rendering remains separate.

Preserve functional diagnostics and export controls when installing documentation and changing language.

# 0.1.7-RC9 — local raid integration repair, 2026-12-09

Always open the required Ready Check response window despite legacy settings/templates; keep its checkbox read-only. Upgrade shared Whisper ABI1 minor4.

# 0.1.7-RC7 — 2026-12-08, local only

## 0.1.7-RC8 — 2026-12-09 (local RC)

Hungarian terminology and help corrections; preserve English WoW terms and multilingual aliases. Bound addon-owned button captions without changing the profile font. Existing gameplay/data/protocol contracts remain unchanged. Offline checks and native-client acceptance are separate.

Native original-client guild membership checks replace detailed roster walks for boolean questions. Shared Whisper library minor3 keeps group/friend paths and local-realm guards; no new mandatory addon dependency. Rank, level and note authorization paths retain their existing checks.

## 0.1.7-RC6 - 2026-12-07 (local, unpublished)



Cold startup retains help chapter metadata; complete help bodies load on first read from an optional addon. All ten languages, saved choices, search and EC help remain supported. Message tables instantiate only on first access per locale. Keep all installer folders together.

## 0.1.7-RC3 — local locale display fix

## 0.1.7-RC5 — 2026-12-07

README and visual identity RC for original WoW 3.3.5a.

- Product-specific gold/blue logo and wordmark, with light/dark artwork and local PNG/SVG assets.
- Centered README header with live CI, prerelease version, client, language, issue and support badges.
- Short features and quick start, direct installer links, ten-language manual navigation and collapsible folder/developer details.
- Existing original screenshots, accepted emblems and upstream credits are retained. The complete logo assets accompany the installable documentation.

This is an RC prerelease. This revision changes documentation, artwork and release-version metadata; gameplay behavior, saved-data schemas and integration ownership are unchanged. Existing localization and searchable EC help are retained. No additional native-client acceptance or live installation is claimed.


## 0.1.7-RC4 — 2026-12-07

Documentation and localization RC for original WoW 3.3.5a.

- Ten selectable UI/help languages: enUS, deDE, frFR, esES, esMX, ruRU, koKR, zhCN, zhTW and huHU; enGB uses enUS. New installations follow the client language and manual choices persist.
- Complete Markdown manuals and chapter-based help inside the native ElvUI /ec tree, with a language selector and cross-chapter search.
- Language names follow the selected UI language and include stable locale codes. This avoids foreign-script-only labels in the selector.
- Addon identities remain unchanged in every language. Hungarian retains English WoW names and established game terminology.
- Buy Me a Coffee support link in the documentation and generated in-game guide: https://buymeacoffee.com/mortoize.
- Existing character/guild data, native client locale, user font settings and integration ownership are preserved. No new automatic financial action is introduced.

This remains an RC prerelease. Additional language catalogs contain machine translation and welcome native-speaker review. Asian-language content requires appropriate font coverage; readable language labels alone do not provide CJK/Hangul glyphs. Native renderer/combat/server acceptance is separate from offline CI. Close WoW, back up your own SavedVariables, install every addon folder from the ZIP, and restart the entire client. Do not copy someone else's WTF files.


Language names follow the selected UI language and include ASCII locale IDs. Addon names and colored version headers retain their original English identity in every locale. No font/profile, GetLocale, protocol or SavedVariables change.

## 0.1.7-RC2 — local documentation packaging

Bundle all public root Markdown referenced by the manual. Repository source/license links remain usable from the installer. Previous unpublished candidate archives are retained. Runtime behavior is unchanged.

# Changelog

## 0.1.7-RC1 — local, unpublished

- Added all original WotLK client locales plus Hungarian, automatic client matching and manual selection.
- Added complete multilingual Markdown guides and EC chapter/search readers.
- Kept native data, player text, original dependencies and English WoW terminology in Hungarian.
- Offline verification and local packages only; no GitHub publication or live deployment.

## 0.1.6-RC2 — 2026-12-06

Publication packaging release: documented source, explicit installer manifest, component notices, portable regression checks and automatic prereleases. Existing gameplay behavior and saved-data ownership are preserved.

# 0.1.6-RC1 – Whisper commands

Shared registry/help, explicit main/alt versus DKP-bank requests, original authorization and balance reply compatibility. Full restart and coordinated update required.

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

## 0.1.2-RC5.1 — 2026-12-03

## 0.1.3-RC2 — 2026-12-03

Legacy Visual Plan import is owned by MRC; the retired MTR addon is no longer shipped or required. Native MRC library data and newer UIDs are preserved. Package: `Mortoizes_RaidCooldowns_v0.1.3-RC2.zip`. Validation and release proof: `_Knowledge/RC2Repairs_20261203/REPORT_HU.md` in the canonical collection. This RC2 package is not automatically deployed. Earlier dated reports below retain their original scope.

Own death and personal combat exit preserve encounter countdowns and observation while the group/DBM fight continues. Confirmed all-online-members death ends WIPE; own Release ends the local pull immediately even with survivors. Release uses positive native ghost state, with event and periodic recovery; no DBM group wipe or new wire message is sent. A released observer cannot rejoin from stale callbacks/packets, while a genuine later pull after recovery can start. Pair with Raid Fails 0.8.1-RC2.1 for the same local closure and immediate observation stop. Existing RC5 fixes remain. Evidence: Development/RC51/REPORT_HU.md. No live deployment.

## 0.1.2-RC5 — 2026-12-03

Post-raid corrections: Ready Check shows the initiator as ready, native responses and final results, and clears results on close. Holy paladins stay on Devotion Aura, including manual matrix controls and AM eligibility. Native Pull repairs local receipt and retries an unacknowledged native packet at most twice with remaining time; unavailable/failed commands do not consume the next click. Boss targeting can release a demonstrably ended stale encounter, while active combat and explicit samples remain protected. Kill/wipe clears encounter contexts, all owned countdown queues and pending pulls; post-encounter buff bars cannot restart until a new pull/combat. Raid Fails integration preserves task/spell/target/instruction and readable unknown reasons. Update Raid Fails to 0.8.1-RC2 for dynamic ICC/RS difficulty agreement and the actual Assignment view. No automatic blame/DKP, dependency, schema or wire change. Evidence: Development/RC5/REPORT_HU.md. No live deployment.

## 0.1.2-RC4.1 — 2026-12-02

Hunter mana management now requests Aspect of the Viper at low mana and the assigned aspect after recovery. Defaults are 30% / 90%, configurable under EC > Buff watch / cast panel > Hunter aspects > Viper mana recovery. Two separate fixed secure buttons are prepared out of combat; only recommendations change in combat. Observed Viper holds the recovery phase between thresholds. Manual early return above the low threshold is respected, and each continuous need alerts once. Unknown mana/auras stay silent, unlearned Viper is excluded, and sample settings are temporary. Earlier RC4 fixes remain. Offline validation: Development/RC41/REPORT_HU.md. No live deployment.

## 0.1.2-RC3.1 — 2026-12-01

Entering a supported raid or dungeon selects its first applicable boss and loads that boss's existing settings through the ordinary selection path. Normal dungeons skip heroic-only bosses. Cold login, late instance data and module recovery are covered; duplicate zone/roster/world events preserve later manual choices. An active encounter remains authoritative. Entry selection is local and never starts a pull or publishes a shared destination. The existing background reconciliation handles delayed data without a new timer.

RC3 blessing priorities, both addon-status interfaces, talent planning, clear-all marks and Calendar API v1 are retained. Offline evidence: `Development/RC31/REPORT_HU.md`. No live deployment.

## 0.1.2-RC3 — 2026-12-01

Automatic blessing matching preserves coverage and mandatory tank Sanctuary, then assigns earlier class priorities to detected MRC/PallyPower users before comparing numerical strength. Addonless providers retain useful later work. Both the ElvUI assignment matrix and standalone PallyPower overview show explicit red NO MRC/PP badges, with an initial checking state and manual-delivery advice. Valid MRC presence or PallyPower reports establish presence; talent data alone does not. Roster departure resets presence evidence, and deferred data requests resume when their existing rate limit expires.

RC2.1 talent-based learned-spell planning, earlier mark clearing, manual protections and Calendar API v1 are retained. Offline evidence: `Development/RC3/REPORT_HU.md`. No live deployment.

## 0.1.2-RC2.1 — 2026-12-01

The blessing planner uses the existing shared InspectData talent snapshot, including the last known validated guild build. Spells available at the character's level are assumed learned. Blessing of Sanctuary and Improved Blessing of Might/Wisdom now determine actual assignments even when the recipient runs neither MRC nor PallyPower. Original 3.3.5 DBC levels determine normal/Greater ranks. Direct spell reports and the local spellbook retain priority. The local matrix shows every assignment; addonless recipients can be told their work manually.

RC2 mark clearing, manual protections and Calendar API v1 are preserved. No additional inspect requests, shared provider writes or dependency changes. Offline checks and release details: `Development/RC21/REPORT_HU.md`. No live deployment.

## 0.1.2-RC2 — 2026-12-01

Party blessing tasks include paladins without MRC/PallyPower reports, with an explicit unconfirmed baseline Might/Wisdom/Kings plan. Real capability reports override the fallback, including negative reports; Sanctuary, aura skills and talent improvements are not inferred. Late authenticated MRC presence recovers automatic own-provider rows without releasing genuine manual edits. Raid Tools Clear removes all eight marks on every mouse button, without requiring a target. Calendar API v1, persistence, combat guards are retained. All 42 bundled addon TOCs use the RC2 release version.

Offline checks and release details: `Development/RC2/REPORT_HU.md`. No live deployment.

## 0.1.2-beta1 — MRH Calendar bridge, 2026-11-30

Added optional public Calendar API v1 for MRH event-scoped candidate snapshots, private import previews, saved-plan revision export and invitation preparation. MRC remains the only Premade/template/invite engine. Standalone plans and active invite snapshots retain their behavior; MRH cannot start invitations. Main addon version advances; unchanged child addon versions and the original dependency/SavedVariables declarations are retained.

Validation: existing full regression plus MRH actual-Premade and multi-client tests; exact runtime mapping/package checks. Evidence: sibling Mortoizes_RaidHelper/Development/Implementation. No live install or WTF change.

# Changelog

## 0.1.1-RC1 — 2026-11-30

RC1 promotion after the user reported successful client testing of 0.1.0-beta101. New patch version and package; runtime behavior unchanged. Version identifiers and current release documentation updated. No live deployment; previous versioned archives preserved.

## 0.1.0-beta101 — 2026-11-30

- Fully include Raid Cooldowns in the installed-addon ecosystem audit. Classify old/unknown GLS computation metadata using GearLens; preserve history and provider records.
- Refresh same-observation model upgrades and partial completion; invalidate known Premade candidates on profession producer events.
- Share partial/archive/model labels between Premade views; canonical launcher title/version and exact gold/blue RGB.
- Skip idle mover queues without allocation or native combat queries; pending drag/size/combat work retains its previous guards.
- Install-only manifest excludes17developer SVGs while preserving all42addon roots, runtime textures/maps, licenses and the Visual Plan migration shim. Existing build CLI uses the same manifest.
- Native casting, assignment engines, notification policy, protocols and SavedVariables schema remain unchanged. Offline evidence and client-test limits are recorded in the audit report.

## 0.1.0-beta100 - 2026-11-30

- Ship 30 editable WotLK stock templates covering 9 raids, true 10/25 Normal/Heroic modes, OS drake strategies, Ulduar Hard Mode and distinct ICC progress/guild references.
- Add native EC difficulty/strategy selectors. Preserve old templates without mode fields, existing defaults, user edits, factory deletion history and custom copies. Restore missing factory entries explicitly without overwriting existing entries or ID collisions.
- Apply the selected template immediately from the Premade dropdown. Capacity, role goals, group cards, member limit and saved snapshot update together. Keep Reapply for later library edits; refuse too-small templates visibly without deleting participants or moving manual places.
- Keep active invite snapshots and combat/communication code unchanged. Validate 34 targeted cases, 120 regression groups and 54 extracted suites.

## 0.1.0-beta99 - 2026-11-30

- Replace the template editor's raw EditBoxes with complete owned native EC EditBox widgets, retaining native callbacks, font/skin, blue focus and caret bindings.
- Use compact Tank/Healer textboxes with whole-number and paired-capacity validation; Save and inline Save-and-continue commit typed values without requiring Enter. Remove both role sliders.
- Remove independent raid and capacity selectors from Premade. The selected/applied template supplies raid, capacity and role targets; the planner displays a read-only summary.
- Research 30 editable WotLK stock-template candidates, separating actual Normal/Heroic modes from OS drake and Ulduar Hard Mode strategies. Keep this catalog outside runtime until its extended schema and migration are implemented.
- Preserve plans, participants, defaults, invite snapshots, combat engines and addon transport. Add 25 focused checks; final validation: 119 regression groups and 53 extracted suites.

## 0.1.0-beta98 - 2026-11-30

- Finalize the template library and explicit default/application workflow from the beta97 candidate.
- Restore shared textbox focus/caret ownership on template-widget pool acquisition and show; preserve the beta97 archive as the negative fixture.
- Verify 118 regression groups and 52 extracted suites, with 49 template checks plus six reopen/focus checks.

## 0.1.0-beta97 candidate - 2026-11-30

- Replace the crowded EC template form with a responsive saved-template library and separate editor, native focused inputs, capacity-bounded role sliders and inline unsaved/delete decisions.
- Separate browsing, Save/Copy, new-plan defaults and planner application. Selecting a template previews it; Apply preserves characters, builds, places and raid flags.
- Keep applied template snapshots and existing saved plans when the template is edited or deleted. Preserve the active invitation snapshot and standalone Premade operation.
- Add native AceConfig/dropdown and modelled geometry/focus tests, with unchanged beta96 reproductions of implicit default changes and immediate dropdown application.

## 0.1.0-beta96 - 2026-11-30

- Retain beta94 UI/healer-policy changes and beta95 receiver cleanup.
- Exclude known Bone Spike victims from primary, backup and eligible external providers until release; remove encounter-scoped blocks at release/death/end.
- Add 14 focused checks reproducing the impaled-caster assignment in unchanged beta95.

## 0.1.0-beta95 - 2026-11-30

- Retain all beta94 screenshot, parallel external and healer-priority changes.
- Cancel released/dead Bone Spike targets on receiving clients without coordinator state, through the actual 3.3.5 CLEU dispatcher. Preserve other recipients and raid marks; reject replayed old urgent packets.
- Add nine independent peer-lifecycle checks reproducing beta94's stale receiver. Preserve its validated archive.

## 0.1.0-beta94 - 2026-11-30

- Split Healer Mana EC settings into four peer sections with warning/sound/test grouped by level; adopt screenshot defaults for new settings (enabled, 65/30%, width 150, row height 14, row gap 1).
- Open Buff Watch without rerunning Raid Tools geometry, scale or mover sizing; show owned native dropdowns even when acquired from a hidden pool.
- Replan sample PallyPower assignments on boss changes, preserve legacy/current manual matrices, share one PallyPower scope with personal buff monitoring, and leave anonymous EC rows unframed.
- Batch simultaneous Marrowgar Bone Spike recipients, prioritize healers and allocate a different available external caster per recipient. Retain DBM/raid marks, fill free marks only with authority, and clean up only owned unchanged marks.
- Display live marker/recipient/caster pairs in the RL summary and call labels; reconstruct parallel rule metadata from the unchanged 15-field urgent packet. Add configurable healer-on-Bone-Spike warning.
- Rank healer recipients Holy Paladin, Restoration Shaman, Holy Priest, Restoration Druid, then Discipline Priest; expose an explicit per-druid Innervate priority-plan action and use priority for automatic healer Soulstones. Retain existing Innervate bindings and Soulstone Tank policy.
- Research tank-swap MD handling and redesign template management separately; automatic in-combat MD retargeting and the proposed replacement template editor are not enabled in this release.

## 0.1.0-beta93 - 2026-11-30

- Configure Healer Mana yellow/red percentages with EC sliders; defaults remain 70% and 30%.
- Add local named DBM warnings, independently switchable by level and sound, with combat-only defaults and local preview buttons.
- Warn once per crossing; require three percentage points of recovery before rearming. Batch healers, prioritize critical warnings and defer to own assignment calls.
- Reuse the existing mana snapshot without another scanner, timer or network message; keep automatic sample warnings silent.
- Verify warning lifecycle, settings and native EC sliders through 53 focused checks.

## 0.1.0-beta92 - 2026-11-30

- Drag standalone window headers without starting the hidden ElvUI mover/grid; save the native mover profile.
- Keep planned Composition opaque and above Premade using bounded layers; retain the planner position and draft.
- Complete the Raid/CD custom description widget contract and display chosen raid specs in group rows.
- Show explicitly labelled sample healer mana and discard sample values immediately on return to live.
- Use one full secure hardware-click area for personal-task icon, spacing and label; preserve combat target blocking.
- Add native renderer/mover/secure-dispatch regressions and immutable beta91 reproductions.


## 0.1.0-beta91 - 2026-11-30

- Remove unchanged RL summary, duplicate roster Buff Watch and passive mana/clock UI writes; reuse settings metadata.
- Preserve fresh target/countdown/rights/profile changes and observation/notification cadence.
- Add beta90 negative reproductions, eight combat work replays and scoped GearLens fixture diagnosis. Healer-event warnings remain research only.


## 0.1.0-beta90 — 2026-11-30

Fix the retained Premade character scroll position and keep MAIN first, preserve the planner beside Composition, and use actual native instance/template dropdowns. Save exact group places with drag, empty-place moves and atomic swaps. Add named raid templates with discrete capacities and Tank/Healer targets. Split EC configuration into discoverable independent pages, remove launch-only controls, rename Boss Panel and replace the Raid/CD text dump with a responsive searchable native provider table. Dead/offline providers retain learned capability counts but are excluded from readiness. Unify owned fonts, neutral tooltip actions and gold/blue sections. Add 14 original SVG/TGA toolbar glyphs. Simplify AutoInvite to one whole-message password (default +), preserving customized old triggers once and respecting native Ignore without local name lists. Simultaneous encounter assignment remains research/design only.

## 0.1.0-beta88 — 2026-11-29

Assign a class specialization when adding or editing a Premade participant; derive role, MT eligibility, counts and planned composition from that local raid intent. Preselect known stored GRM/InspectData specs and read GearLens talent evidence without new inspect or score work. Remove fixed Blood DK Tank inference; offer explicit DK Tank/DPS and Feral Cat/Bear variants. Class-color MAIN, character and raid names, and search one owned character/build by combined name/class/spec terms. Preserve original GS/GLS metadata and manual choices. No live deployment.

## 0.1.0-beta87 — 2026-11-29

Make Raid tools window actions true toggles. Infer and sort Premade roles from known selected builds (Blood DK -> Tank), highlight the active MAIN role filter, show Melee/Ranged DPS totals, and repair incompatible stale roles. Edit existing MT/Assist/RL/LM flags directly, preserve them through Save/Load, and support explicit full-group swaps. Apply native groups/LM only during an explicitly started invitation session outside combat, with bounded acknowledged operations and leader handover last. Add unchanged beta86 negative reproductions and native callback/permission/serialization checks; no live deployment.

## 0.1.0-beta85 — 2026-11-29

Correct the beta84 UI against the approved screens: explicit MAIN -> character/build -> Add/Replace, atomic MAIN/character uniqueness, two-column group cards, separated Visual room/private-plan lists with per-plan deletion, continuous geometry previews with one undo step per gesture, quiet name/spec PallyPower matrix, and a compact backed Buff Watch. Cache spell metadata, retain unchanged roster snapshots, keep four-unit dirty slices and build coverage tooltips on demand. Add negative beta84 reproductions and offline current-Lua geometry captures; no live deployment.

## 0.1.0-beta84 — 2026-11-29

Introduced native editors and separated persistent EC configuration from runtime controls. Superseded UI behavior is documented in the beta84 release notes and corrected by beta85.

## 0.1.0-beta83 — 2026-11-29

Unify the launcher with own-addon 32px full-image geometry, preserve broker/dock identity, consolidate click dispatch and expose all tools through a menu. Add prominent Premade / Raid planner and AutoInvite links and toolbar buttons; keep custom bindings, migrate untouched defaults. Add a standalone PallyPower window and ElvUI mover. Remove Visual Plan from EC. Add 1/2/3 logical toolbar rows with centered Buff Watch. Replace passive-panel Default templates with true NoBackdrop templates and exclude them from theme background refresh.


## 0.1.0-beta82 — 2026-11-29

Move Visual Plan editing and Composition reporting into standalone native ElvUI windows. Add hierarchical room selection without replacing private drafts, readable minimap binding tooltips, transparent Healer Mana and Combat Time movers, and MAIN-first premades using read-only GRM character/build/spec/GS/GLS data. Save remains inactive; Start uses an immutable exact-character invitation snapshot. Add opt-in session-only chat autoinvite, one bounded queue with acknowledged solo/party/raid transitions, manual list previews, and confirmed raid operations. Preserve common input focus, role/cast protections, existing pull tools and Visual sharing. No new inspect service or GRM writes.


## 0.1.0-beta81 - 2026-11-29

Apply common active input feedback to every MRC text field and slider number field, including the Visual editor, search/export/logs and MRC-owned native mover coordinates. Use the native blue focus border and blinking caret; restore resting styles on blur/disable/hide/pool and preserve original input callbacks. Dedicated widget pools, no input overlay or background polling.

## 0.1.0-beta80 - 2026-11-29

Resolve Visual Plan room suggestions for dungeon navigation loaded after the Visual module initialized. Cache both matching and unsupported encounters; do not repeatedly rebuild the catalog. Preserve the completed beta79 tools, roles, readiness and Visual Plan sharing release and its immutable ZIP.

## 0.1.0-beta79 - 2026-11-29

Add native ElvUI raid tools with three independently configurable Pull gestures (0-120 seconds), separate stops, minute break timers and an optional icon-only Buff Watch sidekick. Add group role/Main tank corrections, optional existing talent-role callbacks, original circular minimap art and configurable mouse routes. Add an optional native Visual Plan module with preserved maps/icons/legacy data, private library, editor/viewer and ranked atomic PARTY/RAID sharing with receipts. Preserve existing assignments, cooldown and secure personal casting behavior.


## 0.1.0-beta78 — 2026-11-28

Left-click own targeted assignments to cast on the displayed player using original 3.3.5 secure actions, prepared outside combat. Keep the selected target unchanged. Split Tricks into fixed Pull/tank and In Combat/DPS rows. Preserve live name updates while blocking stale recipients; combat-only tasks stay read-only until prepared after combat. Freeze protected layout during combat; samples cannot cast. No new timers, communications or persistence schema. Add original FrameXML dispatcher checks and a test-owned protected-mutation guard; live-client validation remains separate.

## 0.1.0-beta77 — 2026-11-28

Keep command-provider membership and order independent of cooldown report expiry, death and disconnects; retain explicit negative learning and last known build information through missing inspect. Separate learned spells from temporarily disabled cooldowns. Add manual Holy Wrath standing order, command requests, provider counts and observed rank cooldowns with glyph/talent modifiers. Assign each druid's Innervate to a healer; unassigned Innervates remain manual. Show Mana Tide subgroup recipients in the RL plan, personal panel and command tooltip, with no separate healer pairing. Add bounded per-druid G policy records and owner/assist validation; new shared features require matching beta77 clients.

## 0.1.0-beta76 — 2026-11-27

Remove combat-history deep copies from full plan snapshots and urgent calls: freeze only the existing wire fields, with identical delayed-send payloads. Check backpressure before advancing revisions or building snapshots. Coalesce queued defensive heartbeats per GUID/slot, reading the latest state at send time and retaining freshness limits. Index automatic boss rules by event, restrict consumable observation to cast success, and exclude melee damage amounts from spellID matching while retaining damage estimates. Skip tank gates for finished/distant countdowns and unrelated families. Extend optional /mrc perf with addon-message handling, whole-client frame gaps and outgoing queue peak. Validate against the immutable beta75 ZIP using populated 32-task histories and mixed cast/aura/boss-event workloads; offline evidence does not prove live hitch elimination.

## 0.1.0-beta75 — 2026-11-27

Reduce redundant raid background work: transfer aura/recipient filtering, persistent command callbacks and geometry, cached learned spell/rank data with spec/glyph invalidation, one tank aura pass, own-family filtering, one-boss summaries and no-op roster-event suppression. Spread panel updates across fast ticks while keeping deadline processing intact. Add optional local /mrc perf measurement, disabled by default. Full 99-file audit inventory and five 25-player/6000-event workload comparisons; offline CPU is not live FPS or client hitch proof.

## 0.1.0-beta74 — 2026-11-27

Encounter bars/countdowns stop on combat exit, matching kill/wipe and world changes without being recreated by the next refresh. Buff-expiry timing remains separate. Current-raid boss targets select and highlight the local preview, with live DBM encounter priority. Known Feral without a DPS flag can be chosen manually for Hysteria, consistently in menus, live resolution and shared policy; Auto remains conservative and excludes ambiguous Feral. Added baseline, original FrameXML, lifecycle and five-client policy regressions.

## 0.1.0-beta73 — 2026-11-27

Known own recipients now refresh before the call, including personal/shared Hysteria targets and per-caster MD/Tricks phases, while NOW remains tied to an actual execution window. Flask/elixir/food icons display carried inventory separately from missing buff coverage and duration; potion behavior is preserved. Offline baseline reproductions and panel/target/inventory regressions added.

## 0.1.0-beta72 — 2026-11-27

Missing/expired buff reminders now alert once until observed recovery, replacing periodic timestamp retries. Warning state belongs to the logical buff task, independent of widget reuse, unknown coverage, resource availability and panel visibility. Actual restoration re-arms the next expiry; distinct buffs remain independent. Icons and configured final audio/countdown remain. The former generic repeat slider is now explicitly scoped to the unchanged pre-pull Soulstone preparation prompt.

## 0.1.0-beta71 — 2026-11-27

Raid Composition now registers a standard LibDataBroker/LibDBIcon launcher, retaining its native round minimap border instead of applying the rectangular panel skin. Existing clicks, visibility/angle settings and dock ownership are preserved. Older installations without these libraries use the same original-client round geometry. Real installed DBIcon revisions 20/21 and Carbonite scan/layout/release execute in the new offline regression.

## 0.1.0-beta70 — 2026-11-27

Provider priority now stays consistent per ability across bosses. Unrelated tasks no longer penalize the first provider; DG/DSAC share a priority group. Order edits/resets propagate across same-size N/HC encounters. Legacy conflicts resolve in stable raid order without implicit data writes; actual cooldown/eligibility fallback does not change saved priority.

MD/Tricks per-caster targets now carry across all bosses in the same raid until the next edit. Pull and In Combat remain separate, as do 10/25 sizes and other raids; same-size N/HC share choices. Existing policy cells and I/L packets carry the standing choice atomically. Personal live choices inherit locally without modifying shared settings.

Raid Composition gains an independent native ElvUI minimap launcher, visible by default: left-click opens/closes the panel, right-click opens its existing settings route, and drag saves the angle. EC supports hiding/resetting it. No extra library or asset dependency; external button-bar anchors are respected.

## 0.1.0-beta69 — 2026-11-27

Battle Shout and Commanding Shout are labelled Maintain buff in the RL plan. Their existing Buff Watch maintenance already monitors missing buffs/expiry; descriptions now distinguish this from the optional manual RL request. Buff scheduling, silent starts, configured alerts, owner selection and shared policy are unchanged.

## 0.1.0-beta68 — 2026-11-27

Hysteria uses a single recipient for every cast, including repeats; Auto stays fixed for the encounter. Recipient eligibility follows original client damage-school data: ToT supports physical and caster DPS, Hysteria physical-DPS builds; healer/tank builds and ambiguous hybrid roles are excluded. Existing obsolete repeat choices remain saved but inactive.

Own task targets are editable in the live boss plan before combat without RL/Assist. Character-local preferences affect the owner's own assignments and never enter shared policy packets; other providers retain RL/Assist editing. Follow shared raid plan clears the preference. Own targeted rows remain visible and repairable when their chosen recipient is unavailable.

Each numbered provider now has a separate single-line FontString and explicit vertical position. Row height includes the entire provider stack, with the remaining columns aligned beside it. This fixes the no-wrap multiline clipping boundary missed by the previous font fixture. Original ElvUI styling and compact scrolling remain.


## 2026-11-27 — 0.1.0-beta67

- Added per-caster Pull tank selection for MD and Tricks in the RL plan and encounter configuration; Auto remains assigned main tank. MD keeps its selected tank on repeated casts, and Tricks In Combat remains independent.
- Added validated per-caster opening target policy, retaining unavailable/ambiguous target rows so their selectors can be repaired. Preserved RL/assist and sample-isolation gates.
- Rendered rotations as numbered explicit provider lines without automatic name splitting; grow the provider column for long names/profile fonts and keep adaptive row height.
- Release notes and verification (Hungarian) (`Development/RELEASE_0.1.0-beta67_HU.md`, local historical reference)

## 2026-11-27 — 0.1.0-beta66

- Grouped the RL plan as Pull / Event / Panic / General; wrapped full names and rotations with adaptive row heights.
- Added class/spec/role-filtered target selection and explicit Auto/manual state, preserving event-driven victims and live defensive gates. RL/assist edit before combat; sample edits remain isolated.
- Split MD/Tricks into independent caster rows and removed forced Tricks staggering. All openings use MT, MD stays MT; each rogue has a separate In Combat Auto/manual choice and synchronized policy.
- Enforced silent starts for every scheduled call, with configured final audio and end countdown. Buff refresh windows start visual timers; Horn and other buff calls wait until actual absence.
- Used native silent test buttons for notification/transfer/buff/encounter/demo launches; kept native ElvUI appearance, global DBM sound and native pull behavior.
- Release notes and verification (Hungarian) (`Development/RELEASE_0.1.0-beta66_HU.md`, local historical reference)

## 2026-11-27 — 0.1.0-beta65

- Made composition status explicit: red missing borders, muted icons and [0], green available, gold weaker and blue [?] unknown, including native hover and widget pool reuse.
- Reduced the RL summary to single-line rows with targets and tooltip detail; omit unavailable providers/alternatives, duplicate boss/support transfers and idle manual defense catalogue entries.
- Enforced assigned main tank for every MD and opening Tricks; retained later Tricks DPS choices and ignored incompatible saved overrides without deleting them.
- Fixed the notification slider crash by passing numeric bounds to the shared AceGUI Slider. Reproduced the old failure using the installed MerfinPlus Slider and actual ElvUI dialog.
- Release notes and verification (Hungarian) (`Development/RELEASE_0.1.0-beta65_HU.md`, local historical reference)

## 2026-11-27 — 0.1.0-beta64

- Changed automatic PallyPower to shared class-priority Greater defaults, supplying all four distinct blessings when providers permit; added the class order editor and explicit normal-exception labels.
- Compacted composition to single-line 24px rows and 18px icons; exposed Combat Res without expanding other cooldowns.
- Display Divine Sacrifice as the cast action while preserving Divine Guardian talent/effect validation.
- Applied contextual notification defaults: quiet routine/RL calls, appropriate defensive/danger/recovery/resource audio and timed countdowns. Preserved manual overrides.
- Changed the spoken countdown to a native whole-second slider and audited numeric controls.
- Release notes and verification (Hungarian) (`Development/RELEASE_0.1.0-beta64_HU.md`, local historical reference)

## 2026-11-27 — 0.1.0-beta63

- Replaced the composition text dump with native ElvUI categorized icon cards, coverage counts, provider details and search; refreshed the floating panel.
- Corrected native PallyPower normal-zero inheritance in the editor and preservation when switching one recipient Off. Class cells show normal exceptions, with actual missing coverage and aura-only workload labels.
- Replaced the call dropdown with a native tree and added a complete local DBM preview sequence, immediate reactive test and stop controls.
- Release notes and screenshot regressions (Hungarian) (`Development/RELEASE_0.1.0-beta63_HU.md`, local historical reference)

## 2026-11-27 — 0.1.0-beta62

- Rechecked Paladin ranks, numeric effect quality, useful class/spec blessings, normal/Greater projection and scarce aura assignment.
- Added per-call notification channels and inheritance; own calls stay required, other/RL calls can be disabled. Fixed DBM capacity, retry, simultaneous call and submission paths.
- Added the 60-effect composition display with existing abilities and the read-only boss RL summary.
- Unified native ElvUI styling, EC tree navigation and searchable independent HU/EN help.
- Release notes and verification (Hungarian) (`Development/RELEASE_0.1.0-beta62_HU.md`, local historical reference)

## 2026-11-25 — 0.1.0-beta61

- Fixed boss panel visibility for five-player groups and late instance identification.
- Fixed observer cooldowns and added out-of-combat raid status reports for visible panels. Group members can inspect abilities and their recovery time. The party leader or raid leader and assistants can request a cast.
- Grouped panel settings in ElvUI and added a class filter to the ability list.
- Hungarian release notes (`Development/RELEASE_0.1.0-beta61_HU.md`, local historical reference)

## 2026-11-25 — 0.1.0-beta60

- Enabled general transfers, tank and mana support, and combat resurrection on party and raid trash and bosses, including normal dungeons and instances without a loaded encounter module.
- Fixed external Lay on Hands being skipped when a tank remained below the health threshold after using its personal defenses.
- Added independent five-client coverage for the local DBM warnings, target selection, cooldowns and party state traffic.
- Hungarian release notes (`Development/RELEASE_0.1.0-beta60_HU.md`, local historical reference)

## 2026-11-25 — 0.1.0-beta59

- Protected the last Sanctuary assignment on each Protection paladin. Automatic planning prefers the tank's own Greater Sanctuary. Players can transfer responsibility to another capable paladin.
- Fixed party main-tank and late role detection, party writers interrupting one another, and recognition of the native four-blessing capability report.
- Release notes and five-player validation (Hungarian) (`Development/RELEASE_0.1.0-beta59_HU.md`, local historical reference)

## 2026-11-25 — 0.1.0-beta58

- Moved 23 raid catalogs and 16 WotLK dungeons into separately loadable addon folders. Each heroic dungeon includes one event-driven assignment.
- Added shared party and raid-assistant editing and solo/party blessing planning. Each client displays its assignments through its local DBM.
- Fixed shared general assignments for city raids and for parties with a disabled dungeon module. Added regression coverage for both paths.
- Release notes and tested coverage (Hungarian) (`Development/RELEASE_0.1.0-beta58_HU.md`, local historical reference)

## 2026-11-24 — Development source migration

- Established the GitHub-ready source repository from the current `0.1.0-beta57` working tree.
- Added repository documentation, Git ignore/attribute rules and editor defaults.
- Preserved runtime source bytes, assets, original release notes and existing attribution.
- No addon release or runtime change was made by this migration.

Earlier release history remains in the original documentation under `Source/`.

## 2026-11-24 — Tests included

Moved existing development tests and helpers beside Source, retained compatibility paths, documented prerequisites and excluded large local-only research inputs from Git.

## Additional release context moved from the README

## Local 0.1.7-RC7 — guild performance (unpublished)

Native original-client guild membership checks replace detailed roster walks for boolean questions. Shared Whisper library minor3 keeps group/friend paths and local-realm guards; no new mandatory addon dependency. Rank, level and note authorization paths retain their existing checks. Native startup/FPS/disconnect acceptance remains separate.

## 0.1.11-RC1 development candidate

Reject losing zero-blessing DP candidates before allocation; preserve original copy hooks, priorities, effect calls, ties and assignment behavior.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.


## 0.1.11-RC2

Accepted first-pass Lua 5.1/LuaJIT behavior is unchanged. Refresh installer download links and accepted-state release metadata; previous immutable RC package is retained.
