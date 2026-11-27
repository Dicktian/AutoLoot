-- AutoLoot 1.7.1 - compact native WoW 3.3.5a interface
local win = CreateFrame('Frame', 'AutoLootOptionsWindow', UIParent)
win:SetSize(260, 260)
win:SetPoint('CENTER')
win:SetFrameStrata('DIALOG')
win:SetToplevel(true)
win:SetMovable(true)
win:EnableMouse(true)
win:RegisterForDrag('LeftButton')
win:SetScript('OnDragStart', win.StartMoving)
win:SetScript('OnDragStop', win.StopMovingOrSizing)
win:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background', edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border', tile=true, tileSize=32, edgeSize=32, insets={left=11,right=11,top=11,bottom=10}})
win:Hide()
local title=win:CreateFontString(nil,'OVERLAY','GameFontNormalLarge')
title:SetPoint('TOP',win,'TOP',0,-17)
title:SetText('AutoLoot 1.7.1')
local close=CreateFrame('Button',nil,win,'UIPanelCloseButton')
close:SetPoint('TOPRIGHT',win,'TOPRIGHT',-5,-5)
local desc=win:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
desc:SetPoint('TOPLEFT',win,'TOPLEFT',20,-47)
desc:SetText('Solo con Maestro despojador.')
local toggle=CreateFrame('Button',nil,win,'UIPanelButtonTemplate')
toggle:SetSize(132,24)
toggle:SetPoint('TOPLEFT',win,'TOPLEFT',20,-68)
local status=win:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
status:SetPoint('LEFT',toggle,'RIGHT',5,0)
local header=win:CreateFontString(nil,'OVERLAY','GameFontNormal')
header:SetPoint('TOPLEFT',win,'TOPLEFT',20,-126)
header:SetText('Calidades y opciones')
local options={
 {'epics','Epicos+'},{'rares','Raros'},
 {'greens','Verdes'},{'allitems','Todas calidades'},
 {'automatic','Auto por lista'},{'log','Chat'},
  
}
local widgets={}
for i,opt in ipairs(options) do
 local key,label=opt[1],opt[2]
 local col=(i-1)%2
 local row=math.floor((i-1)/2)
 local check=CreateFrame('CheckButton',nil,win,'UICheckButtonTemplate')
 check:SetSize(24,24)
 check:SetPoint('TOPLEFT',win,'TOPLEFT',14+col*116,-143-row*23)
 local txt=win:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
 txt:SetPoint('LEFT',check,'RIGHT',0,0)
 txt:SetWidth(94)
 txt:SetJustifyH('LEFT')
 txt:SetText(label)
 check:SetHitRectInsets(0,-94,0,0)
 check:SetScript('OnClick',function(self)
  if not AutoLootDB then return end
  AutoLootDB[key]=self:GetChecked() and true or false
  if key=='epics' or key=='rares' or key=='greens' then AutoLootDB.allitems=false end
  AutoLootRefreshOptions()
 end)
 widgets[key]=check
end
local ml=CreateFrame('Button',nil,win,'UIPanelButtonTemplate')
ml:SetSize(220,24);ml:SetPoint('TOPLEFT',20,-96)
local function canChangeLoot()
 if GetNumRaidMembers()>0 then return IsRaidLeader() end
 return GetNumPartyMembers()>0 and IsPartyLeader()
