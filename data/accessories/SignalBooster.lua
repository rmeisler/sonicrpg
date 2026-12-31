local ItemType = require "util/ItemType"

return {
	name = "Signal Booster",
	desc = "Reduces cost of Computer-based skills by 25%.",
	type = ItemType.Accessory,
	usableBy = {"sally", "sally_tired", "logan"},
	stats = {}
}
