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
local HEARTHSTONE_ID = 6948

--------------------------------------
-- Button
--------------------------------------

-- An invisible button for macros to click. It's created while loading, as that's not possible in combat.
local button = CreateFrame("Button", BUTTON_NAME, UIParent, "SecureActionButtonTemplate")
button:RegisterForClicks("AnyUp")
button:SetAttribute("useOnKeyDown", false) -- /click only sends the release of the button
button:SetAttribute("type", "item")
button:SetAttribute("item", "item:" .. HEARTHSTONE_ID)

-- Uses the hearthstone from the options, or a new random one for every click
button:SetScript("PreClick", function(self)
	if InCombatLockdown() then -- Attributes can't change now, and hearthstones can't be used in combat anyway
		return
	end
	tpm:UpdateAvailableHearthstones() -- Not kept up to date while the menu is closed
	local buttonType, id = tpm:GetSelectedHearthstone()
	if buttonType == "toy" then
		self:SetAttribute("type", "toy")
		self:SetAttribute("toy", id)
	else
		self:SetAttribute("type", "item")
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
		-- The regular hearthstone gives the macro its tooltip and cooldown, which all hearthstones share
		local body = "#showtooltip item:" .. HEARTHSTONE_ID .. "\n/click " .. BUTTON_NAME
		CreateMacro(MACRO_NAME, C_Item.GetItemIconByID(HEARTHSTONE_ID), body)
	end
	PickupMacro(GetMacroIndexByName(MACRO_NAME))
end
