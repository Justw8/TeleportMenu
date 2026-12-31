local _, tpm = ...
local Housing = {}
tpm.Housing = Housing

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])

--------------------------------------
-- Locales
--------------------------------------


local housingButtonsPool = {}
local activeHousingButtons = {}
local houseData = {} -- Remembered from last time, updated by PLAYER_HOUSE_LIST_UPDATED
local housesRequested = false

-- House data has no faction, but each faction has its own neighborhood zone
local FACTION_CREST_BY_MAP = {
	[2351] = "questportraiticon-horde", -- Razorwind Shores
	[2352] = "questportraiticon-alliance", -- Founder's Point
}
local CREST_ASPECT_RATIO = 0.875 -- Width / height of the crest art

--------------------------------------
-- Functions
--------------------------------------

-- Whether the button for this house should bring you back instead. Like the housing dashboard, that's only
-- for a house in the neighborhood you're in, so your other house can still be teleported to.
local function canReturnFrom(houseInfo)
	if not C_HousingNeighborhood.CanReturnAfterVisitingHouse() then
		return false
	end
	local currentNeighborhoodGUID = C_Housing.GetCurrentNeighborhoodGUID()
	return currentNeighborhoodGUID ~= nil and currentNeighborhoodGUID == houseInfo.neighborhoodGUID
end

-- Shows the crest of the house's faction in the corner of the button, or nothing if it's unknown
function Housing:UpdateFactionCrest(button, houseInfo, buttonSize)
	local mapID = houseInfo.neighborhoodGUID and C_Housing.GetUIMapIDForNeighborhood(houseInfo.neighborhoodGUID)
	local atlas = mapID and FACTION_CREST_BY_MAP[mapID]
	if atlas then
		local height = buttonSize / 2
		button.factionCrest:SetAtlas(atlas)
		button.factionCrest:SetSize(height * CREST_ASPECT_RATIO, height)
	end
	button.factionCrest:SetShown(atlas ~= nil)
end

local function setToolTip(self)
	local db = tpm:GetOptions()
	local globalHeight = db["Button:Size"] or 40 -- default size
	GameTooltip:SetOwner(self, "ANCHOR_NONE")
	local yOffset = globalHeight / 2
	GameTooltip:SetPoint("BOTTOMLEFT", TeleportMeButtonsFrameRight, "TOPRIGHT", 0, yOffset)

	local text = self.canReturn and _G.HOUSING_DASHBOARD_RETURN or _G.HOUSING_DASHBOARD_TELEPORT_TO_PLOT
	GameTooltip:SetText(text, 1, 1, 1)
	-- Tells the buttons apart when you have more than one house
	local houseInfo = self.houseInfo
	local houseName = strtrim(houseInfo.houseName or "")
	-- An unnamed house is called "<plot> <neighborhood>", which the lines below already say
	local defaultName = strtrim(_G.HOUSING_HOUSE_NAME_FORMAT:format(houseInfo.plotID, houseInfo.neighborhoodName or ""))
	if houseName ~= "" and houseName ~= defaultName and houseName ~= tostring(houseInfo.plotID) then
		GameTooltip:AddLine(houseName)
	end
	GameTooltip:AddLine(_G.HOUSING_PLOT_NUMBER:format(houseInfo.plotID))
	if houseInfo.neighborhoodName then
		GameTooltip:AddLine(houseInfo.neighborhoodName)
	end

	GameTooltip:Show()
end

local function createCooldownFrame(frame)
	if frame.cooldownFrame then
		return frame.cooldownFrame
	end
	local cooldownFrame = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
	cooldownFrame:SetAllPoints()

	function cooldownFrame:CheckCooldown()
		if frame.canReturn then
			self:Clear() -- this has no CD
			return
		end

		local cdInfo = C_Housing.GetVisitCooldownInfo()
		local start = cdInfo.startTime
		local duration = cdInfo.duration
		local enabled = cdInfo.isEnabled
		if enabled and not tpm:IsSecret(duration) and duration > 0 then
			self:SetCooldown(start, duration)
		else
			self:Clear()
		end
	end

	return cooldownFrame
end

