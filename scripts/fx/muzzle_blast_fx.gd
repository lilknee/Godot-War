class_name MuzzleBlastFX
extends Node3D





























































const DIR: = "res://Assets/Explosions/muzzle/"
const SHADER: = "res://shaders/muzzle_blast.gdshader"
const SHADOW_SHADER: = "res://shaders/muzzle_blast_shadow.gdshader"


const SHADOW_REACH: = 5.0



const POOL: = 48


const WIND_MS: = 1.48
const FADE_AHEAD: = 6

const MAX_TURN: = 0.55

var enabled: = false
var style: = ""

var kind: = &"tank"



var atlas_kind: = &""

var shadows: = true


var end_from: = 0.85
var end_to: = 1.0

var opacity: = 1.0

var pool: = POOL




var max_takes: = 32










var sort_at_latest: = true
static var old_blast_sort: = UserArgs.args.has("--oldblastsort")




var lanes: = 1




var tints: = false

var last_lane: = 0

var drifts: = false






static var wind_vary: = 0.0 if UserArgs.args.has("--oldmuzzlewind") else 1.0

var wind_onset: = 0.25








var by_bearing: = false







var borrow_family: = &""

var map_sun: = Vector3.ZERO

var lent_from: = ""





var shadow_opacity: = 0.85


var atlas_override: = ""


var shader_path: = ""




var sun_turn: = 0.0


var clock: = -1.0
var drawn: = 0
var last_take: = -1
var last_turn: = 0.0



var last_custom: = Color(-1000000.0, 0.5, 1.0, 0.0)
var last_scale: = 1.0

var _meta: Dictionary = {}
var _bore: = PackedFloat32Array()
var _bore_cam: Array[Vector3] = []
var _clip: = PackedFloat32Array()
var _cell_m: = PackedFloat32Array()
var _batch: MultiMeshInstance3D
var _lane_nodes: Array[MultiMeshInstance3D] = []


var _lane_m: = POOL
var _lane_cursor: = PackedInt32Array()
var _lane_until: = PackedFloat32Array()
var _lane_lo: = PackedVector3Array()
var _lane_hi: = PackedVector3Array()
var _mat: ShaderMaterial
var _shadow_batch: MultiMeshInstance3D
var _shadow_mat: ShaderMaterial
var _shadow_on: = false


var _srect: Array[Vector4] = []

var _anchor_y: = 1.5
var _slo: = Vector3.INF
var _shi: = - Vector3.INF
var _ends: = PackedFloat32Array()
var _custom: = PackedColorArray()
var _live_until: = 0.0
var _recheck: = 0.0
var _rng: = RandomNumberGenerator.new()
var _n: = POOL
var _drift: = Vector3.INF



static func style_name(style: int) -> String:
	match style:
		MatchConfig.Style.SNOW:
			return "snow"
		MatchConfig.Style.DESERT:
			return "desert"
		_:
			return "default"


