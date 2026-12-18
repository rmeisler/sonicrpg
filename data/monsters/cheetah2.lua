local Serial = require "actions/Serial"
local Parallel = require "actions/Parallel"
local Do = require "actions/Do"
local Repeat = require "actions/Repeat"
local Animate = require "actions/Animate"
local Wait = require "actions/Wait"
local Ease = require "actions/Ease"
local Action = require "actions/Action"
local PlayAudio = require "actions/PlayAudio"
local AudioFade = require "actions/AudioFade"
local YieldUntil = require "actions/YieldUntil"
local Try = require "actions/Try"
local IfElse = require "actions/IfElse"
local BouncyText = require "actions/BouncyText"
local Executor = require "actions/Executor"
local Spawn = require "actions/Spawn"
local MessageBox = require "actions/MessageBox"
local TypeText = require "actions/TypeText"
local While = require "actions/While"

local SpriteNode = require "object/SpriteNode"
local BattleActor = require "object/BattleActor"
local Parallax = require "object/Parallax"
local BasicNPC = require "object/BasicNPC"

local Transform = require "util/Transform"
local ItemType = require "util/ItemType"

local PressX = require "data/battle/actions/PressX"
local PressZ = require "data/battle/actions/PressZ"
local OnHitEvent = require "data/battle/actions/OnHitEvent"
local Heal = require "data/items/actions/Heal"
local Telegraph = require "data/monsters/actions/Telegraph"
local Smack = require "data/monsters/actions/Smack"

