## 0.1.19-RC8 · Magic name lookups

Ready, Magic and Buff Watch reuse resolved Amplify Magic and Dampen Magic names during each pass. Every target keeps its own aura checks. Missing names are retried. Run python -B -X utf8 Development/test_wrath_backlog.py on source and with MRC_TEST_ARCHIVE set to the ZIP. A 25-member plan and summary should each resolve two names and still inspect every unit.

## 0.1.19-RC7 · Combat log and raid workloads

Compare combat log fields in batches. Reuse verified roster comparisons, store only expiry in private Watch scans and reduce Ready and Magic work without carrying results to later refreshes. LuaJIT retains inline select comparisons. Lua 5.1 compares a fixed prefix and checks every additional argument. Run python -B -X utf8 Development/test_wrath_backlog.py on both source and installer. Exercise every field including nil holes, the open-ended tail and mismatched counts.

## 0.1.19-RC6 Watch refresh

Buff Watch reuses the current eligibility result for its countdown and checks expiry before querying group state. Each panel refresh reads eligibility again.

## 0.1.19-RC5 Watch refresh

Buff Watch resolves each combat Seal choice once per entry and avoids redundant count visibility updates. Alert deadlines and secure actions are unchanged.

## 0.1.19-RC4 Watch refresh

Buff Watch writes the final timer and count once, skipping labels whose current text already matches. Coverage, alerts and secure clicks remain unchanged.

## 0.1.19-RC3 Watch refresh

Buff Watch shares resolved spell names and the player name within one panel refresh. Failed lookups are retried. Unit visibility, aura duration and protected actions keep their existing checks.

## 0.1.19-RC2 optional diagnostics

In Lua Lab profile and raid modes with watchPhases explicitly true, watch includes the whole button loop. Each displayed button measures watch_coverage, watch_decide (including countdown) and watch_draw (visual updates before final alerts). watch_scan is inside watch_coverage and measures each uncached ordinary unit scan including the spell-name table build. Hits and special paths such as potion checks can have zero scans. Layout and final alert work are outside the three per-button timers. Do not add these costs to watch. Disabled and older meters retain the existing scopes.

Run `python -X utf8 -B Development/test_wrath_backlog.py` from source and again with `MRC_TEST_ARCHIVE` set to the installer. Both Lua VMs run. The Lua Lab version 1 meter receives only fixed counters and sampled durations. cleuGetter counts calls to the helper. cleuMatch confirms the adapter output against the callback, including any internal helper fallback. The meter cannot distinguish a fallback inside the unchanged helper. Baseline, candidate and verify retain the same decisions for this addon. Measurement overhead is included. No live performance claim.

Ready snapshot reads include MagicStatus and Tranq requests. MagicPassed is an existing caller-supplied snapshot. MagicHit and WatchHit count pre-existing per-tick cache reuse. Panel timing starts after the throttle and visibility gates. The Ready row already passes its table to MagicStatus. No extra panel sharing is justified without a measured duplicate in an identical binding, revision and filter.

## Wrath helper callback integration

`python -X utf8 -B Development/test_wrath_helper.py` loads the actual TOC and
transitive embedded XML on Lua5.1 and LuaJIT. `MRC_TEST_ARCHIVE` selects exact
installer bytes. Vendor-lock SHA checks and a cold bootstrap/native-call
positive control prevent a skipped XML library from producing a false pass.
The host provides original-client APIs and sends no game/network messages.

The consumer suite checks missing/partial/faulty APIs, full tuple arity and
trailing nils, native equality/staleness, no native-only ingress, reentrant
callbacks, visible consumer errors, duplicate embedding and compatible minor
replacement. Actual Runtime/Observe/task/mana/lockout/damage/potion and paced
capability Queue/Flush/Receive paths retain their existing context, wire and
bounded evidence. Bursts use200/2000/10000 callbacks and0/32 tasks. These host
checks do not qualify native client C cost, callback context or FPS.

## Bounded policy rejection lifecycle (PerformanceS10)

