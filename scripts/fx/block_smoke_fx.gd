class_name BlockSmokeFX
extends Node3D
























enum Kind{DUST, SMOKE, HOT, FLAME, COLUMN, BLAZE}

const PLUMES: = 16


const PUFFS: = 600

const FIRES: = 16

const K_A: Array[Vector4] = [
	Vector4(0.0, 4.5, 0.0, 0.0), 
	Vector4(0.0, 5.0, 0.0, 0.0), 
	Vector4(0.0, 6.0, 0.0, 0.35), 
	Vector4(16.0, 13.0, 0.0, 1.0), 
	Vector4(18.0, 12.0, 20.0, 1.0), 
	Vector4(18.0, 12.0, 20.0, 1.0), 
]


const K_B: Array[Vector4] = [
	Vector4(1.0, 0.06, 1.6, 1.05), 
	Vector4(1.0, 0.2, 1.5, 0.72), 
	Vector4(1.0, 0.25, 1.5, 0.55), 
	Vector4(1.0, 1.5, 2.5, 0.55), 
	Vector4(120.0, 5.0, 6.0, 0.62), 
	Vector4(120.0, 3.0, 6.0, 0.55), 
]
const K_C: Array[Vector4] = [
	Vector4(1.0, 0.3, 0.6, 0.0), 
	Vector4(1.0, 0.3, 0.55, 0.0), 
	Vector4(1.0, 0.3, 0.5, 0.0), 
	Vector4(0.42, 0.0, 0.0, 0.0), 
	Vector4(1.0, 0.0, 0.0, 0.11), 
	Vector4(0.5, 0.0, 0.0, 0.0), 
]


const FIRE_PUFF_B: = Vector4(1.0, 0.02, 0.35, 0.5)
const FIRE_PUFF_C: = Vector4(1.0, 0.5, 0.5, 0.0)



const ROOM_FLAME: = 0.3

const SMOULDER_RATE: = 2.6
const FIRE_RATE: = 2.6



const SEEP_S: = 6.0

static var plumes_made: = 0
static var fires_lit: = 0


var still: = false


const WHITE_VALUE: = 1.75
var dust_value: = -1.0

var _smoke_mat: ShaderMaterial = null
var _fire_mats: = {}
var _quad: QuadMesh = null
var _plumes: Array[Plume] = []
var _next: = 0


class Plume:
	var smoke: MultiMeshInstance3D = null
	var fire: MultiMeshInstance3D = null
	var n_smoke: = 0
	var n_fire: = 0
	var until: = -1.0


static func ready_to_draw() -> bool:
	return HullDamageFX.ready_to_draw()


func _ready() -> void :
	name = "BlockSmokeFX"


func _material() -> ShaderMaterial:
	if _smoke_mat != null:
		return _smoke_mat
	var m: = ShaderMaterial.new()
	m.shader = HullDamageFX._shader
	m.set_shader_parameter(&"sheet", HullDamageFX._sheet)
	m.set_shader_parameter(&"grid", HullDamageFX._grid)
	m.set_shader_parameter(&"frames", HullDamageFX._frames)
	m.set_shader_parameter(&"deck", HullDamageFX._deck)
	m.set_shader_parameter(&"cell_aspect", HullDamageFX._cell_aspect)

	m.set_shader_parameter(&"kinds", PackedVector4Array(K_A))
	var kb: = PackedVector4Array(K_B)
	if dust_value > 0.0:
		kb[Kind.DUST].w = dust_value
	m.set_shader_parameter(&"kinds_b", kb)
	m.set_shader_parameter(&"kinds_c", PackedVector4Array(K_C))
	var w: = Vector3.ZERO if still else _wind()
	m.set_shader_parameter(&"wind", w)
	m.set_shader_parameter(&"lean", w * HullDamageFX.WIND_LEAN)
	_smoke_mat = m
	return m


static func _wind() -> Vector3:
	var w2: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS)
	return Vector3(w2.x, 0.0, w2.y)





