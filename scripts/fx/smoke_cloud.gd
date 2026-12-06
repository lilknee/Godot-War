class_name SmokeCloud
extends Node3D


































const RADIUS: = 7.4



const HEIGHT: = 6.2








const COVER_K: = 1.15
static var bigger_on: bool = not UserArgs.args.has("--oldsmokesize")

var _k: = 1.0



static func canister_k() -> float:
	return COVER_K if bigger_on else 1.0










const BUILD: = 2.6
const HOLD: = 22.0
const FADE: = 9.5





const OPAQUE_MIN: = 0.42












static var linger_on: bool = not UserArgs.args.has("--oldsmokeend")







static var seen_on: bool = not UserArgs.args.has("--oldsmokewidth")
const LINGER: = 4.5
const LINGER_END: = 0.55
const OPAQUE_LINGER: = 0.28


var _plate_last: = -2






const BLOCK_FRACTION: = 0.82






const PUFFS: = 44
const PUFF_SIZE: = 5.1
const PUFF_END: = 8.6






const TINT: = Color(0.9, 0.895, 0.875)




const TRAIL_TINT: = Color(0.52, 0.51, 0.49)














static var wind: = Vector3(0.55, 0.0, -0.35)





static func _drift_accel() -> Vector3:
	var life: = BUILD + HOLD + FADE
	return wind * (2.0 / (life * life))






const ROOM_SMOKE: = preload("res://scripts/fx/room_smoke.gd")
var in_room: = false
var room_c: = Vector3.ZERO
var room_half: = Vector2.ZERO
var room_u: = Vector2.RIGHT
var room_y: = Vector2.ZERO
var room_open: = false
var room_gaps: Array = []
var room_queue: Array = []
var room_slots: = PackedInt32Array()
var keep_out: = PackedFloat32Array()


var keep_b: Array = []
var keep_look: = PackedFloat32Array()
var keep_wait: = 0.0

var dark: = false

var team: = 0

var seat: = Vector3.ZERO





var reach_now: = INF
var age: = 0.0
var live: = true




var conceals: = true

var _p: GPUParticles3D = null
var _mat: StandardMaterial3D = null

var _tint: = TINT






var _plate_slot: = -1
var _plate_track: = {}
var _plate_life: = 0.0
var _plate_scale: = 1.0
var _plate_dt: = 0.5



var _plate_grow_time: = 0.0
var _plate_grow_from: = 1.0

static var _atlas: ImageTexture = null






static var _warm: SmokeCloud = null






static func release_warm() -> void :
	if _warm != null and is_instance_valid(_warm):
		_warm.free()
	_warm = null


static func warm() -> void :
	if _warm != null:
		return
	_warm = SmokeCloud.new()
	_warm.name = "SmokeWarm"
	_warm._build()
	_warm._p.emitting = false







func tint(col: Color) -> void :
	_tint = col
	if _plate_slot >= 0 and ExplosionFX.current != null and is_instance_valid(ExplosionFX.current):
		ExplosionFX.current.tint_smoke(_plate_slot, col)

		for sl in room_slots:
			ExplosionFX.current.tint_smoke(sl, col)
	elif _mat != null:
		_mat.albedo_color = Color(col.r, col.g, col.b, _mat.albedo_color.a)







func ignite(at: Vector3, in_team: int, k: = -1, held: = true) -> void :
	seat = at
	team = in_team
	take = k
	_k = COVER_K if (bigger_on and k < 0) else 1.0
	global_position = at

	if held:
		ROOM_SMOKE.hold(self, at)



	if _light_plate(at):
		dark = BlackFog.on and BlackFog.black_at(at)
		if not keep_b.is_empty():
			ROOM_SMOKE.look(self, INF)
		reach_now = reach()
		return
	_build()
	reach_now = reach()




var take: = -1









