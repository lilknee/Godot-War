class_name RoadField
extends RefCounted























const RANGE: = 26.0



const PX_PER_M: = 2.0
const MAX_PX: = 512


var texture: ImageTexture = null
var half: = 84.0



var _pending: Array = []



var hill: ImageTexture = null
var hill_look: = {}



var use: RoadUse = null

var _px: = 256
var _data: PackedFloat32Array = PackedFloat32Array()


var _norm: PackedFloat32Array = PackedFloat32Array()










static var rebake_off_frame: bool = not UserArgs.args.has("--oldroadrebake")


var _rb_task: = -1
var _rb_out: Array = []
var _rb_gen: = 0
var _rb_job_gen: = 0

var _rb_next: Array = []
var _rb_has_next: = false

var _rb_since: Array = []

var rebakes_done: = 0
var rebake_ms: = 0.0















func bake(roads: Array, map_half: float, max_px: = -1) -> void :
	bake_data(roads, map_half, max_px)
	_upload()





func bake_data(roads: Array, map_half: float, max_px: = -1) -> void :

	_rb_gen += 1
	_rb_has_next = false
	_rb_next = []
	_rb_since.clear()
	half = maxf(map_half, 1.0)
	if max_px > 0:
		_cap = maxi(max_px, 128)
	_px = clampi(int(half * 2.0 * PX_PER_M), 128, _cap)
	_pending.clear()
	var n: = _px
	_data = PackedFloat32Array()
	_data.resize(n * n)
	_data.fill(RANGE)
	_norm = PackedFloat32Array()
	_norm.resize(n * n)
	_norm.fill(1.0)
	_rasterise(roads)



func upload() -> void :
	_upload()






















func append(new_roads: Array) -> void :
	if new_roads.is_empty():
		return
	if _data.is_empty():

		bake(new_roads, half)
		return

	if _rb_task >= 0 or _rb_has_next:
		_rb_since.append_array(new_roads)
	_rasterise(new_roads)
	_upload()



var _cap: = MAX_PX








func append_owed(new_roads: Array) -> void :
	if new_roads.is_empty():
		return
	if _data.is_empty():
		append(new_roads)
		return
	if _rb_task >= 0 or _rb_has_next:
		_rb_since.append_array(new_roads)
	_pending.append_array(new_roads)




func pay_raster(until_us: int) -> bool:
	if _pending.is_empty():
		return true
	var drew: = 0
	while not _pending.is_empty():
		if drew > 0 and Time.get_ticks_usec() >= until_us:
			return false
		_rasterise([_pending.pop_front()])
		drew += 1
	_upload()
	return true


func raster_owed() -> bool:
	return not _pending.is_empty()






func rebake_owed(roads: Array) -> void :
	if not rebake_off_frame or _data.is_empty():
		bake(roads, half)
		return


	_rb_since.clear()
	_pending.clear()
	if _rb_task >= 0:
		_rb_next = roads.duplicate()
		_rb_has_next = true
		return
	_rb_start(roads)



func rebake_out() -> bool:
	return _rb_task >= 0 or _rb_has_next




func rebake_pay() -> bool:
	if _rb_task < 0:
		if _rb_has_next:
			_rb_has_next = false
			_rb_start(_rb_next)
			_rb_next = []
		return false
	if not WorkerThreadPool.is_task_completed(_rb_task):
		return false
	WorkerThreadPool.wait_for_task_completion(_rb_task)
	_rb_task = -1
	return _rb_take()




func rebake_finish() -> bool:
	var took: = false
	for guard in 8:
		if _rb_task >= 0:
			WorkerThreadPool.wait_for_task_completion(_rb_task)
			_rb_task = -1
			took = _rb_take() or took
		elif _rb_has_next:
			_rb_has_next = false
			_rb_start(_rb_next)
			_rb_next = []
		else:
			break
	return took



func _rb_take() -> bool:
	var got: Array = _rb_out
	_rb_out = []

	if _rb_has_next:
		_rb_has_next = false
		_rb_start(_rb_next)
		_rb_next = []
		return false

	if _rb_job_gen != _rb_gen or got.is_empty() or (got[0] as Array).size() < 3:
		return false
	var res: Array = got[0]
	var data: PackedFloat32Array = res[0]
	var norm: PackedFloat32Array = res[1]
	if data.size() != _px * _px or norm.size() != _px * _px:
		return false
	_data = data
	_norm = norm
	rebake_ms = float(res[2])

	if not _rb_since.is_empty():
		_rasterise(_rb_since)
		_rb_since.clear()
	_upload()
	rebakes_done += 1
	return true


func _rb_start(roads: Array) -> void :
	var holder: Array = []
	_rb_out = holder
	_rb_job_gen = _rb_gen
	_rb_task = _rb_launch(_segs_of(roads), _px, half, holder)




static func _rb_launch(segs: PackedFloat64Array, n: int, h: float, holder: Array) -> int:
	return WorkerThreadPool.add_task( func() -> void : holder.append(_raster_job(segs, n, h)), false, "RoadField.rebake")




