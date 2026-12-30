local _, tpm = ...
local Flyout = {}
tpm.Flyout = Flyout

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])

--------------------------------------
-- Locales
--------------------------------------

local IsSpellKnown = C_SpellBook.IsSpellKnown

local flyOutButtons = {}
local flyOutButtonsPool = {}
local flyOutFrames = {}
local flyOutFramesPool = {}

--------------------------------------
-- Frames
--------------------------------------

local function CloseAllFlyouts()
	for _, frame in ipairs(flyOutFrames) do
		frame:Hide()
	end
end

local function createFlyOutButton(flyOutFrame, flyoutData, tooltipData, side) -- Flyout Data needs: id, name, iconId
	local db = tpm:GetOptions()
	local globalWidth, globalHeight = tpm:GetButtonSize()
	local flyOutButton
	if next(flyOutButtonsPool) then
		flyOutButton = table.remove(flyOutButtonsPool)
		flyOutButton.inPool = false
	else
		flyOutButton = CreateFrame("Button", nil, side == "LEFT" and TeleportMeButtonsFrameLeft or TeleportMeButtonsFrameRight, "SecureActionButtonTemplate")


		function flyOutButton:SetFlyOutFrame(frame)
			self.flyoutFrame = frame
		end

		function flyOutButton:Recycle()
			if self.inPool then
				return
			end
			self.inPool = true
			self:ClearAllPoints()
			self:SetFlyOutFrame(nil)
			self:Hide()
			table.insert(flyOutButtonsPool, self)

			if MasqueGroup then
				MasqueGroup:RemoveButton(self)
			end
		end

		-- Text
		flyOutButton.text = flyOutButton:CreateFontString(nil, "OVERLAY")
		flyOutButton.text:SetPoint("BOTTOM", flyOutButton, "BOTTOM", 0, 5)
		flyOutButton.text:SetTextColor(1, 1, 1, 1)

		-- Icon
		flyOutButton.icon = flyOutButton:CreateTexture(nil, "BACKGROUND")
		flyOutButton.icon:SetAllPoints()
		flyOutButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD") -- Hover highlight

		-- Frame Levels
		flyOutButton:SetFrameStrata("HIGH")
		flyOutButton:SetFrameLevel(101)

		-- Mouse Interaction
		flyOutButton:EnableMouse(true)
		flyOutButton:RegisterForClicks("AnyDown", "AnyUp")
		flyOutButton:SetAttribute("useOnKeyDown", true)

		table.insert(flyOutButtons, flyOutButton)
	end

	flyOutButton:SetFlyOutFrame(flyOutFrame)

	-- Tooltips
	local tooltipType = "flyout"
	local tooltipId = flyoutData.id
	if tooltipData then
		tooltipType = tooltipData.type
		tooltipId = tooltipData.id
	end
	flyOutButton:SetScript("OnEnter", function(self)
		if InCombatLockdown() then
			tpm.Tooltip:SetCombat(self)
			return
		end
		CloseAllFlyouts()
		tpm.Tooltip:Set(self, tooltipType, tooltipId)
		self.flyoutFrame:Show()
	end)
	flyOutButton:SetScript("OnLeave", function(self)
		GameTooltip:Hide()
	end)

	-- Text
	flyOutButton.text:Hide()
	if db["Button:Text:Show"] == true and flyoutData.name then
		flyOutButton.text:SetFont(STANDARD_TEXT_FONT, db["Button:Text:Size"], "OUTLINE")
		flyOutButton.text:SetText(flyoutData.name)
		flyOutButton.text:Show()
	end

	-- Texture
	flyOutButton.icon:SetTexture(flyoutData.iconId)
	local zoomFactor = tpm.TEXTURE_SCALE
	local offset = zoomFactor / 2
	flyOutButton.icon:SetTexCoord(offset, 1-offset, offset, 1-offset)

	-- Size
	flyOutButton:SetSize(globalWidth, globalHeight)
	flyOutButton:Show()

	if MasqueGroup then
		MasqueGroup:AddButton(flyOutButton, { Icon = flyOutButton.icon, Highlight = flyOutButton:GetHighlightTexture() })
	end

	return flyOutButton
end

