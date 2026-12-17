# Optional Wrath data routes

This candidate keeps original WoW 3.3.5a operation and independently embeds
LibMortoizeWrathAPI-1.0 API1/minor2. Runtime compatibility depends on optional
methods and schemas, not matching addon release numbers. No service frame,
event dispatcher, retained cross-product aura cache or standalone dependency is
introduced. Gameplay, assignments, profile storage and all wire formats retain
their existing owners.

## Implemented seams

`WrathData.lua` owns narrow name/icon spell readers, item-name and container
slot/link readers, exact-name friend/ignore readers and the final solid-color
writer. Correct native results are preferred; absent/partial/faulty capabilities
retain the original stock result. Nil item/link and zero-slot results are valid
misses, not a reason to issue duplicate requests. Friend level0 remains unknown
for higher minimum-level requirements; guild/rank/realm/password/permission and
Premade guards stay in the invitation consumer. No extra invitation, inspection,
guild roster query or data request queue is added.

Modern group notifications enter the existing legacy roster-change path. Its
signature guard coalesces duplicate modern/legacy notifications before rebuilding
ready-check UI. Original events remain registered; unsupported modern events are
protected registrations. No 40-token RegisterUnitEvent rewrite is used.

The CLEU adapter validates full raw result identity, including arity and nils.
No native getter means direct original dispatch without a library lookup or pack.
The existing event/task/family/context order is unchanged.

## Ordered aura pilot

`/mrc wrath aura` enables fresh native common-field snapshots for the actual
BuffWatch/ReadyBuffs consumers in this session. `/mrc wrath legacy` disables it.
The default is the original legacy provider while native whole-workload
qualification is pending. The existing per-update BuffCoverage cache is preserved;
its scan sharing is not claimed as a new optimization.

The shared capture requests the original 40-aura coverage and returns newly owned,
source-ordered rows. BuffCoverage retains last-name projection, ReadyBuffs retains
last-name/ID aliases and ID-first lookup, permanent expiry0 and exact source tokens.
Malformed native data discards the whole staged result and reruns the original
query. A detected unit rebind is unknown, not another player's valid observation.
No presentation TTL, delayed aura notification or frame/timestamp dedupe is used
as evidence that a cast/event-time snapshot is fresh.

The other aura projections (first-caster/charge, strength-last, tank guards and
transient CLEU timelines) remain owned legacy consumers. An unqualified general
cache is not substituted for them. A persistent shared listener/cache would need
measured overlapping demand and a separate coverage/dirty/lease contract first.

## Texture and transport pilots

The Visual renderer prefers SetColorTexture only for exactly byte-representable
RGBA channels. The pinned implementation rounds channels to bytes; arbitrary
float vertex tint is therefore not silently replaced. Pool reset, size/position,
6000-point cap and separate texture alpha remain. `/mrc wrath color` explicitly
enables the arbitrary-color native pilot for this session; native pixel/render
qualification remains separate. Faulty owned setters restore the full original
texture/tint route.

`/mrc wrath chat` explicitly enables the optional C_ChatInfo sender for the
already existing outbox. The default stock sender stays active until the current
port's wire/return contract is qualified. Prefix, payload bytes, channel, target,
240-byte limit, 150-message queue, FIFO/priority and cadence are unchanged. No
broadcast probe or second send is issued; an exception from the selected sender
retains the original queue/error behavior. `/mrc wrath legacy` restores stock
transport and the normal color path. These session switches do not alter saved
profiles, imports or remote protocol negotiation.

Use the existing explicit `/mrc perf` measurement to compare real panel/whole-frame
workloads. Source/API/UI-host tests and operation counts are not native C, pixel,
full raid or FPS acceptance.

## Preserved routes and justified exceptions

- Health/power decisions keep exact stock ratios, max/visibility guards and
  hysteresis; these globals already inherit the client implementation's native
  extensions. Predicted float percentages are not equivalent at decision boundaries.
- The common 10Hz pump, seven panel phases, DBM timer/voice ownership and bounded
  task/evidence workers stay intact. The Whisper queue already removes its idle
  OnUpdate callback; no unmeasured timer rewrite is added.
- The deterministic typed Visual codec, reference identity, hashes, chunk/ACK and
  admission limits remain. JSON/CBOR/Base64 are not substitute wire formats.
- Unit-center geometry and incoming-res hints do not replace Spell range,
  encounter/death epochs, room/floor data, successful resurrection or RF authority.
- Existing own text/font caches, secure combat guards and ElvUI style ownership
  remain. New namespaces do not imply useful replacement work for every widget.

Mandatory tests include actual TOC loading, shared library integration, real
BuffCoverage/ReadyBuffSnapshot and Visual Dot consumers, actual outbox delivery,
modern/legacy roster input, partial/fault/rebind data and both Lua engines. Frozen
pre-change aura files are pinned in `wrath_backlog_baseline/PIN.json`.
