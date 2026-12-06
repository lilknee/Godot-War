class_name RtsBook
extends RefCounted





































































static var on: = not UserArgs.args.has("--nobook")


const LESSONS: = {
	"armour": {"flag": "--nobookarmour", "fact": "armour_s"}, 
	"roads": {"flag": "--nobookroads", "fact": "raid_s"}, 
	"air": {"flag": "--nobookair", "fact": "air_s"}, 
	"finish": {"flag": "--nobookfinish", "fact": ""}, 
	"hulls": {"flag": "--nobookhulls", "fact": ""}, 

	"flags": {"flag": "--nobookflags", "fact": "flags_s"}, 
}
const BOOK_PATH: = "res://Assets/ai/general_book.json"
const MEMORY_PATH: = "user://general_memory.json"
const MEMORY_VERSION: = 1

const KEEP: = 12
const PRIOR_MATCHES: = 2.0

const LIKELY: = 0.5

const LONG_ENOUGH: = 600.0

const SAVE_EVERY: = 90.0


const ARMOUR_LEAD: = 100.0
const ROADS_LEAD: = 90.0
const AIR_LEAD: = 120.0




const LATE_GRACE: = 120.0
static var late_on: bool = not UserArgs.args.has("--oldbooklate")



const HULL_MINUTES: Array[int] = [5, 10, 15, 20, 30]
const DEFAULT_HULLS: = {5: 0, 10: 1, 15: 2, 20: 3, 30: 5}
const HULLS_SAVE_MUL: = 2.0


const DEFAULTS: = {
	"armour_s": {"share": 0.89, "q1": 378.0, "med": 492.0}, 
	"raid_s": {"share": 0.71, "q1": 510.0, "med": 654.0}, 
	"push_s": {"share": 0.71, "q1": 198.0, "med": 378.0}, 
	"air_s": {"share": 0.33, "q1": 702.0, "med": 1020.0}, 
	"guns_s": {"share": 0.45, "q1": 600.0, "med": 822.0}, 
	"tank_s": {"share": 0.67, "q1": 612.0, "med": 780.0}, 


	"flags_s": {"share": 0.0, "q1": 420.0, "med": 600.0}, 
}

static var _book: = {}
static var _book_read: = false

var cmd = null
var game: Node = null
var net: SupplyNet = null

var memory: = {}
var _memory_path: = ""

var _facts: = {}
var _peak: = {}
var _bases_peak: = {}
var _id: = ""
var _save_t: = - INF
var _writing: = -1
var _dirty: = false

var acted: = {}






