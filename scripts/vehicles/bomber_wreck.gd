class_name BomberWreck
extends Node3D


















































const SCENE: = "res://Assets/Vehicles/Bomber/b52_wreck.scn"
const PIECES: = ["Nose", "Centre", "Tail", "WingL", "WingR"]





const PLAN: = {
	"Centre": {"skid": 0.5, "side": 0.0, "crush": 10.0, "hop": 0.8, "turn": 28.0}, 
	"Nose": {"skid": 1.0, "side": 6.0, "crush": 5.0, "hop": 6.0, "turn": 80.0}, 
	"Tail": {"skid": 0.12, "side": -6.0, "crush": 6.0, "hop": 3.0, "turn": 45.0}, 
	"WingL": {"skid": 0.36, "side": -30.0, "crush": 7.0, "hop": 2.5, "turn": 55.0}, 
	"WingR": {"skid": 0.36, "side": 30.0, "crush": 7.0, "hop": 2.5, "turn": 55.0}, 
}
const SKID_K: = 1.7
const SKID_MIN: = 60.0
const SKID_MAX: = 125.0

const SLIDE_T: = Vector2(1.9, 3.2)
const SLIDE_LATE: = 0.25


const CRUSH_STEP: = 5.0
const CRUSH_POWER: = 4.5


const IMPACT_SIZE: = 1.5
const FIREBALLS: = 5
const BOMB_COOK: = Vector2(0.5, 3.4)


const BURN_T: = 150.0
const EMBER_T: = 60.0
const COLUMNS: = 2
const FLAMES: = 4
const FLAME_SIZE: = Vector2(3.4, 6.5)












const TAIL_FROM: = 0.58
const TAIL_TO: = 0.7
const TAIL_SPAN: = 0.085
const TAIL_LATER: = 0.06
const TAIL_SCALE: = Vector2(0.62, 0.95)
const TAIL_SPEED: = Vector2(0.8, 1.15)





const TAIL_CATCH: = Vector2(2.5, 5.0)
const TAIL_CATCH_LATE: = 3.0
const TAIL_CATCH_FROM: = 0.15

const BURN_GROUND: = 0.62
const BURN_AIR: = 0.12


const SLOT_OUT: = 0.95
const SLOT_GAP: = 3.4
const SLOT_INSET: = 0.8
const FOOT_MIN: = 1.5

const SINK: = 0.3


static var all: Array = []
static var _scene: PackedScene = null
static var _made: = 0

var game: Node = null
var team: = 0
var seed: = 0
var bombs: = 0
var at: = Vector3.ZERO
var travel: = Vector3.FORWARD


var pieces: Array = []
var host: = false
var _t: = 0.0
var _rested: = false
var _rng: = RandomNumberGenerator.new()
var _fireballs: Array = []
var _cooks: Array = []
var _registered: = false
var _fires: Array = []
var _lights: Array = []
var _flames: Array = []

var _tails: Array = []
static var _tail_quad: QuadMesh = null
static var _tail_shader: Shader = null
var _burn_left: = BURN_T




static func _pieces_scene() -> PackedScene:
	if _scene == null and ResourceLoader.exists(SCENE):
		_scene = load(SCENE) as PackedScene
	return _scene




static func crash(g: Node, b: Bomber, at_ground: Vector3, going: Vector3, in_bombs: int, 
		fall_seed: int) -> BomberWreck:
	var w: = BomberWreck.new()
	_made += 1
	w.name = "BomberWreck%d" % _made
	g.add_child(w)
	w.host = true
	w._plan(g, b.team, b.global_transform, at_ground, going, in_bombs, fall_seed, b._wing_off)
	NetVehicles.bomber_wrecked(g, w)
	w._register()
	w._impact()
	return w





static func from_net(g: Node, d: Dictionary, quiet: = false) -> BomberWreck:
	var w: = BomberWreck.new()
	_made += 1
	w.name = "BomberWreck%d_n" % _made
	g.add_child(w)
	w._from(g, d, quiet)
	w._register()
	return w



func net_data() -> Dictionary:
	var ps: Array = []
	for p: Dictionary in pieces:
		ps.append([p.name, p.from, p.to, p.delay, p.dur, p.hop])
	return {"team": team, "seed": seed, "bombs": bombs, "at": at, "travel": travel, 
		"pieces": ps, "t": _t}


