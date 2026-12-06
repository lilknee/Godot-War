class_name AmmoTruck
extends Node3D


















































































enum State{IDLE, DRIVING, DEPLOYED, TO_BASE, LOADING, RETURNING}
const STATE_NAME: = ["IDLE", "DRIVING", "DEPLOYED", "TO BASE", "LOADING", "RETURNING"]



const STOCK_MAX: = 6.0


const STOCK_LOW: = 1.0


const LOAD_KEEP: = 2.0


const LOAD_TIME: = 8.0

const TUBES: = 8
const APS_RANGE: = 26.0

const APS_MIN: = 5.0
const APS_CD: = 0.9


const APS_STANDOFF: = 0.6


const DOOR_OPEN: = deg_to_rad(-112.0)
const DOOR_HZ: = 1.15
const DOOR_ZETA: = 0.42

const ISSUE_OUT: = 1.9
const ISSUE_REACH: = 1.2


const UNLOAD_STAND: = 0.78


const BOX_KEEP: = 5.0

const CRATE_SIZE: = Vector3(0.44, 0.3, 0.3)
const CRATE_RUN: = 0.62
const CRATE_TIME: = 0.7



const WHEEL_R: = 0.585
const WHEELBASE: = 3.62
const STEER_MAX: = deg_to_rad(28.0)

const AERIAL_HZ: = 1.6
const AERIAL_ZETA: = 0.18
const AERIAL_GAIN: = 0.045
const AERIAL_MAX: = 0.55

const ELEV_MIN: = deg_to_rad(-9.0)


const AT_SPOT: = 5.0

static var enabled: = not UserArgs.args.has("--noammotruck")

static var idle_deploy: = not UserArgs.args.has("--noidledeploy")
const IDLE_DEPLOY: = 2.5
static var aps_on: = not UserArgs.args.has("--noaps")

var veh: Vehicle = null
var game: Node = null
var model: Node3D = null
var state: int = State.IDLE
var stock: = stock_max()
var tubes: = TUBES



var launchers: = true

var spot: = Vector3.INF

var base: Fob = null

var home: Fob = null



var ground_box: AmmoCrate = null


var _unloader: Soldier = null
var _unload_seen_t: = 0.0

var issued: = 0
var loads: = 0
var intercepts: = 0
var trips: = 0

var unloads: = 0

var _door: = 0.0
var _door_v: = 0.0
var _door_want: = 0.0
var _load_t: = 0.0
var _load_take: = 0.0
var _load_done: = 0.0
var _aps_cd: = 0.0
var _elev: = 0.0
var _self_order: = false
var _wait_t: = 0.0
var _pod_kick: = [0.0, 0.0]
var _pod_rest: Array[Vector3] = []
var _prev_v: = 0.0
var _aerial: = Vector2.ZERO
var _aerial_v: = Vector2.ZERO
var _roll: = 0.0
var _steer: = 0.0
var _prev_pos: = Vector3.INF
var _prev_yaw: = 0.0
var _crate_t: = -1.0
var _crate_out: = true
var _burning: = false


var _spec: Dictionary = AmmoHull.SPEC[AmmoHull.FALLBACK]
var _wheel_r: = WHEEL_R
var _wheelbase: = WHEELBASE
var _door_open: = DOOR_OPEN
var _crate_rest: = Vector3(0.0, 1.47, 2.0)
var _crate_basis: = Basis.IDENTITY
var _crate_run: = CRATE_RUN
var _draw: = Vector3(-0.8, 0.0, 5.11)
var _cookoff: = Vector3(0.0, 1.9, 1.9)
var _rws_droop: = 0.35

var _sprung: Node3D = null
var _body: MeshInstance3D = null
var _door_node: Node3D = null
var _hold: MeshInstance3D = null
var _rws: Node3D = null
var _gun: Node3D = null


var _door_axis: = Vector3.ZERO
var _gun_sag: = -1.0
var _muzzle: Node3D = null
var _pods: Array[MeshInstance3D] = []
var _aerial_node: Node3D = null
var _wheels: Array[MeshInstance3D] = []
var _crate: Node3D = null


