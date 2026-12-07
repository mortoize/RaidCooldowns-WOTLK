# 10. Resurrection, mana and review

COMBAT RESURRECTION
General > Rebirth: automatically prioritize a dead tank, then a dead healer. The elected coordinator requests a confirmed ready druid and names the recipient through DBM. Unknown, offline or cooldown-bound casters are not treated as ready. One request per death prevents duplicate spending. No automatic DPS resurrection: RL/assist selects the dead DPS and requests Rebirth from the command panel. A resurrection offer observed in the combat log is not proof that the recipient accepted it.
Soulstone is pre-pull protection, not a combat resurrection cast. General / Buff watch offers Healer (default) or Tank. Each enabled warlock client checks for its existing Soulstone and receives a named pre-pull reminder only when needed and available. Multiple warlocks receive distinct uncovered recipients. Missing or invisible coverage remains unknown. If no stone exists, the reminder asks to create one first. The prepared Soulstone button blocks combat use. No automatic or manual combat Soulstone request is allowed. Reincarnation is a shaman self-resurrection, never a spell on another player.

MANA AND AVAILABILITY
Each boss has a configurable healer mana threshold, 5-80%. Long-fight strategy defaults start earlier: LK 70%, for example. Except the first LK stage 1.5 round, an observed low-mana condition is required. Cooldown recovery can allow another request in the same fight. Leader policy synchronizes the override; use beta42 or later on all participating clients.
Command icons show ready / known providers, names and individual status in the tooltip. When none is ready, the native cooldown sweep shows the earliest known recovery. ? does not mean ready.

RAID FAILS
API2 receives observed assignment outcomes with stable IDs, revisions and evidence. A missing cast is only marked missed when the local caster had a continuously observed usable opportunity. Missing remote evidence remains unknown. Corrections retract earlier incidents; a disabled source stays disabled. Manual command-only prompts are not automatically treated as audited scheduled assignments. Offline tests validate these paths; actual client rendering, live protected casts and real raid delivery still require testing.