-- key identifies the flyout (e.g. "wormholes") so it can be reopened after a rebuild
local function createFlyOutFrame(side, key)
	local flyOutFrame
	if next(flyOutFramesPool) then
		flyOutFrame = table.remove(flyOutFramesPool)
		flyOutFrame.inPool = false
	else
		flyOutFrame = CreateFrame("Frame", "FlyOutFrame" .. #flyOutFrames + 1)

		function flyOutFrame:Recycle()
			if self.inPool then
				return
			end
			self.inPool = true
			self.key = nil
			self:ClearAllPoints()
			self:Hide()
			table.insert(flyOutFramesPool, self)
		end

		flyOutFrame:SetFrameStrata("HIGH")
		flyOutFrame:SetFrameLevel(103)
		flyOutFrame:SetPropagateMouseClicks(true)
		flyOutFrame:SetPropagateMouseMotion(true)
		flyOutFrame:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
			if not InCombatLockdown() then -- XXX Needed?
				self:Hide()
			end
		end)

		table.insert(flyOutFrames, flyOutFrame)
	end

	flyOutFrame.key = key
	flyOutFrame:SetParent(side == "LEFT" and TeleportMeButtonsFrameLeft or TeleportMeButtonsFrameRight)
	flyOutFrame:Hide()

	return flyOutFrame
end

