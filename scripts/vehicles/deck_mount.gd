class_name DeckMount
extends RefCounted






































const ROOF_ROCKETS: = preload("res://scripts/vehicles/roof_rockets.gd")

static var on: bool = not UserArgs.args.has("--nodeckmount")
static var rack_on: bool = not UserArgs.args.has("--nodeckrack")



const RACK: = 6
const MISSILE_COST: = 2
const DRAW_S: = 3.0






const PLACES: = {

	"pickup": [
		{"m": Vector3(-0.34, 1.98, -0.62), "kneel": false, "face": Vector3(-1, 0, -0.2)}, 
		{"m": Vector3(0.34, 2.0, -0.02), "kneel": false, "face": Vector3(1, 0, 0.2)}, 
	], 

	"rusty": [
		{"m": Vector3(-0.38, 2.25, -1.88), "kneel": false, "face": Vector3(-1, 0, -0.2)}, 
		{"m": Vector3(0.38, 2.28, -1.32), "kneel": false, "face": Vector3(1, 0, 0.2)}, 
	], 


	"technical": [
		{"m": Vector3(-0.74, 1.38, -2.42), "kneel": false, "face": Vector3(-1, 0, -0.15)}, 
		{"m": Vector3(0.74, 1.45, -1.92), "kneel": false, "face": Vector3(1, 0, -0.15)}, 
	], 

	"bm13": [
		{"m": Vector3(-0.84, 1.24, -3.02), "kneel": false, "face": Vector3(-1, 0, -0.15)}, 
		{"m": Vector3(0.82, 1.24, -2.52), "kneel": false, "face": Vector3(1, 0, -0.15)}, 
	], 

	"scud": [
		{"m": Vector3(-0.8, 2.93, -5.92), "kneel": true, "face": Vector3(-1, 0, -0.3)}, 
		{"m": Vector3(0.72, 2.95, -5.42), "kneel": true, "face": Vector3(1, 0, -0.3)}, 
	], 


	"radar_truck": [
		{"m": Vector3(-0.93, 1.3, -2.75), "kneel": false, "face": Vector3(-1, 0, -0.15)}, 
		{"m": Vector3(0.95, 1.3, -2.25), "kneel": false, "face": Vector3(1, 0, -0.15)}, 
	], 


	"leguan": [
		{"m": Vector3(-1.15, 3.93, -0.7), "kneel": true, "face": Vector3(-1, 0, -0.2)}, 
		{"m": Vector3(1.15, 3.93, 0.4), "kneel": true, "face": Vector3(1, 0, 0.2)}, 
	], 



	"excavator": [
		{"m": Vector3(-0.75, 2.92, 1.75), "kneel": false, "face": Vector3(-1, 0, 0.2), "slew": true}, 
		{"m": Vector3(0.6, 2.92, 2.35), "kneel": false, "face": Vector3(1, 0, 0.2), "slew": true}, 
	], 
}

const BORROWED: = {"mtlb": Vehicle.Kind.MTLB}


static var _of: = {}

static var _racks: = {}

static var _drew_at: = {}
static var _next_ms: = 0

static var drawn: = 0
static var loaded: = 0
static var sent: = 0
static var verba_locks: = 0



static func reset() -> void :
	_of.clear()
	_racks.clear()
	_drew_at.clear()
	_next_ms = 0



static func side(team: int) -> bool:
	return on and team >= 0 and Game.faction_of(team) == Faction.Kind.REBELS



static func launcher(s) -> bool:
	if not on or s == null or not is_instance_valid(s) or s.cls == null:
		return false
	var k: int = s.cls.kind
	return (k == SoldierClass.Kind.ROCKET or k == SoldierClass.Kind.MANPADS) and side(int(s.team))




static func places(v) -> Array:
	if not on or v == null or not is_instance_valid(v) or v.heli != null:
		return []
	var id: int = v.get_instance_id()
	if _of.has(id):

		var had: Array = _of[id]
		if not had.is_empty() and v.get("bridger") != null and not v.bridger.has_bridge()\
		and (v.bay == null or v.bay.on_top.is_empty()):
			return []
		return had
	var out: Array = []
	if side(int(v.team)):
		var kind: int = int(v.kind)
		var has_row: bool = not (TroopBay.SEATS.get(kind, []) as Array).is_empty()
		if kind == Vehicle.Kind.TECHNICAL and Vehicle.ZU.enabled:
			has_row = false
		if not has_row:
			var name: = str(Vehicle.visual_of(kind, int(v.team), int(v.variant))[0]).get_file().get_basename()
			var box: Vector3 = Vehicle.HULL[kind]
			if PLACES.has(name):
				for row: Dictionary in PLACES[name]:
					var m: Vector3 = row["m"]
					var seat: = {"at": Vector3(m.x / box.x, m.y / box.y, m.z / box.z), "kneel": bool(row["kneel"]), 
						"face": row["face"]}
					if row.has("slew"):
						seat["slew"] = true
					out.append(seat)
			elif BORROWED.has(name) and int(BORROWED[name]) != kind:
				var from: Vector3 = Vehicle.HULL[int(BORROWED[name])]
				for row: Dictionary in TroopBay.SEATS.get(int(BORROWED[name]), []):
					var f: Vector3 = row["at"]
					out.append({"at": Vector3(f.x * from.x / box.x, f.y * from.y / box.y, f.z * from.z / box.z), 
						"kneel": bool(row["kneel"]), "face": row["face"]})
	_of[id] = out
	return out



