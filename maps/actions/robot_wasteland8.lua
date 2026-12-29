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
	local megamuckLayer1 = scene:findLayer("megamuck1")
	local megamuckLayer2 = scene:findLayer("megamuck2")
	local entranceAction = Action()

	scene.objectLookup.B:removeCollision()
	scene.objectLookup.Scratch:removeCollision()
	scene.objectLookup.Grounder:removeCollision()
	scene.objectLookup.Coconuts:removeCollision()
	scene.objectLookup.Sonic:removeCollision()

	if GameState:isFlagSet("ep6_b_is_gone2") and not GameState:isFlagSet("ep6_breezie_pile") then
		scene.objectLookup.Breezie.hidden = false
		scene.objectLookup.Swatbot1:permanentRemove()
		scene.objectLookup.Swatbot2:permanentRemove()
	end
	
	if GameState:isFlagSet("ep6_breezie_pile") then
		scene.objectLookup.B:updateCollision()
		scene.objectLookup.B.hidden = false
		scene.objectLookup.Breezie.hidden = true
		
		scene.objectLookup.Scratch:updateCollision()
		scene.objectLookup.Scratch.hidden = false
		scene.objectLookup.Grounder:updateCollision()
		scene.objectLookup.Grounder.hidden = false
		scene.objectLookup.Coconuts:updateCollision()
		scene.objectLookup.Coconuts.hidden = false
		scene.objectLookup.Sonic:updateCollision()
		scene.objectLookup.Sonic.hidden = false
	end

	if hint == "enter_pad" and not scene.reenteringFromBattle then
		local subtext = TypeText(
			Transform(10, 470),
			{255, 255, 255, 0},
			FontCache.TechnoSmall,
			"Robotropolis",
			100
		)

		local text = TypeText(
			Transform(10, 500),
			{255, 255, 255, 0},
			FontCache.Techno,
			"Robot Wasteland",
			100
		)

		entranceAction = BlockPlayer {
			Parallel {
				Move(scene.objectLookup.HoverPad, scene.objectLookup.HoverPadWP),
				Do(function()
					local pad = scene.objectLookup.HoverPad
					scene.player.x = pad.x + pad.sprite.w
					scene.player.y = pad.y + pad.sprite.h/2
					scene.player.state = "idledown"
				end),
				Serial {
					Wait(2),
					Spawn(Serial {
						subtext,
						text,
						Parallel {
							Ease(text.color, 4, 255, 1),
							Ease(subtext.color, 4, 255, 1),
						},
						Wait(2),
						Parallel {
							Ease(text.color, 4, 0, 1),
							Ease(subtext.color, 4, 0, 1)
						}
					})
				}
			}
		}
	end
	
	return Serial {
		PlayAudio("sfx", "lightrain", 0.5, true, true),
		PlayAudio("music", "robotwasteland", 1.0, true, true),

		entranceAction,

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
