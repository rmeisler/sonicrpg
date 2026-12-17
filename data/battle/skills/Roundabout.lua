local TargetType = require "util/TargetType"

return {
	name = "Roundabout",
	target = TargetType.Opponent,
	unusable = function(target, self)
		return self.id == "sonic_handicapped" or target.side == TargetType.Party or target.name == "Mecha Arm" or target.aerial
	end,
	cost = 6,
	desc = "Confuses enemy.",
	action = require "data/battle/skills/actions/Roundabout"
}