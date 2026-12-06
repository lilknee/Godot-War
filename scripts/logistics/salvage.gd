class_name Salvage
extends Node
























static var on: bool = not UserArgs.args.has("--nosalvage")


const WORK_MAN_S: = 30.0

const SHARE_MIN: = 0.25
const SHARE_MAX: = 0.4
const CREW: = 4

const STAND_OUT: = 1.3

var game: Node = null
var _jobs: Array[Dictionary] = []

var stripped: = 0
var paid_supply: = 0


static func of(g: Node) -> Salvage:
	if not on or g == null or not is_instance_valid(g):
		return null
	var n: = g.get_node_or_null(^"Salvage") as Salvage
	if n == null:
		n = Salvage.new()
		n.name = "Salvage"
		n.game = g
		g.add_child(n)
	return n



static func can(g: Node, v) -> bool:
	if not on or v == null or not is_instance_valid(v) or not (v is Vehicle):
		return false
	var h: = v as Vehicle
	if not h.dead or h.dressing:
		return false
	if h.heli != null and h.global_position.y > 2.0:
		return false
	if g != null and g.get("_sinking") != null and (g._sinking as Array).has(h):
		return false
	return true




static func worth(g: Node, v: Vehicle) -> int:
	if v == null or not is_instance_valid(v):
		return 0
	var tool: int = int(HullReadout.PHOTO_TOOL.get(v.kind, -1))
	if tool < 0:
		return 0
	var price: = float(RtsSettings.cost(tool))
	var sn = g.get("supply") if g != null else null
	if sn != null and sn.has_method(&"unit_price"):
		price = float(sn.unit_price(int(v.team), tool))
	var h: = absi(hash(v.get_instance_id() * 2654435761))
	var share: = lerpf(SHARE_MIN, SHARE_MAX, float(h % 1000) / 999.0)
	return int(snappedf(price * share, 5.0))





func order(v: Vehicle, team: int, force: int, men: Array, diggers: Array, send_diggers: = true) -> bool:
	if not can(game, v):
		return false
	var eng: Array = []
	for m in men:
		if is_instance_valid(m) and m.body != null and m.body.cls != null\
		and m.body.cls.kind == SoldierClass.Kind.ENGINEER and int(m.body.team) == team:
			eng.append(m)
	var digs: Array = []
	for d in diggers:
		if is_instance_valid(d) and not d.dead and int(d.team) == team and d.digger != null:
			digs.append(d)
	if eng.is_empty() and digs.is_empty():
		return false
	var j: = _job_of(v)
	if j.is_empty():
		j = _start(v, team, force)
		if j.is_empty():
			return false
	elif int(j.team) != team:
		return false
	var tr: TrenchNet = j.trench
	var at: = tr.centre_of(j.cell)
	for m in eng:
		m.order_build_at(at)

	for d in digs:
		if send_diggers and d.digger.can_take(j.cell):
			d.digger.order_work(j.cell)
	return true


func _start(v: Vehicle, team: int, force: int) -> Dictionary:
	var tr: = game.get("trench") as TrenchNet
	if tr == null:
		return {}
	var at: = v.global_position
	var meta: = {"repair": v.get_instance_id(), "salvage": true, 
		"speed": TrenchNet.DIG_TIME / WORK_MAN_S, 
		"crew": CREW, "call": 0.0, "quiet": true, 
		"stand": _ring(v), "stand_at": at}
	var c: = tr.plan_site(tr.cell_of(at), team, meta, TrenchNet.CELL)
	if c == TrenchNet.NONE:
		return {}
	if not tr.work_finished.is_connected(_on_finished):
		tr.work_finished.connect(_on_finished)
	var j: = {"target": v, "id": v.get_instance_id(), "cell": c, "trench": tr, "team": team, "force": force, 
		"worth": worth(game, v)}
	_jobs.append(j)
	if PlayLog.on:
		PlayLog.note("SALVAGE", "%s strips the %s wreck at %.0f,%.0f for %d" % [PlayLog.side(team), 
			Game.TEAM_NAME[int(v.team) % Game.TEAM_NAME.size()], at.x, at.z, int(j.worth)])
	return j



