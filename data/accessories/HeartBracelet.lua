local ItemType = require "util/ItemType"

return {
	name = "Heart Bracelet",
	desc = "Negates speed debuff from tiredness.",
	type = ItemType.Accessory,
	color = {50,50,50,255},
	usableBy = {"sally_tired"},
	stats = {
		speed = 60
	}
}
