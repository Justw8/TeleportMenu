local _, tpm = ...

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])

--------------------------------------
-- Locales
--------------------------------------

local db = {}
local APPEND = L["AddonNamePrint"]
local globalWidth, globalHeight = 40, 40 -- defaults
tpm.TEXTURE_SCALE = 0

function tpm:GetButtonSize()
	return globalWidth, globalHeight
end

local IsSpellKnown = C_SpellBook.IsSpellKnown

local issecretvalue = issecretvalue or function() return false end
function tpm:IsSecret(value)
	return issecretvalue(value)
end

--------------------------------------
-- Teleport Tables
--------------------------------------

tpm.AvailableSeasonalTeleports = {}

local shortNames = {
	-- CATA
	[410080] = L["The Vortex Pinnacle"],
	[424142] = L["Throne of the Tides"],
	[445424] = L["Grim Batol"],
	-- WLK
	[1254555] = L["Pit of Saron"],	-- Midnight S1
	-- MoP
	[131204] = L["Temple of the Jade Serpent"],
	[131205] = L["Stormstout Brewery"],
	[131206] = L["Shado-Pan Monastery"],
	[131222] = L["Mogu'shan Palace"],
	[131225] = L["Gate of the Setting Sun"],
	[131228] = L["Siege of Niuzao Temple"],
	[131229] = L["Scarlet Monastery"],
	[131231] = L["Scarlet Halls"],
	[131232] = L["Scholomance"],
	-- WoD
	[159901] = L["The Everbloom"],
	[159899] = L["Shadowmoon Burial Grounds"],
	[159900] = L["Grimrail Depot"],
	[159896] = L["Iron Docks"],
	[159895] = L["Bloodmaul Slag Mines"],
	[159897] = L["Auchindoun"],
	[159898] = L["Skyreach"],
	[159902] = L["Upper Blackrock Spire"],
	[1254557] = L["Skyreach"], -- Midnight S1
	-- Legion
	[393764] = L["Halls of Valor"],
	[410078] = L["Neltharion's Lair"],
	[393766] = L["Court of Stars"],
	[373262] = L["Karazhan"],
	[424153] = L["Black Rook Hold"],
	[424163] = L["Darkheart Thicket"],
	[1254551] = L["Seat of the Triumvirate"], -- Midnight S1
	-- BFA
	[410071] = L["Freehold"],
	[410074] = L["The Underrot"],
	[373274] = L["Mechagon"],
	[424167] = L["Waycrest Manor"],
	[424187] = L["Atal'Dazar"],
	[445418] = L["Siege of Boralus"],
	[464256] = L["Siege of Boralus"],
	[467553] = L["The MOTHERLODE!!"],
	[467555] = L["The MOTHERLODE!!"],
	[1286828] = L["Temple of Sethraliss"], -- Midnight S2
	[1286831] = L["Kings' Rest"], -- Midnight S2
	-- SL
	[354462] = L["The Necrotic Wake"],
	[354463] = L["Plaguefall"],
	[354464] = L["Mists of Tirna Scithe"],
	[354465] = L["Halls of Atonement"],
	[354466] = L["Bastion"],
	[354467] = L["Theater of Pain"],
	[354468] = L["De Other Side"],
	[354469] = L["Sanguine Depths"],
	[367416] = L["Tazavesh, the Veiled Market"],
	-- SL R
	[373190] = L["Castle Nathria"],
	[373191] = L["Sanctum of Domination"],
	[373192] = L["Sepulcher of the First Ones"],
	-- DF
	[393256] = L["Ruby Life Pools"],
	[393262] = L["The Nokhud Offensive"],
	[393267] = L["Brackenhide Hollow"],
	[393273] = L["Algeth'ar Academy"],  -- Midnight S1
	[393276] = L["Neltharus"],
	[393279] = L["The Azure Vault"],
	[393283] = L["Halls of Infusion"],
	[393222] = L["Uldaman"],
	[424197] = L["Dawn of the Infinite"],
	-- DF R
	[432254] = L["Vault of the Incarnates"],
	[432257] = L["Aberrus, the Shadowed Crucible"],
	[432258] = L["Amirdrassil, the Dream's Hope"],
	-- TWW
	[445416] = L["City of Threads"],
	[445414] = L["The Dawnbreaker"],
	[445269] = L["The Stonevault"],
	[445443] = L["The Rookery"],
	[445440] = L["Cinderbrew Meadery"],
	[445444] = L["Priory of the Sacred Flame"],
	[445417] = L["Ara-Kara, City of Echoes"],
	[445441] = L["Darkflame Cleft"],
	[1216786] = L["Operation: Floodgate"],
	[1237215] = L["Eco-Dome Al'dani"],
	-- TWW R
	[1226482] = L["Liberation of Undermine"],
	[1239155] = L["Manaforge Omega"],
	-- Midnight
	[1254400] = L["Windrunner Spire"], -- Midnight S1
	[1254559] = L["Maisara Caverns"], -- Midnight S1
	[1254563] = L["Nexus-Point Xenas"], -- Midnight S1
	[1254572] = L["Magisters' Terrace"], -- Midnight S1
	[1286801] = L["The Blinding Vale"], -- Midnight S2
	[1286804] = L["Voidscar Arena"], -- Midnight S2
	[1286807] = L["Den of Nalorakk"], -- Midnight S2
	[1286809] = L["Murder Row"], -- Midnight S2
	[1286812] = L["Altar of Fangs"], -- Midnight S2
	-- Midnight R
	-- Mage teleports
	[3561] = L["Stormwind"],
	[3562] = L["Ironforge"],
	[3563] = L["Undercity"],
	[3565] = L["Darnassus"],
	[3566] = L["Thunder Bluff"],
	[3567] = L["Orgrimmar"],
	[32271] = L["Exodar"],
	[32272] = L["Silvermoon"],
	[33690] = L["Shattrath"],
	[35715] = L["Shattrath"],
	[49358] = L["Stonard"],
	[49359] = L["Theramore"],
	[53140] = L["Dalaran - Northrend"],
	[88342] = L["Tol Barad"], -- Alliance
	[88344] = L["Tol Barad"], -- Horde
	[120145] = L["Dalaran - Ancient"],
	[132621] = L["Vale of Eternal Blossoms"], -- Alliance
	[132627] = L["Vale of Eternal Blossoms"], -- Horde
	[176242] = L["Warspear"],
	[176248] = L["Stormshield"],
	[193759] = L["Hall of the Guardian"],
	[224869] = L["Dalaran - Broken Isles"],
	[281403] = L["Boralus"],
	[281404] = L["Dazar'alor"],
	[344587] = L["Oribos"],
	[395277] = L["Valdrakken"],
	[446540] = L["Dornogal"],
	[1259190] = L["Silvermoon City"], -- Midnight
	-- Mage portals
	[10059] = L["Stormwind"],
	[11416] = L["Ironforge"],
	[11417] = L["Orgrimmar"],
	[11418] = L["Undercity"],
	[11419] = L["Darnassus"],
	[11420] = L["Thunder Bluff"],
	[32266] = L["Exodar"],
	[32267] = L["Silvermoon"],
	[33691] = L["Shattrath"],
	[35717] = L["Shattrath"],
	[49360] = L["Theramore"],
	[49361] = L["Stonard"],
	[53142] = L["Dalaran - Northrend"],
	[88345] = L["Tol Barad"], -- Alliance
	[88346] = L["Tol Barad"], -- Horde
	[120146] = L["Dalaran - Ancient"],
	[132620] = L["Vale of Eternal Blossoms"], -- Alliance
	[132626] = L["Vale of Eternal Blossoms"], -- Horde
	[176244] = L["Warspear"],
	[176246] = L["Stormshield"],
	[224871] = L["Dalaran - Broken Isles"],
	[281400] = L["Boralus"],
	[281402] = L["Dazar'alor"],
	[344597] = L["Oribos"],
	[395289] = L["Valdrakken"],
	[446534] = L["Dornogal"],
	[1259194] = L["Silvermoon City"], -- Midnight
}