func _plan(g: Node, in_team: int, airframe: Transform3D, at_ground: Vector3, 
		going: Vector3, in_bombs: int, s: int, wing_off: int) -> void :
	game = g
	team = in_team
	seed = s
	bombs = in_bombs
	at = at_ground
	_rng.seed = s * 31 + 7
	var flat: = Vector3(going.x, 0.0, going.z)
	var speed: = flat.length()
	travel = flat / speed if speed > 0.5 else - airframe.basis.z.slide(Vector3.UP).normalized()
	if travel.length_squared() < 0.5:
		travel = Vector3.FORWARD
	var side: = Vector3( - travel.z, 0.0, travel.x)
	var heading: = atan2( - travel.x, - travel.z)
	var skid: = clampf(speed * SKID_K, SKID_MIN, SKID_MAX)
	var ps: = _pieces_scene()
	if ps == null:
		push_warning("%s missing -- run tools/bake_b52.gd" % SCENE)
		return
	var src: = ps.instantiate() as Node3D
	for n in PIECES:
		if (n == "WingL" and wing_off < 0) or (n == "WingR" and wing_off > 0):
			continue
		var mi: = src.get_node_or_null(n) as MeshInstance3D
		if mi == null:
			continue
		var plan: Dictionary = PLAN[n]
		var from: = airframe * mi.transform
		var end: = at + travel * (skid * float(plan.skid) + _rng.randf_range(-6.0, 6.0))\
		+ side * (float(plan.side) + _rng.randf_range(-5.0, 5.0))
		var yaw: = heading + deg_to_rad(_rng.randf_range(-1.0, 1.0) * float(plan.turn))
		var basis: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(_rng.randf_range(-4.0, 4.0)))\
		* Basis(Vector3.FORWARD, deg_to_rad(_rng.randf_range(-6.0, 6.0)))
		var to: = Transform3D(basis, end)
		to.origin.y = _rest_y(g, to, mi)
		pieces.append(_piece(n, mi, from, to, _rng.randf_range(0.0, SLIDE_LATE), 
			_rng.randf_range(SLIDE_T.x, SLIDE_T.y), float(plan.hop) * _rng.randf_range(0.6, 1.2), 
			float(plan.crush)))
	src.free()
	_build_pieces()

	for i in FIREBALLS:
		var f: = float(i + 1) / float(FIREBALLS + 1)
		_fireballs.append([_rng.randf_range(0.15, 0.6) + f * 2.4, 
			at + travel * skid * f * _rng.randf_range(0.6, 1.0)
				+ side * _rng.randf_range(-18.0, 18.0)])
	var centre: = at + travel * skid * 0.5
	for i in bombs:
		_cooks.append([_rng.randf_range(BOMB_COOK.x, BOMB_COOK.y), 
			centre + travel * _rng.randf_range(-14.0, 14.0) + side * _rng.randf_range(-9.0, 9.0)])
	_cooks.sort_custom( func(a: Array, b2: Array) -> bool: return float(a[0]) < float(b2[0]))


func _from(g: Node, d: Dictionary, quiet: bool) -> void :
	game = g
	team = int(d.get("team", 0))
	seed = int(d.get("seed", 0))
	bombs = int(d.get("bombs", 0))
	at = d.get("at", Vector3.ZERO)
	travel = d.get("travel", Vector3.FORWARD)
	var ps: = _pieces_scene()
	if ps == null:
		return
	var src: = ps.instantiate() as Node3D
	for e: Array in d.get("pieces", []):
		var mi: = src.get_node_or_null(String(e[0])) as MeshInstance3D
		if mi == null:
			continue
		pieces.append(_piece(String(e[0]), mi, e[1], e[2], float(e[3]), float(e[4]), 
			float(e[5]), 0.0))
	src.free()
	_build_pieces()

	_t = maxf(float(d.get("t", 0.0)), 0.0)
	if quiet:
		_t = 1000.0


func _piece(n: String, src: MeshInstance3D, from: Transform3D, to: Transform3D, 
		delay: float, dur: float, hop: float, crush_r: float) -> Dictionary:
	var feet: Array = []
	for f: Array in src.get_meta(&"feet", []):
		var half: Vector3 = f[2]
		if half.x * half.z * 4.0 >= FOOT_MIN:
			feet.append(f)
	return {"name": n, "mesh": src.mesh, "from": from, "to": to, "delay": delay, 
		"dur": dur, "hop": hop, "crush": crush_r, "feet": feet, "next": 0, 
		"node": null, "boxes": PackedInt32Array(), "slots": [], "body": null}



func _build_pieces() -> void :
	for p: Dictionary in pieces:
		var mi: = MeshInstance3D.new()
		mi.name = String(p.name)
		mi.mesh = p.mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.set_instance_shader_parameter(&"burn", BURN_GROUND)
		mi.set_instance_shader_parameter(&"ember", 1.0)
		add_child(mi)
		mi.global_transform = p.from
		p.node = mi




static func _rest_y(g: Node, xf: Transform3D, src: MeshInstance3D) -> float:
	var b: = src.mesh.get_aabb()
	var low: = INF
	for i in 8:
		low = minf(low, (xf.basis * b.get_endpoint(i)).y)
	var ground: = 0.0
	var arena = g.get("arena") if g != null else null
	if arena != null and arena.get("water") != null:
		var p2: = Vector2(xf.origin.x, xf.origin.z)
		if arena.water.wet(p2):
			ground = arena.water.ground_y(p2)
	return ground - low - SINK






