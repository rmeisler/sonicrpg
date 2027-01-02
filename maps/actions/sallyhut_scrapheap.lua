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
	
	hint = "after_final_boss"
	if hint == "after_final_boss" then
		scene.objectLookup.Breezie.hidden = false
		scene.objectLookup.Breezie:removeCollision()
		scene.objectLookup.Breezie.ghost = true
		scene.objectLookup.Breezie.sprite:setAnimation("idledown")
		scene.objectLookup.Sally.hidden = false
		scene.objectLookup.Sally.sprite:setAnimation("thinking3")
		scene.audio:stopMusic()

		return BlockPlayer {
			Do(function()
				scene.player.sprite.visible = false
				scene.player.dropShadow.hidden = true
				scene.player.hidekeyhints[tostring(scene.objectLookup.Sally)] = scene.objectLookup.Sally
			end),
			Wait(2),
			Do(function()
				scene.objectLookup.Sonic.hidden = false
				scene.objectLookup.Sonic.sprite:setAnimation("idleup")
			end),
			Move(scene.objectLookup.Sonic, scene.objectLookup.SonicWP1, "walk"),
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			Wait(1),
			MessageBox{message="Sonic: Hey Sal, any luck?"},
			Wait(1),
			PlayAudio("music", "curiosity", 0.7, true, true),
			MessageBox{message="Sally: You know, I realized something, Sonic."},
			MessageBox{message="Sonic: What's that?"},
			Wait(1),
			Animate(scene.objectLookup.Sally.sprite, "thinking_laugh"),
			MessageBox{message="Sally: You were right. {p80}This thing 'is' a hunk of junk!"},
			Do(function() scene.objectLookup.Sonic.sprite:setAnimation("laugh2") end),
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: Can I get that in writing?"},
			Wait(1),
			MessageBox{message="Sally: This plan didn't make any sense... {p50}but I just kept trying to force it to work.", textSpeed=3},
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			MessageBox{message="Sally: I guess I just didn't wanna feel powerless, you know?", textSpeed=3},
			MessageBox{message="Sonic: I get that.", textSpeed=3},
			Animate(scene.objectLookup.Breezie.sprite, "idleup"),
			MessageBox{message="Breezie: {p60}.{p80}.{p100}."},
			Animate(scene.objectLookup.Breezie.sprite, "lookdownleft"),
			scene.objectLookup.Breezie:hop(),
			Wait(1),
			MessageBox{message="Sally: Did you wanna say something, Breezie?"},
			Wait(1),
			Animate(scene.objectLookup.Breezie.sprite, "idleup"),
			MessageBox{message="Breezie: Oh{p80}, are you sure you wanna hear it?"},
			MessageBox{message="Sally: Just say it."},
			Wait(1),
			AudioFade("music", 1, 0, 1),
			Animate(scene.objectLookup.Breezie.sprite, "pose"),
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: Well, ya know what they say about hitting rock bottom--{p80} you can only go up from there!"},
			Wait(2),
			PlayAudio("music", "sonicinspired", 1, true, true),
			Animate(scene.objectLookup.Sally.sprite, "idledown"),
			MessageBox{message="Sally: Wait{p80}, what did you just say?"},
			Animate(scene.objectLookup.Breezie.sprite, "lookdownleft"),
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: I know{p80}, I'm being annoyingly positive again."},
			scene.objectLookup.Sally:hop(),
			Animate(scene.objectLookup.Sally.sprite, "pose"),
			MessageBox{message="Sally: No Breezie{p60}, you're a genius!!"},
			Animate(scene.objectLookup.Breezie.sprite, "pose"),
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: I am?!"},
			MessageBox{message="Sally: That's what I've been missing! {p80}We 'can' go lower than this!"},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "annoyeddown"),
			MessageBox{message="Sonic: Not your most inspiring speech, Sal..."},
			Animate(scene.objectLookup.Sally.sprite, "idledown"),
			MessageBox{message="Sally: {h 'Lower' Mobius}, Sonic. {p80}I've been trying so hard to get a distress signal to the surface, I never considered contacting anyone below us!"},
			Animate(scene.objectLookup.Sonic.sprite, "idleup"),
			Animate(scene.objectLookup.Breezie.sprite, "idleup"),
			MessageBox{message="Sonic: You're talkin' about Griff's spot?"},
			MessageBox{message="Sally: Right! {p80}See, Robotnik's probably got dozens of layers of signal jammers setup to prevent us from communicating with anyone up above...{p80} but he wouldn't think to block transmissions below!"},
			MessageBox{message="Sally: Especially considering that he doesn't know that Lower Mobius exists!"},
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: Yo Sal... {p80}t-this could really work..."},
			MessageBox{message="Sally: You saved us, Breezie!"},
			Animate(scene.objectLookup.Breezie.sprite, "crydown"),
			scene.objectLookup.Breezie:hop(),
			MessageBox{message="Breezie: Wow!! {p80}I-I can't believe it!!"},
			MessageBox{message="Breezie: *sniff* {p80}I need to go tell the others the good news!"},
			Move(scene.objectLookup.Breezie, scene.objectLookup.SallyHutDoor, "walk"),
			Do(function()
				scene.objectLookup.Breezie.hidden = true
			end),
			Wait(2),
			MessageBox{message="Sally: We're going home, Sonic."},
			MessageBox{message="Sonic: We're going home."},
			AudioFade("music", 1, 0, 0.5),
			Wait(4),
			PlayAudio("music", "sallyromance", 1, true),
			MessageBox{message="Sonic: You did this, Sal. {p80}We're going home because of you."},
			Wait(1),
			MessageBox{message="Sally: Well, I--"},
			MessageBox{message="Sonic: It's true! {p80}I haven't been any help at all... {p80}I can't believe I'm still hobbling around, even after a whole week down here!"},
			Wait(1),
			MessageBox{message="Sonic: I've never been this injured before, Sal. {p80}What if... {p80}I can't keep up with you anymore?"},
			Animate(scene.objectLookup.Sally.sprite, "thinking_laugh"),
			MessageBox{message="Sally: Sonic the Hedgehog can't keep up with me?"},
			Animate(scene.objectLookup.Sonic.sprite, "annoyeddown"),
			scene.objectLookup.Sonic:hop(),
			MessageBox{message="Sonic: Hey, I'm being serious!"},
			MessageBox{message="Sally: ...you're afraid I'll leave you behind?"},
			Animate(scene.objectLookup.Sonic.sprite, "saddown"),
			Wait(1),
			MessageBox{message="Sonic: ...", textSpeed=3},
			MessageBox{message="Sally: Hmmm."},
			Wait(1),
			MessageBox{message="Sonic: I knew it."},
			Wait(1),
			MessageBox{message="Sally: Sooonic."},
			Wait(1),
			MessageBox{message="Sonic: Yeah?"},
			MessageBox{message="Sally: I'll slow down for you."},
			Wait(1),
			Animate(scene.objectLookup.Sonic.sprite, "smileleft"),
			MessageBox{message="Sonic: ...{p60}even if I'm the slowest thing alive?"},
			MessageBox{message="Sally: I don't think you can get much slower than you already are."},
			Do(function()
				scene.objectLookup.Sonic.sprite:setAnimation("laugh2")
				scene.objectLookup.Sonic:run(BlockPlayer {
					Wait(0.2),
					Parallel {
						scene:fadeOut(0.2),
						AudioFade("music", 1, 0, 0.5),
					},
					Do(function()
						scene.objectLookup.Sally.sprite:setAnimation("thinking3")
						scene.objectLookup.B.hidden = false
						scene.objectLookup.R.hidden = false
						scene.objectLookup.Scratch.hidden = false
						scene.objectLookup.Grounder.hidden = false
						scene.objectLookup.Coconuts.hidden = false
						scene.objectLookup.Breezie.hidden = false
						scene.objectLookup.Breezie.sprite:setAnimation("idleup")
						scene.objectLookup.Breezie.x = scene.objectLookup.Sally.x
						scene.objectLookup.Breezie.y = scene.objectLookup.Sally.y + 64
						scene.objectLookup.Sonic.hidden = true
						scene.objectLookup.Sonic2.hidden = false
						scene.objectLookup.Cheetah.hidden = false
					end),
					Wait(1),
					scene:fadeIn(0.2),
					Wait(2),
					MessageBox{message="Sally: Nicole{p80}, switch to ultra low frequency bands and redirect distress signal downward{p80}, toward Lower Mobius."},
					MessageBox{message="Nicole: Working, Sally...", textSpeed=3, sfx="nicolebeep"},
					Wait(1),
					MessageBox{message="Nicole: .{p60}.{p80}.{p100} connection established."},
					PlayAudio("music", "youareready", 1, true, true),
					Animate(scene.objectLookup.Sally.sprite, "pose"),
					scene.objectLookup.Sally:hop(),
					MessageBox{message="Sally: YES!!"},
					Parallel {
						scene.objectLookup.Sonic2:hop(),
						scene.objectLookup.B:hop(),
						scene.objectLookup.R:hop(),
						scene.objectLookup.Scratch:hop(),
						scene.objectLookup.Grounder:hop(),
						scene.objectLookup.Breezie:hop(),
						scene.objectLookup.Coconuts:hop(),
					},
					Wait(1),
					Animate(scene.objectLookup.Sonic2.sprite, "pose"),
					MessageBox{message="Sonic: Way to go, Sal!!"},
					Animate(scene.objectLookup.Sonic2.sprite, "idleleftsmile"),
					scene.objectLookup.Coconuts:hop(),
					MessageBox{message="Coconuts: Whoah! {p80}They actually did it?!"},
					scene.objectLookup.Scratch:hop(),
					MessageBox{message="Scratch: Of course they did, dumb bot! {p80}Ba-HA! {p80}That's why she said 'YES'!"},
					scene.objectLookup.Grounder:hop(),
					MessageBox{message="Grounder: Duh{p80}, but that means they're actually leaving! {p80}I'm so sad!"},
					Wait(1),
					Animate(scene.objectLookup.Breezie.sprite, "crydown"),
					scene.objectLookup.Breezie:hop(),
					MessageBox{message="Breezie: Congratulations Sally{p80}, I knew you could do it!"},
					Wait(1),
					Animate(scene.objectLookup.Sally.sprite, "idledown"),
					MessageBox{message="Sally: Thanks Breezie! {p80}I couldn't have done it without you!"},
					Wait(1),
					Animate(scene.objectLookup.Sally.sprite, "idleright"),
					MessageBox{message="Sally: Actually... {p80}I couldn't have done it without any of you...", textSpeed=3},
					Wait(1),
					Animate(scene.objectLookup.B.sprite, "pose"),
					MessageBox{message="Sally: {h When we all work together, anything is possible}..."},
					Wait(2),
					AudioFade("music", 1, 0, 0.5),
					PlayAudio("sfx", "cheetabreathe", 1, true),
					Wait(1),
					Do(function() scene.objectLookup.Cheetah.sprite:setAnimation("hack") end),
					Parallel {
						Animate(scene.objectLookup.Sonic2.sprite, "worriedlookleft"),
						Animate(scene.objectLookup.B.sprite, "idledown"),
						Animate(scene.objectLookup.R.sprite, "idleleft"),
						Animate(scene.objectLookup.Sally.sprite, "idledown"),
						Animate(scene.objectLookup.Breezie.sprite, "idledown")
					},
					MessageBox{message="Sonic: Whoah... {p80}you hackin' up a fur ball or somethin', Cheeti?"},
					Wait(1),
					Animate(scene.objectLookup.Cheetah.sprite, "vomit"),
					Do(function()
						scene.objectLookup.PowerRing.hidden = false
						scene.objectLookup.PowerRing.x = scene.objectLookup.Cheetah.x + 160
						scene.objectLookup.PowerRing.y = scene.objectLookup.Cheetah.y + 15
					end),
					PlayAudio("sfx", "slice", 1, true),
					Parallel {
						Ease(scene.objectLookup.PowerRing, "x", function() return scene.objectLookup.PowerRing.x + 20 end, 3),
						Ease(scene.objectLookup.PowerRing, "y", function() return scene.objectLookup.PowerRing.y + 50 end, 4)
					},
					Ease(scene.objectLookup.PowerRing, "y", function() return scene.objectLookup.PowerRing.y - 2 end, 8),
					Ease(scene.objectLookup.PowerRing, "y", function() return scene.objectLookup.PowerRing.y + 2 end, 8),
					Animate(scene.objectLookup.PowerRing.sprite, "shimmer"),
					Animate(scene.objectLookup.PowerRing.sprite, "idle"),
					Do(function() scene.objectLookup.Cheetah.sprite:setAnimation("idleright") end),
					Wait(2),
					Parallel {
						Animate(scene.objectLookup.Sonic2.sprite, "shock"),
						scene.objectLookup.Sonic2:hop(),
						Animate(scene.objectLookup.Sally.sprite, "shock"),
						scene.objectLookup.Sally:hop(),
					},
					MessageBox{message="Sonic: Yo! {p60}That's a--"},
					Animate(scene.objectLookup.Sally.sprite, "thinking"),
					Parallel {
						Serial {
							Animate(scene.objectLookup.PowerRing.sprite, "shimmer"),
							Animate(scene.objectLookup.PowerRing.sprite, "idle")
						},
						MessageBox{message="Sally: A {h Power Ring}! {p80}How did Robotnik get his hands on one?..."}
					},
					Animate(scene.objectLookup.Sonic2.sprite, "crouch_wonder"),
					MessageBox{message="Sonic: So this is what was makin' him so fast!"},
					Wait(2),
					MessageBox{message="Sonic: You want me to have it?"},
					Do(function() scene.objectLookup.PowerRing.hidden = true end),
					Animate(scene.objectLookup.Sonic2.sprite, "use_ring"),
					PlayAudio("sfx", "usering", 1, true),
					MessageBox{message="Sonic: Whoaaahhh! {p60}Way past cool!!", textSpeed=3},
					Do(function()
						scene.objectLookup.Sonic2.hidden = true
						scene.objectLookup.Sonic3.hidden = false
					end),
					PlayAudio("music", "sonictheme2", 0.7, true),
					Animate(scene.objectLookup.Sonic3.sprite, "liftring"),
					Wait(1),
					Do(function()
						local powerring = scene.objectLookup.PowerRing
						powerring.hidden = false
						powerring.x = scene.objectLookup.Sonic3.x - powerring.sprite.w - 40
						powerring.y = scene.objectLookup.Sonic3.y - powerring.sprite.h - 12
					end),
					Animate(scene.objectLookup.Sonic3.sprite, "ring_chargerun1"),
					PlayAudio("sfx", "sonicrun", 1, true),
					Do(function() scene.objectLookup.Sonic3.sprite:setAnimation("ring_chargerun2") end),
					Wait(3),
					Do(function() scene.objectLookup.Sonic3.sprite:setAnimation("ring_runleft") end),
					Parallel {
						Do(function()
							local powerring = scene.objectLookup.PowerRing
							powerring.x = scene.objectLookup.Sonic3.x - powerring.sprite.w - 40
							powerring.y = scene.objectLookup.Sonic3.y - 32 + powerring.sprite.h
						end),
						Ease(scene.objectLookup.Sonic3, "x", function() return scene.objectLookup.Sonic3.x - 6*32 end, 6),
						Ease(scene.objectLookup.Sonic3, "y", function() return scene.objectLookup.Sonic3.y + 32 end, 8)
					},
					PlayAudio("sfx", "sonicrunturn", 1, true, false, nil, true),
					Do(function() scene.objectLookup.Sonic3.sprite:setAnimation("ring_runright") end),
					Parallel {
						Do(function()
							local powerring = scene.objectLookup.PowerRing
							powerring.x = scene.objectLookup.Sonic3.x + 90
							powerring.y = scene.objectLookup.Sonic3.y - 32 + powerring.sprite.h
						end),
						Ease(scene.objectLookup.Sonic3, "x", function() return scene.objectLookup.Sonic3.x + 10*32 end, 7)
					},
					Repeat(Serial {
						PlayAudio("sfx", "sonicrunturn", 1, true, false, nil, true),
						Do(function() scene.objectLookup.Sonic3.sprite:setAnimation("ring_runleft") end),
						Parallel {
							Do(function()
								local powerring = scene.objectLookup.PowerRing
								powerring.x = scene.objectLookup.Sonic3.x - powerring.sprite.w - 40
								powerring.y = scene.objectLookup.Sonic3.y - 32 + powerring.sprite.h
							end),
							Ease(scene.objectLookup.Sonic3, "x", function() return scene.objectLookup.Sonic3.x - 10*32 end, 7)
						},
						PlayAudio("sfx", "sonicrunturn", 1, true, false, nil, true),
						Do(function() scene.objectLookup.Sonic3.sprite:setAnimation("ring_runright") end),
						Parallel {
							Do(function()
								local powerring = scene.objectLookup.PowerRing
								powerring.x = scene.objectLookup.Sonic3.x + 90
								powerring.y = scene.objectLookup.Sonic3.y - 32 + powerring.sprite.h
							end),
							Ease(scene.objectLookup.Sonic3, "x", function() return scene.objectLookup.Sonic3.x + 10*32 end, 7)
						}
					}, 16),
					PlayAudio("sfx", "sonicrunturn", 1, true, false, nil, true),
					Do(function()
						scene.objectLookup.Sonic3.sprite:setAnimation("ring_runleft")
						scene.objectLookup.PowerRing.hidden = true
					end),
					Parallel {
						Ease(scene.objectLookup.Sonic3, "x", scene.objectLookup.Sonic3.x, 4),
						Ease(scene.objectLookup.Sonic3, "y", scene.objectLookup.Sonic3.y, 6)
					},
					Animate(scene.objectLookup.Sonic3.sprite, "victory"),
					scene.objectLookup.Sonic3:hop(),
					MessageBox{message="Sonic: Wahoo!! {p80}I'm back!!"},
					Wait(1),
					MessageBox{message="Sonic: Thanks, Cheeti."},
					Wait(2),
					Animate(scene.objectLookup.B.sprite, "idleup"),
					Animate(scene.objectLookup.Sonic3.sprite, "idleup"),
					MessageBox{message="B: So... {p80}will you all be coming with us to Lower Mobius?"},
					Animate(scene.objectLookup.Breezie.sprite, "idleright"),
					scene.objectLookup.Grounder:hop(),
					MessageBox{message="Grounder: Duh{p80}, who, us?"},
					Animate(scene.objectLookup.B.sprite, "pose"),
					MessageBox{message="B: Once Robotnik finds out that we've escaped, he is likely to do a security sweep of this entire area..."},
					PlayAudio("music", "sonictheend1", 1, true),
					Animate(scene.objectLookup.Breezie.sprite, "idleright"),
					MessageBox{message="Breezie: B-But we've lived here for so long...{p80}\nhe's never found us before."},
					MessageBox{message="Breezie: Maybe it's safer to just stay put."},
					Animate(scene.objectLookup.B.sprite, "idleleft"),
					MessageBox{message="B: I thought the same once... {p80}and I lost my family because of it."},
					Wait(1),
					MessageBox{message="Breezie: ...{p60}We'll think about it."},
					Animate(scene.objectLookup.B.sprite, "pose"),
					MessageBox{message="B: Since Sally's leaving her communication equipment\nwith you, the option to leave will be here...{p80}\nwhen you're ready."},
					PlayAudio("music", "sonictheend2", 1, true),
					Wait(25),
					Do(function()
						scene.sceneMgr:pushScene {class = "CreditsSplashScene", fadeOutSpeed=0.1,fadeInSpeed=0.3, enterDelay=4}
					end)
				})
			end),
		}
	elseif hint == "after_dream3" then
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
				
				scene.objectLookup.Breezie.hidden = true
				scene.objectLookup.Breezie:removeCollision()
				scene.objectLookup.Sally.hidden = true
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
