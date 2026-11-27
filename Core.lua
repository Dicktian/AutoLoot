local f=CreateFrame('Frame')
local open,queue,pending=false,nil,nil
local function say(s) DEFAULT_CHAT_FRAME:AddMessage('|cff39b284AutoLoot|r: '..s) end
local function master()
 local m,p,r=GetLootMethod(); if m~='master' then return false end
 if GetNumRaidMembers()>0 then return r==0 or (r and r>0 and UnitIsUnit('raid'..r,'player')) end
 return p==0 or (p and p>0 and UnitIsUnit('party'..p,'player'))
end
local function candidate(slot)
 for i=1,40 do local n=GetMasterLootCandidate(i); if n and n==UnitName('player') then return i end end
end
local function item(slot)
 local icon,name,count,q,locked=GetLootSlotInfo(slot)
 local link=GetLootSlotLink(slot)
 if not link or not name or locked then return end
 local id=tonumber(link:match('item:(%d+)')); if not id then return end
 return {slot=slot,icon=icon,name=name,count=count or 1,q=q or 1,link=link,id=id}
end
local function allowed(x)
 local d=AutoLootDB
 return d.allitems or (x.q==2 and d.greens) or (x.q==3 and d.rares) or (x.q>=4 and d.epics) or x.q<2
end
local function stop() queue=nil;pending=nil end
local function advance()
 if pending or not queue then return end
 if not open or not AutoLootDB.enabled or not master() then stop();return end
 local x=table.remove(queue,1); if not x then stop();return end
 local now=item(x.slot)
 if not now or now.link~=x.link or now.count~=x.count then stop();say('El botin cambio. Recogida detenida.');return end
 local idx
 if now.q>=GetLootThreshold() then idx=candidate(x.slot);if not idx then stop();say('No eres candidato para '..x.name);return end end
 pending={slot=x.slot,time=GetTime(),name=x.name}
 if idx then GiveMasterLoot(x.slot,idx) else LootSlot(x.slot) end
