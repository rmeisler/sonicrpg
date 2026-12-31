local ItemType = require "util/ItemType"

return {
	name = "Opal Pendant",
	desc = "Revive to 1 hp if KO'd after battle.",
	type = ItemType.Accessory,
	usableBy = {"sonic", "sonic_handicapped", "sally", "sally_tired", "bunny", "antoine", "rotor", "logan", "tails", "b", "babyt", "fleet", "ivan", "robotnik"},
	stats = {}
}
