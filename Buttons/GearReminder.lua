local _, tpm = ...
local GearReminder = {}
tpm.GearReminder = GearReminder

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")

--------------------------------------
-- Settings
--------------------------------------

-- Some teleport items have to be worn, so they take the place of your own gear. This remembers what you wore
-- and shows a pop-up after teleporting that can put it back. It never changes gear without a click.

local SETTING_KEY = "General:GearReminder"
local SWAP_KEY = "Gear:Swap" -- Per character: { items = { [slot] = worn teleport item }, gear = { [slot] = GUID of your own item }, due }
local POSITION_KEY = "Gear:Position"
local EQUIP_TIME = 5 -- Seconds a clicked item has to get equipped
local ARRIVAL_TIME = 3 -- Seconds after the cast, for teleports without a loading screen

local pending -- The teleport item that was clicked to equip it: { itemId, gear, time }
local restoreQueue = {} -- What still has to be put back: { slot, guid }
local popup

--------------------------------------
-- Gear
--------------------------------------

local function getSwap()
	return TeleportMenuCharDB and TeleportMenuCharDB[SWAP_KEY]
end

local function getOrCreateSwap()
	TeleportMenuCharDB[SWAP_KEY] = TeleportMenuCharDB[SWAP_KEY] or { items = {}, gear = {} }
	return TeleportMenuCharDB[SWAP_KEY]
end

-- Nobody needs a reminder for a shirt or tabard that didn't replace another one
local function isCosmetic(slot)
	return slot == INVSLOT_BODY or slot == INVSLOT_TABARD
end

local function isWorn(slot, itemId)
	return itemId ~= nil and GetInventoryItemID("player", slot) == itemId
end

-- The slots that have a teleport item in them now, in order
local function getTeleportSlots(swap)
	local slots = {}
	for slot, itemId in pairs(swap.items) do
		if isWorn(slot, itemId) then
			table.insert(slots, slot)
		end
	end
	table.sort(slots)
	return slots
end

-- The bag and slot of an item, or nil when it's not in your bags
local function findInBags(guid)
	local location = guid and C_Item.GetItemLocation(guid)
	if location and location:IsBagAndSlot() then
		local bag, slot = location:GetBagAndSlot()
		if bag >= 0 and bag <= NUM_TOTAL_EQUIPPED_BAG_SLOTS then -- Higher ones are in the bank
			return bag, slot
		end
	end
end

-- What can be put back as { slot, guid }, main hand before off-hand
local function getRestorableGear(swap)
	local restorable = {}
	local function add(slot)
		if findInBags(swap.gear[slot]) then
			table.insert(restorable, { slot = slot, guid = swap.gear[slot] })
		end
	end
	for _, slot in ipairs(getTeleportSlots(swap)) do
		add(slot)
		if slot == INVSLOT_MAINHAND and not swap.items[INVSLOT_OFFHAND] and not GetInventoryItemID("player", INVSLOT_OFFHAND) then
			add(INVSLOT_OFFHAND) -- Taken off by a two-handed teleport item
		end
	end
	return restorable
end

-- One at a time, as the off-hand can only go back once the two-hander is gone
local function restoreNext()
	local entry = table.remove(restoreQueue, 1)
	local bag, bagSlot = findInBags(entry and entry.guid)
	if not bag or InCombatLockdown() then
		return
	end
	ClearCursor()
	C_Container.PickupContainerItem(bag, bagSlot)
	if CursorHasItem() and C_PaperDollInfo.CursorCanGoInSlot(entry.slot) and not IsInventoryItemLocked(entry.slot) then
		PickupInventoryItem(entry.slot)
	else
		ClearCursor()
	end
end

--------------------------------------
-- Pop-up
--------------------------------------

local function createPopup()
	popup = CreateFrame("Frame", "TeleportMenuGearReminder", UIParent, "TooltipBackdropTemplate")
	popup:SetSize(340, 106)
	popup:SetFrameStrata("HIGH")
	popup:SetClampedToScreen(true)
	popup:Hide()

	local position = TeleportMenuDB[POSITION_KEY]
	if position then
		popup:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
	else
		popup:SetPoint("CENTER", UIParent, "CENTER", 0, 120) -- Just above your character
	end
	popup:EnableMouse(true)
	popup:SetMovable(true)
	popup:RegisterForDrag("LeftButton")
	popup:SetScript("OnDragStart", popup.StartMoving)
	popup:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint()
		TeleportMenuDB[POSITION_KEY] = { point = point, relativePoint = relativePoint, x = x, y = y }
	end)

	popup.title = popup:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	popup.title:SetPoint("TOP", 0, -10)
	popup.title:SetText(L["ADDON_NAME"])

	popup.icon = popup:CreateTexture(nil, "ARTWORK")
	popup.icon:SetSize(32, 32)
	popup.icon:SetPoint("TOPLEFT", 12, -30)

	popup.text = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	popup.text:SetPoint("TOPLEFT", popup.icon, "TOPRIGHT", 10, 0)
	popup.text:SetPoint("TOPRIGHT", -12, -30)
	popup.text:SetHeight(32)
	popup.text:SetJustifyH("LEFT")
	popup.text:SetJustifyV("MIDDLE")

	popup.close = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
	popup.close:SetPoint("TOPRIGHT", -2, -2)
	popup.close:SetScript("OnClick", function()
		TeleportMenuCharDB[SWAP_KEY] = nil
		popup:Hide()
	end)

	popup.restore = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
	popup.restore:SetSize(316, 24)
	popup.restore:SetPoint("BOTTOM", 0, 10)
	popup.restore:SetScript("OnClick", function()
		restoreQueue = getRestorableGear(getSwap())
		restoreNext()
	end)
