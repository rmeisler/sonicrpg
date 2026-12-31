local ItemType = require "util/ItemType"

return {
	name = "Tuning Fork",
	desc = "Bots can never catch you by surprise.",
	type = ItemType.Accessory,
	usableBy = {"sonic", "sonic_handicapped", "sally", "sally_tired", "bunny", "antoine", "rotor", "logan"},
	stats = {}
}