func _impact() -> void :
	if game == null or not host:
		return
	var lift: = at + Vector3.UP * 1.2
	if game.has_method("on_explosion"):
		game.on_explosion(lift, team, Vector3.UP, IMPACT_SIZE, ExplosionFX.Kind.AIR_BOMB, 7.0)

		game.on_explosion(lift + travel * 12.0, team, Vector3.UP, 2.2, 
			ExplosionFX.Kind.VEHICLE, 4.0)
	if game.has_method("apply_blast"):
		game.apply_blast(lift, team, null, AirBomb.LETHAL * 1.4, AirBomb.BLAST * 1.6, 
			AirBomb.DAMAGE * 1.3, AirBomb.ARMOUR * 1.2, null, Soldier.FLING_BOMB)
	if game.has_method("crush_terrain"):
		game.crush_terrain(at, 14.0, CRUSH_POWER, travel * 4.0, 0.0, 1.0)
	if game.has_method("kick_camera"):
		game.kick_camera(at, 1.4)
	if game.get("_log") == true:
		print("[bomber] wreck %s: %d pieces, skid to %s, %d bombs to cook off" % [
			name, pieces.size(), ", ".join(pieces.map( func(p: Dictionary) -> String:
				return "%s %.0fm" % [p.name, (p.to as Transform3D).origin.distance_to(at)])), 
			bombs])


func _physics_process(delta: float) -> void :
	if not host or game == null or _rested:
		return
	_t += delta

	for p: Dictionary in pieces:
		var from: Vector3 = (p.from as Transform3D).origin
		var to: Vector3 = (p.to as Transform3D).origin
		var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
		var steps: = maxi(1, ceili(flat.length() / CRUSH_STEP))
		var u: = _progress(p)
		while int(p.next) <= steps and float(p.next) / float(steps) <= u:
			var f: = float(p.next) / float(steps)
			var q: = Vector3(from.x, 0.0, from.z) + flat * f
			_crush(q, float(p.crush), flat.normalized() if flat.length() > 0.5 else travel, 
				String(p.name) == "Centre")
			p.next = int(p.next) + 1
	while not _fireballs.is_empty() and float(_fireballs[0][0]) <= _t:
		var fb: Array = _fireballs.pop_front()
		_fireball(fb[1])
	while not _cooks.is_empty() and float(_cooks[0][0]) <= _t:
		var ck: Array = _cooks.pop_front()
		_cook(ck[1])
	if _t > SLIDE_T.y + SLIDE_LATE + BOMB_COOK.y + 0.5 and _fireballs.is_empty() and _cooks.is_empty():
		_rested = true
		set_physics_process(false)



func _crush(q: Vector3, r: float, along: Vector3, wide: bool) -> void :
	game.crush_terrain(q, r, CRUSH_POWER, along * 3.0, 0.0, 0.9)
	if wide:
		var side: = Vector3( - along.z, 0.0, along.x)
		for s: float in [-1.0, 1.0]:
			game.crush_terrain(q + side * (r * 0.9 * s), r * 0.75, CRUSH_POWER, along * 3.0, 0.0, 0.7)
	game.apply_blast(q + Vector3.UP * 0.8, team, null, Grenade.LETHAL * 1.6 * r / 6.0, 
		Grenade.BLAST * 1.2 * r / 6.0, Grenade.MAX_DAMAGE * 2.0, 160.0, null, 
		Soldier.FLING_SHELL, false)


func _fireball(q: Vector3) -> void :
	game.on_explosion(q + Vector3.UP * 0.8, team, Vector3.UP, _rng.randf_range(0.9, 1.3), 
		ExplosionFX.Kind.HEAVY_ARTILLERY if _rng.randf() < 0.5 else ExplosionFX.Kind.VEHICLE, 3.0)
	game.apply_blast(q + Vector3.UP * 0.8, team, null, Grenade.LETHAL * 2.4, Grenade.BLAST * 2.6, 
		Grenade.MAX_DAMAGE * 2.4, 120.0, null, Soldier.FLING_SHELL)


func _cook(q: Vector3) -> void :
	game.on_explosion(q + Vector3.UP * 1.1, team, Vector3.UP, 1.0, ExplosionFX.Kind.AIR_BOMB, 
		AirBomb.SOUND_DB)
	game.apply_blast(q + Vector3.UP * 1.1, team, null, AirBomb.LETHAL, AirBomb.BLAST, 
		AirBomb.DAMAGE, AirBomb.ARMOUR, null, Soldier.FLING_BOMB)
	if game.has_method("kick_camera"):
		game.kick_camera(q, 0.8)






func _progress(p: Dictionary) -> float:
	var u: = clampf((_t - float(p.delay)) / maxf(float(p.dur), 0.01), 0.0, 1.0)
	return 1.0 - pow(1.0 - u, 2.4)


