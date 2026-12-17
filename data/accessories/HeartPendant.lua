local ItemType = require "util/ItemType"

return {
	name = "Heart Pendant",
	desc = "Negates defense debuff from disability.",
	type = ItemType.Accessory,
	color = {50,50,50,255},
	usableBy = {"sonic_handicapped"},
	stats = {
		defense = 100
	}
}
