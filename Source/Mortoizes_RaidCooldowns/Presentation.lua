local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns

function M:StopPresentation()
    if not self.presentation then return end
    self.presentation=nil;self:StopNativeTimer()
    for _,timer in ipairs(self.demoTimers or {}) do timer:Stop() end
    self:Dirty()
end

function M:StartPresentation(mode)
    if self.active or InCombatLockdown() then
        self:Print(self:Text("Test / Move is available outside combat and active encounters.","Teszt / Mozgatás harcon és aktív encounteren kívül használható."));return false
    end
    if self.StopEncounterTest then self:StopEncounterTest("DBM_DEMO") end
    if not self:EnsureNativeDBM() then self:Print(__m("DBM-Core required / DBM-Core szükséges"));return false end
    self:StopPresentation();self:StopNativeTimer()
    local now=GetTime()
    local target=UnitName("player") or "you"
    for _,r in pairs(self.roster) do if r.role=="TANK" and r.online and not r.dead then target=r.name;break end end
    self.presentation={mode=mode=="move" and "move" or "demo",started=now,target=target,tasks={
        {id="D1",family="DG",target="raid",primary=self.selfGUID or "You",backup="Demo Paladin",due=now+6,state="PLANNED"},
        {id="D2",family="PS",target="Demo Tank",primary="Demo Priest",backup="Demo Healer",due=now+12,state="PLANNED"},
        {id="D3",family="HOP",target="Demo Player",primary="Demo Paladin",backup=self.selfGUID,due=now+18,state="PLANNED"}}}
    local E=ElvUI and ElvUI[1]
    local dialog=E and E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.Close then dialog:Close("ElvUI") end
    if mode=="move" then self:MoveNativeDBM()
    else
        self.demoTimers=self.demoTimers or {}
        local examples={{9,"Icebound Fortitude",48792},{12,"Pain Suppression on "..target,33206},{15,"Innervate on "..target,29166}}
        for i,e in ipairs(examples) do
            local timer=self.demoTimers[i]
            if not timer then
                timer=self.nativeDBM.mod:NewTimer(e[1],"TEST: %s",select(3,GetSpellInfo(e[3])),true,"MRCDemoTimer"..i,3,nil,false,1,3)
                self.demoTimers[i]=timer
            end
            -- Only the immediate personal bar speaks; package bars must not overlap voices.
            self.nativeDBM.mod.Options[timer.option.."CVoice"]=0
            timer:Start(e[1],e[2])
        end
    end
    self:UpdatePresentation(now);self:Dirty();return true
end

function M:UpdatePresentation(now)
    local p=self.presentation;if not p then return end
    if self.active or InCombatLockdown() then self:StopPresentation();return end
    local elapsed=now-p.started
    if elapsed>=18 then self:StopPresentation();return end
    local phase=p.mode=="move" and "move" or elapsed>=15 and "mana" or elapsed>=12 and "backup" or elapsed>=9 and "success" or elapsed>=6 and "now" or "next"
    if phase~=p.phase then
        p.phase=phase
        local prefix="TEST: "
        local text
        if phase=="move" then p.mode="move";text=self:Text("DBM movers: use Move to reposition","DBM mozgatók: az Áthelyezés gombbal")
        elseif phase=="next" then self:StartNativeTimer(now+6,"TEST: Divine Sacrifice",now);text="Divine Sacrifice in 6 sec"
        elseif phase=="now" then text="Divine Sacrifice - use now!";self:StopNativeTimer()
        elseif phase=="success" then text="Icebound Fortitude - use now!";p.tasks[1].state="FINAL";if self.demoTimers then self.demoTimers[1]:Stop() end
        elseif phase=="backup" then text="Pain Suppression on "..p.target.." - your turn!";p.tasks[2].primary=self.selfGUID;if self.demoTimers then self.demoTimers[2]:Stop() end
        elseif phase=="mana" then text="Innervate on "..p.target.."!";if self.demoTimers then self.demoTimers[3]:Stop() end
        end
        if phase~="move" then local family=phase=="success" and "SELF_IBF" or phase=="backup" and "PS" or phase=="mana" and "INN" or "DG"
            self:ShowAlert(prefix..text,phase~="next",{settings=self:NotificationSettings({family=family,predictive=phase=="next"})})
        end
        self:Dirty()
    end
end
