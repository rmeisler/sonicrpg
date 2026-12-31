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
		
		self.muttski = SpriteNode(
			self.scene,
			Transform(900, self.sprite.transform.y),
			nil,
			"muttski",
			nil,
			nil,
			"sprites"
		)
		self.muttski.color[1] = 170
		self.muttski.color[2] = 170
		self.muttski.color[3] = 170
		self.muttski.color[4] = 255
		self.muttski.sortOrderY = 9999

		self.muttski.transform.ox = self.muttski.w/2
		self.muttski.transform.oy = self.muttski.h/2
		self.muttski.transform.sx = 2
		self.muttski.transform.sy = 2
		self.muttski:setAnimation("growl")
		
		self.scratch = SpriteNode(
			self.scene,
			Transform(-150, self.sprite.transform.y + 100),
			nil,
			"scratch",
			nil,
			nil,
			"sprites"
		)
		self.scratch.color[1] = 170
		self.scratch.color[2] = 170
		self.scratch.color[3] = 170
		self.scratch.color[4] = 255
		self.scratch.sortOrderY = 9999+1

		self.scratch.transform.ox = self.scratch.w/2
		self.scratch.transform.oy = self.scratch.h/2
		self.scratch.transform.sx = 2
		self.scratch.transform.sy = 2
		self.scratch:setAnimation("idleright")

		self.grounder = SpriteNode(
			self.scene,
			Transform(-150, self.sprite.transform.y + 140),
			nil,
			"grounder",
			nil,
			nil,
			"sprites"
		)
		self.grounder.color[1] = 170
		self.grounder.color[2] = 170
		self.grounder.color[3] = 170
		self.grounder.color[4] = 255
		self.grounder.sortOrderY = 9999

		self.grounder.transform.ox = self.grounder.w/2
		self.grounder.transform.oy = self.grounder.h/2
		self.grounder.transform.sx = 2
		self.grounder.transform.sy = 2
		self.grounder:setAnimation("idleright")

		self.coconuts = SpriteNode(
			self.scene,
			Transform(-150, self.sprite.transform.y + 100),
			nil,
			"coconuts",
			nil,
			nil,
			"sprites"
		)
		self.coconuts.color[1] = 170
		self.coconuts.color[2] = 170
		self.coconuts.color[3] = 170
		self.coconuts.color[4] = 255
		self.coconuts.sortOrderY = 9999

		self.coconuts.transform.ox = self.coconuts.w/2
		self.coconuts.transform.oy = self.coconuts.h/2
		self.coconuts.transform.sx = 2
		self.coconuts.transform.sy = 2
		self.coconuts:setAnimation("idleright")
		
		self.cageFront = SpriteNode(
			self.scene,
			Transform(self.sprite.transform.x - 98, -300),
			nil,
			"cage",
			nil,
			nil,
			"sprites"
		)
		self.cageFront.color[1] = 170
		self.cageFront.color[2] = 170
		self.cageFront.color[3] = 170
		self.cageFront.color[4] = 255
		self.cageFront.sortOrderY = 9999

		self.cageFront.transform.sx = 2
		self.cageFront.transform.sy = 2
		self.cageFront:setAnimation("front")
		
		self.cageBack = SpriteNode(
			self.scene,
			Transform(self.sprite.transform.x - 98, -300),
			nil,
			"cage",
			nil,
			nil,
			"sprites"
		)
		self.cageBack.color[1] = 170
		self.cageBack.color[2] = 170
		self.cageBack.color[3] = 170
		self.cageBack.color[4] = 255
		self.cageBack.sortOrderY = 0

		self.cageBack.transform.sx = 2
		self.cageBack.transform.sy = 2
		self.cageBack:setAnimation("back")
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
				Wait(1),
				MessageBox{message="Sonic: Come on hedgehog{p60}, you're just gettin' scared over nothin'!"},
				Animate(target.sprite, "worried2"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
				Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
				MessageBox{message="Sonic: Look at it. {p80}Nothing special about it..."},
				Animate(target.sprite, "smileleft"),
				MessageBox{message="Sonic: It's just another bot... {p60}*deep breath* {p80}just another bot..."},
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
				Wait(0.4),
				Parallel {
					Serial {
						Wait(0.6),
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
						Ease(self.sprite.transform, "x", function() return self.sprite.transform.x + 700 end, 6)
					},
					Serial {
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
											Serial {
												Animate(target.sprite, "idle"),
												Do(function()
													self.sprite.transform.x = -100
												end),
												PlayAudio("sfx", "cheetarun", 1, true),
												Ease(self.sprite.transform, "x", cheetahOrigX, 8),
												Do(function()
													self.sprite:setAnimation("idle")
													self.dodgedDash = self.dodgedDash + 1
												end)
											}
										)
									},
									IfElse(
										function() return self.dodgedDash == 2 end,
										Serial {
											AudioFade("music", 1, 0, 1),
											Do(function()
												self.sprite.transform.x = -100
											end),
											PlayAudio("sfx", "cheetarun", 1, true),
											Ease(self.sprite.transform, "x", cheetahOrigX, 8),
											Do(function()
												self.sprite:setAnimation("idle")
												--self.dodgedDash = self.dodgedDash + 1
											end),
											Wait(0.5),
											PlayAudio("music", "sonictheme3", 1, true),
											Animate(target.sprite, "laugh"),
											Ease(target.sprite.transform, "y", target.sprite.transform.y - 50, 8, "linear"),
											Ease(target.sprite.transform, "y", target.sprite.transform.y, 8, "linear"),
											MessageBox{message="Sonic: Ha ha ha! {p80}What's wrong, twinkle toes? {p80}Lil' too fast for ya?"},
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
												Ease(self.sprite.color, 1, 170, 5, "quad"),
												Ease(self.sprite.color, 2, 170, 5, "quad")
											},
											Do(function() self.sprite:removeGlow() end),
											Telegraph(self, "Yellow Streak", {500,500,500,50}, 2),
											
											-- Triple hit from multiple directions
											Animate(self.sprite, "stepright"),
											PlayAudio("sfx", "slice", 1, true),
											Repeat(Serial {
												Wait(0.01),
												Do(function()
													local cheetahEcho = SpriteNode(
														self.scene,
														Transform(self.sprite.transform.x, self.sprite.transform.y),
														nil,
														"cheeta",
														nil,
														nil,
														"sprites"
													)
													cheetahEcho.color[1] = self.sprite.color[1]
													cheetahEcho.color[2] = self.sprite.color[2]
													cheetahEcho.color[3] = self.sprite.color[3]
													cheetahEcho.color[4] = 50
													cheetahEcho.transform.ox = cheetahEcho.w/2
													cheetahEcho.transform.oy = cheetahEcho.h/2
													cheetahEcho.sortOrderY = 9999
													cheetahEcho.transform.sx = 2
													cheetahEcho.transform.sy = 2
													cheetahEcho:setAnimation("stepright")

													Executor(self.scene):act(Serial {
														Ease(cheetahEcho.color, 4, 0, 0.5),
														Do(function() cheetahEcho:remove() end)
													})
													
													self.sprite.transform.x = self.sprite.transform.x + 200
												end)
											}, 10),
											PlayAudio("sfx", "smack2", 1, true, false, true),
											Animate(target.sprite, "hurt"),
											Do(function()
												target.sprite.transform.x = target.sprite.transform.x + 20
											end),
											
											Wait(0.4),
											
											Animate(self.sprite, "stepleft"),
											Repeat(Serial {
												Wait(0.01),
												Do(function()
													local cheetahEcho = SpriteNode(
														self.scene,
														Transform(self.sprite.transform.x, self.sprite.transform.y),
														nil,
														"cheeta",
														nil,
														nil,
														"sprites"
													)
													cheetahEcho.color[1] = self.sprite.color[1]
													cheetahEcho.color[2] = self.sprite.color[2]
													cheetahEcho.color[3] = self.sprite.color[3]
													cheetahEcho.color[4] = 50
													cheetahEcho.transform.ox = cheetahEcho.w/2
													cheetahEcho.transform.oy = cheetahEcho.h/2
													cheetahEcho.sortOrderY = 9999
													cheetahEcho.transform.sx = 2
													cheetahEcho.transform.sy = 2
													cheetahEcho:setAnimation("stepleft")

													Executor(self.scene):act(Serial {
														Ease(cheetahEcho.color, 4, 0, 0.5),
														Do(function() cheetahEcho:remove() end)
													})
													
													self.sprite.transform.x = self.sprite.transform.x - 200
												end)
											}, 15),
											PlayAudio("sfx", "smack2", 1, true, false, true),
											Do(function()
												target.sprite.transform.x = target.sprite.transform.x - 20
											end),
											
											Wait(0.4),
											
											Animate(self.sprite, "stepright"),
											Repeat(Serial {
												Wait(0.01),
												Do(function()
													local cheetahEcho = SpriteNode(
														self.scene,
														Transform(self.sprite.transform.x, self.sprite.transform.y),
														nil,
														"cheeta",
														nil,
														nil,
														"sprites"
													)
													cheetahEcho.color[1] = self.sprite.color[1]
													cheetahEcho.color[2] = self.sprite.color[2]
													cheetahEcho.color[3] = self.sprite.color[3]
													cheetahEcho.color[4] = 50
													cheetahEcho.sortOrderY = 9999
													cheetahEcho.transform.ox = cheetahEcho.w/2
													cheetahEcho.transform.oy = cheetahEcho.h/2
													cheetahEcho.transform.sx = 2
													cheetahEcho.transform.sy = 2
													cheetahEcho:setAnimation("stepright")

													Executor(self.scene):act(Serial {
														Ease(cheetahEcho.color, 4, 0, 0.5),
														Do(function() cheetahEcho:remove() end)
													})
													
													self.sprite.transform.x = self.sprite.transform.x + 200
												end)
											}, 15),
											PlayAudio("sfx", "smack2", 1, true, false, true),
											Do(function()
												target.sprite.transform.x = target.sprite.transform.x + 20
											end),
											
											Wait(0.4),
											
											Animate(self.sprite, "stepleft"),
											Ease(self.sprite.transform, "x", cheetahOrigX, 8),
											PlayAudio("sfx", "smack2", 1, true, false, true),
											Do(function()
												self.sprite:setAnimation("idle")
												self.scene.audio:stopMusic()
											end),

											target:takeDamage({attack=self.stats.attack*3, luck=100, speed=100, nomiss=true}, false, BattleActor.noKnockback),
											PlayAudio("sfx", "bang", 1, true),
											Wait(2),
											PlayAudio("sfx", "cheetabreathe", 1, true),
											Wait(2),
											IfElse(
												function() return GameState:isEquipped("sonic_handicapped", ItemType.Accessory, "Dog Tag") end,
												-- If Muttski flag, he shows up to defend Sonic. Cheetah looks confused, decides to disengage. Muttski leaves
												--     Trio shows up, first Scratch, then Grounder, then Coconuts on opponent side. Coconuts picks up Sonic and jumps away
												Serial {
													Ease(self.muttski.transform, "x", function() return target.sprite.transform.x - 60 end, 3),
													Wait(1),
													PlayAudio("sfx", "cheetabreathe", 1, true),
													Wait(1),
													Ease(self.sprite.transform, "x", -100, 1),
													Telegraph(target, self.name.." disengaged.", {255,255,255,50}, 1),
													Wait(1),
													Do(function() self.muttski:setAnimation("happy") end),
													Wait(1),
													Ease(self.muttski.transform, "x", function() return target.sprite.transform.x + 150 end, 3)
												},
												-- If no flag, suddenly a cage falls over Cheetah. Cheetah looks confused. Grounder shows up, then Scratch, then Coconuts
												--     Coconuts picks up Sonic and jumps away
												Serial {
													Parallel {
														Ease(self.cageFront.transform, "y", function() return self.sprite.transform.y - 175 end, 8),
														Ease(self.cageBack.transform, "y", function() return self.sprite.transform.y - 175 end, 8)
													},
													PlayAudio("sfx", "explosion", 1, true),
													self.scene:screenShake(20, 40),
													Wait(1),
													PlayAudio("sfx", "cheetabreathe", 1, true),
													Wait(1)
												}
											),

											PlayAudio("music", "dumbbots", 1, true, true),
											Wait(1),
											Ease(self.coconuts.transform, "x", 460, 1),
											Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y - 50 end, 8, "linear"),
											Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y + 50 end, 8, "linear"),
											MessageBox{message="Coconuts: Rats!{p80} I missed tha part where he got whacked!"},
											Ease(self.scratch.transform, "x", 400, 1),
											Do(function() self.scratch:setAnimation("laugh") end),
											MessageBox{message="Scratch: BaHaa HaHaaa!{p80} Looks like the hedgehog bit off more than he could chew!"},
											Ease(self.grounder.transform, "x", 320, 1),
											MessageBox{message="Grounder: Duh{p80}, he musta been cruisin' for a bruisin'!"},
											Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y - 50 end, 8, "linear"),
											Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y + 50 end, 8, "linear"),
											MessageBox{message="Coconuts: Time to go home, Priority One!"},
											Animate(self.scratch, "idleright"),
											Animate(self.coconuts, "crouchright"),
											Wait(0.2),
											Animate(self.coconuts, "idleright"),
											Parallel {
												Ease(self.coconuts.transform, "x", target.sprite.transform.x + 50, 5, "linear"),
												Serial {
													Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y - 150 end, 8, "linear"),
													Wait(0.2),
													Ease(self.coconuts.transform, "y", target.sprite.transform.y + 32, 8, "linear"),
												}
											},
											Animate(self.coconuts, "crouchright"),
											Wait(0.2),
											Animate(self.coconuts, "idleright"),
											Do(function()
												target.sprite.visible = false
											end),
											Wait(1),
											Animate(self.coconuts, "crouchright"),
											Wait(0.2),
											Animate(self.coconuts, "idleright"),
											Parallel {
												Ease(self.coconuts.transform, "x", function() return self.coconuts.transform.x + 200 end, 5, "linear"),
												Ease(self.coconuts.transform, "y", function() return self.coconuts.transform.y - 150 end, 8, "linear"),
											},
											Wait(1),
											-- Fade out
											self.scene:fadeOut(0.2),

											-- Fade in to Sonic hut scene
											Do(function()
												self.scene.sceneMgr:popScene{noTransition=true}
												local curScene = self.scene.sceneMgr:getCurrent()
												curScene:remove()
												local mapName = "maps/sonicdream1.lua"
												self.scene.sceneMgr:switchScene {
													class = "BasicScene",
													map = curScene.maps[mapName],
													mapName = mapName,
													maps = curScene.maps,
													images = curScene.images,
													region = curScene.region,
													animations = curScene.animations,
													audio = curScene.audio,
													hint = "dream3",
													tutorial = false,
													fadeOutSpeed = 0.2,
													fadeInSpeed = 0.2,
													fadeOutMusic = true,
													cache = false,
													nighttime = false,
													enterDelay = 1
												}
											end)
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
							},
							0.4
						)
					}
				}
			}
		end
	end
}