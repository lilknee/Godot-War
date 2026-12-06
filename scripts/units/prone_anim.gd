class_name ProneAnim
extends RefCounted








































const DIR: = "res://Assets/prone/"






enum Role{LOOP, DOWN, UP, TURN, SHUFFLE, ROLL, START, STOP, FIRE, RELOAD, HIT, THROW, 
	RECLINE, RECLINED, RECLINE_UP}









enum Carry{BOTH, RIGHT, LEFT, CRAWL}



const TAKES: = {



	"idle": {"file": "Prone Idle.fbx", "role": Role.LOOP, "loop": true}, 


	"crawl": {"file": "Prone Forward.fbx", "role": Role.LOOP, "loop": true, 
		"carry": Carry.CRAWL}, 

	"crawl_back": {"file": "Crawl Backwards In Prone.fbx", "role": Role.LOOP, 
		"loop": true, "carry": Carry.CRAWL}, 

	"creep_back": {"file": "Moving Backward In Prone Position.fbx", 
		"role": Role.LOOP, "loop": true, "carry": Carry.CRAWL}, 



	"from_crouch": {"file": "Crouch To Prone.fbx", "role": Role.DOWN}, 


	"from_kneel": {"file": "Rifle Kneel To Prone.fbx", "role": Role.DOWN}, 

	"to_crouch": {"file": "Prone To Crouch.fbx", "role": Role.UP}, 

	"to_kneel": {"file": "Rifle Prone To Kneel.fbx", "role": Role.UP}, 

	"turn_l": {"file": "Prone Left Turn.fbx", "role": Role.TURN, "unyaw": true}, 
	"turn_r": {"file": "Prone Right Turn.fbx", "role": Role.TURN, "unyaw": true}, 
	"shuffle_l": {"file": "Prone Left Shuffle.fbx", "role": Role.SHUFFLE}, 
	"shuffle_r": {"file": "Prone Right Shuffle.fbx", "role": Role.SHUFFLE}, 

	"roll_r": {"file": "Prone Roll Slow.fbx", "role": Role.ROLL}, 
	"roll_r_fast": {"file": "Prone Roll Fast.fbx", "role": Role.ROLL}, 
	"roll_l": {"file": "Prone Roll Slow.fbx", "role": Role.ROLL, "reverse": true}, 
	"roll_l_fast": {"file": "Prone Roll Fast.fbx", "role": Role.ROLL, "reverse": true}, 

	"back_start": {"file": "Prone Backwards Start.fbx", "role": Role.START, 
		"carry": Carry.CRAWL}, 

	"back_stop": {"file": "Prone Backwards Stop.fbx", "role": Role.STOP, 
		"window": Vector2(0.0, 1.0), "carry": Carry.CRAWL}, 

	"crawl_stop": {"file": "Prone Forward Stop.fbx", "role": Role.STOP, 
		"window": Vector2(0.0, 1.1), "carry": Carry.CRAWL}, 




	"fire": {"file": "Prone Firing Rifle.fbx", "role": Role.FIRE}, 
	"fire_heavy": {"file": "Prone Firing Rifle Heavy.fbx", "role": Role.FIRE}, 


	"reload": {"file": "Prone Reloading.fbx", "role": Role.RELOAD, 
		"window": Vector2(0.1, 6.2), "carry": Carry.RIGHT}, 

	"hit": {"file": "Rifle Prone Hit Reaction.fbx", "role": Role.HIT, 
		"window": Vector2(0.0, 1.1)}, 


	"throw": {"file": "Prone Throw Grenade.fbx", "role": Role.THROW, 
		"carry": Carry.LEFT}, 








	"run_dive": {"file": "res://Assets/fluid/run_to_prone.res", "role": Role.DOWN}, 


	"step_down": {"file": "res://Assets/fluid/stand_to_prone.res", "role": Role.DOWN}, 



	"recline": {"file": "res://Assets/fluid/recline_drop.res", "role": Role.RECLINE}, 
	"recline_r": {"file": "res://Assets/fluid/recline_drop_r.res", "role": Role.RECLINE}, 



	"recline_stand": {"file": "res://Assets/fluid/recline_stand.res", "role": Role.RECLINE}, 
	"recline_stand_r": {"file": "res://Assets/fluid/recline_stand_r.res", "role": Role.RECLINE}, 
	"prone_recline": {"file": "res://Assets/fluid/prone_to_recline.res", 
		"role": Role.RECLINE, "unyaw": true}, 
	"recline_idle": {"file": "res://Assets/fluid/recline_idle.res", "role": Role.RECLINED, 
		"loop": true}, 
	"recline_up": {"file": "res://Assets/fluid/recline_up.res", "role": Role.RECLINE_UP}, 
}



