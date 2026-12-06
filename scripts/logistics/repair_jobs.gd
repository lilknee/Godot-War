class_name RepairJobs
extends Node


























const HP_PER_S: = 6.0


const FIX_WORK: = 60.0

const MIN_WORK: = 4.0
const CREW: = 6

const CALL: = 16.0


const SLIP: = 2.0

const STAND_OUT: = 1.3

const FULL: = 0.995

var game: Node = null
var _jobs: Array[Dictionary] = []



static func of(g: Node) -> RepairJobs:
	if g == null or not is_instance_valid(g):
		return null
	var n: = g.get_node_or_null(^"RepairJobs") as RepairJobs
	if n == null:
		n = RepairJobs.new()
		n.name = "RepairJobs"
		n.game = g
		g.add_child(n)
	return n


static func hp_of(t: Object) -> float:
	if t is Fob:
		return (t as Fob).hp
	if t is Facility:
		return (t as Facility).hp
	if t is Vehicle:
		return float((t as Vehicle).hp)
	return 0.0


static func max_hp_of(t: Object) -> float:
	if t is Fob:
		return Fob.max_hp()
	if t is Facility:
		return Facility.max_hp()
	if t is Vehicle:
		return (t as Vehicle).max_hp()
	return 0.0


static func team_of(t: Object) -> int:
	if t is Fob:
		return (t as Fob).team
	if t is Facility:
		return (t as Facility).team
	if t is Vehicle:
		return (t as Vehicle).team
	return -1





static func needs(t: Object) -> bool:
	if t == null or not is_instance_valid(t):
		return false
	if t is Fob:
		var f: = t as Fob
		return f.built and f.hp > 0.0 and f.hp < Fob.max_hp() * FULL
	if t is Facility:
		var s: = t as Facility
		return s.built and s.hp > 0.0 and s.hp < Facility.max_hp() * FULL
	if t is Vehicle:
		var v: = t as Vehicle
		if v.dead:
			return false
		if v.heli != null and v.heli.airborne():
			return false
		return float(v.hp) < v.max_hp() * FULL or v.tracks_dead\
		or (v.heli != null and v.heli.damaged())
	return false




static func covers(t: Object, p: Vector3) -> bool:
	if t is Fob:
		return (t as Fob).traffic_rect().has_point(Vector2(p.x, p.z))
	if t is Facility:
		var s: = t as Facility
		var h: = float(Facility.PAD[s.kind]) * 0.5
		var c: = s.global_position
		return absf(p.x - c.x) <= h and absf(p.z - c.z) <= h
	return false





func start(t: Object, team: int) -> Vector2i:
	if not needs(t) or team_of(t) != team:
		return TrenchNet.NONE
	var j: = _job_of(t)
	if not j.is_empty():
		return j.cell
	var tr: = game.get("trench") as TrenchNet
	if tr == null:
		return TrenchNet.NONE
	var at: = (t as Node3D).global_position
	var missing: = maxf(max_hp_of(t) - hp_of(t), 0.0)
	var work: = missing
	if t is Vehicle:
		var v: = t as Vehicle
		if v.tracks_dead:
			work += FIX_WORK
		if v.heli != null and v.heli.damaged():
			work += FIX_WORK


		if v.player:
			v.stop()
	var seconds: = maxf(work / HP_PER_S, MIN_WORK)


	var meta: = {"repair": t.get_instance_id(), 
		"speed": TrenchNet.DIG_TIME / seconds, 
		"crew": CREW, "call": CALL, "quiet": true, 
		"stand": _ring(t), "stand_at": at}
	var c: = tr.plan_site(tr.cell_of(at), team, meta, TrenchNet.CELL)
	if c == TrenchNet.NONE:
		return c
	if not tr.work_finished.is_connected(_on_finished):
		tr.work_finished.connect(_on_finished)
	_jobs.append({"target": t, "id": t.get_instance_id(), "cell": c, 
		"trench": tr, "missing": missing, "last": 0.0, "anchor": at, 
		"team": team})
	return c




func order_point(t: Object) -> Vector3:
	var j: = _job_of(t)
	if j.is_empty():
		return (t as Node3D).global_position if is_instance_valid(t) else Vector3.INF
	return (j.trench as TrenchNet).centre_of(j.cell)


func active(t: Object) -> bool:
	return not _job_of(t).is_empty()


func count() -> int:
	return _jobs.size()




func cancel(t: Object) -> void :
	for i in range(_jobs.size() - 1, -1, -1):
		if _jobs[i].target == t:
			_drop(_jobs[i])
			_jobs.remove_at(i)


func _job_of(t: Object) -> Dictionary:
	for j in _jobs:
		if j.target == t:
			return j
	return {}


