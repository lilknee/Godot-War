class_name Helipad
extends Node3D







































const LIFT: = 0.035







const SIZE: = 21.0

const TEX_N: = 128

const RING_OUTER: = 0.92
const RING_INNER: = 0.8

const H_HALF_W: = 0.3
const H_HALF_H: = 0.4
const H_BAR: = 0.085

static var _tex: ImageTexture = null

var _mats: = {}
var pads: Array[Node3D] = []










var spots: PackedVector3Array = PackedVector3Array()








func mark(at: Vector3, team: int) -> Node3D:
	for i in pads.size():
		if is_instance_valid(pads[i])\
		and Vector2(spots[i].x - at.x, 
				spots[i].z - at.z).length() < SIZE * 0.35:
			return pads[i]
	var mi: = MeshInstance3D.new()
	var pm: = PlaneMesh.new()
	pm.size = Vector2(SIZE, SIZE)
	mi.mesh = pm
	mi.material_override = _material(team)


	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(at.x, at.y + LIFT, at.z)
	add_child(mi)
	pads.append(mi)
	spots.append(Vector3(at.x, 0.0, at.z))
	return mi




func nearest(to: Vector3, _team: = -1) -> Vector3:
	var best: = Vector3.INF
	var far: = INF
	for i in pads.size():
		if not is_instance_valid(pads[i]):
			continue
		var d: float = Vector2(spots[i].x - to.x, spots[i].z - to.z).length()
		if d < far:
			far = d
			best = spots[i]
	return best





func move(from: Vector3, to: Vector3) -> void :
	for i in pads.size():
		if is_instance_valid(pads[i])\
		and Vector2(spots[i].x - from.x, spots[i].z - from.z).length() < SIZE * 0.35:
			pads[i].position = Vector3(to.x, pads[i].position.y, to.z)
			spots[i] = Vector3(to.x, 0.0, to.z)
			return


func clear() -> void :
	for p in pads:
		if is_instance_valid(p):
			p.queue_free()
	pads.clear()
	spots.clear()


func _material(team: int) -> StandardMaterial3D:
	if _mats.has(team):
		return _mats[team]
	var m: = StandardMaterial3D.new()
	m.albedo_texture = _shared_tex()






	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5




	m.roughness = 0.92
	var accent: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]








	m.albedo_color = Color(0.8, 0.79, 0.76).lerp(accent, 0.22)
	_mats[team] = m
	return m









static func _shared_tex() -> ImageTexture:
	if _tex != null:
		return _tex
	var img: = Image.create(TEX_N, TEX_N, true, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 0.0))
	var half: = float(TEX_N) * 0.5
	var soft: = 1.6 / half
	for y in TEX_N:
		for x in TEX_N:
			var u: = (float(x) + 0.5) / half - 1.0
			var v: = (float(y) + 0.5) / half - 1.0
			var r: = sqrt(u * u + v * v)

			var a: = _band(r, RING_INNER, RING_OUTER, soft)



			var in_h: = 0.0
			if absf(v) <= H_HALF_H + soft:
				in_h = maxf(in_h, _band(absf(u), H_HALF_W - H_BAR, 
					H_HALF_W + H_BAR, soft) * _step(H_HALF_H, absf(v), soft))
			if absf(u) <= H_HALF_W + soft:
				in_h = maxf(in_h, _band(absf(v), 0.0, H_BAR, soft)
					* _step(H_HALF_W, absf(u), soft))
			a = maxf(a, in_h)
			if a > 0.002:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_tex = ImageTexture.create_from_image(img)
	return _tex



static func _band(t: float, lo: float, hi: float, soft: float) -> float:
	return smoothstep(lo - soft, lo + soft, t)\
	* (1.0 - smoothstep(hi - soft, hi + soft, t))



static func _step(limit: float, t: float, soft: float) -> float:
	return 1.0 - smoothstep(limit - soft, limit + soft, t)
