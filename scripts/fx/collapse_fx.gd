class_name CollapseFX
extends Node3D


































const GRAVITY: = 15.5


const LAND_KEEP: = 0.24


const LAND_SPIN: = 0.1







const LINGER: = 14.0



const SETTLE_S: = 0.22
static var old_settle: = UserArgs.args.has("--oldfallpop")

const FADE: = 2.6

























const SAG_MAX: = 0.55

const LURCH_GAP: = Vector2(1.15, 0.2)

const LURCH_DROP: = Vector2(0.012, 0.06)

const RING_HZ: = 6.5
const RING_DECAY: = 9.0
const RING_AMP: = Vector2(0.012, 0.045)

const CREEP: = 0.035

const TREMOR: = 0.006
const TREMOR_HZ: = 13.0

const LEAN_MAX: = 0.08



class Fall:
	var mm: MultiMeshInstance3D
	var mat: Material
	var pos: = PackedVector3Array()
	var vel: = PackedVector3Array()
	var rot: = PackedVector3Array()
	var spin: = PackedVector3Array()
	var size: = PackedVector3Array()
	var rest: = PackedFloat32Array()



	var down: = PackedByteArray()
	var age: = 0.0
	var moving: = 0









	var hold: = PackedFloat32Array()


	var hold_max: = 0.0


	var land_rot: = PackedVector3Array()
	var land_t: = PackedFloat32Array()



class Shiver:
	var nodes: Array[Node3D] = []

	var rest: Array[Transform3D] = []


	var pivot: = PackedVector3Array()
	var weight: = PackedFloat32Array()
	var toward: = PackedVector3Array()
	var anchor: = PackedInt32Array()
	var reach: = 8.0

	var amount: = 0.0
	var phase: = 0.0

	var sag: = 0.0
	var next_lurch: = 0.6
	var ring: = 0.0
	var ring_t: = 99.0
	var ring_dir: = Vector3.RIGHT
	var rng: = RandomNumberGenerator.new()



class Sink:
	var nodes: Array[Node] = []
	var at: = PackedFloat32Array()



	var done: = PackedByteArray()
	var age: = 0.0
	var left: = 0


	var floor_y: = NAN
	var toward: = Vector3.INF






class Faller:
	var node: Node3D
	var rest: Transform3D
	var pivot: = Vector3.ZERO
	var vel: = Vector3.ZERO
	var off: = Vector3.ZERO
	var axis: = Vector3.RIGHT
	var spin: = 0.0
	var ang: = 0.0
	var floor_y: = 0.0
	var bottom: = 0.0
	var age: = 0.0
	var kids: Array[Node3D] = []
	var kid_rest: Array[Transform3D] = []


var _falls: Array[Fall] = []
var _shivers: Array[Shiver] = []
var _sinks: Array[Sink] = []
var _fallers: Array[Faller] = []







func _ready() -> void :
	set_process(true)














func shake(nodes: Array, origin: = Vector3.INF, reach: = 0.0) -> Shiver:
	var sh: = Shiver.new()
	var index: = {}
	for n in nodes:
		if n == null or not is_instance_valid(n) or not (n is Node3D) or index.has(n):
			continue
		var n3: = n as Node3D
		index[n3] = sh.nodes.size()
		sh.nodes.append(n3)
		sh.rest.append(n3.transform)
		sh.pivot.append(_box(n3).get_center())
	var mid: = Vector3.ZERO
	for p in sh.pivot:
		mid += p
	if not sh.pivot.is_empty():
		mid /= float(sh.pivot.size())
	var o: = origin if origin != Vector3.INF else mid
	sh.reach = maxf(reach, 4.0) if reach > 0.0 else 8.0
	for i in sh.nodes.size():
		var d: = Vector2(o.x - sh.pivot[i].x, o.z - sh.pivot[i].z)
		var w: = clampf(1.0 - d.length() / (sh.reach * 1.25), 0.12, 1.0)
		sh.weight.append(w * w)
		var dir: = Vector3(d.x, 0.0, d.y)
		sh.toward.append(dir.normalized() if dir.length_squared() > 0.01 else Vector3.ZERO)
		sh.anchor.append(-1)


	for i in sh.nodes.size():
		var n: = sh.nodes[i]
		if n.has_meta("rests_on"):
			var carrier: Variant = n.get_meta("rests_on")
			if carrier != null and is_instance_valid(carrier) and index.has(carrier):
				sh.anchor[i] = index[carrier]
		if n.has_meta("roof_shade"):
			var shade: Variant = n.get_meta("roof_shade")
			if shade != null and is_instance_valid(shade) and index.has(shade):
				sh.anchor[index[shade]] = i
	sh.phase = randf() * TAU
	sh.rng.randomize()
	sh.next_lurch = sh.rng.randf_range(0.3, 0.8)
	_shivers.append(sh)
	return sh