end
local win=CreateFrame('Frame','AutoLootSelectionWindow',UIParent)
win:SetSize(260,124);win:SetPoint('CENTER',UIParent,'CENTER',0,0);win:SetFrameStrata('DIALOG');win:SetClampedToScreen(true);win:SetMovable(true);win:EnableMouse(true);win:RegisterForDrag('LeftButton');win:SetScript('OnDragStart',win.StartMoving);win:SetScript('OnDragStop',win.StopMovingOrSizing)
win:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border',tile=true,tileSize=32,edgeSize=32,insets={left=11,right=11,top=11,bottom=10}});win:Hide()
table.insert(UISpecialFrames,'AutoLootSelectionWindow')
local function label(parent,text,x,y,font) local a=parent:CreateFontString(nil,'OVERLAY',font or 'GameFontHighlightSmall');a:SetPoint('TOPLEFT',x,y);a:SetText(text);return a end
local function button(parent,text,x,y,w,fn) local b=CreateFrame('Button',nil,parent,'UIPanelButtonTemplate');b:SetSize(w,20);b:SetPoint('BOTTOMLEFT',x,y);b:SetText(text);b:SetScript('OnClick',fn);return b end
label(win,'AutoLoot - Botin',16,-15,'GameFontNormal')
label(win,'Rec.',16,-36);label(win,'Objeto',68,-36);label(win,'Auto',204,-36)
local close=CreateFrame('Button',nil,win,'UIPanelCloseButton');close:SetPoint('TOPRIGHT',-5,-5)
local scroll=CreateFrame('ScrollFrame','AutoLootItemScroll',win,'UIPanelScrollFrameTemplate');scroll:SetPoint('TOPLEFT',14,-51);scroll:SetPoint('BOTTOMRIGHT',-30,40)
local child=CreateFrame('Frame',nil,scroll);child:SetSize(216,1);scroll:SetScrollChild(child)
local rows,entries,selected={},{},{}
local function refresh()
 for _,r in ipairs(rows) do r:Hide() end
 entries={}
 for s=1,GetNumLootItems() do local x=item(s);if x then entries[#entries+1]=x end end
 child:SetHeight(math.max(1,#entries*28))
 win:SetHeight(94+math.max(1,math.min(7,#entries))*28)
 scroll:SetVerticalScroll(0)
 for i,x in ipairs(entries) do
  local r=rows[i]
  if not r then
   r=CreateFrame('Button',nil,child);rows[i]=r;r:SetSize(216,26);r:SetPoint('TOPLEFT',0,-(i-1)*28)
   r.pick=CreateFrame('CheckButton',nil,r,'UICheckButtonTemplate');r.pick:SetSize(22,22);r.pick:SetPoint('LEFT',3,0)
   r.icon=r:CreateTexture(nil,'ARTWORK');r.icon:SetSize(22,22);r.icon:SetPoint('LEFT',30,0)
   r.name=r:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');r.name:SetPoint('LEFT',57,0);r.name:SetWidth(130);r.name:SetJustifyH('LEFT')
   r.auto=CreateFrame('CheckButton',nil,r,'UICheckButtonTemplate');r.auto:SetSize(22,22);r.auto:SetPoint('RIGHT',-2,0)
   local function tip(self) GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetHyperlink(r.data.link);GameTooltip:Show() end
   for _,a in ipairs({r,r.pick,r.auto}) do a:SetScript('OnEnter',tip);a:SetScript('OnLeave',function() GameTooltip:Hide() end) end
   r.pick:SetScript('OnClick',function(self) local a=r.data;selected[a.slot]=self:GetChecked() and a.link or nil end)
   r:SetScript('OnClick',function() r.pick:SetChecked(not r.pick:GetChecked());r.pick:GetScript('OnClick')(r.pick) end)
   r.auto:SetScript('OnClick',function(self) local a=r.data;AutoLootDB.items[a.id]=self:GetChecked() and a.link or nil end)
  end
  r.data=x;r.icon:SetTexture(x.icon);r.name:SetText(x.name..(x.count>1 and (' x'..x.count) or ''));local c=ITEM_QUALITY_COLORS[x.q];r.name:SetTextColor(c.r,c.g,c.b);r.pick:SetChecked(selected[x.slot]==x.link);r.auto:SetChecked(AutoLootDB.items[x.id]~=nil);r:Show()
 end
end
button(win,'Todo',14,14,42,function() for _,x in ipairs(entries) do selected[x.slot]=x.link end;refresh() end)
button(win,'Nada',58,14,42,function() selected={};refresh() end)
button(win,'Recoger',102,14,70,function() if pending or queue or not open or not master() then return end;queue={};for _,x in ipairs(entries) do if selected[x.slot]==x.link then queue[#queue+1]=x end end;selected={};advance() end)
button(win,'Cancelar',174,14,72,function() stop();selected={};win:Hide() end)
function AutoLootShowSelection() if open and master() then refresh();win:Show() end end
local function start()
 stop();selected={};open=true
 if not AutoLootDB.enabled or not master() then return end
 refresh();win:Show()
 if AutoLootDB.automatic then queue={};for _,x in ipairs(entries) do if AutoLootDB.items[x.id] and allowed(x) then queue[#queue+1]=x end end;advance() end
end
for _,e in ipairs({'ADDON_LOADED','LOOT_OPENED','LOOT_CLOSED','LOOT_SLOT_CLEARED','UI_ERROR_MESSAGE','PARTY_LOOT_METHOD_CHANGED'}) do f:RegisterEvent(e) end
f:SetScript('OnEvent',function(self,e,...)
 if e=='ADDON_LOADED' then if ...~='AutoLoot' then return end;AutoLootDB=AutoLootDB or {};local d=AutoLootDB;for k,v in pairs({enabled=true,epics=true,rares=true,greens=true,allitems=false,automatic=false,log=true}) do if d[k]==nil then d[k]=v end end;d.items=d.items or {};say('v1.7 - /cal')
 elseif e=='PARTY_LOOT_METHOD_CHANGED' then stop();if not master() then win:Hide() end;if AutoLootRefreshOptions then AutoLootRefreshOptions() end
 elseif e=='LOOT_OPENED' then start()
 elseif e=='LOOT_CLOSED' then open=false;stop();win:Hide()
 elseif e=='LOOT_SLOT_CLEARED' then local s=...;selected[s]=nil;if pending and pending.slot==s then if AutoLootDB.log then say('Retirado: '..pending.name) end;pending=nil elseif queue then stop() end;if win:IsShown() then refresh() end
 elseif e=='UI_ERROR_MESSAGE' and pending then stop();say('Recogida detenida por un error del juego.') end
end)
f:SetScript('OnUpdate',function() if pending and GetTime()-pending.time>4 then stop();say('Sin confirmacion del juego. Recogida detenida.') elseif queue and not pending then advance() end end)
SLASH_AUTOLOOT1='/cal';SlashCmdList.AUTOLOOT=function(s) if s=='loot' then AutoLootShowSelection() elseif s=='off' then AutoLootDB.enabled=false;stop();win:Hide() elseif s=='on' then AutoLootDB.enabled=true else AutoLootToggleOptions() end end
