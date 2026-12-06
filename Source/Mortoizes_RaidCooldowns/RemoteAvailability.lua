local M=MortoizesRaidCooldowns
local base={HOH=true,SF=true,PLEA=true,HW=true,HERO=true,HOSAC=true,HOP=true,HOF=true,LOH=true,INN=true,REBIRTH=true,SOULSTONE=true,MD=true,TOT=true,FW=true,TREMOR=true,MANASPRING=true,BATTLESHOUT=true,COMMANDSHOUT=true}
local specs={PS="DISC",GS="HOLY",DISP="SHADOW",MT="RESTO",ES="RESTO",AM="HOLY",HYST="BLOOD",MOB="BLOOD"}
-- Scheduling estimate, not observed readiness or proof of a missed opportunity.
function M:RefreshRemoteEstimates(now)
    if self.raidSetup or (GetNumRaidMembers()==0 and not self.groupCombat and not (self.rosterKind=="party" and self.db.commandPanel.enabled and self.db.commandPanel.party)) or not UnitLevel then return end
    self.remoteBuilds=self.remoteBuilds or {}
    for guid in pairs(self.remoteBuilds) do if not self.roster[guid] then self.remoteBuilds[guid]=nil end end
    for guid,r in pairs(self.roster) do if guid~=self.selfGUID and r.unit and UnitLevel(r.unit)>=80 then
        local spec=self:UtilitySpec(r)
        local prot=r.inspect and tonumber(tostring(r.inspect.points):match("^%d+[/ %-](%d+)[/ %-]%d+$"))
        local build=self.remoteBuilds[guid]
        if spec then build={class=r.class,spec=spec,prot=prot};self.remoteBuilds[guid]=build
        elseif build and build.class==r.class then spec=build.spec;prot=build.prot end
        for f,a in pairs(self.abilities) do if a.class==r.class and not a.personal then
            local c=self.caps[guid] and self.caps[guid][f]
            local recent=c and c.source~="catalog" and c.source~="estimated" and now-(c.stamp or 0)<=(c.source=="observed" and c.cd+20 or 25)
            local eligible=base[f] or specs[f] and specs[f]==spec or f=="DG" and prot and prot>=17 or f=="DSAC" and prot and prot>=11
            if not recent and not (c and c.source~="catalog" and c.source~="estimated" and not c.known) then
                if eligible or c and c.known and (not spec or not specs[f]) then
                    self:SetCapability(guid,f,true,c and c.ready or now,c and c.cd or a.cd,now,"estimated")
                elseif c and c.source=="estimated" and spec then self.caps[guid][f]=nil;self:Dirty() end
            end
        end end
    end end
end
function M:EffectiveCallView()
    if self.db.callView=="all" or self.db.callView=="self" then return self.db.callView end
    -- Existing full-raid view is also the default RL call view, unless explicitly overridden.
    return self.db.assignmentView=="all" and "all" or "self"
end