func busy(team: int) -> bool:
	for j in _jobs:
		if int(j.team) == team:
			return true
	return false


func active(v) -> bool:
	return not _job_of(v).is_empty()


func _job_of(v) -> Dictionary:
	for j in _jobs:
		if j.target == v:
			return j
	return {}


func _physics_process(_delta: float) -> void :
	if _jobs.is_empty():
		return
	var tp: int = game._prof_begin()
	_tick_jobs()
	game._prof_end(&"salvage", tp)



func _tick_jobs() -> void :
	for i in range(_jobs.size() - 1, -1, -1):
		var j: Dictionary = _jobs[i]
		var tr = j.trench
		var c: Vector2i = j.cell
		var gone: bool = not is_instance_valid(tr) or not tr.staked(c)\
		or int((tr.works[c].meta as Dictionary).get("repair", 0)) != int(j.id)
		if not gone and not can(game, j.target):
			tr.unplan(c)
			gone = true
		if gone:
			_release_men(tr, c, int(j.team))
			_jobs.remove_at(i)


func _on_finished(cell: Vector2i, meta: Dictionary) -> void :
	if not bool(meta.get("salvage", false)):
		return
	for i in range(_jobs.size() - 1, -1, -1):
		var j: Dictionary = _jobs[i]
		if j.cell != cell or int(j.id) != int(meta.get("repair", 0)):
			continue
		_jobs.remove_at(i)
		var v = j.target
		if not can(game, v):
			_release_men(j.trench, cell, int(j.team))
			return
		var at: Vector3 = (v as Vehicle).global_position
		_pay(int(j.team), int(j.force), int(j.worth), at)
		game.expire_wreck(v)
		_release_men(j.trench, cell, int(j.team))
		if game.has_method("on_sound"):
			game.on_sound(null, at, Game.Sfx.RESUPPLY, false)
		return


func _pay(team: int, force: int, amount: int, at: Vector3) -> void :
	var sn = game.get("supply")
	if sn == null or amount <= 0:
		return
	sn.credit(team, float(amount), force if force >= 0 else SupplyNet.SIDE)
	sn.earned[team] = float(sn.earned.get(team, 0.0)) + float(amount)
	stripped += 1
	paid_supply += amount
	var me: int = int(game.player_team) if game.get("player_team") is int else 0
	if team == me and sn.has_method(&"announce"):
		sn.announce(at + Vector3(0.0, 2.0, 0.0), [["+%d" % amount, "SALVAGED", Color(0.95, 0.78, 0.36)]])
	if PlayLog.on:
		PlayLog.note("SALVAGE", "%s +%d supply for a wreck at %.0f,%.0f" % [PlayLog.side(team), amount, at.x, at.z])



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



func _ring(v: Vehicle) -> Array:
	var hv: Vector3 = Vehicle.HULL[v.kind]
	var half: = Vector2(hv.x, hv.z) * 0.5 + Vector2(STAND_OUT, STAND_OUT)
	var b: = v.global_transform.basis
	var ax: = Vector3(b.x.x, 0.0, b.x.z).normalized()
	var az: = Vector3(b.z.x, 0.0, b.z.z).normalized()
	var c: = v.global_position
	c.y = 0.0
	var map = game.get("map")
	var open: Array = []
	var all: Array = []
	for k: Vector2 in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(-1.0, 0.6), Vector2(1.0, -0.6), 
			Vector2(-1.0, -0.6), Vector2(1.0, 0.6), Vector2(0.0, -1.0), Vector2(0.0, 1.0)]:
		var q: = c + ax * (k.x * half.x) + az * (k.y * half.y)
		all.append(q)
		if map != null and ( not map.covers(q) or map.is_solid_world(q)):
			continue
		open.append(q)
	return open if not open.is_empty() else all
