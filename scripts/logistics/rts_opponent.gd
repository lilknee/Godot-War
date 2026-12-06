class_name RtsOpponent
extends RefCounted

































const TAGS: Array[String] = ["ARMOUR_HEAVY", "AIR", "STATIC", "RAIDER", "RUSHER", 
	"TURTLE", "ARTY", "DRONES"]


const RUSH_BY: = 120.0

const TURTLE_AFTER: = 240.0

const LEDGER_HALF_LIFE: = 300.0

const AXIS_SAME: = 0.35

const SAVE_PATH: = "user://general.json"
const SAVE_VERSION: = 1

var game: Node = null
var net: SupplyNet = null
var team: = 0
var pic: RtsPicture = null


var tags: = {}

var ledger: Array = []





var lorries_lost: Array = []





var raiders: Array = []
const RAIDER_LIFE: = 150.0


const MORTAR_ARTY: = 3
static var arty_mortars_on: = not UserArgs.args.has("--oldartytag")

var history: = {}















static var supply_guard: = not UserArgs.args.has("--oldsupplyguard")



var _counted: = {}




static func guard_on() -> bool:
	return supply_guard and RtsCommander.answer_on and RtsBrain.on

var _first_contact: = -1.0
var _t0: = 0.0
var _saved: = false
var _eff: CommanderPersonality = null
var _eff_key: = ""


func setup(g: Node, n: SupplyNet, in_team: int, picture: RtsPicture) -> void :
	game = g
	net = n
	team = in_team
	pic = picture
	_t0 = _now()
	_load()





func update() -> void :
	if pic == null or game == null:
		return
	var now: = _now()
	var since: = now - _t0
	var kinds: = pic.hull_kinds()
	var fighting: = 0
	var arty: = false
	for k in kinds:
		if k == Vehicle.Kind.TRUCK:
			continue
		if k == Vehicle.Kind.GRAD or k == Vehicle.Kind.ARTILLERY or k == Vehicle.Kind.TOS or k == Vehicle.Kind.BM13\
		or k == Vehicle.Kind.SCUD:
			arty = true
		fighting += int(kinds[k])
	_mark("ARMOUR_HEAVY", fighting >= 3, now)

	var air: = pic.aircraft_bearing != Vector3.INF
	for k in kinds:
		if int(k) >= 0 and int(k) < Vehicle.ROLE.size() and Vehicle.ROLE[int(k)] == Vehicle.Kind.HIND:
			air = true
	_mark("AIR", air, now)
	var comp: = pic.composition()




	_mark("ARTY", arty or _arty_from(comp), now)
	_mark("DRONES", int(comp.get(SoldierClass.Kind.DRONE, 0)) >= 1, now)
	var static_n: = pic.works.size()
	_mark("STATIC", static_n >= 2 or pic.trench.size() >= 30, now)
	if _first_contact < 0.0 and not pic.contacts.is_empty():
		_first_contact = since
	_mark("RUSHER", _first_contact >= 0.0 and _first_contact < RUSH_BY, now)
	_mark("TURTLE", since > TURTLE_AFTER and not _seen_forward(), now)
	for e in lorries_lost.duplicate():
		if now - float(e. when ) > 240.0:
			lorries_lost.erase(e)
	for r in raiders.duplicate():
		if now - float(r. when ) > RAIDER_LIFE:
			raiders.erase(r)
	for id in _counted.keys():
		if now - float(_counted[id]) > 600.0:
			_counted.erase(id)
	_mark("RAIDER", not lorries_lost.is_empty(), now)
	if game.get("match_over") == true:
		_save()




static func _arty_from(comp: Dictionary) -> bool:
	return arty_mortars_on and int(comp.get(SoldierClass.Kind.MORTAR, 0)) >= MORTAR_ARTY


func _mark(tag: String, on: bool, now: float) -> void :
	if on:
		var t: Dictionary = tags.get(tag, {"conf": 0.0, "when": now})
		t.conf = minf(float(t.conf) + 0.34, 1.0)
		t. when = now
		tags[tag] = t
	elif tags.has(tag):
		var t2: Dictionary = tags[tag]

		t2.conf = float(t2.conf) - 0.12
		if float(t2.conf) <= 0.0:
			tags.erase(tag)
		else:
			tags[tag] = t2