static func book() -> Dictionary:
	if _book_read:
		return _book
	_book_read = true
	_book = {}
	if FileAccess.file_exists(BOOK_PATH):
		var f: = FileAccess.open(BOOK_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary and int((parsed as Dictionary).get("version", 0)) == 1:
				_book = parsed
	return _book



static func fact(name: String, size: = "") -> Dictionary:
	var b: = book()
	var by: Dictionary = b.get("by_size", {})
	if size != "" and by.has(size) and (by[size] as Dictionary).has(name):
		return by[size][name]
	var facts: Dictionary = b.get("facts", {})
	if facts.has(name):
		return facts[name]
	return DEFAULTS.get(name, {})


static func lesson_on(name: String) -> bool:
	if not on or not LESSONS.has(name):
		return false
	return not UserArgs.args.has(String((LESSONS[name] as Dictionary).flag))




static func _memory_arg() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--bookmemory="):
			return a.trim_prefix("--bookmemory=")
	return ""



static func memory_wanted() -> bool:
	if not on or UserArgs.args.has("--nobookmemory"):
		return false
	if _memory_arg() != "":
		return true
	if DisplayServer.get_name() == "headless":
		return false
	var loop: = Engine.get_main_loop()
	return loop == null or loop.get_script() == null


func setup(c) -> void :
	cmd = c
	game = c.game
	net = c.net
	_id = "%d-%d" % [int(Time.get_unix_time_from_system()), int(game.cfg.map_seed) if game != null and game.cfg != null else 0]
	memory = {"version": MEMORY_VERSION, "matches": []}
	if not memory_wanted():
		return
	_memory_path = _memory_arg() if _memory_arg() != "" else MEMORY_PATH
	if not FileAccess.file_exists(_memory_path):
		return
	var f: = FileAccess.open(_memory_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary and int((parsed as Dictionary).get("version", 0)) == MEMORY_VERSION\
	and (parsed as Dictionary).get("matches") is Array:
		memory = parsed


func _size() -> String:
	if game == null or game.cfg == null:
		return ""
	return String(game.cfg.scale_label()).to_upper()



func _past() -> Array:
	var out: Array = []
	for m in memory.get("matches", []):
		if m is Dictionary and String((m as Dictionary).get("id", "")) != _id:
			out.append(m)
	return out







func expect(name: String) -> Dictionary:
	var bf: = fact(name, _size())
	var p0: float = float(bf.get("share", 0.0))
	var t0: float = float(bf.get("q1", 0.0))

	var med: float = float(bf.get("med", t0))
	var late: float = float(bf.get("q3", med + maxf(med - t0, 0.0)))
	var n: = 0
	var seen: Array = []
	for m: Dictionary in _past():
		var facts: Dictionary = m.get("facts", {})
		if facts.has(name):
			n += 1
			seen.append(float(facts[name]))
		elif float(m.get("dur", 0.0)) >= maxf(LONG_ENOUGH, t0):
			n += 1
	if n == 0:
		return {"p": p0, "t": t0, "n": 0, "late": late}
	var w: float = float(n) / (float(n) + PRIOR_MATCHES)
	var p1: float = float(seen.size()) / float(n)
	var t1: float = t0
	if not seen.is_empty():
		seen.sort()
		t1 = float(seen[int(floor(float(seen.size() - 1) * 0.25))])

	var t2: float = lerpf(t0, t1, w)
	return {"p": lerpf(p0, p1, w), "t": t2, "n": n, "late": late + (t2 - t0)}



func due(team: int, name: String, lead: float) -> bool:
	if not on or cmd == null or cmd.economy == null:
		return false
	var e: = expect(name)
	if float(e.p) < LIKELY or float(e.t) <= 0.0:
		return false
	var mt: float = cmd.economy.match_t(team)
	if late_on and mt > float(e.get("late", INF)) + LATE_GRACE:
		return false
	return mt >= float(e.t) - lead



func lesson_due(team: int, lesson: String, lead: float) -> bool:
	if not lesson_on(lesson):
		return false
	var name: = String((LESSONS[lesson] as Dictionary).fact)
	if (_facts.get(team, {}) as Dictionary).has(name):
		return false
	if not due(team, name, lead):
		return false
	acted[lesson] = int(acted.get(lesson, 0)) + 1
	return true





func finish_floor() -> float:
	if not lesson_on("finish"):
		return 0.0
	var best: = 0.0
	var rows: = _past()
	for i in range(maxi(rows.size() - 3, 0), rows.size()):
		var c: Dictionary = (rows[i] as Dictionary).get("close", {})
		if int(c.get("fails", 0)) > int(c.get("taken", 0)):
			best = maxf(best, float(c.get("floor", 0.0)))
	if best > 0.0:
		acted["finish"] = 1
	return best





func hull_floor(team: int) -> int:
	if not lesson_on("hulls") or cmd == null or cmd.economy == null:
		return 0
	var t: float = cmd.economy.match_t(team)
	var curve: Dictionary = book().get("hulls", {})
	var n: = 0
	for m: int in HULL_MINUTES:
		if t < float(m) * 60.0:
			break
		n = int(DEFAULT_HULLS[m])
		var row: Variant = curve.get(str(m))
		if row is Dictionary and (row as Dictionary).get("player") is Array\
		and ((row as Dictionary).player as Array).size() >= 2:
			n = int(((row as Dictionary).player as Array)[1])
	if n < 1 and (_facts.get(team, {}) as Dictionary).has("armour_s"):
		n = 1
	return n




func _hulls_now(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and not v.is_logistics()\
		and v.heli == null:
			n += 1
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			for k: int in fac.queue:
				if k >= 0 and not (k in [Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, 
						Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR]):
					n += 1
	if cmd._by_radar(team):
		n += net.pending_calls(team)
	return n






func hulls_answer(team: int, p: CommanderPersonality, hold: float, income: float) -> String:
	var want: = hull_floor(team)
	if want <= 0:
		return ""
	if net.producer(team, Facility.Kind.FACTORY) == null\
	and not (cmd._by_radar(team) and net.radar_of(team) != null):
		return ""

	want = mini(want, mini(int(floor(float(cmd._bases(team)) * RtsCommander.HULLS_PER_BASE)), 
		1 + int(floor(float(cmd._men(team)) / 10.0))))
	if _hulls_now(team) >= want:
		return ""
	if cmd._order_armour(team, p, hold, false):
		acted["hulls"] = int(acted.get("hulls", 0)) + 1
		return "hull"
	var cost: float = cmd._unit_cost(Facility.Kind.FACTORY, Vehicle.Kind.APC, team)
	var crew: int = SupplyNet.men_for(Facility.Kind.FACTORY, Vehicle.team_kind(Vehicle.Kind.APC, team))
	if cost > 0.0 and net.balance(team) < cost + hold and net.has_men(team, crew)\
	and cmd.economy._within(team, cost, hold, income, HULLS_SAVE_MUL):
		return "save"
	return ""







func observe(team: int) -> void :
	if not on or cmd == null or cmd.economy == null:
		return
	var t: float = cmd.economy.match_t(team)
	var facts: Dictionary = _facts.get(team, {})
	var opp: RtsOpponent = cmd.opponent(team)
	if not facts.has("armour_s") and cmd._armour_threat(team) > 0:
		facts["armour_s"] = snappedf(t, 1.0)
	if not facts.has("raid_s") and (net.lorries_lost(team) > 0 or not opp.lorries_lost.is_empty()):
		facts["raid_s"] = snappedf(t, 1.0)
	if not facts.has("air_s") and opp.has("AIR"):
		facts["air_s"] = snappedf(t, 1.0)
	if not facts.has("guns_s") and opp.has("ARTY"):
		facts["guns_s"] = snappedf(t, 1.0)
	if cmd.brain != null:
		if not facts.has("push_s") and not (cmd.brain._pushes.get(team, {}) as Dictionary).is_empty():
			facts["push_s"] = snappedf(t, 1.0)
		_peak[team] = maxf(float(_peak.get(team, 0.0)), 
			RtsEstimator.men_equiv(cmd.brain.intel.mix_all(team)))

	if not facts.has("flags_s") and cmd.war != null:
		var held: Array = cmd.war.points_held(team)
		if int(held[1]) > int(held[0]):
			facts["flags_s"] = snappedf(t, 1.0)
	var bases: int = cmd._bases(team)
	_bases_peak[team] = maxi(int(_bases_peak.get(team, 0)), bases)
	if not facts.has("base_lost_s") and bases < int(_bases_peak[team]):
		facts["base_lost_s"] = snappedf(t, 1.0)
	_facts[team] = facts
	_dirty = true
	var now: float = cmd._now()
	if _memory_path != "" and now - _save_t >= SAVE_EVERY:
		save()





func _row() -> Dictionary:
	if game == null or game.cfg == null:
		return {}
	var team: = -1
	var people: = false
	var generals: = 0
	for t in game.cfg.teams:
		if game.has_method(&"human_team") and bool(game.human_team(t)):
			people = true
		else:
			generals += 1
			if team < 0 and _facts.has(t):
				team = t
	if team < 0 or not people or generals != 1:
		return {}
	var c: = {}
	if cmd.brain != null and cmd.brain.closer != null:
		c = cmd.brain.closer.tally(team)
	var over: = ""
	if bool(game.get("match_over")):
		over = "won" if int(game.get("winner")) == team else "lost"
	return {"id": _id, "day": Time.get_date_string_from_system(), "size": _size(), 
		"dur": snappedf(cmd.economy.match_t(team), 1.0), "facts": _facts[team], 
		"peak": snappedf(float(_peak.get(team, 0.0)), 0.1), "close": c, "over": over}




func save(wait: = false) -> void :
	if _memory_path == "" or not _dirty:
		return

	if load("res://scripts/modes/skirmish_lab.gd").is_lab_match(game):
		return
	if _writing >= 0:
		if not wait and not WorkerThreadPool.is_task_completed(_writing):
			return
		WorkerThreadPool.wait_for_task_completion(_writing)
		_writing = -1
	var row: = _row()
	if row.is_empty():
		return
	var rows: = _past()
	rows.append(row)
	while rows.size() > KEEP:
		rows.pop_front()
	memory = {"version": MEMORY_VERSION, "matches": rows}
	_save_t = cmd._now()
	_dirty = false
	var text: = JSON.stringify(memory)
	if wait:
		_write_job(_memory_path, text)
	else:
		_writing = WorkerThreadPool.add_task(_write_job.bind(_memory_path, text), false, "general memory")




static func _write_job(path: String, text: String) -> void :
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()



func finish() -> void :
	_dirty = _dirty or not _facts.is_empty()
	save(true)





func summary(team: int) -> String:
	if not on:
		return ""
	var parts: = PackedStringArray()
	for name: String in ["armour_s", "raid_s", "air_s"]:
		var e: = expect(name)
		parts.append("%s %d%%@%d:%02d" % [name.trim_suffix("_s"), roundi(float(e.p) * 100.0), 
			int(float(e.t)) / 60, int(float(e.t)) % 60])
	var a: = PackedStringArray()
	for k: String in acted:
		a.append("%s=%d" % [k, int(acted[k])])
	var seen: = PackedStringArray()
	var facts: Dictionary = _facts.get(team, {})
	for k: String in facts:
		seen.append("%s@%d:%02d" % [k.trim_suffix("_s"), int(float(facts[k])) / 60, int(float(facts[k])) % 60])
	return "book[%s | met %d | acted %s | saw %s]" % [" ".join(parts), _past().size(), 
		",".join(a) if not a.is_empty() else "-", ",".join(seen) if not seen.is_empty() else "-"]