static func _segs_of(roads: Array) -> PackedFloat64Array:
	var out: = PackedFloat64Array()
	out.resize(roads.size() * 6)
	var k: = 0
	for r in roads:
		if r == null or not r.drawn:
			continue
		var a: Vector2 = r.a
		var b: Vector2 = r.b
		var reach: float = minf(RANGE, r.reach if r.reach > 0.0 else r.width * 0.5 + 18.0)
		var scale: float = TownPlan.HIGHWAY_W / maxf(float(r.width), 0.1)
		out[k] = a.x
		out[k + 1] = a.y
		out[k + 2] = b.x
		out[k + 3] = b.y
		out[k + 4] = reach
		out[k + 5] = scale
		k += 6
	out.resize(k)
	return out




static func _raster_job(segs: PackedFloat64Array, n: int, h: float) -> Array:
	var t0: int = Time.get_ticks_usec()
	var data: = PackedFloat32Array()
	data.resize(n * n)
	data.fill(RANGE)
	var norm: = PackedFloat32Array()
	norm.resize(n * n)
	norm.fill(1.0)
	var span: float = h * 2.0
	var m_per_px: float = span / float(n)
	var inv: float = 1.0 / m_per_px
	var count: int = segs.size() / 6
	for s: int in count:
		var o: int = s * 6
		var a: = Vector2(segs[o], segs[o + 1])
		var b: = Vector2(segs[o + 2], segs[o + 3])
		var reach: float = segs[o + 4]
		var scale: float = segs[o + 5]
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(reach, reach)
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(reach, reach)
		var ix0: int = clampi(int(floor((lo.x + h) * inv)), 0, n - 1)
		var ix1: int = clampi(int(ceil((hi.x + h) * inv)), 0, n - 1)
		var iz0: int = clampi(int(floor((lo.y + h) * inv)), 0, n - 1)
		var iz1: int = clampi(int(ceil((hi.y + h) * inv)), 0, n - 1)
		var ab: Vector2 = b - a
		var l2: float = maxf(ab.length_squared(), 1e-06)
		for iz: int in range(iz0, iz1 + 1):
			var wz: float = - h + (float(iz) + 0.5) * m_per_px
			var row: int = iz * n
			for ix: int in range(ix0, ix1 + 1):
				var wx: float = - h + (float(ix) + 0.5) * m_per_px
				var p: = Vector2(wx, wz)
				var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				var d: float = p.distance_to(a + ab * t)
				d *= scale
				var cell: int = row + ix
				if d < data[cell]:
					data[cell] = d
					norm[cell] = data[cell] / RANGE
	return [data, norm, float(Time.get_ticks_usec() - t0) * 0.001]


func _notification(what: int) -> void :

	if what == NOTIFICATION_PREDELETE and _rb_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_rb_task)
		_rb_task = -1












func _rasterise(list: Array) -> void :
	var n: = _px
	var span: = half * 2.0
	var m_per_px: = span / float(n)
	var inv: = 1.0 / m_per_px

	for r in list:

		if not r.drawn:
			continue
		var a: Vector2 = r.a
		var b: Vector2 = r.b
		var reach: float = minf(RANGE, r.reach if r.reach > 0.0\
		else r.width * 0.5 + 18.0)
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(reach, reach)
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(reach, reach)

		var ix0: = clampi(int(floor((lo.x + half) * inv)), 0, n - 1)
		var ix1: = clampi(int(ceil((hi.x + half) * inv)), 0, n - 1)
		var iz0: = clampi(int(floor((lo.y + half) * inv)), 0, n - 1)
		var iz1: = clampi(int(ceil((hi.y + half) * inv)), 0, n - 1)

		var ab: = b - a
		var l2: = maxf(ab.length_squared(), 1e-06)

		for iz in range(iz0, iz1 + 1):
			var wz: = - half + (iz + 0.5) * m_per_px
			var row: = iz * n
			for ix in range(ix0, ix1 + 1):
				var wx: = - half + (ix + 0.5) * m_per_px
				var p: = Vector2(wx, wz)
				var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				var d: = p.distance_to(a + ab * t)







				d *= TownPlan.HIGHWAY_W / maxf(r.width, 0.1)
				if d < _data[row + ix]:
					_data[row + ix] = d


					_norm[row + ix] = _data[row + ix] / RANGE















func _upload() -> void :
	var n: = _px
	var img: = Image.create_from_data(n, n, false, Image.FORMAT_RF, 
		_norm.to_byte_array())




	if texture == null or texture.get_width() != n or texture.get_height() != n:
		texture = ImageTexture.create_from_image(img)
	else:
		texture.update(img)




func texture_of(roads: Array) -> ImageTexture:
	var f: = RoadField.new()
	f._cap = _cap
	f.bake_data(roads, half, _cap)
	var img: = Image.create_from_data(f._px, f._px, false, Image.FORMAT_RF, f._norm.to_byte_array())
	img.convert(Image.FORMAT_R8)
	return ImageTexture.create_from_image(img)




func distance_at(p: Vector3) -> float:
	if _data.is_empty():
		return RANGE
	var n: = _px
	var inv: = float(n) / (half * 2.0)
	var ix: = clampi(int((p.x + half) * inv), 0, n - 1)
	var iz: = clampi(int((p.z + half) * inv), 0, n - 1)
	return _data[iz * n + ix]




func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("road_sdf", texture)
	mat.set_shader_parameter("road_range", RANGE)
	mat.set_shader_parameter("map_half", half)

	if hill != null:
		mat.set_shader_parameter("hill_roads_on", true)
		mat.set_shader_parameter("hill_road_sdf", hill)
		for k: String in hill_look:
			mat.set_shader_parameter(k, hill_look[k])

	if use != null:
		use.bind(mat)