func setup(v: Vehicle, g: Node, m: Node3D) -> void :
	veh = v
	game = g
	model = m
	_spec = AmmoHull.spec(AmmoHull.model(Game.faction_of(v.team)))
	_door_open = float(_spec["door_open"])
	_draw = _spec["draw"]
	_cookoff = _spec["cookoff"]
	_rws_droop = float(_spec["rws_droop"])
	_crate_run = float(_spec["crate_run"])
	launchers = bool(_spec.get("aps", true))
	tubes = tubes_max()


	_sprung = Node3D.new()
	_sprung.name = "Sprung"
	m.add_child(_sprung)
	for child in m.get_children():

		if child == _sprung or child == v._gear:
			continue
		if child is MeshInstance3D and String(child.name).begins_with("Wheel"):
			_wheels.append(child)
			continue
		child.owner = null
		m.remove_child(child)
		_sprung.add_child(child)



	var parts: Dictionary = _spec.get("parts", {})
	_body = _sprung.find_child("Body", true, false) as MeshInstance3D
	_door_node = _sprung.find_child(String(parts.get("door", "DoorRear")), true, false) as Node3D
	_hold = _sprung.find_child("Hold", true, false) as MeshInstance3D
	_rws = _sprung.find_child(String(parts.get("rws", "RWS")), true, false) as Node3D
	var lean: float = float(_spec.get("door_lean", 0.0))
	_door_axis = Vector3(sin(lean), cos(lean), 0.0) if lean != 0.0 else Vector3.ZERO
	_gun_sag = float(_spec.get("gun_sag", -1.0))
	_gun = _rws.find_child("Gun", true, false) as Node3D if _rws != null else null
	_muzzle = _gun.find_child("Muzzle", true, false) as Node3D if _gun != null else null
	for nm in ["PodL", "PodR"]:
		var p: = _sprung.find_child(nm, true, false) as MeshInstance3D
		if p != null:
			_pods.append(p)
	_aerial_node = _sprung.find_child(String(parts.get("aerial", "Aerial")), true, false) as Node3D
	for p in _pods:
		_pod_rest.append(p.position)


	var rest: = _sprung.find_child("CrateRest", true, false) as Node3D
	if rest != null:
		_crate_rest = rest.position
		_crate_basis = rest.basis.orthonormalized()
	else:
		_crate_rest = _spec["crate_rest"]
		var out: Vector3 = _spec["crate_out"]
		_crate_basis = Basis(Vector3.UP, atan2(out.x, out.z))
	_fit_wheels()
	_paint()
	_build_crate()
	v._ride_body = _sprung
	v._ride_k = m.scale.x







func _fit_wheels() -> void :

	var ride: Dictionary = _spec.get("ride", {})
	if not ride.is_empty() and veh != null:
		veh._ride_axles = ride["axles"]
		veh._ride_half = float(ride["half"])
		veh._ride_base = float(ride["base"])
		veh._ride_pivot = ride["pivot"]
		return
	if _wheels.is_empty() or veh == null:
		return
	var zmin: = INF
	var zmax: = - INF
	var half: = 0.0
	var axles: Array[float] = []
	for wh in _wheels:
		zmin = minf(zmin, wh.position.z)
		zmax = maxf(zmax, wh.position.z)
		half += absf(wh.position.x)
		var seen: = false
		for z in axles:
			if absf(z - wh.position.z) < 0.05:
				seen = true
		if not seen:
			axles.append(wh.position.z)
	if _wheels[0].mesh != null:
		_wheel_r = maxf(_wheels[0].mesh.get_aabb().size.y * 0.5, 0.2)
	_wheelbase = maxf(zmax - zmin, 1.0)
	axles.sort()
	var mid: float = axles[axles.size() / 2] if axles.size() > 2 else zmax
	veh._ride_axles = [zmin, mid, zmax]
	veh._ride_half = maxf(half / float(_wheels.size()), 0.5)
	veh._ride_base = _wheelbase
	veh._ride_pivot = Vector3(0.0, 1.05, (zmin + zmax) * 0.5)





static var _mats: = {}


func _paint() -> void :
	var style: int = game.cfg.style if game != null and game.get("cfg") != null\
	else MatchConfig.Style.DESERT

	var repaint: = AmmoHull.paint(Game.faction_of(veh.team)) if veh != null else Color(0, 0, 0, 0)
	var key: = "%d:%s" % [style, repaint.to_html()]
	if not _mats.has(key):
		_mats[key] = _make_mats(style, repaint)
	var table: Dictionary = _mats[key]
	for mi in _all_meshes(model):
		for i in mi.mesh.get_surface_count():
			var m: = mi.mesh.surface_get_material(i)
			var nm: = m.resource_name if m != null else ""
			if table.has(nm):
				mi.set_surface_override_material(i, table[nm])