return {
	name = "Cheetah",
	altName = "Cheetah",
	sprite = "sprites/cheeta",

	stats = {
		xp = 200,
		maxhp = 10000,
		attack = 40,
		defense = 40,
		speed = 50,
		focus = 10,
		luck = 5,
	},

	boss = true,
	is_bot = true,

	run_chance = 0.2,

	coin = 0,

	drops = {},

	scan = "Cheetah is emitting an unusual aura...",

	onConfused = function(self)
		return Serial {
			Do(function() self.confused = false end),
			MessageBox {message=self.name.." is unfazed.", rect=MessageBox.HEADLINER_RECT, closeAction=Wait(1)}
		}
	end,
	
	onTalk = function(self, target)
		return Serial {
			Wait(1),
			PlayAudio("sfx", "cheetabreathe", 1, true),
			Parallel {
				Telegraph(self, "Cheetah stares at Sonic...{p80}", {500,500,500,50}, 2),
				Serial {
					Animate(target.sprite, "worried1"),
					Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
					Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
					Wait(3.5),
					Animate(target.sprite, "idle")
				}
			}
		}
	end,
	
	onInit = function(self)
		self.scene.bgImgColor = {170,170,170,255}
		self.sprite.color = {170,170,170,255}
		self.scene.partyByName[GameState.leader].sprite.color = {170,170,170,255}
		self.scene.partyByName[GameState.leader].stats.miss = true
		self.scene.partyByName[GameState.leader].stats.damage = 0
		self.turn = 0
		self.phase = "standard"
		self.dodgedDash = 0
	end,

	behavior = function (self, target)
		if self.turn == 0 then
			self.turn = self.turn + 1
			return Serial {
				Wait(1),
				PlayAudio("sfx", "cheetabreathe", 1, true),
				Animate(target.sprite, "worried1"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
				Wait(3),
				MessageBox{message="Sonic: Come on hedgehog{p60}, you're just gettin' scared over nothin'!"},
				Animate(target.sprite, "worried2"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
				MessageBox{message="Sonic: Look at it. {p80}Nothing special about it..."},
				MessageBox{message="Sonic: It's just another bot... {p80}*deep breath* {p100}just another bot..."},
				Animate(target.sprite, "idle"),
			}
		elseif self.turn == 1 then
			self.turn = self.turn + 1
			return Serial {
				PlayAudio("sfx", "cheetabreathe", 1, true),
				Parallel {
					Telegraph(self, "Cheetah stares at Sonic...{p80}", {500,500,500,50}, 2),
					Serial {
						Animate(target.sprite, "worried1"),
						Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
						Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
						Wait(3.5),
						Animate(target.sprite, "idle")
					}
				}
			}
		elseif self.phase == "standard" then
			local sonicXForm = self.scene.partyByName[GameState.leader].sprite.transform
			local cheetahOrigX = self.sprite.transform.x

			return Serial {
				Telegraph(self, "Dash Attack", {500,500,500,50}, 2),
				PlayAudio("sfx", "cheetarun", 1, true),
				Do(function() self.sprite:setAnimation("runright") end),
				Wait(1),
				Do(function()
					local dust = SpriteNode(
						self.scene,
						Transform(self.sprite.transform.x, self.sprite.transform.y),
						nil,
						"dust",
						nil,
						nil,
						"sprites"
					)
					dust.color[1] = 130
					dust.color[2] = 130
					dust.color[3] = 200
					dust.color[4] = 255
					dust.sortOrderY = 9999

					dust.transform.x = dust.transform.x - self.sprite.w*2
					dust.transform.y = dust.transform.y - dust.h*4
					dust.transform.sx = 6
					dust.transform.sy = 6
					dust:setAnimation("right")

					dust.transform.y = dust.transform.y - 10

					dust.animations[dust.selected].callback = function()
						local ref = dust
						ref:remove()
					end
				end),
				Parallel {
					Serial {
						Wait(0.5),
						Ease(self.sprite.transform, "x", function() return self.sprite.transform.x + 700 end, 6)
					},
					Serial {
						Wait(0.2),
						PressX(
							self,
							target,
							Serial {
								PlayAudio("sfx", "pressx", 1.0, true),
								Parallel {
									Serial {
										Animate(target.sprite, "leap_dodge"),
										Ease(target.sprite.transform, "y", target.sprite.transform.y - target.sprite.h*2, 6, "linear"),
										Wait(0.1),
										Ease(target.sprite.transform, "y", target.sprite.transform.y, 6, "quad"),
										Animate(target.sprite, "crouch"),
										Wait(0.1),
										Animate(target.sprite, "victory"),
										Wait(0.6),
										IfElse(
											function() return self.dodgedDash == 2 end,
											Animate(target.sprite, "laugh"),
											Animate(target.sprite, "idle")
										),
										Do(function()
											self.sprite.transform.x = -100
										end),
										PlayAudio("sfx", "cheetarun", 1, true),
										Ease(self.sprite.transform, "x", cheetahOrigX, 8),
										Do(function()
											self.sprite:setAnimation("idle")
											self.dodgedDash = self.dodgedDash + 1
										end)
									},
									IfElse(
										function() return self.dodgedDash == 2 end,
										Serial {
											AudioFade("music", 1, 0, 1),
											PlayAudio("music", "sonictheme3", 1, true),
											MessageBox{message="Sonic: Ha ha ha! {p80}What's wrong, twinkle toes? {p60}Lil' too fast for ya?"},
											Wait(1),
											Do(function() self.sprite:setGlow({255,255,0,255},2) end),
											PlayAudio("sfx", "usering", 1.0, true),
											Parallel {
												Ease(self.sprite, "glowSize", 6, 2),
												Ease(self.sprite.color, 1, 500, 2),
												Ease(self.sprite.color, 2, 500, 2),
											},
											MessageBox {
												message="Cheetah is emitting a mysterious light...",
												rect=MessageBox.HEADLINER_RECT,
												closeAction=Wait(2)
											},
											Parallel {
												Ease(self.sprite.glowColor, 4, 0, 5, "quad"),
												Ease(self.sprite, "glowSize", 2, 5, "quad"),
												Ease(self.sprite.color, 1, 255, 5, "quad"),
												Ease(self.sprite.color, 2, 255, 5, "quad")
											},
											Do(function() self.sprite:removeGlow() end),
											Animate(target.sprite, "crouch"),
											
											-- Triple hit from multiple directions
										},
										Action()
									),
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
									)
								}
							},
							Serial {
								-- Knock Sonic into the air and fall to the ground dead (1 hp)
								PlayAudio("sfx", "smack2", 1, true),
								Do(function()
									target.sprite:pushOverride("idle", "dead")
									target.sprite:pushOverride("hurt", "hurt2")
								end),
								Parallel {
									Serial {
										Ease(sonicXForm, "y", function() return sonicXForm.y - 150 end, 5),
										Wait(0.2),
										Ease(sonicXForm, "y", function() return sonicXForm.y + 150 end, 5),
										PlayAudio("sfx", "bang", 1, true),
										Animate(target.sprite, "dead"),
										Ease(sonicXForm, "y", function() return sonicXForm.y - 2 end, 8),
										Ease(sonicXForm, "y", function() return sonicXForm.y + 2 end, 8)
									},
									target:takeDamage(
										self.stats,
										false,
										BattleActor.noKnockback
									)
								},

								Do(function()
									self.sprite.transform.x = -100
								end),
								PlayAudio("sfx", "cheetarun", 1, true),
								Ease(self.sprite.transform, "x", cheetahOrigX, 8),
								Do(function() self.sprite:setAnimation("idle") end),
								IfElse(
									function() return target.hp > 0 end,
									Serial {
										Wait(1),
										Animate(target.sprite, "legpain1"),
										Wait(1),
										Animate(target.sprite, "legpain2"),
										Wait(2),
										Animate(target.sprite, "stun"),
										Ease(sonicXForm, "x", sonicXForm.x, 1),
										Do(function()
											target.sprite:popOverride("idle")
											target.sprite:popOverride("hurt")
											target.sprite:setAnimation("idle")
										end)
									},
									Action()
								)
							}
						)
					}
				}
			}
		end
	end
}