static func _box(n: Node3D) -> AABB:
	if n is VisualInstance3D:
		return n.transform * (n as VisualInstance3D).get_aabb()
	return AABB(n.position, Vector3.ZERO)










func unshake(sh: Shiver, keep: = false) -> void :
	if sh == null:
		return
	if not keep:
		for i in sh.nodes.size():
			var n: = sh.nodes[i]
			if n != null and is_instance_valid(n):
				n.transform = sh.rest[i]
	_shivers.erase(sh)






















func burst(area: Rect2, y: float, count: int, span: float, 
		mat: Material, rng: RandomNumberGenerator, 
		up: = 5.0, out: = 3.2, floor_y: = 0.0, 
		wave_from: = Vector3.INF, wave_reach: = 1.0, wave_span: = 0.0, 
		flat_shards: = false, bias: = Vector3.ZERO, unit_mesh: Mesh = null) -> void :
	if count <= 0 or mat == null:
		return

	var f: = Fall.new()



	f.mat = mat.duplicate() as Material
	f.moving = count

	var c: = area.get_center()
	var reach: = maxf(area.size.length() * 0.5, 1.0)
	for i in count:
		var p: = Vector3(
			rng.randf_range(area.position.x, area.position.x + area.size.x), 
			y + rng.randf_range(-0.35, 0.35), 
			rng.randf_range(area.position.y, area.position.y + area.size.y))
		var away: = Vector3(p.x - c.x, 0.0, p.z - c.y)
		if away.length_squared() < 0.01:
			away = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1))




		away = away / reach
		f.pos.append(p)
		f.vel.append(away * out * rng.randf_range(0.6, 1.5)
			+ Vector3(0, up * rng.randf_range(0.25, 1.0), 0)
			+ bias * rng.randf_range(0.55, 1.25))
		f.rot.append(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
		f.spin.append(Vector3(rng.randf_range(-6, 6), rng.randf_range(-4, 4), 
			rng.randf_range(-6, 6)))
		var s: = span * rng.randf_range(0.45, 1.6)
		if flat_shards:



			f.size.append(Vector3(s * rng.randf_range(0.65, 1.75), 
				s * rng.randf_range(0.07, 0.18), s * rng.randf_range(0.85, 2.15)))
		else:
			f.size.append(Vector3(s * rng.randf_range(0.7, 1.5), 
				s * rng.randf_range(0.3, 0.9), s * rng.randf_range(0.7, 1.5)))


		f.rest.append(floor_y + f.size[i].y * 0.5)
		f.down.append(0)
		f.land_rot.append(Vector3.ZERO)
		f.land_t.append(-1.0)
		var h: = 0.0
		if wave_from != Vector3.INF and wave_span > 0.0:


			h = wave_span * clampf(Vector2(p.x - wave_from.x, 
				p.z - wave_from.z).length() / maxf(wave_reach, 0.01), 0.0, 1.0)
			h += rng.randf_range(0.0, wave_span * 0.22)
		f.hold.append(h)
		f.hold_max = maxf(f.hold_max, h)

	var unit: Mesh
	if unit_mesh != null:
		unit = unit_mesh.duplicate() as Mesh
		if unit is PrimitiveMesh:
			(unit as PrimitiveMesh).material = f.mat
		elif unit is ArrayMesh and unit.get_surface_count() > 0:
			(unit as ArrayMesh).surface_set_material(0, f.mat)
	elif flat_shards:




		unit = _fracture_shard_mesh()
		unit.surface_set_material(0, f.mat)
	else:
		var box: = BoxMesh.new()
		box.size = Vector3.ONE
		box.material = f.mat
		unit = box
	var mmi: = MultiMeshInstance3D.new()
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = unit
	mm.instance_count = count
	mmi.multimesh = mm




	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF





	var grow: = maxf(area.size.length() * 0.5, 6.0) + out * 2.0
	mmi.custom_aabb = AABB(
		Vector3(area.position.x - grow, floor_y - 1.0, area.position.y - grow)
			- mmi.position, 
		Vector3(area.size.x + grow * 2.0, y - floor_y + up + 6.0, 
			area.size.y + grow * 2.0))



	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	f.mm = mmi
	_write(f)
	_falls.append(f)


static func _fracture_shard_mesh() -> ArrayMesh:
	var rim: = PackedVector2Array([
		Vector2(-0.62, -0.18), Vector2(-0.35, -0.54), 
		Vector2(0.18, -0.47), Vector2(0.61, -0.12), 
		Vector2(0.38, 0.48), Vector2(-0.16, 0.57), 
		Vector2(-0.55, 0.27), 
	])
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, rim.size() - 1):
		_shard_tri(st, Vector3(rim[0].x, 0.5, rim[0].y), 
			Vector3(rim[i].x, 0.5, rim[i].y), 
			Vector3(rim[i + 1].x, 0.5, rim[i + 1].y), Vector3.UP)
		_shard_tri(st, Vector3(rim[0].x, -0.5, rim[0].y), 
			Vector3(rim[i + 1].x, -0.5, rim[i + 1].y), 
			Vector3(rim[i].x, -0.5, rim[i].y), Vector3.DOWN)
	for i in rim.size():
		var j: = (i + 1) % rim.size()
		var a: = Vector3(rim[i].x, -0.5, rim[i].y)
		var b: = Vector3(rim[j].x, -0.5, rim[j].y)
		var c: = Vector3(rim[j].x, 0.5, rim[j].y)
		var d: = Vector3(rim[i].x, 0.5, rim[i].y)
		var normal: = Vector3(rim[j].y - rim[i].y, 0.0, 
			rim[i].x - rim[j].x).normalized()
		_shard_tri(st, a, b, c, normal)
		_shard_tri(st, a, c, d, normal)
	st.index()
	return st.commit()


