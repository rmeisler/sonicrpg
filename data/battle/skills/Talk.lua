local TargetType = require "util/TargetType"

return {
	name = "Talk",
	target = TargetType.Opponent,
	unusable = function(target)
		return target.side == TargetType.Party or target.state == target.STATE_DEAD or target.bossPart
	end,
	cost = 0,
	desc = "Try to convince bot not to fight.",
	action = require "data/battle/skills/actions/Talk"
}