static func _make_mats(style: int, repaint: = Color(0, 0, 0, 0)) -> Dictionary:
	var paint: = Color(0.42, 0.37, 0.25)
	if style == MatchConfig.Style.DESERT:
		paint = Color(0.6, 0.52, 0.36)
	elif style == MatchConfig.Style.SNOW:
		paint = Color(0.62, 0.64, 0.62)
	if repaint.a > 0.0:
		paint = repaint
	var t: = {}
	t["paint"] = _mat(paint, 0.78, 0.12)
	t["paint_roof"] = _mat(paint.lightened(0.06), 0.82, 0.1)
	t["trim"] = _mat(Color(0.11, 0.11, 0.105), 0.66, 0.3)
	t["rubber"] = _mat(Color(0.035, 0.035, 0.035), 0.95, 0.0)
	t["metal"] = _mat(Color(0.42, 0.42, 0.43), 0.45, 0.72)
	t["glass"] = _mat(Color(0.06, 0.08, 0.1), 0.18, 0.55)
	t["hold"] = _mat(Color(0.06, 0.06, 0.055), 0.9, 0.0)
	t["crate"] = _mat(Color(0.25, 0.27, 0.17), 0.85, 0.0)
	t["lamp_red"] = _lamp(Color(0.85, 0.06, 0.03), 0.9)
	t["lamp_amber"] = _lamp(Color(0.95, 0.5, 0.06), 0.7)
	t["lamp_white"] = _lamp(Color(0.95, 0.93, 0.85), 0.5)


	for k in t:
		(t[k] as StandardMaterial3D).resource_name = k
	return t