local tpTable = {
	-- Hearthstones
	{ id = 6948, type = "item", hearthstone = true }, -- Hearthstone
	{ id = 1233637, type = "housing" }, -- Teleport Home (one button per house)
	{ id = 556, type = "spell" }, -- Astral Recall (Shaman)
	{ id = 110560, type = "toy", quest = { 34378, 34586 } }, -- Garrison Hearthstone
	{ id = 140192, type = "toy", quest = { 44184, 44663 } }, -- Dalaran Hearthstone
	-- Engineering
	{ type = "wormholes", iconId = 4620673 }, -- Engineering Wormholes
	{ type = "item_teleports", iconId = 133655 }, -- Item Teleports
	-- Class Teleports
	{ id = 1, type = "flyout", iconId = 237509, subtype = "mage" }, -- Teleport (Mage) (Horde)
	{ id = 8, type = "flyout", iconId = 237509, subtype = "mage" }, -- Teleport (Mage) (Alliance)
	{ id = 11, type = "flyout", iconId = 135744, subtype = "mage" }, -- Portals (Mage) (Horde)
	{ id = 12, type = "flyout", iconId = 135748, subtype = "mage" }, -- Portals (Mage) (Alliance)
	{ id = 126892, type = "spell" }, -- Zen Pilgrimage (Monk)
	{ id = 50977, type = "spell" }, -- Death Gate (Death Knight)
	{ id = 18960, type = "spell" }, -- Teleport: Moonglade (Druid)
	{ id = 193753, type = "spell" }, -- Dreamwalk (Druid) (replaces Teleport: Moonglade)
	-- Racials
	{ id = 312370, type = "spell" }, -- Make Camp (Vulpera)
	{ id = 312372, type = "spell" }, -- Return to Camp (Vulpera)
	{ id = 265225, type = "spell" }, -- Mole Machine (Dark Iron Dwarf)
	{ id = 1238686, type = "spell" }, -- Rootwalking (Haranir)

	-- Dungeon/Raid Teleports
	{ id = 274, type = "flyout", iconId = 236798, name = L["Wrath of the Lich King"], subtype = "path" }, -- Hero's Path: Wrath of the Lich King
	{ id = 230, type = "flyout", iconId = 574788, name = L["Cataclysm"], subtype = "path" }, -- Hero's Path: Cataclysm
	{ id = 84, type = "flyout", iconId = 328269, name = L["Mists of Pandaria"], subtype = "path" }, -- Hero's Path: Mists of Pandaria
	{ id = 96, type = "flyout", iconId = 1413856, name = L["Warlords of Draenor"], subtype = "path" }, -- Hero's Path: Warlords of Draenor
	{ id = 224, type = "flyout", iconId = 1260827, name = L["Legion"], subtype = "path" }, -- Hero's Path: Legion
	{ id = 223, type = "flyout", iconId = 1869493, name = L["Battle for Azeroth"], subtype = "path" }, -- Hero's Path: Battle for Azeroth
	{ id = 220, type = "flyout", iconId = 3257863, name = L["Shadowlands"], subtype = "path" }, -- Hero's Path: Shadowlands
	{ id = 222, type = "flyout", iconId = 4062765, name = L["Shadowlands Raids"], subtype = "path" }, -- Hero's Path: Shadowlands Raids
	{ id = 227, type = "flyout", iconId = 4640496, name = L["Dragonflight"], subtype = "path" }, -- Hero's Path: Dragonflight
	{ id = 231, type = "flyout", iconId = 5342925, name = L["Dragonflight Raids"], subtype = "path" }, -- Hero's Path: Dragonflight Raids
	{ id = 232, type = "flyout", iconId = 5872031, name = L["The War Within"], subtype = "path" }, -- Hero's Path: The War Within
	{ id = 242, type = "flyout", iconId = 6997112, name = L["The War Within Raids"], subtype = "path" }, -- Hero's Path: The War Within Raids
	{ id = 246, type = "flyout", iconId = 7266215, name = L["Midnight"], subtype = "path", currentExpansion = true }, -- Hero's Path: Midnight
	--{ id = 246, type = "flyout", iconId = 7266215, name = L["Midnight Raids"], subtype = "path", currentExpansion = true }, -- Hero's Path: Midnight Raids
}

