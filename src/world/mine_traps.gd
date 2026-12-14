class_name MineTraps
extends Node
## Lampwick Drift's mine traps and lamps (owner, Nov 20, F477; plan: docs/design/zone1-dungeons/02-lampwick-drift.md,
## models: tools/asset_forge/builds/dungeon_mine.py). A child of DungeonBuild ("MineTraps", the same path on every
## computer). DungeonBuild builds each thing (its own body) and hands it here; this moves it and judges it.
## Co-op: you ask -> the host decides -> everyone sees it. What has gone off is DungeonBuild's "broken" list (saved,
## sent to friends who join), so a sprung trap stays sprung; lit lamps are world_state.dungeon_lit.
##
##   lamp          an old mine lamp, unlit: E lights it (its flame shows and it gives light), for everyone.
##   cart          a cart held at the top of its lane by a rotten wedge: step into the lane and the wedge snaps, the
##                 cart rattles, then rolls down faster and faster and crashes into the stopper (it stays there).
##                 Hit by it: a rag doll tumble and CART_DAMAGE. (the wedge is its own "wedge" thing: it bursts.)
##                 The Quiet Barrows' rolling boulder is a cart too (prop "roll" = its radius: it turns as it rolls;
##                 "spaces" = the rooms its lane counts in; "hit" = how near its middle it hits you).
##   swing         the boulder on its chain swings along the plank walk (every computer off the same clock); hit by
##                 it: a rag doll tumble and SWING_DAMAGE. A bolt in its chain drops it for good.
##   jaws          bear jaws in the dust: a player stepping on them is bitten (JAWS_DAMAGE) and held JAWS_HOLD s;
##                 a friend can pry them open (E). Creatures don't set them off. A bolt or any hit springs them
##                 harmlessly (owner, Nov 20).
##   tripwire      a thin wire at ankle height: walk into it and the dart wall beside it fires a poison bolt across
##                 the tunnel. Jump over it, or cut it (hit it).
##   dart_wall     the wall with the hole (fired by its tripwire, or its floor plate).
##   spears        Old Pell's spear wall: its stakes stab out SPEAR_REACH m and pull back, over and over (every computer
##                 off the same clock; a wall's "phase" sets when). Out, they hurt whoever stands in front of it.
##                 With "wake" (Mossprop's ladder, F546) it sleeps until someone comes that near, then stabs on for good;
##                 with "climb" its stakes hit any part of you (you climb past it on a ladder).
##   push          Old Pell's push wall: step in front of it and, a moment later, its block slams out PUSH_OUT m and
##                 shoves you away from the wall (onto the rotten boards over the spike pit), then slides back in.
##                 Step in and jump back to set it off safely, then pass while it slides back.
##   lift          Old Pell's rope lift: E on it (riding it) sends it to the other end of its shaft; "lift_call" (the
##                 winch at the top, a lever at the bottom) calls it. Where it is: world_state.dungeon_lift (saved).
##   plate         Old Pell's cracked floor plate ("fires": true): step on it and the dart wall beside it fires. A bolt
##                 or a hit sets it off from afar (use it up: whoever stands in the dart's line is still hit).
##   flail         the Hammerfall spiked flail: a ball on a chain swept round its post; hit by it: a rag doll tumble.
##                 A bolt in its chain (or ball) stops it for good: the ball sags to the floor.
##   brazier       the Hammerfall tipping brazier: walk under it, it creaks and tips its coals in front of it (they burn
##                 BRAZIER_BURN s). A bolt tips it early.
##   topple        the Vigil's leaning brick wall (F980): walk past in front of it, it creaks, then falls flat across
##                 the corridor (TOPPLE_DAMAGE). It stays lying there: you walk over it. A bolt drops it early.
##   drop_bridge   the Hammerfall drop plank: stands on its hinge, held by a chain; a bolt drops it across the channel.
##   drop_deck     Cinderhold's dropping chain bridge (F988): step on its cracked plate (or shoot it, or hit it) and it
##                 creaks, then swings down on its hinge into the chasm, hangs, and is winched back up; then it rests a
##                 while (bait it, step back, wait for it to come up, run across). Never broken for good.
##   ash_fold      Cinderhold's Ash Stair, east half (F988, owner Dec 4: "folds into a slide"): iron steps on hinges.
##                 Step on them halfway up and they crunch, then fold flat: everyone on them slides to the bottom
##                 (ASH_DAMAGE). They fold back up after FOLD_HOLD s. The brick half beside them is safe. A bolt folds
##                 them early.
##   slag_roll     Cinderhold's Ash Stair (F1283, owner Dec 8, instead of the folding steps): every SLAG_PERIOD s (every
##                 computer off the same clock) a long slag drum drops out of the dark over the stair's top, thuds,
##                 and rolls down the whole stair faster and faster, then smashes at the bottom. It fills the stair's
##                 width: hide in a side niche, or jump it. Hit: SLAG_DAMAGE and a rag doll knock down the stair.
##   chest_spikes  the vault's spike floor: stand on it a moment (to open the chest) and the spikes slam up. Shoot the
##                 chest (or the floor) first: they slam up harmlessly and stay down.
##                 Brassgate's treasury chests (prop on_open): the spikes fire when you open the chest instead.
##   spike_pop     Shield Hall's Barracks Row floor (F1221): its spikes rattle up a finger, then slam up and sink back,
##                 over and over (every computer off the same clock; a floor's "phase" sets when). Up, they stab whoever
##                 (and whatever) stands on it. Wait for them to sink, then cross.

const CART_WAIT := 0.6        ## seconds of cracking and rattling after the wedge snaps, before the cart moves
const CART_ACCEL := 4.0       ## m/s² down the lane (it reaches about 9 m/s at the foot)
const CART_HIT := 1.0         ## m from the cart's middle that it hits you
const CART_DAMAGE := 40.0     ## armour doesn't help (owner, Nov 20: "they need some damage")
## Orrin's bell (owner, Dec 1, F1039: "start up high where you can't see it, roll down towards you, fall over properly at
## the end, then minable for copper"). A cart with prop "drop": it falls that far first, then rolls, slowing so it stops
## right at its path's end, and tips onto its shoulder. prop "ore": you mine the fallen bell for it.
const BELL_WAIT := 0.3        ## seconds of the beams cracking before it drops
const BELL_G := 9.8           ## it falls like a stone
const BELL_ROLL_V := 6.5      ## m/s as it lands and rolls off (it slows to a stop at the end)
const BELL_TIP := 17.5        ## degrees it tips over onto its shoulder (its waist touches the floor)
const BELL_TIP_TIME := 0.7
const BELL_TIP_PIVOT := Vector3(-0.804, 0.0, 0.0)  ## its lip's bottom edge, in the model (dungeon_orrin.py trap_roll_bell)
const BELL_HITS := 6          ## hits to mine the fallen bell away
const SWING_PERIOD := 3.2     ## seconds for a whole swing there and back (a 2.6 m chain)
const SWING_MAX := 60.0       ## degrees out each way
const SWING_PIVOT := Vector3(0.0, 3.5, 0.13)  ## the chain's top, in the model (dungeon_mine.py SWING_PIVOT)
const SWING_BALL := Vector3(0.0, 0.95, 0.13)  ## the boulder's middle at rest
const SWING_HIT := 0.95       ## m from the boulder's middle to your middle
const SWING_DAMAGE := 28.0
## Owner, Nov 20: it knocked him down, and as he got up beside it, it hit him again and again until he died. After a
## hit it leaves you alone this long (time to get up and step away).
const SWING_SPARE := 6.0
const SWING_DAZE := 2.0       ## a creature it hits is thrown back and dazed this long (no damage: owner, Nov 20)
## How far the shot boulder falls: right down onto the floor (its bottom sits 0.45 m up at rest, big one too). F1213
## (owner, Dec 8, Quiet Graves: "one of the balls stopped moving, and it just hangs in the air in the middle"): it fell
## 0.2 m and its stiff chain stayed straight up, so it looked frozen in mid-air. Now it lands and its chain flops over.
const SWING_DROP := 0.45
const JAWS_REACH := 0.6  ## (owner, Dec 1, F1010: "I barely stepped on them": was 0.33)
const JAWS_DAMAGE := 25.0     ## owner, Nov 20 (trap_bear_jaws.md)
const JAWS_HOLD := 3.5
const JAW_HINGE_Y := 0.04
const WIRE_REACH := 0.35      ## m either side of the wire that your feet touch it
const WIRE_HIGH := 0.45       ## feet higher than this above the wire's foot clear it (a jump)
const DART_DAMAGE := 18.0
const DART_POISON := 100.0    ## a full dose: one dart poisons you (owner, Nov 20; Ailments.FULL)
const CROSSBOW_DAMAGE := 30.0  ## Brassgate's guard-slot crossbow: a heavy bolt (F975); it poisons too (owner, Dec 1, F1021)
const DART_LINE := 0.6        ## m from the bolt's line that it hits you
const DART_HOLE := Vector3(0.12, 0.95, 0.15)  ## the hole, in the dart wall model
const PLATE_REACH := 0.55     ## m from the plate's middle that your feet press it
const PLATE_COOLDOWN := 8.0   ## F618: seconds before the dart plate and wall reload for another shot
const SPEAR_CYCLE := 2.6      ## seconds from one stab to the next
const SPEAR_OUT := 0.15       ## seconds to stab out
const SPEAR_HOLD := 0.35      ## seconds they stay out
const SPEAR_BACK := 0.5       ## seconds to pull back (then they wait in the wall: the time to go)
const SPEAR_REACH := 0.8      ## m the stakes stick out of the wall
const SPEAR_LONG := 0.9       ## trap_spear_wall_long's stakes reach this much further (Orrin, F1048: "a lot longer")
const SPEAR_DAMAGE := 22.0
const SPEAR_ROWS_AT := Vector2(0.5, 1.25)  ## m up the wall: the bottom of the lower stakes, the top of the upper ones
const SPEAR_DWARF := 1.35     ## m from a dwarf's feet to the top of the head (a climb wall's stakes hit any of it)
## Owner, Nov 20 (first play of Old Pell's): "pistons should ragdoll you ... move further and be quicker", no marks.
const PUSH_WAIT := 0.45       ## seconds from stepping in front of it to the slam (a click: jump back!). F1025 (owner, Dec 1:
## "I should still be able to run through"; was 0.15): running (5.2 m/s) is past before it slams, walking is not.
const PUSH_SLAM := 0.12
const PUSH_HOLD := 1.0
const PUSH_BACK := 2.0
const PUSH_REST := 1.0        ## seconds after it is back before it can fire again
const PUSH_OUT := 1.8         ## m the block slams out
const PUSH_THROW := 9.0       ## m/s: the rag doll tumble that throws you away from the wall (Dwarf.big_hit)
const PUSH_DAMAGE := 8.0
const PUSH_ZONE := Vector2(0.8, 1.6)  ## its trigger: this far either side of its middle, this far out in front
const LIFT_TIME := 6.0        ## seconds for the lift to go the whole way
const LIFT_RING := 2.14       ## the platform's iron ring, above its origin (the hoist rope's foot)
const LIFT_DRUM := 2.32       ## the winch drum's underside, above the winch's origin (the hoist rope's top)
const LIFT_DRUM_AXIS := Vector3(0.0, 2.45, 0.0)
const SPIKE_STAND := 0.35     ## seconds on the spike floor before it fires
const SPIKE_DEPTH := 0.62     ## the spikes wait this far down
const SPIKE_DAMAGE := 30.0
## F1221: Barracks Row's popping spike floor (spike_pop): one round every SPIKE_POP_CYCLE s.
const SPIKE_POP_CYCLE := 3.0
const SPIKE_POP_WARN := 0.6   ## seconds the tips rattle up a little first (the warning: step back!)
## The Shieldbearers' murder holes (F977 step 3, Dec 11): stand still under them and arrows rain down. The clue: square
## holes in the ceiling and old arrows on the floor. Keep moving through the Muster Door.
const MURDER_STILL := 0.6     ## seconds standing still under the holes before they fire
const MURDER_WAIT := 0.5      ## seconds of rattle (and dust) before the arrows drop: step out!
const MURDER_FALL := 0.2      ## seconds the arrows take to reach the floor
const MURDER_DROP := 3.3      ## m they fall (the ceiling face to the floor top)
const MURDER_REST := 3.0      ## seconds before they can fire again
const MURDER_DAMAGE := 25.0
const SPIKE_POP_PEEK := 0.2   ## how far up they rattle (of SPIKE_DEPTH: about 12 cm)
const SPIKE_POP_UP := 0.1     ## seconds to slam up
const SPIKE_POP_HOLD := 0.6   ## seconds they stay up
const SPIKE_POP_DOWN := 0.5   ## seconds to sink back (then the floor is safe: the time to cross)
const SPIKE_POP_DAMAGE := 22.0
## Everything that swings on a chain from its pivot (the Hammerfall Works, F984, adds the anvil and the pendulum blade;
## models: tools/asset_forge/builds/dungeon_forge_traps.py). A prop's "phase" (seconds) staggers a row of them.
## "half": a wide blade (it hits anywhere along its width, this far either side of its middle) instead of a ball.
const SWINGS := {
	"dungeon/trap_swing_boulder.glb": {pivot = SWING_PIVOT, ball = SWING_BALL, period = SWING_PERIOD, max = SWING_MAX,
		hit = SWING_HIT, damage = SWING_DAMAGE, drop = SWING_DROP, throw = 8.0, stone = true},
	# Brassgate's (owner, Dec 1, F1024: "a little bit bigger"): the stone 1.34 m across instead of 1 m (dungeon_mine.py
	# trap_swing_boulder_big, ball_r 0.67): its middle sits 0.17 m higher and it reaches 0.17 m further.
	"dungeon/trap_swing_boulder_big.glb": {pivot = SWING_PIVOT, ball = SWING_BALL + Vector3(0, 0.17, 0), period = SWING_PERIOD,
		max = SWING_MAX, hit = SWING_HIT + 0.17, damage = SWING_DAMAGE, drop = SWING_DROP, throw = 8.0, stone = true},
	"dungeon/trap_swing_anvil.glb": {pivot = Vector3(0, 3.85, 0), ball = Vector3(0, 1.0, 0), period = 3.4, max = 55.0,
		hit = 0.8, damage = 30.0, drop = 0.66, throw = 9.0, shoot = [Vector3(0, 2.75, 0), Vector3(0.3, 1.9, 0.3)]},
	# F1077: the same anvil hung 1 m to one side (its girder still reaches wall to wall).
	"dungeon/trap_swing_anvil_side.glb": {pivot = Vector3(0, 3.85, 0), ball = Vector3(0, 1.0, 0), period = 3.4, max = 55.0,
		hit = 0.8, damage = 30.0, drop = 0.66, throw = 9.0, shoot = [Vector3(0, 2.75, 0), Vector3(0.3, 1.9, 0.3)]},
	# F1092 (owner, Dec 2): the crescent now lies in its swing's plane, edge first: it hits round its middle (it was a
	# wide bar across the swing, "half" 0.8, that hit with its flat face).
	"dungeon/trap_pendulum_blade.glb": {pivot = Vector3(0, 5.35, 0), ball = Vector3(0, 0.85, 0), period = 4.2, max = 45.0,
		hit = 0.75, damage = 30.0, drop = 0.45, throw = 10.0, shoot = [Vector3(0, 3.1, 0), Vector3(0.3, 4.2, 0.3)]},
	# Emberdeep's swinging crucible (F982): brim-full of glowing metal, across the Crucible Bridge, out over the pit.
	# Shot, it drops onto the bridge (its bottom 0.78 m up: it lands flat).
	# F1249 (owner, Dec 8: "swing a little faster"): period 4.4 -> 3.6 s.
	"dungeon/trap_swing_crucible.glb": {pivot = Vector3(0, 5.35, 0), ball = Vector3(0, 1.15, 0), period = 3.6, max = 45.0,
		hit = 0.75, damage = 30.0, drop = 0.76, throw = 10.0, shoot = [Vector3(0, 3.7, 0), Vector3(0.3, 3.0, 0.3)]},
}
## The spiked flail (F984): its arm turns round the post, the spiked ball on its chain sweeps a ring round it.
const FLAIL_PERIOD := 2.4     ## seconds for one turn
const FLAIL_BALL := Vector3(2.6, 1.0, 0.0)  ## the ball's middle, in the model (dungeon_forge_traps.py FLAIL_R, FLAIL_Y)
const FLAIL_DRUM := Vector3(0.0, 2.08, 0.0)  ## where its arm meets the post (a shot chain: the arm sags from here)
const FLAIL_SAG := -17.0      ## degrees the shot flail sags (its ball rests on the floor)
const FLAIL_HIT := 1.0  ## F1261: was 0.85 (the ball pushed you aside before it counted as a hit: "they don't hurt at all")
const FLAIL_DAMAGE := 15.0  ## F1261 (owner, Dec 8): a hit = a little damage + 1 stack of poison (its spikes), a short shove
const FLAIL_SHOVE := 6.0  ## m/s a hit shoves you (F1261: no more flinging you around like a rag doll and getting stuck)
const FLAIL_SPARE := 3.0
const FLAIL_THROW := 11.0  ## m/s sideways a hit throws you (F1082: far, maybe into the Belt Walk's spike pits)
const FLAIL_POST_HIT := 0.75  ## m from the post's middle: its spiked collars (F1082: no safe spot by the post)
const FLAIL_POST_DAMAGE := 15.0
## The tipping brazier (F984): walk under it and it creaks, then tips its burning coals onto the floor in front of it.
const BRAZIER_PIN := Vector3(0.0, 3.0, 0.0)  ## the pins it tips on (dungeon_forge_traps.py BRAZIER_PIN)
const BRAZIER_NEAR := 1.8     ## m (sideways) from under the bowl that you set it off
const BRAZIER_WAIT := 0.6     ## seconds of creaking before it tips (step back!)
const BRAZIER_TIP := 100.0    ## degrees it tips
const BRAZIER_SPILL := Vector3(0.0, 0.0, 0.55)  ## the middle of the spilled coals, in the model
const BRAZIER_SPILL_R := 1.3
const BRAZIER_BURN := 10.0    ## seconds the spilled coals burn
const BRAZIER_DAMAGE := 8.0   ## each second you stand in them (and they set you burning)
## Emberdeep's braziers (F1054, owner Dec 2: "tip a lot faster, go back to their place, the embers cover a much bigger
## area and stay hot"): a prop's "wait" (its creak), "spread" (how much wider its coals land) and "hot" (the coals
## never cool while you are in the dungeon; the bowl swings back up onto its pins after spilling).
const BRAZIER_TIP_TIME := 0.5 ## seconds the bowl takes to tip (a "hot" one: BRAZIER_TIP_FAST)
const BRAZIER_TIP_FAST := 0.2
const BRAZIER_BACK := 1.6     ## a "hot" one: seconds after spilling before it swings back up (it takes 1.2 s)


