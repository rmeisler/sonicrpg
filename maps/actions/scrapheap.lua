local Transform = require "util/Transform"
local Rect = unpack(require "util/Shapes")
local Layout = require "util/Layout"

local Move = require "actions/Move"
local Action = require "actions/Action"
local Animate = require "actions/Animate"
local TypeText = require "actions/TypeText"
local Menu = require "actions/Menu"
local MessageBox = require "actions/MessageBox"
local AudioFade = require "actions/AudioFade"
local PlayAudio = require "actions/PlayAudio"
local Ease = require "actions/Ease"
local Parallel = require "actions/Parallel"
local Serial = require "actions/Serial"
local Wait = require "actions/Wait"
local While = require "actions/While"
local Do = require "actions/Do"
local YieldUntil = require "actions/YieldUntil"
local shine = require "lib/shine"
local SpriteNode = require "object/SpriteNode"
local NameScreen = require "actions/NameScreen"
local Executor = require "actions/Executor"
local Spawn = require "actions/Spawn"
local Repeat = require "actions/Repeat"
local BlockPlayer = require "actions/BlockPlayer"

local BasicNPC = require "object/BasicNPC"

return function(scene, hint)
	local subtext = TypeText(
		Transform(10, 470),
		{255, 255, 255, 0},
		FontCache.TechnoSmall,
		"Robot Wasteland",
		100
	)
	local text = TypeText(
		Transform(10, 500),
		{255, 255, 255, 0},
		FontCache.Techno,
		"Scrapheap",
		100
	)
	
	if hint == "intro" then
		scene.audio:stopMusic()
		scene.audio:stopSfx()

		scene.player.sprite.visible = false
		scene.player.dropShadow.hidden = true
		return BlockPlayer {
			Do(function()
				scene.player.sprite.visible = false
				scene.player.dropShadow.hidden = true
			end),
			Wait(2),
			PlayAudio("sfx", "openchasm", 1, true),
			Parallel {
				Ease(scene.objectLookup.Sally, "x", scene.objectLookup.Mattress.x - 64, 8, "linear"),
				Ease(scene.objectLookup.Sally, "y", scene.objectLookup.Mattress.y - 60, 8, "linear"),
				Ease(scene.objectLookup.LogRide, "y", scene.objectLookup.LogRide.y + 5, 8, "linear"),
			},
			Do(function()
				scene.objectLookup.Sally.sprite.sortOrderY = scene.objectLookup.Mattress.y + 5
			end),
			Parallel {
				Ease(scene.objectLookup.LogRide, "y", scene.objectLookup.LogRide.y - 5, 8, "linear"),
				Ease(scene.objectLookup.Sally, "x", scene.objectLookup.Mattress.x + 16, 6, "linear"),
				Ease(scene.objectLookup.Sally, "y", scene.objectLookup.Mattress.y - 40, 6, "linear"),
			},
			PlayAudio("sfx", "smack", 1, true),
			Parallel {
				Ease(scene.objectLookup.Sally, "y", function() return scene.objectLookup.Sally.y - 5 end, 8),
				Ease(scene.objectLookup.Mattress, "y", scene.objectLookup.Mattress.y + 3, 8),
			},
			Parallel {
				Ease(scene.objectLookup.Sally, "y", function() return scene.objectLookup.Sally.y + 5 end, 8),
				Ease(scene.objectLookup.Mattress, "y", scene.objectLookup.Mattress.y - 3, 8)
			},
			Animate(scene.objectLookup.Sally.sprite, "kneelleft"),
			MessageBox{message="Sally: ...", closeAction=Wait(1)},
			Wait(1),
			Parallel {
				Ease(scene.objectLookup.Sonic, "x", scene.objectLookup.Mattress.x - 64, 8, "linear"),
				Ease(scene.objectLookup.Sonic, "y", scene.objectLookup.Mattress.y - 60, 8, "linear"),
				Ease(scene.objectLookup.LogRide, "y", scene.objectLookup.LogRide.y + 5, 8, "linear"),
			},
			Do(function()
				scene.objectLookup.Sonic.sprite.sortOrderY = scene.objectLookup.Mattress.y + 6
			end),
			PlayAudio("sfx", "openchasm", 1, true),
			Parallel {
				Ease(scene.objectLookup.Sonic, "x", scene.objectLookup.Mattress.x + 16, 6, "linear"),
				Ease(scene.objectLookup.Sonic, "y", scene.objectLookup.Mattress.y - 60, 6, "linear"),
				Ease(scene.objectLookup.LogRide, "y", scene.objectLookup.LogRide.y - 5, 8, "linear"),
			},
			PlayAudio("sfx", "smack", 1, true),
			Animate(scene.objectLookup.Sally.sprite, "dead"),
			Parallel {
				Ease(scene.objectLookup.Sonic, "y", function() return scene.objectLookup.Sonic.y - 5 end, 8),
				Ease(scene.objectLookup.Sally, "y", function() return scene.objectLookup.Sally.y - 3 end, 8),
				Ease(scene.objectLookup.Mattress, "y", scene.objectLookup.Mattress.y + 3, 8),
			},
			Parallel {
				Ease(scene.objectLookup.Sonic, "y", function() return scene.objectLookup.Sonic.y + 5 end, 8),
				Ease(scene.objectLookup.Sally, "y", function() return scene.objectLookup.Sally.y + 3 end, 8),
				Ease(scene.objectLookup.Mattress, "y", scene.objectLookup.Mattress.y - 3, 8)
			},
			MessageBox{message="Sally: Ugh!"},
			Wait(1),
			MessageBox{message="Ba-HA-ha-HAAA!"},
			Ease(scene.camPos, "x", -650, 0.5, "linear"),
			Wait(0.5),
			scene.objectLookup.Scratch:hop(),
			MessageBox{message="???: Managed to get past all of our security, eh?"},
			scene.objectLookup.Coconuts:hop(),
			MessageBox{message="???: Dis guy must be some kinda robo genius or somethin'!"},
			scene.objectLookup.Grounder:hop(),
			MessageBox{message="???: Duh{p60}, he doesn't look so smart to me!"},
			AudioFade("music", 1, 0, 1),
			MessageBox{message="???: Well, uh-- {p60}prepare for trouble when you're up against the--"},
			PlayAudio("music", "dumbbots", 1, true, true),
			scene.objectLookup.Scratch:hop(),
			Do(function() scene.objectLookup.Scratch.sprite:setAnimation("laugh") end),
			MessageBox{message="???: Hey! {p60}That's my line! {p60}Ba-HA!"},
			Animate(scene.objectLookup.Scratch.sprite, "idledown"),
			PlayAudio("sfx", "smack", 1, true),
			scene.objectLookup.Grounder:hop(),
			MessageBox{message="???: Ow!"},
			scene.objectLookup.Scratch:hop(),
			Do(function() scene.objectLookup.Scratch.sprite:setAnimation("laugh") end),
			MessageBox{message="???: I am the leader after all!"},
			scene.objectLookup.Coconuts:hop(),
			MessageBox{message="???: Hey, who made you leada, stretch? {p60}\nYou couldn't peck your way out of a paper bag!"},
			Animate(scene.objectLookup.Coconuts.sprite, "throwright"),
			PlayAudio("sfx", "poptop", 1, true),
			Animate(scene.objectLookup.Scratch.sprite, "idleup"),
			-- Coconut hits Scratch's head
			scene.objectLookup.Scratch:hop(),
			MessageBox{message="???: Alright, ba-HA!{p60} That does it! {p60}Now you're gonna get it!!"},
			-- Fight cloud
			Do(function()
				scene.objectLookup.Sonic.hidden = true
				scene.objectLookup.Sally.hidden = true
				scene.player.sprite.visible = true
				GameState.leader = "sally"
				scene.player:updateSprite()
				scene.player.dropShadow.hidden = false
				scene.player.state = "idleright"
			end),
			Ease(scene.camPos, "x", 0, 1),
			Do(function()
				scene.objectLookup.Coconuts.sprite.color = {255,255,255,255}
				scene.objectLookup.Scratch.sprite.color = {255,255,255,255}
				scene.objectLookup.Grounder.sprite.color = {255,255,255,255}
				
				scene.objectLookup.Coconuts.sprite:setAnimation("idleup")
				scene.objectLookup.Scratch.sprite:setAnimation("idleup")
				scene.objectLookup.Grounder.sprite:setAnimation("idleup")
				scene.objectLookup.Breezie.y = scene.objectLookup.Breezie.y + 64
			end)
		}
	end
	
	scene.objectLookup.CageFront.hidden = true
	scene.objectLookup.CageBack.hidden = true
	scene.objectLookup.Coconuts.hidden = true
	scene.objectLookup.Scratch.hidden = true
	scene.objectLookup.Grounder.hidden = true
	scene.objectLookup.Breezie.hidden = true
	scene.objectLookup.Sonic.hidden = true
	scene.objectLookup.Sally.hidden = true
	scene.objectLookup.B.hidden = true
	scene.objectLookup.Pat.hidden = false
	scene.objectLookup.Len.hidden = false
	scene.objectLookup.Polaroid.hidden = false
	scene.objectLookup.CaterpillarBot.hidden = false
	scene.objectLookup.BatBot.hidden = false
	scene.objectLookup.FactoryBot.hidden = false
	scene.objectLookup.BunnieBot.hidden = false
	scene.objectLookup.RoverBot.hidden = false
	scene.objectLookup.CamBot2.hidden = false
	scene.objectLookup.Scratch2.hidden = false
	scene.objectLookup.Grounder2.hidden = false
	scene.objectLookup.Coconuts2.hidden = false
	scene.objectLookup.IntroEvent:remove()

	local megamuckLayer1 = scene:findLayer("megamuck1")
	local megamuckLayer2 = scene:findLayer("megamuck2")
	
	return BlockPlayer {
		Spawn(Serial {
			subtext,
			text,
			PlayAudio("music", "scrapheap", 1.0, true, true),
			Parallel {
				Ease(text.color, 4, 255, 1),
				Ease(subtext.color, 4, 255, 1),
			},
			Wait(2),
			Parallel {
				Ease(text.color, 4, 0, 1),
				Ease(subtext.color, 4, 0, 1)
			}
		}),
		
		-- Mud effect
		Spawn(Repeat(Serial {
			Do(function()
				megamuckLayer1.opacity = 0
				megamuckLayer2.opacity = 1
			end),
			Wait(0.2),
			Do(function()
				megamuckLayer1.opacity = 1
				megamuckLayer2.opacity = 0
			end),
			Wait(0.2),
		}))
	}
end
