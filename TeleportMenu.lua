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

-- The empty space between two buttons
function tpm:GetButtonSpacing()
	return db["Button:Spacing"] or 0
end

local IsSpellKnown = C_SpellBook.IsSpellKnown

local issecretvalue = issecretvalue or function() return false end
---@secret-guard value is-secret
---@param value any
---@return boolean
function tpm:IsSecret(value)
	return issecretvalue(value)
end

--------------------------------------
-- Teleport Tables
--------------------------------------

tpm.AvailableSeasonalTeleports = {}

local RANDOM_HEARTHSTONE_ICON = 1669494 -- misc_rune_pvp_random

local shortNames = {
	-- CATA
	[410080] = L["The Vortex Pinnacle"],
	[424142] = L["Throne of the Tides"],
	[445424] = L["Grim Batol"],
	[1326101] = L["The Stonecore"], -- Midnight S3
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
	[1326003] = L["Thraegar's Stand"], -- Midnight S3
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

-- key: teleports that replace each other share one, so a saved order works for every character
-- requires: picks which one of those the preview in the options shows when none is available
local tpTable = {
	-- Hearthstones
	{ id = 6948, type = "item", hearthstone = true }, -- Hearthstone
	{ id = 1233637, type = "housing" }, -- Teleport Home (one button per house)
	{ id = 556, type = "spell" }, -- Astral Recall (Shaman)
	{ id = 110560, type = "toy", quest = { 34378, 34586 } }, -- Garrison Hearthstone
	{ id = 140192, type = "toy", quest = { 44184, 44663 } }, -- Dalaran Hearthstone
	-- Engineering
	{ type = "wormholes", iconId = 4620673, tooltip = { type = "profession", id = 202 } }, -- Engineering Wormholes
	{ type = "item_teleports", iconId = 133655, tooltip = { type = "item_teleports" } }, -- Item Teleports
	-- Class Teleports
	{ id = 1, type = "flyout", iconId = 237509, subtype = "mage", requires = { faction = "Horde" }, key = "mage_teleports" }, -- Teleport (Mage) (Horde)
	{ id = 8, type = "flyout", iconId = 237509, subtype = "mage", requires = { faction = "Alliance" }, key = "mage_teleports" }, -- Teleport (Mage) (Alliance)
	{ id = 11, type = "flyout", iconId = 135744, subtype = "mage", requires = { faction = "Horde" }, key = "mage_portals" }, -- Portals (Mage) (Horde)
	{ id = 12, type = "flyout", iconId = 135748, subtype = "mage", requires = { faction = "Alliance" }, key = "mage_portals" }, -- Portals (Mage) (Alliance)
	{ id = 126892, type = "spell" }, -- Zen Pilgrimage (Monk)
	{ id = 50977, type = "spell" }, -- Death Gate (Death Knight)
	{ id = 18960, type = "spell", key = "druid" }, -- Teleport: Moonglade (Druid)
	{ id = 193753, type = "spell", key = "druid" }, -- Dreamwalk (Druid) (replaces Teleport: Moonglade)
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
	{ type = "seasonal", iconId = 5927657, name = L["Season " .. tpm.settings.current_season], tooltip = { type = "seasonalteleport" } },
}

--------------------------------------
-- Functions
--------------------------------------

function tpm:GetShortName(spellId)
	return shortNames[spellId]
end

local reportedNames = {}
function tpm:GetIconText(spellId)
	local text = shortNames[spellId]
	if text then
		return text
	end
	if not reportedNames[spellId] then
		reportedNames[spellId] = true
		print(APPEND .. "No short name found for spellID " .. spellId .. ", please report this on GitHub")
	end
end

-- Teleports by challenge mode map ID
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
	-- Midnight S3
	[3] = {
		[169] = 159896, -- Iron Docks
		[251] = 410074, -- The Underrot
		[380] = 354469, -- Sanguine Depths
		[403] = 393222, -- Uldaman: Legacy of Tyr
		[541] = 1326101, -- The Stonecore
		[558] = 1254572, -- Magisters' Terrace
		[560] = 1254559, -- Maisara Caverns
		[593] = 1326003, -- Thraegar's Stand
	},
}

-- Picks the season that has the most of the game's current dungeons, since some dungeons return in a later
-- season. That way a new season doesn't need an update on the day it starts.
local function updateCurrentSeason(mapIds)
	local mostMatches = 0
	for season, teleports in ipairs(seasonalTeleports) do
		local matches = 0
		for _, mapId in ipairs(mapIds) do
			if teleports[mapId] then
				matches = matches + 1
			end
		end
		if matches > 0 and matches >= mostMatches then -- The newest season wins a tie
			mostMatches = matches
			tpm.settings.current_season = season
		end
	end

	for _, teleport in ipairs(tpTable) do
		if teleport.type == "seasonal" then
			teleport.name = L["Season " .. tpm.settings.current_season]
		end
	end