## F1098 (owner, Dec 2, Hammerfall 2nd round: "the bowl goes back to its place, the embers' area a lot larger, they
## stay until you leave the dungeon"): F1054's quick, hot, swing-back bowl is now every bowl's way (it was Emberdeep's
## only), and the coals land at least BRAZIER_SPREAD_MIN x wider.
const BRAZIER_SPREAD_MIN := 2.5


static func brazier_wait(th: Dictionary) -> float:
	return float((th.get("prop", {}) as Dictionary).get("wait", 0.3))


static func brazier_spread(th: Dictionary) -> float:
	return maxf(BRAZIER_SPREAD_MIN, float((th.get("prop", {}) as Dictionary).get("spread", 1.0)))


static func brazier_hot(th: Dictionary) -> bool:
	return bool((th.get("prop", {}) as Dictionary).get("hot", true))
## The Vigil's toppling wall (F980): a cracked brick wall leaning out over the Cells Way. Step in front of it and it
## creaks and sheds dust for TOPPLE_WAIT s, then falls flat across the corridor round its bottom front edge.
const TOPPLE_PIN := Vector3(0.0, 0.0, 0.143)  ## its hinge, in the model (dungeon_orrin.py TOPPLE_FRONT)
const TOPPLE_LEAN := 7.0      ## degrees it already leans out (dungeon_orrin.py TOPPLE_LEAN)
const TOPPLE_NEAR := Vector2(1.3, 2.6)  ## you set it off: this far to its side (x), and out in front (z)
const TOPPLE_WAIT := 0.6      ## seconds of creaking before it goes (run!) (F1043, owner Dec 2: "a lot faster": was 0.9)
const TOPPLE_FALL := 0.28     ## seconds to fall (F1043: was 0.6)
const TOPPLE_ZONE := Vector2(1.1, 3.7)  ## where it lands on you: x to each side, out to z (it is 3.5 m tall)
const TOPPLE_DAMAGE := 35.0
const TOPPLE_LIFT := 0.265    ## it lies on the floor (0.25 thick) with 1.5 cm to spare: no shimmer
## The Molten Hall's drop plank (F984): a long plank stands on its hinge, held up by a chain; shoot the chain and it
## falls across the channel as a bridge.
const PLANK_LEAN := 8.0       ## degrees it leans back from upright (dungeon_forge_traps.py PLANK_LEAN)
const PLANK_FALL := 0.8       ## seconds to fall
## The Hammerfall Works' great press (F984 step 3, owner Nov 30: "bait it", the only way across the Press Hall): it hangs
## still and hisses. Step on a bait plate (or under it) and it creaks, then slams; it climbs back slowly, and that is
## when you run under. Whatever stands under it when it lands is squashed (skeletons chasing you too).
const PRESS_DROP := 2.2       ## m the platen falls (dungeon_press.py PRESS_DROP)
const PRESS_HALF := 1.5       ## the platen's half width
const PRESS_PLATE_Z := 2.45   ## the bait plates' middles, in front and behind
const PRESS_WAIT := 0.7       ## the creak before it falls (jump back!)
const PRESS_SLAM := 0.35
const PRESS_HOLD := 1.0
const PRESS_RISE := 4.0       ## the slow climb back: your time to run under
const PRESS_REST := 1.5       ## after it is up, before it can fall again
const PRESS_TURNS := 2.0      ## turns of the screw for the whole drop
## Cinderhold's dropping chain bridge (F988), in the model's own metres (builds/dungeon_cinderhold_traps.py).
const DECK_WAIT := 0.6        ## the creak and the chains' clink before it drops (step back!)
const DECK_FALL := 0.35
const DECK_HOLD := 2.5        ## hanging down into the chasm
const DECK_RISE := 3.0        ## winched back up
const DECK_REST := 3.0        ## up again, before it can drop again: your time to run across
const DECK_ANGLE := 85.0      ## degrees it swings down
const DECK_PIVOT := Vector3(0, 0.24, 0)   ## its hinge line (its back top edge)
const DECK_PLATE_Z := 2.9     ## the cracked plate: from here to its front end (z 3.98)
const DECK_TOPS := [Vector3(-1.8, 2.57, -0.24), Vector3(1.8, 2.57, -0.24)]   ## the chains' tops (the posts' pulleys)
const FOLD_WAIT := 0.35       ## the crunch before the steps fold
const FOLD_TIME := 0.2        ## folding flat
const FOLD_HOLD := 4.0        ## lying flat: a slide
const FOLD_RISE := 1.5        ## folding back up
const FOLD_REST := 2.0        ## up again, before they can fold again
const FOLD_STEPS := 20        ## its parts "tread_00".."tread_19": step i's top at 0.5 (i + 1), its hinge at z 4.5 - 0.5 i
const FOLD_HALF_W := 0.84     ## half its width
const ASH_DAMAGE := 6
const SLAG_PERIOD := 10.0     ## a slag drum comes this often (prop "period")
const SLAG_G := 14.0          ## m/s² it falls out of the dark
const SLAG_ACCEL := 3.5       ## m/s² down the stair (about 12 m/s at the foot)
const SLAG_V0 := 1.2          ## m/s as it starts rolling, after its thud
const SLAG_DAMAGE := 25.0
const SLAG_HALF := 1.8        ## m along its length (and a little more) that it hits you
const SLAG_REACH := 0.85      ## m from its middle line that it hits you
const DECK_EYES := [Vector3(-1.8, 0.29, 3.85), Vector3(1.8, 0.29, 3.85)]     ## and their ends (the deck's front eyes)
var db: DungeonBuild
var _murder_still := {}  ## host: "holes id:peer" -> [last feet position, seconds standing still under them]
var _plate_cooling := {}  ## F618: host: plate/dart id -> unix time when it rearmed
var _rumble := {}  ## cart/boulder id -> its rolling sound (faded out when it lands)
var _cart_hit := {}   ## host: "cart id:peer" -> true (a cart hits you once)
var _swing_hit := {}  ## host: peer -> _clock when a boulder last hit them
var _swing_mon := {}  ## host: trap key -> creature uid -> last knock time
var _held := {}       ## host: jaws id -> {peer, until}
var _on_spikes := {}  ## host: spike floor id -> seconds someone has stood on it
var _spear_hit := {}  ## host: "wall id:peer" -> the stab that last hurt them (one hit per stab)
var _push_hit := {}   ## "wall id:peer" -> the push that last hit them (one shove per push)
var _flail_hit := {}  ## host: "flail id:peer" (or "id:m<uid>") -> _clock when its ball last hit them
var _burn_hit := {}   ## host: "brazier id:peer" -> _clock when its coals last burnt them
var _topple_hit := {} ## host: "topple id:peer" -> true (the wall lands on you once)
var _clock := 0.0


static func kind_of(p: Dictionary) -> String:
	match String(p.model):
		"dungeon/mine_lamp.glb":
			return "lamp"
		"dungeon/trap_cart.glb", "dungeon/trap_roll_boulder.glb", "dungeon/trap_roll_bell.glb", "dungeon/trap_roll_anvil.glb":
			return "cart" if p.has("path") else ""
		"dungeon/rail_wedge.glb", "dungeon/beam_old.glb":  # (the beams under Orrin's bell, F1039)
			return "wedge" if String(p.get("role", "")) == "trap" else ""
		"dungeon/trap_swing_boulder.glb", "dungeon/trap_swing_boulder_big.glb", "dungeon/trap_swing_anvil.glb", "dungeon/trap_swing_anvil_side.glb", "dungeon/trap_pendulum_blade.glb", \
				"dungeon/trap_swing_crucible.glb":
			return "swing"
		"dungeon/trap_spiked_flail.glb":
			return "flail"
		"dungeon/trap_tipping_brazier.glb", "dungeon/trap_tipping_brazier_low.glb":
			return "brazier"
		"dungeon/trap_plank_drop.glb":
			return "drop_bridge"
		"dungeon/trap_topple_wall.glb":
			return "topple"
		"dungeon/trap_bear_jaws.glb":
			return "jaws"
		"dungeon/tripwire.glb", "dungeon/tripwire_iron.glb":
			return "tripwire"
		"dungeon/trap_tripwire_wall.glb", "dungeon/trap_tripwire_wall_stone.glb", "dungeon/trap_crossbow_wall_stone.glb":
			return "dart_wall"
		"dungeon/trap_chest_spikes.glb", "dungeon/trap_chest_spikes_stone.glb", "dungeon/trap_chest_spikes_brick.glb":
			return "chest_spikes"
		"dungeon/trap_spear_wall.glb", "dungeon/trap_spear_wall_long.glb", "dungeon/trap_spear_wall_stone.glb":
			return "spears"
		"dungeon/trap_floor_spikes_stone.glb":
			return "spike_pop"
		"dungeon/trap_push_wall.glb", "dungeon/trap_push_wall_stone.glb", "dungeon/trap_push_wall_brick.glb":
			return "push"
		"dungeon/trap_press.glb":
			return "press"
		"dungeon/trap_chain_drop.glb":
			return "drop_deck"
		"dungeon/trap_ash_fold.glb":
			return "ash_fold"
		"dungeon/trap_slag_barrel.glb":
			return "slag_roll" if p.has("path") else ""   # (the ones without a path are only lying about)
		"dungeon/lift_platform.glb":
			return "lift" if p.has("travel") else ""
		"dungeon/lift_winch.glb", "dungeon/lever.glb", "dungeon/lever_iron.glb":
			return "lift_call" if p.has("calls") else ""  # (the other levers open gates: DungeonBuild)
		"dungeon/trap_murder_holes.glb":
			return "murder"
		"dungeon/trap_dart_plate.glb":
			return "plate" if p.get("fires", false) else ""  # (Mossgate's plates are only for show)
		"dungeon/rope_slide.glb":
			return "slide"
	return ""


## Kinds whose body melee hits do nothing to (the tripwire can be cut; bolts are handled in on_hit).
const NO_MELEE := ["lamp", "cart", "wedge", "swing", "dart_wall", "chest_spikes", "slide", "flail", "brazier", "drop_bridge",
	"topple", "press", "drop_deck", "ash_fold", "spike_pop", "slag_roll", "murder"]
## Mossprop Workings' rope slide (owner, Nov 21: "a way to get down that rope back to the first level"), in the
## model's own metres: where you grab the rope at the top post, and where you let go before the bottom post.
const SLIDE_GRAB := Vector3(0, 1.85, 0.55)
const SLIDE_DROP := Vector3(0, -10.24 + 1.6, 18.873 - 1.2)


func _ready() -> void:
	name = "MineTraps"


# ================================================================== building (everyone)

## DungeonBuild just built thing `id`: find its moving parts and set its starting pose.
func setup(id: int) -> void:
	var th: Dictionary = db.things[id]
	var inst: Node3D = th.inst
	match String(th.kind):
		"lamp":
			th.flame = inst.find_child("flame", true, false)
			th.lantern = inst.find_child("lantern", true, false)
			if th.flame:
				(th.flame as Node3D).visible = false
		"cart":
			var pts: Array = []
			for q in th.prop.path:
				pts.append(DungeonMap.to_world(th.d, Vector3(q[0], q[1], q[2])))
			th.path = pts
			var total := 0.0
			for i in range(1, pts.size()):
				total += (pts[i] as Vector3).distance_to(pts[i - 1])
			th.length = total
			th.wheels = inst.find_children("wheel*", "MeshInstance3D", true, false)
			th.wheel_rest = th.wheels.map(func(w): return (w as Node3D).transform)
			th.run_t = -1.0
			th.roll = float(th.prop.get("roll", 0.0))  # (a boulder: it turns round its middle as it goes)
			th.hit = float(th.prop.get("hit", CART_HIT))
			th.drop = float(th.prop.get("drop", 0.0))  # (Orrin's bell: it falls this far first)
			th.tip = 0.0
			th.stopped = false
			var lane: Array = th.prop.lane
			th.lane = Rect2(Vector2(lane[0], lane[1]), Vector2(float(lane[2]) - float(lane[0]), float(lane[3]) - float(lane[1])))
		"swing":
			th.swing = inst.find_child("swing", true, false)
			if th.swing:
				th.swing_rest = (th.swing as Node3D).transform
			th.last_sign = 0.0
			th.sw = SWINGS[String(th.model)]
			if (th.prop as Dictionary).has("max"):  # F1077: a prop can swing less far than its model's usual (a narrow tunnel)
				th.sw = (th.sw as Dictionary).duplicate()
				th.sw.max = float(th.prop.max)
			if (th.prop as Dictionary).has("period"):  # F1258/F1272: a prop can swing faster than its model's usual
				th.sw = (th.sw as Dictionary).duplicate()
				th.sw.period = float(th.prop.period)
			th.phase = float(th.prop.get("phase", 0.0))
			if th.swing and (th.sw as Dictionary).has("shoot"):  # its chain, swinging with it, can be shot
				_shoot_box(th.swing as Node3D, id, th.sw.shoot[0], th.sw.shoot[1])
		"flail":
			th.spin = inst.find_child("spin", true, false)
			th.phase = float(th.prop.get("phase", 0.0))
			if th.spin:
				th.spin_rest = (th.spin as Node3D).transform
				_shoot_box(th.spin as Node3D, id, Vector3(1.75, 1.45, 0.0), Vector3(2.4, 1.6, 0.7))  # its chain and ball
		"brazier":
			th.bowl = inst.find_child("bowl", true, false)
			th.catch = inst.find_child("catch", true, false)
			th.embers = inst.find_child("embers", true, false)
			if th.bowl:
				th.bowl_rest = (th.bowl as Node3D).transform
			if th.embers:
				(th.embers as Node3D).visible = false
			th.tip_at = -1.0
			th.burn_until = -1.0
		"topple":
			th.tip_at = -1.0
			th.fell_at = -1.0
			# its own body (the static one has none: NO_BODY), leaning with it and falling with it
			var lean := Basis(Vector3.RIGHT, deg_to_rad(TOPPLE_LEAN))
			var tbody := AnimatableBody3D.new()
			tbody.sync_to_physics = false
			tbody.collision_layer = World.TERRAIN_LAYER
			tbody.collision_mask = 0
			tbody.set_meta("dungeon_thing", id)
			tbody.transform = Transform3D(lean, TOPPLE_PIN - lean * TOPPLE_PIN)
			var tcs := CollisionShape3D.new()
			var tsh := BoxShape3D.new()
			tsh.size = Vector3(1.96, 3.45, 0.28)
			tcs.shape = tsh
			tcs.position = Vector3(0.0, 1.73, 0.0)
			tbody.add_child(tcs)
			inst.add_child(tbody)
		"drop_bridge":
			th.plank = inst.find_child("plank", true, false)
			if th.plank:
				th.plank_rest = (th.plank as Node3D).transform
				# the plank's own body, standing now, lying across the channel once it falls (it moves with the plank)
				var body := AnimatableBody3D.new()
				body.sync_to_physics = false
				body.collision_layer = World.TERRAIN_LAYER
				body.collision_mask = 0
				body.set_meta("dungeon_thing", id)
				body.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-(90.0 + PLANK_LEAN))), Vector3.ZERO)
				var cs := CollisionShape3D.new()
				var sh := BoxShape3D.new()
				sh.size = Vector3(2.0, 0.2, 4.4)
				cs.shape = sh
				cs.position = Vector3(0.0, 0.04, 2.2)
				body.add_child(cs)
				(th.plank as Node3D).add_child(body)
		"jaws":
			th.jaws = [inst.find_child("jaw_l", true, false), inst.find_child("jaw_r", true, false)]
			th.jaw_rest = (th.jaws as Array).map(func(j): return (j as Node3D).transform if j else Transform3D())
			th.plate = inst.find_child("plate", true, false)
		"dart_wall":
			th.bolt = inst.find_child("bolt", true, false)
		"murder":
			th.volley = inst.find_child("volley", true, false)
			th.fire_t = -100.0
			th.vol = 0
			if th.volley:
				th.volley_rest = (th.volley as Node3D).transform
		"spears":
			th.spears = inst.find_child("spears", true, false)
			if th.spears:
				th.spear_rest = (th.spears as Node3D).transform
		"push":
			th.block = inst.find_child("block", true, false)
			th.push_t = -100.0
			th.pushes = 0
			if th.block:
				th.block_rest = (th.block as Node3D).transform
				_moving_box(th.block as MeshInstance3D, id)
		"press":
			th.platen = inst.find_child("platen", true, false)
			th.screw = inst.find_child("screw", true, false)
			th.press_t = -100.0
			th.presses = 0
			th.hiss_t = 0.0
			if th.screw:
				th.screw_rest = (th.screw as Node3D).transform
			if th.platen:
				th.platen_rest = (th.platen as Node3D).transform
				_moving_box(th.platen as MeshInstance3D, id)
		"drop_deck":
			th.deck = inst.find_child("deck", true, false)
			th.chains = [inst.find_child("chain_l", true, false), inst.find_child("chain_r", true, false)]
			th.chain_rest = (th.chains as Array).map(func(c): return (c as Node3D).transform if c else Transform3D())
			th.deck_t = -100.0
			th.drops = 0
			if th.deck:
				th.deck_rest = (th.deck as Node3D).transform
				var dbody := AnimatableBody3D.new()  # (the deck you walk on, moving with it)
				dbody.sync_to_physics = false
				dbody.collision_layer = World.TERRAIN_LAYER
				dbody.collision_mask = 0
				dbody.set_meta("dungeon_thing", id)
				var to_deck := Transform3D()  # (the deck part's own origin is its middle: the body sits in the model's metres)
				var up: Node = th.deck
				while up != null and up != inst:
					to_deck = (up as Node3D).transform * to_deck
					up = up.get_parent()
				dbody.transform = to_deck.affine_inverse()
				var dcs := CollisionShape3D.new()
				var dsh := BoxShape3D.new()
				dsh.size = Vector3(3.96, 0.24, 3.98)
				dcs.shape = dsh
				dcs.position = Vector3(0.0, 0.12, 1.99)
				dbody.add_child(dcs)
				(th.deck as Node3D).add_child(dbody)
		"ash_fold":
			th.treads = []
			th.tread_rest = []
			for i in FOLD_STEPS:
				var tr := inst.find_child("tread_%02d" % i, true, false) as Node3D
				th.treads.append(tr)
				th.tread_rest.append(tr.transform if tr else Transform3D())
			th.fold_t = -100.0
			th.folds = 0
			th.slid = {}
		"slag_roll":
			var pts: Array = []
			for q in th.prop.path:
				pts.append(DungeonMap.to_world(th.d, Vector3(q[0], q[1], q[2])))
			th.path = pts
			var total := 0.0
			for i in range(1, pts.size()):
				total += (pts[i] as Vector3).distance_to(pts[i - 1])
			th.length = total
			th.drop = (pts[0] as Vector3).distance_to(pts[1])   # (its first leg falls straight down)
			th.roll = float(th.prop.get("roll", 0.435))
			th.cyc = -1
			th.stage = 0
			(th.node as CollisionObject3D).collision_layer = 0   # (nothing to bump: it hits you instead)
			(th.inst as Node3D).visible = false
		"lift":
			th.rest = inst.transform
			th.rope = inst.find_child("rope", true, false) as MeshInstance3D
			if th.rope:
				th.rope_rest = th.rope.transform
			var body := AnimatableBody3D.new()  # (the deck and its railings, moving with the platform: you ride it)
			body.sync_to_physics = false
			body.collision_layer = World.TERRAIN_LAYER
			body.collision_mask = 0
			body.set_meta("dungeon_thing", id)
			for bx in [[Vector3(0, 0.1, 0), Vector3(1.5, 0.2, 1.5)], [Vector3(0, 0.7, -0.69), Vector3(1.5, 1.0, 0.08)],
					[Vector3(-0.69, 0.7, 0), Vector3(0.08, 1.0, 1.5)], [Vector3(0.69, 0.7, 0), Vector3(0.08, 1.0, 1.5)]]:
				var cs := CollisionShape3D.new()
				var sh := BoxShape3D.new()
				sh.size = bx[1]
				cs.shape = sh
				cs.position = bx[0]
				body.add_child(cs)
			inst.add_child(body)
		"lift_call":
			th.drum = inst.find_child("drum", true, false)
			if th.drum:
				th.drum_rest = (th.drum as Node3D).transform
		"chest_spikes":
			th.spikes = inst.find_child("spikes", true, false)
			if th.spikes:
				th.spike_rest = (th.spikes as Node3D).transform
				(th.spikes as Node3D).position.y -= SPIKE_DEPTH
		"spike_pop":
			th.spikes = inst.find_child("spikes", true, false)
			if th.spikes:
				th.spike_rest = (th.spikes as Node3D).transform
				(th.spikes as Node3D).position.y -= SPIKE_DEPTH


