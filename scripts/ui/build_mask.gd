class_name BuildMask
extends Node3D




















































const CELL_M: = 2.0

const IDLE_US: = 2500

const KEY_EVERY: = 0.3
const MEN_EVERY: = 0.1


const MEN_MAX: = 64
const MEN_MERGE: = 1.0



const MEN_PAD: = 10.0

const STRIDES: Array[int] = [4, 2, 1]
const FADE_IN: = 0.16
const FADE_OUT: = 0.22

const UPLOAD_EVERY_MS: = 50


const MEN_MARGIN: = 0.25





const FILL: Array[float] = [0.13, 0.13, 0.085, 0.19]
const EDGE: Array[float] = [0.72, 0.75, 0.55, 0.9]
const GLOW: Array[float] = [0.16, 0.16, 0.1, 0.22]

static var _off: = -1



static func enabled() -> bool:
	if _off < 0:
		_off = 1 if UserArgs.args.has("--nobuildmask") else 0
	return _off == 0


var game: Node = null

var command: Node = null

var _n: = 0
var _origin: = Vector2.ZERO
var _span: = 0.0

var _cand: = PackedByteArray()

var _asked: = PackedByteArray()

var _px: = PackedByteArray()
var _cand_img: Image = null
var _img: Image = null
var _tex: ImageTexture = null
var _mat: ShaderMaterial = null
var _pass: MeshInstance3D = null



var _tool: = -1
var _team: = -1
var _key: = 0


var _cells: Array[Rect2i] = []
var _discs: Array[Vector3] = []
var _bounds: = Rect2()

var _level: = 0
var _reg: = 0
var _row: = 0
var _col: = 0
var _walking: = false
var _dirty: = false
var _upload_ms: = 0

var _active: = false
var _fade: = 0.0
var _key_t: = 0.0
var _men_t: = 0.0

var _men: = PackedVector2Array()
var _men_n: = -1

var asked: = 0
var rounds: = 0

var spent_us: = 0


func setup(g: Node, cmd: Node) -> void :
	game = g
	command = cmd
	name = "BuildMask"







func tick(delta: float) -> void :
	var want: int = command.mask_tool() if command != null else -1
	var was: = _active
	_active = want >= 0
	if _active and not was:


		_key_t = 0.0
		_men_t = 0.0
	if not _active:
		if _fade > 0.0:
			_fade = maxf(_fade - delta / FADE_OUT, 0.0)
			_push_fade()
		return
	if _n == 0:
		_alloc()
	var side: int = command.team
	if want != _tool or side != _team:
		_begin(want, side)
	_key_t -= delta
	if _key_t <= 0.0:
		_key_t = KEY_EVERY
		var k: = _key_now()
		if k != _key:
			_key = k
			_new_round(false)
	if _tool == CommandLayer.Tool.FOB:
		_men_t -= delta
		if _men_t <= 0.0:
			_men_t = MEN_EVERY
			_refresh_men()
	if _fade < 1.0:
		_fade = minf(_fade + delta / FADE_IN, 1.0)
	_push_fade()


func _push_fade() -> void :
	if _mat == null:
		return
	_mat.set_shader_parameter("fade", _fade)
	_pass.visible = _fade > 0.0



func _begin(t: int, side: int) -> void :
	_tool = t
	_team = side
	_key = _key_now()
	_px.fill(0)
	_dirty = true
	_men_n = -1
	_men_t = MEN_EVERY
	_key_t = KEY_EVERY
	_new_round(true)
	if _tool == CommandLayer.Tool.FOB:
		_refresh_men()
	else:
		_mat.set_shader_parameter("men_n", -1)
	_upload()







func _new_round(fresh: bool) -> void :
	var old: Array[Rect2i] = _cells.duplicate()
	_cells.clear()
	_discs.clear()
	for d in _regions():
		_add_region(d)
	_asked.fill(0)
	if fresh:
		_px.fill(0)
	_refresh_cand()
	if not fresh:



		for box in old:
			for j in range(box.position.y, box.end.y):
				var row: = j * _n
				for i in range(box.position.x, box.end.x):
					var t: = row + i
					if _cand[t] == 0 and _px[t] != 0:
						_px[t] = 0
						_dirty = true
	_restart_walk()
	_push_bounds()




func _extend(more: Array[Vector3]) -> void :
	for d in more:
		_add_region(d)
	_refresh_cand()
	_restart_walk()
	_push_bounds()