--------------------------------------
-- Functions
--------------------------------------

function tpm:GetShortName(spellId)
	return shortNames[spellId]
end

function tpm:GetIconText(spellId)
	local text = shortNames[spellId]
	if text then
		return text
	end
	print(APPEND .. "No short name found for spellID " .. spellId .. ", please report this on GitHub")
end

function tpm:UpdateAvailableSeasonalTeleports()
	local availableSeasonalTeleports = {}

	local factionTeleports = {
		Alliance = { siegeOfBoralus = 445418, motherlode = 467553 },
		Horde = { siegeOfBoralus = 464256, motherlode = 467555 }
	}
	local playerFaction = UnitFactionGroup("player")
	local factionData = factionTeleports[playerFaction] or {}
	local siegeOfBoralus = factionData.siegeOfBoralus
	local motherlode = factionData.motherlode

	local seasonalTeleports = {
		-- Midnight S1
		[1] = {
			[161] = 159898, -- Skyreach XXX 1254557 seems incorrect
			[402] = 393273, -- Algeth'ar Academy
			[556] = 1254555, -- Pit of Saron
			[557] = 1254400, -- Windrunner Spire
			[558] = 1254572, -- Magisters' Terrace
			[559] = 1254563, -- Nexus-Point Xenas
			[560] = 1254559, -- Maisara Caverns
			[239] = 1254551, -- Seat of the Triumvirate
		},
		-- Midnight S2
		[2] = {
			[249] = 1286831, -- King's Rest
			[250] = 1286828, -- Temple of Sethraliss
			[399] = 393256, -- Ruby Life Pools
			[584] = 1286801, -- The Blinding Vale
			[585] = 1286804, -- Voidscar Arena
			[586] = 1286807, -- Den of Nalorakk
			[587] = 1286809, -- Murder Row
			[588] = 1286812, -- Altar of Fangs
		},
	}

	for _, mapId in ipairs(C_ChallengeMode.GetMapTable()) do
		local spellID = seasonalTeleports[tpm.settings.current_season][mapId]
		if spellID and IsSpellKnown(spellID) then
			table.insert(availableSeasonalTeleports, spellID)
		end
	end
	tpm.AvailableSeasonalTeleports = availableSeasonalTeleports