end

function tpm:UpdateAvailableSeasonalTeleports()
	local availableSeasonalTeleports = {}
	local mapIds = C_ChallengeMode.GetMapTable()
	updateCurrentSeason(mapIds)

	for _, mapId in ipairs(mapIds) do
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
		hearthstoneButton.icon:SetTexture(RANDOM_HEARTHSTONE_ICON)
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

--------------------------------------
-- Button Order
--------------------------------------

local ORDER_KEY = "Button:Order" -- List of teleport keys; nil means the order of tpTable
local SIDES_KEY = "Button:Sides" -- Side per teleport key, only for the ones that were moved to the other side
local HIDDEN_KEY = "Button:Hidden" -- Set of teleport keys the player hid

-- Identifies a teleport in the saved order. Teleports with the same key move together.
local function getTeleportKey(teleport)
	return teleport.key or (teleport.id and teleport.type .. ":" .. teleport.id) or teleport.type
end

local function getDefaultSide(teleport)
	return (teleport.type == "seasonal" or teleport.subtype == "path") and "RIGHT" or "LEFT"
end

local function getSide(teleport)
	local sides = db[SIDES_KEY]
	return type(sides) == "table" and sides[getTeleportKey(teleport)] or getDefaultSide(teleport)
end

local function setSide(key, side)
	local sides = type(db[SIDES_KEY]) == "table" and db[SIDES_KEY] or {}
	for _, teleport in ipairs(tpTable) do
		if getTeleportKey(teleport) == key then
			sides[key] = side ~= getDefaultSide(teleport) and side or nil
			break
		end
	end
	db[SIDES_KEY] = sides
end

local function isHidden(key)
	local hidden = db[HIDDEN_KEY]
	return type(hidden) == "table" and hidden[key] == true
end

function tpm:SetTeleportHidden(key, hide)
	local hidden = type(db[HIDDEN_KEY]) == "table" and db[HIDDEN_KEY] or {}
	hidden[key] = hide or nil
	db[HIDDEN_KEY] = next(hidden) and hidden or nil
	tpm:ReloadFrames()
end

-- Every teleport key in the order set by the player, including ones that aren't available now
local function getOrderedKeys()
	local isValid, defaults = {}, {}
	for _, teleport in ipairs(tpTable) do
		local key = getTeleportKey(teleport)
		if not isValid[key] then
			isValid[key] = true
			table.insert(defaults, key)
		end
	end

	local saved = db[ORDER_KEY]
	if type(saved) ~= "table" then
		return defaults
	end

	local keys, used = {}, {}
	for _, key in ipairs(saved) do
		if isValid[key] and not used[key] then
			used[key] = true
			table.insert(keys, key)
		end
	end
	-- Teleports added to the addon after the order was saved go after the one they follow by default
	for i, key in ipairs(defaults) do
		if not used[key] then
			used[key] = true
			local previousIndex = i > 1 and tIndexOf(keys, defaults[i - 1]) or 0
			table.insert(keys, previousIndex + 1, key)
		end
	end
	return keys
end

local function getOrderedTeleports()
	if type(db[ORDER_KEY]) ~= "table" then
		return tpTable
	end

	local teleportsByKey = {}
	for _, teleport in ipairs(tpTable) do
		local key = getTeleportKey(teleport)
		teleportsByKey[key] = teleportsByKey[key] or {}
		table.insert(teleportsByKey[key], teleport)
	end

	local ordered = {}
	for _, key in ipairs(getOrderedKeys()) do
		for _, teleport in ipairs(teleportsByKey[key]) do
			table.insert(ordered, teleport)
		end
	end
	return ordered
end

-- Moves a teleport to a side of the menu, directly after previousKey, or before nextKey when it becomes
-- the first. Both are nil when that side is empty.
function tpm:MoveTeleport(key, side, previousKey, nextKey)
	setSide(key, side)

	local keys = getOrderedKeys()
	if previousKey or nextKey then
		table.remove(keys, tIndexOf(keys, key))
		local index
		if previousKey then
			index = tIndexOf(keys, previousKey) + 1
		else
			index = tIndexOf(keys, nextKey)
		end
		table.insert(keys, index, key)
	end
	db[ORDER_KEY] = keys
	tpm:ReloadFrames()
end

function tpm:HasCustomLayout()
	return type(db[ORDER_KEY]) == "table" or type(db[HIDDEN_KEY]) == "table"
end

function tpm:ResetLayout()
	db[ORDER_KEY] = nil
	db[SIDES_KEY] = nil
	db[HIDDEN_KEY] = nil
	tpm:ReloadFrames()