function Housing:CreateSecureHousingButton(houseInfo)
	local button

	if next(housingButtonsPool) then
		button = table.remove(housingButtonsPool)
	else
		button = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")

		button.text = button:CreateFontString(nil, "OVERLAY")
		button.text:SetPoint("BOTTOM", button, "BOTTOM", 0, 5)
		button.cooldownFrame = createCooldownFrame(button)

		function button:Recycle()
			self:SetParent(nil)
			self:ClearAllPoints()
			self:Hide()
			table.insert(housingButtonsPool, self)

			if MasqueGroup then
				MasqueGroup:RemoveButton(self)
			end
		end

		button:EnableMouse(true)
		button:RegisterForClicks("AnyDown", "AnyUp")
		button:SetAttribute("useOnKeyDown", true)
		button:SetScript("PostClick", function()
			tpm:CloseMainMenu()
		end)

		button:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
		end)

		button:SetScript("OnEnter", function(self)
			setToolTip(self)
		end)

		button:SetScript("OnShow", function(self)
			self.cooldownFrame:CheckCooldown()
		end)

		-- Icon
		button.icon = button:CreateTexture(nil, "BACKGROUND")
		button.icon:SetAllPoints()
		button.factionCrest = button:CreateTexture(nil, "OVERLAY")
		button.factionCrest:SetPoint("TOPRIGHT")
		button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD") -- Hover highlight
	end

	button.houseInfo = houseInfo
	button.canReturn = canReturnFrom(houseInfo)

	-- Textures
	if button.canReturn then
		button.icon:SetAtlas("dashboard-panel-homestone-teleport-out-button")
	else
		button.icon:SetTexture(Housing:GetTeleportIcon())
	end

	local zoomFactor = tpm.TEXTURE_SCALE
	local offset = zoomFactor / 2
	button.icon:SetTexCoord(offset, 1-offset, offset, 1-offset)

	-- Attributes
	if button.canReturn then
		button:SetAttribute("type", "returnhome")
	else
		button:SetAttribute("type", "teleporthome")
		button:SetAttribute("house-neighborhood-guid", houseInfo.neighborhoodGUID)
		button:SetAttribute("house-guid", houseInfo.houseGUID)
		button:SetAttribute("house-plot-id", houseInfo.plotID)
	end

	button.cooldownFrame:CheckCooldown()
	table.insert(activeHousingButtons, button)

	local db = tpm:GetOptions()
	local size = db["Button:Size"] or 40
	button:SetSize(size, size)
	Housing:UpdateFactionCrest(button, houseInfo, size)
	button:Show()

	if MasqueGroup then
		MasqueGroup:AddButton(button, { Icon = button.icon, Cooldown = button.cooldownFrame, Highlight = button:GetHighlightTexture() })
	end
	return button
end

function Housing:RecycleHousingButtons()
	for _, secureButton in ipairs(activeHousingButtons) do
		secureButton:Recycle()
	end
	activeHousingButtons = {}
end

function Housing:GetTeleportIcon()
	return C_Spell.GetSpellTexture(1263273)
end

function Housing:GetHouses()
	return houseData
end

--------------------------------------
-- Event Handlers
--------------------------------------

local events = {}
local f = CreateFrame("Frame")
f:SetScript("OnEvent", function(_, event, ...)
	events[event](events, ...)
end)

function events:PLAYER_HOUSE_LIST_UPDATED(housingInfo)
	houseData = CopyTable(housingInfo)
	TeleportMenuDB["Housing:Houses"] = TeleportMenuDB["Housing:Houses"] or {}
	TeleportMenuDB["Housing:Houses"][GetCurrentRegion()] = houseData
	tpm:ReloadFrames() -- Adds the buttons if the menu is already open
end

local function getSavedHouses()
	local savedHouses = TeleportMenuDB["Housing:Houses"]
	return savedHouses and savedHouses[GetCurrentRegion()]
end

function tpm:LoadHouses()
	houseData = getSavedHouses() or {}
	f:RegisterEvent("PLAYER_HOUSE_LIST_UPDATED")
end

-- Requesting the list from an addon may break Blizzard's housing dashboard (#236), so only do it when there's
-- no saved list yet. After that, the dashboard's own request keeps the list up to date.
function tpm:RequestHousesOnce()
	if housesRequested or getSavedHouses() or not (C_Housing and C_Housing.HasHousingExpansionAccess()) then
		return
	end
	housesRequested = true
	C_Housing.GetPlayerOwnedHouses()
end

function Housing:DumpHouseData()
	DevTools_Dump(houseData)
end