end

function tpm:checkQuestCompletion(quest)
	if type(quest) == "table" then
		for _, questID in ipairs(quest) do
			if C_QuestLog.IsQuestFlaggedCompleted(questID) then
				return true
			end
		end
	else
		return C_QuestLog.IsQuestFlaggedCompleted(quest)
	end
end

function tpm:SetRandomHearthstoneOnButton(button)
	local randomHearthstone = tpm:GetRandomHearthstone()
	button.id = randomHearthstone
	button:SetAttribute("toy", randomHearthstone)
	button:CheckCooldown()
end

function tpm:updateHearthstone()
	local hearthstoneButton = TeleportMeButtonsFrameLeft and TeleportMeButtonsFrameLeft.hearthstoneButton
	if not hearthstoneButton then -- Not created yet, e.g. when the menu hasn't been opened
		return
	end
	if MasqueGroup then
		MasqueGroup:RemoveButton(hearthstoneButton)
	end

	local hearthstone = db["Teleports:Hearthstone"]
	if hearthstone == "rng" and #tpm:GetRandomHearthstonePool() == 0 then
		hearthstone = "none" -- No toys to pick from, use the regular hearthstone
	end

	-- buttonType and id drive the button's tooltip and cooldown. Don't override its scripts here: buttons are
	-- reused, so a changed script would end up on another teleport.
	if hearthstone == "rng" then
		hearthstoneButton.buttonType = "toy"
		hearthstoneButton.pendingIconItem = nil -- Drop any pending toy icon load so it can't overwrite the random icon
		hearthstoneButton.icon:SetTexture(1669494) -- misc_rune_pvp_random
		hearthstoneButton:SetAttribute("type", "toy")
	elseif hearthstone == "disabled" then
		hearthstoneButton:Hide()
		return
	elseif hearthstone ~= "none" then
		tpm.SecureButton:SetTextureByItemId(hearthstoneButton, hearthstone)
		hearthstoneButton:SetAttribute("type", "toy")
		hearthstoneButton:SetAttribute("toy", hearthstone)
		hearthstoneButton.buttonType = "toy"
		hearthstoneButton.id = hearthstone
	else
		if C_Item.GetItemCount(6948) == 0 then
			print(APPEND .. L["No Hearthtone In Bags"])
			hearthstoneButton:Hide()
			return
		end
		tpm.SecureButton:SetTextureByItemId(hearthstoneButton, 6948)
		hearthstoneButton:SetAttribute("type", "item")
		hearthstoneButton:SetAttribute("item", "item:6948")
		hearthstoneButton.buttonType = "item"
		hearthstoneButton.id = 6948
	end

	local zoomFactor = tpm.TEXTURE_SCALE
	local offset = zoomFactor / 2
	hearthstoneButton.icon:SetTexCoord(offset, 1-offset, offset, 1-offset)

	if MasqueGroup then
		MasqueGroup:AddButton(hearthstoneButton, { Icon = hearthstoneButton.icon, Cooldown = hearthstoneButton.cooldownFrame, Highlight = hearthstoneButton:GetHighlightTexture() })
	end

	hearthstoneButton:Show()