func _process(delta: float) -> void :
	if not host:
		_t += delta
	var moving: = false
	for p: Dictionary in pieces:
		var mi: MeshInstance3D = p.node
		if mi == null or not is_instance_valid(mi):
			continue
		var raw: = clampf((_t - float(p.delay)) / maxf(float(p.dur), 0.01), 0.0, 1.0)
		if raw >= 1.0 and mi.has_meta(&"rested"):
			continue
		var e: = 1.0 - pow(1.0 - raw, 2.4)
		var from: Transform3D = p.from
		var to: Transform3D = p.to
		var o: = from.origin.lerp(to.origin, e)
		o.y = lerpf(from.origin.y, to.origin.y, e) + float(p.hop) * sin(PI * minf(raw * 1.6, 1.0))\
		* (1.0 - raw)
		var q: = from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), 
			smoothstep(0.0, 0.8, raw))
		mi.global_transform = Transform3D(Basis(q), o)
		if raw < 1.0:
			moving = true
			_dust(p, o, raw, delta)
		else:
			mi.set_meta(&"rested", true)
			_ignite_piece(p)
	if not _tails.is_empty():
		_tick_tails()
	if not moving and not pieces.is_empty():
		_tick_burn(delta)



func _dust(p: Dictionary, o: Vector3, raw: float, delta: float) -> void :
	if game == null or not game.has_method("spawn_dust"):
		return
	p["dust_t"] = float(p.get("dust_t", 0.0)) - delta
	if float(p.dust_t) > 0.0 or raw > 0.92:
		return
	p.dust_t = 0.09
	var along: = (p.to as Transform3D).origin - (p.from as Transform3D).origin
	var tint: Color = game.ground_dust_tint() if game.has_method("ground_dust_tint")\
	else Color(0.66, 0.58, 0.46, 0.0)
	game.spawn_dust(Vector3(o.x, 0.2, o.z), along, 4, 2.6 * (1.0 - raw * 0.6), 3.2, tint)





func _ignite_piece(p: Dictionary) -> void :
	if p.get("lit", false) or game == null:
		return
	p.lit = true
	var mi: MeshInstance3D = p.node
	var b: = mi.mesh.get_aabb()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(seed * 17 + String(p.name).hash())
	if game.has_method("burning_smoke"):
		for k in COLUMNS:
			var col: GPUParticles3D = game.burning_smoke()
			if col == null:
				break
			col.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(col)
			col.global_position = mi.global_transform * Vector3(
				rng.randf_range(b.position.x, b.end.x) * 0.6, b.end.y * 0.5, 
				rng.randf_range(b.position.z, b.end.z) * 0.6)
			_fires.append(col)



	var plates: Array = game.cookoff_plates() if game.has_method("cookoff_plates") else []
	for k in FLAMES:
		var foot0: = mi.global_transform * Vector3(rng.randf_range(b.position.x, b.end.x) * 0.7, 
			b.end.y * 0.3, rng.randf_range(b.position.z, b.end.z) * 0.7)
		if not plates.is_empty():
			_tail_flame(plates[(seed + k + String(p.name).hash()) % plates.size()], 
				Vector3(foot0.x, maxf(foot0.y, 0.0), foot0.z), rng)
			continue
		var f: = MeshInstance3D.new()
		f.mesh = Bomber.fire_quad()
		f.material_override = Bomber.fire_material()
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var h: = FLAME_SIZE.y * rng.randf_range(0.6, 1.2)
		f.scale = Vector3(FLAME_SIZE.x * rng.randf_range(0.7, 1.2), h, 1.0)
		f.set_instance_shader_parameter("seed", rng.randf())
		f.set_instance_shader_parameter("power", Bomber.FIRE_POWER)
		add_child(f)
		var foot: = mi.global_transform * Vector3(rng.randf_range(b.position.x, b.end.x) * 0.7, 
			b.end.y * 0.3, rng.randf_range(b.position.z, b.end.z) * 0.7)
		f.global_position = foot + Vector3.UP * h * 0.45
		_flames.append(f)
	var light: = OmniLight3D.new()
	light.light_color = Color(1.0, 0.5, 0.2)
	light.light_energy = 0.0
	light.omni_range = 16.0
	light.shadow_enabled = false
	light.set_meta(&"born", float(SimClock.ms()) * 0.001)
	add_child(light)
	light.global_position = mi.global_position + Vector3.UP * 2.0
	_lights.append(light)