static func _mat(c: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func _lamp(c: Color, energy: float) -> StandardMaterial3D:
	var m: = _mat(c, 0.35, 0.0)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


static func _all_meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		out.append(n)
	for c in n.get_children():
		out.append_array(_all_meshes(c))
	return out



func _build_crate() -> void :


	var real: = AmmoCrate.dress(veh.team if veh != null else 0, _spec["crate_size"])
	if real != null:
		_crate = Node3D.new()
		_crate.name = "SlidingCrate"
		real.position = Vector3(0.0, - float((_spec["crate_size"] as Vector3).y) * 0.5, 0.0)
		for mi in real.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crate.add_child(real)
		_crate.visible = false
		_crate.basis = _crate_basis
		_crate.position = _crate_rest
		_sprung.add_child(_crate)
		return
	var box_mi: = MeshInstance3D.new()
	_crate = box_mi
	box_mi.name = "SlidingCrate"
	var bm: = BoxMesh.new()
	box_mi.mesh = bm
	var m: StandardMaterial3D = (_mats.values()[0] as Dictionary)["crate"]\
	if not _mats.is_empty() else _mat(Color(0.25, 0.27, 0.17), 0.85, 0.0)
	box_mi.material_override = m
	box_mi.visible = false
	box_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



	bm.size = _spec["crate_size"]
	_crate.basis = _crate_basis
	_crate.position = _crate_rest
	_sprung.add_child(_crate)






func can_issue() -> bool:
	return veh != null and not veh.dead and state == State.DEPLOYED\
	and _door > 0.7 and (stock >= 1.0 or (CrateDrill.enabled and box_live()))




func box_live() -> bool:
	if ground_box == null or not is_instance_valid(ground_box) or ground_box.spent()\
	or ground_box.carried_by != null or not ground_box.is_inside_tree()\
	or veh == null or not veh.is_inside_tree():
		return false
	var d: = door_point()
	return Vector2(ground_box.global_position.x - d.x, 
		ground_box.global_position.z - d.z).length() < BOX_KEEP



func unloading() -> bool:
	return _unloader != null and is_instance_valid(_unloader) and not _unloader.dead\
	and not _unloader.downed




func begin_unload(s: Soldier) -> bool:
	if s == null or not CrateDrill.enabled or unloading() or box_live()\
	or stock < 1.0 or veh == null or veh.dead or state != State.DEPLOYED:
		return false
	_unloader = s
	_unload_seen_t = 0.0
	return true




func unloaded(s: Soldier) -> AmmoCrate:
	if s == null or s != _unloader:
		return null
	_unloader = null
	return _put_box(s.crate_box, s.global_position)


func _put_box(at: Vector3, from: Vector3) -> AmmoCrate:
	if game == null or not game.has_method("put_crate") or veh == null:
		return null
	stock = maxf(stock - 1.0, 0.0)
	issued += 1
	unloads += 1
	var d: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	var yaw: = atan2(d.x, d.z) if d.length_squared() > 0.0001 else veh.global_rotation.y
	ground_box = game.put_crate(veh.team, at, yaw, self)
	return ground_box





func _tick_unloader() -> void :
	if _unloader == null:
		return
	var s: = _unloader
	if is_instance_valid(s) and not s.dead and not s.downed:
		if s.crate_drill and s.crate_act == CrateDrill.Act.UNLOAD:
			_unload_seen_t = s.crate_t
			return
		if not s.crate_drill and _unload_seen_t <= 0.0:

			return
	_unloader = null
	if _unload_seen_t > CrateDrill.REACH + 0.25 and is_instance_valid(s):
		_put_box(s.global_position - s.global_transform.basis.z * 0.45, s.global_position)





func hold_edge() -> Vector3:
	if _sprung == null:
		return door_point() + Vector3.UP * 1.2
	var half: float = (_spec["crate_size"] as Vector3).y * 0.5
	var p: = _crate_rest + _crate_basis.z * (_crate_run + 0.18)
	return _sprung.global_transform * p - Vector3.UP * half




func unload_stand() -> Vector3:
	var e: = hold_edge()
	var out: Vector3 = _sprung.global_transform.basis * _crate_basis.z if _sprung != null\
	else veh.global_transform.basis.z
	out.y = 0.0
	out = out.normalized() if out.length_squared() > 0.0001 else Vector3.BACK
	var p: = e + out * UNLOAD_STAND
	return Vector3(p.x, veh.global_position.y if veh != null else 0.0, p.z)




func wait_point(from: Vector3) -> Vector3:
	var at: Vector3 = _unloader.crate_box if unloading() and _unloader.crate_box != Vector3.INF\
	else door_point()
	var away: = Vector3(at.x - veh.global_position.x, 0.0, at.z - veh.global_position.z)
	away = away.normalized() if away.length_squared() > 0.0001 else Vector3.BACK
	var side: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	var p: = at + away * 1.5 + (side.normalized() * 0.6 if side.length_squared() > 0.0001 else Vector3.ZERO)
	return Vector3(p.x, at.y, p.z)




func box_spot_for(stand: Vector3) -> Vector3:
	var p: = CrateDrill.box_spot(stand, hold_edge())
	var y: = p.y
	if game != null and game.has_method("_deck_under"):
		y = game._deck_under(p + Vector3.UP)
	return Vector3(p.x, y, p.z)



func issue() -> bool:
	if not can_issue():
		return false
	stock -= 1.0
	issued += 1
	_slide_crate(true)
	return true



func issue_point(_from: Vector3) -> Vector3:
	var p: = door_point()
	return Vector3(p.x, 0.0, p.z)



func issue_gap(p: Vector3) -> float:
	var d: = door_point()
	return maxf(Vector2(p.x - d.x, p.z - d.z).length() - ISSUE_REACH, 0.0)






func door_point() -> Vector3:
	if veh == null:
		return global_position
	var back: Vector3 = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized()
	var right: Vector3 = veh.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	return veh.global_position + back * _draw.z + right * _draw.x




func tubes_max() -> int:
	return TUBES if launchers else 0


static func stock_max() -> float:
	return maxf(RtsSettings.i().ammo_truck_stock, 1.0)


func deployed() -> bool:
	return state == State.DEPLOYED






func on_order(at: Vector3) -> void :
	if _self_order or veh == null or veh.dead:
		return

	TruckFollow.clear(veh)
	spot = Vector3(at.x, 0.0, at.z)
	base = null
	_set_state(State.DRIVING)



func deploy_at(at: Vector3) -> void :
	if veh == null or veh.dead:
		return
	_self_order = true
	veh.order_to(at)
	_self_order = false
	spot = Vector3(at.x, 0.0, at.z)
	base = null
	_set_state(State.DRIVING)


func _set_state(s: int) -> void :
	if state == s:
		return
	state = s
	_wait_t = 0.0
	_door_want = 1.0 if (s == State.DEPLOYED or s == State.LOADING) else 0.0



func tick(delta: float) -> void :
	if veh == null or game == null:
		return
	if veh.dead:
		_tick_dead(delta)
		_tick_visual(delta)
		return
	_aps_cd = maxf(0.0, _aps_cd - delta)
	match state:
		State.IDLE:




			if idle_deploy and not veh.has_orders():
				_wait_t += delta
				if _wait_t > IDLE_DEPLOY:
					spot = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
					_set_state(State.DEPLOYED)
			else:
				_wait_t = 0.0
		State.DRIVING:
			if not veh.has_orders():
				if spot != Vector3.INF and veh.global_position.distance_to(spot) < AT_SPOT * 3.0:
					_set_state(State.DEPLOYED)
				else:


					spot = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
					_set_state(State.DEPLOYED)
		State.DEPLOYED:
			if stock < STOCK_LOW or (launchers and tubes <= 0):
				var b: = _home_base()
				if b != null:
					base = b
					_self_order = true
					veh.order_to(b.approach_point(veh.global_position, Fob.HULL_CLEAR))
					_self_order = false
					trips += 1
					_set_state(State.TO_BASE)
		State.TO_BASE:
			if base == null or not is_instance_valid(base) or base.hp <= 0.0\
			or base.team != veh.team:
				base = _home_base()
				if base == null:
					_set_state(State.DEPLOYED)
				else:
					_self_order = true
					veh.order_to(base.approach_point(veh.global_position, Fob.HULL_CLEAR))
					_self_order = false
			elif not veh.has_orders():
				_wait_t += delta
				var near: bool = base.issue_gap(veh.global_position) < Fob.HULL_CLEAR + 4.0
				if near or _wait_t > 6.0:
					_begin_load()
		State.LOADING:
			_tick_load(delta)
		State.RETURNING:
			if not veh.has_orders():
				_set_state(State.DEPLOYED)
	if aps_on and launchers:
		_tick_aps(delta)
	_tick_unloader()
	_tick_visual(delta)









func _home_base() -> Fob:
	var b: = _nearest_base()
	if b == null and launchers and tubes <= 0 and SupplyNet.rule_on("--oldfobammo"):
		b = _nearest_base(false)
	return b




func _nearest_base(spare: = true) -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built or f.hp <= 0.0:
			continue


		if spare and _buys_at(f):

			if float(net.balance(int(veh.team), int(veh.force))) < crate_price():
				continue
		elif spare and f.ammo < LOAD_KEEP + 1.0:
			continue
		var d: = veh.global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best







static var buy_load_on: bool = not UserArgs.args.has("--oldtruckload")

var _bought: = false
var paid: = 0.0


func _buys_at(f: Fob) -> bool:
	return buy_load_on and f != null and f.invulnerable and game != null and game.get("campaign") != null


static func crate_price() -> float:
	return CampaignEconomy.SUPPLY_PER_STOCK / maxf(Fob.ammo_max(), 1.0)


func _begin_load() -> void :
	_load_t = 0.0
	_load_done = 0.0
	var room: = stock_max() - stock
	var spare: float = maxf(base.ammo - LOAD_KEEP, 0.0) if base != null else 0.0
	_load_take = minf(room, spare)
	_bought = _buys_at(base)
	if _bought:
		_load_take = 0.0
		var net = game.get("supply")
		var n: = int(ceil(room - 0.001))
		while n > 0 and net != null:
			var take: = minf(float(n), room)
			if net.spend(veh.team, take * crate_price(), int(veh.force)):
				_load_take = take
				paid += take * crate_price()
				break
			n -= 1
	_set_state(State.LOADING)




func _tick_load(delta: float) -> void :
	if base == null or not is_instance_valid(base) or base.hp <= 0.0:
		_finish_load()
		return
	_load_t += delta
	var share: = _load_take * clampf(_load_t / LOAD_TIME, 0.0, 1.0)
	var step: = share - _load_done
	if step > 0.0:
		var took: = step if _bought else minf(step, maxf(base.ammo - LOAD_KEEP, 0.0))
		if not _bought:
			base.ammo = maxf(base.ammo - took, 0.0)
			base._refresh_readout()
		stock = minf(stock + took, stock_max())
		_load_done = share
		if floori(share) > floori(share - step) and _crate_t < 0.0:
			_slide_crate(false)
	if _load_t >= LOAD_TIME:
		_finish_load()


func _finish_load() -> void :
	tubes = tubes_max()
	loads += 1
	base = null
	if spot != Vector3.INF:
		_self_order = true
		veh.order_to(spot)
		_self_order = false
		_set_state(State.RETURNING)
	else:
		_set_state(State.IDLE)





func _tick_aps(_delta: float) -> void :
	if tubes <= 0 or _aps_cd > 0.0:
		return
	var here: = veh.global_position + Vector3.UP * 2.0
	var best: Rocket = null
	var best_d: = APS_RANGE
	for r in Rocket.live_rockets:
		if not is_instance_valid(r) or not r.live or r.team == veh.team or r.net_cosmetic:
			continue
		var d: = r.global_position.distance_to(here)
		if d > APS_RANGE or d < APS_MIN:
			continue

		var to: = (here - r.global_position).normalized()
		if r._vel.normalized().dot(to) < 0.55:
			continue
		if d < best_d:
			best_d = d
			best = r
	if best == null:
		return
	_intercept(best)


func _intercept(r: Rocket) -> void :
	tubes -= 1
	intercepts += 1
	_aps_cd = APS_CD
	var at: Vector3 = r.global_position - r._vel.normalized() * APS_STANDOFF
	var local: = veh.global_transform.affine_inverse() * at
	var side: = 0 if local.x < 0.0 else 1
	_fire_pod(side, at)
	r.intercepted(at)
	NetVehicles.aps(game, veh, at, side)



func _fire_pod(side: int, at: Vector3) -> void :
	var from: Vector3
	if _pods.is_empty():

		from = (_rws.global_position if _rws != null else veh.global_position + Vector3.UP * 1.8)\
		+ Vector3.UP * 0.5
	else:
		side = clampi(side, 0, _pods.size() - 1)
		_pod_kick[side] = 1.0
		from = _pods[side].global_position + Vector3.UP * 0.25
	var dir: = (at - from).normalized()
	if game.has_method("on_vehicle_shot"):
		game.on_vehicle_shot(veh.team, Vehicle.mg_class(true), from, at, null, 
			- dir, true, true)
	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, dir, 4, 1.2, 8.0)
	if game.has_method("flash_light"):
		game.flash_light(from, Color(1.0, 0.8, 0.5), 3.0)

	game.on_sound(null, from, Game.Sfx.HULL_HMG)