func _add_region(d: Vector3) -> void :
	var r: = d.z
	var i0: = clampi(int(floor((d.x - r - _origin.x) / CELL_M)), 0, _n - 1)
	var i1: = clampi(int(ceil((d.x + r - _origin.x) / CELL_M)), 0, _n - 1)
	var j0: = clampi(int(floor((d.y - r - _origin.y) / CELL_M)), 0, _n - 1)
	var j1: = clampi(int(ceil((d.y + r - _origin.y) / CELL_M)), 0, _n - 1)
	_discs.append(d)
	_cells.append(Rect2i(i0, j0, i1 - i0 + 1, j1 - j0 + 1))



func _refresh_cand() -> void :
	_cand_img.fill(Color(0.0, 0.0, 0.0))
	var white: = Color(1.0, 0.0, 0.0)
	for k in _discs.size():
		var d: Vector3 = _discs[k]
		var box: Rect2i = _cells[k]
		for j in range(box.position.y, box.end.y):
			var dz: = _origin.y + (float(j) + 0.5) * CELL_M - d.y
			if absf(dz) > d.z:
				continue
			var hw: = sqrt(d.z * d.z - dz * dz)
			var i0: = maxi(int(ceil((d.x - hw - _origin.x) / CELL_M - 0.5)), 0)
			var i1: = mini(int(floor((d.x + hw - _origin.x) / CELL_M - 0.5)), _n - 1)
			if i1 >= i0:
				_cand_img.fill_rect(Rect2i(i0, j, i1 - i0 + 1, 1), white)
	_cand = _cand_img.get_data()


func _restart_walk() -> void :
	_level = 0
	_reg = 0
	_walking = not _cells.is_empty()
	if _walking:
		_row = _align(_cells[0].position.y, STRIDES[0])
		_col = _align(_cells[0].position.x, STRIDES[0])


static func _align(v: int, s: int) -> int:
	return ((v + s - 1) / s) * s


func _push_bounds() -> void :
	if _discs.is_empty():
		_bounds = Rect2()
	else:
		var d: Vector3 = _discs[0]
		_bounds = Rect2(d.x - d.z, d.y - d.z, d.z * 2.0, d.z * 2.0)
		for k in range(1, _discs.size()):
			d = _discs[k]
			_bounds = _bounds.merge(Rect2(d.x - d.z, d.y - d.z, d.z * 2.0, d.z * 2.0))
	if _mat != null:
		_mat.set_shader_parameter("region", Vector4(_bounds.position.x - CELL_M, 
			_bounds.position.y - CELL_M, _bounds.end.x + CELL_M, _bounds.end.y + CELL_M))



func _regions() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var net = game.get("supply") if game != null else null
	if net == null:
		return out
	if _tool == CommandLayer.Tool.FOB:
		for c in _men_centres():
			out.append(Vector3(c.x, c.y, SupplyNet.STAKE_R + MEN_PAD))
		return out



	var reach: float = Facility.NEAR_BASE + 0.01
	if CommandLayer.TOOL_FACILITY[_tool] == Facility.Kind.DOCKS:
		reach = DocksVisual.NEAR_BASE + DocksVisual.REACH + 20.0
	for f in net.fobs:
		if is_instance_valid(f) and f.team == _team and f.built and f.hp > 0.0:
			out.append(Vector3(f.global_position.x, f.global_position.z, reach))
	return out







func idle_step() -> bool:
	if not _active or not _walking or _tool < 0:
		return false
	var t0: = Time.get_ticks_usec()
	var stop: = t0 + IDLE_US
	var plan = game.arena.plan if game.arena != null else null
	if plan != null:
		plan.batch_begin()
	var n: = 0
	while true:
		var c: = _next_cell()
		if c < 0:
			_walking = false
			rounds += 1
			break
		_ask(c)
		n += 1
		if Time.get_ticks_usec() >= stop or game._idle_spent():
			break
	if plan != null:
		plan.batch_end()
	asked += n
	spent_us += Time.get_ticks_usec() - t0
	if _dirty and ( not _walking or Time.get_ticks_msec() - _upload_ms >= UPLOAD_EVERY_MS):
		_upload()
	return n > 0




func _next_cell() -> int:
	while _level < STRIDES.size():
		var s: int = STRIDES[_level]
		while _reg < _cells.size():
			var box: Rect2i = _cells[_reg]
			while _row < box.end.y:
				while _col < box.end.x:
					var c: = _row * _n + _col
					_col += s
					if _cand[c] != 0 and _asked[c] == 0:
						return c
				_row += s
				_col = _align(box.position.x, s)
			_reg += 1
			if _reg < _cells.size():
				_row = _align(_cells[_reg].position.y, s)
				_col = _align(_cells[_reg].position.x, s)
		_level += 1
		_reg = 0
		if _level < STRIDES.size() and not _cells.is_empty():
			_row = _align(_cells[0].position.y, STRIDES[_level])
			_col = _align(_cells[0].position.x, STRIDES[_level])
	return -1