func _tail_flame(plate: Dictionary, foot: Vector3, rng: RandomNumberGenerator) -> void :
	if _tail_quad == null:
		_tail_quad = QuadMesh.new()
		_tail_quad.size = Vector2.ONE
		_tail_shader = load("res://shaders/turret_plume.gdshader")
	var metres: float = plate.get("metres", 0.0)
	var aspect: float = float(plate.get("aspect", 0.42))
	var size: float
	if metres > 0.0:
		size = metres * CookoffFX.XG_SCALE / Game.PITCH_COS
		aspect *= Game.PITCH_COS
	else:
		size = (CookoffFX.SIZE_MIN + CookoffFX.SIZE_MAX) * 0.5
	size *= rng.randf_range(TAIL_SCALE.x, TAIL_SCALE.y)
	var life: float = clampf(float(plate.get("life", 6.5)), CookoffFX.LIFE_MIN, CookoffFX.LIFE_MAX)
	var span: = TAIL_SPAN * rng.randf_range(0.85, 1.15)
	var tf: = {"quads": [], "mats": [], "size": size, "aspect": aspect, "foot": foot, 
		"deck": float(plate.get("deck", 0.08)), 
		"start": rng.randf_range(TAIL_FROM, TAIL_TO - span), 
		"span": span, 

		"rate": rng.randf_range(TAIL_SPEED.x, TAIL_SPEED.y) / maxf(span * life, 0.05), 
		"phase": rng.randf(), 
		"born": float(SimClock.ms()) * 0.001 + rng.randf_range(0.0, TAIL_CATCH_LATE), 
		"catch": rng.randf_range(TAIL_CATCH.x, TAIL_CATCH.y)}
	for q in 2:
		var mat: = ShaderMaterial.new()
		mat.shader = _tail_shader
		mat.set_shader_parameter("billboard", false)
		mat.set_shader_parameter("upright", false)
		mat.set_shader_parameter("roll", 0.0)
		mat.set_shader_parameter("plume_tint", Color(1.0, 1.0, 1.0))
		mat.set_shader_parameter("plume_gain", 1.0)
		mat.set_shader_parameter("whiten", 0.0)
		mat.set_shader_parameter("density", 1.0)
		mat.set_shader_parameter("sheet", plate["tex"])
		mat.set_shader_parameter("grid", plate["grid"])
		mat.set_shader_parameter("ease", plate.get("ease", 1.0))
		mat.set_shader_parameter("data_tex", plate.get("data"))
		mat.set_shader_parameter("has_data", plate.get("data") != null)
		mat.set_shader_parameter("has_flow", false)
		mat.set_shader_parameter("axis", Vector3.UP)
		mat.set_shader_parameter("pm_srgb", 1.0 if metres > 0.0 else 0.0)
		mat.set_shader_parameter("fire_energy", CookoffFX.XG_FIRE_ENERGY if metres > 0.0
			else CookoffFX.FIRE_ENERGY)
		ExplosionFX.set_regrade(mat, &"blast", plate.get("regrade", 0.0))
		mat.set_shader_parameter("progress", float(tf.start))
		mat.set_shader_parameter("fade", 0.0)
		var mi: = MeshInstance3D.new()
		mi.mesh = _tail_quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		mi.custom_aabb = AABB(Vector3.ONE * -1.2, Vector3.ONE * 2.4)
		add_child(mi)
		(tf.quads as Array).append(mi)
		(tf.mats as Array).append(mat)
	_place_tail(tf, TAIL_CATCH_FROM)
	_tails.append(tf)




func _place_tail(tf: Dictionary, k: float) -> void :
	var g: float = float(tf.size) * k
	var aspect: float = tf.aspect
	var foot: Vector3 = tf.foot
	for mi: MeshInstance3D in tf.quads:
		if not is_instance_valid(mi):
			continue
		mi.scale = Vector3(g * aspect, g, g * aspect)
		mi.global_position = foot + Vector3.UP * ((0.5 - float(tf.deck)) * g
			+ CookoffFX.SEAT_PUSH * g / CookoffFX.SIZE_MIN)





func _tick_tails() -> void :
	var t: = float(SimClock.ms()) * 0.001
	var burnt: = 1.0 - clampf(_burn_left / BURN_T, 0.0, 1.0)
	var going: = 1.0 - smoothstep(0.7, 1.0, burnt)
	var settle: = Engine.get_process_frames() % 10 == 0
	for tf: Dictionary in _tails:

		var caught: = smoothstep(0.0, float(tf.catch), t - float(tf.born))
		var start: float = float(tf.start) + TAIL_LATER * burnt
		var mats: Array = tf.mats
		for q in mats.size():
			var u: = fposmod(t * float(tf.rate) + float(tf.phase) + 0.5 * float(q), 1.0)
			var mat: ShaderMaterial = mats[q]
			mat.set_shader_parameter("progress", start + float(tf.span) * u)
			mat.set_shader_parameter("fade", sin(PI * u) * going * caught)


		if caught < 1.0 or settle:
			_place_tail(tf, lerpf(TAIL_CATCH_FROM, 1.0, caught) * lerpf(1.0, 0.6, burnt))

	for l: OmniLight3D in _lights:
		if is_instance_valid(l) and l.has_meta(&"born"):
			var lk: = smoothstep(0.0, TAIL_CATCH.y, t - float(l.get_meta(&"born")))
			if lk < 1.0:
				l.light_energy = 3.0 * lk
			else:
				l.remove_meta(&"born")




