class_name StrikeMarks
extends ImpactFX













const MARK_DIR: = "res://Assets/Bullet impacts/marks/"
const EACH: = 4

const GROUND_SHEET: = Vector2(1.5, 1.0)
const HARD_SHEET: = Vector2(0.8, 0.5)
const STRIKE_AT: = 0.28
const WALL_SHEET: = 0.46

const MARK_DEPTH: = 0.4


const WALL_SET: = {StrikeSurface.PLASTER: "plaster", StrikeSurface.STONE: "stone", StrikeSurface.CONCRETE: "stone", 
	StrikeSurface.BRICK: "brick", StrikeSurface.WOOD: "wood", StrikeSurface.METAL: "metal", StrikeSurface.BAGS: "bags", 
	StrikeSurface.HARD: "stone", StrikeSurface.SOFT: "bags"}
const GROUND_SET: = {"snow": "snow", "desert": "sand", "grass": "soil"}


var along: = Vector3.ZERO
var surface: = StrikeSurface.SOFT
var strike_size: = 1.0

var ground: = ""


var armed: = false

var laid: Dictionary = {}
var last_set: = ""

var _sets: Dictionary = {}
var _holders: Array[Decal] = []
var _style: = ""
var _mrng: = RandomNumberGenerator.new()

var _plates: Array = []
var _scar_plates: Array = []



static func make() -> ImpactFX:
	return ImpactFX.new() if StrikeMix.off else StrikeMarks.new()


func setup() -> void :
	super ()
	_mrng.randomize()
	for d in _holes:
		_plates.append([d.texture_albedo, d.texture_normal])
	for d in _scars:
		_scar_plates.append([d.texture_albedo, d.texture_normal])



func set_style(s: String) -> void :
	if s == _style and (s == "") == _sets.is_empty():
		return
	_style = s
	ground = str(GROUND_SET.get(s, ""))
	for d in _holders:
		d.queue_free()
	_holders.clear()
	_sets.clear()

	for i in _plates.size():
		_dress(_holes[i], _plates[i])
		_holes[i].visible = false
		_hole_age[i] = -1.0
	for i in _scar_plates.size():
		_dress(_scars[i], _scar_plates[i])
		_scars[i].visible = false
	if ground == "":
		return
	for k: String in [ground, "hard", "plaster", "stone", "brick", "wood", "metal", "bags"]:
		var list: Array = []
		for i in EACH:
			var a: = "%s%s_%d_albedo.png" % [MARK_DIR, k, i]
			var n: = "%s%s_%d_normal.png" % [MARK_DIR, k, i]
			if not ResourceLoader.exists(a):
				continue
			var ta: Texture2D = load(a)
			var tn: Texture2D = load(n) if ResourceLoader.exists(n) else null
			list.append([ta, tn])

			var d: = Decal.new()
			d.texture_albedo = ta
			if tn != null:
				d.texture_normal = tn
			d.size = Vector3(0.01, 0.01, 0.01)
			d.visible = false
			add_child(d)
			_holders.append(d)
		if not list.is_empty():
			_sets[k] = list
	if not _sets.has(ground):
		ground = ""



func arm(way: Vector3, what: int, size: float) -> void :
	along = way
	surface = what
	strike_size = size
	armed = true



func release() -> void :
	set_style("")


func _sheet(k: String) -> Array:
	var list: Array = _sets.get(k, [])
	return list[_mrng.randi() % list.size()] if not list.is_empty() else []


