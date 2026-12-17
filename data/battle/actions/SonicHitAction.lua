local Serial = require "actions/Serial"
local Parallel = require "actions/Parallel"
local Wait = require "actions/Wait"
local Ease = require "actions/Ease"
local Animate = require "actions/Animate"
local PlayAudio = require "actions/PlayAudio"
local WaitForFrame = require "actions/WaitForFrame"
local Do = require "actions/Do"
local MessageBox = require "actions/MessageBox"
local Action = require "actions/Action"

local PressX = require "data/battle/actions/PressX"
local OnHitEvent = require "data/battle/actions/OnHitEvent"

local BattleActor = require "object/BattleActor"
local SpriteNode = require "object/SpriteNode"
local Transform = require "util/Transform"

local Disabled = function(self, target)
	return Serial {
		-- Bounce off target
		Parallel {
			Ease(self.sprite.transform, "y", target.sprite.transform.y - self.sprite.h*2.5 + 32, 4, "linear"),
			Ease(self.sprite.transform, "x", target.sprite.transform.x + self.sprite.w*2, 4, "linear"),
		},
		Do(function()
			self.sprite.sortOrderY = self.sprite.transform.y + self.sprite.h
		end),
		Parallel {
			Ease(self.sprite.transform, "y", target.sprite.transform.y + target.sprite.h - self.sprite.h, 4, "linear"),
			Ease(self.sprite.transform, "x", target.sprite.transform.x + self.sprite.w*3, 4, "linear")
		},
		
		PlayAudio("sfx", "bang", 1, true),
		Animate(self.sprite, "legpain1"),
		Wait(1),
		Animate(self.sprite, "legpain2"),
		Wait(1),
		Do(function()
			self.state = BattleActor.STATE_IMMOBILIZED
			self.turnsImmobilized = 2
		end),
		MessageBox {message=self.name.." is immobilized!", rect=MessageBox.HEADLINER_RECT, closeAction=Wait(1)},
		Parallel {
			Ease(self.sprite.transform, "x", self.sprite.transform.x, 3),
			Ease(self.sprite.transform, "y", self.sprite.transform.y, 3)
		}
	}
end

local LeapBackward = function(self, target)
	return Serial {
		-- Bounce off target
		Parallel {
			Ease(self.sprite.transform, "y", target.sprite.transform.y - self.sprite.h*2.5 + 32, 4, "linear"),
			Ease(self.sprite.transform, "x", target.sprite.transform.x + self.sprite.w*2, 4, "linear"),
		},
		Do(function()
			self.sprite.sortOrderY = self.sprite.transform.y + self.sprite.h
		end),
		Parallel {
			Ease(self.sprite.transform, "y", target.sprite.transform.y + target.sprite.h - self.sprite.h, 4, "linear"),
			Ease(self.sprite.transform, "x", target.sprite.transform.x + self.sprite.w*3, 4, "linear")
		},
		
		-- Land on ground
		Animate(self.sprite, "crouch"),
		Wait(0.1),
		Animate(self.sprite, "idle"),
		Wait(0.15),

		-- Leap backward
		Animate(self.sprite, "crouch"),
		Wait(0.1),
		Animate(self.sprite, "leap"),
		Parallel {
			Ease(self.sprite.transform, "x", self.sprite.transform.x, 3),
			Serial {
				Ease(self.sprite.transform, "y", self.sprite.transform.y - math.abs(target.sprite.transform.y - self.sprite.transform.y) - self.sprite.h, 4),
				Ease(self.sprite.transform, "y", self.sprite.transform.y, 6)
			}
		},
		
		Animate(self.sprite, "crouch"),
		Wait(0.1),
		Animate(self.sprite, "idle"),
	}
end

return function(self, target)
	return Serial {
		-- Leap forward while attacking
		Animate(self.sprite, "crouch"),
		Wait(0.1),

		Animate(self.sprite, "leap", true),
		Parallel {
			Ease(self.sprite.transform, "x", target.sprite.transform.x + math.abs(target.sprite.transform.x - self.sprite.transform.x)/2, 4, "linear"),
			Ease(self.sprite.transform, "y", self.sprite.transform.y - self.sprite.h*3, 6, "linear"),
		},
		
		Do(function()
			self.sprite.sortOrderY = target.sprite.transform.y + target.sprite.h/2
		end),

		Parallel {
			Ease(self.sprite.transform, "x", target.sprite.transform.x + target.sprite.w, 4, "linear"),
			Serial {
				Wait(0.09),
				Animate(self.sprite, "spin", true),
				Ease(self.sprite.transform, "y", target.sprite.transform.y - self.sprite.h, 6, "linear"),
			},
		},
		
		Parallel {
			Animate(function()
				local xform = Transform(
					target.sprite.transform.x,
					target.sprite.transform.y,
					3,
					3
				)
				return SpriteNode(target.scene, xform, nil, "smack", nil, nil, "ui"), true
			end, "idle"),
			
			-- Smack and bounce off
			OnHitEvent(
				self,
				target,
				self.id == "sonic_handicapped" and Disabled(self, target) or LeapBackward(self, target)
			)
		}
	}
end