## A spent trap as it stays (on loading a world, or a friend joining): the cart at the stopper, the jaws shut, the
## boulder fallen, the bolt gone. Returns true if it is one of ours (DungeonBuild then doesn't hide it).
func show_spent(id: int) -> bool:
	var th: Dictionary = db.things[id]
	match String(th.kind):
		"cart":
			th.gone = true
			th.run_t = -1.0
			th.landed = true
			th.stopped = true
			th.tip = 1.0 if float(th.get("drop", 0.0)) > 0.0 else 0.0  # (the bell lies fallen over)
			_place_cart(th, float(th.length))
			if th.prop.has("ore") and not bell_left(id):  # (mined away)
				_bell_gone(th)
		"jaws":
			th.gone = true
			_shut_jaws(th, 1.0)
		"swing":
			th.gone = true
			_drop_swing(th, 1.0)
		"flail":
			th.gone = true
			_stop_flail(th, 1.0)
		"brazier":
			th.gone = true
			_tip_brazier(th, 1.0)
		"topple":
			th.gone = true
			_topple_pose(th, 1.0)
		"drop_bridge":
			th.gone = true
			_drop_plank(th, 1.0)
		"dart_wall":
			th.gone = true
			if th.get("bolt"):
				(th.bolt as Node3D).visible = false
		"chest_spikes":
			th.gone = true
		"plate":
			th.gone = true
			(th.inst as Node3D).position.y -= 0.03
		"lamp":
			return true
		_:
			return false
	return true


# ================================================================== everyone, every frame

const MOVERS := ["cart", "swing", "flail", "lamp", "spears", "push", "press", "lift", "drop_deck", "ash_fold", "spike_pop",
	"slag_roll", "murder"]  ## the kinds step() moves
## F1320 (Dec 11): the traps whose pose comes only from the clock (the same on every computer) stand still while no
## dwarf is this close: with every dungeon's 25 swings, 20 spear walls and 7 flails moving and checking every creature
## each physics step, the traps cost 2-3 ms a step wherever you were. Walk up and they jump straight to the right pose.
const CLOCK_MOVERS := ["swing", "flail", "spears", "spike_pop"]
const STILL_FAR := 50.0
var _ids: Array = []
var _ids_of := -1
const HOST_TRIGGERS := ["brazier", "topple", "cart", "jaws", "murder", "plate", "tripwire",
	"push", "ash_fold", "drop_deck", "press", "chest_spikes"]
var _host_ids: Array[int] = []
var _press_ids: Array[int] = []
var _spike_ids: Array[int] = []
var _dart_ids: Array[int] = []


## The builder appends props. Breaking one changes its state, never its kind
## or id. Queries can run before the first physics step or between builds.
func _ensure_ids() -> void:
	if _ids_of == db.things.size():
		return
	_ids_of = db.things.size()
	_ids.clear()
	_host_ids.clear()
	_press_ids.clear()
	_spike_ids.clear()
	_dart_ids.clear()
	for id in db.things:
		var kind := String(db.things[id].kind)
		if kind in MOVERS:
			_ids.append(id)
		if kind in HOST_TRIGGERS:
			_host_ids.append(id)
		match kind:
			"press":
				_press_ids.append(id)
			"chest_spikes":
				_spike_ids.append(id)
			"dart_wall":
				_dart_ids.append(id)


func step(delta: float) -> void:
	_clock += delta
	var now := Time.get_unix_time_from_system()
	var auth := GameAuthority.instance
	_ensure_ids()
	var dwarves: Array[Vector3] = []
	if auth != null:
		for pid in auth.players:
			var who: Node3D = auth.players[pid].node
			if who != null and who.is_inside_tree():
				dwarves.append(who.global_position)
	for id in _ids:
		var th: Dictionary = db.things[id]
		if not dwarves.is_empty() and String(th.kind) in CLOCK_MOVERS and not _near_any(th.centre, dwarves):
			continue
		match String(th.kind):
			"cart":
				if float(th.run_t) >= 0.0:
					_run_cart(id, th, delta, auth)
			"swing":
				if not th.get("gone", false):
					_move_swing(th, now, auth)
			"flail":
				if not th.get("gone", false):
					_move_flail(id, th, now, auth)
				_spiked_post(id, th, auth)
			"lamp":
				if not th.get("lit", false) and lit(id):
					_light(th, false)
			"spears":
				_move_spears(id, th, now, auth)
			"spike_pop":
				_pop_spikes(id, th, now, auth)
			"murder":
				_move_murder(id, th, auth)
			"push":
				_move_push(id, th, auth)
			"press":
				_move_press(id, th, auth)
			"drop_deck":
				_move_deck(th)
			"ash_fold":
				_move_ash_fold(th)
			"slag_roll":
				_move_slag_roll(id, th, now, auth)
			"lift":
				_move_lift(id, th, now)


static func _near_any(at: Vector3, dwarves: Array[Vector3]) -> bool:
	for p in dwarves:
		if p.distance_squared_to(at) < STILL_FAR * STILL_FAR:
			return true
	return false


# ------------------------------------------------------------------ lamps

func lit(id: int) -> bool:
	var auth := GameAuthority.instance
	return auth != null and id in auth.world_state.get("dungeon_lit", [])


func _light(th: Dictionary, with_sound: bool) -> void:
	th.lit = true
	if th.get("flame"):
		(th.flame as Node3D).visible = true
	var at: Vector3 = (th.lantern as Node3D).global_position if th.get("lantern") else (th.centre as Vector3)
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.7, 0.4)
	o.light_energy = 1.5
	o.omni_range = 8.0
	GraphicsSettings.cheap_light(o, 30.0)  # (F417, Dec 3: off smoothly when far away; no shadow)
	db.add_child(o)
	o.global_position = at
	Darkness.mark(o)  # (it counts as light: you heal by it)
	th.light = o
	if with_sound:
		Sfx.play("clink", at, -4.0, 1.4)
		Fx.burst(db.get_parent(), at, Color(1.0, 0.75, 0.35), 8, 1.0)


@rpc("authority", "call_local", "reliable")
func _ev_lamp(id: int) -> void:
	var auth := GameAuthority.instance
	if auth and not auth.is_host():
		var list: Array = auth.world_state.get("dungeon_lit", []).duplicate()
		if not id in list:
			list.append(id)
		auth.world_state["dungeon_lit"] = list
	var th: Dictionary = db.things.get(id, {})
	if not th.is_empty() and not th.get("lit", false):
		_light(th, true)


# ------------------------------------------------------------------ carts

## Where a cart is `s` metres along its run (and its turn: front down the lane), in the world.
func cart_xform(th: Dictionary, s: float) -> Transform3D:
	var pts: Array = th.path
	var left := s
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var seg := a.distance_to(b)
		if left <= seg or i == pts.size() - 1:
			var dir := (b - a).normalized()
			var face := dir
			if absf(dir.y) > 0.9:  # (falling straight down, the bell: it faces the way it will roll)
				face = _flat_dir(pts, i)
			var basis := Basis.looking_at(-face, Vector3.UP)  # (its +z, the front, down the lane)
			return Transform3D(basis, a + dir * minf(left, seg))
		left -= seg
	return th.xform


## The first sideways way along a path from segment i on (or back before it).
static func _flat_dir(pts: Array, i: int) -> Vector3:
	for k in range(i, pts.size()) + range(i - 1, 0, -1):
		var v: Vector3 = (pts[k] as Vector3) - (pts[k - 1] as Vector3)
		v.y = 0.0
		if v.length() > 0.01:
			return v.normalized()
	return Vector3.BACK


func _place_cart(th: Dictionary, s: float) -> void:
	var t := cart_xform(th, s)
	(th.node as Node3D).transform = t * (th.xform as Transform3D).affine_inverse()  # (its body and model move together)
	th.pos = t.origin
	var wheels: Array = th.get("wheels", [])
	for k in wheels.size():
		var w := wheels[k] as Node3D
		var rest: Transform3D = th.wheel_rest[k]
		w.transform = Transform3D(rest.basis * Basis(Vector3.RIGHT, s / 0.15), rest.origin)
	var r := float(th.get("roll", 0.0))
	if r > 0.0 and th.get("inst") is Node3D:  # the boulder turns round its own middle (r up from its bottom)
		var c := Vector3(0.0, r, 0.0)
		var drop := float(th.get("drop", 0.0))
		var turn := Transform3D(Basis(Vector3.RIGHT, maxf(0.0, s - drop) / r), Vector3.ZERO).translated_local(-c).translated(c)
		var f := float(th.get("tip", 0.0))
		if f > 0.0:  # (the bell falls over at the end: its crown end goes down, round its lip's bottom edge)
			var tip := Transform3D(Basis(Vector3.BACK, -deg_to_rad(BELL_TIP) * f), Vector3.ZERO)
			turn = tip.translated_local(-BELL_TIP_PIVOT).translated(BELL_TIP_PIVOT) * turn
		(th.inst as Node3D).transform = (th.xform as Transform3D) * turn


## How far a cart has gone `t` seconds after its wedge snapped.
static func cart_distance(t: float) -> float:
	var go := maxf(0.0, t - CART_WAIT)
	return 0.5 * CART_ACCEL * go * go


## A cart's way along its run and its speed (x, y), `t` seconds after its wedge snapped. The bell (prop "drop") first
## falls, then rolls off at BELL_ROLL_V, slowing evenly so it stops right at the end.
static func cart_motion(th: Dictionary, t: float) -> Vector2:
	var drop := float(th.get("drop", 0.0))
	if drop <= 0.0:
		return Vector2(minf(cart_distance(t), float(th.length)), CART_ACCEL * maxf(0.0, t - CART_WAIT))
	var go := maxf(0.0, t - BELL_WAIT)
	var fall := sqrt(2.0 * drop / BELL_G)
	if go < fall:
		return Vector2(0.5 * BELL_G * go * go, BELL_G * go)
	var run := maxf(0.01, float(th.length) - drop)
	var slow := BELL_ROLL_V * BELL_ROLL_V / (2.0 * run)
	var u := minf(go - fall, BELL_ROLL_V / slow)
	return Vector2(minf(drop + BELL_ROLL_V * u - 0.5 * slow * u * u, float(th.length)), BELL_ROLL_V - slow * u)


func _run_cart(id: int, th: Dictionary, delta: float, auth: GameAuthority) -> void:
	th.run_t = float(th.run_t) + delta
	var m := cart_motion(th, float(th.run_t))
	var s := m.x
	var drop := float(th.get("drop", 0.0))
	if drop > 0.0 and s >= float(th.length) - 0.001:  # the bell has stopped: it wobbles and falls over
		if not th.get("rolled", false):
			th.rolled = true
			Sfx.fade_out(_rumble.get(id))
			_rumble.erase(id)
		th.tip = minf(1.0, float(th.get("tip", 0.0)) + delta / BELL_TIP_TIME)
		_place_cart(th, s)
		if th.tip >= 1.0:
			th.run_t = -1.0
			th.stopped = true
			Sfx.cut(Sfx.play("thud", th.pos, 6.0, 0.5), 0.6)
			Sfx.play("parry_ring", th.pos, 2.0, 0.3, 60.0)  # (a last dull bong as its shoulder hits the floor)
			Fx.burst(db.get_parent(), th.pos + Vector3.UP * 0.3, DungeonBuild.STONE, 12, 2.0)
		return
	if drop > 0.0 and s >= drop and not th.get("landed", false):  # it lands out of its shaft: BONG
		th.landed = true
		Sfx.play("parry_ring", th.pos, 8.0, 0.3, 60.0)
		Sfx.cut(Sfx.play("thud", th.pos, 8.0, 0.5), 0.7)
		Fx.burst(db.get_parent(), th.pos + Vector3.UP * 0.4, DungeonBuild.STONE, 24, 3.5)
		_rumble[id] = Sfx.play("beetle_rumble", th.pos, -2.0, 0.35)
	_place_cart(th, s)
	if drop <= 0.0 and s >= float(th.length) - 0.001:  # (cart_motion's Vector2 is 32-bit: s can stop a hair short of length)
		th.run_t = -1.0
		Sfx.fade_out(_rumble.get(id))  # (the roll stops when it lands: owner, Dec 1, F999)
		_rumble.erase(id)
		Sfx.cut(Sfx.play("thud", th.pos, 6.0, 0.6), 0.6)  # (only its first thump: F1028)
		if th.model == "dungeon/trap_roll_bell.glb":  # (Orrin's bell: it rings as it hits the landing's wall)
			Sfx.play("parry_ring", th.pos, 6.0, 0.35, 60.0)
		elif th.model == "dungeon/trap_roll_anvil.glb":  # (Emberdeep's anvil: iron on stone, a smith's clang)
			Sfx.play("parry_ring", th.pos, 4.0, 0.5, 30.0)
			Sfx.play("shell_clank", th.pos, 3.0, 0.5)
		elif float(th.get("roll", 0.0)) <= 0.0:
			Sfx.play("shell_clank", th.pos, 2.0, 0.6)
		else:
			Sfx.cut(Sfx.play("thud", th.pos, 4.0, 0.45), 0.5)  # (stone on stone: a deeper second thump, cut short)
		Fx.burst(db.get_parent(), th.pos + Vector3.UP * 0.6, DungeonBuild.STONE, 18, 3.0)
		return
	if auth == null or not auth.is_host() or s <= 0.0:
		return
	var speed := m.y
	if speed < 2.0:
		return
	var fwd := cart_xform(th, s).basis.z.normalized()
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var key := "%d:%d" % [id, pid]
		if node == null or _cart_hit.has(key):
			continue
		var p := node.global_position
		var c: Vector3 = th.pos
		if Vector2(p.x - c.x, p.z - c.z).length() < float(th.get("hit", CART_HIT)) and absf(p.y + 0.6 - c.y) < 1.3:
			_cart_hit[key] = true
			print("MINE: player %d hit by a cart" % pid)
			auth.hurt(pid, CART_DAMAGE, {pierce = true})
			if node.has_method("big_hit"):
				node.big_hit(Vector3(fwd.x, 0.0, fwd.z).normalized() * 9.0 + Vector3.UP * 3.0)