func _physics_process(_delta: float) -> void :
	if _jobs.is_empty():
		return
	var t0: int = game._prof_begin() if game.has_method("_prof_begin") else 0
	for i in range(_jobs.size() - 1, -1, -1):
		var j: Dictionary = _jobs[i]
		var tr = j.trench
		var c: Vector2i = j.cell


		if not is_instance_valid(tr) or not tr.staked(c)\
		or int((tr.works[c].meta as Dictionary).get("repair", 0)) != int(j.id):
			_jobs.remove_at(i)
			continue
		var t = j.target
		if not _alive(t) or _slipped(j):
			_drop(j)
			_jobs.remove_at(i)
			continue
		var done: float = tr.work_progress(c)
		var d: = done - float(j.last)
		if d > 0.0:
			j.last = done
			_add_hp(t, d * float(j.missing))
	if game.has_method("_prof_end"):
		game._prof_end(&"repair", t0)


func _on_finished(cell: Vector2i, meta: Dictionary) -> void :
	var id: = int(meta.get("repair", 0))
	if id == 0:
		return
	for i in range(_jobs.size() - 1, -1, -1):
		var j: Dictionary = _jobs[i]
		if int(j.id) != id or j.cell != cell:
			continue
		_jobs.remove_at(i)
		var t = j.target
		var at: Vector3 = j.anchor
		if is_instance_valid(t) and _alive(t):
			_add_hp(t, (1.0 - float(j.last)) * float(j.missing))
			if t is Vehicle:
				_fix_vehicle(t as Vehicle)
			at = (t as Node3D).global_position



		_release_men(j.trench, cell, int(j.team))
		if game.has_method("on_sound"):
			game.on_sound(null, at, Game.Sfx.RESUPPLY, false)
		return


func _alive(t) -> bool:
	if t == null or not is_instance_valid(t):
		return false
	if t is Vehicle:
		var v: = t as Vehicle
		return not v.dead and (v.heli == null or not v.heli.airborne())
	return hp_of(t) > 0.0


func _slipped(j: Dictionary) -> bool:
	var t = j.target
	if not (t is Vehicle):
		return false
	var a: Vector3 = j.anchor
	var p: = (t as Vehicle).global_position
	return Vector2(p.x - a.x, p.z - a.z).length() > SLIP


func _add_hp(t, x: float) -> void :
	if t is Fob:
		var f: = t as Fob
		f.hp = minf(f.hp + x, Fob.max_hp())
	elif t is Facility:
		var s: = t as Facility
		s.hp = minf(s.hp + x, Facility.max_hp())
	elif t is Vehicle:
		var v: = t as Vehicle
		v.hp = minf(float(v.hp) + x, v.max_hp())



func _fix_vehicle(v: Vehicle) -> void :
	if v.tracks_dead:
		v.tracks_dead = false
		v._flank_damage = 0.0
	if v.heli != null:
		v.heli.repaired()


func _drop(j: Dictionary) -> void :
	var tr = j.trench
	if not is_instance_valid(tr):
		return
	var c: Vector2i = j.cell
	if tr.staked(c) and int((tr.works[c].meta as Dictionary).get("repair", 0)) == int(j.id):
		tr.unplan(c)
	_release_men(tr, c, int(j.team))


func _release_men(tr, c: Vector2i, team: int) -> void :
	if not is_instance_valid(tr) or not ("soldiers" in game):
		return
	var w: Vector3 = tr.centre_of(c)
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead:
			continue
		var br = s.brain
		if br == null or not is_instance_valid(br):
			continue
		var o: Vector3 = br.order_at
		if Vector2(o.x - w.x, o.z - w.z).length_squared() < 0.25:
			br.clear_order()




func _ring(t: Object) -> Array:
	if t is Fob:
		return (t as Fob).crew_points()
	var node: = t as Node3D
	var half: = Vector2(2.0, 2.0)
	if t is Facility:
		var hs: = (t as Facility).hull_size()
		half = Vector2(hs.x, hs.z) * 0.5
	elif t is Vehicle:
		var hv: Vector3 = Vehicle.HULL[(t as Vehicle).kind]
		half = Vector2(hv.x, hv.z) * 0.5
	half += Vector2(STAND_OUT, STAND_OUT)
	var b: = node.global_transform.basis
	var ax: = Vector3(b.x.x, 0.0, b.x.z).normalized()
	var az: = Vector3(b.z.x, 0.0, b.z.z).normalized()
	var c: = node.global_position
	var map = game.get("map")
	var open: Array = []
	var all: Array = []


	for k: Vector2 in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), 
			Vector2(-1.0, 0.6), Vector2(1.0, -0.6), Vector2(-1.0, -0.6), 
			Vector2(1.0, 0.6), Vector2(0.0, -1.0), Vector2(0.0, 1.0)]:
		var q: = c + ax * (k.x * half.x) + az * (k.y * half.y)
		all.append(q)
		if map != null and ( not map.covers(q) or map.is_solid_world(q)):
			continue
		open.append(q)
	return open if not open.is_empty() else all