func _fire_material(p: Dictionary) -> ShaderMaterial:
	var tex: Texture2D = p.get("tex")
	var key: = tex.resource_path if tex != null else ""
	if _fire_mats.has(key):
		return _fire_mats[key]
	var m: = ShaderMaterial.new()
	m.shader = HullDamageFX._shader
	var grid: Vector2 = p.get("grid", Vector2(12, 8))
	var frames: = grid.x * grid.y
	var life: float = clampf(float(p.get("life", 6.5)), 3.0, 12.0)
	m.set_shader_parameter(&"sheet", tex)
	m.set_shader_parameter(&"grid", grid)
	m.set_shader_parameter(&"frames", frames)
	m.set_shader_parameter(&"deck", float(p.get("deck", 0.08)))
	m.set_shader_parameter(&"cell_aspect", float(p.get("aspect", 0.42)))
	var xg: = float(p.get("metres", 0.0)) > 0.0
	m.set_shader_parameter(&"pm_srgb", 1.0 if xg else 0.0)
	m.set_shader_parameter(&"fire_energy", CookoffFX.XG_FIRE_ENERGY if xg else CookoffFX.FIRE_ENERGY)
	ExplosionFX.set_regrade(m, &"blast", float(p.get("regrade", 0.0)))
	var a: = PackedVector4Array(K_A)
	var b: = PackedVector4Array(K_B)
	var c: = PackedVector4Array(K_C)
	var rate: = frames / life
	a[Kind.DUST] = Vector4(0.0, rate, 0.0, 1.0)
	b[Kind.DUST] = FIRE_PUFF_B
	c[Kind.DUST] = FIRE_PUFF_C
	a[Kind.FLAME] = Vector4(HullDamageFX.TAIL_SPAN * frames, rate, 0.0, 1.0)
	b[Kind.FLAME] = Vector4(1.0, 2.5, 4.0, 0.6)
	c[Kind.FLAME] = Vector4(1.0, 0.0, 0.0, 0.0)
	m.set_shader_parameter(&"kinds", a)
	m.set_shader_parameter(&"kinds_b", b)
	m.set_shader_parameter(&"kinds_c", c)
	m.set_shader_parameter(&"wind", _wind())
	m.set_shader_parameter(&"lean", _wind() * HullDamageFX.WIND_LEAN)
	_fire_mats[key] = m
	return m


func _batch(count: int, mat: Material, nm: String) -> MultiMeshInstance3D:
	if _quad == null:
		_quad = QuadMesh.new()
		_quad.size = Vector2.ONE
		_quad.subdivide_depth = 4
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _quad
	mm.instance_count = count
	mm.visible_instance_count = 0

	mm.custom_aabb = AABB(Vector3(-40.0, -30.0, -40.0), Vector3(80.0, 80.0, 80.0))
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.top_level = true
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mmi.visible = false


	add_child(mmi)
	return mmi




func _claim(at: Vector3, game: Node) -> Plume:
	if _plumes.size() < PLUMES:
		var p: = Plume.new()
		p.smoke = _batch(PUFFS, _material(), "Smoke%d" % _plumes.size())
		_plumes.append(p)
	var pl: = _plumes[_next]
	_next = (_next + 1) % PLUMES
	pl.n_smoke = 0
	pl.n_fire = 0
	pl.until = -1.0
	for mmi in [pl.smoke, pl.fire]:
		if mmi == null:
			continue
		(mmi as MultiMeshInstance3D).multimesh.visible_instance_count = 0
		(mmi as MultiMeshInstance3D).global_transform = Transform3D(Basis(), at)
		(mmi as MultiMeshInstance3D).visible = false
	_sort(pl.smoke, at, game)
	plumes_made += 1
	return pl


func _sort(mmi: MultiMeshInstance3D, at: Vector3, game: Node) -> void :
	var fx = game.get("_explosions") if game != null else null
	if fx != null and fx.has_method(&"sort_with_blast"):
		fx.sort_with_blast(mmi, at)
	else:
		mmi.sorting_use_aabb_center = false
		mmi.sorting_offset = 0.5