func _seen_forward() -> bool:
	var ours: = _gate_of(team)
	var theirs: = _gate_of(_enemy_of(team))
	if ours == Vector3.INF or theirs == Vector3.INF:
		return true
	var mid: = (ours + theirs) * 0.5
	var toward: = ours - theirs
	toward.y = 0.0
	if toward.length_squared() < 1.0:
		return true
	toward = toward.normalized()
	for c in pic.contact_list():
		if ((c.pos as Vector3) - mid).dot(toward) > 0.0:
			return true
	return pic.heat_peak() != Vector3.INF and (pic.heat_peak() - mid).dot(toward) > 0.0


func has(tag: String) -> bool:
	return tags.has(tag) and float(tags[tag].conf) >= 0.5







const KILLER_SEEN_R: = 150.0


func note_lorry_lost(at: Vector3, killer = null, truck_id: = 0) -> void :
	if truck_id != 0:
		if _counted.has(truck_id):
			return
		_counted[truck_id] = _now()
	var near: = false
	if net != null:
		for f: Fob in net.fobs:
			if is_instance_valid(f) and f.team == team\
			and f.global_position.distance_to(at) < 60.0:
				near = true
				break




	var known: = killer != null and is_instance_valid(killer) and killer is Node3D
	if known and guard_on()\
	and (killer as Node3D).global_position.distance_to(at) > KILLER_SEEN_R:
		known = false



	if not near or guard_on():
		var e: = {"at": at, "when": _now(), "near": near}
		if guard_on():
			e["hull"] = known and killer is Vehicle
			e["toward"] = (killer as Node3D).global_position if known else Vector3.INF
		lorries_lost.append(e)
	if known:
		var hull: bool = killer is Vehicle
		raiders.append({"at": (killer as Node3D).global_position, "when": _now(), 
			"hull": hull, "kind": (killer as Vehicle).kind if hull else -1, 
			"v": killer, "lorry": at})
	elif not near:
		raiders.append({"at": at, "when": _now(), "hull": false, "kind": -1, 
			"v": null, "lorry": at})



func counted(truck_id: int) -> bool:
	return _counted.has(truck_id)




func losses_since(window: float) -> Array:
	var out: Array = []
	var now: = _now()
	for e in lorries_lost:
		if now - float(e. when ) <= window:
			out.append(e)
	out.sort_custom( func(a, b) -> bool: return float(a. when ) > float(b. when ))
	return out



func raider(max_age: = 90.0) -> Dictionary:
	var best: = {}
	var now: = _now()
	for r in raiders:
		if now - float(r. when ) > max_age:
			continue
		if best.is_empty() or float(r. when ) > float(best. when ):
			best = r
	return best




func raider_hulls(max_age: = 150.0) -> Dictionary:
	var out: = {}
	var now: = _now()
	for r in raiders:
		if not bool(r.hull) or now - float(r. when ) > max_age:
			continue
		var v = r.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead:
			continue
		out[(v as Vehicle).get_instance_id()] = true
	return out






func effective(base: CommanderPersonality) -> CommanderPersonality:
	var key: = ""
	for t in TAGS:
		if has(t):
			key += t + ","
	if _eff != null and key == _eff_key and _eff.kind == base.kind:
		return _eff
	var p: = base.copy()
	if has("ARMOUR_HEAVY"):
		if p.infantry_mix.size() > SoldierClass.Kind.ROCKET:
			p.infantry_mix[SoldierClass.Kind.ROCKET] = \
			maxf(float(p.infantry_mix[SoldierClass.Kind.ROCKET]) * 1.6, 0.3)
		p.trap_cells = maxi(p.trap_cells, 10)
		p.pits = maxi(p.pits, 1)
		p.op_air_assault *= 1.2
		p.riders = true
	if has("AIR"):
		p.nests = maxi(p.nests, 2)
		if p.infantry_mix.size() > SoldierClass.Kind.ROCKET:
			p.infantry_mix[SoldierClass.Kind.ROCKET] = \
			maxf(float(p.infantry_mix[SoldierClass.Kind.ROCKET]) * 1.3, 0.25)
	if has("STATIC"):
		p.storm_appetite *= 0.7
		p.wants_mortars = maxi(p.wants_mortars, 2)
		p.interdict = maxf(p.interdict, 0.8)
		p.op_road_raid *= 1.2
	if has("RAIDER"):
		p.op_escort *= 2.0
		p.nests = maxi(p.nests, 2)
	if has("RUSHER"):
		p.dig_budget *= 1.3
		p.reserve_at = mini(p.reserve_at, 2)
		p.withdraw_at = maxf(p.withdraw_at, 0.45)
	if has("ARTY"):
		p.counter_battery = true
		p.wants_drones = maxi(p.wants_drones, 2)
	if has("DRONES"):
		p.net_every = clampi(p.net_every if p.net_every > 0 else 3, 1, 3)
	if has("TURTLE"):
		p.op_road_raid *= 1.3
		p.raid_appetite *= 0.8
		p.storm_appetite *= 1.2
		p.wants_mortars = maxi(p.wants_mortars, 2)
	_eff = p
	_eff_key = key
	return p