func setup() -> void :
	_n = maxi(pool, 8)
	_rng.randomize()
	var sp: = shader_path if shader_path != "" else SHADER
	var shader: Shader = load(sp) if ResourceLoader.exists(sp) else null
	if shader == null:
		push_warning("MuzzleBlastFX: no %s" % sp)
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE


	var nl: = lanes if sort_at_latest and not old_blast_sort else 1
	while nl > 1 and _n / nl <= FADE_AHEAD:
		nl -= 1
	_lane_m = _n / nl
	_n = _lane_m * nl
	_lane_nodes.clear()
	for k in nl:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.use_colors = tints
		mm.mesh = quad
		mm.instance_count = _lane_m
		mm.visible_instance_count = _lane_m
		for i in _lane_m:
			mm.set_instance_custom_data(i, Color(-1000000.0, 0.5, 1.0, 0.0))
		var lane: = MultiMeshInstance3D.new()
		lane.name = "MuzzleBlasts_%s" % kind if k == 0 else "MuzzleBlasts_%s_%d" % [kind, k]
		lane.multimesh = mm
		lane.material_override = _mat
		lane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lane.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		lane.visible = false
		add_child(lane)
		_lane_nodes.append(lane)
	_batch = _lane_nodes[0]
	_lane_cursor.resize(nl)
	_lane_cursor.fill(0)
	_lane_until.resize(nl)
	_lane_until.fill(0.0)
	_lane_lo.resize(nl)
	_lane_lo.fill(Vector3.INF)
	_lane_hi.resize(nl)
	_lane_hi.fill( - Vector3.INF)
	_ends.resize(_n)
	_ends.fill(-1.0)
	_custom.resize(_n)
	_custom.fill(Color(-1000000.0, 0.5, 1.0, 0.0))
	_mat.set_shader_parameter("use_tint", tints)
	_mat.set_shader_parameter("end_from", end_from)
	_mat.set_shader_parameter("end_to", end_to)
	_mat.set_shader_parameter("opacity", opacity)
	_mat.set_shader_parameter("wind_vary", wind_vary)
	_mat.set_shader_parameter("wind_onset", wind_onset)
	var sshader: Shader = load(SHADOW_SHADER) if ResourceLoader.exists(SHADOW_SHADER) and shadows else null
	if sshader != null:
		_shadow_mat = ShaderMaterial.new()
		_shadow_mat.shader = sshader


		_shadow_mat.render_priority = -1
		_shadow_mat.set_shader_parameter("opacity", shadow_opacity)
		_shadow_mat.set_shader_parameter("wind_vary", wind_vary)
		_shadow_mat.set_shader_parameter("wind_onset", wind_onset)
		var box: = BoxMesh.new()
		box.size = Vector3.ONE
		var smm: = MultiMesh.new()
		smm.transform_format = MultiMesh.TRANSFORM_3D
		smm.use_custom_data = true
		smm.mesh = box
		smm.instance_count = _n
		smm.visible_instance_count = _n
		for i in _n:
			smm.set_instance_custom_data(i, Color(-1000000.0, 0.5, 1.0, 0.0))
		_shadow_batch = MultiMeshInstance3D.new()
		_shadow_batch.name = "MuzzleBlastShadows_%s" % kind
		_shadow_batch.multimesh = smm
		_shadow_batch.material_override = _shadow_mat
		_shadow_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shadow_batch.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_shadow_batch.visible = false
		add_child(_shadow_batch)