func net_intercept(at: Vector3, side: int) -> void :
	_fire_pod(side, at)
	intercepts += 1
	var best: Rocket = null
	var best_d: = 4.0
	for r in Rocket.live_rockets:
		if not is_instance_valid(r) or not r.live:
			continue
		var d: = r.global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = r
	if best != null:
		best.intercepted(at)
	else:
		Rocket.intercept_burst(game, at, veh.team)







func _slide_crate(out: bool) -> void :
	if _crate == null or _crate_t >= 0.0:
		return
	_crate_t = 0.0
	_crate_out = out
	_crate.visible = true


func _tick_visual(delta: float) -> void :

	var w: = DOOR_HZ * TAU
	var acc: = w * w * (_door_want - _door) - 2.0 * DOOR_ZETA * w * _door_v
	_door_v += acc * delta
	_door += _door_v * delta
	if _door_node != null:
		if _door_axis != Vector3.ZERO:
			_door_node.basis = Basis(_door_axis, _door_open * _door)
		else:
			_door_node.rotation.y = _door_open * _door

	if _crate_t >= 0.0 and _crate != null:
		_crate_t += delta
		var u: = clampf(_crate_t / CRATE_TIME, 0.0, 1.0)
		u = u * u * (3.0 - 2.0 * u)
		var run: = u if _crate_out else 1.0 - u


		_crate.position = _crate_rest + _crate_basis.z * (_crate_run * run)
		if _crate_t >= CRATE_TIME:
			_crate_t = -1.0
			_crate.visible = false

	var pos: = veh.global_position
	var yaw: = veh.global_rotation.y
	if _prev_pos == Vector3.INF or delta <= 0.0:
		_prev_pos = pos
		_prev_yaw = yaw
	else:
		var fwd: Vector3 = - veh.global_transform.basis.z
		fwd.y = 0.0
		var moved: = Vector3(pos.x - _prev_pos.x, 0.0, pos.z - _prev_pos.z)
		var cap: float = Vehicle.TOP_SPEED[Vehicle.Kind.AMMO] * 2.0
		var v: = clampf(moved.dot(fwd.normalized()) / delta, - cap, cap)
		var rate: = clampf(wrapf(yaw - _prev_yaw, - PI, PI) / delta, -3.0, 3.0)
		_prev_pos = pos
		_prev_yaw = yaw
		_roll = wrapf(_roll - v / _wheel_r * delta, - PI, PI)




		var want_steer: = 0.0
		if absf(v) > 0.3:
			want_steer = clampf(atan(rate * _wheelbase / absf(v)), - STEER_MAX, STEER_MAX)
		_steer = lerpf(_steer, want_steer, minf(1.0, delta * 6.0))
		for i in _wheels.size():
			var wh: = _wheels[i]
			var front: bool = wh.position.z < 0.0
			wh.rotation = Vector3(_roll, _steer if front else 0.0, 0.0)


		var accel: = clampf((v - _prev_v) / delta, -9.0, 9.0)
		_prev_v = v
		if _aerial_node != null:
			var push: = Vector2( - rate * absf(v) * AERIAL_GAIN * 0.6, accel * AERIAL_GAIN)
			var aw: = AERIAL_HZ * TAU
			var aacc: = aw * aw * (push - _aerial) - 2.0 * AERIAL_ZETA * aw * _aerial_v
			_aerial_v += aacc * delta
			_aerial = (_aerial + _aerial_v * delta).clamp(Vector2( - AERIAL_MAX, - AERIAL_MAX), 
				Vector2(AERIAL_MAX, AERIAL_MAX))
			_aerial_node.rotation = Vector3(_aerial.y, 0.0, _aerial.x)

	for i in _pods.size():
		_pod_kick[i] = maxf(0.0, _pod_kick[i] - delta * 5.0)
		var k: float = _pod_kick[i]
		_pods[i].rotation.x = k * k * 0.32
		_pods[i].position = _pod_rest[i] + Vector3(0.0, 0.0, k * 0.05)