func _tick_burn(delta: float) -> void :
	if _burn_left <= 0.0:
		return
	_burn_left -= delta
	var k: = clampf(_burn_left / EMBER_T, 0.0, 1.0)
	var t: = float(SimClock.ms()) * 0.001
	for p: Dictionary in pieces:
		var mi: MeshInstance3D = p.node
		if mi != null and is_instance_valid(mi):
			mi.set_instance_shader_parameter(&"ember", k)
	var i: = 0
	for l: OmniLight3D in _lights:
		if is_instance_valid(l) and not l.has_meta(&"born"):
			l.light_energy = 3.0 * clampf(_burn_left / BURN_T, 0.0, 1.0)\
			* (0.8 + 0.2 * sin(t * 9.0 + float(i) * 2.1))
		i += 1
	var fire_k: = clampf(_burn_left / BURN_T, 0.0, 1.0)
	for f: MeshInstance3D in _flames:
		if is_instance_valid(f):
			f.set_instance_shader_parameter("power", Bomber.FIRE_POWER * fire_k
				* (0.65 + 0.35 * sin(t * (7.0 + float(i % 5)) + float(i) * 1.3)))
		i += 1
	if _burn_left <= 0.0:

		set_process(false)
		for c: GPUParticles3D in _fires:
			if is_instance_valid(c):
				c.emitting = false
		for f: MeshInstance3D in _flames:
			if is_instance_valid(f):
				f.queue_free()
		_flames.clear()
		for tf: Dictionary in _tails:
			for q: MeshInstance3D in tf.quads:
				if is_instance_valid(q):
					q.queue_free()
		_tails.clear()
		for l: OmniLight3D in _lights:
			if is_instance_valid(l):
				l.queue_free()
		_lights.clear()







func _register() -> void :
	if _registered or game == null:
		return
	_registered = true
	all.append(self)
	var arena = game.get("arena")
	var half: float = float(arena.half) if arena != null else 1000000000.0
	var region: = Rect2()
	for p: Dictionary in pieces:
		var to: Transform3D = p.to
		var body: = StaticBody3D.new()
		body.name = "%s_Body" % p.name
		body.collision_layer = 1
		body.collision_mask = 0
		add_child(body)
		body.global_transform = Transform3D(Basis(Vector3.UP, _yaw_of(to.basis)), to.origin)
		var slots: Array = []
		for f: Array in p.feet:
			var foot: = _foot_world(to, f)
			var cs: = CollisionShape3D.new()
			var bs: = BoxShape3D.new()
			bs.size = Vector3(foot.half.x * 2.0, foot.top - foot.bottom, foot.half.y * 2.0)
			cs.shape = bs
			body.add_child(cs)
			cs.global_transform = Transform3D(Basis(Vector3.UP, foot.yaw), 
				Vector3(foot.mid.x, (foot.top + foot.bottom) * 0.5, foot.mid.z))


			if absf(foot.mid.x) > half + 4.0 or absf(foot.mid.z) > half + 4.0:
				continue
			var ext: = _foot_extent(foot)
			if arena != null:
				var id: int = arena.add_box(Vector3(foot.mid.x, 0.0, foot.mid.z), 
					Vector3(ext.x, maxf(foot.top, 0.5), ext.y), null, 
					{"phantom": true, "walk": false})
				if id >= 0:


					var ids: PackedInt32Array = p.boxes
					ids.append(id)
					p.boxes = ids
			var r: = Rect2(foot.mid.x - ext.x * 0.5, foot.mid.z - ext.y * 0.5, ext.x, ext.y)
			region = r if region.size.x <= 0.0 else region.merge(r)
			slots.append_array(_slots(foot))
			if not Net.puppet():
				_evict(foot)
		p.body = body
		p.slots = slots
		var cover = game.get("cover")
		if cover != null and not slots.is_empty():
			cover.add_static(slots)
	if region.size.x > 0.0 and game.has_method("_renav"):
		game._renav(region.grow(2.0))
	if game.get("_log") == true:
		var nb: = 0
		var ns: = 0
		for p: Dictionary in pieces:
			nb += (p.boxes as PackedInt32Array).size()
			ns += (p.slots as Array).size()
		print("[bomber] wreck %s on the map: %d pieces, %d footprints boxed, %d cover slots, ground %s" % [
			name, pieces.size(), nb, ns, str(region)])





static func _foot_world(to: Transform3D, f: Array) -> Dictionary:
	var mid: Vector3 = to * (f[0] as Vector3)
	var half: Vector3 = f[2]
	var yaw: = _yaw_of(to.basis) + float(f[1])
	var top: = mid.y + half.y
	var bottom: = maxf(mid.y - half.y, 0.0)
	return {"mid": Vector3(mid.x, 0.0, mid.z), "yaw": yaw, "half": Vector2(half.x, half.z), 
		"top": maxf(top, bottom + 0.6), "bottom": bottom}


