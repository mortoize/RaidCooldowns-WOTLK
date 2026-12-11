"""Original TOC/planner/panels with explicit original-client widget methods."""
from policy_work_fixture import VM

def client(legacy=False):
    v=VM()
    if legacy:
        from pathlib import Path
        for name in ['tracking_before.lua','uistyle_before.lua']:
            v.run((Path(__file__).parent/'tests'/name).read_text('utf-8-sig'))
    v.run('''local methods=getmetatable(M.frame).__index
      Counts={};function Hit(key)Counts[key]=(Counts[key]or 0)+1 end
      methods.SetFont=function(f,path,size,style)Hit('SetFont');f.font={path,size,style}end
      methods.FontTemplate=function(f,...)Hit('FontTemplate');f:SetFont(...)end
      methods.SetTemplate=function(f,template)Hit('SetTemplate');f.skin=template end
      methods.SetTextColor=function(f,...)Hit('SetTextColor');f.color={...}end
      methods.GetFontString=function(f)if f.kind=='Button'then f.fontString=f.fontString or CreateFrame('FontString');return f.fontString end end
      methods.GetFont=function(f)return unpack(f.font or {'Font',12,'OUTLINE'})end
      methods.GetStringWidth=function(f)return #f:GetText()*6 end
      ElvUI[1].db={general={fontSize=12,fontStyle='OUTLINE'}};ElvUI[1].media={normFont='NativeFont'}
      function Canon(value)
       if type(value)=='table'then local rows={};for key,item in pairs(value)do rows[#rows+1]=Canon(key)..'='..Canon(item)end;table.sort(rows);return '{'..table.concat(rows,';')..'}'end
       return type(value)..':'..tostring(value)
      end
      function StartTasks(count)
       M.simulation=true;local rows={}
       for n=1,math.max(1,count)do rows[n]={id='t'..n,family='DG',trigger='pull',key=0,occurrence=1,offset=0,window=6,lead=5,target='raid',pin=''}end
       assert(M:Arm({boss='LordMarrowgar',mode=4,rows=rows},100));assert(M:StartPull('LordMarrowgar',4,100,epoch));if count==0 then M.tasks={}end
      end
      function BuildPanels()
       M:CommandPanelOptions().args.sample25.func()
       M:UpdateBossPanel();M:UpdatePersonalActions();M:UpdateBuffWatch();M:CompositionSettings().enabled=true;M:UpdateCompositionPanel(true)
       M:ShowBossSummary('LordMarrowgar');M:StyleActivePanels()
      end
      PanelKeys={'commandFrame','personalFrame','buffFrame','bossFrame','compositionFrame','bossSummaryFrame'}
    ''')
    return v
