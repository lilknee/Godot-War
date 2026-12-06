class_name StrikeLumps
extends MultiMeshInstance3D








const SHADER: = "res://shaders/strike_lump.gdshader"
const KIT: = 24
const POOL: = 96

const LIFE: = 8.0


const GROUND: = {
	"snow": [Color(0.062, 0.049, 0.038), Color(0.72, 0.73, 0.77), 0.3], 
	"desert": [Color(0.2, 0.145, 0.095), Color(0.36, 0.27, 0.18), 0.45], 
	"grass": [Color(0.07, 0.053, 0.037), Color(0.15, 0.14, 0.055), 0.16], 
}

static var off: = UserArgs.args.has("--nostrikelumps")


var cap: = POOL

var thrown: = 0
var _i: = 0
var _until: = -1.0
var _t: = 0.0
var _rng: = RandomNumberGenerator.new()
var _lo: = Vector3.INF
var _hi: = - Vector3.INF


func setup() -> void :
	_rng.randomize()
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	var verts: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var idx: = PackedInt32Array()
	for k in KIT:
		var b: = verts.size()
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			verts.append(Vector3(c.x - 0.5, c.y - 0.5, 0.0))
			uv.append(c)
			uv2.append(Vector2(float(k), 0.0))
		idx.append_array(PackedInt32Array([b, b + 1, b + 2, b, b + 2, b + 3]))
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = POOL
	multimesh = mm
	var m: = ShaderMaterial.new()
	m.shader = load(SHADER)
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	clear()


func clear() -> void :
	if multimesh == null:
		return
	for i in POOL:
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, Vector3(0.0, 0.0, -1000000.0), Vector3.ZERO), Vector3(0.0, -60.0, 0.0)))
		multimesh.set_instance_custom_data(i, Color(0, 0, 0, 1))
		multimesh.set_instance_color(i, Color(0, 0, 0, 0))
	visible = false
	_until = -1.0
	_lo = Vector3.INF
	_hi = - Vector3.INF




func throw(at: Vector3, n: Vector3, along: Vector3, s: float, surf: int, fam: String, style: String, tint: Color, shaded: bool, 
		now: float, drop: = 0.0) -> void :
	if off or multimesh == null or cap <= 0:
		return
	var dir: = n
	var wide: = 0.8
	var speed: = 5.8
	var size: = 0.036
	var many: = 0.8
	var floor_y: = 0.0
	var top: = Color.BLACK
	var share: = 0.0
	var col: = Color.BLACK
	if n.y > StrikeFX.GROUND_Y:
		var flat: = along - n * along.dot(n)
		var on: = flat.normalized() if flat.length_squared() > 1e-06 else Vector3.ZERO
		var up: = 0.95
		match fam:
			"spurt":
				up = 2.6
				wide = 0.45
			"light":
				many = 0.5
				speed = 4.4
			"hard":
				up = 0.8
				many = 0.55
				size = 0.022
		dir = (on + Vector3.UP * up).normalized()
		if surf == StrikeSurface.SOFT and GROUND.has(style):
			var g: Array = GROUND[style]
			col = g[0]
			top = g[1]
			share = 1.0 if (fam == "light" and style == "snow") else float(g[2])
		else:
			col = StrikeSurface.stuff(tint)
			top = col
	else:
		dir = (n + Vector3.UP * 0.25).normalized()
		wide = 0.85
		speed = 4.6
		size = 0.024
		many = 0.6
		floor_y = -1.2
		col = StrikeSurface.stuff(tint)
		top = col * 1.25
		share = 0.4

		floor_y = - drop
	match surf:
		StrikeSurface.METAL:
			many = 0.12
		StrikeSurface.WOOD:
			many = 0.5
			size = 0.028
	many *= clampf(0.75 + 0.35 * s, 0.6, 1.25)
	var i: = _i % clampi(cap, 8, POOL)
	_i = (i + 1) % clampi(cap, 8, POOL)
	multimesh.set_instance_transform(i, Transform3D(Basis(dir * speed * sqrt(clampf(s, 0.3, 2.0)), 
		Vector3(wide, floor_y, now), Vector3(size * (0.62 + 0.55 * s), clampf(many, 0.0, 1.0), _rng.randf())), at))
	var light: = 0.62 if shaded else 1.0
	multimesh.set_instance_color(i, Color(col.r, col.g, col.b, share))
	multimesh.set_instance_custom_data(i, Color(top.r, top.g, top.b, light))
	thrown += 1
	_until = maxf(_until, now + LIFE)
	_lo = _lo.min(at - Vector3.ONE * 8.0)
	_hi = _hi.max(at + Vector3.ONE * 8.0)
	custom_aabb = AABB(_lo, _hi - _lo)
	visible = true
	_now = now



func busy() -> bool:
	return _until > 0.0 and _now <= _until



var _now: = -1.0


func _process(delta: float) -> void :
	if not visible:
		return
	_t -= delta
	_now += delta
	if _t > 0.0:
		return
	_t = 0.5
	if _now > _until:
		visible = false
		_lo = Vector3.INF
		_hi = - Vector3.INF