end

local function anchorInit(side)
	local frameName = side == "LEFT" and "TeleportMeButtonsFrameLeft" or "TeleportMeButtonsFrameRight"
	local buttonsFrame = CreateFrame("Frame", frameName, GameMenuFrame)
	buttonsFrame.reload = nil
	buttonsFrame:SetSize(1, 1)

	buttonsFrame.buttonAmount = 0
	function buttonsFrame:IncrementButtons()
		self.buttonAmount = self.buttonAmount + 1
	end

	function buttonsFrame:GetButtonAmount()
		return self.buttonAmount
	end

	return buttonsFrame
end

local function createAnchors()
	if TeleportMeButtonsFrameRight and not TeleportMeButtonsFrameRight.reload then
		if not db["Enabled"] then
			TeleportMeButtonsFrameRight:Hide()
			TeleportMeButtonsFrameLeft:Hide()
			return
		end
		if TeleportMeButtonsFrameLeft:IsVisible() and db["Teleports:Hearthstone"] == "rng" and TeleportMeButtonsFrameLeft.hearthstoneButton then
			tpm:SetRandomHearthstoneOnButton(TeleportMeButtonsFrameLeft.hearthstoneButton)
		end
		tpm.SecureButton:UpdateEquippedHighlights()
		return
	end
	if not db["Enabled"] then
		return
	end

	local buttonsFrameRight = TeleportMeButtonsFrameRight or anchorInit("RIGHT")
	local buttonsFrameLeft = TeleportMeButtonsFrameLeft or anchorInit("LEFT")
	buttonsFrameRight.buttonAmount = 0
	buttonsFrameLeft.buttonAmount = 0
	local buttonFrameYOffset = globalHeight / 2
	buttonsFrameLeft:SetPoint("TOPRIGHT", GameMenuFrame,  "TOPLEFT", -globalHeight - 1, -buttonFrameYOffset + 1)
	buttonsFrameRight:SetPoint("TOPLEFT", GameMenuFrame,  "TOPRIGHT", 0, -buttonFrameYOffset + 1)

	buttonsFrameLeft.hearthstoneButton = nil -- The previous one was recycled; set again below if created

	for _, teleport in ipairs(tpTable) do
		local showHearthstone = db["Teleports:Hearthstone"] ~= "disabled"
		local known
		-- Copies, so a hearthstone overwrite doesn't stick in tpTable when the setting changes
		local teleportType, teleportId = teleport.type, teleport.id

		-- Checks and overwrites
		if teleport.hearthstone and not showHearthstone then
			known = false -- Don't create it at all, a hidden button would leave a gap
		elseif teleport.hearthstone and db["Teleports:Hearthstone"] ~= "none" then -- Overwrite main HS with user set HS
			local toyId = db["Teleports:Hearthstone"]
			if toyId == "rng" then
				-- Nothing to pick from when the player has no hearthstone toys, or when toy data is briefly
				-- unavailable (e.g. during a loading screen). The regular hearthstone is used then.
				toyId = tpm:GetRandomHearthstone()
			end
			if toyId then
				teleportType, teleportId = "toy", toyId
				known = true
			else
				known = C_Item.GetItemCount(teleportId) > 0
			end
			tpm:DebugPrint("Overwrite Info:", known, teleportId, teleportType)
		elseif teleportType == "item" and C_Item.GetItemCount(teleportId) > 0 then
			known = true
		elseif
			teleportType == "toy" and PlayerHasToy(teleportId --[[@as integer]])
		then
			if teleport.quest then
				known = tpm:checkQuestCompletion(teleport.quest)
			else
				known = true
			end
		elseif
			teleportType == "spell" and IsSpellKnown(teleportId --[[@as integer]])
		then
			known = true
		end

		if showHearthstone and not known and teleport.hearthstone and db["Teleports:Hearthstone"] == "none" then -- Player has no HS in bags and not set a custom TP.
			print(APPEND .. L["No Hearthtone In Bags"])
		end

		-- Create Stuff
		if known and (teleportType == "toy" or teleportType == "item" or teleportType == "spell" or (showHearthstone and teleport.hearthstone)) then
			tpm:DebugPrint(teleport.hearthstone)
			local button = tpm.SecureButton:Create(buttonsFrameLeft, teleportType, nil, teleportId --[[@as integer]], teleport.hearthstone)
			local yOffset = -globalHeight * buttonsFrameLeft:GetButtonAmount()
			button:SetPoint("LEFT", buttonsFrameLeft, "TOPRIGHT", 0, yOffset)
			if teleport.hearthstone then -- store to replace item later
				buttonsFrameLeft.hearthstoneButton = button
			end
			buttonsFrameLeft:IncrementButtons()
		elseif teleport.type == "housing" and C_Housing and C_Housing.HasHousingExpansionAccess() then
			for _, houseInfo in ipairs(tpm.Housing:GetHouses()) do
				local button = tpm.Housing:CreateSecureHousingButton(houseInfo)
				button:SetParent(buttonsFrameLeft)
				local yOffset = -globalHeight * buttonsFrameLeft:GetButtonAmount()
				button:SetPoint("LEFT", buttonsFrameLeft, "TOPRIGHT", 0, yOffset)
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "wormholes" then
			local created = tpm.Flyout:CreateWormholes(teleport)
			if created then
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "item_teleports" then
			local created = tpm.Flyout:CreateItemTeleports(teleport)
			if created then
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "flyout" then
			local created = tpm.Flyout:Create(teleport, teleport.subtype == "mage" and "LEFT")
			if created then
				local frameAdded = teleport.subtype == "mage" and buttonsFrameLeft or buttonsFrameRight
				frameAdded:IncrementButtons()
			end
		end
	end

	local function CreateCurrentSeasonTeleports()
		local created = tpm.Flyout:CreateSeasonal()
		if created then
			buttonsFrameRight:IncrementButtons()
		end
	end

	CreateCurrentSeasonTeleports()
	tpm:updateHearthstone() -- XXX Temp as this fixes the rng icon if it's selected
