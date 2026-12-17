local TargetType = require "util/TargetType"

return {
	name = "Tease",
	target = TargetType.Opponent,
	unusable = function(target, self)
		return self.id == "sonic_handicapped" or target.side == TargetType.Party
	end,
	cost = 1,
	desc = "Draw aggro from one bot for 3 turns.",
	action = require "data/battle/skills/actions/Tease"
}