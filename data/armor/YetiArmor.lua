local ItemType = require "util/ItemType"

return {
	name = "Yeti Armor",
	desc = "Very strong armor, protects against freeze.",
	type = ItemType.Armor,
	color = {0,0,0,255},
	usableBy = {"sonic", "sonic_handicapped", "sally", "sally_tired", "antoine", "bunnie", "rotor", "logan", "tails", "b", "babyt"},
	stats = {
		defense = 10
	}
}
