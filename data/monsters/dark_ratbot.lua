local Serial = require "actions/Serial"
local Parallel = require "actions/Parallel"
local Do = require "actions/Do"
local MessageBox = require "actions/MessageBox"
local Wait = require "actions/Wait"
local Action = require "actions/Action"
local YieldUntil = require "actions/YieldUntil"
local Try = require "actions/Try"
local Action = require "actions/Action"
local Ease = require "actions/Ease"
local Animate = require "actions/Animate"
local PlayAudio = require "actions/PlayAudio"
local BouncyText = require "actions/BouncyText"
local IfElse = require "actions/IfElse"

local PressX = require "data/battle/actions/PressX"
local PressZ = require "data/battle/actions/PressZ"
local Heal = require "data/items/actions/Heal"
local Telegraph = require "data/monsters/actions/Telegraph"
local Smack = require "data/monsters/actions/Smack"

local Transform = require "util/Transform"
local ItemType = require "util/ItemType"

local BattleActor = require "object/BattleActor"

return {
	name = "Ratbot",
	altName = "Ratbot",
	sprite = "sprites/ratbot",

	stats = {
		xp    = 10,
		maxhp = 500,
		attack = 14,
		defense = 15,
		speed = 2,
		focus = 1,
		luck = 1,
	},

	run_chance = 0.7,

	coin = 0,

	drops = {
		{item = require "data/items/GreenLeaf", count = 1, chance = 0.2},
	},
	
	onInit = function(self)
		self.scene.bgImgColor = {170,170,170,255}
		self.scene.partyByName[GameState.leader].sprite.color = {170,170,170,255}
	end,

	behavior = function (self, target)
		if not self.turnCounter then
			self.turnCounter = 1
		end

		local telegraphAction = Action()
		local soundAction = Action()
		local prefix = ""
		local stats = table.clone(self.stats)
		if self.turnCounter % 3 == 0 and not self.noPower then
			self.electricTail = true
			prefix = "electric"
			telegraphAction = Telegraph(self, "Electric Whip", {255,255,255,50})
			stats.attack = self.stats.attack * 2
			soundAction = PlayAudio("sfx", "smack2", 1.0, true)
		else
			self.electricTail = false
			telegraphAction = Telegraph(self, "Whip", {255,255,255,50})
		end
		
		self.turnCounter = self.turnCounter + 1
		
		local leap = function()
			if self == target then
				return Action()
			else
				return Serial {
					Animate(self.sprite, "crouch"),
					Wait(0.2),
					Animate(self.sprite, "leap", true),
					Parallel {
						Serial {
							Ease(self.sprite.transform, "y", target.sprite.transform.y - 100, 5, "quad"),
							Animate(self.sprite, "lunge"),
							Ease(self.sprite.transform, "y", target.sprite.transform.y + target.sprite.h - self.sprite.h, 6, "quad")
						},
						Ease(self.sprite.transform, "x", target.sprite.transform.x - 150, 3, "linear")
					}
				}
			end
		end
		
		local leapBack = function()
			if self == target then
				return Action()
			else
				return Serial {
					Animate(self.sprite, "pose"),
					Animate(self.sprite, "crouch"),
					Wait(0.2),
					Animate(self.sprite, "leap", true),
					Parallel {
						Serial {
							Ease(self.sprite.transform, "y", target.sprite.transform.y + target.sprite.h - self.sprite.h - 100, 5, "quad"),
							Ease(self.sprite.transform, "y", self.sprite.transform.y, 6, "quad")
						},
						Ease(self.sprite.transform, "x", self.sprite.transform.x, 3, "linear")
					}
				}
			end
		end

		local sallyCounterAction = Action()
		local sallyCounter = false
		if target.id == "sally" and GameState:isEquipped(target.id, ItemType.Legs, "Adventurer Boots") then
			sallyCounter = true
			sallyCounterAction = PressX(
				self,
				target,
				Serial {
					PlayAudio("sfx", "pressx", 1.0, true),
					Parallel {
						Serial {
							Animate(target.sprite, "leap_dodge"),
							Ease(target.sprite.transform, "y", target.sprite.transform.y - 100, 5, "linear"),
							PressZ(
								self,
								target,
								Serial {
									PlayAudio("sfx", "pressx", 1.0, true, false, true),
									Animate(target.sprite, "counter_flip"),
									Ease(target.sprite.transform, "y", target.sprite.transform.y - target.sprite.h, 8, "quad"),
									Parallel {
										Animate(target.sprite, "counter_land"),
										Ease(target.sprite.transform, "y", target.sprite.transform.y, 12, "quad")
									},
									self:takeDamage(target.stats),
									Animate(target.sprite, "idle")
								},
								Parallel {
									BouncyText(
										Transform(
											target.sprite.transform.x + 10 + (target.textOffset.x),
											target.sprite.transform.y + (target.textOffset.y)),
										{255,255,255,255},
										FontCache.ConsolasLarge,
										"miss",
										6,
										false,
										true -- outline
									),
									Serial {
										Ease(target.sprite.transform, "y", target.sprite.transform.y, 6, "quad"),
										Animate(target.sprite, "crouch"),
										Wait(0.1),
										Animate(target.sprite, "victory"),
										Wait(0.8),
										Animate(target.sprite, "idle"),
									}
								}
							)
						}
					}
				},
				Serial {
					soundAction,
					target:takeDamage(stats, true, self.electricTail and BattleActor.shockKnockback or nil)
				}
			)
		end
		
		local dodgeAction = Action()
		if target.state ~= BattleActor.STATE_IMMOBILIZED  then
			if sallyCounter then
				dodgeAction = sallyCounterAction
			elseif target.id ~= "sonic_handicapped" then
				dodgeAction = PressX(
					self,
					target,
					Serial {
						PlayAudio("sfx", "pressx", 1.0, true),
						Parallel {
							Serial {
								Animate(target.sprite, "leap_dodge"),
								Ease(target.sprite.transform, "y", target.sprite.transform.y - target.sprite.h*2, 8, "linear"),
								Ease(target.sprite.transform, "y", target.sprite.transform.y, 6, "quad"),
								Animate(target.sprite, "crouch"),
								Wait(0.1),
								Animate(target.sprite, "victory"),
								Wait(0.8),
								Animate(target.sprite, "idle"),
							},
							BouncyText(
								Transform(
									target.sprite.transform.x + 10 + (target.textOffset.x),
									target.sprite.transform.y + (target.textOffset.y)),
								{255,255,255,255},
								FontCache.ConsolasLarge,
								"miss",
								6,
								false,
								true -- outline
							),
						}
					},
					Serial {
						soundAction,
						target:takeDamage(stats, true, self.electricTail and BattleActor.shockKnockback or nil)
					}
				)
			else
				dodgeAction = PressX(
					self,
					target,
					Serial {
						PlayAudio("sfx", "pressx", 1.0, true),
						Parallel {
							Serial {
								Animate(target.sprite, "leap_dodge"),
								Ease(target.sprite.transform, "y", target.sprite.transform.y - target.sprite.h*2, 8, "linear"),
								Ease(target.sprite.transform, "y", target.sprite.transform.y, 6, "quad"),
								PlayAudio("sfx", "bang", 1, true),
								Animate(target.sprite, "legpain1"),
								Wait(1),
								Animate(target.sprite, "legpain2"),
								Wait(1),
								Do(function()
									target.state = BattleActor.STATE_IMMOBILIZED
									target.turnsImmobilized = 2
								end)
							},
							BouncyText(
								Transform(
									target.sprite.transform.x + 10 + (target.textOffset.x),
									target.sprite.transform.y + (target.textOffset.y)),
								{255,255,255,255},
								FontCache.ConsolasLarge,
								"miss",
								6,
								false,
								true -- outline
							),
						}
					},
					Serial {
						soundAction,
						target:takeDamage(stats, true, self.electricTail and BattleActor.shockKnockback or nil)
					}
				)
			end
		else
			dodgeAction = Serial {
				Wait(0.3),
				soundAction,
				target:takeDamage(stats, true, self.electricTail and BattleActor.shockKnockback or nil)
			}
		end
		
		return Serial {
			telegraphAction,
			leap(),
			Animate(self.sprite, prefix.."pose"),
			Parallel {
				Serial {
					PlayAudio("sfx", "swing", 1.0, true),
					Wait(0.2),
					Animate(self.sprite, prefix.."tail"),
					Animate(self.sprite, "pose")
				},
				dodgeAction
			},
			leapBack(),
			Animate(self.sprite, "idle"),
		}
	end,
	
	scan = "You can avoid Ratbot's attacks, if you're nimble."
}