end

--------------------------------------
-- Menu Buttons
--------------------------------------

local function anchorInit(side)
	local frameName = side == "LEFT" and "TeleportMeButtonsFrameLeft" or "TeleportMeButtonsFrameRight"
	local buttonsFrame = CreateFrame("Frame", frameName, GameMenuFrame)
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

-- The hearthstone to use according to the options, as type and id, or nil when there is none. When it's
-- disabled in the options that's the regular one, as that only removes it from the menu.
function tpm:GetSelectedHearthstone()
	local hearthstone = db["Teleports:Hearthstone"]
	if hearthstone == "rng" then
		-- Nothing to pick from when the player has no hearthstone toys, or when toy data is briefly
		-- unavailable (e.g. during a loading screen). The regular hearthstone is used then.
		hearthstone = tpm:GetRandomHearthstone() or "none"
	end
	if hearthstone ~= "none" and hearthstone ~= "disabled" then
		return "toy", hearthstone
	elseif C_Item.GetItemCount(6948) > 0 then
		return "item", 6948
	end
end

-- Which button a teleport currently gets, as type and id, or nil when it's not available
local function getTeleportButton(teleport)
	local teleportType, teleportId = teleport.type, teleport.id
	if teleport.hearthstone then
		if db["Teleports:Hearthstone"] == "disabled" then
			return -- Don't create it at all, a hidden button would leave a gap
		end
		return tpm:GetSelectedHearthstone()
	end

	local known
	if teleportType == "item" then
		known = C_Item.GetItemCount(teleportId) > 0
	elseif teleportType == "toy" then
		known = PlayerHasToy(teleportId) and (not teleport.quest or tpm:checkQuestCompletion(teleport.quest))
	elseif teleportType == "spell" then
		known = IsSpellKnown(teleportId)
	end
	if known then
		return teleportType, teleportId
	end
end

local function createAnchors()
	if not db["Enabled"] then
		return
	end

	local buttonsFrameRight = TeleportMeButtonsFrameRight or anchorInit("RIGHT")
	local buttonsFrameLeft = TeleportMeButtonsFrameLeft or anchorInit("LEFT")
	buttonsFrameRight.buttonAmount = 0
	buttonsFrameLeft.buttonAmount = 0
	local buttonFrameYOffset = globalHeight / 2
	local rowHeight = globalHeight + tpm:GetButtonSpacing()
	buttonsFrameLeft:SetPoint("TOPRIGHT", GameMenuFrame,  "TOPLEFT", -globalHeight - 1, -buttonFrameYOffset + 1)
	buttonsFrameRight:SetPoint("TOPLEFT", GameMenuFrame,  "TOPRIGHT", 0, -buttonFrameYOffset + 1)

	buttonsFrameLeft.hearthstoneButton = nil -- The previous one was recycled; set again below if created

	for _, teleport in ipairs(getOrderedTeleports()) do
		local side = getSide(teleport)
		local buttonsFrame = side == "LEFT" and buttonsFrameLeft or buttonsFrameRight
		if isHidden(getTeleportKey(teleport)) then
			tpm:DebugPrint("Hidden:", getTeleportKey(teleport))
		elseif teleport.type == "housing" then
			if C_Housing and C_Housing.HasHousingExpansionAccess() then
				for _, houseInfo in ipairs(tpm.Housing:GetHouses()) do
					local button = tpm.Housing:CreateSecureHousingButton(houseInfo)
					button:SetParent(buttonsFrame)
					button:SetPoint("LEFT", buttonsFrame, "TOPRIGHT", 0, -rowHeight * buttonsFrame:GetButtonAmount())
					buttonsFrame:IncrementButtons()
				end
			end
		elseif teleport.iconId then -- All flyouts
			if tpm.Flyout:Create(teleport, side) then
				buttonsFrame:IncrementButtons()
			end
		else
			local buttonType, buttonId = getTeleportButton(teleport)
			if buttonType then
				local button = tpm.SecureButton:Create(buttonsFrame, buttonType, nil, buttonId --[[@as integer]], teleport.hearthstone)
				button:SetPoint("LEFT", buttonsFrame, "TOPRIGHT", 0, -rowHeight * buttonsFrame:GetButtonAmount())
				if teleport.hearthstone then -- store to replace item later, whichever side it's on
					buttonsFrameLeft.hearthstoneButton = button
				end
				buttonsFrame:IncrementButtons()
			elseif teleport.hearthstone and db["Teleports:Hearthstone"] == "none" then -- Player has no HS in bags and not set a custom TP.
				print(APPEND .. L["No Hearthtone In Bags"])
			end
		end
	end

	tpm:updateHearthstone() -- XXX Temp as this fixes the rng icon if it's selected