static func deal_takes(n: int, at: Vector3) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var fx: = ExplosionFX.current
	var count: = fx.smoke_count() if fx != null and is_instance_valid(fx)\
	and fx.has_smoke_plates() else 0
	if count <= 0 or n <= 0:
		out.resize(maxi(n, 0))
		out.fill(-1)
		return out
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(floori(at.x), floori(at.y), floori(at.z)))
	var deck: = PackedInt32Array()
	for i in count:
		deck.append(i)
	for i in range(count - 1, 0, -1):
		var j: = rng.randi_range(0, i)
		var t: = deck[i]
		deck[i] = deck[j]
		deck[j] = t
	for i in n:
		out.append(deck[i % count])
	return out






func _light_plate(at: Vector3) -> bool:
	var fx: = ExplosionFX.current
	if fx == null or not is_instance_valid(fx) or not fx.has_smoke_plates():
		return false

	if in_room:
		return ROOM_SMOKE.light(self, fx)


	var k: = take if take >= 0 and take < fx.smoke_count()\
	else ExplosionFX.smoke_pick(at, fx.smoke_count())
	var track: = fx.smoke_track(k)
	if track.is_empty():
		return false
	var slot: = fx.smoke_plate(at, at.y, k, _k, {}, 1.0, keep_out)
	if slot < 0:
		return false
	_plate_slot = slot
	_plate_track = track
	_plate_life = fx.smoke_duration(k)
	_plate_scale = fx.preset.smoke_plate_scale * fx.smoke_vary(at).x * _k
	_plate_grow_time = 0.0 if ExplosionFX.no_smoke_open or not bool(track.get("open", true))\
	else fx.preset.smoke_grow_time
	_plate_grow_from = fx.preset.smoke_grow_from
	var times: PackedFloat32Array = track.times
	_plate_dt = maxf(times[1] - times[0], 0.05)


	_plate_last = _find_last(track)


	if _smoke_log:
		print("[smoke]%s %s at (%d, %d)" % ["" if Net.role == Net.Role.OFF
			else (" host" if Net.role == Net.Role.HOST else " joiner"), 
			fx.smoke_name(k), floori(at.x), floori(at.z)])
	return true

static var _smoke_log: = UserArgs.args.has("--log")




func _plate_sample() -> int:
	var n: int = (_plate_track.times as PackedFloat32Array).size()
	return clampi(int(round(age / _plate_dt)), 0, n - 1)





func _plate_size() -> float:
	if age >= _plate_grow_time:
		return _plate_scale
	return _plate_scale * ExplosionFX.smoke_grow(age, _plate_grow_time, _plate_grow_from)


func _build() -> void :
	if _atlas == null:
		_atlas = ExplosionFX.puff_atlas(128, 31337)

	_p = GPUParticles3D.new()
	_p.amount = PUFFS
	_p.lifetime = BUILD + HOLD + FADE
	_p.one_shot = true



	_p.explosiveness = clampf(1.0 - BUILD / _p.lifetime, 0.0, 1.0)
	_p.emitting = true
	_p.local_coords = false
	_p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH



	var reach: = RADIUS * _k * 2.4
	_p.visibility_aabb = AABB(Vector3( - reach, -2.0, - reach), 
		Vector3(reach * 2.0, HEIGHT * _k + 8.0, reach * 2.0))

	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX


	pm.emission_box_extents = Vector3(RADIUS * _k * 0.34, 0.8, RADIUS * _k * 0.34)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 78.0


	pm.flatness = 0.7
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.55
	pm.gravity = _drift_accel()
	pm.damping_min = 0.35
	pm.damping_max = 0.85
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -5.0
	pm.angular_velocity_max = 5.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.lifetime_randomness = 0.22
	pm.scale_min = PUFF_SIZE * 0.62
	pm.scale_max = PUFF_SIZE * 1.3



	pm.scale_curve = ExplosionFX.ramp_curve(1.0, PUFF_END / PUFF_SIZE, 0.3, 0.42)
	pm.color_ramp = _density_ramp()



	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.86, 1.06)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.3
	pm.turbulence_noise_scale = 2.4
	pm.turbulence_influence_min = 0.06
	pm.turbulence_influence_max = 0.22
	_p.process_material = pm

	_mat = ExplosionFX.puff_material(_atlas)
	_mat.albedo_color = TINT







	_mat.proximity_fade_distance = 1.1
	_p.draw_pass_1 = ExplosionFX.puff_quad()
	_p.material_override = _mat







	_p.position = Vector3(0.0, HEIGHT * _k * 0.34, 0.0)
	add_child(_p)





	var fx: = ExplosionFX.current
	if is_inside_tree() and fx != null and is_instance_valid(fx) and not ExplosionFX.old_part_sort:
		fx._sort_on_ground(_p, seat)