## Host: someone stepped into a cart's lane: its wedge snaps (for everyone), and the cart comes.
func _release_cart(id: int) -> void:
	db._break(id)
	var th: Dictionary = db.things[id]
	for wid in db.things:  # its wedge (just below it)
		var w: Dictionary = db.things[wid]
		if w.kind == "wedge" and (w.centre as Vector3).distance_to(th.centre) < 2.5:
			db._break(wid)
	print("MINE: a cart's wedge snaps")


func on_broke(id: int) -> bool:
	var th: Dictionary = db.things[id]
	match String(th.kind):
		"cart":
			th.gone = true
			th.run_t = 0.0
			if float(th.get("drop", 0.0)) > 0.0:  # (the bell: the beams crack; its roll starts when it lands)
				Sfx.play("dig_break", th.centre, 4.0, 0.6)
				return true
			if float(th.get("roll", 0.0)) <= 0.0:
				Sfx.play("shell_clank", th.centre, 0.0, 0.5)  # the rattle before it comes
			_rumble[id] = Sfx.play("beetle_rumble", th.centre, -2.0, 0.6 if float(th.get("roll", 0.0)) <= 0.0 else 0.4)  # (a boulder: deeper)
		"wedge":
			th.gone = true
			Fx.burst(db.get_parent(), th.centre, DungeonBuild.WOOD, 14, 2.5)
			Sfx.play("dig_break", th.centre, 2.0, 0.7)  # (the crack)
			var fall := float(th.prop.get("fall", 0.4))  # (the bell's beams fall all the way down the shaft)
			db._tumble(id, fall, 0.5 if fall <= 0.5 else sqrt(2.0 * fall / BELL_G) + 0.2)
		"jaws":
			th.gone = true
			_shut_jaws(th, 0.0)
		"swing":
			th.gone = true
			_drop_swing(th, 0.0)
		"flail":
			th.gone = true
			_stop_flail(th, 0.0)
		"brazier":
			th.gone = true
			th.burn_until = _clock + 0.5 + BRAZIER_BURN  # (host: the coals burn from when they land)
			th.burn_from = _clock + 0.5
			if brazier_hot(th):
				th.burn_from = _clock + BRAZIER_TIP_FAST
				th.burn_until = INF  # (F1054: they stay hot as long as you are in the dungeon)
			_tip_brazier(th, 0.0)
		"drop_bridge":
			th.gone = true
			_drop_plank(th, 0.0)
		"topple":
			th.gone = true
			th.fell_at = _clock + TOPPLE_FALL  # (host: it lands on whoever is under it then)
			_topple_wall(th)
		"tripwire":
			th.gone = true
			Sfx.play("clink", th.centre, -2.0, 1.8)
			db._tumble(id, 0.12, 0.4)
		"dart_wall":
			th.gone = true
			_fire_bolt(th)
		"plate":
			th.gone = true
			Sfx.play("clink", th.centre, 2.0, 0.6)  # (the click of the plate going down)
			(th.inst as Node3D).position.y -= 0.03
		"chest_spikes":
			th.gone = true
			_slam_spikes(th)
			var box := chest_by(th)
			if box:
				ChestOpen.open(box)  # (owner, Nov 21, F585: it springs open as its spikes go off)
		_:
			return false
	return true


# ------------------------------------------------------------------ the swinging boulder

## The boulder's angle right now (degrees; the same on every computer).
static func swing_angle(now: float) -> float:
	return SWING_MAX * sin(TAU * fposmod(now, SWING_PERIOD) / SWING_PERIOD)


## This swinging thing's angle right now (its own period, swing and phase).
static func swing_angle_of(th: Dictionary, now: float) -> float:
	var sw: Dictionary = th.get("sw", SWINGS["dungeon/trap_swing_boulder.glb"])
	var period := float(sw.period)
	return float(sw.max) * sin(TAU * fposmod(now + float(th.get("phase", 0.0)), period) / period)


func _swing_pose(th: Dictionary, deg: float, drop := 0.0) -> void:
	if th.get("swing") == null:
		return
	var pivot: Vector3 = th.get("sw", {}).get("pivot", SWING_PIVOT)
	var r := Basis(Vector3.RIGHT, deg_to_rad(deg))
	var rest: Transform3D = th.swing_rest
	(th.swing as Node3D).transform = Transform3D(r * rest.basis, pivot + r * (rest.origin - pivot) + Vector3.DOWN * drop)


## F1213: the fallen boulder (lying on the floor) with its loose chain tipped `f` of the way over, round the stone
## (`f` -1 or 1: which way), till its loose end lies on the floor.
func _flop_pose(th: Dictionary, f: float) -> void:
	if th.get("swing") == null:
		return
	var sw: Dictionary = th.get("sw", SWINGS["dungeon/trap_swing_boulder.glb"])
	var c: Vector3 = (sw.ball as Vector3) + Vector3.DOWN * float(sw.drop)  # the stone's middle, lying on the floor
	var chain := float((sw.pivot as Vector3).y) - 0.225 - float((sw.ball as Vector3).y)  # stone's middle to the chain's top
	var tip := acos(clampf(-c.y / chain, -1.0, 1.0))  # tipped this far, the chain's top end touches the floor
	var r := Basis(Vector3.RIGHT, tip * f)
	var rest: Transform3D = th.swing_rest
	var lying := Transform3D(rest.basis, rest.origin + Vector3.DOWN * float(sw.drop))
	(th.swing as Node3D).transform = Transform3D(r * lying.basis, c + r * (lying.origin - c))


## Where the boulder's (anvil's, blade's) middle is at `deg`, in the world.
func ball_at(th: Dictionary, deg: float) -> Vector3:
	var sw: Dictionary = th.get("sw", SWINGS["dungeon/trap_swing_boulder.glb"])
	var pivot: Vector3 = sw.pivot
	return (th.xform as Transform3D) * (pivot + Basis(Vector3.RIGHT, deg_to_rad(deg)) * ((sw.ball as Vector3) - pivot))


## Does the swinging thing at `deg` touch a body whose middle is at `mid` (world)? `extra` widens it (creatures).
func swing_touches(th: Dictionary, deg: float, mid: Vector3, extra := 0.0) -> bool:
	return _swing_contact(_swing_frame(th, deg), mid, float(th.sw.hit), float(th.sw.get("half", -1)), extra)


## World offset for a ball, unrotated local offset for a wide blade.
## Compute once for every body tested against the same swing this tick.
func _swing_frame(th: Dictionary, deg: float) -> Transform3D:
	if not th.sw.has("half"):
		return Transform3D(Basis.IDENTITY, -ball_at(th, deg))
	var pivot: Vector3 = th.sw.pivot
	var undo := Basis(Vector3.RIGHT, deg_to_rad(-deg))
	return Transform3D(undo, pivot - undo * pivot - (th.sw.ball as Vector3)) * (th.xform as Transform3D).affine_inverse()


static func _swing_contact(frame: Transform3D, mid: Vector3, radius: float, half_width: float, extra: float) -> bool:
	var off := frame * mid
	var r := radius + extra
	if half_width < 0.0:
		return off.length_squared() < r * r
	return absf(off.x) < half_width + extra and off.y * off.y + off.z * off.z < r * r


func _move_swing(th: Dictionary, now: float, auth: GameAuthority) -> void:
	var deg := swing_angle_of(th, now)
	_swing_pose(th, deg)  # (silent: owner, Nov 20, "I don't want it to make noises"; the grooves are its clue)
	if auth == null or not auth.is_host():
		return
	var sw: Dictionary = th.sw
	var frame := _swing_frame(th, deg)
	var half_width := float(sw.get("half", -1))
	var radius := float(sw.hit)
	var center := -frame.origin if half_width < 0.0 else ball_at(th, deg)
	var push := ball_at(th, swing_angle_of(th, now + 0.05)) - center
	var throw := Vector3(push.x, 0.0, push.z).normalized() * float(sw.throw)
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null or _clock - float(_swing_hit.get(pid, -100.0)) < SWING_SPARE:
			continue
		if _swing_contact(frame, node.global_position + Vector3.UP * 0.9, radius, half_width, 0.0):
			_swing_hit[pid] = _clock
			print("MINE: player %d hit by %s" % [pid, String(th.model).get_file().get_basename()])
			auth.hurt(pid, float(sw.damage))
			if node.has_method("big_hit"):
				node.big_hit(throw + Vector3.UP * 3.0)
	_knock_creatures(auth, func(mon: Monster) -> bool: return not mon.data.get("ghost", false) and _swing_contact(frame, mon.global_position + Vector3.UP * 0.8, radius, half_width, 0.2),
		throw.normalized() * 9.0, "")


## Creatures `touched` says are hit are thrown along `throw` and dazed, unhurt (each once in 2 s per `key`).
func _knock_creatures(auth: GameAuthority, touched: Callable, throw: Vector3, key: String) -> void:
	if auth.monsters == null:
		return
	var roster := auth.monsters.monsters
	var hits: Dictionary = _swing_mon.get_or_add(key, {})
	for uid in roster.keys():
		var mon := trap_target(roster, uid)
		if mon == null or _clock - float(hits.get(mon.uid, -100.0)) < 2.0:
			continue
		if touched.call(mon):
			hits[mon.uid] = _clock
			mon.knock(throw)
			mon.stun.stunned_left = maxf(mon.stun.stunned_left, SWING_DAZE)
			mon.state = Monster.State.STUNNED
			auth.monsters.monster_changed(mon)


## The shot chain lets go: the boulder (anvil, blade) swings to the middle and drops (`now` 1 = at once).
func _drop_swing(th: Dictionary, now: float) -> void:
	var sw: Dictionary = th.get("sw", SWINGS["dungeon/trap_swing_boulder.glb"])
	var drop := float(sw.drop)
	var from := swing_angle_of(th, Time.get_unix_time_from_system())
	var stone: bool = sw.get("stone", false)
	var side := -1.0 if from < 0.0 else 1.0  # (the chain flops the way it was swinging)
	if now >= 1.0:
		_swing_pose(th, 0.0, drop)
		if stone:
			_flop_pose(th, side)
		return
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _swing_pose(th, from * (1.0 - f), drop * f * f), 0.0, 1.0, 0.35)
	if stone:  # F1213: then its loose chain topples over onto the floor
		tw.tween_method(func(f: float) -> void: _flop_pose(th, side * f * f), 0.0, 1.0, 0.45)
	tw.tween_callback(func() -> void:
		var at := ball_at(th, 0.0) + Vector3.DOWN * drop
		if sw.get("stone", false):
			RockShatter.burst(db.get_parent(), at, Vector3.UP, DungeonBuild.STONE, Mat.STONE, 0.7)
		else:  # iron on stone: sparks and a clang
			Fx.burst(db.get_parent(), at, Color(1.0, 0.75, 0.35), 16, 3.0)
			Sfx.play("shell_clank", at, 2.0, 0.55))


# ------------------------------------------------------------------ the Hammerfall spiked flail

## Its arm's turn right now (degrees round the post; the same on every computer).
static func flail_angle(th: Dictionary, now: float) -> float:
	return 360.0 * fposmod(now + float(th.get("phase", 0.0)), FLAIL_PERIOD) / FLAIL_PERIOD


func _flail_pose(th: Dictionary, deg: float, sag := 0.0) -> void:
	if th.get("spin") == null:
		return
	var turn := Transform3D(Basis(Vector3.UP, deg_to_rad(deg)), Vector3.ZERO)
	var tilt := Transform3D(Basis(Vector3.BACK, deg_to_rad(sag)), Vector3.ZERO)
	var at_drum := Transform3D(Basis(), FLAIL_DRUM) * tilt * Transform3D(Basis(), -FLAIL_DRUM)
	(th.spin as Node3D).transform = turn * at_drum * (th.spin_rest as Transform3D)


## Where the flail's ball is at `deg`, in the world.
func flail_ball_at(th: Dictionary, deg: float) -> Vector3:
	return (th.xform as Transform3D) * (Basis(Vector3.UP, deg_to_rad(deg)) * FLAIL_BALL)


func _move_flail(id: int, th: Dictionary, now: float, auth: GameAuthority) -> void:
	var deg := flail_angle(th, now)
	_flail_pose(th, deg)
	# F1261 (owner, Dec 8: "they swing with no sound"): a heavy whoosh once every turn, on every computer
	var turn := int(floor((now + float(th.get("phase", 0.0))) / FLAIL_PERIOD))
	if int(th.get("whoosh", turn)) != turn:
		Sfx.play("swing_heavy", flail_ball_at(th, deg), -3.0, 0.75)
	th.whoosh = turn
	if auth == null or not auth.is_host():
		return
	var ball := flail_ball_at(th, deg)
	var throw := flail_ball_at(th, deg + 5.0) - ball
	throw = Vector3(throw.x, 0.0, throw.z).normalized() * FLAIL_THROW
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var key := "%d:%d" % [id, pid]
		if node == null or _clock - float(_flail_hit.get(key, -100.0)) < FLAIL_SPARE:
			continue
		var fight = node.get("fight")
		if fight != null and fight.dodging():
			continue  # F1261 (owner, Dec 8: "you should be able to dodge-roll through them"): a roll slips past the ball
		if (node.global_position + Vector3.UP * 0.9).distance_to(ball) < FLAIL_HIT:
			_flail_hit[key] = _clock
			print("MINE: player %d hit by the spiked flail" % pid)
			auth.hurt(pid, FLAIL_DAMAGE, {poison = DART_POISON, poison_max = 1})  # (F1261: one stack of poison, never more)
			if node.has_method("shove"):
				node.shove(throw.normalized() * FLAIL_SHOVE)
	_knock_creatures(auth, func(mon: Monster) -> bool: return (mon.global_position + Vector3.UP * 0.8).distance_to(ball) < FLAIL_HIT + 0.2,
		throw * 1.1, "f%d:" % id)


## Host: the post's spiked collars prick anyone hugging it and push them out (into the ball's path).
func _spiked_post(id: int, th: Dictionary, auth: GameAuthority) -> void:
	if auth == null or not auth.is_host():
		return
	var post := (th.xform as Transform3D).origin
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var key := "%d:%d" % [id, pid]
		if node == null or _clock - float(_flail_hit.get(key, -100.0)) < 1.0:
			continue
		var off := node.global_position - post
		if off.y < -0.5 or off.y > 1.8 or Vector2(off.x, off.z).length() > FLAIL_POST_HIT:
			continue
		_flail_hit[key] = _clock
		print("MINE: player %d pricked by the flail's spiked post" % pid)
		auth.hurt(pid, FLAIL_POST_DAMAGE)
		auth.tell(pid, "The post is spiked!")
		if node.has_method("shove"):  # (F1261: a shove, no rag doll: "they bounce you around and you get stuck")
			var out := Vector3(off.x, 0.0, off.z)
			node.shove((out.normalized() if out.length() > 0.05 else Vector3.FORWARD) * 5.0)


## The shot flail runs down and its arm sags until the ball rests on the floor (`now` 1 = at once).
func _stop_flail(th: Dictionary, now: float) -> void:
	if now >= 1.0:
		_flail_pose(th, 0.0, FLAIL_SAG)
		return
	var from := flail_angle(th, Time.get_unix_time_from_system())
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _flail_pose(th, from + 140.0 * (1.0 - (1.0 - f) * (1.0 - f))), 0.0, 1.0, 1.2)
	tw.tween_method(func(f: float) -> void: _flail_pose(th, from + 140.0, FLAIL_SAG * f * f), 0.0, 1.0, 0.35)
	tw.tween_callback(func() -> void:
		var at := flail_ball_at(th, from + 140.0)
		Sfx.play("thud", at, 2.0, 0.6)
		Fx.burst(db.get_parent(), Vector3(at.x, (th.xform as Transform3D).origin.y + 0.1, at.z), DungeonBuild.STONE, 10, 2.0))


# ------------------------------------------------------------------ the Hammerfall tipping brazier

func brazier_spill(th: Dictionary) -> Vector3:
	return (th.xform as Transform3D) * BRAZIER_SPILL


func _brazier_pose(th: Dictionary, deg: float) -> void:
	if th.get("bowl") == null:
		return
	var r := Basis(Vector3.RIGHT, deg_to_rad(deg))
	var rest: Transform3D = th.bowl_rest
	(th.bowl as Node3D).transform = Transform3D(r * rest.basis, BRAZIER_PIN + r * (rest.origin - BRAZIER_PIN))


## Everyone: it creaks and rocks on its pins (the warning before it tips).
@rpc("authority", "call_local", "reliable")
func _ev_creak(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	Sfx.play("clink", th.centre, 2.0, 0.45)
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _brazier_pose(th, sin(f * TAU * 2.0) * 6.0 * f), 0.0, 1.0, brazier_wait(th))


