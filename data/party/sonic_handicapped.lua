local Fun = require "util/EasingFunctions"

return {
	id = "sonic_handicapped",
	name = "Sonic",
	altName = "Sonic",

	avatar = "avatar/sonicavatar",
	sprite = "sprites/sonic_handicapped",
	battlesprite = "sprites/sonic_handicapped",

	startingstats = {
		startxp = 0,
		maxhp   = 450,
		maxsp   = 0,
		attack  = 8,
		defense = -100,
		speed   = 10,
		focus   = 5,
		luck    = 4,
	},

	maxstats = {
		startxp = 95000,
		maxhp   = 10000,
		maxsp   = 0,
		attack  = 80,
		defense = -100,
		speed   = 100,
		focus   = 80,
		luck    = 40,
	},

	growth = {
		-- Note: t = normalized level (level/MAX_LEVEL_CAP)
		-- Formula = startingstat + fn(t) * (maxstat - startingstat)
		startxp = Fun.quad,
		maxhp   = Fun.linear,
		maxsp   = Fun.linear,
		attack  = Fun.linear,
		defense = Fun.linear,
		speed   = Fun.linear,
		focus   = Fun.linear,
		luck    = Fun.linear
	},

	equip = {
	},

	items = {
	},
	
	levelup = {
		[1] = {
			messages = {},
			skills = {
				require "data/battle/skills/Talk",
				require "data/battle/skills/Spindash",
			}
		},
		[2] = {
			messages = {"Sonic learned \"Roundabout\"!"},
			skills = {
				require "data/battle/skills/Talk",
				require "data/battle/skills/Spindash",
				require "data/battle/skills/Roundabout",
			}
		},
		[4] = {
			messages = {"Sonic learned \"Tease\"!"},
			skills = {
				require "data/battle/skills/Talk",
				require "data/battle/skills/Spindash",
				require "data/battle/skills/Roundabout",
				require "data/battle/skills/Tease"
			}
		},
		[6] = {
			messages = {"Sonic learned \"Slam\"!"},
			skills = {
				require "data/battle/skills/Talk",
				require "data/battle/skills/Spindash",
				require "data/battle/skills/Roundabout",
				require "data/battle/skills/Tease",
				require "data/battle/skills/Slam"
			}
		},
		[8] = {
			messages = {"Sonic learned \"Pummel\"!"},
			skills = {
				require "data/battle/skills/Talk",
				require "data/battle/skills/Spindash",
				require "data/battle/skills/Roundabout",
				require "data/battle/skills/Tease",
				require "data/battle/skills/Slam",
				require "data/battle/skills/Pummel"
			}
		},
	},
	
	specialmove = require "data/specialmoves/disabled",

	battle = {
		require "data/battle/SonicHit",
		require "data/battle/Skills",
		require "data/battle/Items",
	}
}