end

-- Identifies which teleport spells are known, to tell whether the menu needs a rebuild
local function getKnownSpellsKey()
	local known = {}
	for spellId in pairs(shortNames) do
		if IsSpellKnown(spellId) then
			table.insert(known, spellId)
		end
	end
	for _, teleport in ipairs(tpTable) do
		if teleport.type == "spell" and IsSpellKnown(teleport.id) then
			table.insert(known, teleport.id)
		elseif teleport.type == "flyout" and select(4, GetFlyoutInfo(teleport.id)) then
			table.insert(known, "flyout" .. teleport.id)
		end
	end
	return table.concat(known, ",")
end

local shownSpellsKey

function tpm:ReloadFrames()
	if not GameMenuFrame:IsShown() then
		return
	end
	if InCombatLockdown() then
		return
	end
	if db["Button:Size"] then
		globalWidth = db["Button:Size"]
		globalHeight = db["Button:Size"]
	end

	tpm.TEXTURE_SCALE = db["Button:Texture:Zoom"] or 0

	-- Rebuilding closes all flyouts. Remember the open one, e.g. when equipping an item from
	-- a flyout triggers a bag update and with it a rebuild.
	local openFlyoutKey = tpm.Flyout:GetOpenFlyoutKey()

	tpm.Flyout:RecycleAll()
	tpm.SecureButton:RecycleAll()
	tpm.Housing:RecycleHousingButtons()

	if TeleportMeButtonsFrameRight then
		TeleportMeButtonsFrameRight.reload = true
	end

	-- Why can't we clear these? causes bugs when re-sizing.
	-- secureButtons = {}
	-- housingButtons = {}

	createAnchors()
	shownSpellsKey = getKnownSpellsKey()
	tpm.Flyout:ReopenFlyout(openFlyoutKey)
end

function tpm:CloseMainMenu()
	if InCombatLockdown() then -- Addons can't close the menu in combat, trying shows an "action blocked" message
		return
	end
	local db = tpm:GetOptions()
	if db["General:AutoClose"] and GameMenuFrame:IsShown() then
		HideUIPanel(GameMenuFrame)
	end
end

-- Slash Commands
SLASH_TPMENU1 = "/tpm"
SLASH_TPMENU2 = "/tpmenu"
SlashCmdList["TPMENU"] = function(msg)
	local args = { (" "):split(msg:lower()) }
	msg = args[1]

	if msg == "" then
		Settings.OpenToCategory(tpm:GetOptionsCategory())
	elseif msg == "filters" then
		Settings.OpenToCategory(tpm:GetOptionsCategory(msg))
	elseif msg == "housing" then
		tpm.Housing:DumpHouseData()
	else
		print(APPEND .. " unknown command: " .. msg)
	end