func _ask(c: int) -> void :
	var i: = c % _n
	var j: = c / _n
	var p: = Vector3(_origin.x + (float(i) + 0.5) * CELL_M, 0.0, 
		_origin.y + (float(j) + 0.5) * CELL_M)
	var ok: bool = command.ground_error(_tool, p, _team) == ""
	_asked[c] = 2 if ok else 1
	var v: = 255 if ok else 0
	var s: int = STRIDES[_level]
	if s == 1:
		if _px[c] != v:
			_px[c] = v
			_dirty = true
		return
	var h: = s / 2
	for jj in range(maxi(j - h, 0), mini(j - h + s, _n)):
		var row: = jj * _n
		for ii in range(maxi(i - h, 0), mini(i - h + s, _n)):
			var t: = row + ii
			if t != c and (_cand[t] == 0 or _asked[t] != 0):
				continue
			if _px[t] != v:
				_px[t] = v
				_dirty = true


func _upload() -> void :
	if _img == null:
		return
	_img.set_data(_n, _n, false, Image.FORMAT_R8, _px)
	_tex.update(_img)
	_dirty = false
	_upload_ms = Time.get_ticks_msec()






func _refresh_men() -> void :
	var net = game.get("supply")
	if net == null:
		return
	var pts: PackedVector2Array = net.stakers(_team)
	var merge: = MEN_MERGE
	var kept: = _merge(pts, merge)
	while kept.size() > MEN_MAX:
		merge *= 2.0
		kept = _merge(pts, merge)
	_men = kept
	_men_n = kept.size()
	var arr: = kept.duplicate()
	arr.resize(MEN_MAX)
	_mat.set_shader_parameter("men", arr)
	_mat.set_shader_parameter("men_n", _men_n)
	_mat.set_shader_parameter("stake_r", SupplyNet.STAKE_R - MEN_MARGIN)
	if not _walking:
		_cover_men()





func _cover_men() -> void :
	var more: Array[Vector3] = []
	for p in _men:
		var inside: = false
		for d in _discs:
			if Vector2(d.x, d.y).distance_to(p) <= MEN_PAD - 0.5:
				inside = true
				break
		if not inside:
			for d in more:
				if Vector2(d.x, d.y).distance_to(p) <= MEN_PAD - 0.5:
					inside = true
					break
		if not inside:
			more.append(Vector3(p.x, p.y, SupplyNet.STAKE_R + MEN_PAD))
	if not more.is_empty():
		_extend(more)