func _tick_dead(delta: float) -> void :
	_door_want = 1.0
	if _rws_droop > 0.0:
		if _rws != null and _rws.rotation.x < _rws_droop:
			_rws.rotation.x = minf(_rws.rotation.x + delta * 0.4, _rws_droop)
	elif _gun != null and _elev > ELEV_MIN:
		_elev = move_toward(_elev, ELEV_MIN, delta * 0.25)
		_gun.rotation.x = _gun_sag * _elev
	if not _burning:
		_burning = true
		if stock >= 2.0 and veh.has_method("start_cookoff"):
			veh.start_cookoff(_cookoff)
		stock = 0.0
		state = State.IDLE






func net_pack(b: StreamPeerBuffer) -> void :
	b.put_u8(clampi(roundi(_door * 255.0), 0, 255))
	b.put_half(_elev)
	b.put_u8(clampi(roundi(stock), 0, 255))
	b.put_u8(clampi(tubes, 0, 255))
	b.put_u8(clampi(state, 0, 255))


static func net_unpack(b: StreamPeerBuffer) -> Dictionary:
	return {&"adoor": b.get_u8() / 255.0, &"aelev": b.get_half(), &"astock": b.get_u8(), 
		&"atubes": b.get_u8(), &"astate": b.get_u8()}




func net_apply(d: Dictionary) -> void :
	_door_want = float(d.get(&"adoor", 0.0))
	_elev = float(d.get(&"aelev", 0.0))
	if _gun != null:
		_gun.rotation.x = _gun_sag * _elev
	stock = float(int(d.get(&"astock", 0)))
	tubes = int(d.get(&"atubes", 0))
	state = int(d.get(&"astate", 0))



func net_tick(delta: float) -> void :
	if veh != null and veh.dead:
		_tick_dead(delta)
	_tick_visual(delta)



func words() -> String:
	return "%s · ammo %d/%d · tubes %d/%d · box %d" % [STATE_NAME[clampi(state, 0, STATE_NAME.size() - 1)], 
		int(stock), int(stock_max()), tubes, tubes_max(), 
		ground_box.charges if box_live() else 0]



func hull_name() -> String:
	return String(_spec.get("name", "MRAP"))
