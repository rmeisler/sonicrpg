local TargetType = require "util/TargetType"

return {
	name = "Light Bulb",
	desc = "What should I do with this?...",
	target = TargetType.Party,
	icon = "icon_mushroom",
	usableFromMenu = false,
	usableFromBattle = false,
}