static func _shard_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, 
		normal: Vector3) -> void :
	var order: = [a, b, c]
	if (b - a).cross(c - a).dot(normal) > 0.0:
		order = [a, c, b]
	for p: Vector3 in order:
		st.set_normal(normal)
		st.set_uv(Vector2(p.x, p.z))
		st.add_vertex(p)




func busy() -> bool:
	return not _falls.is_empty() or not _sinks.is_empty() or not _fallers.is_empty()



















func drop(nodes: Array, at: PackedFloat32Array, floor_y: = NAN, toward: = Vector3.INF) -> void :
	if nodes.is_empty():
		return


	var when : = {}
	for i in nodes.size():
		var n0: Variant = nodes[i]
		if n0 != null and is_instance_valid(n0) and not when .has(n0):
			when [n0] = at[i] if i < at.size() else 0.0
	var first: Array = []
	var later: Array = []
	for n in when .keys():
		var c: Variant = null
		if (n as Object).has_meta("rests_on"):
			c = (n as Object).get_meta("rests_on")
		if c != null and is_instance_valid(c) and when .has(c):
			when [n] = when [c]
			later.append(n)
		else:
			first.append(n)
	var sk: = Sink.new()
	sk.nodes.assign(first + later)
	for n in sk.nodes:
		sk.at.append( when [n])
	sk.done.resize(sk.nodes.size())
	sk.left = sk.nodes.size()
	sk.floor_y = floor_y
	sk.toward = toward
	_sinks.append(sk)


func _process(delta: float) -> void :
	_tick_shivers(delta)
	_tick_falls(delta)
	_tick_sinks(delta)
	_tick_fallers(delta)


func _tick_sinks(delta: float) -> void :
	if _sinks.is_empty():
		return
	var keep: Array[Sink] = []
	for sk in _sinks:
		sk.age += delta
		for i in sk.nodes.size():
			if sk.done[i] != 0:
				continue
			if not is_instance_valid(sk.nodes[i]):
				sk.done[i] = 1
				sk.left -= 1
				continue
			if sk.age < sk.at[i]:
				continue
			var n: = sk.nodes[i]
			sk.nodes[i] = null
			sk.done[i] = 1
			sk.left -= 1
			if not is_nan(sk.floor_y) and n is Node3D and _fall(n as Node3D, sk):
				continue
			_gone(n)
		if sk.left > 0:
			keep.append(sk)
	_sinks = keep




