local TargetType = require "util/TargetType"

return {
	name = "Attack",
	target = TargetType.Opponent,
	unusable = function(target, self)
		local ItemType = require "util/ItemType"
		local sallyId = GameState.party.sally or GameState.party.sally_tired
		return target.side == TargetType.Party or (target.aerial and not GameState:isEquipped(sallyId, ItemType.Legs, "Adventurer Boots"))
	end,
	action = require "data/battle/actions/Kick"
}