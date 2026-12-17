local TargetType = require "util/TargetType"

return {
	name = "Power Ring",
	target = TargetType.AllOpponents,
	unusable = function(target, self)
		return target.side == TargetType.Party or target.boss or target.bossPart
	end,
	cost = 0,
	desc = "Allows Sonic to dispatch all non-boss bots.",
	action = require "data/battle/skills/actions/PowerRing"
}