static func _gone(n: Node) -> void :
	if n == null or not is_instance_valid(n):
		return
	if n.has_meta("prop_body"):
		var body = n.get_meta("prop_body")
		if body != null and is_instance_valid(body):
			body.queue_free()
	n.queue_free()




func _fall(n: Node3D, sk: Sink) -> bool:

	if n.has_meta("rests_on"):
		var c: Variant = n.get_meta("rests_on")
		for f in _fallers:
			if f.node == c:
				f.kids.append(n)
				f.kid_rest.append(n.transform)
				_unbody(n)
				return true
	var box: = _box(n)
	if box.position.y - sk.floor_y < 0.6:
		return false
	var f: = Faller.new()
	f.node = n
	f.rest = n.transform
	f.pivot = box.get_center()
	f.floor_y = sk.floor_y
	f.bottom = box.position.y
	var dir: = Vector3.ZERO
	if sk.toward != Vector3.INF:
		dir = Vector3(sk.toward.x - f.pivot.x, 0.0, sk.toward.z - f.pivot.z)
	if dir.length_squared() < 0.04:
		var a: = randf() * TAU
		dir = Vector3(cos(a), 0.0, sin(a))
	dir = dir.normalized()


	f.axis = Vector3(dir.z, 0.0, - dir.x)
	var big: = maxf(box.size.x, box.size.z)
	f.spin = randf_range(0.25, 0.6) * (1.0 if big > 2.5 else randf_range(2.0, 3.5))
	f.vel = dir * randf_range(0.3, 1.1) + Vector3(0.0, randf_range(-0.6, 0.2), 0.0)
	_unbody(n)
	_fallers.append(f)
	return true



static func _unbody(n: Node) -> void :
	if n.has_meta("prop_body"):
		var body = n.get_meta("prop_body")
		if body != null and is_instance_valid(body):
			body.queue_free()
		n.remove_meta("prop_body")


func _tick_fallers(delta: float) -> void :
	if _fallers.is_empty():
		return
	var keep: Array[Faller] = []
	for f in _fallers:
		f.age += delta
		if f.node == null or not is_instance_valid(f.node):
			for kid in f.kids:
				_gone(kid)
			continue
		f.vel.y -= GRAVITY * delta
		f.off += f.vel * delta
		f.ang += f.spin * delta
		var b: = Basis(f.axis, f.ang)
		var t: = Transform3D(b, f.pivot - b * f.pivot + f.off)
		f.node.transform = t * f.rest
		for k in f.kids.size():
			var kid: = f.kids[k]
			if kid != null and is_instance_valid(kid):
				kid.transform = t * f.kid_rest[k]

		if f.bottom + f.off.y < f.floor_y - 0.15 or f.age > 1.8:
			_gone(f.node)
			for kid in f.kids:
				_gone(kid)
			continue
		keep.append(f)
	_fallers = keep