end
ml:SetScript('OnClick',function()
 if not canChangeLoot() then return end
 local method=GetLootMethod()
 if method=='master' then
  local previous=AutoLootDB.previousLootMethod
  if previous~='group' and previous~='freeforall' and previous~='roundrobin' and previous~='needbeforegreed' then previous='group' end
  SetLootMethod(previous)
 else
  AutoLootDB.previousLootMethod=method
  SetLootMethod('master',UnitName('player'))
 end
 AutoLootRefreshOptions()
end)
local watcher=CreateFrame('Frame')
watcher:RegisterEvent('PARTY_MEMBERS_CHANGED');watcher:RegisterEvent('RAID_ROSTER_UPDATE');watcher:RegisterEvent('PARTY_LOOT_METHOD_CHANGED')
watcher:SetScript('OnEvent',function() if win:IsShown() and AutoLootRefreshOptions then AutoLootRefreshOptions() end end)
function AutoLootRefreshOptions()
 if not AutoLootDB then return end
 local active=GetLootMethod()=='master'
 ml:SetText(active and 'Master Loot: ON' or 'Master Loot: OFF')
 if canChangeLoot() then ml:Enable() else ml:Disable() end
 ml:GetFontString():SetTextColor(active and 0.2 or 1,active and 1 or 0.25,0.25)
 toggle:SetText(AutoLootDB.enabled and 'AutoLoot ON' or 'AutoLoot OFF')
 status:SetText(AutoLootDB.enabled and 'Activado' or 'Desactivado')
 for key,check in pairs(widgets) do check:SetChecked(AutoLootDB[key] and true or false) end
end
toggle:SetScript('OnClick',function()
 if not AutoLootDB then return end
 AutoLootDB.enabled=not AutoLootDB.enabled
 AutoLootRefreshOptions()
end)
function AutoLootToggleOptions()
 if win:IsShown() then win:Hide() else AutoLootRefreshOptions();win:Show() end
end
win:SetScript('OnShow',AutoLootRefreshOptions)

local list=CreateFrame('Button',nil,win,'UIPanelButtonTemplate')
list:SetSize(220,24);list:SetPoint('BOTTOMLEFT',20,20);list:SetText('Lista automatica')
local panel=CreateFrame('Frame','AutoLootSavedList',UIParent);panel:SetSize(260,260);panel:SetPoint('CENTER');panel:SetFrameStrata('DIALOG');panel:SetBackdrop(win:GetBackdrop());panel:Hide();table.insert(UISpecialFrames,'AutoLootSavedList')
local c=CreateFrame('Button',nil,panel,'UIPanelCloseButton');c:SetPoint('TOPRIGHT',-5,-5)
local t=panel:CreateFontString(nil,'OVERLAY','GameFontNormalLarge');t:SetPoint('TOPLEFT',20,-20);t:SetText('Objetos autorizados')
local sf=CreateFrame('ScrollFrame','AutoLootSavedScroll',panel,'UIPanelScrollFrameTemplate');sf:SetPoint('TOPLEFT',20,-55);sf:SetPoint('BOTTOMRIGHT',-32,20)
local content=CreateFrame('Frame',nil,sf);content:SetSize(208,1);sf:SetScrollChild(content)
local rows={}
local function refreshList()
 for _,r in ipairs(rows) do r:Hide() end
 local ids={};for id in pairs(AutoLootDB.items) do ids[#ids+1]=id end;table.sort(ids)
 content:SetHeight(math.max(1,#ids*30))
 for i,id in ipairs(ids) do
  local r=rows[i];if not r then r=CreateFrame('Button',nil,content);rows[i]=r;r:SetSize(208,28);r:SetPoint('TOPLEFT',0,-(i-1)*30);r:SetNormalFontObject('GameFontHighlightSmall');r:SetHighlightTexture('Interface\\QuestFrame\\UI-QuestTitleHighlight');r:SetScript('OnEnter',function(self) GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetHyperlink(AutoLootDB.items[self.id]);GameTooltip:Show() end);r:SetScript('OnLeave',function() GameTooltip:Hide() end);r:SetScript('OnClick',function(self) AutoLootDB.items[self.id]=nil;GameTooltip:Hide();refreshList();if AutoLootSelectionWindow:IsShown() then AutoLootShowSelection() end end) end
  r.id=id;r:SetText(AutoLootDB.items[id]..'  [Quitar]');r:Show()
 end
end
list:SetScript('OnClick',function() refreshList();panel:Show() end)