static func _yaw_of(b: Basis) -> float:
	var x: = b.x
	return atan2( - x.z, x.x)



static func _foot_extent(foot: Dictionary) -> Vector2:
	var ax: = Vector2(cos(float(foot.yaw)), - sin(float(foot.yaw)))
	var h: Vector2 = foot.half
	return Vector2(absf(ax.x) * h.x + absf(ax.y) * h.y, absf(ax.y) * h.x + absf(ax.x) * h.y) * 2.0




func _slots(foot: Dictionary) -> Array:
	var out: Array = []
	var yaw: = float(foot.yaw)
	var along: = Vector3(cos(yaw), 0.0, - sin(yaw))
	var across: = Vector3(sin(yaw), 0.0, cos(yaw))
	var h: Vector2 = foot.half
	if foot.top - foot.bottom < 1.2 and foot.bottom > 0.9:
		return out
	var reach: = maxf(h.x - SLOT_INSET, 0.0)
	var n: = maxi(2, int(reach * 2.0 / SLOT_GAP) + 1)
	for s: float in [-1.0, 1.0]:
		var normal: Vector3 = across * s
		for i in n:
			var u: = lerpf( - reach, reach, float(i) / float(n - 1))
			var cp: = CoverPoint.new()
			cp.kind = CoverPoint.Kind.HIGH
			cp.half_width = 1.4
			cp.position = foot.mid + along * u + normal * (h.y + SLOT_OUT)
			cp.position.y = 0.0
			cp.normal = normal
			cp.lean_axis = along * (1.0 if u >= 0.0 else -1.0)
			out.append(cp)
	return out



func _evict(foot: Dictionary) -> void :
	var men = game.get("soldiers")
	if men == null:
		return
	var yaw: = float(foot.yaw)
	var along: = Vector3(cos(yaw), 0.0, - sin(yaw))
	var across: = Vector3(sin(yaw), 0.0, cos(yaw))
	var h: Vector2 = foot.half
	for s in men:
		if not is_instance_valid(s) or s.dead:
			continue
		var d: Vector3 = s.global_position - foot.mid
		if d.y < -0.6 or d.y > foot.top + 1.0:
			continue
		var u: = d.dot(along)
		var w: = d.dot(across)
		if absf(u) >= h.x + Sandbags.BODY_R or absf(w) >= h.y + Sandbags.BODY_R:
			continue
		var out_w: = signf(w if absf(w) > 0.01 else 1.0) * (h.y + Sandbags.BODY_R + 0.1)
		var p: Vector3 = foot.mid + along * u + across * out_w
		s.global_position = Vector3(p.x, s.global_position.y, p.z)




func nav_blocks() -> Array:
	var out: Array = []
	for p: Dictionary in pieces:
		for f: Array in p.feet:
			var foot: = _foot_world(p.to, f)
			out.append({"at": foot.mid, "basis": Basis(Vector3.UP, float(foot.yaw)), 
				"size": Vector3((foot.half as Vector2).x * 2.0, foot.top, 
					(foot.half as Vector2).y * 2.0)})
	return out




static func box_ids() -> Array:
	var out: Array = []
	for w in all:
		if is_instance_valid(w):
			for p: Dictionary in (w as BomberWreck).pieces:
				out.append_array(Array(p.boxes as PackedInt32Array))
	return out



static func all_nav_blocks() -> Array:
	var out: Array = []
	for w in all:
		if is_instance_valid(w) and w.is_inside_tree():
			out.append_array((w as BomberWreck).nav_blocks())
	return out



static func clear_all() -> void :
	all.clear()


func _exit_tree() -> void :
	all.erase(self)







static func wing_off(g: Node, b: Bomber, side: int, s: int) -> void :
	if g == null or b == null:
		return
	var ps: = _pieces_scene()
	if ps == null:
		return
	var src: = ps.instantiate() as Node3D
	var wing_name: = "WingR" if side > 0 else "WingL"
	var mi: = src.get_node_or_null(wing_name) as MeshInstance3D
	var keep: Array = []
	for n in PIECES:
		if n != wing_name:
			keep.append(src.get_node_or_null(n))


	var model: = b.get_node_or_null("Model") as Node3D
	if model != null:
		for c in model.get_children():
			if c is Node3D and (c.name == "Body" or String(c.name).begins_with("Bay")):
				(c as Node3D).visible = false
		for k in keep:
			if k is MeshInstance3D:
				var piece: = MeshInstance3D.new()
				piece.mesh = (k as MeshInstance3D).mesh
				piece.transform = (k as MeshInstance3D).transform
				piece.set_instance_shader_parameter(&"burn", BURN_AIR)
				piece.set_instance_shader_parameter(&"ember", 1.0)
				model.add_child(piece)
	if mi != null:
		var f: = FallingWing.new()
		f.name = "%s_%s" % [b.name, wing_name]
		g.add_child(f)
		f.start(g, b, mi, wing_name, s)
	src.free()





