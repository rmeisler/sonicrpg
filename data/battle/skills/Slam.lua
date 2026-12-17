local TargetType = require "util/TargetType"

return {
	name = "Slam",
	target = TargetType.Opponent,
	unusable = function(target, self)
		return self.id == "sonic_handicapped" or target.side == TargetType.Party or target.aerial or target.boss or target.bossPart
	end,
	cost = 5,
	desc = "Knock opponents into one another",
	action = require "data/battle/skills/actions/Slam"
}