const ORDER: Array[String] = ["idle", "crawl", "crawl_back", "creep_back", 
	"from_crouch", "from_kneel", "to_crouch", "to_kneel", "turn_l", "turn_r", 
	"shuffle_l", "shuffle_r", "roll_r", "roll_r_fast", "roll_l", "roll_l_fast", 
	"back_start", "back_stop", "crawl_stop", "fire", "fire_heavy", "reload", 
	"hit", "throw", 

	"run_dive", "step_down", "recline", "recline_r", "prone_recline", 
	"recline_idle", "recline_up", "recline_stand", "recline_stand_r"]


const AUTHORED: Array[String] = ["run_dive", "step_down", "recline", "recline_r", 
	"prone_recline", "recline_idle", "recline_up", "recline_stand", "recline_stand_r"]


const KEEP_REF: = "walking_gun"



static var enabled: = not UserArgs.args.has("--noprone")


static var fluid_on: = not UserArgs.args.has("--nofluidtakes")

static var _takes: = {}
static var _built: = false
static var _summary: = "no prone takes"



static func takes() -> Dictionary:
	if _built:
		return _takes
	_built = true
	if not enabled:
		_summary = "prone takes off (--noprone)"
		return _takes
	for key in ORDER:
		if not fluid_on and AUTHORED.has(key):
			continue
		var row: Dictionary = TAKES[key]
		var opts: = {
			"loop": bool(row.get("loop", false)), 
			"unyaw": bool(row.get("unyaw", false)), 
			"reverse": bool(row.get("reverse", false)), 
		}
		var file: = str(row["file"])
		var c: = FluidTake.prepare(key, file if file.begins_with("res://") else DIR + file, 
			row.get("window", Vector2.ZERO), opts)
		if c != null:
			c.baked = StringName("prone_" + key)
			c.baked_len = c.length
			_takes[key] = c
	_summary = "%d of %d prone takes" % [_takes.size(), ORDER.size()]
	return _takes


static func summary() -> String:
	return _summary


static func take(key: String) -> FluidTake:
	return takes().get(key, null)


static func role_of(key: String) -> int:
	return int((TAKES.get(key, {}) as Dictionary).get("role", -1))


static func carry_of(key: String) -> int:
	return int((TAKES.get(key, {}) as Dictionary).get("carry", Carry.BOTH))




static func can_recline() -> bool:
	var t: = takes()
	return t.has("recline") and t.has("recline_idle") and t.has("recline_up")




static func ready() -> bool:
	var t: = takes()
	for key in ["idle", "crawl", "from_kneel", "from_crouch", "to_crouch", "to_kneel"]:
		if not t.has(key):
			return false
	return true





static func extend(lib: AnimationLibrary) -> void :
	var t: = takes()
	if t.is_empty():
		return
	if not lib.has_animation(KEEP_REF):
		push_error("prone: the library has no '%s' to read its bones off" % KEEP_REF)
		return
	var keep: = {}
	var ref: Animation = lib.get_animation(KEEP_REF)
	for tr in ref.get_track_count():
		keep[str(ref.track_get_path(tr)).get_slice(":", 1)] = true
	for key in ORDER:
		var c: FluidTake = t.get(key, null)
		if c == null:
			continue
		var a: = c.bake(c.baked, keep)
		if a != null:
			lib.add_animation(c.baked, a)





static var _chest: = {}

static func chest_phase(c: FluidTake) -> float:
	if c == null:
		return 1.0
	if _chest.has(c.key):
		return _chest[c.key]
	var p: = 0.55
	for k in FluidTake.SAMPLES:
		var x: = float(k) / float(FluidTake.SAMPLES - 1)
		if x > 0.12 and c.head_at(x) < 0.45:
			p = x
			break
	TickCrew.keep(_chest, c.key, p)
	return p



static func clip_index(c: FluidTake) -> int:
	if c == null:
		return 0
	var i: = ORDER.find(c.key)
	return i + 1 if i >= 0 else 0


static func clip_at(i: int) -> FluidTake:
	if i <= 0 or i > ORDER.size():
		return null
	return take(ORDER[i - 1])




static func describe() -> String:
	var out: = []
	for key in ORDER:
		var c: FluidTake = takes().get(key, null)
		if c == null:
			out.append("%-12s MISSING" % key)
			continue
		out.append("%-12s %5.2f s  travel %.2f m (%.3f m/s)  turn %+6.1f deg  hips %.2f->%.2f  head %.2f->%.2f"
			%[key, c.length, c.travel_m, c.speed, rad_to_deg(c.yaw_total), 
				c.hips_at(0.0), c.hips_at(1.0), c.head_at(0.0), c.head_at(1.0)])
	return "\n".join(out)
