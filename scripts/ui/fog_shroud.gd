class_name FogShroud
extends Node3D









































const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")




const CELL_M: = 2.0


const MAX_PX: = 1024

const FLOOR: = 0.25

const MOVE_PX: = 1.5


const STAMP_EVERY: = 0.25



const MAN_R: = 46.0
const HULL_R: = 54.0
const HELI_R: = 84.0
const BASE_R: = 38.0

const DARKNESS: = 0.8

const FADE_TIME: = 1.6

const RADAR_EVERY: = 0.5

var game: Node = null
var team: = 0

var version: = 0

var _img: Image = null
var _tex: ImageTexture = null
var _origin: = Vector2.ZERO
var _span: = 0.0
var _n: = 0









var _cell: = CELL_M
static var old_cell: bool = UserArgs.args.has("--oldshroudcell")
var _brushes: = {}
var _last: = {}


var _last_r: = {}
var _dirty: = false

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
var _next_ms: = 0
var _quad: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _fade: = 1.0
var _fading: = false

var _radar_tex: ImageTexture = null
var _radar_version: = -1
var _radar_ms: = 0

var _far_mat: ShaderMaterial = null

var _quad_b: MeshInstance3D = null
var _mat_b: ShaderMaterial = null




var black: = false

var _floor: = FLOOR
var sight: FogSight = null


const FOG_DARK: = 0.8


var _held: = {}
var _discs: Array = []


func setup(g: Node, for_team: int) -> void :
	game = g
	team = for_team
	black = BlackFog.on
	_floor = 0.0 if black else FLOOR
	var half: float = (float(g.arena.half) if g.arena != null else 130.0) + 8.0
	_span = half * 2.0
	_origin = Vector2( - half, - half)
	if old_cell:
		_n = clampi(int(ceil(_span / CELL_M)), 64, MAX_PX)
		_cell = CELL_M
	else:
		_cell = maxf(CELL_M, _span / float(MAX_PX))
		_n = maxi(int(ceil(_span / _cell - 0.001)), 64)


		_span = float(_n) * _cell
	_img = Image.create(_n, _n, false, Image.FORMAT_LA8)
	_img.fill(Color(_floor, _floor, _floor, 1.0))
	_known_edge()
	_tex = ImageTexture.create_from_image(_img)
	if black:
		sight = FogSight.new()
		sight.setup(_origin, _span, _cell)
		BlackFog.bind(self)


		var tree: = g.get_tree() if g != null and g.is_inside_tree() else null
		if tree != null and not tree.node_added.is_connected(_on_node_added):
			tree.node_added.connect(_on_node_added)
	_build_pass()
	_bind_far()


	_stamp_all(true)
	if black:
		_sight_pass()
	_upload()








func _bind_far() -> void :
	_far_mat = null
	var far: FarGround = game.arena.far if game != null and game.arena != null else null
	if far == null or far.material == null:
		return
	_mat.set_shader_parameter("edge_half", float(game.arena.half))
	_mat.set_shader_parameter("edge_ramp", FarGround.WAR_IN)
	if _mat_b != null:
		_mat_b.set_shader_parameter("edge_half", float(game.arena.half))
		_mat_b.set_shader_parameter("edge_ramp", FarGround.WAR_IN)


	if black:
		far.material.set_shader_parameter("far_shroud_on", 0.0)
		return
	_far_mat = far.material
	_far_mat.set_shader_parameter("far_shroud_on", 1.0)
	_far_mat.set_shader_parameter("far_war", FarGround.WAR)
	_far_mat.set_shader_parameter("far_war_in", FarGround.WAR_IN)
	_far_mat.set_shader_parameter("far_explored", _tex)
	_far_mat.set_shader_parameter("far_shroud_origin", _origin)
	_far_mat.set_shader_parameter("far_shroud_size", _span)
	_far_mat.set_shader_parameter("far_floor_l", FLOOR)
	_far_mat.set_shader_parameter("far_darkness", DARKNESS)
	_far_mat.set_shader_parameter("far_fade", _fade)