`python -X utf8 -B Development/test_policy_rejection_work.py` uses the full original-client TOC fixture. Source/ZIP/old-peer selectors are shared with the atomic policy suite. RAM input generation distinguishes policy/capability/catalog/session/roster/view changes from Q/stale requests. Rejected record/byte generations park until input/scope changes or necessary time recovery: capability freshness expiry, conservative1s AM/shout/dungeon-countdown recheck, and30s fallback for unnotified inputs. Guards, incomplete modules, changed-during-build context and native errors do not permanently park. Valid-state cadence stays unchanged. Actual saved-policy overflow -> quiet -> native exclusions removal -> paced Queue/Flush/Receive/peer ACK is required, alongside editor rollback, native loader/view callbacks, clock reversal and override recovery. No native CPU/FPS claim; transfer completion/admission/cadence/fairness are later steps.

## Atomic policy candidate (PerformanceS9)

`python -X utf8 -B Development/test_policy_candidate_work.py` uses actual complete TOC/AssignmentSync/PolicyEditor/Receive code with the maintained original-client host fixture. `MRC_TEST_ARCHIVE` selects exact installer bytes; `MRC_POLICY_TEST_SOURCE` selects isolated main-addon Lua files; `MRC_POLICY_PEER_ARCHIVE` selects an earlier peer installer. Synthetic row producers exercise record1023/1024/1025 and byte239/240/241 boundaries (ASCII/UTF8), while separate actual catalogs/assignments drive full P/J/K/Y and edit F replies. Rejected/serialization/guard failures preserve published revision/ACK/transfer/dungeon plan; valid commit and correction advance once. Build return boolean and wire ABI/cadence/admission remain unchanged. Bounded rejection parking is covered by PerformanceS10; completion cadence, fairness and native StabilityMonitor acceptance remain separate.

# Testing

Python 3.13 and the Lupa Lua 5.1 backend are used for portable checks.

```text
python -m pip install -r requirements-ci.txt
python Development/publication.py dependencies
python Development/publication.py ci
```

CI checks explicit publication inputs, installer roots, original-client TOCs, XML closure, Lua 5.1 syntax, deterministic/immutable archives and the behavioral commands declared in release-manifest.json. Cross-addon inputs are pinned by commit. Dependencies are checked out beside this repository under their canonical addon names.

Historical/native suites may additionally need the original WotLK ElvUI/FrameXML, old archives or private external data; these inputs are not bundled. Native UI cursor/render, protected combat behavior, cold login and raid/FPS acceptance remain separate checks. The publication workflow does not claim these from mocks.

Local performance RC: `python -B -m unittest discover -s Development -p test_lazy_documentation.py` proves cold metadata-only help, ten-language content and package failure/combat states. Additional behavior suites are listed in release-manifest.json. No native render/FPS/taint/server acceptance is inferred.


Guild query regressions: `python -X utf8 -B Development/test_native_guild_query.py`. Set GUILD_QUERY_TEST_ARCHIVE (DATASTORE_TEST_ARCHIVE for DataStore) to validate actual installer bytes.

## Required interoperability regressions and independent releases

`python Development/regression.py` runs affected installer-to-installer contracts first, then this product's declared regressions. `publication.py ci` uses the same runner before packaging. `--integration-only` runs only the affected integration baseline. Missing/failed/skipped/empty checks block; successful evidence is bound to the exact candidate addon/ZIP, selected peers and architecture. The publisher validates it before release-service access.

Compatibility depends on API/capability/data contracts, never equality of addon release labels. `integration-lock.json` hashes are reproducible test inputs, not runtime version requirements. Each release tests its own affected routes against the reviewed peer installers; unrelated addons are not fetched or required to pass their separate product regressions. Producers and consumers can be developed/released independently while incompatible protocol/schema changes still fail. The candidate's own root/dependency/SavedVariables scopes must match `integration-architecture.json`; historical peer TOCs need not equal a newer architecture snapshot.

`python Development/release_integration.py --all-contracts` audits the complete16-product reference cohort. `--cohort map.json` audits16 explicit local candidate ZIPs. Complete audits do not certify a single-addon release. External Cell changes are tested with the actual scoped source in their repair report; unrelated own releases do not depend on Cell release labels.

All16 own products and their internal modules/storage/communication/absence decisions are documented in the maintained `D:/WotLK/Addons/_Knowledge/ADDON_ARCHITECTURE.md` and the checked-in machine architecture. Changed contracts require updates to the affected product's contract snapshot, the canonical architecture and actual producer/consumer, partner absence and recovery tests. Explicit RUIS presentation adapters and MRC private paladin hand-back remain the only documented task takeovers; no implicit foreign SavedVariables writes.

