local M=MortoizesRaidCooldowns
-- Explicit, temporary test transport. Never writes native PallyPower or live plans.
function M:PanelTestLeader(sender)
    if GetNumRaidMembers()>0 or not GetNumPartyMembers or GetNumPartyMembers()==0 or not GetPartyLeaderIndex then return false end
    local i=GetPartyLeaderIndex();return sender==UnitName(i==0 and "player" or "party"..i)
end
function M:StartPanelTest(mode,size)
    if self.active or self.observedEncounter or InCombatLockdown() then return false end
    size=size or self:DefaultSampleSize()
    if (not self.raidSetup or self.raidSetup.size~=size) and not self:LoadRaidSetup(size) then return false end
    self.panelTest={mode=mode,stamp=time(),seq=0,seen={},pending={},status=self:Text("Ready. Both peers must enable Party test; party leader sends.","Kész. Partyteszthez mindkét fél kapcsolja be; a partyvezető küld.")}
    self.commandPreview=true;local raid=self:ViewedRaid();local selected=self.navigationBosses[self.raidSetup.personalBoss]
    local first=raid.bosses[1]
    if selected and selected.raid==raid.id or first then self:SetNavigationBoss(selected and selected.raid==raid.id and selected.id or first.id,false) end
    self:RefreshTestPanels();self:Dirty();return true
end
function M:RefreshTestPanels()
    self.buffPlanDirty=true;self.personalSignature=nil;self.bossPanelSignature=nil
    self:UpdateCommandPanel();self:UpdatePersonalActions();self:UpdateBuffWatch();self:UpdateBossPanel()
end
function M:StopPanelTest()
    self:StopEncounterTest()
    self.panelTest=nil;self.raidSetup=nil;self.commandPreview=nil;self:StopPresentation();self:RefreshTestPanels();self:Dirty()