func _build_pass() -> void :
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/shroud.gdshader")




	_mat.render_priority = -100
	_mat.set_shader_parameter("explored", _tex)
	_mat.set_shader_parameter("map_origin", _origin)
	_mat.set_shader_parameter("map_size", _span)
	_mat.set_shader_parameter("floor_l", _floor)
	_mat.set_shader_parameter("darkness", DARKNESS)
	_mat.set_shader_parameter("fade", 1.0)

	if UserArgs.args.has("--oldgldepth"):
		_mat.set_shader_parameter("gl_ndc", 0.0)
	if black:
		_mat.set_shader_parameter("black_mode", 1.0)
		_mat.set_shader_parameter("sight_tex", sight.tex)
		_mat.set_shader_parameter("sight_origin", sight.origin)
		_mat.set_shader_parameter("sight_size", sight.span)
		_mat.set_shader_parameter("fog_dark", BlackFog.fog_dark())
	var q: = QuadMesh.new()
	q.size = Vector2(2.0, 2.0)
	_quad = MeshInstance3D.new()
	_quad.name = "ShroudPass"
	_quad.mesh = q
	_quad.material_override = _mat
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_quad.custom_aabb = AABB(Vector3(-100000.0, -100000.0, -100000.0), Vector3(200000.0, 200000.0, 200000.0))
	add_child(_quad)

	if black:
		_mat_b = _mat.duplicate() as ShaderMaterial
		_mat_b.render_priority = BlackFog.LATE_PRIORITY
		_mat_b.set_shader_parameter("black_only", 1.0)
		_quad_b = MeshInstance3D.new()
		_quad_b.name = "ShroudBlack"
		_quad_b.mesh = q
		_quad_b.material_override = _mat_b
		_quad_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_quad_b.custom_aabb = _quad.custom_aabb
		add_child(_quad_b)



























static var pool_on: bool = _pool_engine_ok() and not SpeedSwitch.old("shroudpass")
static var pool_verify: bool = UserArgs.args.has("--shroudpassverify")

static var v_checked: = 0
static var v_differed: = 0

var _task: = -1

var _gather: = false
var _jobs: Array = []

var _job_now: Array = []
var _sight_now: Array = []
var _sight_lay: = false
var _sight_bytes: = PackedByteArray()

var _read: Image = null
var _stamped_n: = 0
var _v_pre: Image = null


static func _pool_engine_ok() -> bool:
	return WorkerThreadPool.has_method(&"defilade_crew_phase")\
	and int(String(Engine.get_version_info().get("build", "")).trim_prefix("defilade_mt")) >= 5



func settle() -> void :
	if _task != -1:
		_finish()






static var pass_us: = {}


static func _pu(k: StringName, t0: int) -> void :
	pass_us[k] = int(pass_us.get(k, 0)) + Time.get_ticks_usec() - t0





func idle_step() -> bool:
	if game == null or _img == null:
		return false
	if pool_on:
		return _idle_pooled()
	var now: = Time.get_ticks_msec()
	if now < _next_ms:
		return false
	_next_ms = now + int(STAMP_EVERY * 1000.0)
	pass_us[&"n"] = int(pass_us.get(&"n", 0)) + 1
	var ts: = Time.get_ticks_usec()
	var n: = _stamp_all(false)
	_pu(&"stamp", ts)

	if black:
		var t0: = Time.get_ticks_usec()
		if _sight_pass():
			n += 1
		BlackFog.note_us(&"sight", Time.get_ticks_usec() - t0)
		_pu(&"sight", t0)
	if black and Net.is_host():
		var th: = Time.get_ticks_usec()
		NetBlackFog.step_host(game)
		_pu(&"host", th)
	if _dirty:
		var tu: = Time.get_ticks_usec()
		_upload()
		_pu(&"upload", tu)
	return n > 0




