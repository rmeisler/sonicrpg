local Action = require "actions/Action"
local MessageBox = require "actions/MessageBox"
local Serial = require "actions/Serial"
local Wait = require "actions/Wait"
local While = require "actions/While"
local Animate = require "actions/Animate"
local Serial = require "actions/Serial"
local Parallel = require "actions/Parallel"
local Ease = require "actions/Ease"
local PlayAudio = require "actions/PlayAudio"
local Do = require "actions/Do"
local Executor = require "actions/Executor"
local YieldUntil = require "actions/YieldUntil"
local IfElse = require "actions/IfElse"

local SpriteNode = require "object/SpriteNode"

local Transform = require "util/Transform"

local Telegraph = require "data/monsters/actions/Telegraph"


local KeyTrigger = function(self, key)
	if key == self.sequence[1] then
		table.remove(self.sequence, 1)
		local sprite = table.remove(self.spriteNodes, 1)
		local sfx = "lockon"
		if next(self.sequence) == nil then
			self.earlyExitTalk = true
			self.keycodeSuccess = true
			sfx = "levelup"
		end

		self.scene.audio:stopSfx()
		Executor(self.scene):act(Serial {
			PlayAudio("sfx", sfx, 1.0, true),
			Parallel {
				Ease(sprite.transform, "sx", 3, 5),
				Ease(sprite.transform, "sy", 3, 5),
				Ease(sprite.color, 4, 0, 5)
			},
			Do(function()
				sprite:remove()
			end)
		})
	else
		self.scene.audio:playSfx("error", nil, true)
		self.earlyExitTalk = true
	end
end

return function(self, target)
	self.earlyExitTalk = false
	
	local keys = {"up", "down", "left", "right", "x", "z", "c"}
	local fadeIn = {}
	
	self.keycodeSuccess = false
	self.sequence = {}
	self.spriteNodes = {}
	for i=1,5 do
		local key = keys[math.random(1, #keys)]
		table.insert(self.sequence, key)
		
		local sprite = SpriteNode(
			self.scene,
			Transform.fromoffset(self.sprite.transform, Transform(-64 + (i-1)*32, -self.sprite.h)),
			{255,255,255,0},
			"press"..key,
			nil,
			nil,
			"ui"
		)
		sprite:setAnimation("idle")
		table.insert(self.spriteNodes, sprite)
		table.insert(fadeIn, Ease(sprite.color, 4, 255, 1))
	end

	return Serial {
		Animate(self.sprite, "smileleft"),
		Ease(self.sprite.transform, "y", self.sprite.transform.y - 50, 8, "linear"),
		Ease(self.sprite.transform, "y", self.sprite.transform.y, 8, "linear"),

		Telegraph(self, "Sonic: Hey bot-o, there's no need for us to fight...", {255,255,255,50}, 1.5),
		MessageBox {
			message="Sonic: ...you're free from Robotnik's control now.",
			rect=MessageBox.HEADLINER_RECT,
			closeAction=Wait(1.5)
		},

		-- Throw up button sprites, all at once, all transparent
		Parallel(fadeIn),
		
		Do(function()
			self.scene:addHandler("keytriggered", KeyTrigger, self)
			self.scene:focus("keytriggered", self) -- HACK, focus past skills + battle menu
			self.scene:focus("keytriggered", self)
			self.scene:focus("keytriggered", self)
		end),
		
		While(
			function() return not self.earlyExitTalk end,
			Wait(1.8),
			Action()
		),
		
		-- Remove temporary keytriggered event
		Do(function()
			self.scene:removeHandler("keytriggered", KeyTrigger, self)
			self.scene:unfocus("keytriggered")
			self.scene:unfocus("keytriggered")
			self.scene:unfocus("keytriggered")
			for _,s in pairs(self.spriteNodes) do
				s:remove()
			end
		end),
		
		IfElse(
			function() return self.keycodeSuccess end,
			target.onTalk and target:onTalk(self) or Serial {
				Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
				Wait(1),
				Telegraph(target, target.name..": I am...{p80} free to choose...", {255,255,255,50}, 1),
				Ease(target.sprite.transform, "x", function() return target.sprite.transform.x - 500 end, 1),
				Telegraph(target, target.name.." disengaged.", {255,255,255,50}, 1),
				Do(function()
					target.hp = 0
					target.state = target.STATE_DEAD
					target:invoke("dead")
				end)
			},
			Serial {
				Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
				Wait(1),
				Parallel {
					Telegraph(target, target.name..": Hedgehog. {p80}Priority One.", {500,255,255,50}, 1),
					Serial {
						Animate(self.sprite, "shock"),
						Ease(self.sprite.transform, "y", self.sprite.transform.y - 50, 8, "linear"),
						Ease(self.sprite.transform, "y", self.sprite.transform.y, 8, "linear")
					}
				},
				Animate(self.sprite, "idle"),
			}
		)
	}
end