end

-- Shows, updates or hides the pop-up
function GearReminder:Update()
	local swap = getSwap()
	local slots = swap and swap.due and tpm:GetOptions()[SETTING_KEY] and getTeleportSlots(swap) or {}
	if #slots == 0 then
		if popup then
			popup:Hide()
		end
		return
	end

	local inCombat = InCombatLockdown()
	if not popup then
		createPopup()
	end
	if inCombat and not popup:IsShown() then -- Your gear can't be changed now, so wait until combat ends
		return
	end

	local links = {}
	for _, slot in ipairs(slots) do
		table.insert(links, GetInventoryItemLink("player", slot))
	end
	popup.icon:SetTexture(GetInventoryItemTexture("player", slots[1]))
	popup.text:SetText(L["Still Wearing"]:format(table.concat(links, ", ")))

	local restorableLinks = {} -- Links have the color of the item's quality
	for _, entry in ipairs(getRestorableGear(swap)) do
		local bag, bagSlot = findInBags(entry.guid)
		table.insert(restorableLinks, C_Item.GetItemLink(ItemLocation:CreateFromBagAndSlot(bag, bagSlot)))
	end
	popup.restore:SetShown(#restorableLinks > 0)
	popup.restore:SetText(L["Put Back"]:format(table.concat(restorableLinks, ", ")))
	popup.restore:SetEnabled(not inCombat)
	popup:SetHeight(#restorableLinks > 0 and 106 or 74)
	popup:Show()
end

--------------------------------------
-- Tracking
--------------------------------------

-- Call before clicking a teleport item that isn't worn yet, while your own gear is still on
function GearReminder:BeforeEquip(itemId)
	if not tpm:GetOptions()[SETTING_KEY] then
		return
	end
	local gear = {}
	for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
		local location = ItemLocation:CreateFromEquipmentSlot(slot)
		if C_Item.DoesItemExist(location) then
			gear[slot] = C_Item.GetItemGUID(location)
		end
	end
	-- Another teleport item may already be in the place of your own gear
	local swap = getSwap()
	for _, slot in ipairs(swap and getTeleportSlots(swap) or {}) do
		gear[slot] = swap.gear[slot]
		if slot == INVSLOT_MAINHAND then
			gear[INVSLOT_OFFHAND] = gear[INVSLOT_OFFHAND] or swap.gear[INVSLOT_OFFHAND]
		end
	end
	pending = { itemId = itemId, gear = gear, time = GetTime() }
end

-- Call before teleporting with an item that's already worn. Only needed for items that weren't equipped
-- through the menu, as it's unknown then what was worn before.
function GearReminder:BeforeTeleport(itemId)
	if not tpm:GetOptions()[SETTING_KEY] then
		return
	end
	for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
		if isWorn(slot, itemId) and not isCosmetic(slot) then
			local swap = getOrCreateSwap()
			if swap.items[slot] ~= itemId then
				swap.items[slot] = itemId
				swap.gear[slot] = nil
			end
		end
	end
end

local function remind()
	local swap = getSwap()
	if swap then
		swap.due = true
		GearReminder:Update()
	end
end

local events = {}
local f = CreateFrame("Frame")
f:SetScript("OnEvent", function(_, event, ...)
	events[event](events, ...)
end)
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

function events:PLAYER_EQUIPMENT_CHANGED(slot)
	if pending and isWorn(slot, pending.itemId) then
		if GetTime() - pending.time <= EQUIP_TIME and (pending.gear[slot] or not isCosmetic(slot)) then
			local swap = getOrCreateSwap()
			swap.items[slot] = pending.itemId
			swap.gear[slot] = pending.gear[slot]
			if slot == INVSLOT_MAINHAND then
				swap.gear[INVSLOT_OFFHAND] = pending.gear[INVSLOT_OFFHAND]
			end
			swap.due = nil -- Not before it's used
		end
		pending = nil
	end

	local swap = getSwap()
	if swap and swap.items[slot] and not isWorn(slot, swap.items[slot]) then
		swap.items[slot] = nil
		swap.gear[slot] = nil
		if not next(swap.items) then
			TeleportMenuCharDB[SWAP_KEY] = nil
		end
	end

	if #restoreQueue > 0 then
		restoreNext()
	end
	GearReminder:Update()
end

function events:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	local swap = getSwap()
	if not swap or tpm:IsSecret(spellId) then
		return
	end
	for _, slot in ipairs(getTeleportSlots(swap)) do
		local _, itemSpellId = C_Item.GetItemSpell(swap.items[slot])
		if itemSpellId == spellId then
			-- The loading screen is yet to come, PLAYER_ENTERING_WORLD shows the pop-up after it
			swap.due = true
			C_Timer.After(ARRIVAL_TIME, function()
				GearReminder:Update()
			end)
			return
		end
	end
end

-- In case it was equipped but not used, or the cast couldn't be recognized
function events:ZONE_CHANGED_NEW_AREA()
	remind()
end

function events:PLAYER_ENTERING_WORLD()
	GearReminder:Update()
end

function events:PLAYER_REGEN_DISABLED()
	GearReminder:Update()
end

function events:PLAYER_REGEN_ENABLED()
	GearReminder:Update()
end