end
--------------------------------------
-- Loading
--------------------------------------

local function checkItemsLoaded(self)
	if self.continuableContainer then
		self.continuableContainer:Cancel()
	end

	self.continuableContainer = ContinuableContainer:Create()

	local function LoadItems(itemTable)
		for id, _ in ipairs(itemTable) do
			self.continuableContainer:AddContinuable(Item:CreateFromItemID(id))
		end
	end

	LoadItems(tpm.Wormholes)
	LoadItems(tpm.Hearthstones)
	LoadItems(tpm.ItemTeleports)

	local allLoaded = true
	local function OnItemsLoaded()
		if allLoaded then
			tpm:Setup()
			tpm:LoadOptions()
			self:UnregisterEvent("ADDON_LOADED")
		else
			checkItemsLoaded(self)
		end
	end

	allLoaded = self.continuableContainer:ContinueOnLoad(OnItemsLoaded)
end

-- Recomputes which teleports are currently available and redraws frames.
-- Called on login and every time the menu opens, and when bags, toys or
-- spells change while the menu or options are open.
function tpm:RefreshAvailableTeleports()
	tpm:SyncItemPossession()
	tpm:UpdateAvailableHearthstones()
	tpm:UpdateAvailableWormholes()
	tpm:UpdateAvailableItemTeleports()
	tpm:UpdateAvailableSeasonalTeleports()
	if tpm.RefreshHearthstoneOptions then -- Set once the options are loaded
		tpm:RefreshHearthstoneOptions()
	end
	tpm:ReloadFrames()
end

function tpm:Setup()
	if db["Button:Size"] then
		globalWidth = db["Button:Size"]
		globalHeight = db["Button:Size"]
	end

	tpm:RefreshAvailableTeleports()
	tpm:LoadHouses()

	if
		db["Teleports:Hearthstone"]
		and db["Teleports:Hearthstone"] ~= "rng"
		and db["Teleports:Hearthstone"] ~= "none"
		and db["Teleports:Hearthstone"] ~= "disabled"
		and #tpm.AvailableHearthstones > 0 -- None at all likely means the toy data isn't loaded yet, so don't reset
		and not PlayerHasToy(db["Teleports:Hearthstone"] --[[@as integer]])
	then
		print(APPEND .. L["Hearthone Reset Error"]:format(db["Teleports:Hearthstone"]))
		db["Teleports:Hearthstone"] = "none"
		tpm:updateHearthstone()
	end

	-- Not a ToggleGameMenu hook, since the micro menu button opens the menu without calling that
	GameMenuFrame:HookScript("OnShow", function()
		tpm:RefreshAvailableTeleports()
	end)
end

-- Event Handlers
local events = {}
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("BAG_UPDATE_DELAYED")
f:RegisterEvent("TOYS_UPDATED")
f:RegisterEvent("SPELLS_CHANGED")
f:SetScript("OnEvent", function(self, event, ...)
	events[event](self, ...)
end)

function events:ADDON_LOADED(...)
	local addOnName = ...

	if addOnName == "TeleportMenu" then
		db = tpm:GetOptions()
		tpm.settings.current_season = 2

		db.debug = false
		f:UnregisterEvent("ADDON_LOADED")
	end
end

function events:PLAYER_LOGIN()
	checkItemsLoaded(f)
	f:UnregisterEvent("PLAYER_LOGIN")
end

-- The menu and option pages refresh when opened, so skip the work while they're closed
local function refreshIfVisible()
	if GameMenuFrame:IsShown() or SettingsPanel:IsShown() then
		tpm:RefreshAvailableTeleports()
	end
end

function events:TOYS_UPDATED()
	refreshIfVisible()
end

function events:BAG_UPDATE_DELAYED()
	refreshIfVisible()
end

-- Also fires for unrelated spells, so only rebuild when a teleport was learned or lost
function events:SPELLS_CHANGED()
	if GameMenuFrame:IsShown() and getKnownSpellsKey() ~= shownSpellsKey then
		tpm:RefreshAvailableTeleports()
	end
end

-- Debug Functions
function tpm:DebugPrint(...)
	if not db.debug then
		return
	end
	print(APPEND, ...)
end
