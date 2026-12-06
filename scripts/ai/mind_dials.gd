class_name MindDials
extends RefCounted























static var enabled: bool = not UserArgs.args.has("--nominddials")

enum Part{LOOK, THINK, ACT, SQUAD, NADE, SCREEN, AIR, WRONG, ROUTE}
const N: = 9


const MAX_DT: = 2.0


const PARTS: = [
	["look", "LOOKING", &"perceive", "who he can see and hear: his contacts kept fresh", "looks"], 
	["think", "DECIDING", &"think", "what next: cover, advance, peek, pull back, the order", "decisions"], 
	["act", "ACTING", &"act", "every tick: aim, fire, peek, hold his spot, walk the plan", "ticks"], 
	["squad", "THE SECTION", &"squad", "the section's plan: who covers whom, fire and move, rescues", "plans"], 
	["nade", "GRENADE WATCH", &"b_nade", "a live grenade by him: the dive, the throw back", "ticks"], 
	["screen", "SMOKE", &"b_screen", "smoke laid before a crossing", "ticks"], 
	["air", "AIR WATCH", &"b_air", "rifles up at aircraft and drones, the missile man's look", "ticks"], 
	["wrong", "WRONG-SIDE COUNT", &"b_wrong", "a number for the tests only: nothing he does reads it", "counts"], 
	["route", "ROUTES", &"path", "the routes the men ask for; a man refused asks again", "routes"], 
]

const ACT_SCOPES: = [["his cover's slot", &"act_slot"], ["in cover", &"act_cover"], ["peeking", &"act_peek"], 
	["lying down", &"act_prone"], ["last stand", &"act_last"], ["moving", &"act_move"], ["other jobs", &"act_other"]]


static var rate: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]

static var runs: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]



static var asked: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]

static var on: = false

static var watching: = false

static var gen: = 0
static var _route_acc: = 0.0



static var rows: Array = []
static var fight: = {}
static var act_detail: Array = []

static var rounds_ms: = 0.0
static var _runs_last: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
static var _at_full: Array[float] = [-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0]
static var _rounds_last: = -1
static var _read_us: = 0




static func usable() -> bool:
	return enabled and Net.role == Net.Role.OFF



static func set_rate(p: int, k: float) -> void :
	if p < 0 or p >= N or not usable():
		return
	rate[p] = clampf(k, 0.0, 1.0)
	_recheck()



static func set_all(k: float) -> void :
	if not usable():
		return
	for p in N:
		rate[p] = clampf(k, 0.0, 1.0)
	_recheck()



static func watch(yes: bool) -> void :
	watching = yes and enabled
	_recheck()



static func reset() -> void :
	for p in N:
		rate[p] = 1.0
	watching = false
	_route_acc = 0.0
	_recheck()



static func off(p: int) -> bool:
	return rate[p] <= 0.0



static func full() -> bool:
	for k in rate:
		if k < 1.0:
			return false
	return true


static func _recheck() -> void :
	var was: = on
	on = enabled and (watching or not full())
	if on != was:
		gen += 1




static func route_due() -> bool:
	var k: float = rate[Part.ROUTE]
	asked[Part.ROUTE] += 1
	if k >= 1.0:
		return true
	_route_acc += k
	if _route_acc < 1.0:
		return false
	_route_acc -= 1.0
	return true




static func read(d: Dictionary, frames: int, g: Game) -> void :
	var now: = Time.get_ticks_usec()
	var secs: = float(now - _read_us) * 1e-06 if _read_us > 0 else 0.0
	_read_us = now
	var per: = 0.001 / float(maxi(frames, 1))
	var t: = tally(g)
	var men: = maxi(int(t.get("men", 0)), 1)
	var out: Array = []
	for p in N:
		var ms: = float(int(d.get(PARTS[p][2], 0))) * per
		var n: int = runs[p] - _runs_last[p]
		_runs_last[p] = runs[p]
		var each: = float(n) / secs / float(men) if secs > 0.05 else 0.0
		if rate[p] >= 1.0 and secs > 0.05:
			_at_full[p] = each if _at_full[p] < 0.0 else lerpf(_at_full[p], each, 0.35)
		out.append([ms, each, _at_full[p], rate[p]])
	rows = out
	var ad: Array = []
	for a in ACT_SCOPES:
		ad.append([String(a[0]), float(int(d.get(a[1], 0))) * per])
	act_detail = ad
	rounds_ms = float(int(d.get(&"act_rounds", 0))) * per
	var rounds: = int(t.get("rounds", 0))
	t["rounds_s"] = float(rounds - _rounds_last) / secs if _rounds_last >= 0 and secs > 0.05 else 0.0
	_rounds_last = rounds
	fight = t



static func begin() -> void :
	for p in N:
		_runs_last[p] = runs[p]
		_at_full[p] = -1.0
	_rounds_last = -1
	_read_us = 0
	rows = []
	fight = {}
	act_detail = []





static func tally(g: Game) -> Dictionary:
	var men: = 0
	var cover: = 0
	var peek: = 0
	var prone: = 0
	var last: = 0
	var moving: = 0
	var target: = 0
	var down: = 0
	if g != null:
		for s in g.soldiers:
			if not is_instance_valid(s) or s.is_queued_for_deletion():
				continue
			if s.dead or s.downed:
				down += 1
				continue
			var b = s.brain
			if b == null or not is_instance_valid(b):
				continue
			men += 1
			match int(b.state):
				SoldierBrain.State.IN_COVER:
					cover += 1
				SoldierBrain.State.PEEK:
					peek += 1
				SoldierBrain.State.PRONE:
					prone += 1
				SoldierBrain.State.LAST_STAND:
					last += 1
				SoldierBrain.State.ADVANCE, SoldierBrain.State.MOVE_TO_COVER, SoldierBrain.State.REPOSITION, \
				SoldierBrain.State.MANOEUVRE, SoldierBrain.State.WITHDRAW:
					moving += 1
			if b.has_target():
				target += 1
	var wait: = 0.0
	if g != null and g.ai_scheduler != null:
		wait = float(g.ai_scheduler.max_age_ms)
	return {"men": men, "cover": cover, "peek": peek, "prone": prone, "last": last, "moving": moving, 
		"target": target, "down": down, 
		"rounds": int(g._shot_q_rounds) if g != null else 0, "wait_ms": wait}
