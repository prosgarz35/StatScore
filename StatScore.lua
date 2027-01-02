local _, class = UnitClass("player")
if class ~= "PRIEST" then return end

-- Balanced WotLK 3.3.5a Holy Priest weights with full Holy talents (SP > Spirit > Int > Crit > Haste >> MP5)
-- Unused stats (Hit, Expertise, Str, Agi, etc.) weight 0 automatically (already penalized via item budget)
-- Sockets priced by WotLK epic gems: Red/Prismatic +23 SP, Blue +12 SP/+10 Spi, Yellow +12 SP/+10 Int, Meta IED/ESD
local WEIGHTS = {
	ITEM_MOD_SPELL_POWER_SHORT  = 1.00,
	ITEM_MOD_SPIRIT_SHORT       = 0.90,
	ITEM_MOD_INTELLECT_SHORT    = 0.75,
	ITEM_MOD_CRIT_RATING_SHORT  = 0.70,
	ITEM_MOD_HASTE_RATING_SHORT = 0.60,
	ITEM_MOD_POWER_REGEN0_SHORT = 0.15,
	EMPTY_SOCKET_RED            = 23.0,
	EMPTY_SOCKET_BLUE           = 21.0,
	EMPTY_SOCKET_YELLOW         = 19.5,
	EMPTY_SOCKET_NO_COLOR       = 23.0,
	EMPTY_SOCKET_META           = 40.0,
}
WEIGHTS.ITEM_MOD_SPELL_HEALING_DONE_SHORT = WEIGHTS.ITEM_MOD_SPELL_POWER_SHORT
WEIGHTS.ITEM_MOD_CRIT_SPELL_RATING_SHORT  = WEIGHTS.ITEM_MOD_CRIT_RATING_SHORT
WEIGHTS.ITEM_MOD_HASTE_SPELL_RATING_SHORT = WEIGHTS.ITEM_MOD_HASTE_RATING_SHORT
WEIGHTS.ITEM_MOD_MANA_REGENERATION_SHORT  = WEIGHTS.ITEM_MOD_POWER_REGEN0_SHORT

local SLOT_MAP = {
	INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 },
	INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
	INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
	INVTYPE_HAND = { 10 }, INVTYPE_CLOAK = { 15 },
	INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
	INVTYPE_WEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
	INVTYPE_HOLDABLE = { 17 }, INVTYPE_2HWEAPON = { 16, 17, sum = true },
	INVTYPE_RANGEDRIGHT = { 18 },
}

local stats = {}

local function ScoreItem(link)
	if not link then return 0 end
	wipe(stats)
	if not GetItemStats(link, stats) then return 0 end
	local total = 0
	for k, v in pairs(stats) do
		local w = WEIGHTS[k]
		if w then total = total + v * w end
	end
	return total
end

local function FormatDiff(score, eqScore)
	local diff = score - eqScore
	if diff <= 0.05 and diff >= -0.05 then return " |cFFAAAAAA(=)|r" end
	local color = diff > 0 and "00FF00" or "FF3333"
	return string.format(" |cFF%s(%+.1f)|r", color, diff)
end

local function OnTooltipSetItem(tooltip, link)
	if tooltip.statScoreDone then return end
	if not link then _, link = tooltip:GetItem() end
	if not link then return end
	local _, _, _, _, _, _, _, _, equipLoc = GetItemInfo(link)
	local slots = equipLoc and SLOT_MAP[equipLoc]
	if not slots then return end

	local score = ScoreItem(link)
	if score <= 0 then return end

	-- If hovering an off-hand while a 2H staff is equipped, compare against the staff instead of empty slot 17
	if equipLoc == "INVTYPE_HOLDABLE" then
		local mh = GetInventoryItemLink("player", 16)
		if mh and select(9, GetItemInfo(mh)) == "INVTYPE_2HWEAPON" then slots = SLOT_MAP.INVTYPE_WEAPON end
	end

	-- Compare against equipped slot(s): sum MH+OH for 2H staff, both slots for rings/trinkets
	local eqScore, isEquipped, diffs
	for i = 1, #slots do
		local eqLink = GetInventoryItemLink("player", slots[i])
		if eqLink == link then isEquipped = true; break end
		local s = ScoreItem(eqLink)
		if slots.sum then
			eqScore = (eqScore or 0) + s
		elseif #slots > 1 then
			diffs = diffs and (diffs .. " /" .. FormatDiff(score, s)) or FormatDiff(score, s)
		else
			eqScore = s
		end
	end

	local line = string.format("|cFFFFD100StatScore (Holy):|r %.1f", score)
	if not isEquipped then
		if diffs then line = line .. diffs elseif eqScore then line = line .. FormatDiff(score, eqScore) end
	end
	tooltip.statScoreDone = true
	tooltip:AddLine(line)
	tooltip:Show()
end

local function OnTooltipCleared(tooltip)
	tooltip.statScoreDone = nil
end

for _, tt in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
	tt:HookScript("OnTooltipSetItem", OnTooltipSetItem)
	tt:HookScript("OnTooltipCleared", OnTooltipCleared)
end
-- SetAuctionItem in 3.3.5a may skip OnTooltipSetItem or return nil from GetItem()
hooksecurefunc(GameTooltip, "SetAuctionItem", function(tt, ahType, index)
	OnTooltipSetItem(tt, GetAuctionItemLink(ahType, index))
end)