func hit(game: Node, at: Vector3, out: Vector3, seat: Vector3, power: float, smoulder: float, 
		fire: float, rng: RandomNumberGenerator) -> void :
	if not ready_to_draw():
		return
	var pl: = _claim(at, game)
	var now: = BlockDebris.now()
	var k: = sqrt(clampf(power, 0.4, 5.0))
	var n0: = out.normalized() if out.length_squared() > 0.01 else Vector3.UP
	var up_k: = 1.0 if n0.y < 0.7 else 0.0


	for _i in int(round((7.0 + 3.0 * k) * (1.0 if up_k > 0.0 else 0.45))):
		var dir: = _cone(n0, 0.75, rng)
		var vel: = dir * rng.randf_range(4.0, 10.5) * k + Vector3.UP * rng.randf_range(0.2, 1.4)
		_puff(pl, Kind.DUST, at + n0 * 0.3, vel, Vector2(1.4 * k, rng.randf_range(5.0, 7.0) * k), 
			rng.randf_range(3.6, 6.2), rng.randf_range(0.5, 0.75), rng.randf_range(-0.15, 0.35), 
			HullDamageFX.PUFF_WIN, now + rng.randf_range(0.0, 0.06), rng)

	for _i in int(round(3.0 + 1.5 * k)):
		var dir: = _cone(n0, 0.5, rng)
		var vel: = dir * rng.randf_range(2.0, 5.5) * k + Vector3.UP * rng.randf_range(0.5, 1.5)
		_puff(pl, Kind.SMOKE, at + n0 * 0.4, vel, Vector2(0.9 * k, rng.randf_range(3.8, 5.0) * k), 
			rng.randf_range(4.5, 7.0), rng.randf_range(0.8, 1.0), 0.9, HullDamageFX.PUFF_WIN, 
			now + rng.randf_range(0.04, 0.2), rng)

	if up_k > 0.0:
		for _i in 3:
			var vel: = n0 * rng.randf_range(0.3, 0.9) + Vector3.DOWN * rng.randf_range(0.6, 1.4)
			_puff(pl, Kind.DUST, at + n0 * 0.35 + Vector3.DOWN * 0.6, vel, 
				Vector2(0.7 * k, rng.randf_range(2.4, 3.4) * k), rng.randf_range(3.0, 4.2), 0.6, -0.5, 
				HullDamageFX.PUFF_WIN, now + rng.randf_range(0.35, 1.2), rng)

	var fmat: = _jet_material(game, at)
	if fmat != null:
		_ensure_fire(pl, fmat, at, game)
		for _i in int(round(3.0 + 1.5 * k)):
			var dir: = _cone(n0, 0.5, rng)
			var vel: = dir * rng.randf_range(3.5, 8.0) * k + Vector3.UP * 0.8
			_puff(pl, Kind.DUST, at + n0 * 0.2, vel, Vector2(1.1 * k, rng.randf_range(3.2, 4.4) * k), 
				rng.randf_range(0.5, 0.9), 1.0, 0.8, Vector2(0.45, 0.5), now + rng.randf_range(0.0, 0.05), 
				rng, true)

	var t: = now + 1.0
	var end: = now + smoulder
	while t < end and pl.n_smoke < PUFFS - 2:
		var fade: = clampf((end - t) / maxf(smoulder * 0.35, 0.1), 0.0, 1.0)
		var vel: = n0 * rng.randf_range(0.6, 1.6) * up_k + Vector3.UP * rng.randf_range(0.3, 0.8)
		_puff(pl, Kind.SMOKE, seat + n0 * 0.25, vel, Vector2(1.1, rng.randf_range(5.2, 7.0)), 
			rng.randf_range(6.5, 8.5), (0.75 + 0.25 * rng.randf()) * fade, HullDamageFX.PUFF_RISE * 1.2, 
			HullDamageFX.PUFF_WIN, t, rng)
		t += rng.randf_range(0.6, 1.4) / SMOULDER_RATE


	if fire > 0.0:
		fires_lit += 1
		var seat_f: = seat + n0 * 0.15 * up_k
		if fmat != null:
			var fs: = _flame_size(game, at, ROOM_FLAME)
			_loop(pl, Kind.FLAME, seat_f + Vector3.DOWN * 0.2, fs, now + 0.6, now + fire, rng)
		t = now + 0.8
		end = now + fire
		while t < end and pl.n_smoke < PUFFS - 2:
			var fade: = clampf((end - t) / maxf(fire * 0.3, 0.1), 0.0, 1.0)
			var vel: = n0 * rng.randf_range(0.6, 1.6) * up_k + Vector3.UP * rng.randf_range(0.6, 1.2)
			_puff(pl, Kind.HOT, seat_f + n0 * 0.2, vel, Vector2(1.6, rng.randf_range(6.5, 8.5)), 
				rng.randf_range(7.5, 9.5), (0.85 + 0.15 * rng.randf()) * maxf(fade, 0.3), 
				HullDamageFX.HOT_RISE, HullDamageFX.HOT_WIN, t, rng)
			t += rng.randf_range(0.7, 1.3) / FIRE_RATE
	_show(pl)








