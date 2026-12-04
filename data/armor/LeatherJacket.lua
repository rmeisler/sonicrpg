local ItemType = require "util/ItemType"

return {
	name = "Leather Jacket",
	desc = "A mondo cool leather jacket.",
	type = ItemType.Armor,
	color = {0,0,0,255},
	usableBy = {"sonic", "sonic_handicapped", "tails"},
	stats = {
		defense = 2
	}
}