class FallingWing extends Node3D:
	var game: Node = null
	var team: = 0
	var host: = false
	var piece_name: = ""
	var mesh: MeshInstance3D = null
	var src_mesh: Mesh = null
	var vel: = Vector3.ZERO
	var spin: = Vector3.ZERO
	var fall_seed: = 0
	var smoke: SmokeRibbon = null
	var t: = 0.0
	var _q: = PhysicsRayQueryParameters3D.new()

	func start(g: Node, b: Bomber, src: MeshInstance3D, n: String, s: int) -> void :
		game = g
		team = b.team
		host = not b.net_puppet
		piece_name = n
		fall_seed = s
		var rng: = RandomNumberGenerator.new()
		rng.seed = s * 13 + 5
		var xf: = b.global_transform * src.transform
		global_transform = xf
		src_mesh = src.mesh
		mesh = MeshInstance3D.new()
		mesh.mesh = src.mesh
		mesh.set_instance_shader_parameter(&"burn", BomberWreck.BURN_AIR)
		mesh.set_instance_shader_parameter(&"ember", 1.0)
		add_child(mesh)
		var out: = (b.global_basis.x * (1.0 if n == "WingR" else -1.0)).normalized()
		vel = b.air_velocity() * 0.85 + out * rng.randf_range(4.0, 8.0) + Vector3.UP * rng.randf_range(1.0, 4.0)
		spin = (b.global_basis.z * rng.randf_range(1.6, 3.2) * (1.0 if n == "WingR" else -1.0)
			+ Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.6, 0.6)))
		smoke = SmokeRibbon.make(g, SmokeRibbon.Kind.BURN, Bomber.FIRE_SMOKE[0], 
			Bomber.FIRE_SMOKE[1], Bomber.FIRE_SMOKE[2], Bomber.FIRE_SMOKE[3])

	func _physics_process(delta: float) -> void :
		t += delta
		vel.y -= Bomber.G * 0.85 * delta
		vel *= exp(-0.32 * delta)
		global_position += vel * delta
		var sp: = spin.length()
		if sp > 0.001:
			global_basis = Basis(spin / sp, sp * delta) * global_basis
		if smoke != null and is_instance_valid(smoke):
			smoke.add(global_position, 1.0)
		var low: = global_position.y - 2.0
		if low <= _ground() or t > 25.0:
			_land()

	func _ground() -> float:
		var space: = get_world_3d().direct_space_state
		_q.from = global_position
		_q.to = global_position + Vector3.DOWN * 60.0
		_q.collision_mask = Soldier.LAYER_WORLD
		var hit: = space.intersect_ray(_q)
		return (hit.position as Vector3).y if not hit.is_empty() else 0.0

	func _land() -> void :
		set_physics_process(false)
		if smoke != null and is_instance_valid(smoke):
			smoke.close()
		var here: = Vector3(global_position.x, 0.0, global_position.z)
		if host and game != null:
			if game.has_method("on_explosion"):
				game.on_explosion(here + Vector3.UP, team, Vector3.UP, 1.0, 
					ExplosionFX.Kind.VEHICLE, 3.0)
			if game.has_method("apply_blast"):
				game.apply_blast(here + Vector3.UP, team, null, Grenade.LETHAL * 2.0, 
					Grenade.BLAST * 2.0, Grenade.MAX_DAMAGE * 2.0, 120.0, null, Soldier.FLING_SHELL)
			if game.has_method("crush_terrain"):
				game.crush_terrain(here, 8.0, BomberWreck.CRUSH_POWER, vel.slide(Vector3.UP), 0.0, 0.9)

			var w: = BomberWreck.new()
			BomberWreck._made += 1
			w.name = "BomberWreck%d" % BomberWreck._made
			game.add_child(w)
			w.host = true
			w.game = game
			w.team = team
			w.seed = fall_seed
			w.at = here
			w.travel = vel.slide(Vector3.UP).normalized() if vel.slide(Vector3.UP).length() > 0.5\
			else Vector3.FORWARD
			var yaw: = atan2( - w.travel.x, - w.travel.z)
			var to: = Transform3D(Basis(Vector3.UP, yaw), here)
			var src: = (BomberWreck._pieces_scene().instantiate() as Node3D)
			var pm: = src.get_node_or_null(piece_name) as MeshInstance3D
			if pm != null:
				to.origin.y = BomberWreck._rest_y(game, to, pm)
				w.pieces.append(w._piece(piece_name, pm, global_transform, to, 0.0, 0.9, 0.4, 7.0))
				w._build_pieces()
			src.free()
			NetVehicles.bomber_wrecked(game, w)
			w._register()
		queue_free()