func _stamp_hole(at: Vector3, normal: Vector3, scale: float) -> void :
	var round_in: = armed
	armed = false
	if ground == "" or not round_in:
		if _hole_i < _plates.size() and _holes[_hole_i].texture_albedo != _plates[_hole_i][0]:
			_dress(_holes[_hole_i], _plates[_hole_i])
		super (at, normal, scale)
		return
	var up: = normal.y > StrikeFX.GROUND_Y
	if surface == StrikeSurface.WATER:
		return
	var key: = ""
	if up:
		key = ground if surface == StrikeSurface.SOFT else ("metal" if surface == StrikeSurface.METAL
			else ("wood" if surface == StrikeSurface.WOOD else "hard"))
	else:
		key = str(WALL_SET.get(surface, "stone"))
	var t: = _sheet(key)
	if t.is_empty():
		return
	var i: = _hole_i
	_hole_i = (_hole_i + 1) % maxi(mini(hole_cap, _holes.size()), 1)
	var d: = _holes[i]
	TunnelNet.relayer(d, TunnelNet.fx_layer(at))
	_dress(d, t)
	var k: = _mrng.randf_range(0.62, 1.0) * clampf(0.5 + strike_size * 0.55, 0.6, 1.35)
	if up and (key == ground or key == "hard"):
		var sheet: = GROUND_SHEET if key == ground else HARD_SHEET
		_lay_on_ground(d, at, normal, along, sheet * k, _mrng.randf_range(-0.12, 0.12))
	else:
		_lay_on_wall(d, at, normal, WALL_SHEET * clampf(k * scale, 0.5, 1.5), _mrng.randf_range(-0.1, 0.1), up)
	d.visible = true

	_hole_age[i] = COOL_TIME + 1.0
	last_set = key
	laid[key] = int(laid.get(key, 0)) + 1


func _dress(d: Decal, t: Array) -> void :
	d.texture_albedo = t[0]
	d.texture_normal = t[1]
	d.modulate = Color.WHITE



static func _lay_on_ground(d: Decal, at: Vector3, n: Vector3, way: Vector3, sheet: Vector2, turn: float) -> void :
	var on: = way - n * way.dot(n)
	if on.length_squared() < 1e-06:
		on = n.cross(Vector3.RIGHT if absf(n.x) < 0.9 else Vector3.FORWARD)
	on = on.normalized()
	d.size = Vector3(sheet.x, MARK_DEPTH, sheet.y)
	d.global_transform = Transform3D(Basis(on, n, on.cross(n).normalized()), at + n * 0.02 + on * ((0.5 - STRIKE_AT) * sheet.x))
	d.rotate_object_local(Vector3.UP, turn)



static func _lay_on_wall(d: Decal, at: Vector3, n: Vector3, s: float, turn: float, up: bool) -> void :
	var right: = Vector3.UP.cross(n)
	if up or right.length_squared() < 0.0001:
		right = n.cross(Vector3.FORWARD if absf(n.z) < 0.9 else Vector3.RIGHT)
		turn *= 30.0
	right = right.normalized()
	d.size = Vector3(s, HOLE_DEPTH, s)
	d.global_transform = Transform3D(Basis(right, n, right.cross(n).normalized()), at + n * 0.02)
	d.rotate_object_local(Vector3.UP, turn)



func scar(at: Vector3, normal: Vector3, size: float, roll: float, due: = 0.0) -> void :
	if ground == "" or _scars.is_empty():
		var back: = _scar_i % clampi(hole_cap / 2, 4, maxi(_scars.size(), 4))
		if back < _scar_plates.size() and _scars[back].texture_albedo != _scar_plates[back][0]:
			_dress(_scars[back], _scar_plates[back])
		super (at, normal, size, roll, due)
		return
	var t: = _sheet("stone")
	if t.is_empty():
		return
	var live: = clampi(hole_cap / 2, 4, _scars.size())
	var i: = _scar_i % live
	_scar_i = (_scar_i + 1) % live
	var d: = _scars[i]
	TunnelNet.relayer(d, TunnelNet.fx_layer(at))
	_dress(d, t)
	var n: = normal.normalized() if normal.length_squared() > 0.001 else Vector3.UP
	_lay_on_wall(d, at, n, WALL_SHEET * clampf(size, 0.5, 1.2) * 0.8, sin(roll) * 0.2, n.y > StrikeFX.GROUND_Y)
	d.visible = true


func summary() -> String:
	if ground == "":
		return super ()
	var n: = 0
	for k: String in _sets:
		n += (_sets[k] as Array).size()
	return "marks on %s and walls, %d sheets" % [ground, n]