func _idle_pooled() -> bool:
	if _task != -1:
		if not WorkerThreadPool.is_task_completed(_task):
			return false
		var tp: = Time.get_ticks_usec()
		_finish()
		_pu(&"publish", tp)
		return true
	var now: = Time.get_ticks_msec()
	if now < _next_ms:
		return false
	_next_ms = now + int(STAMP_EVERY * 1000.0)
	pass_us[&"n"] = int(pass_us.get(&"n", 0)) + 1
	var tg: = Time.get_ticks_usec()
	_gather = true
	_stamped_n = _stamp_all(false)
	_sight_lay = false
	if black and sight != null:
		_sight_eyes()
		_sight_now = _discs.duplicate()
		_sight_lay = sight.plan(_sight_now)
		if _sight_lay:
			_stamped_n += 1
	_gather = false
	BlackFog.note_us(&"sight", Time.get_ticks_usec() - tg)
	_pu(&"gather", tg)
	if _jobs.is_empty() and not _sight_lay:

		if _dirty:
			_upload()
		_pass_rest()
		return _stamped_n > 0
	_job_now = _jobs
	_jobs = []


	_read = Image.create_from_data(_n, _n, false, Image.FORMAT_LA8, _img.get_data())
	if pool_verify:
		_v_pre = _img.duplicate()
	_task = WorkerThreadPool.add_task(_pool_pass, false, "fog pass")
	return true




func _pool_pass() -> void :
	for j: Array in _job_now:
		var bk: Image = j[0]
		_img.blend_rect(bk, Rect2i(0, 0, bk.get_width(), bk.get_height()), j[1])
	if _sight_lay:
		_sight_bytes = sight.lay(_sight_now)



func _finish() -> void :
	if _task == -1:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if pool_verify:
		_verify_pass()
	if _sight_lay:
		sight.publish(_sight_bytes, _sight_now.size(), false)
		_sight_bytes = PackedByteArray()
		_sight_lay = false
	var laid: = not _job_now.is_empty()
	_job_now = []
	_read = null
	if laid or _dirty:
		_upload()
	_pass_rest()




func _pass_rest() -> void :
	if not black:
		return
	var t0: = Time.get_ticks_usec()
	BlackFog.step_fx()
	BlackFog.works_pass(game, team)
	if BlackFog.log_on:
		BlackFog.log_line(game, self)
	_pu(&"rest", t0)
	if Net.is_host():
		var th: = Time.get_ticks_usec()
		NetBlackFog.step_host(game)
		_pu(&"host", th)



func _verify_pass() -> void :
	v_checked += 1
	var bad: = false
	if _v_pre != null:
		for j: Array in _job_now:
			var bk: Image = j[0]
			_v_pre.blend_rect(bk, Rect2i(0, 0, bk.get_width(), bk.get_height()), j[1])
		if _v_pre.get_data() != _img.get_data():
			bad = true
			print("[shroudpass] DIFFERS: the found ground after %d stamps" % _job_now.size())
		_v_pre = null
	if _sight_lay:
		var chk: = Image.create(sight.n, sight.n, false, Image.FORMAT_LA8)
		sight.lay_into(chk, _sight_now)
		if chk.get_data() != _sight_bytes:
			bad = true
			print("[shroudpass] DIFFERS: the sight mask of %d discs" % _sight_now.size())
	if bad:
		v_differed += 1


func _exit_tree() -> void :

	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_read = null



func _process(delta: float) -> void :
	if not _fading or _mat == null:
		return
	_fade = maxf(_fade - delta / FADE_TIME, 0.0)
	_mat.set_shader_parameter("fade", _fade)
	if _mat_b != null:
		_mat_b.set_shader_parameter("fade", _fade)
	if _far_mat != null:
		_far_mat.set_shader_parameter("far_fade", _fade)
	if _fade <= 0.0:
		_fading = false
		_quad.visible = false
		if _quad_b != null:
			_quad_b.visible = false