## Its catch chain snaps and it tips its coals onto the floor in front of it (`now` 1 = at once: spent and cold).
func _tip_brazier(th: Dictionary, now: float) -> void:
	if th.get("catch"):
		(th.catch as Node3D).visible = false
	var hot := brazier_hot(th)
	_spread_embers(th)
	if now >= 1.0:
		if th.get("embers"):
			(th.embers as Node3D).visible = true
		_brazier_pose(th, 0.0 if hot else BRAZIER_TIP)
		_cool_embers(th)
		return
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _brazier_pose(th, BRAZIER_TIP * f * f), 0.0, 1.0, BRAZIER_TIP_FAST if hot else BRAZIER_TIP_TIME)
	if hot:  # (spilt, it swings back up onto its pins: empty, its coals glowing on the floor)
		var back := db.create_tween()
		back.tween_interval(BRAZIER_BACK)
		back.tween_method(func(f: float) -> void: _brazier_pose(th, BRAZIER_TIP * (1.0 - f) * (1.0 - f)), 0.0, 1.0, 1.2)
	tw.tween_callback(func() -> void:
		var at := brazier_spill(th)
		if th.get("embers"):
			(th.embers as Node3D).visible = true
		Sfx.play("dig_break", at, 0.0, 0.5)
		Fx.burst(db.get_parent(), at + Vector3.UP * 0.2, Color(1.0, 0.5, 0.15), 24, 3.5)
		var glow := OmniLight3D.new()  # the coals' glow, dying as they cool
		glow.light_color = Color(1.0, 0.45, 0.15)
		glow.light_energy = 2.0
		glow.omni_range = 4.0 * brazier_spread(th)
		glow.shadow_enabled = false
		db.add_child(glow)
		glow.global_position = at + Vector3.UP * 0.4
		if hot:  # (they stay hot: the glow flickers on as long as you are here)
			Fx.burst(db.get_parent(), at + Vector3.UP * 0.2, Color(1.0, 0.4, 0.1), 30, 5.0)
			var flick := glow.create_tween().set_loops()
			flick.tween_property(glow, "light_energy", 2.6, 0.35)
			flick.tween_property(glow, "light_energy", 1.6, 0.45)
			return
		var fade := db.create_tween()
		fade.tween_property(glow, "light_energy", 0.0, BRAZIER_BURN)
		fade.tween_callback(glow.queue_free)
		fade.tween_callback(func() -> void: _cool_embers(th)))


## A "spread" brazier's coals lie over a wider patch (they land round brazier_spill, BRAZIER_SPILL_R x spread across).
## F1099 (owner, Dec 2: "a puddle of junk"): the model's spill is now built BRAZIER_SPREAD_MIN wide, so it is only
## stretched (flattening its coals) for a brazier asking for more than that.
func _spread_embers(th: Dictionary) -> void:
	var k := brazier_spread(th) / BRAZIER_SPREAD_MIN
	var e := th.get("embers") as Node3D
	if e == null or k == 1.0 or e.has_meta("spread"):
		return
	e.set_meta("spread", true)
	var c := BRAZIER_SPILL
	e.transform = Transform3D(e.transform.basis.scaled(Vector3(k, 1.0, k)), c + (e.transform.origin - c) * Vector3(k, 1.0, k))


## The spilled coals gone cold: dark, harmless.
func _cool_embers(th: Dictionary) -> void:
	if th.get("embers") == null:
		return
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.09, 0.08, 0.075)
	dark.roughness = 0.95
	var all: Array = (th.embers as Node).find_children("*", "GeometryInstance3D", true, false)
	all.append(th.embers)
	for n in all:
		if n is GeometryInstance3D:
			(n as GeometryInstance3D).material_override = dark


## Host, every trap tick: is player `pid` (feet `p`) under brazier `id` (it creaks, then tips), or in its coals?
func _check_brazier(auth: GameAuthority, id: int, th: Dictionary, pid: int, p: Vector3) -> void:
	if db.is_broken(id):
		var until := float(th.get("burn_until", -1.0))
		if _clock > until or _clock < float(th.get("burn_from", until - BRAZIER_BURN)):
			return
		var c := brazier_spill(th)
		var key := "%d:%d" % [id, pid]
		var inside := Vector2(p.x - c.x, p.z - c.z).length() < BRAZIER_SPILL_R * brazier_spread(th) and absf(p.y - c.y) < 0.8
		if inside and _clock - float(_burn_hit.get(key, -100.0)) >= 1.0:
			_burn_hit[key] = _clock
			print("MINE: player %d stands in a brazier's coals" % pid)
			auth.hurt(pid, BRAZIER_DAMAGE, {burn = 40.0})
		return
	if float(th.tip_at) >= 0.0:
		if _clock >= float(th.tip_at):
			print("MINE: a brazier tips")
			db._break(id)
		return
	var o: Vector3 = (th.xform as Transform3D).origin
	if Vector2(p.x - o.x, p.z - o.z).length() < BRAZIER_NEAR and absf(p.y - o.y) < 1.0:
		print("MINE: player %d walked under a brazier" % pid)
		th.tip_at = _clock + brazier_wait(th)
		_ev_creak.rpc(id)


# ------------------------------------------------------------------ the Vigil's toppling wall

## Its pose `f` of the way through its fall (0 leaning, 1 lying flat on the floor in front of it).
func _topple_pose(th: Dictionary, f: float) -> void:
	var r := Basis(Vector3.RIGHT, deg_to_rad((90.0 - TOPPLE_LEAN) * f))
	var lie := Transform3D(r, TOPPLE_PIN - r * TOPPLE_PIN + Vector3.UP * TOPPLE_LIFT * clampf(f, 0.0, 1.0))
	(th.inst as Node3D).transform = (th.xform as Transform3D) * lie


## Everyone: it creaks, rocks and sheds dust (the warning before it falls).
@rpc("authority", "call_local", "reliable")
func _ev_wobble(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	Sfx.play("dig_rock", th.centre, 0.0, 0.5)
	Sfx.play("clink", th.centre, -2.0, 0.6)
	var top := (th.xform as Transform3D) * Vector3(0.0, 3.2, 0.6)
	Fx.burst(db.get_parent(), top, DungeonBuild.STONE, 10, 1.5, Vector3.DOWN)
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _topple_pose(th, sin(f * TAU * 2.5) * 0.025 * f), 0.0, 1.0, TOPPLE_WAIT)


## Everyone: it falls flat (f*f: slow, then fast) and smashes down in a cloud of brick dust.
func _topple_wall(th: Dictionary) -> void:
	Sfx.play("dig_break", th.centre, 2.0, 0.5)
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _topple_pose(th, f * f), 0.0, 1.0, TOPPLE_FALL)
	tw.tween_callback(func() -> void:
		var x := th.xform as Transform3D
		Sfx.play("thud", x * Vector3(0, 0.3, 2.0), 8.0, 0.45)
		Sfx.play("dig_break", x * Vector3(0, 0.3, 2.0), 4.0, 0.6)
		for z: float in [1.0, 2.2, 3.4]:
			Fx.burst(db.get_parent(), x * Vector3(0, 0.4, z), Color(0.62, 0.36, 0.24), 14, 3.0))


## Is a point (feet) where it lands? (In its own metres: within TOPPLE_ZONE in front of it, about floor high.)
static func topple_catches(xform: Transform3D, p: Vector3) -> bool:
	var q := xform.affine_inverse() * p
	return absf(q.x) < TOPPLE_ZONE.x and q.z > 0.2 and q.z < TOPPLE_ZONE.y and q.y > -0.6 and q.y < 1.5


## Host, every trap tick: player `pid` (feet `p`) steps in front of leaning wall `id` (it creaks, then falls), or is
## under it as it lands.
func _check_topple(auth: GameAuthority, id: int, th: Dictionary, pid: int, p: Vector3) -> void:
	if db.is_broken(id):
		var at := float(th.get("fell_at", -1.0))
		var key := "%d:%d" % [id, pid]
		if at < 0.0 or _clock < at or _clock > at + 0.3 or _topple_hit.has(key):
			return
		if topple_catches(th.xform, p):
			_topple_hit[key] = true
			print("MINE: player %d is under the falling wall" % pid)
			auth.hurt(pid, TOPPLE_DAMAGE, {pierce = true})
			var node: Node3D = auth.players[pid].node
			if node and node.has_method("big_hit"):
				var fwd := (th.xform as Transform3D).basis.z.normalized()
				node.big_hit(fwd * 5.0 + Vector3.UP * 2.0)
		return
	if float(th.tip_at) >= 0.0:
		if _clock >= float(th.tip_at):
			print("MINE: the leaning wall falls")
			db._break(id)
		return
	var q := (th.xform as Transform3D).affine_inverse() * p
	if absf(q.x) < TOPPLE_NEAR.x and q.z > 0.0 and q.z < TOPPLE_NEAR.y and absf(q.y) < 1.0:
		print("MINE: player %d walked in front of the leaning wall" % pid)
		th.tip_at = _clock + TOPPLE_WAIT
		_ev_wobble.rpc(id)


# ------------------------------------------------------------------ the Hammerfall drop plank

func _plank_fall(th: Dictionary, f: float) -> void:
	var rest: Transform3D = th.plank_rest
	(th.plank as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad((90.0 + PLANK_LEAN) * f)), Vector3.ZERO) * rest


## The shot chain lets go and the plank falls across the channel round its hinge (`now` 1 = at once).
func _drop_plank(th: Dictionary, now: float) -> void:
	var chain := (th.inst as Node).find_child("chain", true, false) as Node3D
	if chain:
		chain.visible = false
	if th.get("plank") == null:
		return
	if now >= 1.0:
		_plank_fall(th, 1.0)
		return
	# F1264 (owner, Dec 8: "hitting a bridge makes no sound, only its landing"): a wooden knock as it's hit/let go
	Sfx.play("chop", (th.xform as Transform3D) * Vector3(0, 1.5, 0), 2.0, 0.85)
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void: _plank_fall(th, f * f), 0.0, 1.0, PLANK_FALL)
	tw.tween_callback(func() -> void:
		var at := (th.xform as Transform3D) * Vector3(0, 0.1, 2.2)
		Sfx.play("thud", at, 4.0, 0.5)
		Fx.burst(db.get_parent(), at, DungeonBuild.WOOD, 18, 3.0))


# ------------------------------------------------------------------ bear jaws

func _shut_jaws(th: Dictionary, now: float) -> void:
	var jaws: Array = th.get("jaws", [])
	if th.get("plate"):
		(th.plate as Node3D).position.y -= 0.01
	for k in jaws.size():
		var j := jaws[k] as MeshInstance3D
		if j == null:
			continue
		var rest: Transform3D = th.jaw_rest[k]
		var mid := rest * j.get_aabb().get_center()
		var ang := deg_to_rad(90.0 if mid.z < 0.0 else -90.0)  # (each jaw lifts up from its own side)
		var hinge := Vector3(0.0, JAW_HINGE_Y, 0.0)
		var pose := func(f: float) -> void:
			if is_instance_valid(j):
				var r := Basis(Vector3.RIGHT, ang * f)
				j.transform = Transform3D(r * rest.basis, hinge + r * (rest.origin - hinge))
		if now >= 1.0:
			pose.call(1.0)
		else:
			db.create_tween().tween_method(pose, 0.0, 1.0, 0.08)
	if now < 1.0:
		Sfx.play(Sfx.pick("trap_snap", "clink"), th.centre, 6.0)  # F1374 (owner, Dec 13): iron jaws snap with a metal clang


@rpc("authority", "call_local", "reliable")
func _ev_slide(peer: int, a: Vector3, b: Vector3) -> void:
	var auth := GameAuthority.instance
	if auth == null or peer != auth.local_peer_id():
		return
	var me := auth.get_player(peer)
	if me and me.node and me.node.has_method("slide_down"):
		me.node.slide_down(a, b)


@rpc("authority", "call_local", "reliable")
func _ev_hold(peer: int, secs: float) -> void:
	var auth := GameAuthority.instance
	if auth == null or peer != auth.local_peer_id():
		return
	var me := auth.get_player(peer)
	if me and me.node and me.node.has_method("hold_legs"):
		me.node.hold_legs(secs)


# ------------------------------------------------------------------ the tripwire and its dart

func _dart_of(wire_id: int) -> int:
	var th: Dictionary = db.things[wire_id]
	var best := -1
	# (F1089: a long wire's middle is far from its wall: the Hammerfall cellar's 9.7 m wire never found its dart wall)
	var near := 4.5 + float(th.prop.get("stretch", 0.0)) * 0.5 if th.kind == "tripwire" else 6.0
	_ensure_ids()
	for id in _dart_ids:
		var w: Dictionary = db.things[id]
		var dd := (w.xform as Transform3D).origin.distance_to((th.xform as Transform3D).origin)
		if w.kind == "dart_wall" and dd < near:
			best = id
			near = dd
	return best


## The bolt's line: from the hole, straight out of the wall's face (in the world).
func dart_line(th: Dictionary) -> Array:
	var t: Transform3D = th.xform
	return [t * DART_HOLE, t.basis.z.normalized()]


func _fire_bolt(th: Dictionary) -> void:
	var line := dart_line(th)
	Sfx.play("swing", line[0], 4.0, 1.7)
	var bolt := th.get("bolt") as Node3D
	if bolt == null:
		return
	var g := bolt.global_transform
	var tw := db.create_tween()
	tw.tween_method(func(f: float) -> void:
		if is_instance_valid(bolt):
			bolt.global_transform = Transform3D(g.basis, g.origin + (line[1] as Vector3) * 4.6 * f), 0.0, 1.0, 0.18)
	tw.tween_callback(func() -> void:
		if is_instance_valid(bolt):
			bolt.visible = false
			Fx.burst(db.get_parent(), bolt.global_position, DungeonBuild.WOOD, 6, 1.5))


## Host: the wire was walked into (or the plate stepped on). `rearms=true` for plates (F618: they reload).
func _trip(wire_id: int, auth: GameAuthority, rearms := false) -> void:
	if rearms:
		var now := Time.get_unix_time_from_system()
		if _plate_cooling.get(wire_id, 0.0) > now:
			return  # still cooling down
		_plate_cooling[wire_id] = now + PLATE_COOLDOWN
	else:
		db._break(wire_id)
	_fire_dart(_dart_of(wire_id), auth, rearms)


## Host: dart wall `dart` fires (its tripwire or plate went off): whoever is in its line is hit.
func _fire_dart(dart: int, auth: GameAuthority, rearms := false) -> void:
	if dart < 0 or db.is_broken(dart):
		return
	if rearms:
		_plate_cooling[dart] = Time.get_unix_time_from_system() + PLATE_COOLDOWN
	else:
		db._break(dart)
	var line := dart_line(db.things[dart])
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null:
			continue
		var p := node.global_position + Vector3.UP * 0.9
		var along := (p - (line[0] as Vector3)).dot(line[1])
		var off := (p - (line[0] as Vector3)) - (line[1] as Vector3) * along
		if along > 0.0 and along < 4.6 and off.length() < DART_LINE + 0.5:
			if is_crossbow(db.things[dart]):
				print("MINE: player %d hit by the crossbow bolt" % pid)
				auth.hurt(pid, CROSSBOW_DAMAGE, {poison = DART_POISON})
				auth.tell(pid, "A poisoned crossbow bolt shoots out of the guard slot!")
			else:
				print("MINE: player %d hit by the dart" % pid)
				auth.hurt(pid, DART_DAMAGE, {poison = DART_POISON})
				auth.tell(pid, "A poisoned dart shoots out of the wall!")


## Brassgate's dart wall is a crossbow in a guard slot (a heavy poisoned bolt, F1021).
static func is_crossbow(th: Dictionary) -> bool:
	return String(th.prop.model).contains("crossbow")


# ------------------------------------------------------------------ the vault's spike floor