func set_style(s: String) -> bool:
	style = s
	enabled = false
	if _mat == null:
		return false
	var ak: StringName = atlas_kind if atlas_kind != &"" else kind
	var prefix: = "muzzle_" if ak == &"tank" else "muzzle_%s_" % ak
	var json_path: = atlas_override if atlas_override != "" else DIR + prefix + "%s.json" % s
	lent_from = ""
	sun_turn = 0.0
	if not FileAccess.file_exists(json_path) and borrow_family != &""\
	and atlas_override == "" and not ExplosionFX.no_borrow and s != "snow":
		var alt: = DIR + prefix + "snow.json"
		if FileAccess.file_exists(alt):
			json_path = alt
			lent_from = "snow"

	if not FileAccess.file_exists(json_path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not (parsed is Dictionary):
		push_warning("MuzzleBlastFX: %s does not parse" % json_path)
		return false
	_meta = parsed
	var base: = json_path.get_basename()
	var sheet: = _texture(base + ".png", true)
	var depth: = _texture(base + "_depth.png", false)
	if sheet == null:
		return false
	var takes_in: Array = _meta.get("takes", [])
	var n: = mini(takes_in.size(), max_takes)
	var takes: Array[Vector4] = []
	var takes_b: Array[Vector4] = []
	_bore.resize(n)
	_clip.resize(n)
	_cell_m.resize(n)
	_bore_cam.clear()
	for i in max_takes:
		if i >= n:
			takes.append(Vector4.ZERO)
			takes_b.append(Vector4.ZERO)
			continue
		var t: Dictionary = takes_in[i]
		var uv: Array = t.get("anchor_uv", [0.5, 0.5])
		_clip[i] = float(t.get("clip", 7.0))
		_cell_m[i] = float(t.get("cell_m", 20.0))
		_bore[i] = float(t.get("bore_angle", 0.0))
		var bc: Variant = t.get("bore_cam")
		_bore_cam.append(Vector3(float(bc[0]), float(bc[1]), float(bc[2])).normalized()
			if bc is Array and (bc as Array).size() == 3 else Vector3.ZERO)
		takes.append(Vector4(float(uv[0]), float(uv[1]), _cell_m[i], _clip[i]))
		takes_b.append(Vector4(1.0 if t.get("depth", false) and depth != null else 0.0, 0.0, 0.0, 0.0))
	var times: = PackedFloat32Array()
	for tt: Variant in _meta.get("times", []):
		times.append(float(tt))
	var frames: = times.size()
	times.resize(64)
	_mat.set_shader_parameter("sheet", sheet)
	if depth != null:
		_mat.set_shader_parameter("depth_sheet", depth)
	_mat.set_shader_parameter("grid", Vector2(float(_meta.get("cols", 16)), float(_meta.get("rows", 1))))
	_mat.set_shader_parameter("cell_px", float(_meta.get("cell", 192)))
	_mat.set_shader_parameter("frames", float(frames))
	_mat.set_shader_parameter("times", times)
	_mat.set_shader_parameter("takes", takes)
	_mat.set_shader_parameter("takes_b", takes_b)



	var per_frame: = n > 0 and frames > 0
	for i in n:
		var fr: Variant = (takes_in[i] as Dictionary).get("frame_rects")
		if not (fr is Array) or (fr as Array).size() < frames:
			per_frame = false
	if per_frame:
		var rects: = Image.create_empty(frames, n, false, Image.FORMAT_RGBAF)
		for i in n:
			var fr: Array = (takes_in[i] as Dictionary)["frame_rects"]
			for k in frames:
				var r: Array = fr[k]
				rects.set_pixel(k, i, Color(float(r[0]), float(r[1]), float(r[2]), 0.0))
		_mat.set_shader_parameter("frame_rects", ImageTexture.create_from_image(rects))
	_mat.set_shader_parameter("per_frame", per_frame)



	var flow_wanted: bool = per_frame and _meta.has("flow_m") and not UserArgs.args.has("--noplateflow")
	var flow: Texture2D = _texture(base + "_flow.png", false) if flow_wanted else null
	if UserArgs.args.has("--log") and per_frame:
		print("[muzzleblast] %s: every frame at its own size, %s" % [json_path.get_file(), 
			"slid along its motion (flow %.1f m)" % float(_meta.get("flow_m", 0.0)) if flow != null else "mixed plain"])
	_mat.set_shader_parameter("flow_on", flow != null)
	if flow != null:
		_mat.set_shader_parameter("flow_sheet", flow)
		_mat.set_shader_parameter("flow_m", float(_meta["flow_m"]))
	_mat.set_shader_parameter("depth_m", float(_meta.get("depth_m", 9.0)))

	_shadow_on = false
	_srect.clear()
	_anchor_y = float(_meta.get("anchor_y", 1.5))
	var shadow: = _texture(base + "_shadow.png", false) if _meta.get("shadow") != null else null
	if shadow != null and _shadow_mat != null:
		for i in n:
			var sr: Variant = (takes_in[i] as Dictionary).get("shadow_rect")
			_srect.append(Vector4(float(sr[0]), float(sr[1]), float(sr[2]), float(sr[3]))
				if sr is Array else Vector4.ZERO)
		_shadow_mat.set_shader_parameter("shadow_sheet", shadow)
		_shadow_mat.set_shader_parameter("grid", Vector2(float(_meta.get("cols", 16)), float(_meta.get("rows", 1))))
		_shadow_mat.set_shader_parameter("frames", float(frames))
		_shadow_mat.set_shader_parameter("times", times)
		_shadow_mat.set_shader_parameter("takes", takes)
		_shadow_on = true
	enabled = n > 0

	if borrow_family != &"":
		set_regrade(borrow_family, ExplosionFX.regrade_amount if lent_from != "" else 0.0)
		if lent_from != "" and map_sun != Vector3.ZERO:
			sun_turn = ExplosionFX.sun_turn(ExplosionFX.style_sun(lent_from), map_sun)




	if enabled:
		_batch.visible = true
		if _shadow_batch != null and _shadow_on:
			_shadow_batch.visible = true
		_live_until = maxf(_live_until, _now() + 0.5)
		_lane_until[0] = maxf(_lane_until[0], _now() + 0.5)
	return enabled




func set_regrade(family: StringName, amount: float) -> void :
	if _mat != null:
		ExplosionFX.set_regrade(_mat, family, amount)



func shot() -> String:
	return str(_meta.get("shot", ""))




func _texture(path: String, mips: bool) -> Texture2D:
	if path.begins_with("res://"):
		return load(FxSheets.path(path)) if ResourceLoader.exists(path) else null
	var img: = Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	if mips:
		img.generate_mipmaps()
	return ImageTexture.create_from_image(img)






func fire(at: Vector3, bore: Vector3, scale: = 1.0, tint: = Color(1.0, 1.0, 1.0)) -> bool:
	if not enabled or _batch == null:
		return false
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return false
	var b: = bore.normalized() if bore.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = cam.global_transform.basis.x
	var up: = cam.global_transform.basis.y

	var seen: = atan2(b.dot(up), b.dot(right))
	var ti: = 0
	var best: = INF
	if by_bearing and _bore_cam.size() == _bore.size() and not _bore_cam.is_empty()\
	and _bore_cam[0] != Vector3.ZERO:


		var bc: = Vector3(b.dot(right), b.dot(up), b.dot(cam.global_transform.basis.z))
		for i in _bore_cam.size():
			var d: = - bc.dot(_bore_cam[i])
			if d < best:
				best = d
				ti = i
		var shown: = atan2(_bore_cam[ti].y, _bore_cam[ti].x)
		var turn_b: = clampf(wrapf(seen - shown, - PI, PI), - MAX_TURN, MAX_TURN)
		return _fire_take(at, b, scale, ti, turn_b, tint)
	for i in _bore.size():
		var d: = absf(wrapf(seen - _bore[i], - PI, PI))
		if d < best:
			best = d
			ti = i

	var turn: = clampf(wrapf(seen - _bore[ti], - PI, PI), - MAX_TURN, MAX_TURN)
	return _fire_take(at, b, scale, ti, turn, tint)



func _fire_take(at: Vector3, b: Vector3, scale: float, ti: int, turn: float, 
		tint: = Color(1.0, 1.0, 1.0)) -> bool:
	var s: = scale * _rng.randf_range(0.96, 1.04)
	var rate: = _rng.randf_range(0.96, 1.04) / sqrt(maxf(s, 0.2))
	if drifts:
		var w: = Weather.dir() * (Weather.strength * WIND_MS)
		var dv: = Vector3(w.x, 0.0, w.y)
		if not dv.is_equal_approx(_drift):
			_drift = dv
			_mat.set_shader_parameter("drift", dv)
			if _shadow_mat != null:
				_shadow_mat.set_shader_parameter("drift", dv)
	var bright: = _rng.randf_range(0.95, 1.03)
	var now: = _now()

	var lane_i: = 0
	for k in _lane_nodes.size():
		if _lane_until[k] < _lane_until[lane_i]:
			lane_i = k
	var lane: = _lane_nodes[lane_i]
	var mm: = lane.multimesh
	var slot: = _lane_cursor[lane_i]
	_lane_cursor[lane_i] = (slot + 1) % _lane_m
	var i: = lane_i * _lane_m + slot
	last_lane = lane_i
	var life: = _clip[ti] * end_to / rate
	var c: = cos(turn) * s
	var sn: = sin(turn) * s
	mm.set_instance_transform(slot, Transform3D(Basis(Vector3(c, sn, 0.0), Vector3( - sn, c, 0.0), 
		Vector3(0.0, 0.0, s)), at))
	var ci: = Color(now, float(ti) + bright * 0.5, rate, 0.0)
	mm.set_instance_custom_data(slot, ci)
	if tints:
		mm.set_instance_color(slot, tint)
	_ends[i] = now + life
	_custom[i] = ci
	var ahead: = (slot + FADE_AHEAD) % _lane_m
	var j: = lane_i * _lane_m + ahead
	if _ends[j] > now and _custom[j].a <= 0.0:
		var cj: = _custom[j]
		cj.a = now
		_custom[j] = cj
		mm.set_instance_custom_data(ahead, cj)
		if _shadow_on:
			_shadow_batch.multimesh.set_instance_custom_data(j, cj)
	if _shadow_on and ti < _srect.size() and _srect[ti] != Vector4.ZERO:
		_cast(i, ti, at, b, s, ci)
	var r: = _cell_m[ti] * s
	_lane_lo[lane_i] = _lane_lo[lane_i].min(at - Vector3.ONE * r)
	_lane_hi[lane_i] = _lane_hi[lane_i].max(at + Vector3.ONE * r)
	lane.custom_aabb = AABB(_lane_lo[lane_i], _lane_hi[lane_i] - _lane_lo[lane_i])
	lane.visible = true
	if sort_at_latest and not old_blast_sort:
		_sort_at(lane, Vector3(at.x, at.y - _anchor_y * s, at.z))
	_lane_until[lane_i] = maxf(_lane_until[lane_i], now + life)
	_live_until = maxf(_live_until, now + life)
	drawn += 1
	last_take = ti
	last_turn = turn
	last_custom = ci
	last_scale = s
	return true






func _sort_at(lane: MultiMeshInstance3D, ground: Vector3) -> void :
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return
	lane.sorting_use_aabb_center = false
	lane.sorting_offset = (ground - lane.global_position).dot(cam.global_transform.basis.z.normalized())





func _cast(i: int, ti: int, at: Vector3, b: Vector3, s: float, ci: Color) -> void :
	var yaw: = atan2( - b.z, b.x)
	var ax: = Vector3(cos(yaw), 0.0, - sin(yaw))
	var az: = Vector3(sin(yaw), 0.0, cos(yaw))
	var r: Vector4 = _srect[ti]
	var ground: = Vector3(at.x, at.y - _anchor_y * s, at.z)

	if sun_turn != 0.0:
		ax = _turned(ax)
		az = _turned(az)
	var centre: = ground + ax * ((r.x + r.z) * 0.5 * s) + az * ((r.y + r.w) * 0.5 * s)
	var basis: = Basis(ax * ((r.z - r.x) * s), Vector3.UP * (SHADOW_REACH * 2.0), az * ((r.w - r.y) * s))
	var smm: = _shadow_batch.multimesh
	smm.set_instance_transform(i, Transform3D(basis, centre))
	smm.set_instance_custom_data(i, ci)
	var half: = Vector3(maxf(r.z - r.x, r.w - r.y) * 0.72 * s, SHADOW_REACH, maxf(r.z - r.x, r.w - r.y) * 0.72 * s)
	_slo = _slo.min(centre - half)
	_shi = _shi.max(centre + half)
	_shadow_batch.custom_aabb = AABB(_slo, _shi - _slo)
	_shadow_batch.visible = true




func _turned(v: Vector3) -> Vector3:
	var h: = Vector2(v.x, v.z).rotated(sun_turn)
	return Vector3(h.x, v.y, h.y)


func live_count() -> int:
	var now: = _now()
	var n: = 0
	for e in _ends:
		if e > now:
			n += 1
	return n





func release() -> void :
	clear()
	enabled = false
	style = ""
	if _mat != null:
		_mat.set_shader_parameter("sheet", null)
		_mat.set_shader_parameter("depth_sheet", null)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("shadow_sheet", null)


func clear() -> void :
	if _batch == null:
		return
	for lane in _lane_nodes:
		for i in _lane_m:
			lane.multimesh.set_instance_custom_data(i, Color(-1000000.0, 0.5, 1.0, 0.0))
		lane.visible = false
	_ends.fill(-1.0)
	_custom.fill(Color(-1000000.0, 0.5, 1.0, 0.0))
	_lane_lo.fill(Vector3.INF)
	_lane_hi.fill( - Vector3.INF)
	_lane_until.fill(0.0)
	_lane_cursor.fill(0)
	_live_until = 0.0
	if _shadow_batch != null:
		for i in _n:
			_shadow_batch.multimesh.set_instance_custom_data(i, Color(-1000000.0, 0.5, 1.0, 0.0))
		_shadow_batch.visible = false
		_slo = Vector3.INF
		_shi = - Vector3.INF


func summary() -> String:
	if not enabled:
		return "muzzle blast %s off (%s)" % [kind, style if style != "" else "no style"]
	return "muzzle blast %s %s: %d bearings%s%s%s" % [kind, style, _bore.size(), 
		", shadow" if _shadow_on else "", ", %d lanes" % _lane_nodes.size() if _lane_nodes.size() > 1 else "", 
		" (the %s's, graded)" % lent_from if lent_from != "" else ""]


func _process(delta: float) -> void :
	_recheck -= delta
	if _recheck > 0.0 or _batch == null:
		return
	_recheck = 0.5
	var now: = _now()
	for k in _lane_nodes.size():
		if _lane_nodes[k].visible and now > _lane_until[k]:
			_lane_nodes[k].visible = false
			_lane_lo[k] = Vector3.INF
			_lane_hi[k] = - Vector3.INF
	if _shadow_batch != null and _shadow_batch.visible and now > _live_until:
		_shadow_batch.visible = false
		_slo = Vector3.INF
		_shi = - Vector3.INF


func _now() -> float:
	if clock >= 0.0:
		return clock




	return TreeBlast.clock_pin if TreeBlast.clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001
