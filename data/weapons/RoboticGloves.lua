local WeaponType = require "util/WeaponType"
local ItemType = require "util/ItemType"
local EventType = require "util/EventType"

return {
	name = "Robotic Gloves",
	desc = "Gloves built from bot parts.",
	type = ItemType.Weapon,
	subtype = WeaponType.Sword,
	usableBy = {"sonic", "sonic_handicapped", "sally", "sally_tired", "antoine", "rotor", "logan"},
	sprite = "sword",
	color = {200,200,0,255},
	stats = {
		attack = 5,
		speed = -1
	}
}