func vent(game: Node, at: Vector3, gaps: Array, k: float, rng: RandomNumberGenerator, seep: = 1.0) -> void :
	if not ready_to_draw() or gaps.is_empty():
		return
	var pl: = _claim(at, game)
	var now: = BlockDebris.now()
	for gp: Array in gaps:
		var p: Vector3 = gp[0]
		var n: Vector3 = (gp[1] as Vector3).normalized()
		var hw: float = gp[2]
		var lo: float = gp[3]
		var hi: float = gp[4]
		var along: = n.cross(Vector3.UP).normalized()
		var tall: = hi - lo

		var wk: = clampf(hw * tall / 1.1, 0.6, 1.8)
		var mouth: = Vector3(p.x, lo + tall * 0.45, p.z) + n * 0.15

		for _i in int(round(3.0 + 4.0 * wk * k)):
			var dir: = _cone(n, 0.6, rng)
			var vel: = dir * rng.randf_range(2.5, 6.5) * k + Vector3.UP * rng.randf_range(0.1, 0.7)
			var off: = along * rng.randf_range( - hw, hw) * 0.7 + Vector3.UP * rng.randf_range(-0.3, 0.3) * tall
			_puff(pl, Kind.DUST, mouth + off, vel, Vector2(0.55 * k, rng.randf_range(2.6, 3.6) * k), 
				rng.randf_range(2.6, 4.2), rng.randf_range(0.45, 0.7), rng.randf_range(-0.1, 0.25), 
				HullDamageFX.PUFF_WIN, now + rng.randf_range(0.02, 0.09), rng)

		for _i in int(round(1.0 + 2.0 * wk * k)):
			var dir: = _cone(n, 0.45, rng)
			var vel: = dir * rng.randf_range(1.5, 3.5) * k + Vector3.UP * rng.randf_range(0.3, 0.9)
			_puff(pl, Kind.SMOKE, mouth + Vector3.UP * tall * 0.15 + along * rng.randf_range( - hw, hw) * 0.5, vel, 
				Vector2(0.45 * k, rng.randf_range(2.2, 3.0) * k), rng.randf_range(3.5, 5.5), 
				rng.randf_range(0.55, 0.8), 0.6, HullDamageFX.PUFF_WIN, now + rng.randf_range(0.05, 0.18), rng)

		var top: = Vector3(p.x, hi - 0.15, p.z) + n * 0.1
		var t: = now + 0.7
		var end: = now + SEEP_S * seep * rng.randf_range(0.8, 1.15)
		var sk: = lerpf(0.5, 1.0, seep)
		while t < end and pl.n_smoke < PUFFS - 2:
			var fade: = clampf((end - t) / maxf((end - now) * 0.55, 0.1), 0.0, 1.0)
			var vel: = n * rng.randf_range(0.25, 0.6) + Vector3.UP * rng.randf_range(0.2, 0.5)
			_puff(pl, Kind.SMOKE, top + along * rng.randf_range( - hw, hw) * 0.6, vel, 
				Vector2(0.6, rng.randf_range(2.2, 3.0)) * sk, rng.randf_range(4.5, 6.5) * sk, 
				(0.4 + 0.25 * rng.randf()) * fade * sk, HullDamageFX.PUFF_RISE, HullDamageFX.PUFF_WIN, t, rng)
			t += rng.randf_range(0.35, 0.7) / clampf(wk, 0.8, 1.5)
	_show(pl)





