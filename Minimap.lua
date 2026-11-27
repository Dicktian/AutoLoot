-- Minimap loot-bag button for WoW 3.3.5a (no external libraries).
local button = CreateFrame("Button", "AutoLootMinimapButton", Minimap)
button:SetWidth(31)
button:SetHeight(31)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(8)
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local icon = button:CreateTexture(nil, "BACKGROUND")
icon:SetWidth(19)
icon:SetHeight(19)
icon:SetPoint("CENTER", 0, 0)
icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
local border = button:CreateTexture(nil, "OVERLAY")
border:SetWidth(52)
border:SetHeight(52)
border:SetPoint("TOPLEFT", 0, 0)
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

local function position()
  local angle = (AutoLootDB and AutoLootDB.minimapAngle) or 225
  local radians = math.rad(angle)
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(radians) * 80, math.sin(radians) * 80)
end

local function updateAppearance()
  if AutoLootDB and AutoLootDB.enabled then
    icon:SetVertexColor(1, 1, 1)
  else
    icon:SetVertexColor(0.45, 0.45, 0.45)
  end
end

button:SetScript("OnClick", function(self, mouseButton)
  if AutoLootToggleOptions then AutoLootToggleOptions() end
end)
button:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine("AutoLoot", 1, 0.82, 0)
  GameTooltip:AddLine("Estado: " .. ((AutoLootDB and AutoLootDB.enabled) and "Activado" or "Desactivado"), 1, 1, 1)
  GameTooltip:AddLine("Clic: abrir/cerrar opciones | Arrastrar: mover", 1, 1, 1)
  GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)
button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", function()
  local x, y = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = Minimap:GetCenter()
  if not cx then return end
  local angle = math.deg(math.atan2(y / scale - cy, x / scale - cx))
  AutoLootDB.minimapAngle = angle
  position()
end) end)
button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
local init = CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent", function()
  position()
  updateAppearance()
end)
