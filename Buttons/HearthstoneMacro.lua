local _, tpm = ...

--------------------------------------
-- Libraries
--------------------------------------

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")

--------------------------------------
-- Locales
--------------------------------------

local BUTTON_NAME = "TeleportMenuHearthstone" -- Used in the macros of players, so don't rename it
local MACRO_NAME = "TPM Hearthstone" -- At most 16 characters
local HEARTHSTONE_ID = 6948 -- Original Hearthstone, used for the macro's tooltip and icon
local DALARAN_HEARTHSTONE_ID = 140192
local GARRISON_HEARTHSTONE_ID = 110560

--------------------------------------
-- Button
--------------------------------------

-- An invisible button for macros to click. It's created while loading, as that's not possible in combat.
local button = CreateFrame("Button", BUTTON_NAME, UIParent, "SecureActionButtonTemplate")
button:RegisterForClicks("AnyUp")
button:SetAttribute("useOnKeyDown", false) -- /click only sends the release of the button
button:SetAttribute("type", "item")
button:SetAttribute("item", "item:" .. HEARTHSTONE_ID)

-- Left click: original dynamic logic (random if TPM's hearthstone option is set to "Random")
-- Middle click: Garrison Hearthstone
-- Right click: Dalaran Hearthstone
button:SetScript("PreClick", function(self, mouseButton)
	if InCombatLockdown() then -- Attributes can't change now, and hearthstones can't be used in combat anyway
		return
	end

	if mouseButton == "MiddleButton" then
		self:SetAttribute("type", "item")
		self:SetAttribute("item", "item:" .. GARRISON_HEARTHSTONE_ID)
		self:SetAttribute("toy", nil)
		return
	elseif mouseButton == "RightButton" then
		self:SetAttribute("type", "item")
		self:SetAttribute("item", "item:" .. DALARAN_HEARTHSTONE_ID)
		self:SetAttribute("toy", nil)
		return
	end

	-- Left click: original behaviour
	tpm:UpdateAvailableHearthstones() -- Not kept up to date while the menu is closed
	local buttonType, id = tpm:GetSelectedHearthstone()
	if buttonType == "toy" then
		self:SetAttribute("type", "toy")
		self:SetAttribute("toy", id)
	else
		self:SetAttribute("type", "item")
		self:SetAttribute("toy", nil)
		if id then
			self:SetAttribute("item", "item:" .. id)
		end
		if not buttonType then
			print(L["AddonNamePrint"] .. L["No Hearthtone In Bags"])
		end
	end
end)

--------------------------------------
-- Macro
--------------------------------------

-- Puts the macro on the cursor to drop on an action bar, after creating it if it doesn't exist yet
function tpm:PickupHearthstoneMacro()
	if InCombatLockdown() then
		print(L["AddonNamePrint"] .. L["Not In Combat Tooltip"])
		return
	end
	if GetMacroIndexByName(MACRO_NAME) == 0 then
		if GetNumMacros() >= Constants.MacroConsts.MAX_ACCOUNT_MACROS then
			print(L["AddonNamePrint"] .. L["Macros Full"])
			return
		end
		-- Keep the original Hearthstone tooltip and icon.
		-- /cancelform lets Druids drop their shapeshift before casting (no-op for other classes).
		-- /stopcasting interrupts the current cast before using the hearthstone.
		-- [button:3]/[button:2] route middle/right clicks explicitly to the safe button
		-- so PreClick can detect them via the mouseButton parameter.
		local body = "#showtooltip item:" .. HEARTHSTONE_ID
			.. "\n/cancelform"
			.. "\n/stopcasting"
			.. "\n/click [button:3] " .. BUTTON_NAME .. " MiddleButton;"
			.. " [button:2] " .. BUTTON_NAME .. " RightButton; " .. BUTTON_NAME
		CreateMacro(MACRO_NAME, C_Item.GetItemIconByID(HEARTHSTONE_ID), body)
	end
	PickupMacro(GetMacroIndexByName(MACRO_NAME))
end