func record(kind: String, axis: Vector3, result: int) -> void :
	var a: = 0.0
	if axis != Vector3.INF and axis.length_squared() > 0.001:
		a = atan2(axis.z, axis.x)
	ledger.append({"kind": kind, "axis": a, "result": result, "when": _now()})
	if ledger.size() > 64:
		ledger.pop_front()





func prior(kind: String, axis: Vector3) -> float:
	var m: = 1.0
	var now: = _now()
	var a: = 0.0
	if axis != Vector3.INF and axis.length_squared() > 0.001:
		a = atan2(axis.z, axis.x)
	for e in ledger:
		if String(e.kind) != kind:
			continue
		var w: float = pow(0.5, (now - float(e. when )) / LEDGER_HALF_LIFE)
		var same_axis: bool = absf(wrapf(float(e.axis) - a, - PI, PI)) < AXIS_SAME
		if int(e.result) > 0:
			m *= 1.0 + 0.3 * w
			if same_axis:
				m *= 1.0 - 0.2 * w
		elif int(e.result) < 0 and same_axis:
			m *= 1.0 - 0.4 * w
	var h: Dictionary = history.get("ops", {})
	if h.has(kind):
		var won: = int(h[kind].get("won", 0))
		var lost: = int(h[kind].get("lost", 0))
		if won + lost > 0:
			m *= 0.85 + 0.3 * float(won) / float(won + lost)
	return clampf(m, 0.2, 2.5)




func _load() -> void :
	history = {}
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f: = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary and int((parsed as Dictionary).get("version", 0)) == SAVE_VERSION:
		history = parsed


func _save() -> void :
	if _saved or game == null:
		return
	_saved = true

	if load("res://scripts/modes/skirmish_lab.gd").is_lab_match(game):
		return
	var out: Dictionary = history.duplicate(true) if not history.is_empty()\
	else {"version": SAVE_VERSION, "matches": 0, "ops": {}, "tags": {}}
	out["version"] = SAVE_VERSION
	out["matches"] = int(out.get("matches", 0)) + 1
	var ops: Dictionary = out.get("ops", {})
	for e in ledger:
		var k: = String(e.kind)
		var rec: Dictionary = ops.get(k, {"won": 0, "lost": 0})
		if int(e.result) > 0:
			rec.won = int(rec.won) + 1
		elif int(e.result) < 0:
			rec.lost = int(rec.lost) + 1
		ops[k] = rec
	out["ops"] = ops
	var tg: Dictionary = out.get("tags", {})
	for t in tags:
		tg[t] = int(tg.get(t, 0)) + 1
	out["tags"] = tg
	var f: = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(out))
	f.close()




func _gate_of(t: int) -> Vector3:
	if net != null and t >= 0 and t < net.gates.size() and net.gates[t] != Vector3.INF:
		return net.gates[t]
	if game != null and game.arena != null and t >= 0 and t < game.arena.spawns.size():
		return game.arena.spawns[t]
	return Vector3.INF



func _enemy_of(t: int) -> int:
	return RtsFoe.pick(game, t)


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func summary() -> String:
	var on: Array = []
	for t in TAGS:
		if has(t):
			on.append(t)
	var won: = 0
	var lost: = 0
	for e in ledger:
		if int(e.result) > 0:
			won += 1
		elif int(e.result) < 0:
			lost += 1
	var s: = "tags=[%s]" % " ".join(on)
	if won + lost > 0:
		s += " ledger=+%d/-%d" % [won, lost]
	if int(history.get("matches", 0)) > 0:
		s += " hist=%d" % int(history.get("matches", 0))
	return s
