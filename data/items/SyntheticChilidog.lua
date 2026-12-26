local TargetType = require "util/TargetType"

return {
	name = "Synthetic Chilidog",
	desc = "Looks like a Chilidog... Only for Sonic.",
	target = TargetType.Party,
	usableFromMenu = true,
	unusable = function(target)
		return not (target.id == "sonic" or target.id == "sonic_handicapped")
	end,
	icon = "icon_item",
	battleAction = function()
		local Heal = require "data/items/actions/Heal"
		return Heal("hp", 1)
	end,
	menuAction = function()
		local HealText = require "data/items/actions/HealText"
		return HealText("hp", 1, {0, 255, 0, 255})
	end
}