func density() -> float:
	if in_room:
		return ROOM_SMOKE.density(age)


	if _plate_slot >= 0:
		if not (_plate_track.cyl[_plate_sample()] as PackedFloat32Array).is_empty():
			return 1.0
		return _linger_k()
	if age < BUILD:



		var u: = clampf(age / BUILD, 0.0, 1.0)
		return u * u * (3.0 - 2.0 * u)
	if age < BUILD + HOLD:
		return 1.0
	return clampf(1.0 - (age - BUILD - HOLD) / FADE, 0.0, 1.0)








func reach() -> float:
	if in_room:
		return ROOM_SMOKE.reach(self)


	if _plate_slot >= 0:
		var i: = _plate_sample()
		var r: PackedFloat32Array = _plate_track.reach

		if i > _last() and _linger_k() > 0.0:
			return r[_last()] * _plate_size() + 0.5
		return maxf(r[i], r[mini(i + 1, r.size() - 1)]) * _plate_size() + 0.5
	return (RADIUS + HEIGHT) * _k








func blocks(a: Vector3, b: Vector3) -> bool:
	if not live:
		return false

	if in_room:
		return ROOM_SMOKE.hides(self, a, b)
	if _plate_slot >= 0:
		return _plate_blocks(a, b)
	var d: = density()
	if d < (OPAQUE_LINGER if linger_on else OPAQUE_MIN):
		return false
	var r: = RADIUS * _k * BLOCK_FRACTION * d
	var hit: = _closest_on(a, b, seat, _drift_axis_top())
	if hit.x >= r:
		return false














	return a.lerp(b, hit.y).y <= seat.y + HEIGHT * _k * 1.15














func _plate_blocks(a: Vector3, b: Vector3) -> bool:
	var i: = _plate_sample()
	var s: = _plate_size()

	if i > _last():
		var lk: = _linger_k()
		if lk <= 0.0:
			return false

		return _cyl_blocks(_plate_track.cyl[_last()], s, lk, a, b)
	return _cyl_blocks(_plate_track.cyl[i], s, 1.0, a, b)




func _linger_k() -> float:
	if not linger_on or _last() < 0:
		return 0.0
	var over: = age - float(_last()) * _plate_dt
	if over <= 0.0 or over >= LINGER:
		return 0.0
	return lerpf(1.0, LINGER_END, over / LINGER)



func _last() -> int:
	if _plate_last != -2:
		return _plate_last

	return _find_last(_plate_track)


static func _find_last(track: Dictionary) -> int:
	var cyls: Array = track.get("cyl", [])
	for i in range(cyls.size() - 1, -1, -1):
		if not (cyls[i] as PackedFloat32Array).is_empty():
			return i
	return -1




func cover_left() -> float:
	if not live or not conceals:
		return 0.0
	if in_room:
		return ROOM_SMOKE.cover_left(self)
	if _plate_slot >= 0:
		if _last() < 0:
			return 0.0
		var end: = float(_last()) * _plate_dt + _plate_dt * 0.5 + (LINGER if linger_on else 0.0)
		return clampf(minf(end, _plate_life) - age, 0.0, 999.0)
	var d_min: = OPAQUE_LINGER if linger_on else OPAQUE_MIN
	return clampf(BUILD + HOLD + FADE * (1.0 - d_min) - age, 0.0, 999.0)




static func line_cover_left(smokes: Array, a: Vector3, b: Vector3) -> float:
	var best: = 0.0
	for c in smokes:
		if not is_instance_valid(c) or not c.live or not c.conceals:
			continue
		var left: float = c.cover_left()
		if left > best and c.blocks(a, b):
			best = left
	return best




