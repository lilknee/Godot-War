class_name DefiladeLens
extends Node3D












static var on: bool = not UserArgs.args.has("--nolens")







static var off_with_direct: bool = not UserArgs.args.has("--oldlensstays")

const REFRESH_S: = 0.5
const HOLD_DELAY: = 0.12
const FADE_S: = 0.16

const TEX_MAX: = 128
const LIFT: = 0.14

const FULL: = 3.0

var cl = null
var sticky: = false
var _held_t: = 0.0
var _show: = 0.0
var _t: = 0.0
var _mi: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _img: Image = null
var _tex: ImageTexture = null
var _bytes: = PackedByteArray()
var _n: = 0

var seen_max: = 0.0
var refreshes: = 0


func _init(layer) -> void :
	cl = layer
	name = "DefiladeLens"


func _ready() -> void :

	set_process(is_processing() and _mi != null)


func toggle() -> void :
	sticky = not sticky
	_wake()


func is_up() -> bool:
	return _show > 0.0 or sticky or _held_t >= HOLD_DELAY



func poll(delta: float) -> void :
	if not on or cl.build_mode or cl.spectating:
		_held_t = 0.0
		return
	if Input.is_key_pressed(KEY_CTRL) and not Input.is_key_pressed(KEY_META):
		_held_t += delta
		if _held_t >= HOLD_DELAY:
			_wake()
	else:
		_held_t = 0.0


func _wake() -> void :
	if _mi == null:
		_build()
	if _mi == null:
		return
	_mi.visible = true
	if not is_processing():
		_t = 0.0
		set_process(true)


func _build() -> void :
	var g = cl.game
	if g == null or g.map == null:
		return
	var map = g.map
	var p0: Vector3 = map.coarse_to_world(0, 0)
	var p1: Vector3 = map.coarse_to_world(map.CN - 1, map.CN - 1)
	var cell: float = (p1.x - p0.x) / maxf(float(map.CN - 1), 1.0)
	var lo: = Vector2(minf(p0.x, p1.x) - cell * 0.5, minf(p0.z, p1.z) - cell * 0.5)
	var sz: = Vector2(absf(p1.x - p0.x) + absf(cell), absf(p1.z - p0.z) + absf(cell))
	_n = mini(int(map.CN), TEX_MAX)
	_bytes.resize(_n * _n)
	_bytes.fill(0)
	_img = Image.create_from_data(_n, _n, false, Image.FORMAT_R8, _bytes)
	_tex = ImageTexture.create_from_image(_img)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/defilade_lens.gdshader")
	_mat.set_shader_parameter("field", _tex)
	_mat.set_shader_parameter("rect", Vector4(lo.x, lo.y, sz.x, sz.y))
	_mat.set_shader_parameter("strength", 0.0)
	var pm: = PlaneMesh.new()
	pm.size = sz
	_mi = MeshInstance3D.new()
	_mi.mesh = pm
	_mi.material_override = _mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.custom_aabb = AABB(Vector3( - sz.x, -5.0, - sz.y), Vector3(sz.x * 2.0, 10.0, sz.y * 2.0))
	_mi.visible = false
	add_child(_mi)
	if get_parent() == null:
		g.add_child(self)
	_mi.global_position = Vector3(lo.x + sz.x * 0.5, LIFT, lo.y + sz.y * 0.5)
	_mi.reset_physics_interpolation()


func _process(delta: float) -> void :

	if sticky and off_with_direct and DirectControl.men_of(cl.selected_men).is_empty():
		sticky = false
	var want: bool = sticky or _held_t >= HOLD_DELAY
	_show = move_toward(_show, 1.0 if want else 0.0, delta / FADE_S)
	_mat.set_shader_parameter("strength", _show)
	if _show <= 0.0 and not want:
		_mi.visible = false
		set_process(false)
		return
	if Net.puppet():
		cl.game.map.step_danger_updates()
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH_S
		_refresh()




func _build_field_here() -> void :
	var map = cl.game.map
	var threats: Array = []
	var c: = Vector3.ZERO
	var n: = 0
	for s in cl.game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.team == cl.team:
			c += s.global_position
			n += 1
		elif s.visible and not s.downed and not s.stowed():
			threats.append(s.global_position)
	map.queue_danger_update(cl.team, threats, c / float(maxi(n, 1)))


func _refresh() -> void :
	var map = cl.game.map
	if Net.puppet():
		_build_field_here()
	var field: PackedFloat32Array = map.danger.get(cl.team, PackedFloat32Array())
	var cn: int = map.CN
	var top: = 0.0
	if field.size() == cn * cn:
		for j in _n:
			var y: = j * cn / _n
			for i in _n:
				var v: float = field[y * cn + i * cn / _n]
				top = maxf(top, v)
				_bytes[j * _n + i] = int(clampf(v / FULL, 0.0, 1.0) * 255.0)
	else:
		_bytes.fill(0)
	seen_max = top
	refreshes += 1
	_img.set_data(_n, _n, false, Image.FORMAT_R8, _bytes)
	_tex.update(_img)



func exposed(p: Vector3) -> float:
	var map = cl.game.map
	return clampf(float(map.exposure_at(cl.team, p)) / FULL, 0.0, 1.0)
