local WeaponType = require "util/WeaponType"
local ItemType = require "util/ItemType"

return {
	name = "Swatbot Gauntlet",
	desc = "Metal gauntlet worn by a Swatbot.",
	type = ItemType.Weapon,
	subtype = WeaponType.Sword,
	sprite = "sword",
	usableBy = {"antoine", "sonic_handicapped", "sally", "sally_tired", "sonic", "rotor", "bunny", "logan"},
	stats = {
		attack = 2,
		speed = -1
	},

	onEquip = function(member, player)
	    local ItemType = require "util/ItemType"
		if  GameState:isEquipped(member, ItemType.Accessory, "Swatbot Helmet") and
			GameState:isEquipped(member, ItemType.Armor, "Swatbot Armor") and
			GameState:isEquipped(member, ItemType.Weapon, "Swatbot Gauntlet") and
			GameState:isEquipped(member, ItemType.Legs, "Swatbot Boots")
		then
			player.isSwatbot[member] = true
			player:updateSpriteForMember(member, "swatbot")
			player:updateSprite()
		end
	end,
	onUnequip = function(member, player)
		player.isSwatbot[member] = nil
		player:updateSpriteForMember(member, member)
		player:updateSprite()
	end
}
