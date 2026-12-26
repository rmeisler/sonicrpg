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
if not scene.updateHookAdded then
		scene.updateHookAdded = true
		scene:addHandler(
			"update",
			function(dt)
				if not scene.player then
					return
				end
			
				-- This update function defines and enforces eliptical collision 
				-- for the interior walls of knothole huts. This is implemented
				-- as just two separate point-to-circle collision checks,
				-- one for the top half of the room, one for the bottom half.
				local px = scene.player.x
				local py = scene.player.y + scene.player.height
				local cx = 400
				local cy = scene.map.properties.lowerCollisionCircleY or 370
				local cr = 200

				-- Player is above center of screen, use lower circle rather than higher circle
				if py < love.graphics.getWidth()/2 then
					cy = 435
				end

				local dx = px - cx
				local dy = py - cy
		
				-- If player is outside the circle
				if (dx*dx) + (dy*dy) > cr*cr then
					-- Determine the angle between their position and the center of the circle
					local radians = math.atan(dy / dx)
					local inv = px > cx and 1 or -1

					-- Use that angle to reposition them at the outer edge of the collision circle
					scene.player.x = cx + inv * (math.cos(radians) * cr)
					scene.player.y = cy - scene.player.height + inv * (math.sin(radians) * cr)
				end
			end
		)
	end
	
	if hint == "after_dream3" then
		scene.objectLookup.Breezie.hidden = true
		scene.objectLookup.Sally.sprite:setAnimation("thinking3_tired")
		GameState:setFlag("ep6_sonic_argues_with_sally")
		
		local text = TypeText(
			Transform(50, 500),
			{255, 255, 255, 0},
			FontCache.Techno,
			"3 days later...",
			100
		)
		
		return BlockPlayer {
			Do(function()
				scene.player.sprite.visible = false
				scene.player.dropShadow.hidden = true
				scene.player.hidekeyhints[tostring(scene.objectLookup.Sally)] = scene.objectLookup.Sally
			end),
			Wait(2),
			text,
			Ease(text.color, 4, 255, 1),
			Wait(2),
			Ease(text.color, 4, 0, 1),
			Do(function()
				scene.objectLookup.Sonic.hidden = false
				scene.objectLookup.Sonic.sprite:setAnimation("idleup")
			end),
			Move(scene.objectLookup.Sonic, scene.objectLookup.SonicWP1, "walk"),
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			Wait(1),
			MessageBox{message="Sonic: Hey Sal, how's it hangin'?"},
			PlayAudio("music", "sallyworried", 1, true, true),
			Wait(1),
			MessageBox{message="Sally: ..."},
			Wait(1),
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: *clears throat*"},
			Wait(1),
			MessageBox{message="Sally: ..."},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "annoyeddown"),
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: Why ya still fiddlin' around with that hunk a junk, anyway?"},
			Animate(scene.objectLookup.Sally.sprite, "thinking_tired"),
			scene.objectLookup.Sally:hop(),
			MessageBox{message="Sally: *exasperated breath*"},
			MessageBox{message="Sally: Because{p60}, Sonic--{p100} this 'hunk of junk' is our only hope of getting home!"},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			Animate(scene.objectLookup.Sally.sprite, "thinking3_tired"),
			MessageBox{message="Sally: Try again, Nicole."},
			Wait(1),
			MessageBox{message="Nicole: .{p60}.{p60}."},
			MessageBox{message="Nicole: Failed to connect to server.", sfx="error"},
			Animate(scene.objectLookup.Sally.sprite, "thinking_tired"),
			scene.objectLookup.Sally:hop(),
			MessageBox{message="Sally: Ugh!!"},
			MessageBox{message="Sonic: But Breezie said--", closeAction=Wait(1)},
			Animate(scene.objectLookup.Sally.sprite, "frustrateddown_tired"),
			Parallel {
				scene.objectLookup.Sally:hop(),
				MessageBox{message="Sally: --I know what Breezie said, Sonic!"}
			},
			Wait(2),
			MessageBox{message="Sonic: ...", textSpeed=3},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "thinking3_tired"),
			MessageBox{message="Sally: ...{p80}I-If only I could just boost the signal a little more...", textSpeed=3},
			Animate(scene.objectLookup.Sonic.sprite, "annoyeddown"),
			MessageBox{message="Sonic: Even if you do get a hold of someone{p60}, how are we supposed to get past the Cheetah, Sal?"},
			Wait(0.5),
			MessageBox{message="Sally: I don't know that yet, Sonic! {p80}I just need to get this working!"},
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			Wait(1),
			AudioFade("music", 1, 0, 0.5),
			MessageBox{message="Sonic: Ya know...{p80} we've been stuck down here for nearly a week..."},
			Animate(scene.objectLookup.Sonic.sprite, "saddown"),
			MessageBox{message="Sonic: ...everyone's probably stopped looking for us, anyway..."},
			Move(scene.objectLookup.Sonic, scene.objectLookup.SallyHutDoor, "walk"),
			Do(function()
				scene.objectLookup.Sonic.hidden = true
			end),
			Wait(2),
			Animate(scene.objectLookup.Sally.sprite, "worriedleft_tired"),
			MessageBox{message="Sally: *sigh*", textSpeed=3},
			Wait(2),
			MessageBox{message="Sally: Nicole...{p60} open a new file and begin transcription.", textSpeed=3},
			PlayAudio("sfx", "nicolebeep", 1),
			Wait(2),
			PlayAudio("music", "sallysad3", 1, true),
			Wait(1),
			MessageBox{message="> I don't think I'll be able to keep my promise to you, after all...", textSpeed=3, closeAction=Wait(3.5)},
			Wait(1),
			MessageBox{message="> ...things were going so well{p60}, I let it go to my head. {p80}To think that I could defeat Robotnik...", textSpeed=3, closeAction=Wait(3.5)},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "cry"),
			MessageBox{message="> ...I hope that some day, you will forgive me, daddy.", textSpeed=3, closeAction=Wait(3)},
			Wait(1),
			MessageBox{message="> Love always, Sally", textSpeed=3, closeAction=Wait(3)},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "worriedleft_tired"),
			MessageBox{message="Sally: *sniff*{p80} Encrypt with pass key 'Bean'.{p80} Send on all available frequencies.", closeAction=Wait(2.5)},
			Wait(1),
			MessageBox{message="Nicole: Failed to connect to server.", sfx="error"},
			Animate(scene.objectLookup.Sally.sprite, "thinking_tired"),
			Parallel {
				scene.objectLookup.Sally:hop(),
				MessageBox{message="Sally: Perfect."}
			},
			Wait(1),
			MessageBox{message="Sally: *exasperated breath*{p80} Time for a break."},
			Do(function()
				--GameState:addBackToParty("sally")
				GameState:addToParty("sally_tired", 10, true)
				GameState:removeFromParty("sonic_handicapped")
				
				-- Unequip Sally, equip tired Sally
				-- Remove Sally from party, add tired Sally
				
				GameState.leader = "sally_tired"

				scene.player.x = scene.objectLookup.Sally.x + 60
				scene.player.y = scene.objectLookup.Sally.y + 60
				scene.player.sprite.visible = true
				scene.player.dropShadow.hidden = false
				scene.player:updateSprite()
				scene.player.sprite:setAnimation("idledown")
				scene.player.movespeed = 3
				
				scene.objectLookup.Breezie:remove()
				scene.objectLookup.Sally:remove()
			end),
			PlayAudio("music", "sallysad2", 1, true, true)
		}
	elseif GameState:isFlagSet("ep6_sonic_argues_with_sally") then
		scene.objectLookup.Breezie:remove()
		scene.objectLookup.Sally:remove()
		return Spawn(Serial {
			AudioFade("music", 1, 0, 0.5),
			PlayAudio("music", "sallysad2", 1, true, true)
		})
	else
		return Spawn(Serial {
			AudioFade("music", 1, 0, 0.5),
			PlayAudio("music", "sallyworried", 1, true, true)
		})
	end
end
