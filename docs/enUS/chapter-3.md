# Single-client raid operation

ENCOUNTER EVENT TEST
Panel test / sync: select sample raid, size, boss and player, then Start encounter test. Synthetic two-cycle sequence, not actual boss timing or detection replay. Next event now advances manually; simulated casts can be disabled. The scrollable test log shows assignments and DBM submission. Live combat stops it. No live messages/history/exports. Calls use [MRC], tests [MRC] TEST:.

RAID COMPOSITION MINIMAP BUTTON
Default: left-click toggles Raid Composition; right-click opens settings; middle-click toggles Buff Watch. Mouse routes are configurable in Raid tools. Drag moves the icon; the angle is saved. Raid composition settings can hide/reset the icon independently of the panel. No raid plan is required.

ONE ADDON CLIENT IN THE RAID
Local PallyPower is optional, including for a non-paladin RL. The built-in adapter receives native PLPWR reports and sends authorized edits. Remote paladins need compatible PallyPower or MRC to receive assignment data. No addon can force another player to cast.
Without MRC reports, level-80 raid abilities can use class/spec estimates, marked ~ in the command count and tooltip. Observed casts start their cooldowns. An estimate is not confirmed readiness, a known talent or evidence of a missed cast. Unknown tank personal defenses are not assumed exhausted.
Raid observer mode shows local DBM calls even when the assigned player has no MRC. Each player with MRC receives the shared assignments and their own MRC displays the warning through local DBM. Choose RL mode for all calls or Player mode for your own calls. Pull history now records local warning submission/filter reasons; dbm_submitted is not proof of visible rendering.