func _tick_shivers(delta: float) -> void :
	if _shivers.is_empty():
		return
	for sh in _shivers:
		sh.phase += delta
		var a: = clampf(sh.amount, 0.0, 1.0)
		if a <= 0.001 and sh.sag <= 0.0:
			continue

		sh.sag = minf(sh.sag + delta * CREEP * a * a, SAG_MAX)
		sh.next_lurch -= delta
		if sh.next_lurch <= 0.0 and a > 0.02:
			sh.sag = minf(sh.sag + lerpf(LURCH_DROP.x, LURCH_DROP.y, a * a)
				* sh.rng.randf_range(0.6, 1.4), SAG_MAX)
			sh.ring = lerpf(RING_AMP.x, RING_AMP.y, a) * sh.rng.randf_range(0.7, 1.3)
			sh.ring_t = 0.0
			var ra: = sh.rng.randf() * TAU
			sh.ring_dir = Vector3(cos(ra), 0.0, sin(ra))
			sh.next_lurch = lerpf(LURCH_GAP.x, LURCH_GAP.y, a) * sh.rng.randf_range(0.55, 1.45)
		sh.ring_t += delta
		var ring: = sh.ring * exp( - sh.ring_t * RING_DECAY) * sin(sh.ring_t * TAU * RING_HZ)
		var trem: = TREMOR * clampf((a - 0.75) * 4.0, 0.0, 1.0)
		var tv: = Vector3(sin(sh.phase * TAU * TREMOR_HZ), 
			0.4 * sin(sh.phase * TAU * TREMOR_HZ * 1.31 + 1.7), 
			cos(sh.phase * TAU * TREMOR_HZ * 0.87 + 0.6)) * trem
		var own: Array[Transform3D] = []
		own.resize(sh.nodes.size())
		for i in sh.nodes.size():
			if sh.anchor[i] >= 0:
				continue
			var w: = sh.weight[i]
			var drop: = sh.sag * w
			var toward: = sh.toward[i]
			var bas: = Basis.IDENTITY
			if toward != Vector3.ZERO:
				bas = Basis(Vector3(toward.z, 0.0, - toward.x), 
					minf(drop / maxf(sh.reach, 3.0) * 1.6, LEAN_MAX))
			var off: = Vector3(0.0, - drop + ring * w * 0.55, 0.0) + toward * (drop * 0.22)\
			+ sh.ring_dir * (ring * w * 0.35) + tv * w
			var p: = sh.pivot[i]
			own[i] = Transform3D(bas, p - bas * p + off)
		for i in sh.nodes.size():
			var n: = sh.nodes[i]
			if n == null or not is_instance_valid(n):
				continue
			var k: = sh.anchor[i]
			n.transform = (own[k] if k >= 0 else own[i]) * sh.rest[i]


func _tick_falls(delta: float) -> void :
	if _falls.is_empty():
		return
	var keep: Array[Fall] = []
	for f in _falls:
		f.age += delta
		if f.moving > 0:
			_integrate(f, delta)
			_write(f)
		if f.age >= f.hold_max + LINGER + FADE:
			if is_instance_valid(f.mm):
				f.mm.queue_free()
			continue
		if f.age > f.hold_max + LINGER:





			var bm: = f.mat as BaseMaterial3D
			if bm == null:
				f.mm.visible = false
			else:
				bm.albedo_color.a = 1.0 - (f.age - f.hold_max - LINGER) / FADE
				if bm.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
					bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		keep.append(f)
	_falls = keep


func _integrate(f: Fall, delta: float) -> void :
	var n: = f.pos.size()
	for i in n:
		if f.down[i] == 2:

			f.land_t[i] += delta
			var k: = clampf(f.land_t[i] / SETTLE_S, 0.0, 1.0)
			var e: = 1.0 - (1.0 - k) * (1.0 - k)

			var lr: = f.land_rot[i]
			var flat: = Vector3(roundf(lr.x / PI) * PI, lr.y, roundf(lr.z / PI) * PI)
			f.rot[i] = lr.lerp(flat, e)
			f.pos[i] += f.vel[i] * delta * (1.0 - k)
			if k >= 1.0:
				f.down[i] = 1
				f.moving -= 1
			continue
		if f.down[i] != 0:
			continue
		if f.age < f.hold[i]:
			continue
		var v: = f.vel[i]
		v.y -= GRAVITY * delta
		var p: = f.pos[i] + v * delta
		f.rot[i] += f.spin[i] * delta
		if p.y <= f.rest[i]:
			p.y = f.rest[i]



			v = Vector3(v.x * LAND_KEEP, 0.0, v.z * LAND_KEEP)
			f.spin[i] *= LAND_SPIN




			if old_settle:
				f.rot[i] = Vector3(0.0, f.rot[i].y, 0.0)
				f.down[i] = 1
				f.moving -= 1
			else:
				f.land_rot[i] = f.rot[i]
				f.land_t[i] = 0.0
				f.down[i] = 2
		f.vel[i] = v
		f.pos[i] = p


func _write(f: Fall) -> void :
	var mm: = f.mm.multimesh
	var n: = f.pos.size()
	for i in n:
		var b: = Basis.from_euler(f.rot[i]).scaled(f.size[i])
		mm.set_instance_transform(i, Transform3D(b, f.pos[i]))