Shared InspectData snapshots/metrics reach GRM without a second inspect or foreign native talent read. Fresh GUID/class/snapshot identity, complete/reliable active talents, inactive tuple preservation, stable gear, combat/native permissions/opt-in/note ACK still apply. Ready Check's response window is mandatory even with legacy settings. RaidFails packs use payload ABI1 plus full catalog validation, not matching RC numbers. Native raid/UI/font/caret/combat/taint/server ACK/FPS/Swatter acceptance remains separate from offline PASS.


Whisper help/bridge regressions: `python -B -X utf8 Development/test_whisper_help.py`. `WHISPER_TEST_ARCHIVE` selects the exact candidate installer for these checks. These tests run isolated Lua5.1 and never send game/network messages.

## Raid Loot / Premade release regressions (2026-12-10)

`python Development/publication.py ci` runs these required checks, alongside all existing product and pinned-peer integration gates. Empty, skipped or failed mandatory checks block release.

- `python -m unittest discover -s Development -p test_raid_loot_roles.py`

Policy transfer: `python -X utf8 -B Development/test_policy_transfer_work.py` checks failed admission, actual last-packet API-send completion, fresh periodic revisions, ACK and scope/session/StopPlan recovery. `MRC_TEST_ARCHIVE` selects exact installer bytes, `MRC_POLICY_PEER_ARCHIVE` a reviewed old peer. Native delivery/latency/CPU and auxiliary fairness remain separate.

Auxiliary fairness: `python -X utf8 -B Development/test_aux_fairness_work.py` exercises shared FIFO/direct policy-slot substitution, urgent precedence,53-credit/3-policy budget,4normal:1low ordering, role pre-B reservation, native errors and actual full Runtime/40-role/max-policy/old-peer chain. `MRC_TEST_ARCHIVE` selects exact installer bytes. Native CPU/heap/latency/low-FPS acceptance remains separate.


PerformanceS33 B16: test_task_panel_work.py is mandatory. Portable full-TOC VM
uses actual native manual planner/Observe and six native sample panels. Frozen
own Tracking/UIStyle controls preserve complete task/capability/lockout/wire and
font signature/default/color behavior. Existing32task/family routing remains;
missing cast/aura arrays no longer allocate empty iterators per task. Bounded
one-profile/sixteen-size scalar font signature memo avoids repeated conversions;
native skin/font/style/visible/hidden/cadence/combat/locale behavior remains.
Unknown mutable tostring owners and NaN use the original path. No unbounded task
index or hidden skip; original result FINAL/idempotence/native owners retained.
Host stoppedGC/count/clock/retention evidence is separate from native
StabilityMonitor CLEU/frame CPU/heap/GC/panel/raid/combat/ACK acceptance.

Required compiler compatibility: the exact installer payload and inline XML scripts are checked by both pinned Lupa Lua 5.1 and LuaJIT 2.1 backends. Missing backends fail validation. Every LuaJIT function has a separate GC/numeric constant budget of 32768. Run `python -B -m unittest discover -s Development -p test_lua_compat.py` for the focused publisher regression. Native acceptance on both game clients remains separate.

## 0.1.11-RC1 development candidate

Reject losing zero-blessing DP candidates before allocation; preserve original copy hooks, priorities, effect calls, ties and assignment behavior.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.

## Hungarian localization review — 2026-12-26

Run `python -X utf8 -B -m unittest discover -s Development -p test_hungarian_review.py`. Both Lua 5.1 and LuaJIT backends are mandatory. The tests execute actual locale selection and presentation functions; native rendering/raid acceptance remains separate. Set `HU_LOCALIZATION_ARCHIVE` to the actual installer ZIP to verify its locale code against the reviewed source oracle. The compiler validates `docs/hungarian-review.json` before generating output; stale cache values and excluded data/native-alias bindings fail closed. Update reviewed values only after source, meaning and call-site review, never by copying a failing catalog into the oracle.

## Support and Talent recovery — 2026-12-26

Run `python -X utf8 -B Development/test_support_recovery.py`. Both Lua 5.1 and LuaJIT are mandatory; the test loads the actual TOC. `MRC_TEST_ARCHIVE` selects exact installer bytes. Real Rebirth creation and Observe/UpdateSupport transitions cover living/dead/unobservable/reused units, assigned/foreign resurrection evidence, manual rules and valid/malformed threshold observations. Native UI/font/caret/combat/server acceptance is separate from these isolated host checks.