func leak(game: Node, at: Vector3, gaps: Array, from: float, till: float, rng: RandomNumberGenerator) -> void :
	if not ready_to_draw() or gaps.is_empty():
		return
	var pl: = _claim(at, game)
	var now: = BlockDebris.now()
	for gp: Array in gaps:
		var p: Vector3 = gp[0]
		var n: Vector3 = (gp[1] as Vector3).normalized()
		var hw: float = gp[2]
		var lo: float = gp[3]
		var hi: float = gp[4]
		var along: = n.cross(Vector3.UP).normalized()
		var wk: = clampf(hw * (hi - lo) / 1.1, 0.6, 1.6)
		var top: = Vector3(p.x, hi - 0.28, p.z) + n * 0.12
		var t: = now + from + rng.randf() * 0.8
		var end: = now + till
		while t < end and pl.n_smoke < PUFFS - 2:
			var fade: = clampf((end - t) / maxf((till - from) * 0.4, 0.1), 0.0, 1.0)
			var vel: = n * rng.randf_range(0.2, 0.5) + Vector3.UP * rng.randf_range(0.12, 0.35)
			_puff(pl, Kind.DUST, top + along * rng.randf_range( - hw, hw) * 0.6, vel, 
				Vector2(0.4, rng.randf_range(1.3, 1.9)), rng.randf_range(2.6, 4.0), 
				(0.34 + 0.2 * rng.randf()) * fade, HullDamageFX.PUFF_RISE * 0.6, HullDamageFX.PUFF_WIN, t, rng)
			t += rng.randf_range(0.6, 1.15) / clampf(wk, 0.8, 1.4)
	_show(pl)



static func _cone(n: Vector3, spread: float, rng: RandomNumberGenerator) -> Vector3:
	var side: = n.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up2: = side.cross(n).normalized()
	var a: = rng.randf() * TAU
	var r: = rng.randf_range(0.0, spread)
	return (n + (side * cos(a) + up2 * sin(a)) * r).normalized()



func _puff(pl: Plume, kind: int, at: Vector3, vel: Vector3, size: Vector2, life: float, 
		opacity: float, rise: float, win: Vector2, born: float, rng: RandomNumberGenerator, 
		in_fire: = false) -> void :
	var mmi: = pl.fire if in_fire else pl.smoke
	if mmi == null:
		return
	var i: = pl.n_fire if in_fire else pl.n_smoke
	if i >= mmi.multimesh.instance_count:
		return
	if vel.length_squared() < 1e-06:
		vel = Vector3(0.0, 0.001, 0.0)
	var b: = Basis(vel, Vector3(size.x, size.y, life), Vector3(rng.randf_range(win.x, win.y), rng.randf(), rise))
	mmi.multimesh.set_instance_transform(i, Transform3D(b, at - mmi.global_position))
	var cells: = HullDamageFX.PUFF_CELLS
	var start: = float(rng.randi_range(cells.x, cells.y))
	if in_fire:
		var g: Vector2 = (mmi.material_override as ShaderMaterial).get_shader_parameter(&"grid")
		start = floor(g.x * g.y * rng.randf_range(0.12, 0.3))
	mmi.multimesh.set_instance_custom_data(i, Color(born, born + life + 0.5, start, 
		float(kind) + clampf(opacity, 0.0, 1.0) * 0.5))
	if in_fire:
		pl.n_fire += 1
		mmi.multimesh.visible_instance_count = pl.n_fire
	else:
		pl.n_smoke += 1
		mmi.multimesh.visible_instance_count = pl.n_smoke
	pl.until = maxf(pl.until, born + life + 0.6)




