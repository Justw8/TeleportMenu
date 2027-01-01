local _, tpm = ...
local Preview = {}
tpm.Preview = Preview

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])

--------------------------------------
-- Locales
--------------------------------------

-- Shows every button the menu can have next to the options, also the hidden and unavailable ones. These are
-- plain buttons that can't teleport, so unlike the real ones they can be changed at any time, also in combat.

-- The preview is about the position of the buttons, so it ignores the size, spacing and font size settings
local BUTTON_SIZE = 32
local FONT_SIZE = 11
local MENU_WIDTH = 80 -- The game menu between the two columns, much smaller than the real one
local PADDING = 14
local TOP_OFFSET = 34 -- Below the title
local HELP_OFFSET = 42 -- Above the reset button

local pages = {}
local panel
local buttons, flyoutButtons = {}, {}
local columns = { LEFT = {}, RIGHT = {} } -- The entries of each column, from top to bottom
local dragged -- The entry being dragged
local openFlyoutKey -- The flyout that was clicked to keep it open

--------------------------------------
-- Buttons
--------------------------------------

local function createIconButton(parent)
	local button = CreateFrame("Button", nil, parent)
	button.icon = button:CreateTexture(nil, "BACKGROUND")
	button.icon:SetAllPoints()
	button.text = button:CreateFontString(nil, "OVERLAY")
	button.text:SetPoint("BOTTOM", button, "BOTTOM", 0, 5)
	button.text:SetTextColor(1, 1, 1, 1)
	button.factionCrest = button:CreateTexture(nil, "OVERLAY")
	button.factionCrest:SetPoint("TOPRIGHT")
	button.factionCrest:Hide()
	button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD") -- Hover highlight
	return button
end

local function updateIconButton(button, icon, text, size, fontSize)
	local db = tpm:GetOptions()
	if MasqueGroup then
		MasqueGroup:RemoveButton(button)
	end

	button:SetSize(size, size)
	button.icon:SetTexture(icon)
	local offset = (db["Button:Texture:Zoom"] or 0) / 2
	button.icon:SetTexCoord(offset, 1 - offset, offset, 1 - offset)

	button.text:Hide()
	if db["Button:Text:Show"] == true and text then
		button.text:SetFont(STANDARD_TEXT_FONT, fontSize, "OUTLINE")
		button.text:SetText(text)
		button.text:Show()
	end

	if MasqueGroup then
		MasqueGroup:AddButton(button, { Icon = button.icon, Highlight = button:GetHighlightTexture() })
	end
	button:Show()
end

-- Fades buttons that aren't in the menu: grey for unavailable ones, with a red cross for hidden ones
local function updateState(button, info)
	local alpha = info.available and not info.hidden and 1 or 0.4
	button.icon:SetDesaturated(not info.available)
	button.icon:SetAlpha(alpha)
	button.text:SetAlpha(alpha)
	button.factionCrest:SetAlpha(alpha)
	button.hiddenMark:SetSize(BUTTON_SIZE / 2, BUTTON_SIZE / 2)
	button.hiddenMark:SetShown(info.hidden)
end

--------------------------------------
-- Flyouts
--------------------------------------