-- Fills a flyout with teleports ({ type, id, text }), growing away from its main button in rows
local function addTeleportButtons(flyOutFrame, side, teleports)
	local globalWidth, globalHeight = tpm:GetButtonSize()
	local maxPerRow = tpm:GetOptions()["Flyout:Max_Per_Row"]
	local anchor = side == "LEFT" and "TOPRIGHT" or "TOPLEFT"
	local direction = side == "LEFT" and -1 or 1

	for index, teleport in ipairs(teleports) do
		local row = math.floor((index - 1) / maxPerRow)
		local column = (index - 1) % maxPerRow + 1
		local button = tpm.SecureButton:Create(flyOutFrame, teleport.type, teleport.text, teleport.id)
		button:SetPoint(anchor, flyOutFrame, anchor, direction * globalWidth * column, -globalHeight * row)
	end

	local rows = math.max(math.ceil(#teleports / maxPerRow), 1)
	local columns = math.min(#teleports, maxPerRow)
	flyOutFrame:SetSize(globalWidth * (columns + 1), globalHeight * rows)
end

--------------------------------------
-- Functions
--------------------------------------

-- Spell flyouts from the game (mage teleports/portals, Hero's Path)
function Flyout:Create(flyoutData, side)
	local db = tpm:GetOptions()
	local globalWidth, globalHeight = tpm:GetButtonSize()
	local ButtonFrame = side == "LEFT" and TeleportMeButtonsFrameLeft or TeleportMeButtonsFrameRight
	if db["Teleports:Seasonal:Only"] and (flyoutData.subtype == "path" and not flyoutData.currentExpansion) then
		return
	end
	local _, _, spells, flyoutKnown = GetFlyoutInfo(flyoutData.id)
	if not flyoutKnown then
		return
	end

	local yOffset = -globalHeight * ButtonFrame:GetButtonAmount()
	local flyOutFrame = createFlyOutFrame(side, "flyout:" .. flyoutData.id)
	flyOutFrame:SetPoint(side == "LEFT" and "RIGHT" or "LEFT", ButtonFrame, side == "LEFT" and "TOPLEFT" or "TOPRIGHT", side == "LEFT" and globalWidth or 0, yOffset)

	-- Flyout Main Button
	local button = createFlyOutButton(flyOutFrame, flyoutData, nil, side)
	button:SetPoint("LEFT", ButtonFrame, "TOPRIGHT", 0, yOffset)

	local teleports = {}
	local inverse = db["Teleports:Mage:Reverse"] and flyoutData.subtype == "mage"
	local start, endLoop, step = 1, spells, 1
	if inverse then -- Inverse loop params
		start, endLoop, step = spells, 1, -1
	end
	for i = start, endLoop, step do
		local spellId = select(1, GetFlyoutSlotInfo(flyoutData.id, i))
		if IsSpellKnown(spellId) then
			table.insert(teleports, { type = "spell", id = spellId, text = tpm:GetShortName(spellId) })
		end
	end

	addTeleportButtons(flyOutFrame, side, teleports)
	return button
end

function Flyout:CreateSeasonal()
	local availableSeasonalTeleports = tpm.AvailableSeasonalTeleports
	if #availableSeasonalTeleports == 0 then
		return
	end

	local _, globalHeight = tpm:GetButtonSize()
	local tooltipData = { type = "seasonalteleport" }
	local seasonalFlyOutData = { id = -1, name = L["Season " .. tpm.settings.current_season], iconId = 5927657 }
	local yOffset = -globalHeight * TeleportMeButtonsFrameRight:GetButtonAmount()

	local flyOutFrame = createFlyOutFrame(nil, "seasonal")
	flyOutFrame:SetPoint("LEFT", TeleportMeButtonsFrameRight, "TOPRIGHT", 0, yOffset)

	local button = createFlyOutButton(flyOutFrame, seasonalFlyOutData, tooltipData, "RIGHT")
	button:SetPoint("LEFT", TeleportMeButtonsFrameRight, "TOPRIGHT", 0, yOffset)

	local teleports = {}
	for _, spellId in ipairs(availableSeasonalTeleports) do
		if IsSpellKnown(spellId) then
			table.insert(teleports, { type = "spell", id = spellId, text = tpm:GetIconText(spellId) })
		end
	end

	addTeleportButtons(flyOutFrame, "RIGHT", teleports)

	return button
end

function Flyout:CreateWormholes(flyoutData)
	local usableWormholes = tpm.AvailableWormholes:GetUsable()
	if #usableWormholes == 0 then
		return
	end

	local globalWidth, globalHeight = tpm:GetButtonSize()
	local yOffset = -globalHeight * TeleportMeButtonsFrameLeft:GetButtonAmount()

	local flyOutFrame = createFlyOutFrame("LEFT", "wormholes")
	flyOutFrame:SetPoint("RIGHT", TeleportMeButtonsFrameLeft, "TOPLEFT", globalWidth, yOffset)

	local button = createFlyOutButton(flyOutFrame, flyoutData, { type = "profession", id = 202 }, "LEFT")
	button:SetPoint("LEFT", TeleportMeButtonsFrameLeft, "TOPRIGHT", 0, yOffset)

	local teleports = {}
	for _, wormholeId in ipairs(usableWormholes) do
		table.insert(teleports, { type = "toy", id = wormholeId })
	end

	addTeleportButtons(flyOutFrame, "LEFT", teleports)

	return button
end

function Flyout:CreateItemTeleports(flyoutData)
	if #tpm.AvailableItemTeleports == 0 then
		return
	end

	local globalWidth, globalHeight = tpm:GetButtonSize()
	local yOffset = -globalHeight * TeleportMeButtonsFrameLeft:GetButtonAmount()

	local flyOutFrame = createFlyOutFrame("LEFT", "item_teleports")
	flyOutFrame:SetPoint("RIGHT", TeleportMeButtonsFrameLeft, "TOPLEFT", globalWidth, yOffset)

	local button = createFlyOutButton(flyOutFrame, flyoutData, { type = "item_teleports" }, "LEFT")
	button:SetPoint("LEFT", TeleportMeButtonsFrameLeft, "TOPRIGHT", 0, yOffset)

	local teleports = {}
	for _, itemTeleportId in ipairs(tpm.AvailableItemTeleports) do
		table.insert(teleports, { type = tpm:IsToyTeleport(itemTeleportId) and "toy" or "item", id = itemTeleportId })
	end

	addTeleportButtons(flyOutFrame, "LEFT", teleports)

	return button
end

-- The key of the flyout that's currently open, if any
function Flyout:GetOpenFlyoutKey()
	for _, frame in ipairs(flyOutFrames) do
		if frame:IsShown() and frame.key then
			return frame.key
		end
	end
end

function Flyout:ReopenFlyout(key)
	if not key then
		return
	end
	for _, frame in ipairs(flyOutFrames) do
		if frame.key == key then
			frame:Show()
			return
		end
	end
end

function Flyout:RecycleAll()
	for _, button in ipairs(flyOutButtons) do
		button:Recycle()
	end
	for _, frame in ipairs(flyOutFrames) do
		frame:Recycle()
	end
end