func _stamp_all(force: bool) -> int:
	if not _gather:
		settle()
	var n: = 0
	for s in game.soldiers:


		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered:
			continue

		if s.get("below") == true:
			continue

		var r: float = (float(s.cls.sight_range) if s.cls != null else MAN_R)\
		* ROOF_REACH.reach_k(s)

		if black:
			r = FogEyes.man(s)
		if _stamp(s, s.global_position, r, force):
			n += 1
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue

		var vr: float = FogEyes.hull(v) if black else (HELI_R if v.heli != null else HULL_R * FogEyes.SKIRMISH_BALANCE.sight_k(v))
		if _stamp(v, v.global_position, vr, force):
			n += 1
	var net = game.get("supply")
	if net != null:
		for f in net.fobs:
			if is_instance_valid(f) and f.team == team and f.hp > 0.0:
				if _stamp(f, f.global_position, FogEyes.BASE if black else BASE_R, force):
					n += 1
		for fac in net.facilities:
			if is_instance_valid(fac) and fac.team == team and fac.hp > 0.0:
				if _stamp(fac, fac.global_position, FogEyes.FACILITY if black else BASE_R, force):
					n += 1

	if black:
		for d in BlackFog.drones_of(game, team):
			if _stamp(d, d.global_position, FogEyes.DRONE, force):
				n += 1
		for id in _held:
			if _stamp_key(id, _held[id][0], FogEyes.SIGHTING_R, force):
				n += 1


	for d in SCOUT_DRONE.eyes_of(team):
		if _stamp(d, d.global_position, float(d.sight_r), force):
			n += 1
	return n




func _sight_pass() -> bool:
	if sight == null:
		return false
	settle()
	_sight_eyes()
	var tc: = Time.get_ticks_usec()
	var changed: = sight.commit(_discs)
	_pu(&"commit", tc)

	BlackFog.step_fx()
	BlackFog.works_pass(game, team)
	if BlackFog.log_on:
		BlackFog.log_line(game, self)
	return changed



func _sight_eyes() -> void :
	var now: = float(Time.get_ticks_msec()) * 0.001

	for e in BlackFog.sightings(game, team):
		_held[e.get_instance_id()] = [e.global_position, now]
	for id in _held.keys():
		if now - float(_held[id][1]) > FogOfWar.SEEN_HOLD:
			_held.erase(id)
	sight.begin()
	_discs.clear()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered:
			continue
		if s.get("below") == true:
			continue
		sight.add(s.global_position, FogEyes.man(s), _discs)
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead:
			sight.add(v.global_position, FogEyes.hull(v), _discs)
	var net = game.get("supply")
	if net != null:
		for f in net.fobs:
			if is_instance_valid(f) and f.team == team and f.hp > 0.0:
				sight.add(f.global_position, FogEyes.BASE, _discs)
		for fac in net.facilities:
			if is_instance_valid(fac) and fac.team == team and fac.hp > 0.0:
				sight.add(fac.global_position, FogEyes.FACILITY, _discs)
	for d in BlackFog.drones_of(game, team):
		sight.add(d.global_position, FogEyes.DRONE, _discs)

	for d in SCOUT_DRONE.eyes_of(team):
		sight.add(d.global_position, float(d.sight_r), _discs)
	for id in _held:
		sight.add(_held[id][0], FogEyes.SIGHTING_R, _discs)
	var k: = 0
	for rv: Array in BlackFog.reveals(team):
		sight.add(rv[0], float(rv[1]), _discs)
		k += 1
		_stamp_key( - k, rv[0], float(rv[1]), false)










func reveal_told(who: Object, at: Vector3, r: float) -> void :
	if _img == null or who == null:
		return
	settle()
	_stamp(who, at, r, false)


func _stamp(who: Object, at: Vector3, r: float, force: bool) -> bool:
	return _stamp_key(who.get_instance_id(), at, r, force)