end
function M:SendPanelTest(kind,fields)
    local t=self.panelTest;if not t or not self.raidSetup or t.receiving or InCombatLockdown() then return false end
    if t.mode=="party" and not self:PanelTestLeader(UnitName("player")) then t.status=self:Text("Only the party leader sends test changes.","A tesztváltozásokat a partyvezető küldi.");self:Dirty();return false end
    self.panelTestSequence=(self.panelTestSequence or 0)+1;t.seq=self.panelTestSequence
    local a={t.stamp,t.seq,kind,self.raidSetup.size,self.raidSetup.personalBoss or "Festergut"}
    for _,v in ipairs(fields or {}) do a[#a+1]=tostring(v) end
    local msg=table.concat(a,"|");if #msg>240 then return false end
    t.pending[t.seq]=kind;for seq in pairs(t.pending) do if seq<t.seq-20 then t.pending[seq]=nil end end
    if t.mode=="local" then return self:ReceivePanelTest(msg,UnitName("player"),true) end
    SendAddonMessage("MRCTest",msg,"PARTY");t.status=self:Text("Sent; awaiting acknowledgement: ","Elküldve; fogadási visszajelzésre vár: ")..kind.." #"..t.seq;self:Dirty();return true
end
function M:ReceivePanelTest(msg,sender,loopback)
    local t=self.panelTest
    if not t or not self.raidSetup or InCombatLockdown() or self.active or self.observedEncounter or type(msg)~="string" or #msg>240 then return false end
    if not loopback and (t.mode~="party" or sender==UnitName("player") or GetNumRaidMembers()>0) then return false end
    local a={};for v in (msg.."|"):gmatch("(.-)|") do a[#a+1]=v end
    local stamp,seq=tonumber(a[1]),tonumber(a[2]);if not self:Finite(stamp) or math.abs(time()-stamp)>3600 or not self:Finite(seq) or seq%1~=0 or seq<1 or seq>1e9 then return false end
    if a[3]=="ACK" then
        local member=false;for i=1,(GetNumPartyMembers and GetNumPartyMembers() or 0) do if UnitName("party"..i)==sender then member=true end end
        if not member or #a~=4 or stamp~=t.stamp or t.pending[seq]~=a[4] then return false end
        t.status=self:Text("Received by ","Fogadta: ")..sender.." — "..a[4].." #"..seq;self:Dirty();return true
    end
    if not loopback and not self:PanelTestLeader(sender) then return false end
    local old=t.seen[sender];if old and (stamp<old.stamp or stamp==old.stamp and seq<=old.seq) then return false end
    local size=tonumber(a[4])
    if not self:SupportedSampleSize(size) or not a[5] then return false end
    local boss=self.navigationBosses[a[5]]
    if not boss then
        local id=a[5]:match("^(Dungeon_%w+):%w+$")
        if not id or not self.LoadDungeonModule or not self:LoadDungeonModule(id) then return false end
        boss=self.navigationBosses[a[5]];if not boss then return false end
    end
    if a[3]=="B" then if #a~=5 then return false end
    elseif a[3]=="C" then if #a~=6 or not self.abilities[a[6]] or not self.warningNames[a[6]] then return false end
    elseif a[3]=="H" then if #a~=7 or not self:BossHasHeroic(a[6]) or self.navigationBosses[a[6]].raid~=boss.raid or (a[7]~="0" and a[7]~="1") then return false end
    elseif a[3]=="D" then if #a~=6 or (a[6]~="0" and a[6]~="30") then return false end
    elseif a[3]=="P" then
        if #a~=10 or not tonumber(a[7]) or tonumber(a[7])%1~=0 or tonumber(a[7])<1 or tonumber(a[7])>10 or (a[9]~="0" and a[9]~="1") or not tonumber(a[10]) or tonumber(a[10])%1~=0 or tonumber(a[10])<0 or tonumber(a[10])>(a[9]=="1" and 7 or 4) then return false end
    else return false end
    t.receiving=true
    if self.raidSetup.size~=size then self:LoadRaidSetup(size) end
    self:SetNavigationBoss(boss.id,false)
    local ok=true
    if a[3]=="H" then ok=self:SetBossHeroicPlan(a[6],a[7]=="1")
    elseif a[3]=="D" then for _,caps in pairs(self.raidSetup.caps) do if caps.DSAC then caps.DSAC.ready=GetTime()+tonumber(a[6]) end end
    elseif a[3]=="C" then self:TestManualRequest(a[6])
    elseif a[3]=="P" then
        local plan=self:BuildPaladinPlan();local target=a[8]~="-" and a[8] or nil
        local found=not target;for _,r in ipairs(plan.players) do if r.name==target then found=true end end
        ok=found and self:EditPaladinCell(plan,a[6],tonumber(a[7]),target,a[9]=="1",tonumber(a[10]))
    end
    t.receiving=nil;if not ok then return false end
    t.seen[sender]={stamp=stamp,seq=seq};self:RefreshTestPanels()
    t.status=(loopback and self:Text("Local receiver applied: ","Helyi fogadó alkalmazta: ") or self:Text("Received from ","Fogadva: ")..sender.." — ")..a[3].." #"..seq
    if not loopback then SendAddonMessage("MRCTest",table.concat({stamp,seq,"ACK",a[3]},"|"),"PARTY") end
    self:Dirty();return true
end
function M:PanelTestOptions()
    local args={note={type="description",order=0,name=self:Text("No raid required. Local tests serialize and receive a test packet in this client. Party: both clients enable this mode; the party leader changes the sample boss/PallyPower cells or clicks command icons. Receivers acknowledge delivery. Temporary samples only; native PallyPower/live raid synchronization is a separate integration test. Stop before combat.","Nem kell raid. Helyi teszt: csomagkódolás és fogadás ezen a kliensen. Party: mindkét kliens bekapcsolja; a partyvezető mintabosst/PallyPower-cellát módosít vagy vezérlőikonra kattint. A fogadó visszaigazol. Csak ideiglenes minták: a natív PallyPower/éles raidszinkron külön integrációs próba. Harc előtt állítsd le.")}}
    for i,mode in ipairs({"local","party"}) do
        local m=mode
        args[m]={type="execute",order=i,name=self:Text(m=="local" and "Start local test" or "Start party test",m=="local" and "Helyi teszt indítása" or "Partyteszt indítása"),disabled=InCombatLockdown,
            func=function() self:StartPanelTest(m) end}
    end
    args.status={type="description",order=3,name=function() return self.panelTest and self.panelTest.status or self:Text("Test stopped","Teszt leállítva") end}
    args.send={type="execute",order=4,name=self:Text("Send current sample boss","Aktuális mintaboss küldése"),disabled=function() return not self.panelTest or not self.raidSetup end,func=function() self:SendPanelTest("B") end}
    args.call={type="execute",order=5,name=self:Text("Send DSAC / DBM test","DSAC / DBM teszt küldése"),disabled=function() return not self.panelTest or not self.raidSetup end,func=function() self:SendPanelTest("C",{"DSAC"}) end}
    args.cd={type="execute",order=5.1,name=self:Text("DSAC: test 30s cooldown","DSAC: 30 mp CD teszt"),func=function() self:SendPanelTest("D",{"30"}) end}
    args.ready={type="execute",order=5.2,name=self:Text("DSAC: ready again","DSAC: ismét kész"),func=function() self:SendPanelTest("D",{"0"}) end}
    args.player=self:PersonalOptions().args.player;args.player.order=3.2
    args.boss=self:PersonalOptions().args.boss;args.boss.order=3.1;args.boss.values=function() local v={};local raid=self.raidSetup and self:ViewedRaid().id;for _,b in ipairs(raid and self.navigationRaids[raid].bosses or {}) do v[b.id]=b.name end;return v end;args.boss.get=function() return self.raidSetup and self.raidSetup.personalBoss end;args.boss.set=function(_,v) if self.raidSetup then self:SetNavigationBoss(v,true);self:RefreshTestPanels() end end
    local sizes={}
    for _,n in ipairs(self.sampleSizes) do sizes[n]=tostring(n) end
    args.size={type="select",order=3.3,name=self:Text("Sample size","Mintaméret"),values=sizes,get=function() return self:DefaultSampleSize() end,set=function(_,v) self:StartPanelTest(self.panelTest and self.panelTest.mode or "local",v) end}
    args.encounter=self:EncounterTestOptions()
    args.stop={type="execute",order=6,name=self:Text("Stop panel test","Panelteszt leállítása"),disabled=InCombatLockdown,func=function() self:StopPanelTest() end}
    return {type="group",name=self:Text("Panel test / sync","Panelteszt / szinkron"),order=4.8,args=args}
end
