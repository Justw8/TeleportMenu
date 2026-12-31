local _, tpm = ...

--- @type { [integer]: boolean }
tpm.ItemTeleports = {
	-- Kirin Tor rings
	-- Slight note on these, it is technically possible to have ALL of them, but that'd cost too much inventory space if you ask me.
	[32757] = true, -- Blessed Medallion of Karabor
	[37863] = true, -- Direbrew's Remote
	[40586] = true, -- Band of the Kirin Tor
	[44935] = true, -- Ring of the Kirin Tor
	[40585] = true, -- Signet of the Kirin Tor
	[44934] = true, -- Loop of the Kirin Tor
	[45688] = true, -- Inscribed Band of the Kirin Tor
	[45690] = true, -- Inscribed Ring of the Kirin Tor
	[45691] = true, -- Inscibed Signet of the Kirin Tor
	[45689] = true, -- Inscribed Loop of the Kirin Tor
	[48954] = true, -- Etched Band of the Kirin Tor
	[48955] = true, -- Etched Loop of the Kirin Tor
	[48956] = true, -- Etched Ring of the Kirin Tor
	[48957] = true, -- Etched Signet of the Kirin Tor
	[51557] = true, -- Runed Signet of the Kirin Tor
	[51558] = true, -- Runed Loop of the Kirin Tor
	[51559] = true, -- Runed Ring of the Kirin Tor
	[51560] = true, -- Runed Band of the Kirin Tor
	[52251] = true, -- Jaina's Locket
	-- Faction Cloaks
	[63206] = true, -- Wrap of Unity: Stormwind
	[63207] = true, -- Wrap of Unity: Orgrimmar
	[63352] = true, -- Shroud of Cooperation: Stormwind
	[63353] = true, -- Shroud of Cooperation: Orgrimmar
	[65274] = true, -- Cloak of Coordination: Orgrimmar
	[65360] = true, -- Cloak of Coordination: Stormwind
	-- Other items
	[28585] = true, -- Ruby Slippers
	[43824] = true, -- The Schools of Arcane Magic - Mastery
	[46874] = true, -- Argent Crusader's Tabard
	[50287] = true, -- Boots of the Bay
	[58487] = true, -- Potion of Deepholm
	[61379] = true, -- Gidwin's Hearthstone
	[63378] = true, -- Hellscream's Reach Tabard
	[63379] = true, -- Baradin's Wardens Tabard
	[64457] = true, -- The Last Relic of Argus
	[68808] = true, -- Hero's Hearthstone
	[68809] = true, -- Veteran's Hearthstone
	[87548] = true, -- Lorewalker's Lodestone
	[92510] = true, -- Vol'jin's Hearthstone
	[95050] = true, -- The Brassiest Knuckle (Brawl'gar Arena)
	[95051] = true, -- The Brassiest Knuckle (Bizmo's Brawlpub)
	[95567] = true, -- Kirin Tor Beacon
	[95568] = true, -- Sunreaver Beacon
	[103678] = true, -- Time-Lost Artifact (trinket)
	[117389] = true, -- Draenor Archaeologist's Lodestone
	[118662] = true, -- Bladespire Relic
	[118663] = true, -- Relic of Karabor
	[118907] = true, -- Pit Fighter's Punching Ring (Bizmo's Brawlpub)
	[118908] = true, -- Pit Fighter's Punching Ring (Brawl'gar Arena)
	[119183] = true, -- Scroll of Risky Recall
	[128353] = true, -- Admiral's Compass
	[128502] = true, -- Hunter's Seeking Crystal
	[128503] = true, -- Master Hunter's Seeking Crystal
	[129276] = true, -- Beginner's Guide to Dimensional Rifting
	[129929] = true, -- Ever-Shifting Mirror
	[132119] = true, -- Orgrimmar Portal Stone
	[132120] = true, -- Stormwind Portal Stone
	[132517] = true, -- Intra-Dalaran Wormhole Generator
	[132523] = true, -- Reaves Battery
	[136849] = true, -- Nature's Beacon (Druid Toy)
	[138448] = true, -- Emblem of Margoss
	[139590] = true, -- Scroll of Teleport: Ravenholdt
	[139599] = true, -- Empowered Ring of the Kirin Tor
	[140324] = true, -- Mobile Telemancy Beacon
	[140493] = true, -- Adept's Guide to Dimensional Rifting
	[141013] = true, -- Scroll of Town Portal: Shala'nir
	[141014] = true, -- Scroll of Town Portal: Sashj'tar
	[141015] = true, -- Scroll of Town Portal: Kal'delar
	[141016] = true, -- Scroll of Town Portal: Faronaar
	[141017] = true, -- Scroll of Town Portal: Lian'tril
	[141324] = true, -- Talisman of the Shal'dorei
	[141605] = true, -- Flight Master's Whistle
	[142298] = true, -- Astonishingly Scarlet Slippers
	[142469] = true, -- Violet Seal of the Grand Magus
	[142543] = true, -- Scroll of Town Portal (Diablo 3 event)
	[144341] = true, -- Rechargeable Reaves Battery
	[144391] = true, -- Pugilist's Powerful Punching Ring (Alliance)
	[144392] = true, -- Pugilist's Powerful Punching Ring (Horde)
	[150733] = true, -- Scroll of Town Portal (Ar'gorok in Arathi)
	[151016] = true, -- Fractured Necrolyte Skull
	[159224] = true, -- Zuldazar Hearthstone
	[160219] = true, -- Scroll of Town Portal (Stromgarde in Arathi)
	[163694] = true, -- Scroll of Luxurious Recall
	[166559] = true, -- Commander's Signet of Battle
	[166560] = true, -- Captain's Signet of Command
	[167075] = true, -- Ultrasafe Transporter: Mechagon
	[168862] = true, -- G.E.A.R. Tracking Beacon
	[169064] = true, -- Montebank's Colorful Cloak
	[169297] = true, -- Stormpike Insignia
	[169298] = true, -- Frostwolf Insignia
	[172203] = true, -- Cracked Hearthstone
	[173373] = true, -- Faol's Hearthstone
	[173430] = true, -- Nexus Teleport Scroll
	[173528] = true, -- Gilded Hearthstone
	[173532] = true, -- Elwynn Forest Scroll
	[173537] = true, -- Glowing Hearthstone
	[173716] = true, -- Mossy Hearthstone
	[180817] = true, -- Cypher of Relocation (Ve'nari's Refuge)
	[181163] = true, -- Scroll of Teleport: Theater of Pain
	[184500] = true, -- Attendant's Pocket Portal: Bastion
	[184501] = true, -- Attendant's Pocket Portal: Revendreth
	[184502] = true, -- Attendant's Pocket Portal: Maldraxxus
	[184503] = true, -- Attendant's Pocket Portal: Ardenweald
	[184504] = true, -- Attendant's Pocket Portal: Oribos
	[189827] = true, -- Cartel Xy's Proof of Initiation
	[191029] = true, -- Lilian's Hearthstone
	[193000] = true, -- Ring-Bound Hourglass
	[200613] = true, -- Aylaag Windstone Fragment
	[201957] = true, -- Thrall's Hearthstone
	[202046] = true, -- Lucky Tortollan Charm
	[204481] = true, -- Morqut Hearth Totem
	[205255] = true, -- Niffen Diggin' Mitts
	[205456] = true, -- Lost Dragonscale (1)
	[205458] = true, -- Lost Dragonscale (2)
	[211788] = true, -- Tess's Peacebloom
	[219222] = true, -- Time-Lost Artifact (bag item)
	[230850] = true, -- Delve-O-Bot 7001
	[234389] = true, -- Gallagio Loyalty Rewards Card: Silver
	[234390] = true, -- Gallagio Loyalty Rewards Card: Gold
	[234391] = true, -- Gallagio Loyalty Rewards Card: Platinum
	[234392] = true, -- Gallagio Loyalty Rewards Card: Black
	[234393] = true, -- Gallagio Loyalty Rewards Card: Diamond
	[234394] = true, -- Gallagio Loyalty Rewards Card: Legendary
	[238727] = true, -- Nostwin's Voucher
	[243056] = true, -- Delver's Mana-Bound Ethergate
	[249699] = true, -- Shadowguard Translocator
	[253629] = true, -- Personal Key to the Arcantina
	[266370] = true, -- Dundun's Abundant Travel Method
	[276371] = true, -- Lightveil Recall Beacon 12.0.7
}

local itemRequirements = {
	[63206] = { faction = "Alliance" }, -- Wrap of Unity: Stormwind
	[63207] = { faction = "Horde" }, -- Wrap of Unity: Orgrimmar
	[63352] = { faction = "Alliance" }, -- Shroud of Cooperation: Stormwind
	[63353] = { faction = "Horde" }, -- Shroud of Cooperation: Orgrimmar
	[65274] = { faction = "Horde" }, -- Cloak of Coordination: Orgrimmar
	[65360] = { faction = "Alliance" }, -- Cloak of Coordination: Stormwind
	[95050] = { faction = "Horde" }, -- The Brassiest Knuckle (Brawl'gar Arena)
	[95051] = { faction = "Alliance" }, -- The Brassiest Knuckle (Bizmo's Brawlpub)
	[95567] = { faction = "Alliance" }, -- Kirin Tor Beacon
	[95568] = { faction = "Horde" }, -- Sunreaver Beacon
	[118907] = { faction = "Alliance" }, -- Pit Fighter's Punching Ring (Bizmo's Brawlpub)
	[118908] = { faction = "Horde" }, -- Pit Fighter's Punching Ring (Brawl'gar Arena)
	[132119] = { faction = "Horde" }, -- Orgrimmar Portal Stone
	[132120] = { faction = "Alliance" }, -- Stormwind Portal Stone
	[136849] = { class = "DRUID" }, -- Nature's Beacon (Druid Toy)
	[144391] = { faction = "Alliance" }, -- Pugilist's Powerful Punching Ring (Alliance)
	[144392] = { faction = "Horde" }, -- Pugilist's Powerful Punching Ring (Horde)
	[169297] = { faction = "Alliance" }, -- Stormpike Insignia
	[169298] = { faction = "Horde" }, -- Frostwolf Insignia
	[211788] = { race = "Worgen" }, -- Tess's Peacebloom
}

function tpm:CanUseItemTeleport(id)
	return tpm:MeetsRequirement(itemRequirements[id])
end

-- Whether the player has the given { faction?, class?, race? }
function tpm:MeetsRequirement(requirement)
	if not requirement then
		return true
	end
	if requirement.faction and UnitFactionGroup("player") ~= requirement.faction then
		return false
	end
	if requirement.class and select(2, UnitClass("player")) ~= requirement.class then
		return false
	end
	if requirement.race and select(2, UnitRace("player")) ~= requirement.race then
		return false
	end
	return true
end

local cachedToys = {}
function tpm:IsToyTeleport(id)
	return cachedToys[id] or false
end

-- An item teleport is owned when it's in the bags or learned as a toy
function tpm:IsItemTeleportOwned(id)
	return (C_Item.GetItemCount(id) or 0) > 0 or PlayerHasToy(id)
end

function tpm:UpdateAvailableItemTeleports()
	local AvailableItemTeleports = {}

	for id, _ in pairs(tpm.ItemTeleports) do
		local enabled = tpm:GetOptions()[id] == true
		if enabled and tpm:IsItemTeleportOwned(id) and tpm:CanUseItemTeleport(id) then
			cachedToys[id] = select(1, C_ToyBox.GetToyInfo(id)) ~= nil
			table.insert(AvailableItemTeleports, id)
		end
	end

	tpm.AvailableItemTeleports = AvailableItemTeleports
end