func _stamp_key(id: int, at: Vector3, r: float, force: bool) -> bool:
	var px: = Vector2i(int((at.x - _origin.x) / _cell), 
		int((at.z - _origin.y) / _cell))
	if not force and _last.has(id) and r <= float(_last_r.get(id, 0.0)) + 0.5:
		if Vector2(px - (_last[id] as Vector2i)).length_squared() < MOVE_PX * MOVE_PX:
			return false
	_last[id] = px
	_last_r[id] = r


	if black:
		var fd: = FogSight.found_disc(r, sight.cell, _cell)
		var rb: = fd.x
		var bb: = fd.y
		var key: = - (rb * 1000 + bb)
		if not _brushes.has(key):
			_brushes[key] = FogSight.disc(rb, bb)
		var bk: Image = _brushes[key]
		if _gather:
			_jobs.append([bk, px - Vector2i(rb + bb, rb + bb)])
			return true
		_img.blend_rect(bk, Rect2i(0, 0, bk.get_width(), bk.get_height()), 
			px - Vector2i(rb + bb, rb + bb))
		_dirty = true
		return true
	var rp: = maxi(int(ceil(r / _cell)), 2)
	var brush: = _brush(rp)



	if _gather:
		_jobs.append([brush, px - Vector2i(rp, rp)])
		return true
	_img.blend_rect(brush, Rect2i(0, 0, brush.get_width(), brush.get_height()), 
		px - Vector2i(rp, rp))
	_dirty = true
	return true






func _known_edge() -> void :
	if _img == null or game == null or game.get("arena") == null or InfantryCity.ring() == InfantryCity.Ring.OPEN:
		return
	var w: WaterNet = game.arena.water
	var sea: bool = w != null and not w.coast.is_empty()
	if not sea and not Terraces.on:
		return
	var white: = Color(1.0, 1.0, 1.0, 1.0)
	var n: = 0
	for y in range(0, _n, 2):
		for x in range(0, _n, 2):
			var p: = Vector2(_origin.x + (float(x) + 1.0) * _cell, _origin.y + (float(y) + 1.0) * _cell)
			var out: = w.edge_at(p) < -6.0 if sea else Terraces.level_at(Vector3(p.x, 0.0, p.y)) > 0
			if out:
				_img.fill_rect(Rect2i(x, y, 2, 2), white)
				n += 1
	if n > 0:
		_dirty = true





func _brush(rp: int) -> Image:
	if _brushes.has(rp):
		return _brushes[rp]
	var size: = rp * 2 + 1
	var b: = Image.create(size, size, false, Image.FORMAT_LA8)
	for y in size:
		for x in size:
			var d: = Vector2(x - rp, y - rp).length() / float(rp)
			b.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf((1.0 - d) / 0.22, 0.0, 1.0)))
	_brushes[rp] = b
	return b


func _upload() -> void :
	settle()


	_tex.update(Image.create_from_data(_n, _n, false, Image.FORMAT_LA8, _img.get_data()) if pool_on else _img)
	_dirty = false
	version += 1



func explored_at(p: Vector3) -> float:
	if _img == null:
		return 1.0
	var x: = int((p.x - _origin.x) / _cell)
	var y: = int((p.z - _origin.y) / _cell)
	if x < 0 or y < 0 or x >= _n or y >= _n:
		return 0.0

	var im: Image = _read if _read != null else _img
	return clampf((im.get_pixel(x, y).r - _floor) / (1.0 - _floor), 0.0, 1.0)



func sight_at(p: Vector3) -> float:
	return sight.at(p) if sight != null else 1.0



func found_at(p: Vector3) -> float:
	var e: = explored_at(p)
	return maxf(e, sight.at(p)) if sight != null else e





