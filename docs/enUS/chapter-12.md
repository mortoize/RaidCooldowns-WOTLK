# 8. Troubleshooting

NO PANEL
Check Enabled, visibility and position lock. Use Reset position. My assignments needs a recognized encounter and eligible personal assignments. Use Test 5/10/25 to check the display.

NO WARNING / NO REQUEST
Check DBM-Core, matching addon versions, real raid/instance/encounter context, leader authority, current policy synchronization, exclusions, spell knowledge, readiness and target evidence. Gray and ? are not ready. The personal display does not send requests.

UNKNOWN TARGET
Dynamic recipients appear when the encounter supplies identifying evidence. Until then the display says Target not yet known and stays gray. A recipient first identified or changed during combat remains view-only until prepared after combat; use your action bar meanwhile. The old recipient cannot be cast through that row.

LOW FPS
Good average FPS can still hide short Lua/UI stalls. MRC spreads background panel work across ticks; deadline calls and countdowns keep their fast updates. Combat snapshots copy only transmitted assignment fields; the full evidence stays on the original tasks. Repeated queued defensive reports merge into one fresh report per slot. /mrc perf starts an optional local measurement. Run it again after 30-60 seconds of raid combat to stop and print count, total and maximum inclusive Lua time for frames, combat-log events, addon messages and panels. A >=5ms count marks longer MRC handler runs. Frame gap shows the whole client frame interval (including other addons/rendering), separately from MRC Lua time; queue peak shows outgoing MRC backlog. These counters do not identify server/network latency. It does not enable global script profiling, send raid messages or save data. It is off after login/reload. Compare the same encounter/view with configuration closed and report the output if stutter remains.

Diagnostics / pull log is for investigating actual pulls. It is not needed to create or distribute the ordinary raid plan. Export it with the error, boss, raid size and reproduction steps.