func _slam_spikes(th: Dictionary) -> void:
	var sp := th.get("spikes") as Node3D
	if sp == null:
		return
	var rest: Transform3D = th.spike_rest
	var down := rest.origin + Vector3.DOWN * SPIKE_DEPTH
	Sfx.play("shell_clank", th.centre, 6.0, 0.8)
	var tw := db.create_tween()
	tw.tween_property(sp, "position", rest.origin, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(sp, "position", down, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func on_spike_floor(th: Dictionary, p: Vector3) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	return absf(q.x) < 1.0 and absf(q.z) < 2.0 and q.y > -0.3 and q.y < 0.9


func _fire_spikes(id: int, auth: GameAuthority, opener := 0) -> void:
	if db.is_broken(id):
		return
	var ids := spike_group(id)
	for k in ids:
		db._break(k)
	print("MINE: the vault's spikes slam up (%d floor%s)" % [ids.size(), "" if ids.size() == 1 else "s"])
	await db.get_tree().create_timer(0.12).timeout
	# A disconnect or world change can occur between the cue and impact.
	if not is_instance_valid(auth) or not auth.is_inside_tree() or auth.is_queued_for_deletion():
		return
	if not is_instance_valid(db) or not db.is_inside_tree() or db.is_queued_for_deletion():
		return
	var on_any := func(p: Vector3) -> bool:
		for k in ids:
			if db.things.has(k) and on_spike_floor(db.things[k], p):
				return true
		return false
	for pid in auth.players.keys():
		var ps := auth.get_player(pid)
		if ps == null or not is_instance_valid(ps.node) or not ps.node.is_inside_tree() or ps.node.is_queued_for_deletion():
			continue
		var node: Node3D = ps.node
		# (A lone floor also stabs its opener, wherever they reach from; a hallway of them only stabs who stands on
		# them: F1217, owner Dec 8: "I get poisoned even though I'm not standing on spikes".)
		if node and ((pid == opener and ids.size() == 1) or on_any.call(node.global_position)):
			auth.hurt(pid, SPIKE_DAMAGE, {poison = DART_POISON})  # (every spike poisons: one stack, owner Dec 1, F1009)
			auth.tell(pid, "Spikes shoot up out of the floor!")
	# F1217 (owner: "I still want the enemies to get poisoned"): creatures on them are stabbed too (ghosts float over).
	var mm := auth.monsters
	if mm == null or ids.size() == 1:
		return
	for uid in mm.monsters.keys():
		var mon := trap_target(mm.monsters, uid)
		if mon == null or mon.data.get("ghost", false) or not on_any.call(mon.global_position):
			continue
		mon.add_buildup("poison", DART_POISON)
		mon.hp -= SPIKE_DAMAGE
		if mon.hp <= 0.0:
			mm._kill(mon, 0)


## Trap damage may immediately remove other creatures in the same encounter.
static func trap_target(roster: Dictionary, uid: int) -> Monster:
	var entry = roster.get(uid)
	if not is_instance_valid(entry):
		return null
	var mon := entry as Monster
	if mon == null or mon.is_queued_for_deletion() or not mon.is_inside_tree() or not mon.is_alive():
		return null
	return mon


## The spike floors that go off together with this one: the plan prop's "group" (F1217, owner Dec 8: Brassgate's
## Treasury Corridor is spike holes wall to wall; each chest's half of the hallway fires as one). No group = just it.
func spike_group(id: int) -> Array:
	var g := String(db.things[id].get("prop", {}).get("group", ""))
	if g == "":
		return [id]
	var out := []
	_ensure_ids()
	for k in _spike_ids:
		var t: Dictionary = db.things[k]
		if t.kind == "chest_spikes" and String(t.get("prop", {}).get("group", "")) == g:
			out.append(k)
	return out


## The chest a spike floor guards (its body; null if there's none near).
func chest_by(th: Dictionary) -> Node3D:
	var auth := GameAuthority.instance
	if auth == null or auth.storage == null:
		return null
	for bid in auth.storage.boxes:
		var node: Node3D = auth.storage.boxes[bid].node
		if is_instance_valid(node) and node.global_position.distance_to(th.centre) < 2.5:
			return node
	return null


## Brassgate's treasury chests (F975): their spikes fire when someone opens the chest (not from standing there).
static func fires_on_open(th: Dictionary) -> bool:
	return bool(th.prop.get("on_open", false))


## The armed open-to-fire spike floor by a chest at `p` (someone opens it): its id, or -1.
func open_spikes_near(p: Vector3) -> int:
	var id := spikes_near(p)
	if id < 0 or db.is_broken(id) or not fires_on_open(db.things[id]):
		return -1
	return id


## The spike floor near a point (a bolt hit the vault's chest): its id, or -1.
func spikes_near(p: Vector3) -> int:
	_ensure_ids()
	for id in _spike_ids:
		var th: Dictionary = db.things[id]
		if th.kind == "chest_spikes" and (th.centre as Vector3).distance_to(p) < 2.5:
			return id
	return -1


# ================================================================== host: hits, uses, where you stand

## Host: a hit on one of our things. Returns true if it was ours (handled).
# ------------------------------------------------------------------ the fallen bell (F1039)

## Is Orrin's fallen bell (a cart with prop "ore") still there to mine?
func bell_left(id: int) -> bool:
	var auth := GameAuthority.instance
	return auth == null or not id in auth.world_state.get("bell_mined", [])


## Host: a hit on a thing. If it is a bell that has dropped, it's ours: once it lies still, every hit chips off ore
## (more with a pickaxe); after BELL_HITS hits it is gone. Returns true if it was a dropped bell (DungeonBuild stops).
func mine_bell(peer_id: int, id: int) -> bool:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty() or th.kind != "cart" or not th.prop.has("ore") or not db.is_broken(id):
		return false
	var auth := GameAuthority.instance
	var ps := auth.get_player(peer_id) if auth else null
	if ps == null or ps.node == null or not th.get("stopped", false) or not bell_left(id):
		return true
	var at: Vector3 = (th.pos as Vector3) + Vector3.UP * 0.8
	var chest := (ps.node as Node3D).global_position + Vector3.UP * 1.1
	if chest.distance_to(at) > GameAuthority.REACH + 1.2:
		return true
	var out := chest - at
	out.y = 0.0
	out = out.normalized()
	var pick := Items.kind(ps.selected_item()) == "pickaxe"
	var hits := int(th.get("mined", 0)) + 1
	th.mined = hits
	var n := (2 if pick else 1) + (GameAuthority.LAST_HIT_BONUS if hits >= BELL_HITS else 0)
	auth.spawn_drop(String(th.prop.ore), n, at + out * 1.2)
	auth.give_xp(peer_id, 1, "mining")
	if hits >= BELL_HITS:
		var list: Array = auth.world_state.get("bell_mined", []).duplicate()
		list.append(id)
		auth.world_state["bell_mined"] = list
		auth._tell_feedback(peer_id, {state = "dug", hits = hits, needed = BELL_HITS, material = Mat.COPPER, point = at, normal = out})
		_ev_bell_mined.rpc(id)
		auth._ev_state.rpc(auth.world_state)
	else:
		auth._tell_feedback(peer_id, {state = "hit", hits = hits, needed = BELL_HITS, material = Mat.COPPER, point = at, normal = out})
		_ev_bell_hit.rpc(id)
	return true


@rpc("authority", "call_local", "reliable")
func _ev_bell_hit(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	var at: Vector3 = (th.pos as Vector3) + Vector3.UP * 0.8
	Sfx.play("parry_ring", at, -2.0, randf_range(0.45, 0.55), 20.0)  # (old bronze: a dull clang)
	Fx.burst(db.get_parent(), at, Color(0.75, 0.5, 0.3), 8, 2.0)


@rpc("authority", "call_local", "reliable")
func _ev_bell_mined(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	Fx.burst(db.get_parent(), (th.pos as Vector3) + Vector3.UP * 0.6, Color(0.75, 0.5, 0.3), 24, 3.0)
	Sfx.play("dig_break", th.pos, 4.0, 0.6)
	_bell_gone(th)


func _bell_gone(th: Dictionary) -> void:
	if th.get("inst") is Node3D:
		(th.inst as Node3D).visible = false
	if th.get("node") is Node:
		for c in (th.node as Node).find_children("*", "CollisionShape3D", true, false):
			(c as CollisionShape3D).disabled = true


func on_hit(peer_id: int, id: int, by_bolt: bool) -> bool:
	var th: Dictionary = db.things[id]
	var kind := String(th.kind)
	if kind_of(th.prop) == "":
		return false
	if db.is_broken(id):
		return true
	var auth := GameAuthority.instance
	if by_bolt:
		match kind:
			"swing", "flail", "brazier", "drop_bridge":
				print("MINE: the chain of %s is shot" % String(th.model).get_file().get_basename())
				db._break(id)
			"drop_deck":
				if deck_ready(th):
					print("MINE: a bolt drops the chain bridge")
					_ev_drop_deck.rpc(id)
			"ash_fold":
				if fold_ready(th):
					print("MINE: a bolt folds the Ash Stair's iron steps")
					_ev_ash_fold.rpc(id)
			"topple":
				print("MINE: a bolt knocks the leaning wall over")
				db._break(id)
			"chest_spikes":
				_fire_spikes(id, auth)
			"tripwire":
				db._break(id)  # (a bolt cuts it too)
			"plate":
				print("MINE: the dart plate set off by a bolt")
				_trip(id, auth, true)  # F618: plates rearm
			"jaws":
				print("MINE: bear jaws sprung by a bolt")
				db._break(id)  # (they snap shut on nothing)
		return true
	if kind == "plate":  # (a hit with a long tool sets it off too)
		print("MINE: the dart plate set off by a hit")
		_trip(id, auth, true)  # F618: plates rearm
		return true
	if kind == "drop_bridge":  # F1069 (owner, Dec 2: "it should fall down when you hit it"): any hit knocks it over too
		var pb := auth.get_player(peer_id)
		if pb and pb.node.global_position.distance_to(th.centre) < GameAuthority.REACH + 3.0:
			print("MINE: the drop plank knocked over by a hit")
			db._break(id)
		return true
	if kind == "drop_deck":  # (a hit on it drops it too: from the edge, that is baiting it)
		var pd := auth.get_player(peer_id)
		if deck_ready(th) and pd and pd.node.global_position.distance_to(th.centre) < GameAuthority.REACH + 3.0:
			print("MINE: the chain bridge dropped by a hit")
			_ev_drop_deck.rpc(id)
		return true
	if kind == "jaws":  # any hit springs them too
		print("MINE: bear jaws sprung by a hit")
		db._break(id)
		return true
	if kind == "tripwire":  # cut: it falls in two, harmlessly
		var ps := auth.get_player(peer_id)
		if ps and ps.node.global_position.distance_to(th.centre) < GameAuthority.REACH + 2.5:
			print("MINE: the tripwire is cut")
			db._break(id)
	return true


## What E does on our thing `id` ({} = nothing).
func use_info(id: int) -> Dictionary:
	var th: Dictionary = db.things.get(id, {})
	match String(th.get("kind", "")):
		"lamp":
			return {} if lit(id) else {name = "Old mine lamp · E to light", use = id}
		"jaws":
			return {name = "Bear jaws · E to pry them open", use = id} if db.is_broken(id) else {}
		"lift":
			return {name = "Rope lift · E to ride it %s" % ("down" if lift_up(id) else "up"), use = id}
		"lift_call":
			return {name = "%s · E to call the lift" % ("Winch" if String(th.model).ends_with("winch.glb") else "Lever"), use = id}
		"slide":
			return {name = "Rope slide · E to slide down", use = id}
	return {}


## Host: a player's E on our thing. Returns true if it was ours.
func request_use(peer_id: int, id: int) -> bool:
	var auth := GameAuthority.instance
	var ps := auth.get_player(peer_id) if auth else null
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty() or not String(th.kind) in ["lamp", "jaws", "lift", "lift_call", "slide", "chest_spikes"]:
		return false
	if th.kind == "chest_spikes":  # (F975) someone opens a treasury chest without shooting it first: stab!
		if fires_on_open(th) and not db.is_broken(id) and ps != null 				and ps.node.global_position.distance_to(th.centre) < DungeonBuild.USE_REACH + 2.5:
			print("MINE: player %d opened a spike chest" % peer_id)
			_fire_spikes(id, auth, peer_id)
		return true
	if th.kind == "slide":  # only from the top post: the host says go, the rider's own game slides them down
		var t: Transform3D = th.xform
		if ps != null and ps.node.global_position.distance_to(t.origin) < DungeonBuild.USE_REACH + 2.0:
			_ev_slide.rpc(peer_id, t * SLIDE_GRAB, t * SLIDE_DROP)
		elif ps != null:
			auth.tell(peer_id, "Climb up to the top post to ride the rope down.")
		return true
	if th.kind in ["lift", "lift_call"]:
		var lift := id if th.kind == "lift" else lift_of(id)
		var at: Vector3 = lift_pos(lift) if th.kind == "lift" else th.centre
		if ps != null and lift >= 0 and ps.node.global_position.distance_to(at) < DungeonBuild.USE_REACH + 2.0:
			if th.kind == "lift":
				send_lift(lift, not lift_up(lift), peer_id)
			else:
				send_lift(lift, lift_end_near(lift, th.centre), peer_id)
		return true
	if ps == null or ps.node.global_position.distance_to(th.centre) > DungeonBuild.USE_REACH + 1.5:
		return true
	if th.kind == "lamp":
		if not lit(id):
			var list: Array = auth.world_state.get("dungeon_lit", []).duplicate()
			list.append(id)
			auth.world_state["dungeon_lit"] = list
			_ev_lamp.rpc(id)
		return true
	var h: Dictionary = _held.get(id, {})
	if not h.is_empty() and _clock < float(h.until):  # a friend pries the jaws open: whoever is held is free
		_held.erase(id)
		_ev_hold.rpc(int(h.peer), 0.0)
		if int(h.peer) != peer_id:
			auth.tell(int(h.peer), "Your friend pries the jaws open.")
	return true


## Host, every trap tick: player `pid` at `p` (feet).
func host_check(auth: GameAuthority, pid: int, p: Vector3, step: float) -> void:
	_ensure_ids()
	for id in _host_ids:
		var th: Dictionary = db.things[id]
		if th.kind == "brazier":  # (its spilled coals still burn after it has gone off)
			_check_brazier(auth, id, th, pid, p)
			continue
		if th.kind == "topple":  # (it still lands on you after it has gone)
			_check_topple(auth, id, th, pid, p)
			continue
		if th.get("gone", false) or db.is_broken(id):
			continue
		match String(th.kind):
			"cart":
				var q := DungeonMap.to_local(th.d, p)
				if (th.lane as Rect2).has_point(Vector2(q.x, q.z)) and DungeonMap.space_at(th.d, p + Vector3.UP) in th.prop.get("spaces", ["cart_junction", "junction_top"]):
					_release_cart(id)
			"jaws":
				var c: Vector3 = (th.xform as Transform3D).origin
				if Vector2(p.x - c.x, p.z - c.z).length() < JAWS_REACH and absf(p.y - c.y) < 0.5:
					db._break(id)
					_held[id] = {peer = pid, until = _clock + JAWS_HOLD}
					print("MINE: player %d stepped in bear jaws" % pid)
					auth.hurt(pid, JAWS_DAMAGE)
					auth.tell(pid, "Bear jaws snap shut on your leg!")
					_ev_hold.rpc(pid, JAWS_HOLD)
			"murder":
				_check_murder(id, th, pid, p, step)
			"plate":
				var c: Vector3 = (th.xform as Transform3D).origin
				if Vector2(p.x - c.x, p.z - c.z).length() < PLATE_REACH and absf(p.y - c.y) < 0.5:
					print("MINE: player %d stepped on the dart plate" % pid)
					_trip(id, auth, true)  # F618: plates rearm
			"tripwire":
				var q := (th.xform as Transform3D).affine_inverse() * p
				if absf(q.x) < 0.5 and absf(q.z) < WIRE_REACH and q.y < WIRE_HIGH and q.y > -0.6:
					print("MINE: player %d walked into the tripwire" % pid)
					_trip(id, auth)
			"push":
				if _clock - float(th.push_t) > push_wait(th) + PUSH_SLAM + PUSH_HOLD + PUSH_BACK + PUSH_REST:
					var q := (th.xform as Transform3D).affine_inverse() * p
					if absf(q.x) < float(th.prop.get("zone", PUSH_ZONE.x)) and q.z > 0.0 and q.z < PUSH_ZONE.y and absf(q.y) < 1.0:
						print("MINE: player %d stepped in front of a push wall" % pid)
						_ev_push.rpc(id)
			"ash_fold":
				_check_ash_fold(auth, id, th, pid, p)
			"drop_deck":
				if deck_ready(th) and on_deck_plate(th, p):
					print("MINE: player %d stepped on the chain bridge's cracked plate" % pid)
					_ev_drop_deck.rpc(id)
			"press":
				if press_ready(th) and press_bait(th, p):
					print("MINE: player %d baited the great press" % pid)
					_ev_press.rpc(id)
			"chest_spikes":
				if not fires_on_open(th) and on_spike_floor(th, p):
					_on_spikes[id] = float(_on_spikes.get(id, 0.0)) + step
					if _on_spikes[id] >= SPIKE_STAND:
						_on_spikes.erase(id)
						_fire_spikes(id, auth)


# ================================================================== Old Pell's: spear walls, push walls, the rope lift

## A moving part's own box (it moves with the part): the push wall's block.
func _moving_box(part: MeshInstance3D, id: int) -> void:
	if part == null:
		return
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.set_meta("dungeon_thing", id)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var box := part.get_aabb()
	sh.size = box.size
	cs.shape = sh
	cs.position = box.get_center()
	body.add_child(cs)
	part.add_child(body)


## A box on a moving part that bolts hit but nobody walks into (BOX_LAYER: only bolt and E rays see it).
func _shoot_box(part: Node3D, id: int, centre: Vector3, size: Vector3) -> void:
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	body.collision_layer = Storage.BOX_LAYER
	body.collision_mask = 0
	body.set_meta("dungeon_thing", id)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = centre
	body.add_child(cs)
	part.add_child(body)


## How far out a spear wall's stakes are (0 in, 1 out) at `t` seconds into its stab.
static func spear_out(t: float) -> float:
	t = fposmod(t, SPEAR_CYCLE)
	if t < SPEAR_OUT:
		return t / SPEAR_OUT
	t -= SPEAR_OUT
	if t < SPEAR_HOLD:
		return 1.0
	t -= SPEAR_HOLD
	if t < SPEAR_BACK:
		return 1.0 - t / SPEAR_BACK
	return 0.0


## How far a spear wall's stakes stab out (m): the long ones (Orrin, F1048) reach further.
static func spear_reach(th: Dictionary) -> float:
	return SPEAR_REACH + (SPEAR_LONG if str(th.get("model", "")).ends_with("_long.glb") else 0.0)


## Is `p` (feet) in front of a spear wall, where its stakes reach when `out` of the way out?
## A "climb" wall (beside a ladder, F546) hurts anyone whose body (feet to head) meets its stakes, not only feet in front.
static func in_spears(th: Dictionary, p: Vector3, out: float) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	var low := -0.3
	var high := 1.0
	if th.prop.get("climb", false):
		low = SPEAR_ROWS_AT.x - SPEAR_DWARF
		high = SPEAR_ROWS_AT.y
	return absf(q.x) < 0.95 and q.z > 0.0 and q.z < spear_reach(th) * out + 0.35 and q.y > low and q.y < high


## Is a sleeping spear wall (prop "wake" = how near, m) woken by someone at `p`? Near it across, and not far above
## or below.
static func wakes_spears(th: Dictionary, p: Vector3) -> bool:
	var c: Vector3 = (th.xform as Transform3D).origin
	return Vector2(p.x - c.x, p.z - c.z).length() < float(th.prop.get("wake", 0.0)) and p.y > c.y - 3.0 and p.y < c.y + 2.0


## Everyone: the stakes stab out and back (the same clock everywhere); the host hurts whoever they reach.
func _move_spears(id: int, th: Dictionary, now: float, auth: GameAuthority) -> void:
	if th.prop.has("wake") and float(th.get("woke", -1.0)) < 0.0:  # asleep (F546): still, until someone comes near
		if auth and auth.is_host():
			for pid in auth.players:
				var who: Node3D = auth.players[pid].node
				if who and wakes_spears(th, who.global_position):
					print("MINE: player %d woke a spear wall" % pid)
					_ev_spears_wake.rpc(id, now)
					break
		if float(th.get("woke", -1.0)) < 0.0:
			return
	var t := now - float(th.get("woke", 0.0)) - float(th.prop.get("phase", 0.0))
	var out := spear_out(t)
	var sp := th.get("spears") as Node3D
	if sp:
		var rest: Transform3D = th.spear_rest
		sp.transform = Transform3D(rest.basis, rest.origin + Vector3(0, 0, spear_reach(th) * out))
	var was := float(th.get("out", 0.0))
	th.out = out
	if was <= 0.0 and out > 0.0 and auth:  # the thunk of the stakes (only near you)
		var me := auth.get_player(auth.local_peer_id())
		if me and me.node and me.node.global_position.distance_to(th.centre) < 14.0:
			Sfx.play("swing", th.centre, -2.0, 0.8)
	if auth == null or not auth.is_host() or out < 0.5:
		return
	var stab := int(floor(t / SPEAR_CYCLE))
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var key := "%d:%d" % [id, pid]
		if node == null or int(_spear_hit.get(key, -1)) == stab or not in_spears(th, node.global_position, out):
			continue
		_spear_hit[key] = stab
		print("MINE: player %d stabbed by a spear wall" % pid)
		# (every spike poisons: one stack, owner Dec 1, F1009; but never past one stack, F1232: Orrin's bell trap + spears killed)
		auth.hurt(pid, SPEAR_DAMAGE, {poison = DART_POISON, poison_max = 1})
		auth.tell(pid, "Sharp stakes stab out of the wall!")


## How far up a popping spike floor's spikes are (0 down, 1 up) at `t` seconds into its round (F1221): a little
## rattle up first (SPIKE_POP_PEEK), then the slam.
static func spike_pop_out(t: float) -> float:
	t = fposmod(t, SPIKE_POP_CYCLE)
	if t < SPIKE_POP_WARN:
		return SPIKE_POP_PEEK * minf(1.0, t / 0.15)
	t -= SPIKE_POP_WARN
	if t < SPIKE_POP_UP:
		return lerpf(SPIKE_POP_PEEK, 1.0, t / SPIKE_POP_UP)
	t -= SPIKE_POP_UP
	if t < SPIKE_POP_HOLD:
		return 1.0
	t -= SPIKE_POP_HOLD
	if t < SPIKE_POP_DOWN:
		return 1.0 - t / SPIKE_POP_DOWN
	return 0.0


## Is `p` (feet) on a popping spike floor (its 2 x 2 m square)?
static func on_pop_floor(th: Dictionary, p: Vector3) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	return absf(q.x) < 0.95 and absf(q.z) < 0.95 and q.y > -0.3 and q.y < 0.9


## Everyone: the spikes rattle, slam up and sink (the same clock everywhere); the host stabs whoever stands on them,
## creatures too (F1217: "I still want the enemies to get poisoned"; ghosts float over).
func _pop_spikes(id: int, th: Dictionary, now: float, auth: GameAuthority) -> void:
	var t := now - float(th.prop.get("phase", 0.0))
	var out := spike_pop_out(t)
	var held_room := String(th.prop.get("pour_room", ""))
	if held_room != "" and auth != null and auth.monsters != null:
		# F1252: the Forge Foreman's blocks: down while his pour comes and flows, and after it they wait for a fresh
		# round (which starts with the rattle), so they never slam up without the warning.
		var rnd := int(floor(t / SPIKE_POP_CYCLE))
		if auth.monsters.pour_holds_spikes(held_room):
			th.held = rnd
		if int(th.get("held", -999999)) >= rnd:
			out = 0.0
	var sp := th.get("spikes") as Node3D
	if sp:
		var rest: Transform3D = th.spike_rest
		sp.position = rest.origin + Vector3.DOWN * SPIKE_DEPTH * (1.0 - out)
	var was := float(th.get("out", 0.0))
	th.out = out
	if auth and ((was <= 0.0 and out > 0.0) or (was < 0.5 and out >= 0.5)):  # the rattle, then the clank (only near you)
		var me := auth.get_player(auth.local_peer_id())
		if me and me.node and me.node.global_position.distance_to(th.centre) < 14.0:
			if out >= 0.5:
				Sfx.play("shell_clank", th.centre, 2.0, 0.85)
			else:
				Sfx.play("clink", th.centre, -2.0, 0.6)
	if auth == null or not auth.is_host() or out < 0.5:
		return
	var stab := int(floor(t / SPIKE_POP_CYCLE))
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var key := "%d:%d" % [id, pid]
		if node == null or int(_spear_hit.get(key, -1)) == stab or not on_pop_floor(th, node.global_position):
			continue
		_spear_hit[key] = stab
		print("MINE: player %d stabbed by a spike floor" % pid)
		auth.hurt(pid, SPIKE_POP_DAMAGE, {poison = DART_POISON})  # (every spike poisons: one stack, F1009)
		auth.tell(pid, "Spikes shoot up out of the floor!")
	var mm := auth.monsters
	if mm == null:
		return
	for m in mm.monsters.values():
		var mon := m as Monster
		if mon == null or not mon.is_alive() or mon.data.get("ghost", false):
			continue
		var key := "%d:m%d" % [id, mon.get_instance_id()]
		if int(_spear_hit.get(key, -1)) == stab or not on_pop_floor(th, mon.global_position):
			continue
		_spear_hit[key] = stab
		mon.add_buildup("poison", DART_POISON)
		mon.hp -= SPIKE_POP_DAMAGE
		if mon.hp <= 0.0:
			mm._kill(mon, 0)


## Everyone: a sleeping spear wall wakes (the host saw someone come near) and stabs on from then, for good.
@rpc("authority", "call_local", "reliable")
func _ev_spears_wake(id: int, at: float) -> void:
	var th: Dictionary = db.things.get(id, {})
	if not th.is_empty() and float(th.get("woke", -1.0)) < 0.0:
		th.woke = at


# ------------------------------------------------------------------ the Shieldbearers' murder holes

## Is `p` (feet) on the floor right under the holes' 2 x 2 m slab?
static func under_murder(th: Dictionary, p: Vector3) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	return absf(q.x) < 1.0 and absf(q.z) < 1.0 and q.y > -4.5 and q.y < -1.5


## Host, every 0.1 s: whoever stands still under the holes for MURDER_STILL seconds sets them off.
func _check_murder(id: int, th: Dictionary, pid: int, p: Vector3, step: float) -> void:
	var key := "%d:%d" % [id, pid]
	if not under_murder(th, p):
		_murder_still.erase(key)
		return
	var was: Array = _murder_still.get(key, [p, 0.0])
	var still := float(was[1]) + step if (was[0] as Vector3).distance_to(p) < 0.6 * step else 0.0  # (slower than 0.6 m/s)
	_murder_still[key] = [p, still]
	if still >= MURDER_STILL and _clock - float(th.fire_t) > MURDER_WAIT + MURDER_FALL + MURDER_REST:
		print("MINE: player %d stood still under the murder holes" % pid)
		_ev_murder.rpc(id)


## Everyone: the holes rattle and drop dust (step out!), then the volley falls.
@rpc("authority", "call_local", "reliable")
func _ev_murder(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	th.fire_t = _clock
	th.vol = int(th.vol) + 1
	Sfx.play("clink", th.centre, 2.0, 0.55)
	Fx.burst(db.get_parent(), th.centre, DungeonBuild.STONE, 12, 1.5, Vector3.DOWN)


## Everyone: the arrows drop out of the holes and vanish on the floor; the host hurts whoever is still under them.
func _move_murder(id: int, th: Dictionary, auth: GameAuthority) -> void:
	var e := _clock - float(th.fire_t)
	var vl := th.get("volley") as Node3D
	if vl:
		var rest: Transform3D = th.volley_rest
		var f := clampf((e - MURDER_WAIT) / MURDER_FALL, 0.0, 1.0)
		vl.transform = Transform3D(rest.basis, rest.origin + Vector3.DOWN * MURDER_DROP * f)
		vl.visible = e < MURDER_WAIT + MURDER_FALL + 0.6 or e > MURDER_WAIT + MURDER_FALL + MURDER_REST
	if e < MURDER_WAIT + MURDER_FALL or int(th.get("landed", 0)) == int(th.vol):
		return
	th.landed = int(th.vol)
	var floor_at := (th.xform as Transform3D) * Vector3(0.0, -MURDER_DROP, 0.0)
	Sfx.play("swing", floor_at, 4.0, 1.5)
	Fx.burst(db.get_parent(), floor_at, DungeonBuild.WOOD, 10, 2.0)
	if auth == null or not auth.is_host():
		return
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node != null and under_murder(th, node.global_position):
			print("MINE: player %d hit by the murder holes' arrows" % pid)
			auth.hurt(pid, MURDER_DAMAGE)
			auth.tell(pid, "Arrows rain down out of the holes in the ceiling!")


## Everyone: a push wall fires (the host saw someone step in front of it).
@rpc("authority", "call_local", "reliable")
func _ev_push(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	th.push_t = _clock
	th.pushes = int(th.get("pushes", 0)) + 1
	Sfx.play("clink", th.centre, 2.0, 0.5)  # the click (jump back!)


## A push wall's click before the slam: PUSH_WAIT, or its prop's own "wait" (Emberdeep's Bellows Walk, F1056, owner
## Dec 2: "the pistons much faster").
static func push_wait(th: Dictionary) -> float:
	return float((th.get("prop", {}) as Dictionary).get("wait", PUSH_WAIT))


## How far out a push wall's block is (0 in, 1 out), `e` seconds after it fired (`wait`: its click first).
static func push_out(e: float, wait := PUSH_WAIT) -> float:
	if e < wait:
		return 0.0
	e -= wait
	if e < PUSH_SLAM:
		return e / PUSH_SLAM
	e -= PUSH_SLAM
	if e < PUSH_HOLD:
		return 1.0
	e -= PUSH_HOLD
	if e < PUSH_BACK:
		return 1.0 - e / PUSH_BACK
	return 0.0


## Is `p` (feet) where the block reaches when `out` of the way out?
static func in_push(th: Dictionary, p: Vector3, out: float) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	return absf(q.x) < 1.0 and q.z > -0.2 and q.z < PUSH_OUT * out + 0.45 and q.y > -0.3 and q.y < 1.2


## Everyone: the block slams out and slides back. The host throws whoever it hits (a rag doll tumble, everyone sees
## it) and hurts them.
func _move_push(id: int, th: Dictionary, auth: GameAuthority) -> void:
	var e := _clock - float(th.push_t)
	var wait := push_wait(th)
	var out := push_out(e, wait)
	var bl := th.get("block") as Node3D
	if bl:
		var rest: Transform3D = th.block_rest
		bl.transform = Transform3D(rest.basis, rest.origin + Vector3(0, 0, PUSH_OUT * out))
	var slamming := e >= wait and e < wait + PUSH_SLAM + 0.05
	if not slamming or auth == null:
		return
	var away := (th.xform as Transform3D).basis.z.normalized()
	if int(th.get("thud", 0)) != int(th.pushes):
		th.thud = int(th.pushes)
		Sfx.play("thud", th.centre, 2.0, 0.8, 18.0)
	if not auth.is_host():
		return
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var hk := "%d:%d" % [id, pid]
		if node == null or int(_push_hit.get(hk, 0)) == int(th.pushes) or not in_push(th, node.global_position, out):
			continue
		_push_hit[hk] = int(th.pushes)
		print("MINE: player %d shoved by a push wall" % pid)
		if node.has_method("big_hit"):  # (you tumble where it throws you: onto the rotten boards, which give way)
			node.big_hit(Vector3(away.x, 0.0, away.z) * PUSH_THROW)
		auth.hurt(pid, float(th.prop.get("damage", PUSH_DAMAGE)))
		auth.tell(pid, "A block slams out of the wall!")


## Everyone: the great press falls (the host saw someone on its bait plate or under it).
@rpc("authority", "call_local", "reliable")
func _ev_press(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	th.press_t = _clock
	th.presses = int(th.get("presses", 0)) + 1
	var at := (th.xform as Transform3D).origin + Vector3(0, 5.0, 0)
	Sfx.play("ambient_wood", at, 4.0, 0.55, 22.0)  # the creak of the screw (jump back!)
	Sfx.play("clink", (th.xform as Transform3D).origin, 2.0, 0.45)  # the plate's click


## Can the press fall again (it is up and has rested)?
func press_ready(th: Dictionary) -> bool:
	return _clock - float(th.press_t) > PRESS_WAIT + PRESS_SLAM + PRESS_HOLD + PRESS_RISE + PRESS_REST


## Does standing at `p` (feet) make the press fall: on a bait plate, or on its bed under it?
static func press_bait(th: Dictionary, p: Vector3) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	if absf(q.y) < 0.6 and absf(q.x) < 0.45 and absf(absf(q.z) - PRESS_PLATE_Z) < 0.45:
		return true
	return under_platen(q)


## Is `q` (feet, in the press's own metres) under the platen, where it lands? (0.3 m wider: a dwarf is 0.36 m round)
static func under_platen(q: Vector3) -> bool:
	return absf(q.x) < PRESS_HALF + 0.3 and absf(q.z) < PRESS_HALF + 0.3 and q.y > -0.4 and q.y < PRESS_DROP


## How far down the platen is (0 up, 1 landed), `e` seconds after it was baited.
static func press_down(e: float) -> float:
	if e < PRESS_WAIT:
		return 0.0
	e -= PRESS_WAIT
	if e < PRESS_SLAM:
		return pow(e / PRESS_SLAM, 2.0)  # (it falls faster and faster)
	e -= PRESS_SLAM
	if e < PRESS_HOLD:
		return 1.0
	e -= PRESS_HOLD
	if e < PRESS_RISE:
		return 1.0 - e / PRESS_RISE
	return 0.0


## Is the press landing right now (the moment that squashes)?
func press_slamming(th: Dictionary) -> bool:
	var e := _clock - float(th.press_t)
	return e >= PRESS_WAIT + PRESS_SLAM * 0.6 and e < PRESS_WAIT + PRESS_SLAM + 0.15


## Everyone: the platen falls and climbs back, the screw turning as it goes. The host squashes whoever is under it.
## While it waits it hisses now and then (the clue, with the dented floor), when you are near.
func _move_press(id: int, th: Dictionary, auth: GameAuthority) -> void:
	var e := _clock - float(th.press_t)
	var down := press_down(e)
	var shake := 0.012 * sin(e * 70.0) if e < PRESS_WAIT else 0.0  # (it shudders while the screw creaks)
	var pl := th.get("platen") as Node3D
	if pl:
		var rest: Transform3D = th.platen_rest
		pl.transform = Transform3D(rest.basis, rest.origin + Vector3(shake, -PRESS_DROP * down, 0))
	var sc := th.get("screw") as Node3D
	if sc:
		sc.transform = Transform3D(Basis(Vector3.UP, down * TAU * PRESS_TURNS), Vector3(0, -PRESS_DROP * down, 0)) \
			* (th.screw_rest as Transform3D)
	var mid := (th.xform as Transform3D).origin
	if press_ready(th) and _clock - float(th.hiss_t) > 5.0:
		th.hiss_t = _clock
		var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
		if cam and cam.global_position.distance_to(mid) < 14.0:
			Sfx.play("beetle_hiss", mid + Vector3(0, 4.5, 0), -10.0, 0.45, 14.0)
	if not press_slamming(th):
		return
	if int(th.get("thud", 0)) != int(th.presses):
		th.thud = int(th.presses)
		Sfx.play("block_thud", mid, 6.0, 0.55, 30.0)
		Sfx.play("thud", mid, 4.0, 0.6, 30.0)
		Fx.burst(db.get_parent(), mid + Vector3(0, 0.2, 0), DungeonBuild.STONE, 22, 3.5)
	if auth == null or not auth.is_host():
		return
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		var hk := "press %d:%d" % [id, pid]
		if node == null or int(_push_hit.get(hk, 0)) == int(th.presses):
			continue
		if not under_platen((th.xform as Transform3D).affine_inverse() * node.global_position):
			continue
		_push_hit[hk] = int(th.presses)
		print("MINE: player %d squashed by the great press" % pid)
		auth.hurt(pid, DungeonBuild.KILL)
		auth.tell(pid, "The great press comes down on you!")


## Host: a creature at `at`. On the press's bed it baits it too; under it as it lands, it is squashed (true).
func press_creature(at: Vector3) -> bool:
	_ensure_ids()
	for id in _press_ids:
		var th: Dictionary = db.things[id]
		if th.kind != "press":
			continue
		var q := (th.xform as Transform3D).affine_inverse() * at
		if not under_platen(q):
			continue
		if press_slamming(th):
			return true
		if press_ready(th):
			_ev_press.rpc(id)
	return false


# ------------------------------------------------------------------ Cinderhold's dropping chain bridge (F988)

@rpc("authority", "call_local", "reliable")
func _ev_drop_deck(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	th.deck_t = _clock
	th.drops = int(th.get("drops", 0)) + 1
	var at := (th.xform as Transform3D) * Vector3(0, 1.0, 2.0)
	Sfx.play("ambient_wood", at, 4.0, 0.6, 22.0)  # the planks creak
	Sfx.play("clink", at, 3.0, 0.5, 22.0)  # the chains slip


## Can the deck drop again (it is up and has rested)?
func deck_ready(th: Dictionary) -> bool:
	return _clock - float(th.deck_t) > DECK_WAIT + DECK_FALL + DECK_HOLD + DECK_RISE + DECK_REST


## Are feet at `p` on the deck's cracked plate (its front end)?
static func on_deck_plate(th: Dictionary, p: Vector3) -> bool:
	var q := (th.xform as Transform3D).affine_inverse() * p
	return absf(q.x) < 2.0 and q.z > DECK_PLATE_Z and q.z < 4.0 and q.y > -0.4 and q.y < 0.9


## How far down the deck is (0 up, 1 hanging), `e` seconds after it was set off.
static func deck_down(e: float) -> float:
	if e < DECK_WAIT:
		return 0.0
	e -= DECK_WAIT
	if e < DECK_FALL:
		return pow(e / DECK_FALL, 2.0)  # (it falls faster and faster)
	e -= DECK_FALL
	if e < DECK_HOLD:
		return 1.0
	e -= DECK_HOLD
	if e < DECK_RISE:
		return 1.0 - e / DECK_RISE
	return 0.0


## Everyone: the deck swings down on its hinge and is winched back up; its chains follow its front corners (turned and
## stretched from their pulleys). Who stands on it falls into the chasm (the chasm kills: DungeonBuild.deadly_space).
func _move_deck(th: Dictionary) -> void:
	var dk := th.get("deck") as Node3D
	if dk == null:
		return
	var e := _clock - float(th.deck_t)
	var down := deck_down(e)
	var shake := deg_to_rad(0.8) * sin(e * 60.0) if e < DECK_WAIT else 0.0  # (it shudders while it creaks)
	if down == 0.0 and shake == 0.0 and bool(th.get("deck_still", false)):
		return
	th.deck_still = down == 0.0 and shake == 0.0
	var r := Basis(Vector3.RIGHT, deg_to_rad(DECK_ANGLE) * down + shake)
	var turn := Transform3D(r, DECK_PIVOT - r * DECK_PIVOT)
	dk.transform = turn * (th.deck_rest as Transform3D)
	for i in 2:
		var ch := (th.chains as Array)[i] as Node3D
		if ch == null:
			continue
		var top: Vector3 = DECK_TOPS[i]
		var d0: Vector3 = DECK_EYES[i] - top
		var d1: Vector3 = turn * DECK_EYES[i] - top
		var a := d0.normalized()
		var k := d1.length() / d0.length() - 1.0
		var stretch := Basis(Vector3.RIGHT + a * a.x * k, Vector3.UP + a * a.y * k, Vector3.BACK + a * a.z * k)
		var axis := d0.cross(d1)
		var aim := Basis(axis.normalized(), d0.angle_to(d1)) if axis.length() > 0.0001 else Basis()
		var b := aim * stretch
		ch.transform = Transform3D(b, top - b * top) * (th.chain_rest[i] as Transform3D)
	if down > 0.95 and int(th.get("clank", 0)) != int(th.drops):
		th.clank = int(th.drops)
		var at := (th.xform as Transform3D) * Vector3(0, -3.0, 1.0)
		Sfx.play("shell_clank", at, 6.0, 0.5, 30.0)
		Sfx.play("clink", at, 4.0, 0.6, 30.0)


# ------------------------------------------------------------------ Cinderhold's folding Ash Stair (F988)

@rpc("authority", "call_local", "reliable")
func _ev_ash_fold(id: int) -> void:
	var th: Dictionary = db.things.get(id, {})
	if th.is_empty():
		return
	th.fold_t = _clock
	th.folds = int(th.get("folds", 0)) + 1
	var at := (th.xform as Transform3D) * Vector3(0, 5.0, 0)
	Sfx.play("shell_clunk", at, 5.0, 0.55, 24.0)  # the hinges crunch
	Sfx.play("clink", at, 3.0, 0.7, 24.0)


## Feet in the trap's own metres, and where its slope is under them (the slide's surface: 0 at z +5, 10 at z -5).
static func fold_slope_y(z: float) -> float:
	return 5.0 - clampf(z, -5.0, 5.0)


## Are feet at local `q` on the iron steps?
static func on_ash_fold(q: Vector3) -> bool:
	return absf(q.x) < FOLD_HALF_W and q.z > -5.3 and q.z < 5.0 and absf(q.y - fold_slope_y(q.z)) < 0.9


## Can the steps fold again (up and rested)?
func fold_ready(th: Dictionary) -> bool:
	return _clock - float(th.fold_t) > FOLD_WAIT + FOLD_TIME + FOLD_HOLD + FOLD_RISE + FOLD_REST


## How flat the steps are (0 steps, 1 a slide), `e` seconds after they were set off.
static func fold_down(e: float) -> float:
	if e < FOLD_WAIT:
		return 0.0
	e -= FOLD_WAIT
	if e < FOLD_TIME:
		return pow(e / FOLD_TIME, 2.0)
	e -= FOLD_TIME
	if e < FOLD_HOLD:
		return 1.0
	e -= FOLD_HOLD
	if e < FOLD_RISE:
		return 1.0 - e / FOLD_RISE
	return 0.0


## Host: halfway up, the steps fold; while they lie flat everyone on them slides down (hurt once a fold).
func _check_ash_fold(auth: GameAuthority, id: int, th: Dictionary, pid: int, p: Vector3) -> void:
	var q := (th.xform as Transform3D).affine_inverse() * p
	if not on_ash_fold(q):
		return
	if fold_ready(th):
		if q.z > -2.5 and q.z < 1.5:
			print("MINE: player %d stepped on the Ash Stair's iron steps" % pid)
			_ev_ash_fold.rpc(id)
		return
	if fold_down(_clock - float(th.fold_t)) < 0.5 or int((th.slid as Dictionary).get(pid, 0)) == int(th.folds):
		return
	(th.slid as Dictionary)[pid] = int(th.folds)
	print("MINE: player %d slides down the folded Ash Stair" % pid)
	auth.hurt(pid, ASH_DAMAGE)
	auth.tell(pid, "The iron steps fold flat! You slide down!")
	var xf := th.xform as Transform3D
	var x := clampf(q.x, -FOLD_HALF_W + 0.2, FOLD_HALF_W - 0.2)
	var a := xf * Vector3(x, fold_slope_y(q.z) + 0.02, clampf(q.z, -5.0, 5.0))
	var b := xf * Vector3(x, 0.25, 5.8)
	_ev_ramp_slide.rpc(pid, a, b)


@rpc("authority", "call_local", "reliable")
func _ev_ramp_slide(peer: int, a: Vector3, b: Vector3) -> void:
	var auth := GameAuthority.instance
	if auth == null or peer != auth.local_peer_id():
		return
	var me := auth.get_player(peer)
	if me and me.node and me.node.has_method("slide_down"):
		me.node.slide_down(a, b, true)


## Everyone: each step tips round its hinge (its back top edge), front down, until it lies on the slope.
func _move_ash_fold(th: Dictionary) -> void:
	var e := _clock - float(th.fold_t)
	var down := fold_down(e)
	var shake := deg_to_rad(1.5) * sin(e * 70.0) if e < FOLD_WAIT else 0.0  # (they rattle while they crunch)
	if down == 0.0 and shake == 0.0 and bool(th.get("fold_still", false)):
		return
	th.fold_still = down == 0.0 and shake == 0.0
	var r := Basis(Vector3.RIGHT, deg_to_rad(45.0) * down + shake)
	for i in FOLD_STEPS:
		var tr := (th.treads as Array)[i] as Node3D
		if tr == null:
			continue
		var pivot := Vector3(0, 0.5 * (i + 1), 4.5 - 0.5 * i)
		tr.transform = Transform3D(r, pivot - r * pivot) * (th.tread_rest[i] as Transform3D)
	if down > 0.95 and int(th.get("clank", 0)) != int(th.folds):
		th.clank = int(th.folds)
		var at := (th.xform as Transform3D) * Vector3(0, 3.0, 2.0)
		Sfx.play("shell_clank", at, 6.0, 0.7, 30.0)


# ------------------------------------------------------------------ slag drums (the Ash Stair, F1283)

## How far along its path a slag drum is and how fast it goes (x, y), `t` s into its run: it falls its drop, then
## rolls on from SLAG_V0, faster and faster. Past the end: (-1, 0), it has smashed.
static func slag_motion(th: Dictionary, t: float) -> Vector2:
	var drop := float(th.drop)
	var fall := sqrt(2.0 * drop / SLAG_G)
	if t < fall:
		return Vector2(0.5 * SLAG_G * t * t, SLAG_G * t)
	var u := t - fall
	var s := drop + SLAG_V0 * u + 0.5 * SLAG_ACCEL * u * u
	return Vector2(-1.0, 0.0) if s >= float(th.length) else Vector2(s, SLAG_V0 + SLAG_ACCEL * u)


## Where a slag drum's middle is, s m along its path (its front down the path; it turns as it rolls).
func _slag_xform(th: Dictionary, s: float) -> Transform3D:
	var t := cart_xform(th, s)
	var r := float(th.roll)
	var turn := Basis(Vector3.RIGHT, maxf(0.0, s - float(th.drop)) / r)
	return Transform3D(t.basis * turn, t.origin + t.basis.y * r)


## Everyone: each SLAG_PERIOD s a drum falls, rolls, smashes (off the shared clock); the host hurts who it meets.
func _move_slag_roll(id: int, th: Dictionary, now: float, auth: GameAuthority) -> void:
	var period := float(th.prop.get("period", SLAG_PERIOD))
	var tt := now + float(th.prop.get("phase", 0.0))
	var cyc := int(floor(tt / period))
	var m := slag_motion(th, fmod(tt, period))
	var inst := th.inst as Node3D
	if m.x < 0.0:
		if inst.visible:   # (it has just smashed at the stair's foot)
			inst.visible = false
			Sfx.fade_out(_rumble.get(id))
			_rumble.erase(id)
			if int(th.stage) == 1 and cyc == int(th.cyc):
				var at: Vector3 = th.pos
				Sfx.cut(Sfx.play("thud", at, 6.0, 0.6), 0.6)
				Sfx.play("shell_clank", at, 4.0, 0.5)
				Fx.burst(db.get_parent(), at, DungeonBuild.STONE, 22, 3.5)
			th.stage = 2
		return
	if cyc != int(th.cyc):
		th.cyc = cyc
		th.stage = 0
	var c := _slag_xform(th, m.x)
	inst.visible = true
	inst.global_transform = Transform3D(c.basis, c.origin - c.basis.y * float(th.roll))
	th.pos = c.origin
	if int(th.stage) == 0 and m.x >= float(th.drop):   # it lands: THUD, then the rumble down the stair
		th.stage = 1
		Sfx.cut(Sfx.play("thud", c.origin, 8.0, 0.5), 0.7)
		Sfx.play("shell_clank", c.origin, 3.0, 0.6)
		Fx.burst(db.get_parent(), c.origin, DungeonBuild.STONE, 14, 2.5)
		_rumble[id] = Sfx.play("beetle_rumble", c.origin, -1.0, 0.45)
	if _rumble.has(id) and _rumble[id] is Node3D and is_instance_valid(_rumble[id]):
		(_rumble[id] as Node3D).global_position = c.origin
	if auth == null or not auth.is_host() or m.x < float(th.drop):
		return
	var fwd := c.basis.z
	var flat := Vector3(fwd.x, 0.0, fwd.z).normalized()
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null or _clock - float(_swing_hit.get(pid, -100.0)) < SWING_SPARE:
			continue
		if slag_touches(c, node.global_position + Vector3.UP * 0.6):
			_swing_hit[pid] = _clock
			print("MINE: player %d hit by a slag drum" % pid)
			auth.hurt(pid, SLAG_DAMAGE)
			if node.has_method("big_hit"):
				node.big_hit(flat * 8.0 + Vector3.UP * 3.0)
	_knock_creatures(auth, func(mon: Monster) -> bool: return not mon.data.get("ghost", false) and slag_touches(c, mon.global_position + Vector3.UP * 0.6),
		flat * 9.0, "slag")


## Is point p (a body's lower middle) inside a slag drum's reach? `c` = the drum's middle (x = its length).
static func slag_touches(c: Transform3D, p: Vector3) -> bool:
	var d := p - c.origin
	var b := c.basis.orthonormalized()
	if absf(d.dot(b.x)) > SLAG_HALF:
		return false
	return Vector2(d.dot(b.y), d.dot(b.z)).length() < SLAG_REACH


## The rope lift: is it up (or on its way up)?
func lift_up(id: int) -> bool:
	return bool(_lift_state(id)[0])


func _lift_state(id: int) -> Array:
	var auth := GameAuthority.instance
	if auth == null:
		return [false, 0.0]
	var st = auth.world_state.get("dungeon_lift", {}).get(str(id), [false, 0.0])
	return st if st is Array and st.size() >= 2 else [false, 0.0]


## 0 = at the bottom, 1 = at the top (eased), at time `now`.
func lift_frac(id: int, now: float) -> float:
	var st := _lift_state(id)
	var f := clampf((now - float(st[1])) / LIFT_TIME, 0.0, 1.0)
	return smoothstep(0.0, 1.0, f if bool(st[0]) else 1.0 - f)


func lift_moving(id: int, now: float) -> bool:
	return now - float(_lift_state(id)[1]) < LIFT_TIME


## Where the platform's origin is in the world now.
func lift_pos(id: int) -> Vector3:
	var th: Dictionary = db.things[id]
	var tr: Array = th.prop.travel
	var y := lerpf(float(tr[0]), float(tr[1]), lift_frac(id, Time.get_unix_time_from_system()))
	return (th.xform as Transform3D).origin + Vector3.UP * (y - float(tr[0]))


## The lift a winch or lever calls (the nearest one).
func lift_of(call_id: int) -> int:
	var c: Vector3 = db.things[call_id].centre
	var best := -1
	var near := 16.0
	for id in db.things:
		var th: Dictionary = db.things[id]
		if th.kind == "lift":
			var o: Vector3 = (th.xform as Transform3D).origin
			var dd := Vector2(c.x - o.x, c.z - o.z).length()
			if dd < near:
				best = id
				near = dd
	return best


## Calling from `at`: should the lift come up (true) or down (false)? (the end nearer `at`)
func lift_end_near(lift: int, at: Vector3) -> bool:
	var th: Dictionary = db.things[lift]
	var tr: Array = th.prop.travel
	var low := (th.xform as Transform3D).origin.y
	var high := low + float(tr[1]) - float(tr[0])
	return absf(at.y - high) < absf(at.y - low)


## Host: send the lift up or down (not while it is moving), for everyone (world_state: saved, sent to friends).
func send_lift(lift: int, up: bool, peer_id: int) -> void:
	var auth := GameAuthority.instance
	var now := Time.get_unix_time_from_system()
	if lift_moving(lift, now):
		auth.tell(peer_id, "The lift is moving.")
		return
	if lift_up(lift) == up:
		return
	var all: Dictionary = auth.world_state.get("dungeon_lift", {}).duplicate()
	all[str(lift)] = [up, now]
	auth.world_state["dungeon_lift"] = all
	print("MINE: the rope lift goes %s" % ("up" if up else "down"))
	auth._ev_state.rpc(auth.world_state)


## Everyone: the platform rides along its shaft; the hoist rope reaches up to the winch's drum, which turns.
func _move_lift(id: int, th: Dictionary, now: float) -> void:
	var tr: Array = th.prop.travel
	var f := lift_frac(id, now)
	var rise := (float(tr[1]) - float(tr[0])) * f
	var rest: Transform3D = th.rest
	(th.inst as Node3D).transform = Transform3D(rest.basis, rest.origin + Vector3.UP * rise)
	th.rise = rise  # (silent: owner, Nov 20, "definitely remove the sound from the lift")
	var winch := int(th.get("winch", -2))
	if winch == -2:  # (found once: the winch over this shaft)
		winch = -1
		for wid in db.things:
			var w: Dictionary = db.things[wid]
			if w.kind == "lift_call" and w.get("drum") != null and lift_of(wid) == id:
				winch = wid
		th.winch = winch
	var rope := th.get("rope") as MeshInstance3D
	if winch >= 0 and rope:
		var drum_y: float = (db.things[winch].xform as Transform3D).origin.y + LIFT_DRUM
		var foot_y: float = (th.xform as Transform3D).origin.y + rise + LIFT_RING
		var box := rope.get_aabb()
		var k := clampf((drum_y - foot_y) / maxf(box.size.y, 0.01), 0.02, 20.0)
		var rr: Transform3D = th.rope_rest
		var bottom := box.position.y
		rope.transform = Transform3D(rr.basis.scaled_local(Vector3(1.0, k, 1.0)), rr.origin + Vector3.UP * (bottom - bottom * k))
		var drum := db.things[winch].get("drum") as Node3D
		if drum:  # (it turns as the rope winds on: a 0.13 m drum)
			var dr: Transform3D = db.things[winch].drum_rest
			var turn := Transform3D(Basis(Vector3(0, 0, 1), rise / 0.13), Vector3.ZERO)
			var piv := Transform3D(Basis(), LIFT_DRUM_AXIS)
			drum.transform = piv * turn * piv.affine_inverse() * dr