func _cyl_blocks(cyl: PackedFloat32Array, s: float, rk: float, a: Vector3, b: Vector3) -> bool:
	var px: = b.x - a.x
	var pz: = b.z - a.z
	var pl: = px * px + pz * pz
	var inv: = 1.0 / pl if pl > 1e-05 else 0.0
	for j in range(0, cyl.size(), 5):
		var r: = cyl[j + 2] * s * rk
		var cx: = seat.x + cyl[j] * s - a.x
		var cz: = seat.z + cyl[j + 1] * s - a.z
		var u: = clampf((cx * px + cz * pz) * inv, 0.0, 1.0)
		var ex: = px * u - cx
		var ez: = pz * u - cz
		if ex * ex + ez * ez >= r * r:
			continue
		var foot: = seat + Vector3(cyl[j] * s, cyl[j + 3] * s, cyl[j + 1] * s)
		var top: = Vector3(foot.x, seat.y + cyl[j + 4] * s, foot.z)
		var hit: = _closest_on(a, b, foot, top)
		if hit.x >= r:
			continue
		var y: = a.lerp(b, hit.y).y
		if y >= foot.y - 0.3 and y <= top.y + 0.3:

			if keep_out.is_empty() or inv == 0.0:
				return true
			var hu: = sqrt(maxf(r * r - ex * ex - ez * ez, 0.0) * inv)
			if ROOM_SMOKE.outside(keep_out, a, b, u - hu, u + hu):
				return true
	return false








static func _closest_on(p1: Vector3, q1: Vector3, p2: Vector3, 
		q2: Vector3) -> Vector2:
	var d1: = q1 - p1
	var d2: = q2 - p2
	var r: = p1 - p2
	var a: = d1.dot(d1)
	var e: = d2.dot(d2)
	var f: = d2.dot(r)
	var s: = 0.0
	var t: = 0.0
	if a <= 1e-05 and e <= 1e-05:
		return Vector2(r.length(), 0.0)
	if a <= 1e-05:
		t = clampf(f / e, 0.0, 1.0)
	else:
		var c: = d1.dot(r)
		if e <= 1e-05:
			s = clampf( - c / a, 0.0, 1.0)
		else:
			var b: = d1.dot(d2)
			var denom: = a * e - b * b
			s = clampf((b * f - c * e) / denom, 0.0, 1.0) if denom > 1e-05 else 0.0
			t = (b * s + f) / e
			if t < 0.0:
				t = 0.0
				s = clampf( - c / a, 0.0, 1.0)
			elif t > 1.0:
				t = 1.0
				s = clampf((b - c) / a, 0.0, 1.0)
	return Vector2(((p1 + d1 * s) - (p2 + d2 * t)).length(), s)






static func _segment_distance(p1: Vector3, q1: Vector3, p2: Vector3, 
		q2: Vector3) -> float:
	return _closest_on(p1, q1, p2, q2).x








func _drift_axis_top() -> Vector3:
	return seat + Vector3.UP * (HEIGHT * _k) + wind * (age * 0.55)


func _process(delta: float) -> void :
	if not live:
		return
	age += delta

	if not room_queue.is_empty():
		ROOM_SMOKE.tick(self)
	if not keep_b.is_empty():
		ROOM_SMOKE.look(self, delta)
	if dark and not BlackFog.black_at(seat):
		dark = false
		ROOM_SMOKE.found(self)

	reach_now = reach()


	if _plate_slot >= 0:
		if age >= _plate_life:
			live = false
			queue_free()
		return
	if age >= BUILD + HOLD + FADE:
		live = false
		queue_free()
		return
	if _mat != null:



		var d: = density()

		var nk: = NightLight.smoke_at(global_position)
		_mat.albedo_color = Color(_tint.r * nk, _tint.g * nk, _tint.b * nk, 
			clampf(d * 1.15, 0.0, 1.0))






func _density_ramp() -> GradientTexture1D:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.1, 0.72, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 0.0), 
		Color(1, 1, 1, 0.72), 
		Color(1, 1, 1, 0.58), 
		Color(1, 1, 1, 0.0), 
	])
	var t: = GradientTexture1D.new()
	t.gradient = g
	t.width = 128
	return t