static func only(v) -> bool:
	return not places(v).is_empty()



static func places_on(v) -> int:
	if not on or v == null or not is_instance_valid(v) or v.dead or v.heli != null or not side(int(v.team)):
		return 0
	if v.bay != null:
		return v.bay.top_capacity()
	return places(v).size()



static func room(v) -> int:
	var n: = places_on(v)
	if n <= 0:
		return 0
	if v.bay == null:
		return maxi(n - (int(v.net_aboard) if v.net_puppet else 0), 0)
	if v.net_puppet:
		return maxi(mini(n, v.bay.inside_capacity() + n - int(v.net_aboard)), 0)
	return maxi(n - v.bay._committed_top(), 0)



static func bay_of(v, g: Node) -> TroopBay:
	if v == null or not is_instance_valid(v) or v.dead:
		return null
	if v.bay != null:
		return v.bay
	if v.heli != null or places(v).is_empty():
		return null
	var b: = TroopBay.new()
	b.name = "Bay"
	b.deck_only = true
	v.add_child(b)
	b.setup(v, g)
	v.bay = b


	var crew = v.get("crew")
	if crew != null and not v.net_puppet:
		for s in crew.men:
			if s != null and is_instance_valid(s) and s is Soldier and s.carrier == v and not b.crew_men.has(s):
				b.crew_men.append(s)
	return b




static func send(men: Array, v, g: Node, direct: = true, yields: = false) -> Array:
	var went: Array = []
	if not on or v == null or not is_instance_valid(v) or v.dead or v.heli != null or not side(int(v.team)):
		return went
	var who: Array = []
	for m in men:
		var s = m
		if m != null and is_instance_valid(m) and not (m is Soldier):
			s = m.get("body")
		if s == null or not is_instance_valid(s) or not launcher(s) or s.dead or s.downed or s.carrier != null\
		or int(s.team) != int(v.team) or who.has(s):
			continue
		who.append(s)
	if who.is_empty():
		return went
	var bay: = bay_of(v, g)
	if bay == null or bay.top_capacity() <= 0:
		return went
	var at: Vector3 = v.global_position
	who.sort_custom( func(a, b) -> bool:
		return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	for s in who:
		if not bay.top_room():
			break
		if bay.order_aboard(s, direct, yields, true):
			went.append(s)
	sent += went.size()
	return went




static func manpads_tick(s, _hull, delta: float) -> bool:
	if s == null or s.manpads == null or not launcher(s):
		return false
	var was: bool = s.firing_rpg
	s.manpads.tick(delta)
	if not s.firing_rpg:
		return false
	if not was:
		verba_locks += 1
	var d: Vector3 = s.rpg_at - s.global_position
	d.y = 0.0
	if d.length_squared() > 0.01:
		s.face(d.normalized(), not was)
	return true





static func racked(v) -> bool:
	return rack_on and places_on(v) > 0



static func rounds(v) -> int:
	if not racked(v):
		return 0
	return int(_racks.get(v.get_instance_id(), RACK))



static func set_rounds(v, n: int) -> void :
	if v != null and is_instance_valid(v):
		_racks[v.get_instance_id()] = clampi(n, 0, RACK)



static func cost(s) -> int:
	return MISSILE_COST if s != null and s.get("manpads") != null else 1




static func pump(game: Node, now: int) -> void :
	if not on or not rack_on or game == null or now < _next_ms:
		return
	_next_ms = now + 1000
	var srcs: = {}
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or v.heli != null or not side(int(v.team)):
			continue
		var id: int = v.get_instance_id()

		if v.bay != null and not v.bay.on_top.is_empty():
			var have: = int(_racks.get(id, RACK))
			var who = null
			var who_at: = 0
			for s in v.bay.on_top:

				if not launcher(s) or s.dead or s.downed or s.firing_rpg or int(s.rockets) >= int(s.cls.rockets)\
				or cost(s) > have or v.bay._moving.has(s):
					continue
				var at: = int(_drew_at.get(s.get_instance_id(), 0))
				if now - at < int(DRAW_S * 1000.0):
					continue
				if who == null or at < who_at:
					who = s
					who_at = at
			if who != null:
				_racks[id] = have - cost(who)
				_drew_at[who.get_instance_id()] = now
				who.rockets = int(who.rockets) + 1
				who._refresh_rocket_kit()
				drawn += 1
				if game.has_method("on_sound"):
					game.on_sound(who, who.global_position, Game.Sfx.RESUPPLY, false)

		if not _racks.has(id) or int(_racks[id]) >= RACK:
			continue
		var team: int = int(v.team)
		if not srcs.has(team):
			srcs[team] = AmmoAura.sources(game, team, false) if AmmoAura.on else []

		for src in srcs[team]:
			if src == null or not is_instance_valid(src):
				continue
			var r: = AmmoAura.radius_of(src)
			var dx: float = v.global_position.x - src.global_position.x
			var dz: float = v.global_position.z - src.global_position.z
			if dx * dx + dz * dz > r * r:
				continue
			if AmmoAura._open(src):
				_racks[id] = int(_racks[id]) + 1
				loaded += 1
			break
	if _drew_at.size() > 400:
		for sid in _drew_at.keys():
			if now - int(_drew_at[sid]) > 120000:
				_drew_at.erase(sid)
