class_name FloorOutline
extends RefCounted





















static var on: bool = not UserArgs.args.has("--oldfloorfill")

const EVERY: = 15

const SHAPE_PRIORITY: = 119
const RING_PRIORITY: = 120
const SHAPE: = preload("res://shaders/floor_outline.gdshader")
const RING: = preload("res://shaders/floor_outline_ring.gdshader")

static var worn: = 0
static var shed_n: = 0

static var _mats: = {}
static var _ours: = {}

static var _own: = {}


static var _quiet: = false




static func tint_of(s) -> Color:
	return Game.force_accent(int(s.team), int(s.force))



static func material(tint: Color) -> ShaderMaterial:
	var key: = tint.to_rgba32()
	var m: ShaderMaterial = _mats.get(key)
	if m == null:
		var c: = Color(tint.r, tint.g, tint.b)
		var ring: = ShaderMaterial.new()
		ring.shader = RING
		ring.render_priority = RING_PRIORITY
		ring.set_shader_parameter(&"tint", c)
		if _quiet:
			ring.set_shader_parameter(&"alpha", 0.0)
		m = ShaderMaterial.new()
		m.shader = SHAPE
		m.render_priority = SHAPE_PRIORITY
		m.set_shader_parameter(&"tint", c)
		m.next_pass = ring
		_mats[key] = m
		_ours[m] = true
	return m



static func quiet(v: bool) -> void :
	if v == _quiet:
		return
	_quiet = v
	for k in _mats:
		((_mats[k] as ShaderMaterial).next_pass as ShaderMaterial).set_shader_parameter(&"alpha", 0.0 if v else null)



static func is_line(m: Material) -> bool:
	return m != null and _ours.has(m)





static func wear(s: Node, kept: Dictionary, tint: Color) -> void :
	_wear_in(s, material(tint), kept, s.get(&"_ring"), s.get(&"_contact"))


static func _wear_in(n: Node, m: Material, kept: Dictionary, skip_a, skip_b) -> void :
	if n is MeshInstance3D and n != skip_a and n != skip_b:
		var mi: = n as MeshInstance3D
		var cur: Material = mi.material_override
		if cur != m:

			if not _ours.has(cur):
				kept[mi.get_instance_id()] = [mi, cur]
				_own[mi.get_instance_id()] = cur
			mi.material_override = m
			worn += 1
	for c in n.get_children():
		_wear_in(c, m, kept, skip_a, skip_b)




static func shed(kept: Dictionary) -> void :
	if kept.is_empty():
		return
	for id in kept:
		var e: Array = kept[id]
		var mi = e[0]
		if is_instance_valid(mi) and _ours.has((mi as MeshInstance3D).material_override):
			(mi as MeshInstance3D).material_override = e[1]
			shed_n += 1
		_own.erase(id)
	kept.clear()







static func own_of(mi: MeshInstance3D) -> Material:
	var m: Material = mi.material_override
	if m != null and _ours.has(m):
		return _own.get(mi.get_instance_id())
	return m