local function showFlyout(button)
	local flyout = panel.flyout
	local maxPerRow = tpm:GetOptions()["Flyout:Max_Per_Row"]
	local teleports = button.info.teleports
	local isLeft = button.info.side == "LEFT"
	local anchor = isLeft and "TOPRIGHT" or "TOPLEFT"
	local direction = isLeft and -1 or 1

	for index, teleport in ipairs(teleports) do
		local child = flyoutButtons[index]
		if not child then
			child = createIconButton(flyout)
			child:EnableMouse(false) -- Otherwise it closes when it opens under the cursor
			flyoutButtons[index] = child
		end
		updateIconButton(child, tpm:GetTeleportIcon(teleport.type, teleport.id), teleport.text, BUTTON_SIZE, FONT_SIZE)
		local row = math.floor((index - 1) / maxPerRow)
		local column = (index - 1) % maxPerRow
		child:ClearAllPoints()
		child:SetPoint(anchor, flyout, anchor, direction * BUTTON_SIZE * column, -BUTTON_SIZE * row)
	end
	for index = #teleports + 1, #flyoutButtons do
		flyoutButtons[index]:Hide()
	end

	local rows = math.max(math.ceil(#teleports / maxPerRow), 1)
	flyout:SetSize(BUTTON_SIZE * math.max(math.min(#teleports, maxPerRow), 1), BUTTON_SIZE * rows)
	flyout:ClearAllPoints()
	flyout:SetPoint(anchor, button, isLeft and "TOPLEFT" or "TOPRIGHT")
	flyout:Show()
end

-- Shows the flyout that was clicked open, if any
local function restoreFlyout()
	panel.flyout:Hide()
	if not openFlyoutKey then
		return
	end
	for _, button in ipairs(buttons) do
		if button:IsShown() and button.info.teleports and button.entry.key == openFlyoutKey then
			showFlyout(button)
			return
		end
	end
end

--------------------------------------
-- Dragging
--------------------------------------

-- Places the buttons of a column below each other
local function layoutColumn(side)
	local x = side == "LEFT" and 0 or BUTTON_SIZE + MENU_WIDTH
	local row = 0
	for _, entry in ipairs(columns[side]) do
		for _, button in ipairs(entry.buttons) do
			button:ClearAllPoints()
			button:SetPoint("TOPLEFT", panel.content, "TOPLEFT", x, -BUTTON_SIZE * row)
			row = row + 1
		end
	end
end

-- The position in the column for an entry whose top is at the given distance from the top of the column
local function getDropIndex(entries, entry, top)
	local index, otherTop = 1, 0
	for _, other in ipairs(entries) do
		if other ~= entry then
			local height = BUTTON_SIZE * #other.buttons
			if top > otherTop + height / 2 then
				index = index + 1
			end
			otherTop = otherTop + height
		end
	end
	return index
end

local function updateDrag()
	local content = panel.content
	local scale = content:GetEffectiveScale()
	local cursorX, cursorY = GetCursorPosition()
	cursorX, cursorY = cursorX / scale, cursorY / scale

	panel.ghost:ClearAllPoints()
	panel.ghost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cursorX, cursorY)

	local side = cursorX < content:GetLeft() + content:GetWidth() / 2 and "LEFT" or "RIGHT"
	local entries = columns[side]
	local index = getDropIndex(entries, dragged, content:GetTop() - cursorY - BUTTON_SIZE / 2)
	if entries[index] ~= dragged then
		local previousSide = dragged.side
		table.remove(columns[previousSide], tIndexOf(columns[previousSide], dragged))
		table.insert(entries, index, dragged)
		dragged.side = side
		layoutColumn(previousSide)
		layoutColumn(side)
	end
end

local function setDraggedAlpha(alpha)
	for _, button in ipairs(dragged.buttons) do
		button:SetAlpha(alpha)
	end
end

local function startDrag(button)
	dragged = button.entry
	dragged.startSide = dragged.side
	dragged.startIndex = tIndexOf(columns[dragged.side], dragged)
	setDraggedAlpha(0.3)
	GameTooltip:Hide()
	panel.flyout:Hide()
	updateIconButton(panel.ghost, button.info.icon, button.info.text, BUTTON_SIZE, FONT_SIZE)
	panel:SetScript("OnUpdate", updateDrag)
end

local function stopDrag(cancelled)
	if not dragged then
		return
	end
	local entry = dragged
	setDraggedAlpha(1)
	dragged = nil
	panel:SetScript("OnUpdate", nil)
	panel.ghost:Hide()

	local entries = columns[entry.side]
	local index = tIndexOf(entries, entry)
	if cancelled or (entry.side == entry.startSide and index == entry.startIndex) then
		Preview:Refresh()
		return
	end
	local previous, next = entries[index - 1], entries[index + 1]
	tpm:MoveTeleport(entry.key, entry.side, previous and previous.key, next and next.key) -- Also refreshes the preview
end

--------------------------------------
-- Panel
--------------------------------------

local function showTooltip(button)
	local info = button.info
	GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
	if not info.tooltip then -- Housing
		GameTooltip:SetText(_G.HOUSING_DASHBOARD_TELEPORT_TO_PLOT, 1, 1, 1)
		if info.houseInfo then
			GameTooltip:AddLine(_G.HOUSING_PLOT_NUMBER:format(info.houseInfo.plotID))
		end
	else
		tpm.Tooltip:SetContent(info.tooltip.type, info.tooltip.id, info.tooltip.hearthstone)
	end

	GameTooltip:AddLine(" ")
	if info.disabledBy then
		GameTooltip:AddLine(L["Turned Off By Setting"]:format(info.disabledBy), 1, 0.1, 0.1)
	elseif not info.available then
		GameTooltip:AddLine(L["Not Available"], 1, 0.1, 0.1)
	end
	GameTooltip:AddLine(info.hidden and L["Right Click Show"] or L["Right Click Hide"], 0, 1, 0)
	GameTooltip:Show() -- Resizes it for the added lines
end

local function createMenuButton()
	local button = createIconButton(panel.content)
	button.hiddenMark = button:CreateTexture(nil, "OVERLAY")
	button.hiddenMark:SetAtlas("common-icon-redx")
	button.hiddenMark:SetPoint("CENTER")
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")
	button:SetScript("OnDragStart", startDrag)
	button:SetScript("OnDragStop", function()
		stopDrag()
	end)
	button:SetScript("OnEnter", function(self)
		if dragged then
			return
		end
		if self.info.teleports then
			showFlyout(self)
		end
		showTooltip(self)
	end)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
		if not dragged then
			restoreFlyout()
		end
	end)
	button:SetScript("OnClick", function(self, mouseButton)
		if dragged then
			return
		end
		if mouseButton == "RightButton" then
			tpm:SetTeleportHidden(self.info.key, not self.info.hidden) -- Also refreshes the preview
			showTooltip(self)
		elseif self.info.teleports then
			openFlyoutKey = openFlyoutKey ~= self.entry.key and self.entry.key or nil
		end
	end)
	return button
end

local function createPanel()
	panel = CreateFrame("Frame", "TeleportMenuPreviewPanel", SettingsPanel, "DefaultPanelFlatTemplate")
	panel:SetPoint("TOPLEFT", SettingsPanel, "TOPRIGHT", 2, 0)
	panel:SetPoint("BOTTOMLEFT", SettingsPanel, "BOTTOMRIGHT", 2, 0)
	panel:SetClampedToScreen(true)
	panel:EnableMouse(true)
	panel.TitleContainer.TitleText:SetText(L["Preview"])
	panel:Hide()
	panel:SetScript("OnHide", function()
		stopDrag(true)
		openFlyoutKey = nil
	end)

	panel.content = CreateFrame("Frame", nil, panel)
	panel.content:SetPoint("TOP", panel, "TOP", 0, -TOP_OFFSET)

	panel.menu = panel.content:CreateTexture(nil, "BACKGROUND")
	panel.menu:SetColorTexture(0, 0, 0, 0.5)
	panel.menu:SetPoint("TOP")
	panel.menu:SetPoint("BOTTOM")
	panel.menuText = panel.content:CreateFontString(nil, "ARTWORK", "GameFontDisable")
	panel.menuText:SetPoint("CENTER", panel.menu)
	panel.menuText:SetWidth(MENU_WIDTH - 8)

	panel.flyout = CreateFrame("Frame", nil, panel.content)
	panel.flyout:SetFrameStrata("DIALOG")
	panel.flyout:SetClampedToScreen(true)
	panel.flyout:Hide()

	panel.ghost = createIconButton(panel.content)
	panel.ghost:SetFrameStrata("TOOLTIP")
	panel.ghost:EnableMouse(false)
	panel.ghost:Hide()

	panel.reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	panel.reset:SetSize(130, 22)
	panel.reset:SetPoint("BOTTOM", 0, 12)
	panel.reset:SetText(L["Reset Layout"])
	panel.reset:SetScript("OnClick", function()
		tpm:ResetLayout()
	end)

	panel.help = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	panel.help:SetPoint("BOTTOM", 0, HELP_OFFSET)
	panel.help:SetText(L["Preview Help"])
end

--------------------------------------
-- Sample Icons
--------------------------------------

local SAMPLE_COLUMNS = 2
local SAMPLE_SPELLS = { 445414, 1254572, 159896, 410074 } -- Dungeon teleports, as those have a text
local sample

local function updateSample()
	local db = tpm:GetOptions()
	local size = db["Button:Size"] or 40
	local step = size + tpm:GetButtonSpacing()
	for index, button in ipairs(sample.buttons) do
		local spellId = SAMPLE_SPELLS[index]
		updateIconButton(button, tpm:GetTeleportIcon("spell", spellId), tpm:GetShortName(spellId), size, db["Button:Text:Size"])
		local column = (index - 1) % SAMPLE_COLUMNS
		local row = math.floor((index - 1) / SAMPLE_COLUMNS)
		button:SetPoint("TOPLEFT", sample, "TOPLEFT", step * column, -step * row)
	end
end

-- A few icons that do follow the size, spacing and font size settings
function Preview:CreateSample(parent)
	sample = CreateFrame("Frame", nil, parent)
	sample:SetSize(1, 1)
	sample.buttons = {}
	for index = 1, #SAMPLE_SPELLS do
		sample.buttons[index] = createIconButton(sample)
		sample.buttons[index]:EnableMouse(false)
	end
	sample:SetScript("OnShow", updateSample)
	return sample
end

-- Rebuilds the preview from the current settings, if it's on screen
function Preview:Refresh()
	if sample and sample:IsVisible() then
		updateSample()
	end
	if dragged or not Preview:IsShown() then -- A drag refreshes when it ends
		return
	end

	local enabled = tpm:GetOptions()["Enabled"]
	columns.LEFT, columns.RIGHT = {}, {}
	local rows = { LEFT = 0, RIGHT = 0 }

	local infos = tpm:GetMenuButtons()
	for index, info in ipairs(infos) do
		local button = buttons[index]
		if not button then
			button = createMenuButton()
			buttons[index] = button
		end
		updateIconButton(button, info.icon, info.text, BUTTON_SIZE, FONT_SIZE)
		updateState(button, info)
		if info.houseInfo then
			tpm.Housing:UpdateFactionCrest(button, info.houseInfo, BUTTON_SIZE)
		else
			button.factionCrest:Hide()
		end

		local entries = columns[info.side]
		local entry = entries[#entries]
		if not entry or entry.key ~= info.key then
			entry = { key = info.key, side = info.side, buttons = {} }
			table.insert(entries, entry)
		end
		table.insert(entry.buttons, button)
		button.info, button.entry = info, entry
		rows[info.side] = rows[info.side] + 1
	end
	for index = #infos + 1, #buttons do
		buttons[index]:Hide()
	end

	local width = BUTTON_SIZE * 2 + MENU_WIDTH
	local height = BUTTON_SIZE * math.max(rows.LEFT, rows.RIGHT, 5)
	local panelWidth = math.max(width + PADDING * 2, 200)
	panel:SetWidth(panelWidth)
	panel.help:SetWidth(panelWidth - PADDING * 2)
	local availableHeight = SettingsPanel:GetHeight() - TOP_OFFSET - HELP_OFFSET - panel.help:GetStringHeight() - PADDING
	panel.content:SetSize(width, height)
	panel.content:SetScale(math.min(1, availableHeight / height)) -- Shrink to fit
	panel.menu:SetWidth(MENU_WIDTH - 8)
	panel.menuText:SetText(enabled and _G.MAINMENU_BUTTON or L["Disabled"])
	panel.reset:SetEnabled(tpm:HasCustomLayout())

	layoutColumn("LEFT")
	layoutColumn("RIGHT")
	restoreFlyout()
end

function Preview:IsShown()
	return panel ~= nil and panel:IsVisible()
end

local function updateShown()
	for _, page in ipairs(pages) do
		if page:IsVisible() then
			if not panel then
				createPanel()
			end
			if not panel:IsShown() then
				panel:Show()
				tpm:RefreshAvailableTeleports() -- Not kept up to date while nothing is open
			end
			return
		end
	end
	if panel then
		panel:Hide()
	end
end

-- Shows the preview for as long as this options page is on screen
function Preview:AddPage(page)
	table.insert(pages, page)
	page:HookScript("OnShow", updateShown)
	page:HookScript("OnHide", updateShown)
end
