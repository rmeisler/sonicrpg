local ItemType = require "util/ItemType"

return {
	name = "Dog Tag",
	desc = "+500 max hp",
	type = ItemType.Accessory,
	usableBy = {"sonic", "sonic_handicapped", "sally", "sally_tired", "bunny", "antoine", "rotor", "logan"},
	stats = {},
	onEquip = function(member, player)
	    GameState.party[member].stats.maxhp = GameState.party[member].stats.maxhp + 500
	end,
	onUnequip = function(member, player)
		GameState.party[member].stats.maxhp = GameState.party[member].stats.maxhp - 500
	end
}