func _loop(pl: Plume, kind: int, seat: Vector3, fs: Vector2, born: float, until: float, 
		rng: RandomNumberGenerator) -> void :
	if pl.fire == null:
		return
	var g: Vector2 = (pl.fire.material_override as ShaderMaterial).get_shader_parameter(&"grid")
	var start: = int(g.x * g.y * rng.randf_range(HullDamageFX.TAIL_FROM.x, HullDamageFX.TAIL_FROM.y))
	var b: = Basis(Vector3(1.0, 0.0, 0.0), Vector3(fs.x, fs.y, rng.randf()), Vector3(0.0, 0.0, 1.0))
	for half in 2:
		var i: = pl.n_fire
		if i >= pl.fire.multimesh.instance_count:
			return
		pl.fire.multimesh.set_instance_transform(i, Transform3D(b, seat - pl.fire.global_position))
		pl.fire.multimesh.set_instance_custom_data(i, Color(born, until, float(start) + 0.5 * float(half), 
			float(kind) + 0.5))
		pl.n_fire += 1
		pl.fire.multimesh.visible_instance_count = pl.n_fire
	pl.until = maxf(pl.until, until + 0.5)



func _jet_material(game: Node, at: Vector3) -> ShaderMaterial:
	var p: = _jet(game, at)
	return null if p.is_empty() else _fire_material(p)


static func _jet(game: Node, at: Vector3) -> Dictionary:
	if game == null or not game.has_method("cookoff_plates"):
		return {}
	var plates: Array = []
	for p: Dictionary in game.cookoff_plates():
		var tex: Texture2D = p.get("tex")
		var path: = tex.resource_path if tex != null else ""

		if not (path.contains("geyser") or path.contains("fountain")):
			plates.append(p)
	if plates.is_empty():
		return {}
	return plates[posmod(hash(Vector2i(roundi(at.x), roundi(at.z))), plates.size())]


func _ensure_fire(pl: Plume, mat: ShaderMaterial, at: Vector3, game: Node) -> void :
	if pl.fire == null:
		pl.fire = _batch(FIRES, mat, "Fire")
	pl.fire.material_override = mat
	pl.fire.global_transform = Transform3D(Basis(), at)

	_sort(pl.fire, at, game)
	pl.fire.sorting_offset -= 0.05





func _flame_size(game: Node, at: Vector3, scale: float) -> Vector2:
	var p: = _jet(game, at)
	var metres: float = float(p.get("metres", 0.0))
	var aspect: float = float(p.get("aspect", 0.42))
	if metres <= 0.0:
		var h0: = (CookoffFX.SIZE_MIN + CookoffFX.SIZE_MAX) * 0.5 * scale
		return Vector2(h0 * aspect, h0)
	var h: = metres * scale / Game.PITCH_COS
	return Vector2(h * aspect * Game.PITCH_COS, h)



func _show(pl: Plume) -> void :
	for mmi in [pl.smoke, pl.fire]:
		if mmi != null and (mmi as MultiMeshInstance3D).multimesh.visible_instance_count > 0:
			(mmi as MultiMeshInstance3D).visible = true
	var now: = BlockDebris.now()
	var stamp: = pl.until
	get_tree().create_timer(maxf(pl.until - now, 0.1), true, false, true).timeout.connect(
		func() -> void :
			if not is_instance_valid(self) or pl.until != stamp:
				return
			for mmi in [pl.smoke, pl.fire]:
				if mmi != null:
					(mmi as MultiMeshInstance3D).visible = false)