end

-- The name of the setting that keeps an otherwise available teleport out of the menu, if any
local function getDisablingSetting(teleport)
	if teleport.hearthstone then
		return db["Teleports:Hearthstone"] == "disabled" and L["Hearthstone Toy"] or nil
	end
	if teleport.subtype == "path" and not teleport.currentExpansion and db["Teleports:Seasonal:Only"] and select(4, GetFlyoutInfo(teleport.id)) then
		return L["Seasonal Teleports"]
	end
end

-- Describes every button there is, in order, for the preview in the options. Each is
-- { key, side, icon, text?, tooltip = { type, id, hearthstone }?, houseInfo?, teleports?, hidden, available, disabledBy? }
-- available: false when it's not learned or owned, or turned off by the disabledBy setting
function tpm:GetMenuButtons()
	local buttons = {}
	if not db["Enabled"] then
		return buttons
	end

	-- Teleports that share a key replace each other, so an unavailable one is only listed if there's no other
	local listed, unavailableIndex = {}, {}

	local function addButton(teleport, info)
		local key = getTeleportKey(teleport)
		info.key = key
		info.side = getSide(teleport)
		info.hidden = isHidden(key)
		info.available = true
		if unavailableIndex[key] then
			buttons[unavailableIndex[key]] = info
			unavailableIndex[key] = nil
		else
			table.insert(buttons, info)
		end
		listed[key] = true
	end

	local function addUnavailable(teleport, info)
		local key = getTeleportKey(teleport)
		if listed[key] or not tpm:MeetsRequirement(teleport.requires) then
			return
		end
		addButton(teleport, info)
		info.available = false
		info.disabledBy = getDisablingSetting(teleport)
		unavailableIndex[key] = #buttons
	end

	for _, teleport in ipairs(getOrderedTeleports()) do
		if teleport.type == "housing" then
			local houses = C_Housing and C_Housing.HasHousingExpansionAccess() and tpm.Housing:GetHouses() or {}
			for _, houseInfo in ipairs(houses) do
				addButton(teleport, { icon = tpm.Housing:GetTeleportIcon(), houseInfo = houseInfo })
			end
			if #houses == 0 then
				addUnavailable(teleport, { icon = tpm.Housing:GetTeleportIcon() })
			end
		elseif teleport.iconId then -- All flyouts
			local teleports = tpm.Flyout:GetTeleports(teleport)
			local add = teleports and addButton or addUnavailable
			add(teleport, {
				icon = teleport.iconId,
				text = teleport.name,
				tooltip = teleport.tooltip or { type = "flyout", id = teleport.id },
				teleports = teleports,
			})
		else
			local buttonType, buttonId = getTeleportButton(teleport)
			if buttonType then
				local icon = tpm:GetTeleportIcon(buttonType, buttonId)
				if teleport.hearthstone and buttonType == "toy" and db["Teleports:Hearthstone"] == "rng" then
					icon = RANDOM_HEARTHSTONE_ICON
				end
				addButton(teleport, { icon = icon, tooltip = { type = buttonType, id = buttonId, hearthstone = teleport.hearthstone } })
			else
				addUnavailable(teleport, { icon = tpm:GetTeleportIcon(teleport.type, teleport.id), tooltip = { type = teleport.type, id = teleport.id } })
			end
		end
	end
	return buttons
end

function tpm:GetTeleportIcon(teleportType, id)
	if teleportType == "spell" then
		return C_Spell.GetSpellTexture(id)
	end
	return C_Item.GetItemIconByID(tonumber(id) --[[@as integer]])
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

local shownSpellsKey, previewSpellsKey -- For the menu and the preview in the options

function tpm:ReloadFrames()
	if tpm.Preview:IsShown() then
		tpm.Preview:Refresh()
		previewSpellsKey = getKnownSpellsKey()
	end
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
		tpm:RequestHousesOnce()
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
f:SetScript("OnEvent", function(_, event, ...)
	events[event](events, ...)
end)

function events:ADDON_LOADED(...)
	local addOnName = ...

	if addOnName == "TeleportMenu" then
		db = tpm:GetOptions()
		db.debug = false
		f:UnregisterEvent("ADDON_LOADED")
	end
end

function events:PLAYER_LOGIN()
	f:UnregisterEvent("PLAYER_LOGIN")
	tpm:Setup()
	tpm:LoadOptions()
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
	local menuShown, previewShown = GameMenuFrame:IsShown(), tpm.Preview:IsShown()
	if not menuShown and not previewShown then
		return
	end
	local spellsKey = getKnownSpellsKey()
	if (menuShown and spellsKey ~= shownSpellsKey) or (previewShown and spellsKey ~= previewSpellsKey) then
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