static func _merge(pts: PackedVector2Array, r: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var seen: = {}
	for p in pts:
		var k: = Vector2i(floori(p.x / r), floori(p.y / r))
		if seen.has(k):
			continue
		seen[k] = true
		out.append(p)
	return out





func _men_centres() -> PackedVector2Array:
	var net = game.get("supply")
	if net == null:
		return PackedVector2Array()
	return _merge(net.stakers(_team), (MEN_PAD - 0.5) * 0.7)






func _key_now() -> int:
	var net = game.get("supply")
	if net == null:
		return 0
	var parts: Array = [_tool, _team]
	for f in net.fobs:
		if is_instance_valid(f):
			parts.append_array([f.get_instance_id(), f.team, f.built, f.hp > 0.0])
	for fac in net.facilities:
		if is_instance_valid(fac):
			parts.append(fac.get_instance_id())
	var arena = game.get("arena")
	if arena != null:
		if arena.plan != null:
			parts.append(arena.plan.roads.size())
			parts.append(arena.plan.roads.hash())
		if _tool == CommandLayer.Tool.FOB or CommandLayer.TOOL_FACILITY[_tool] == Facility.Kind.DOCKS:
			var fallen: = 0
			for b in arena.buildings:
				if b.fallen:
					fallen += 1
			parts.append(fallen)
			for b in arena.bridges:
				parts.append(is_instance_valid(b))
	return hash(parts)




func _alloc() -> void :
	var half: float = (float(game.arena.half) if game.arena != null else 130.0) + 8.0
	_span = half * 2.0
	_origin = Vector2( - half, - half)
	_n = clampi(int(ceil(_span / CELL_M)), 64, 1024)
	_span = float(_n) * CELL_M
	_cand_img = Image.create_empty(_n, _n, false, Image.FORMAT_R8)
	_img = Image.create_empty(_n, _n, false, Image.FORMAT_R8)
	_tex = ImageTexture.create_from_image(_img)
	_asked.resize(_n * _n)
	_px.resize(_n * _n)
	_px.fill(0)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/build_mask.gdshader")

	if UserArgs.args.has("--oldgldepth"):
		_mat.set_shader_parameter("gl_ndc", 0.0)



	_mat.render_priority = -99
	_mat.set_shader_parameter("mask", _tex)
	_mat.set_shader_parameter("map_origin", _origin)
	_mat.set_shader_parameter("map_size", _span)
	_mat.set_shader_parameter("texel", 1.0 / float(_n))
	_mat.set_shader_parameter("cell_m", CELL_M)




	_mat.set_shader_parameter("tint", CommandLayer.GLOW_COL.linear_to_srgb())
	_mat.set_shader_parameter("men_n", -1)
	_mat.set_shader_parameter("fade", 0.0)

	_mat.set_shader_parameter("storey", TerraceSet.STEP if Terraces.on and SupplyNet.rock_rule_on else 0.0)
	var cfg = game.get("cfg")
	var st: int = clampi(int(cfg.style) if cfg != null else MatchConfig.Style.DESERT, 0, FILL.size() - 1)
	_mat.set_shader_parameter("fill_alpha", FILL[st])
	_mat.set_shader_parameter("edge_alpha", EDGE[st])
	_mat.set_shader_parameter("glow_alpha", GLOW[st])
	var q: = QuadMesh.new()
	q.size = Vector2(2.0, 2.0)
	_pass = MeshInstance3D.new()
	_pass.name = "BuildMaskPass"
	_pass.mesh = q
	_pass.material_override = _mat
	_pass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_pass.custom_aabb = AABB(Vector3(-100000.0, -100000.0, -100000.0), Vector3(200000.0, 200000.0, 200000.0))
	_pass.visible = false
	add_child(_pass)






func answer_at(p: Vector3) -> int:
	if _n == 0:
		return -1
	var i: = int(floor((p.x - _origin.x) / CELL_M))
	var j: = int(floor((p.z - _origin.y) / CELL_M))
	if i < 0 or j < 0 or i >= _n or j >= _n:
		return -1
	var c: = j * _n + i
	return -1 if _asked[c] == 0 else (1 if _asked[c] == 2 else 0)



func spot_at(p: Vector3) -> Vector3:
	var i: = int(floor((p.x - _origin.x) / CELL_M))
	var j: = int(floor((p.z - _origin.y) / CELL_M))
	return Vector3(_origin.x + (float(i) + 0.5) * CELL_M, 0.0, 
		_origin.y + (float(j) + 0.5) * CELL_M)




func men_reach(p: Vector3) -> bool:
	if _men_n < 0:
		return true
	var r: = SupplyNet.STAKE_R - MEN_MARGIN
	for m in _men:
		if Vector2(p.x, p.z).distance_to(m) <= r:
			return true
	return false



func settled() -> bool:
	return _active and not _walking and _tool >= 0


func showing() -> bool:
	return _pass != null and _pass.visible


func region_count() -> int:
	return _discs.size()







func judge(n: int, seed: int) -> Dictionary:
	var out: = {"judged": 0, "wrong": 0, "slivers": 0, "green": 0, "edge": 0}
	if _discs.is_empty() or command == null:
		return out
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed
	for k in n:
		var d: Vector3 = _discs[rng.randi_range(0, _discs.size() - 1)]
		var a: = rng.randf() * TAU
		var r: = sqrt(rng.randf()) * d.z
		var p: = Vector3(d.x + cos(a) * r, 0.0, d.y + sin(a) * r)
		var mine: = _drawn_at(p)
		if mine < 0:
			continue
		var edge: = false
		var s: = spot_at(p)
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				if _drawn_at(s + Vector3(float(dx), 0.0, float(dz)) * CELL_M) != mine:
					edge = true
		if _men_n >= 0:
			for m in _men:
				if absf(Vector2(p.x, p.z).distance_to(m) - SupplyNet.STAKE_R) < CELL_M * 1.5:
					edge = true
		if edge:
			out.edge += 1
			continue
		out.judged += 1
		if mine == 1:
			out.green += 1
		if (mine == 1) == _click_ok(p):
			continue
		if mine == 0 and _click_ok(s) == (_drawn_at(s) == 1):
			out.slivers += 1
		else:
			out.wrong += 1
	return out


func _drawn_at(p: Vector3) -> int:
	var a: = answer_at(p)
	if a < 0:
		return -1
	return 1 if a == 1 and men_reach(p) else 0


func _click_ok(p: Vector3) -> bool:
	var why: String = command._area_error(p)
	return why == "" or why == "NOT ENOUGH SUPPLY"




func due() -> bool:
	return _active and _walking and _tool >= 0