func add_found(bn: int, k: int, raw: PackedByteArray) -> bool:
	if _img == null or bn <= 0 or raw.size() != bn * bn * 2:
		return false
	settle()
	var im: = Image.create_from_data(bn, bn, false, Image.FORMAT_LA8, raw)
	im.resize(bn * k, bn * k, Image.INTERPOLATE_BILINEAR)
	_img.blend_rect(im, Rect2i(0, 0, bn * k, bn * k), Vector2i.ZERO)
	_dirty = true
	return true




func restore_found(im: Image) -> void :
	if _img == null or im == null or im.get_width() != _n:
		return
	settle()
	_img.blit_rect(im, Rect2i(0, 0, _n, _n), Vector2i.ZERO)
	_stamp_all(true)
	if black:
		_sight_pass()
	_upload()



func found_grid(m: int) -> PackedByteArray:
	settle()
	return grid_of(_img, 0, m) if _img != null else PackedByteArray()




static func grid_of(img: Image, channel: int, m: int) -> PackedByteArray:
	var c: = img.duplicate() as Image
	c.resize(m, m, Image.INTERPOLATE_BILINEAR)
	var d: = c.get_data()
	var out: = PackedByteArray()
	out.resize(m * m)
	for k in m * m:
		out[k] = 1 if d[k * 2 + channel] >= 128 else 0
	return out



func sight_texture() -> Texture2D:
	return sight.tex if sight != null else null


func sight_rect() -> Rect2:
	return Rect2(sight.origin, Vector2(sight.span, sight.span)) if sight != null else world_rect()



func explored_fraction() -> float:
	if _img == null:
		return 1.0
	var small: = (_read if _read != null else _img).duplicate() as Image
	small.resize(32, 32, Image.INTERPOLATE_BILINEAR)
	var total: = 0.0
	for y in 32:
		for x in 32:
			total += clampf((small.get_pixel(x, y).r - _floor) / (1.0 - _floor), 0.0, 1.0)
	return total / 1024.0



func world_rect() -> Rect2:
	return Rect2(_origin, Vector2(_span, _span))





func radar_texture() -> ImageTexture:
	if _img == null:
		return null
	var now: = Time.get_ticks_msec()
	if _radar_tex != null and (_radar_version == version or now < _radar_ms):
		return _radar_tex
	_radar_ms = now + int(RADAR_EVERY * 1000.0)
	_radar_version = version

	var copy: = (_read if _read != null else _img).duplicate() as Image
	copy.convert(Image.FORMAT_RGBA8)
	if _radar_tex == null:
		_radar_tex = ImageTexture.create_from_image(copy)
	else:
		_radar_tex.update(copy)
	return _radar_tex





func _on_node_added(n: Node) -> void :
	if not black or _fading or not BlackFog.on:
		return
	if not (n is Soldier or n is Vehicle):
		return
	BlackFog.arrivals[n.get_instance_id()] = true




	_hide_if_theirs.call_deferred(n)


func _hide_if_theirs(n: Node) -> void :
	if not is_instance_valid(n) or not BlackFog.arrivals.has(n.get_instance_id()) or int(n.get("team")) == team:
		return
	if n is Soldier:
		FogOfWar._show_man(n, false)
	elif n is Vehicle:
		(n as Vehicle).visible = false



func reveal_all() -> void :
	_fading = true

	if black:
		BlackFog.lift()



func reset() -> void :
	if _img == null:
		return
	settle()
	_jobs.clear()
	_img.fill(Color(_floor, _floor, _floor, 1.0))
	_known_edge()
	_last.clear()
	_last_r.clear()
	_held.clear()
	if sight != null:
		sight.reset()
	_fade = 1.0
	_fading = false
	if _mat != null:
		_mat.set_shader_parameter("fade", 1.0)
		_bind_far()
	if _mat_b != null:
		_mat_b.set_shader_parameter("fade", 1.0)
	if _quad != null:
		_quad.visible = true
	if _quad_b != null:
		_quad_b.visible = true
	_stamp_all(true)
	if black:
		_sight_pass()
	_upload()
