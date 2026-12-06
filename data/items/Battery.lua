local TargetType = require "util/TargetType"

return {
	name = "Battery",
	desc = "What should I do with this?...",
	target = TargetType.Party,
	icon = "icon_charge",
	usableFromMenu = false,
	usableFromBattle = false,
}
