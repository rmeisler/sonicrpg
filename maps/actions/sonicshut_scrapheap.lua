return function(scene, hint)
	local Transform = require "util/Transform"
	local Rect = unpack(require "util/Shapes")
	local Layout = require "util/Layout"
	local ItemType = require "util/ItemType"

	local Action = require "actions/Action"
	local TypeText = require "actions/TypeText"
	local Menu = require "actions/Menu"
	local Animate = require "actions/Animate"
	local Move = require "actions/Move"
	local MessageBox = require "actions/MessageBox"
	local PlayAudio = require "actions/PlayAudio"
	local Ease = require "actions/Ease"
	local Parallel = require "actions/Parallel"
	local Serial = require "actions/Serial"
	local Executor = require "actions/Executor"
	local Wait = require "actions/Wait"
	local Do = require "actions/Do"
	local Spawn = require "actions/Spawn"
	local AudioFade = require "actions/AudioFade"
	local BlockPlayer = require "actions/BlockPlayer"
	local SpriteNode = require "object/SpriteNode"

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
	
	local doNightTime = function()
		if scene.nighttime then
			local prefix = "nighthide"
			for _,layer in pairs(scene.map.layers) do
				if string.sub(layer.name, 1, #prefix) == prefix then
					layer.opacity = 1.0
				end
			end
		end
	end

	local scrapheapLayers = {
		scene:findLayer("scrapheap"),
		scene:findLayer("scrapheap2"),
		scene:findLayer("scrapheapabove"),
	}
	if hint == "intro" then
		return BlockPlayer {
			Do(function()
				scene.player.sprite.visible = false
				scene.player.dropShadow.hidden = true
				scene.camPos.x = 0
				scene.camPos.y = 0
			end),

			Animate(scene.objectLookup.Sonic.sprite, "shock_wake"),
			scene.objectLookup.Sonic:hop(),
			Wait(2),
			MessageBox{message="Sonic?", closeAction=Wait(1.5)},
			Wait(1),
			PlayAudio("sfx", "bang", 1, true),
			Animate(scene.objectLookup.Sonic.sprite, "shock_wake_hugged"),
			Parallel {
				MessageBox{message="Sally: Sonic!"},
				Ease(scrapheapLayers[1], "opacity", 1, 0.3),
				Ease(scrapheapLayers[2], "opacity", 1, 0.3),
				Ease(scrapheapLayers[3], "opacity", 1, 0.3),
				Ease(scene.objectLookup.Guitar.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot1.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot2.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot3.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot4.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot5.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot6.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Pot7.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Chest1.sprite.color, 4, 0, 0.3),
				Ease(scene.objectLookup.Door.sprite.color, 4, 0, 0.3),
			},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "shock_wake_hugged_smile"),
			Wait(0.5),
			PlayAudio("music", "sallyromance", 0.8, true),
			MessageBox{message="Sonic: H-Hey Sal..."},
			Wait(2),
			Do(function()
				scene.objectLookup.Sally.hidden = false
			end),
			Animate(scene.objectLookup.Sally.sprite, "sit_smileaway"),
			Animate(scene.objectLookup.Sonic.sprite, "wake_smile"),
			MessageBox{message="Sally: Sorry! {p60}I'm just so happy to see you awake!"},
			MessageBox{message="Sonic: Missed your hedgehog hunk that much, huh?"},
			Wait(1),
			Do(function()
				scene.objectLookup.Sally.x = scene.objectLookup.Sally.x - 24
				scene.objectLookup.Sally.sprite:setAnimation("thinking")
			end),
			MessageBox{message="Sally: *sigh*{p80} I think I like you better unconscious."},
			Wait(0.5),
			Animate(scene.objectLookup.Sonic.sprite, "wake_laugh"),
			MessageBox{message="Sonic: *laughs*{p80} Yeah, right! {p60}I--"},
			Wait(0.5),
			Animate(scene.objectLookup.Sonic.sprite, "wake_head"),
			Parallel {
				MessageBox{message="Sonic: Oof. {p60}My head...", textSpeed=3},
				Serial {
					Wait(0.5),
					Animate(scene.objectLookup.Sally.sprite, "sadright")
				}
			},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "wake_head2"),
			MessageBox{message="Sonic: Oh man...{p60} how long was I out?", textSpeed=3},
			Animate(scene.objectLookup.Sally.sprite, "thinking"),
			MessageBox{message="Sally: Yeah{p60}, about that...", textSpeed=3},
			MessageBox{message="Sonic: What? {p60}Like a day?"},
			AudioFade("music", 0.8, 0, 0.5),
			Wait(1),
			MessageBox{message="Sally: You've been unconscious for {h three days}, Sonic."},
			Animate(scene.objectLookup.Sonic.sprite, "shock"),
			Parallel {
				scene.objectLookup.Sonic:hop(),
				MessageBox{message="Sonic: What?! {p60}B-But the mission--{p60} the others--{p60}\noh man, we gotta juice!!"}
			},
			scene.objectLookup.Sonic:hop(),
			Do(function()
				scene.objectLookup.Sonic.x = scene.objectLookup.Sonic.x + 16
				scene.objectLookup.Sonic.y = scene.objectLookup.Sonic.y - 16
			end),
			Animate(scene.objectLookup.Sonic.sprite, "dead3_pain"),
			MessageBox{message="Sonic: ARG!"},
			Animate(scene.objectLookup.Sonic.sprite, "dead3_grimmace"),
			Animate(scene.objectLookup.Sally.sprite, "sadright"),
			MessageBox{message="Sally: Sonic, be careful!"},
			Wait(1),
			PlayAudio("music", "sonicsad", 1, true, true),
			
			Do(function()
				scene.objectLookup.Sonic.x = scene.objectLookup.Sonic.x - 16
				scene.objectLookup.Sonic.y = scene.objectLookup.Sonic.y + 16
			end),
			Animate(scene.objectLookup.Sonic.sprite, "sit_concerned"),
			MessageBox{message="Sonic: You're tellin' me that I've been in bed for three whole days...{p100} but my leg is still this\nmessed up?...", textSpeed=3},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "worriedleft"),
			MessageBox{message="Sally: You were really hurt, Sonic. {p80}Worse than we\ninitially thought... {p100}we just have to be patient."},
			Animate(scene.objectLookup.Sonic.sprite, "sit_speak"),
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: Patient?! {p60}Sal! {p60}What are ya talkin' about?!\n{p80}We were just about to finally take down Robotnik, once and for all, and then--"},
			Animate(scene.objectLookup.Sally.sprite, "handleg"),
			MessageBox{message="Sally: Here. {p60}Take this."},
			Animate(scene.objectLookup.Sonic.sprite, "sit_questionmark"),
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "sit_questionmark_cane"),
			Animate(scene.objectLookup.Sally.sprite, "thinking"),
			MessageBox{message="Sonic: ?"},
			Wait(1),
			MessageBox{message="Sally: While you've been recovering{p60}, I've been\nbuilding a {h communication device}."},
			MessageBox{message="Sally: Since the others are probably looking for us,\n{p60}I'm hoping one of them will pick up my distress\nsignals."},
			MessageBox{message="Sally: The only problem is{p60}, I can't seem to form a\ntwo-way link with anything up there.{p80} So I'm not sure\nif anyone is even receiving my messages..."},
			Wait(1),
			MessageBox{message="Sonic: ..."},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "worriedleft"),
			MessageBox{message="Sally: I know this is a lot, Sonic. {p80}But the only way we'll make it out of here is if we stay calm and act rationally."},
			
			Wait(1),
			MessageBox{message="Sonic: Ok, ok{p60}, I just got one question. {p100}What the heck did you just hand me?"},
			Animate(scene.objectLookup.Sally.sprite, "idleright"),
			MessageBox{message="Sally: Oh, it's a {h cane}{p80}, to help you walk."},
			MessageBox{message="Sonic: Cool, yeah... {p80}cause it looks like a {h robot leg}..."},
			MessageBox{message="Sally: Yeah{p60}, it is. {p80}It's how things are down here.\n{p80}You make use of what's available."},
			Wait(1),
			MessageBox{message="Sonic: ...{p60} *So {h Sonic the Hedgehog} needs a cane now*...", textSpeed=3},
			AudioFade("music", 1, 0, 1),
			Do(function()
				scene.objectLookup.Breezie.hidden = false
			end),
			Ease(scene.objectLookup.Breezie, "y", function() return scene.objectLookup.Breezie.y - 100 end, 1, "linear"),
			Wait(1),
			scene.objectLookup.Sally:hop(),
			Animate(scene.objectLookup.Sally.sprite, "idledown"),
			Animate(scene.objectLookup.Sonic.sprite, "sit_lookdown"),
			PlayAudio("music", "scrapheap", 1, true, true),
			MessageBox{message="Breezie: Ah, I see that prince charming has finally\nawaken from his long slumber!"},
			MessageBox{message="Sonic: Oh! Uh, Breezie{p80}, right?"},
			MessageBox{message="Breezie: Thats me!{p60} I see you haven't suffered any\namnesia{p60}, that's great news!"},
			MessageBox{message="Breezie: You're certainly in better shape than that friend of yours{p60}, {h B} is it?{p60} I'm not sure what\nhappened to him, but he's not all there..."},
			Animate(scene.objectLookup.Sally.sprite, "thinking"),
			MessageBox{message="Sally: *sigh*{p60} Well, I better get back to work."},
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: Sounds great! {p60}I'll join you!"},
			scene.objectLookup.Sally:hop(),
			MessageBox{message="Sally: *exasperated breath*... {p80}ok, sure."},
			scene.objectLookup.Sonic:hop(),
			Animate(scene.objectLookup.Sonic.sprite, "sit_concerned"),
			MessageBox{message="Sonic: I'm comin' too!"},
			Animate(scene.objectLookup.Sally.sprite, "idleright"),
			MessageBox{message="Sally: Take it easy, Sonic! {p60}You only just woke up!\n{p80}Maybe try to rest a bit more?"},
			MessageBox{message="Sonic: Oh come on, Sal, I--"},
			scene.objectLookup.Sonic:hop(),
			Do(function()
				scene.objectLookup.Sonic.x = scene.objectLookup.Sonic.x + 16
				scene.objectLookup.Sonic.y = scene.objectLookup.Sonic.y - 16
			end),
			Animate(scene.objectLookup.Sonic.sprite, "dead3_pain"),
			MessageBox{message="Sonic: ACK!"},
			Animate(scene.objectLookup.Sonic.sprite, "dead3_grimmace"),
			AudioFade("music", 1, 0, 1),
			Do(function() scene.audio:stopMusic() end),
			Wait(1),
			MessageBox{message="Sonic: *sigh*"},
			Wait(1),
			MessageBox{message="Sally: It's ok. {p60}I'll come visit you later."},
			Wait(1),
			MessageBox{message="Sonic: Ok."},
			Wait(1),
			Move(scene.objectLookup.Sally, scene.objectLookup.SallyWP1, "walk"),
			Move(scene.objectLookup.Sally, scene.objectLookup.ExitWP2, "walk"),
			Do(function() scene.objectLookup.Sally:remove() end),
			Animate(scene.objectLookup.Breezie.sprite, "pose"),
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: Bye bye!"},
			Wait(0.5),
			Move(scene.objectLookup.Breezie, scene.objectLookup.ExitWP, "walk"),
			Do(function() scene.objectLookup.Breezie:remove() end),
			Wait(1),
			MessageBox{message="Sonic: I've been asleep for three days and Sal thinks I'm just gonna lay around all day?!{p80} Fat chance!"},
			Do(function()
				scene.objectLookup.Sonic:remove()
				scene.player.state = "idledown"
				GameState:removeFromParty("sally")
				GameState:unmarkDisabled("b")
				GameState:unequip("sonic", ItemType.Weapon)
				GameState:unequip("sonic", ItemType.Armor)
				GameState:unequip("sonic", ItemType.Legs)
				GameState:unequip("sonic", ItemType.Accessory)
				GameState:unmarkDisabled("sonic")
				GameState:addToParty("sonic_handicapped", GameState.inactiveMembers["sonic"].level, true, true)
				GameState.party["sonic_handicapped"].xp = GameState.inactiveMembers["sonic"].xp
				GameState.leader = "sonic_handicapped"
				scene.player.sprite.visible = true
				scene.player.dropShadow.hidden = false
				scene.player:updateSprite()
			end),
			PlayAudio("music", "scrapheap", 1, true, true),
		}
	else
		local text = TypeText(
			Transform(50, 500),
			{255, 255, 255, 0},
			FontCache.Techno,
			scene.map.properties.regionName,
			100
		)

		scene.objectLookup.Sonic:remove()
		scene.objectLookup.Guitar:remove()
		scene.objectLookup.Pot1:remove()
		scene.objectLookup.Pot2:remove()
		scene.objectLookup.Pot3:remove()
		scene.objectLookup.Pot4:remove()
		scene.objectLookup.Pot5:remove()
		scene.objectLookup.Pot6:remove()
		scene.objectLookup.Pot7:remove()
		scene.objectLookup.Chest1:remove()
		scene.objectLookup.Door:remove()
		
		scrapheapLayers[1].opacity = 1
		scrapheapLayers[2].opacity = 1
		scrapheapLayers[3].opacity = 1

		return Spawn(Serial {
			Wait(0.5),
			text,
			Ease(text.color, 4, 255, 1),
			Wait(2),
			Ease(text.color, 4, 0, 1)
		})
	end
end
