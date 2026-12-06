class_name Bridge
extends Node3D






































































enum Kind{ARCH, BEAM}






const DECK_Y: = 0.2



const LANE_W: = 7.4

const PARAPET_W: = 0.48
const PARAPET_H: = 0.92
const PILLAR_W: = 0.82
const PILLAR_H: = 1.34

const KERB_W: = 0.42
const KERB_H: = 0.22
const RAIL_H: = 1.02

const DECK_W: = LANE_W + PARAPET_W * 2.0


const SPRING_Y: = WaterNet.WATER_Y + 0.25

const CROWN_FILL: = 0.8
const RING_T: = 0.5
const ARCH_SPAN_MAX: = 8.6
const ARCH_PIER: = 1.7
const CUTWATER: = 1.9


const NOSE_FALL: = 0.03


const BEAM_SPAN_MAX: = 10.6
const BEAM_PIER: = 1.15
const BEAM_SLAB: = 0.5
const BEAM_RISE: = 1.3
const BEAM_RING: = 0.4


const ABUT_LEN: = 2.4

const RAMP_LEN: = 4.2


const RAMP_TUCK: = 0.45

const RAMP_GRADE: = DECK_Y / RAMP_LEN


const FOOT_LIFT: = 0.003









const LIP_LEN: = ABUT_LEN - 0.1

const LIP_LIFT: = 0.008

static var lip_on: = not UserArgs.args.has("--nobridgelip")

static var _lip_deck: Shader = null








const ROWS: = 6
const COLS: = 4

const SEGS: = 5


const RING_FALLS: = 0.82


static var fx_on: = not UserArgs.args.has("--nobridgefx")



const HIT_MIN: = 1.6
const CHUNK_DMG: = 0.14
const PIER_MIN: = 1.9
const PIER_DMG: = 0.1
const RAIL_MIN: = 1.15
const RAIL_DMG: = 0.42

const HIT_GAP: = 0.35


const HIT_CAP: = 0.6

const SPAN_HOLDS: = 0.4

const SPAN_HITS: = 3



var arena = null
var game = null
var net: WaterNet = null
var kind: int = Kind.ARCH

var origin: = Vector3.ZERO
var ax: = Vector3.RIGHT
var sd: = Vector3.FORWARD

var half_len: = 20.0
var spans: = 3
var span_len: = 13.0
var deck_y: = DECK_Y
var deck_w: = DECK_W

var arch_span: = 7.0
var arch_r: = 6.0
var arch_cy: = 0.0
var spring_y: = SPRING_Y
var ramp_len: = RAMP_LEN
var built: = false



var chunk_hp: Array[PackedFloat32Array] = []

var rail_hp: Array[PackedFloat32Array] = []

var pier_hp: = PackedFloat32Array()

var span_state: Array[Dictionary] = []
var pier_state: Array[Dictionary] = []



var fallen_mask: Array[PackedByteArray] = []




class Part:
	var holder: Node3D = null
	var body: StaticBody3D = null
	var boxes: Array[Dictionary] = []

const PART_ABUT: = 0
const PART_PIER: = 1000
const PART_SPAN: = 2000
var _parts: = {}
var _bodies: Node3D = null

var _boxes: Array[Dictionary] = []
var _road_mat: ShaderMaterial = null
var _body: StaticBody3D = null

var _proxy: = false

var _xf: = Transform3D.IDENTITY


var _falling: = {}
var _earth: MeshInstance3D = null
var _earth_body: StaticBody3D = null
var _lip_mi: MeshInstance3D = null
var _rng: = RandomNumberGenerator.new()
var _seed: = 0
var _dropped: = 0
var _last_at: = Vector3.INF
var _last_t: = -99.0

static var log_hits: = UserArgs.args.has("--log")








func build(a, water: WaterNet, at: Vector2, flow: Vector2, hw: float, 
		seed_v: int, want: = -1) -> bool:
	arena = a
	net = water
	_seed = seed_v
	_rng.seed = seed_v
	origin = Vector3(at.x, 0.0, at.y)
	sd = Vector3(flow.x, 0.0, flow.y).normalized()
	ax = Vector3( - sd.z, 0.0, sd.x)
	kind = want if want >= 0 else (Kind.ARCH if hw < 8.0 else Kind.BEAM)
	deck_w = DECK_W if kind == Kind.ARCH else LANE_W + KERB_W * 2.0




	half_len = hw + WaterNet.BANK_RUN + 0.7
	if kind == Kind.ARCH:



		spans = maxi(3, int(round(half_len * 2.0 / ARCH_SPAN_MAX)))
		if spans % 2 == 0:
			spans += 1 if half_len * 2.0 / ARCH_SPAN_MAX > float(spans) else -1
		spans = maxi(spans, 3)
	else:
		spans = maxi(2, int(ceil(half_len * 2.0 / BEAM_SPAN_MAX)))
	span_len = half_len * 2.0 / float(spans)

	var pier: = ARCH_PIER if kind == Kind.ARCH else BEAM_PIER
	arch_span = maxf(span_len - pier, 2.0)
	var a2: = arch_span * 0.5
	var rise: = 0.0
	if kind == Kind.ARCH:
		spring_y = SPRING_Y
		rise = clampf((DECK_Y - CROWN_FILL) - SPRING_Y, 0.8, a2)
	else:
		rise = minf(BEAM_RISE, a2)
		spring_y = DECK_Y - BEAM_SLAB - rise - 0.05
	arch_r = (a2 * a2 + rise * rise) / (2.0 * rise)
	arch_cy = spring_y + rise - arch_r
	deck_y = DECK_Y
	ramp_len = RAMP_LEN

	chunk_hp.clear()
	rail_hp.clear()
	span_state.clear()
	fallen_mask.clear()
	for i in spans:
		var c: = PackedFloat32Array()
		c.resize(ROWS * COLS)
		c.fill(1.0)
		chunk_hp.append(c)
		var m: = PackedByteArray()
		m.resize(ROWS * COLS)
		m.fill(1)
		fallen_mask.append(m)
		var r: = PackedFloat32Array()
		r.resize(SEGS * 2)
		r.fill(1.0)
		rail_hp.append(r)
		span_state.append({"hits": 0, "hit_at": -99.0, "down": false})
	pier_hp = PackedFloat32Array()
	pier_hp.resize(spans - 1)
	pier_hp.fill(1.0)
	pier_state.clear()
	for i in range(spans - 1):
		pier_state.append({"hits": 0, "hit_at": -99.0, "down": false})

	built = true

	if net != null:
		net.note_span(Vector2(origin.x, origin.z), Vector2(ax.x, ax.z), half_len + ABUT_LEN + ramp_len, deck_w * 0.5)
	_rebuild()


	if fx_on and get_parent() != null:
		var fx: = BridgeBreakFX.of(self)
		if fx != null:
			fx.warm(self)
	return true



func local(p: Vector3) -> Vector2:
	var d: = p - origin
	return Vector2(d.dot(ax), d.dot(sd))





func ride_y(p: Vector3) -> float:
	if not built:
		return 0.0
	var l: = local(p)
	if absf(l.y) > deck_w * 0.5 + 0.6:
		return 0.0
	var a: = absf(l.x)
	if a <= half_len:
		return deck_y if _whole_at(l) else 0.0
	if a <= deck_end():
		return deck_y
	if a >= ramp_end():
		return 0.0
	return deck_y * (1.0 - (a - deck_end()) / ramp_len)





func deck_end() -> float:
	return half_len + ABUT_LEN



func ramp_end() -> float:
	return deck_end() + ramp_len


func span_index(along: float) -> int:
	var i: = int(floor((along + half_len) / span_len))
	return i if i >= 0 and i < spans else -1



func _chunk_at(l: Vector2) -> Vector3i:
	var i: = span_index(l.x)
	if i < 0:
		return Vector3i(-1, 0, 0)
	var s0: = - half_len + float(i) * span_len
	var r: = clampi(int(floor((l.x - s0) / span_len * float(ROWS))), 0, ROWS - 1)
	var c: = clampi(int(floor((l.y + LANE_W * 0.5) / LANE_W * float(COLS))), 0, 
		COLS - 1)
	return Vector3i(i, r, c)



func _whole_at(l: Vector2) -> bool:
	var k: = _chunk_at(l)
	if k.x < 0:
		return true
	if bool(span_state[k.x].down):
		return false
	return chunk_hp[k.x][k.y * COLS + k.z] > 0.0



func on_bridge(p: Vector3) -> bool:
	var l: = local(p)
	return absf(l.y) <= deck_w * 0.5 + 0.6\
	and absf(l.x) <= ramp_end()



func over_gap(p: Vector3) -> bool:
	if not built:
		return false
	var l: = local(p)
	if absf(l.y) > LANE_W * 0.5 or absf(l.x) > half_len:
		return false
	return not _whole_at(l)



func headroom() -> float:
	return (arch_cy + arch_r) - WaterNet.WATER_Y









func lanes() -> Array:
	var out: Array = []
	if not built:
		return out
	var cw: = LANE_W / float(COLS)
	for i in spans:
		if bool(span_state[i].down):
			continue
		var s0: = - half_len + float(i) * span_len
		var c: = 0
		while c < COLS:
			if not _column_whole(i, c):
				c += 1
				continue
			var c1: = c
			while c1 + 1 < COLS and _column_whole(i, c1 + 1):
				c1 += 1
			var lo: = - LANE_W * 0.5 + float(c) * cw
			var hi: = - LANE_W * 0.5 + float(c1 + 1) * cw
			var mid: = (lo + hi) * 0.5
			out.append({
				"a": origin + ax * s0 + sd * mid, 
				"b": origin + ax * (s0 + span_len) + sd * mid, 
				"hw": (hi - lo) * 0.5, 
			})
			c = c1 + 1
	for s: float in [-1.0, 1.0]:
		out.append({
			"a": origin + ax * (s * half_len), 
			"b": origin + ax * (s * ramp_end()), 
			"hw": LANE_W * 0.5, 
		})



	if deck_sides_on:
		out.append_array(side_bands(origin, ax, sd, half_len, LANE_W * 0.5, DECK_W * 0.5))
	return out


static var deck_sides_on: bool = not UserArgs.args.has("--olddecksides")


const SIDE_PAD: = 1.2




static func side_bands(o: Vector3, a_x: Vector3, s_d: Vector3, reach: float, lane_hw: float, edge_hw: float) -> Array:
	var inner: = lane_hw + 0.15
	var outer: = maxf(edge_hw, inner) + SIDE_PAD
	var mid: = (inner + outer) * 0.5
	var hw: = (outer - inner) * 0.5
	var out: Array = []
	for s: float in [-1.0, 1.0]:
		out.append({"a": o - a_x * reach + s_d * (s * mid), "b": o + a_x * reach + s_d * (s * mid), "hw": hw, "shut": true})
	return out


func _column_whole(i: int, c: int) -> bool:
	for r in ROWS:
		if chunk_hp[i][r * COLS + c] <= 0.0:
			return false
	return true





func footprint_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not built:
		return out
	var hw: = deck_w * 0.5 + 2.4
	var end: = ramp_end() + 1.0
	var n: = maxi(6, int(ceil(end * 2.0 / 7.0)))
	var step: = end * 2.0 / float(n)
	for i in n:
		var a: = - end + step * float(i)
		var b: = a + step
		var pa: = origin + ax * a
		var pb: = origin + ax * b
		var lo: = Vector2(minf(pa.x, pb.x), minf(pa.z, pb.z))
		var hi: = Vector2(maxf(pa.x, pb.x), maxf(pa.z, pb.z))
		out.append(Rect2(lo - Vector2(hw, hw), hi - lo + Vector2(hw, hw) * 2.0))
	return out







func nav_blocks() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not built:
		return out
	var hw: = deck_w * 0.5
	var step: = 2.0
	var n: = maxi(4, int(ceil(half_len * 2.0 / step)))
	step = half_len * 2.0 / float(n)
	for i in n:
		var a: = - half_len + step * float(i)
		var b: = a + step
		var pa: = origin + ax * a
		var pb: = origin + ax * b
		var lo: = Vector2(minf(pa.x, pb.x), minf(pa.z, pb.z))
		var hi: = Vector2(maxf(pa.x, pb.x), maxf(pa.z, pb.z))
		out.append(Rect2(lo - Vector2(hw, hw), hi - lo + Vector2(hw, hw) * 2.0))
	return out



func tally() -> Vector2i:
	var up: = 0
	for st in span_state:
		if not bool(st.down):
			up += 1
	return Vector2i(up, spans)



func whole_share() -> float:
	var n: = 0
	var w: = 0.0
	for i in spans:
		for v in chunk_hp[i]:
			n += 1
			if not bool(span_state[i].down) and v > 0.0:
				w += 1.0
	return w / float(maxi(n, 1))




func _stone() -> Material:
	return StructureMat.mat("bridge_stone" if kind == Kind.ARCH else "bridge_concrete")






func _road() -> Material:
	if _road_mat != null:
		return _road_mat
	var base: = StructureMat.mat("bridge_deck" if kind == Kind.ARCH else "bridge_concrete")
	_road_mat = (base as ShaderMaterial).duplicate() as ShaderMaterial
	var a: = origin + ax * deck_end() + Vector3(0.0, deck_y, 0.0)
	var b: = origin - ax * deck_end() + Vector3(0.0, deck_y, 0.0)
	_road_mat.set_shader_parameter("spill", 1.0)
	_road_mat.set_shader_parameter("spill_a", a)
	_road_mat.set_shader_parameter("spill_b", b)




	_road_mat.set_shader_parameter("spill_reach", ABUT_LEN + 1.4 if lip_on
		else ABUT_LEN + (5.5 if kind == Kind.BEAM else 4.5))
	_road_mat.set_shader_parameter("spill_gauge", 2.4)
	var tints: Dictionary = SPILL_TINT if lip_on else SPILL_TINT_0
	_road_mat.set_shader_parameter("spill_tint", tints.get(
		net.style if net != null else MatchConfig.Style.GRASS, tints[MatchConfig.Style.GRASS]))



	_road_mat.set_shader_parameter("deck_style", 1 if kind == Kind.ARCH else 2)
	_road_mat.set_shader_parameter("deck_half_w", LANE_W * 0.5)
	_road_mat.set_shader_parameter("deck_half", half_len)
	_road_mat.set_shader_parameter("deck_span", span_len)


	_road_mat.set_shader_parameter("cope_metres", 0.0)
	_road_mat.set_shader_parameter("lichen", 0.0)
	return _road_mat








const SPILL_TINT: = {
	MatchConfig.Style.GRASS: Color(0.285, 0.23, 0.185), 
	MatchConfig.Style.DESERT: Color(0.52, 0.42, 0.3), 
	MatchConfig.Style.SNOW: Color(0.3, 0.28, 0.26), 
}
const SPILL_TINT_0: = {
	MatchConfig.Style.GRASS: Color(0.34, 0.26, 0.17), 
	MatchConfig.Style.DESERT: Color(0.52, 0.42, 0.3), 
	MatchConfig.Style.SNOW: Color(0.3, 0.28, 0.26), 
}


func _rebuild() -> void :
	var keys: Array[int] = [PART_ABUT]
	for k in range(spans - 1):
		keys.append(PART_PIER + k)
	for i in spans:
		keys.append(PART_SPAN + i)
	_redraw(keys)
	if _earth == null:
		_ramps()





func _redraw(keys: Array[int]) -> void :
	if _bodies == null or not is_instance_valid(_bodies):
		_bodies = Node3D.new()
		_bodies.name = "DeckBodies"
		add_child(_bodies)
	for key in keys:
		var p: Part = _parts.get(key)
		if p == null:
			p = Part.new()
			_parts[key] = p
		_drop_part(p)
		p.holder = Node3D.new()
		p.holder.name = "Deck%d" % key
		add_child(p.holder)
		p.body = StaticBody3D.new()
		p.body.name = "Body%d" % key
		p.body.collision_layer = 1
		p.body.collision_mask = 0
		_bodies.add_child(p.body)
		_body = p.body
		_boxes = p.boxes
		var batch: = BoxBatch.new()
		if key == PART_ABUT:
			_abutments(batch)
		elif key < PART_SPAN:
			_pier(batch, key - PART_PIER)
		else:
			_span(batch, key - PART_SPAN)
		batch.flush(p.holder)


		for c in p.holder.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).layers |= ExplosionFX.DECAL_LAYER
	_body = null
	_boxes = []




func _drop_part(p: Part) -> void :
	if p.holder != null and is_instance_valid(p.holder):
		p.holder.get_parent().remove_child(p.holder)
		p.holder.queue_free()
	p.holder = null
	if p.body != null and is_instance_valid(p.body):
		p.body.get_parent().remove_child(p.body)
		p.body.queue_free()
	p.body = null
	if arena != null:
		for b in p.boxes:
			arena.remove_box(int(b.id))
	p.boxes.clear()



func deck_shapes() -> int:
	var n: = 0
	if _bodies != null and is_instance_valid(_bodies):
		for b in _bodies.get_children():
			n += b.get_child_count()
	return n





func _abutments(batch: BoxBatch) -> void :
	var stone: = _stone()
	var road: = _road()
	for s: float in [-1.0, 1.0]:
		var x0: = s * half_len
		var xc: = s * (half_len + ABUT_LEN * 0.5)


		var foot: = -1.4
		_box(batch, stone, xc, (foot + deck_y - 0.06) * 0.5, 0.0, 
			Vector3(ABUT_LEN, deck_y - 0.06 - foot, deck_w), 0.06)
		_box(batch, road, xc, deck_y - 0.03, 0.0, 
			Vector3(ABUT_LEN + 0.04, 0.06, deck_w - 0.04), 0.0, false)
		if kind == Kind.ARCH:
			for w: float in [-1.0, 1.0]:
				var z: = w * (LANE_W * 0.5 + PARAPET_W * 0.5)

				_box(batch, stone, x0 + s * (PILLAR_W * 0.5 - 0.1), 
					deck_y + PILLAR_H * 0.5, z, 
					Vector3(PILLAR_W, PILLAR_H, PILLAR_W), 0.05, true, true)
				_box(batch, stone, x0 + s * (PILLAR_W * 0.5 - 0.1), 
					deck_y + PILLAR_H + 0.08, z, 
					Vector3(PILLAR_W + 0.16, 0.16, PILLAR_W + 0.16), 0.03, false)

				_box(batch, stone, xc + s * 0.25, deck_y + PARAPET_H * 0.5, z, 
					Vector3(ABUT_LEN - 0.5, PARAPET_H, PARAPET_W), 0.03, true, true)



				for k in 3:
					var h: = lerpf(deck_y + 0.22, -0.05, float(k) / 2.0)
					_box(batch, stone, x0 + s * 0.35, (h - 2.4) * 0.5, 
						w * (deck_w * 0.5 + 0.55 + float(k) * 1.0), 
						Vector3(0.7, h + 2.4, 1.04), 0.05, false)
		else:
			for w: float in [-1.0, 1.0]:
				var z: = w * (LANE_W * 0.5 + KERB_W * 0.5)
				_box(batch, stone, xc, deck_y + KERB_H * 0.5, z, 
					Vector3(ABUT_LEN, KERB_H, KERB_W), 0.03, false)

				var lone: = s < 0.0 or not _rail_stands(spans - 1, 0 if w < 0.0 else 1, SEGS - 1)
				_railing(batch, xc, ABUT_LEN, z, 1.0, 900 + int(s) * 7 + int(w) * 3, lone)





func _pier(batch: BoxBatch, k: int) -> void :
	var stone: = _stone()
	var x: = - half_len + float(k + 1) * span_len
	var c: = origin + ax * x
	var bed: = _ground_under(Vector2(c.x, c.z)) - 0.35
	var hp: float = pier_hp[k]
	var pw: = ARCH_PIER if kind == Kind.ARCH else BEAM_PIER
	var pl: = deck_w + (0.3 if kind == Kind.ARCH else 0.5)
	if hp <= 0.0:

		var sh: = maxf((WaterNet.WATER_Y - bed) * 0.55, 0.6)
		_box(batch, stone, x, bed + sh * 0.5, 0.0, 
			Vector3(pw * 1.15, sh, pl * 0.8), 0.1, true)
		for j in 4:
			var o: = Vector2(_hash(k * 71 + j) - 0.5, _hash(k * 37 + j * 5) - 0.5)
			_box(batch, stone, x + o.x * pw * 2.2, bed + sh + 0.1, o.y * pl, 
				Vector3(0.9, 0.7, 1.1), 0.12, false, false, 
				Basis(Vector3(0.3, 1.0, 0.2).normalized(), _hash(k * 13 + j) * 3.0))
		return
	var top: = spring_y


	if top - bed < 0.15:
		return






	var foot_top: = WaterNet.WATER_Y + 0.6
	var footed: = kind == Kind.BEAM and foot_top - bed > 0.15
	var from: = bed
	if footed and not FaceFix.old:
		from = maxf(bed, foot_top - 0.1)
	if not footed or FaceFix.old or top > foot_top + 0.01:
		_box(batch, stone, x, (from + top) * 0.5, 0.0, Vector3(pw, top - from, pl), 0.08)
	if kind == Kind.ARCH:




		var nose_top: = WaterNet.WATER_Y + 0.85
		for w: float in [-1.0, 1.0]:
			var steps: = 5
			for j in steps:
				var f: = float(j) / float(steps)
				var wd: float = pw * (1.0 - f * 0.82)
				var off: = pl * 0.5 + CUTWATER * (f + 0.5) / float(steps)
				var nt: = nose_top - (0.0 if FaceFix.old else float(j) * NOSE_FALL)
				_box(batch, stone, x, (bed + nt) * 0.5, w * off, 
					Vector3(wd, nt - bed, CUTWATER / float(steps) + 0.04), 0.05)
	else:

		if footed:
			_box(batch, stone, x, (bed + foot_top) * 0.5, 0.0, 
				Vector3(pw + 0.35, foot_top - bed, pl + 0.3), 0.08)
		_box(batch, stone, x, top + 0.12, 0.0, Vector3(pw + 0.3, 0.24, pl + 0.2), 0.04)
	if hp < 0.55:

		for j in 3:
			var o: = _hash(k * 19 + j * 11) - 0.5
			_box(batch, stone, x + o * pw, bed + 0.2, (o * 1.3) * pl * 0.5, 
				Vector3(0.7, 0.5, 0.9), 0.12, false, false, 
				Basis(Vector3.UP, _hash(k + j * 3) * 3.0))




func _span(batch: BoxBatch, i: int) -> void :
	if bool(span_state[i].down):
		_fallen(batch, i)
		return
	var stone: = _stone()
	var s0: = - half_len + float(i) * span_len
	var mid: = s0 + span_len * 0.5
	var row_len: = span_len / float(ROWS)
	var cw: = LANE_W / float(COLS)

	_arch_ring(batch, stone, i, mid)



	var whole: = PackedByteArray()
	whole.resize(COLS)
	for r in ROWS:
		var x0: = s0 + float(r) * row_len
		for c in COLS:
			var hp: float = chunk_hp[i][r * COLS + c]
			whole[c] = 1 if hp > 0.0 else 0
			if hp <= 0.0:
				var zr: = column_z(c)
				_broken_hole(batch, i, r, c, x0, row_len, (zr.x + zr.y) * 0.5, zr.y - zr.x)
			elif hp < 0.6:

				_scarred(batch, i, r, c, x0, row_len, - LANE_W * 0.5 + float(c) * cw, cw, hp)
		_row(batch, i, r, whole)



	var seg_len: = span_len / float(SEGS)
	for side in 2:
		var w: = -1.0 if side == 0 else 1.0
		var col: = 0 if side == 0 else COLS - 1
		for g in SEGS:
			var hp: float = rail_hp[i][side * SEGS + g]
			var xg: = s0 + (float(g) + 0.5) * seg_len
			if _chunk_gone(i, _seg_row(g), col):
				continue
			if kind == Kind.ARCH:
				var z: = w * (LANE_W * 0.5 + PARAPET_W * 0.5)
				if hp > 0.0:
					_box(batch, stone, xg, deck_y + PARAPET_H * 0.5, z, 
						Vector3(seg_len - 0.02, PARAPET_H, PARAPET_W), 0.03, true, true)
					_box(batch, stone, xg, deck_y + PARAPET_H + 0.06, z, 
						Vector3(seg_len, 0.12, PARAPET_W + 0.14), 0.02, false)
				else:
					_rubble_row(batch, stone, xg, seg_len, z, i * 31 + side * 7 + g)
			else:
				var z: = w * (LANE_W * 0.5 + KERB_W * 0.5)
				_box(batch, stone, xg, deck_y + KERB_H * 0.5, z, 
					Vector3(seg_len - 0.02, KERB_H, KERB_W), 0.02, false)
				var lone: = not (_rail_stands(i, side, g - 1) if g > 0
					else _rail_stands(i - 1, side, SEGS - 1))
				_railing(batch, xg, seg_len, z, hp, i * 31 + side * 7 + g, lone)


	if kind == Kind.ARCH and i > 0:
		for side in 2:
			var w: = -1.0 if side == 0 else 1.0
			if _chunk_gone(i, 0, 0 if side == 0 else COLS - 1):
				continue
			var z: = w * (LANE_W * 0.5 + PARAPET_W * 0.5)
			_box(batch, stone, s0, deck_y + PILLAR_H * 0.5 - 0.1, z, 
				Vector3(PILLAR_W * 0.8, PILLAR_H - 0.2, PILLAR_W), 0.05, true, true)
			_box(batch, stone, s0, deck_y + PILLAR_H - 0.02, z, 
				Vector3(PILLAR_W * 0.8 + 0.14, 0.14, PILLAR_W + 0.14), 0.03, false)





func _rail_stands(i: int, side: int, g: int) -> bool:
	if i < 0 or i >= spans:
		return true
	if bool(span_state[i].down) or _chunk_gone(i, _seg_row(g), 0 if side == 0 else COLS - 1):
		return false
	return rail_hp[i][side * SEGS + g] > 0.0



func _seg_row(g: int) -> int:
	return clampi(int(floor((float(g) + 0.5) / float(SEGS) * float(ROWS))), 0, ROWS - 1)







func _row(batch: BoxBatch, i: int, r: int, whole: PackedByteArray) -> void :
	var stone: = _stone()
	var road: = _road()
	var s0: = - half_len + float(i) * span_len
	var mid: = s0 + span_len * 0.5
	var row_len: = span_len / float(ROWS)
	var x0: = s0 + float(r) * row_len
	var xc: = x0 + row_len * 0.5
	var soffit: = _soffit()
	var cw: = LANE_W / float(COLS)
	var c: = 0
	while c < COLS:
		if whole[c] == 0:
			c += 1
			continue
		var c1: = c
		while c1 + 1 < COLS and whole[c1 + 1] != 0:
			c1 += 1
		var za: = column_z(c).x
		var zb: = column_z(c1).y
		var zc: = (za + zb) * 0.5
		var wz: = zb - za
		_fill(batch, stone, i, mid, x0, row_len, zc, wz, soffit)
		_box(batch, stone, xc, soffit + (deck_y - 0.06 - soffit) * 0.5, zc, 
			Vector3(row_len + 0.02, deck_y - 0.06 - soffit, wz), 0.0, false)


		var la: = - LANE_W * 0.5 + float(c) * cw
		var lb: = - LANE_W * 0.5 + float(c1 + 1) * cw
		_box(batch, road, xc, deck_y - 0.03, (la + lb) * 0.5, 
			Vector3(row_len + 0.02, 0.06, lb - la + 0.01), 0.0, false)
		_collide(xc, soffit + (deck_y - soffit) * 0.5, zc, 
			Vector3(row_len, deck_y - soffit, wz))
		c = c1 + 1




func _soffit() -> float:
	return deck_y - (0.3 if kind == Kind.ARCH else BEAM_SLAB)




func column_z(c: int) -> Vector2:
	var cw: = LANE_W / float(COLS)
	var z0: = - LANE_W * 0.5 + float(c) * cw
	var z1: = z0 + cw
	var edge: = (deck_w - LANE_W) * 0.5
	if c == 0:
		z0 -= edge
	if c == COLS - 1:
		z1 += edge
	return Vector2(z0, z1)


func _chunk_gone(i: int, r: int, c: int) -> bool:
	return chunk_hp[i][clampi(r, 0, ROWS - 1) * COLS + c] <= 0.0






func ring_count() -> int:
	var n: = maxi(7, int(round(arch_span * 1.6)))
	return n + 1 if n % 2 == 0 else n


func ring_t() -> float:
	return RING_T if kind == Kind.ARCH else BEAM_RING


func ring_stone(i: int, k: int) -> Vector4:
	var a2: = arch_span * 0.5
	var t_max: = asin(clampf(a2 / arch_r, 0.0, 1.0))
	var n: = ring_count()
	var rc: = arch_r + ring_t() * 0.5
	var mid: = - half_len + float(i) * span_len + span_len * 0.5
	var f: = (float(k) + 0.5) / float(n) * 2.0 - 1.0
	var ang: = f * t_max
	return Vector4(mid + sin(ang) * rc, arch_cy + cos(ang) * rc, ang, 
		rc * (2.0 * t_max / float(n)) + 0.04)



func ring_row(i: int, k: int) -> int:
	var s0: = - half_len + float(i) * span_len
	return clampi(int(floor((ring_stone(i, k).x - s0) / span_len * float(ROWS))), 0, 
		ROWS - 1)






func ring_lost(i: int, k: int, c: int, mask: = PackedByteArray()) -> bool:
	var j: = ring_row(i, k) * COLS + c
	if mask.is_empty():
		if chunk_hp[i][j] > 0.0:
			return false
	elif mask[j] != 0:
		return false
	return _hash(i * 313 + k * 29 + c * 7) < RING_FALLS




func _intrados(i: int, x: float) -> float:
	var mid: = - half_len + float(i) * span_len + span_len * 0.5
	var dx: = x - mid
	if absf(dx) >= arch_span * 0.5:
		return spring_y
	return arch_cy + sqrt(maxf(arch_r * arch_r - dx * dx, 0.0))








func _arch_ring(batch: BoxBatch, mat: Material, i: int, _mid: float, 
		x_lo: = - INF, x_hi: = INF, mask: = PackedByteArray()) -> void :
	var n: = ring_count()
	var ring: = ring_t()
	var lost: = PackedByteArray()
	lost.resize(COLS)
	for k in n:
		var st: = ring_stone(i, k)
		if st.x < x_lo or st.x >= x_hi:
			continue
		var any: = false
		for c in COLS:
			lost[c] = 1 if ring_lost(i, k, c, mask) else 0
			any = any or lost[c] != 0
		var tilt: = Basis(Vector3(0.0, 0.0, 1.0), - st.z)
		if not any:
			_box(batch, mat, st.x, st.y, 0.0, Vector3(st.w, ring, deck_w - 0.02), 
				0.035, true, false, tilt)
			continue
		for c in COLS:
			if lost[c] != 0:
				continue
			var zr: = column_z(c)
			_box(batch, mat, st.x, st.y, (zr.x + zr.y) * 0.5, 
				Vector3(st.w, ring, zr.y - zr.x - 0.03), 0.0, true, false, tilt)




func _fill(batch: BoxBatch, mat: Material, i: int, mid: float, x0: float, 
		row_len: float, zc: float, wz: float, soffit: float) -> void :
	var a2: = arch_span * 0.5
	var ring: = ring_t()
	var n: = maxi(2, int(round(row_len * 1.4)))
	var step: = row_len / float(n)
	for k in n:
		var x: = x0 + (float(k) + 0.5) * step
		var dx: = x - mid
		var bottom: = spring_y
		if absf(dx) < a2:
			var e: = arch_r + ring
			bottom = arch_cy + sqrt(maxf(e * e - dx * dx, 0.0))
		else:
			bottom = spring_y - 0.4
		if soffit - bottom < 0.05:
			continue
		_box(batch, mat, x, (bottom + soffit) * 0.5, zc, 
			Vector3(step + 0.02, soffit - bottom, wz), 0.0, false)







func _broken_hole(batch: BoxBatch, i: int, r: int, c: int, x0: float, 
		row_len: float, zc: float, wz: float) -> void :
	var stone: = _stone()
	var key: = i * 997 + r * 37 + c * 5
	var s0: = - half_len + float(i) * span_len
	var mid: = s0 + span_len * 0.5
	var ring: = ring_t()
	var n: = ring_count()
	for j in 3:
		var hx: = _hash(key + j * 13)
		var hz: = _hash(key + j * 7 + 1)
		var x: = x0 + row_len * (0.15 + hx * 0.7)
		var z: = zc + (hz - 0.5) * wz * 0.7
		var dx: = x - mid
		if absf(dx) < arch_span * 0.5:

			var a: = asin(clampf(dx / (arch_r + ring * 0.5), -1.0, 1.0))
			var t_max: = asin(clampf(arch_span * 0.5 / arch_r, 0.0, 1.0))
			var k: = clampi(int(floor((a / maxf(t_max, 0.001) + 1.0) * 0.5 * float(n))), 0, n - 1)
			if ring_lost(i, k, c):
				continue
		var y: = spring_y + 0.2
		if absf(dx) < arch_span * 0.5:
			var e: = arch_r + ring
			y = arch_cy + sqrt(maxf(e * e - dx * dx, 0.0)) + 0.15
		_box(batch, stone, x, y, z, Vector3(0.5 + hx * 0.5, 0.36, 0.45 + hz * 0.5), 
			0.0, false, false, 
			Basis(Vector3(hz - 0.5, 1.0, hx - 0.5).normalized(), hx * 2.6))

	var soffit: = _soffit()
	var x1: = x0 + row_len
	var za: = zc - wz * 0.5
	var zb: = zc + wz * 0.5
	for side in 4:
		var nr: = r + (-1 if side == 0 else (1 if side == 1 else 0))
		var nc: = c + (-1 if side == 2 else (1 if side == 3 else 0))
		if nc < 0 or nc >= COLS:
			continue
		if nr >= 0 and nr < ROWS and chunk_hp[i][nr * COLS + nc] <= 0.0:
			continue
		_torn_edge(batch, key * 7 + side * 131, side, x0, x1, za, zb, soffit)

	var c3: = origin + ax * (x0 + row_len * 0.5) + sd * zc
	var floor_y: = _ground_under(Vector2(c3.x, c3.z))
	for j in 4:
		var hx: = _hash(key + 91 + j)
		var hz: = _hash(key + 57 + j * 3)
		var s: = Vector3(0.6 + hx * 0.6, 0.45 + hz * 0.3, 0.55 + hz * 0.5)
		_box(batch, stone, x0 + row_len * (0.2 + 0.6 * hx), floor_y + s.y * 0.45, 
			zc + (hz - 0.5) * wz * 0.9, s, 0.0, false, false, 
			Basis(Vector3(0.4, 1.0, 0.1).normalized(), hx * 3.0))






func _torn_edge(batch: BoxBatch, key: int, side: int, x0: float, x1: float, 
		za: float, zb: float, soffit: float) -> void :
	var stone: = _stone()
	var along_x: = side >= 2
	var at: = 0.0
	var lo: = 0.0
	var hi: = 0.0
	var inward: = 1.0
	if along_x:
		at = za if side == 2 else zb
		inward = 1.0 if side == 2 else -1.0
		lo = x0
		hi = x1
	else:
		at = x0 if side == 0 else x1
		inward = 1.0 if side == 0 else -1.0
		lo = za
		hi = zb
	var depth: = deck_y - soffit



	for j in 2:
		var h: = _hash(key + j * 17)
		var u: = lerpf(lo, hi, 0.22 + 0.56 * (float(j) + h * 0.8) / 2.0)
		var w: = (hi - lo) * (0.18 + h * 0.16)
		var tip: = (0.3 + h * 0.3) if j == 0 else (0.85 + h * 0.5)
		var out: = (0.16 + h * 0.12) if j == 0 else (0.06 + h * 0.06)
		var y: = soffit + depth * 0.5 - (0.05 if j == 0 else 0.14) - h * 0.1
		if along_x:
			_box(batch, stone, u, y, at + inward * out, Vector3(w, depth, 0.3), 
				0.0, false, false, Basis(Vector3(1.0, 0.0, 0.0), - inward * tip))
		else:
			_box(batch, stone, at + inward * out, y, u, Vector3(0.3, depth, w), 
				0.0, false, false, Basis(Vector3(0.0, 0.0, 1.0), - inward * tip))
	if kind != Kind.BEAM:
		return


	var iron: = StructureMat.mat("bridge_iron")
	var bars: = 3 + int(_hash(key + 5) * 2.99)
	for j in bars:
		var h: = _hash(key + 40 + j * 11)
		var u: = lerpf(lo, hi, (float(j) + 0.3 + h * 0.4) / float(bars))
		var length: = 0.45 + h * 0.6
		var bend: = 0.55 + _hash(key + 70 + j) * 0.75
		var y: = deck_y - 0.12 - _hash(key + 90 + j) * 0.18
		var reach: = sin(bend) * length * 0.5
		var drop: = cos(bend) * length * 0.5
		if along_x:
			_box(batch, iron, u, y - drop, at + inward * (0.02 + reach), 
				Vector3(0.035, length, 0.035), 0.0, false, false, 
				Basis(Vector3(1.0, 0.0, 0.0), inward * bend))
		else:
			_box(batch, iron, at + inward * (0.02 + reach), y - drop, u, 
				Vector3(0.035, length, 0.035), 0.0, false, false, 
				Basis(Vector3(0.0, 0.0, 1.0), inward * bend))




func _scarred(batch: BoxBatch, i: int, r: int, c: int, x0: float, row_len: float, 
		z0: float, cw: float, hp: float) -> void :
	var key: = i * 613 + r * 41 + c * 9
	var stone: = _stone()
	for j in (2 if hp < 0.3 else 1):
		var hx: = _hash(key + j * 17)
		var hz: = _hash(key + j * 23 + 3)
		_box(batch, stone, x0 + row_len * (0.2 + 0.6 * hx), deck_y + 0.03, 
			z0 + cw * (0.2 + 0.6 * hz), Vector3(0.5, 0.12, 0.4), 0.0, false, false, 
			Basis(Vector3.UP, hx * 3.0) * Basis(Vector3.RIGHT, (hz - 0.5) * 0.5))




func _rubble_row(batch: BoxBatch, mat: Material, xg: float, seg_len: float, 
		z: float, key: int) -> void :
	for j in 3:
		var h: = _hash(key * 7 + j)
		_box(batch, mat, xg + (float(j) - 1.0) * seg_len * 0.3, deck_y + 0.18, z, 
			Vector3(0.5 + h * 0.4, 0.32 + h * 0.2, PARAPET_W * 0.9), 0.0, false, 
			false, Basis(Vector3.UP, h * 1.4))








func _railing(batch: BoxBatch, xc: float, run: float, z: float, hp: float, 
		key: int, first: = true) -> void :
	var iron: = StructureMat.mat("bridge_iron")
	if hp <= 0.0:
		for j in 2:
			var h: = _hash(key * 13 + j)
			_box(batch, iron, xc + (h - 0.5) * run * 0.8, deck_y + KERB_H + 0.25, z, 
				Vector3(0.09, 0.5, 0.09), 0.0, false, false, 
				Basis(Vector3(1.0, 0.0, 0.3).normalized(), 0.6 + h))
		return
	var posts: = maxi(2, int(round(run / 1.9)))
	var y0: = deck_y + KERB_H
	for j in range(0 if first or FaceFix.old else 1, posts + 1):
		var x: = xc - run * 0.5 + run * float(j) / float(posts)
		if hp < 0.6 and _hash(key * 29 + j) > hp + 0.2:
			continue
		_box(batch, iron, x, y0 + RAIL_H * 0.5, z, Vector3(0.11, RAIL_H, 0.11), 0.0, false)
	var bend: = Basis.IDENTITY if hp >= 0.6 else Basis(Vector3.UP, (_hash(key) - 0.5) * 0.25)
	_box(batch, iron, xc, y0 + RAIL_H, z, Vector3(run, 0.08, 0.1), 0.0, false, 
		false, bend)
	_box(batch, iron, xc, y0 + RAIL_H * 0.52, z, Vector3(run, 0.05, 0.06), 0.0, 
		false, false, bend)







func _fallen(batch: BoxBatch, i: int) -> void :
	if kind == Kind.BEAM:
		if _falling.has(i):
			return
		for piece in fall_pieces(i):
			var was: = _xf
			_xf = pose_xf(piece, float(piece.end))
			draw_fall_piece(batch, i, piece)
			_xf = was
		_beam_rubble(batch, i)
		return
	var stone: = _stone()
	var s0: = - half_len + float(i) * span_len
	var a2: = arch_span * 0.5
	var t_max: = asin(clampf(a2 / arch_r, 0.0, 1.0))
	var ring: = ring_t()
	var rc: = arch_r + ring * 0.5



	for e in 2:
		var sgn: = -1.0 if e == 0 else 1.0
		for c in COLS:
			var zr: = column_z(c)
			var keep: = 1 + int(_hash(i * 89 + e * 31 + c * 7) * 2.99)
			for k in keep:
				var f: = 1.0 - (float(k) + 0.5) / 3.0 * 0.34
				var ang: = sgn * f * t_max
				var x: = s0 + span_len * 0.5 + sin(ang) * rc
				var y: = arch_cy + cos(ang) * rc
				var lean: = (_hash(i * 41 + e * 13 + c * 5 + k) - 0.5) * 0.18
				_box(batch, stone, x, y - float(k) * 0.03, (zr.x + zr.y) * 0.5, 
					Vector3(rc * (2.0 * t_max / 9.0) + 0.05, ring, zr.y - zr.x - 0.06), 
					0.0, false, false, Basis(Vector3(0.0, 0.0, 1.0), - ang + lean))
	if _falling.has(i):
		return
	for k in 16:
		var f: = (float(k) + 0.5) / 16.0
		var t: = s0 + span_len * (0.08 + 0.84 * f)
		var lean: = Basis(Vector3(0.0, 0.0, 1.0), (_hash(i * 53 + k) - 0.5) * 1.7)\
		* Basis(Vector3.RIGHT, (_hash(i * 97 + k) - 0.5) * 0.8)
		var o: = (_hash(i * 41 + k) - 0.5) * LANE_W * 0.8
		var p: = origin + ax * t + sd * o
		var bed: = _ground_under(Vector2(p.x, p.z))
		var s: = Vector3(span_len * (0.1 + 0.08 * _hash(i * 7 + k)), 0.5 + 0.4 * _hash(i * 5 + k), 
			LANE_W * (0.12 + 0.12 * _hash(i * 3 + k)))
		_box(batch, stone, t, bed + s.y * 0.42 + _hash(i * 11 + k) * 0.25, o, s, 0.06, 
			false, false, lean)

	for k in 4:
		var h: = _hash(i * 67 + k * 5)
		var t: = s0 + span_len * (0.3 + 0.4 * h)
		var o: = (_hash(i * 29 + k) - 0.5) * LANE_W * 0.55
		var p: = origin + ax * t + sd * o
		var bed: = _ground_under(Vector2(p.x, p.z))
		var top: = WaterNet.WATER_Y + 0.12 + 0.36 * _hash(i * 13 + k)
		var hgt: = clampf(top - bed, 0.6, 2.6)
		_box(batch, stone, t, bed + hgt * 0.5 - 0.1, o, 
			Vector3(1.0 + 0.7 * h, hgt, 1.1 + 0.6 * _hash(i * 3 + k * 7)), 0.08, false, false, 
			Basis(Vector3(0.2, 1.0, 0.3).normalized(), h * 3.0)
				* Basis(Vector3.RIGHT, (h - 0.5) * 0.4))




func _beam_rubble(batch: BoxBatch, i: int) -> void :
	var stone: = _stone()
	var s0: = - half_len + float(i) * span_len
	for k in 7:
		var h: = _hash(i * 71 + k * 13)
		var t: = s0 + span_len * (0.38 + 0.24 * h)
		var o: = (_hash(i * 37 + k) - 0.5) * LANE_W * 0.9
		var p: = origin + ax * t + sd * o
		var bed: = _ground_under(Vector2(p.x, p.z))
		var s: = Vector3(0.6 + h * 0.7, 0.35 + 0.25 * _hash(i * 9 + k), 0.5 + 0.6 * _hash(i * 5 + k))
		_box(batch, stone, t, bed + s.y * 0.45, o, s, 0.05, false, false, 
			Basis(Vector3(0.3, 1.0, 0.2).normalized(), h * 3.0))
















func fall_pieces(i: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if kind != Kind.BEAM:
		return out
	var s0: = - half_len + float(i) * span_len
	var s1: = s0 + span_len
	var left: = i == 0 or pier_hp[i - 1] > 0.0
	var right: = i == spans - 1 or pier_hp[i] > 0.0
	if left and right:
		var half: = ROWS / 2
		out.append(_hinged(i, 0, half, s0, 1.0))
		out.append(_hinged(i, half, ROWS, s1, -1.0))
	elif left:
		out.append(_hinged(i, 0, ROWS, s0, 1.0))
	elif right:
		out.append(_hinged(i, 0, ROWS, s1, -1.0))
	else:
		var mid: = origin + ax * (s0 + span_len * 0.5)
		var bed: = _ground_under(Vector2(mid.x, mid.z))
		out.append({"r0": 0, "r1": ROWS, "flat": true, 
			"hinge": mid + Vector3(0.0, deck_y, 0.0), "axis": ax, "len": span_len, 
			"drop": maxf(spring_y - bed, 0.3), "tilt": (_hash(i * 19) - 0.5) * 0.16, 
			"end": 1.0, "wet": clampf((spring_y - WaterNet.WATER_Y)
				/ maxf(spring_y - bed, 0.3), 0.0, 1.0), 
			"free": mid + Vector3(0.0, deck_y, 0.0)})
	return out


func _hinged(i: int, r0: int, r1: int, at_x: float, dir: float) -> Dictionary:
	var row_len: = span_len / float(ROWS)
	var s0: = - half_len + float(i) * span_len
	var far_x: = s0 + float(r1 if dir > 0.0 else r0) * row_len
	var length: = maxf(absf(far_x - at_x), 0.5)
	var hinge: = origin + ax * at_x + Vector3(0.0, deck_y, 0.0)
	var axis: = Vector3.UP.cross(ax * dir).normalized()
	var free: = origin + ax * far_x + Vector3(0.0, deck_y, 0.0)
	var bed: = _ground_under(Vector2(free.x, free.z))


	for k in pier_hp.size():
		var px: = - half_len + float(k + 1) * span_len
		if pier_hp[k] <= 0.0 and absf(px - far_x) < 0.5:
			var at: = origin + ax * px
			var foot: = _ground_under(Vector2(at.x, at.z)) - 0.35
			bed = maxf(bed, foot + maxf((WaterNet.WATER_Y - foot) * 0.55, 0.6))


	var foot: = deck_y - _intrados(i, far_x - dir * 0.3)
	var reach: = sqrt(length * length + foot * foot)
	var phi: = atan2(foot, length)
	var end: = asin(clampf((deck_y - bed) / reach, 0.0, 0.98)) - phi
	var wet: = asin(clampf((deck_y - WaterNet.WATER_Y) / reach, 0.0, 0.98)) - phi
	end = clampf(end, 0.08, 1.2)
	return {"r0": r0, "r1": r1, "flat": false, "hinge": hinge, "axis": axis, 
		"len": length, "end": end, "wet": clampf(wet, 0.02, end), "drop": 0.0, 
		"tilt": 0.0, "free": free}




func pose_xf(piece: Dictionary, a: float) -> Transform3D:
	var h: Vector3 = piece.hinge
	if bool(piece.flat):
		var roll: = Basis(piece.axis as Vector3, float(piece.tilt) * a)
		return Transform3D(roll, h - roll * h + Vector3(0.0, - float(piece.drop) * a, 0.0))
	var b: = Basis(piece.axis as Vector3, a)
	return Transform3D(b, h - b * h)






func draw_fall_piece(batch: BoxBatch, i: int, piece: Dictionary) -> void :
	var was: = _proxy
	_proxy = true
	var stone: = _stone()
	var mask: PackedByteArray = fallen_mask[i]
	var s0: = - half_len + float(i) * span_len
	var mid: = s0 + span_len * 0.5
	var row_len: = span_len / float(ROWS)
	var r0: int = piece.r0
	var r1: int = piece.r1
	_arch_ring(batch, stone, i, mid, s0 + float(r0) * row_len, s0 + float(r1) * row_len, 
		mask)
	var whole: = PackedByteArray()
	whole.resize(COLS)
	for r in range(r0, r1):
		for c in COLS:
			whole[c] = mask[r * COLS + c]
		_row(batch, i, r, whole)
		var xc: = s0 + (float(r) + 0.5) * row_len
		for side in 2:
			var col: = 0 if side == 0 else COLS - 1
			if whole[col] == 0:
				continue
			var z: = (-1.0 if side == 0 else 1.0) * (LANE_W * 0.5 + KERB_W * 0.5)
			_box(batch, stone, xc, deck_y + KERB_H * 0.5, z, 
				Vector3(row_len - 0.02, KERB_H, KERB_W), 0.02, false)
			_railing(batch, xc, row_len, z, 0.35, i * 53 + r * 7 + side, 
				r == r0 or mask[(r - 1) * COLS + col] == 0)
	_proxy = was





func landed(i: int) -> void :
	if not _falling.has(i):
		return
	_falling.erase(i)
	var keep_body: = _body
	var keep_boxes: = _boxes
	var keys: Array[int] = [PART_SPAN + i]
	_redraw(keys)
	_body = keep_body
	_boxes = keep_boxes





func _ramps() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()

	var vc: = PackedVector3Array()
	var nc: = PackedVector3Array()
	var clc: = PackedColorArray()





	var lift: = 0.0 if FaceFix.old else FOOT_LIFT
	for s: float in [-1.0, 1.0]:
		var prev: Array = []
		var prev_seen: Array = []
		var steps: = 6
		for k in range(-1, steps + 1):
			var f: = maxf(float(k) / float(steps), 0.0)
			var t: = deck_end() + ramp_len * f - (RAMP_TUCK if k < 0 else 0.0)
			var y: = deck_y * (1.0 - f) + 0.005
			var top: = LANE_W * 0.5 + 0.35
			var foot: = top + y * 3.0 + 0.3
			var ring: Array = []
			var seen: Array = []
			for q: Vector2 in [Vector2( - foot, 0.0), Vector2( - top, y), 
					Vector2(top, y), Vector2(foot, 0.0)]:
				var p: = origin + ax * (s * t) + sd * q.x
				ring.append(Vector3(p.x, q.y, p.z))
				seen.append(Vector3(p.x, maxf(q.y, lift), p.z))
			if not prev.is_empty():
				for c in range(ring.size() - 1):
					_quad(vc, nc, clc, prev[c], prev[c + 1], ring[c + 1], ring[c])


					if not (lip_on and k == 0 and c == 1):
						_quad(v, n, cl, prev_seen[c], prev_seen[c + 1], seen[c + 1], seen[c])
			prev = ring
			prev_seen = seen
	if v.is_empty():
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_earth = MeshInstance3D.new()
	_earth.name = "Approaches"
	_earth.mesh = mesh


	_earth.material_override = _road()
	_earth.layers |= ExplosionFX.DECAL_LAYER
	add_child(_earth)

	var shape: = ConcavePolygonShape3D.new()
	shape.set_faces(vc)
	_earth_body = StaticBody3D.new()
	_earth_body.name = "ApproachBody"
	_earth_body.collision_layer = 1
	_earth_body.collision_mask = 0
	var cs: = CollisionShape3D.new()
	cs.shape = shape
	_earth_body.add_child(cs)
	add_child(_earth_body)




func set_ground_material(mat: Material, lip: Material = null) -> void :
	if mat != null and _earth != null and is_instance_valid(_earth):
		_earth.material_override = mat
	if lip != null and lip_on:
		_lip(lip)


		var ra: Variant = road_ruts(mat as ShaderMaterial)
		if ra != null:
			(_road() as ShaderMaterial).set_shader_parameter("spill_gauge", 2.0 * float(ra))





static func road_ruts(ground: ShaderMaterial) -> Variant:
	if ground == null or ground.shader == null:
		return null
	var ra: Variant = ground.get_shader_parameter("rut_at")
	if ra == null:
		ra = RenderingServer.shader_get_parameter_default(ground.shader.get_rid(), "rut_at")
	if ra == null:
		var m: = RegEx.create_from_string("uniform\\s+float\\s+rut_at\\s*=\\s*([0-9.]+)")\
		.search(ground.shader.code)
		if m != null:
			ra = float(m.get_string(1))
	return ra





func _lip(mat: Material) -> void :
	if _lip_mi != null and is_instance_valid(_lip_mi):
		_lip_mi.material_override = mat
		return
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var w: = LANE_W * 0.5 + 0.1
	var y: = deck_y + LIP_LIFT
	for s: float in [-1.0, 1.0]:
		var cs: Array[Vector2] = [Vector2( - w, 0.0), Vector2(w, 0.0), 
			Vector2(w, LIP_LEN), Vector2( - w, LIP_LEN)]
		var ps: Array[Vector3] = []
		for c: Vector2 in cs:
			var p: = origin + ax * (s * (deck_end() - c.y)) + sd * c.x
			ps.append(Vector3(p.x, y, p.z))

		var fn: = (ps[1] - ps[0]).cross(ps[3] - ps[0])
		var order: Array = [0, 1, 2, 0, 2, 3] if fn.y < 0.0 else [3, 2, 1, 3, 1, 0]
		for i: int in order:
			v.append(ps[i])
			n.append(Vector3.UP)
			uv.append(cs[i])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_lip_mi = MeshInstance3D.new()
	_lip_mi.name = "Lip"
	_lip_mi.mesh = mesh
	_lip_mi.material_override = mat

	_lip_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lip_mi.layers |= ExplosionFX.DECAL_LAYER
	add_child(_lip_mi)





static func lip_shader() -> Shader:
	if _lip_deck == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var at: = code.find("render_mode")
		var semi: = code.find(";", at) if at >= 0 else -1
		var nl: = code.find("\n", semi) if semi >= 0 else -1
		if nl < 0:
			push_error("Bridge: no render_mode line in the deck shader; no lips")
			return null
		_lip_deck = Shader.new()
		_lip_deck.code = code.substr(0, nl + 1) + "#define DECK_LIP\n" + code.substr(nl + 1)
	return _lip_deck






static func lip_material(ground: ShaderMaterial) -> ShaderMaterial:
	if ground == null or not lip_on:
		return null
	var sh: = lip_shader()
	if sh == null:
		return null
	var m: = ground.duplicate() as ShaderMaterial
	m.shader = sh
	m.set_shader_parameter("lip_len", LIP_LEN)


	m.render_priority = -110
	return m


func _quad(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void :
	var fn: = (b - a).cross(d - a)
	if fn.length_squared() < 1e-12:
		return
	fn = fn.normalized()
	var flip: = fn.y < 0.0
	if flip:
		fn = - fn

	var order: Array = [a, b, c, a, c, d] if flip else [d, c, b, d, b, a]
	for p: Vector3 in order:
		v.append(p)
		n.append(fn)
		cl.append(Color(1, 1, 1, 1))




func _ground_under(p: Vector2) -> float:
	if net == null:
		return WaterNet.WATER_Y - 1.5
	return net.ground_y(p)



func _box(batch: BoxBatch, mat: Material, x: float, y: float, z: float, 
		size: Vector3, chamfer: = 0.0, collide: = true, cover: = false, 
		basis: = Basis.IDENTITY) -> void :
	var centre: = origin + ax * x + sd * z + Vector3(0.0, y, 0.0)
	_solid(batch, mat, centre, size, chamfer, collide, cover, basis)


func _collide(x: float, y: float, z: float, size: Vector3) -> void :
	if _body == null or _proxy:
		return
	var centre: = origin + ax * x + sd * z + Vector3(0.0, y, 0.0)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(frame(), centre)
	_body.add_child(cs)




func frame() -> Basis:
	return Basis(Vector3.UP, atan2(ax.x, ax.z) - PI * 0.5)




func _solid(batch: BoxBatch, mat: Material, centre: Vector3, size: Vector3, 
		chamfer: = 0.0, collide: = true, cover: = false, 
		basis: = Basis.IDENTITY) -> void :
	var b: = frame() * basis
	batch.add(_xf * centre, size, mat, _xf.basis * b, true, chamfer)
	if _proxy:
		return
	if collide and _body != null:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.transform = Transform3D(b, centre)
		_body.add_child(cs)
	if cover and arena != null:
		var rec: = {
			"id": arena.boxes.size(), 

			"center": centre - Vector3(0, size.y * 0.5, 0), 
			"size": _aabb(size, b), 
			"high": size.y > Arena.HIGH_AT, 
			"walk": false, 
			"slots": true, 
			"dress": false, 
			"dead": false, 


			"fixed": true, 
			"hp": 1.0, 
			"bridge": true, 
		}
		arena.boxes.append(rec)
		_boxes.append(rec)


func _aabb(size: Vector3, b: Basis) -> Vector3:
	var e: = Vector3(size.x * 0.5, size.y * 0.5, size.z * 0.5)
	return Vector3(
		absf(b.x.x) * e.x + absf(b.y.x) * e.y + absf(b.z.x) * e.z, 
		absf(b.x.y) * e.x + absf(b.y.y) * e.y + absf(b.z.y) * e.z, 
		absf(b.x.z) * e.x + absf(b.y.z) * e.y + absf(b.z.z) * e.z) * 2.0


func _hash(k: int) -> float:
	var h: = (int(k) + _seed * 31) * 374761393 + 668265263
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 65535) / 65535.0








func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if not built or radius <= 0.0 or power <= 0.0:
		return Rect2()
	var l: = local(at)
	if absf(l.y) > deck_w * 0.5 + radius or absf(l.x) > half_len + radius:
		return Rect2()


	var now: = float(SimClock.ms()) * 0.001
	if now - _last_t < HIT_GAP and at.distance_to(_last_at) < 0.5:
		return Rect2()
	_last_t = now
	_last_at = at
	var before: = state_pack()
	var gone: Array[Vector3i] = []


	for k in pier_hp.size():
		if pier_hp[k] <= 0.0:
			continue
		var x: = - half_len + float(k + 1) * span_len
		var c: = origin + ax * x
		var d: = Vector2(at.x - c.x, at.z - c.z).length() - BEAM_PIER * 0.5
		d = Vector2(maxf(d, 0.0), maxf(at.y - deck_y, 0.0)).length()
		var f: = 1.0 - clampf(d, 0.0, radius) / radius
		var got: = power * f * f
		if got < PIER_MIN:
			continue
		pier_hp[k] = _q(pier_hp[k] - minf((got - PIER_MIN + 0.4) * PIER_DMG, HIT_CAP * 0.6))
		pier_state[k].hits = int(pier_state[k].hits) + 1
		if pier_hp[k] <= 0.0:
			pier_state[k].down = true
			for i in [k, k + 1]:
				if i >= 0 and i < spans:
					_collapse(i, gone)

	var row_len: = span_len / float(ROWS)
	var cw: = LANE_W / float(COLS)
	for i in spans:
		if bool(span_state[i].down):
			continue
		var s0: = - half_len + float(i) * span_len
		for r in ROWS:
			for c in COLS:
				var k: = r * COLS + c
				if chunk_hp[i][k] <= 0.0:
					continue
				var cx: = s0 + (float(r) + 0.5) * row_len
				var cz: = - LANE_W * 0.5 + (float(c) + 0.5) * cw
				var dx: = maxf(absf(l.x - cx) - row_len * 0.5, 0.0)
				var dz: = maxf(absf(l.y - cz) - cw * 0.5, 0.0)
				var dy: = maxf(absf(at.y - deck_y) - 0.6, 0.0)
				var d: = Vector3(dx, dy, dz).length()
				if d > radius:
					continue


				var f: = 1.0 - d / radius
				var got: = power * f * f
				if got < HIT_MIN:
					continue
				chunk_hp[i][k] = _q(chunk_hp[i][k] - minf((got - HIT_MIN + 0.35)
					* CHUNK_DMG, HIT_CAP))
				if chunk_hp[i][k] <= 0.0:
					gone.append(Vector3i(i, r, c))

		var seg_len: = span_len / float(SEGS)
		for side in 2:
			var z: = (-1.0 if side == 0 else 1.0) * (LANE_W * 0.5 + 0.3)
			for g in SEGS:
				var k: = side * SEGS + g
				if rail_hp[i][k] <= 0.0:
					continue
				var xg: = s0 + (float(g) + 0.5) * seg_len
				var dx: = maxf(absf(l.x - xg) - seg_len * 0.5, 0.0)
				var d: = Vector3(dx, maxf(absf(at.y - deck_y - 0.5) - 0.6, 0.0), 
					absf(l.y - z)).length()
				if d > radius:
					continue
				var got: = power * (1.0 - d / radius)
				if got < RAIL_MIN:
					continue
				rail_hp[i][k] = _q(rail_hp[i][k] - (got - RAIL_MIN + 0.3) * RAIL_DMG)

		if not bool(span_state[i].down) and _span_share(i) < SPAN_HOLDS:
			_collapse(i, gone)

	var after: = state_pack()
	if after == before:
		return Rect2()
	if log_hits:
		print("[bridge] %s hit: power %.1f radius %.1f at along %.1f off %.1f y %.1f -> %d chunks gone, %.0f%% left, %d/%d spans"
			%[name, power, radius, l.x, l.y, at.y, gone.size(), whole_share() * 100.0, 
				tally().x, tally().y])
	_after_change(before, after, true, at)
	if Net.tells() and arena != null:
		NetWorks.note(game, [NetWorks.Ev.BRIDGE_HIT, arena.bridges.find(self), after, at])
	var lo: = origin + ax * ( - half_len - 2.0)
	var hi: = origin + ax * (half_len + 2.0)
	var r: = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2.ZERO)
	r = r.expand(Vector2(maxf(lo.x, hi.x), maxf(lo.z, hi.z)))
	return r.grow(deck_w)





static func _q(v: float) -> float:
	return roundf(clampf(v, 0.0, 1.0) * 255.0) / 255.0



func _span_share(i: int) -> float:
	var w: = 0
	for v in chunk_hp[i]:
		if v > 0.0:
			w += 1
	return float(w) / float(ROWS * COLS)



func _collapse(i: int, gone: Array[Vector3i]) -> void :
	if bool(span_state[i].down):
		return
	for r in ROWS:
		for c in COLS:
			if chunk_hp[i][r * COLS + c] > 0.0:
				chunk_hp[i][r * COLS + c] = 0.0
				gone.append(Vector3i(i, r, c))
	for g in SEGS * 2:
		rail_hp[i][g] = 0.0
	span_state[i].down = true
	span_state[i].hits = SPAN_HITS
	_dropped += 1









func _after_change(before: PackedByteArray, after: PackedByteArray, traffic: bool, 
		at: = Vector3.INF, quiet: = false) -> void :
	var per: = 1 + ROWS * COLS + SEGS * 2
	var chunks: Array[Vector3i] = []
	var downs: Array[int] = []
	var rails: Array[Vector3i] = []
	var piers: Array[int] = []
	var all_gone: Array[Vector3i] = []
	var animate: = fx_on and not quiet and game != null
	for i in spans:
		var o: = i * per
		var went: = before[o] == 0 and after[o] != 0
		if went:
			downs.append(i)

			var m: = PackedByteArray()
			m.resize(ROWS * COLS)
			for j in ROWS * COLS:
				m[j] = 1 if before[o + 1 + j] > 0 else 0
			fallen_mask[i] = m
			if animate:
				_falling[i] = true
		for j in ROWS * COLS:
			if before[o + 1 + j] > 0 and after[o + 1 + j] == 0:
				all_gone.append(Vector3i(i, j / COLS, j % COLS))
				if not went:
					chunks.append(Vector3i(i, j / COLS, j % COLS))
		if not went:
			for j in SEGS * 2:
				var q: = o + 1 + ROWS * COLS + j
				if before[q] > 0 and after[q] == 0:
					rails.append(Vector3i(i, j / SEGS, j % SEGS))
	for k in pier_hp.size():
		var o: = spans * per + k
		if before[o] > 0 and after[o] == 0:
			piers.append(k)
	_redraw(_changed_parts(before, after))
	if traffic:
		var row_len: = span_len / float(ROWS)
		var cw: = LANE_W / float(COLS)
		for g in all_gone:
			var s0: = - half_len + float(g.x) * span_len
			_take_the_traffic(origin + ax * (s0 + (float(g.y) + 0.5) * row_len)
				+ sd * ( - LANE_W * 0.5 + (float(g.z) + 0.5) * cw), row_len, cw)
	if quiet or game == null:
		return
	if not fx_on:
		_old_fx(all_gone)
		return
	var fx: = BridgeBreakFX.of(self)
	if fx != null:
		fx.hit(self, chunks, rails, piers, downs, at, before)






func _changed_parts(before: PackedByteArray, after: PackedByteArray) -> Array[int]:
	var out: Array[int] = []
	var per: = 1 + ROWS * COLS + SEGS * 2
	var moved: = {}
	for k in pier_hp.size():
		var o: = spans * per + k
		if before[o] != after[o]:
			out.append(PART_PIER + k)
			if (before[o] == 0) != (after[o] == 0):
				moved[k] = true
	for i in spans:
		var o: = i * per
		var changed: = false
		for j in per:
			if before[o + j] != after[o + j]:
				changed = true
				break
		if not changed and after[o] != 0 and kind == Kind.BEAM\
		and (moved.has(i - 1) or moved.has(i)):
			changed = true
		if changed:
			out.append(PART_SPAN + i)
	out.sort()
	return out




func _old_fx(gone: Array[Vector3i]) -> void :
	var fx = game.get("collapse_fx")
	var row_len: = span_len / float(ROWS)
	var cw: = LANE_W / float(COLS)
	var spans_gone: = {}
	for g in gone:
		var s0: = - half_len + float(g.x) * span_len
		var c: = origin + ax * (s0 + (float(g.y) + 0.5) * row_len)\
		+ sd * ( - LANE_W * 0.5 + (float(g.z) + 0.5) * cw)
		if fx != null and is_instance_valid(fx):
			var floor_y: = _ground_under(Vector2(c.x, c.z))
			fx.burst(Rect2(c.x - row_len * 0.5, c.z - cw * 0.5, row_len, cw), 
				deck_y - 0.2, 10, 0.95, _stone(), _rng, 1.6, 1.4, floor_y + 0.2)
		spans_gone[g.x] = c
	if Net.puppet():
		return
	for i in spans_gone.keys():
		game.on_explosion(spans_gone[i] + Vector3(0, deck_y, 0), -1, Vector3.UP, 
			0.85 if bool(span_state[i].down) else 0.5, ExplosionFX.Kind.VEHICLE)




func _take_the_traffic(c: Vector3, row_len: float, cw: float) -> void :
	if game == null or Net.puppet():
		return
	var rad: = maxf(row_len, cw) * 0.6
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		var p: Vector3 = v.global_position
		if Vector2(p.x - c.x, p.z - c.z).length() > rad + 1.0:
			continue
		if absf(p.y - deck_y) > 1.2:
			continue
		v.take_blast(9999.0, p + Vector3(0, 6.0, 0))
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		if Vector2(p.x - c.x, p.z - c.z).length() > rad:
			continue
		if absf(p.y - deck_y) > 1.0:
			continue

		s.take_damage(110.0, null)
		s.knock_back(p + Vector3(0, 3.0, 0), 2.0)






func state_pack() -> PackedByteArray:
	var out: = PackedByteArray()
	for i in spans:
		out.append(1 if bool(span_state[i].down) else 0)
		for v in chunk_hp[i]:
			out.append(int(round(clampf(v, 0.0, 1.0) * 255.0)))
		for v in rail_hp[i]:
			out.append(int(round(clampf(v, 0.0, 1.0) * 255.0)))
	for v in pier_hp:
		out.append(int(round(clampf(v, 0.0, 1.0) * 255.0)))
	return out






func apply_state(pack: PackedByteArray, at: = Vector3.INF, quiet: = false) -> void :
	var want: = spans * (1 + ROWS * COLS + SEGS * 2) + pier_hp.size()
	if pack.size() != want:
		push_warning("[bridge] a state of %d bytes for a crossing of %d" % [pack.size(), want])
		return
	var before: = state_pack()
	var k: = 0
	for i in spans:
		span_state[i].down = pack[k] != 0
		k += 1
		for j in ROWS * COLS:
			chunk_hp[i][j] = float(pack[k]) / 255.0
			k += 1
		for j in SEGS * 2:
			rail_hp[i][j] = float(pack[k]) / 255.0
			k += 1
	for j in pier_hp.size():
		pier_hp[j] = float(pack[k]) / 255.0
		pier_state[j].down = pier_hp[j] <= 0.0
		k += 1
	if pack == before:
		return
	_after_change(before, pack, false, at, quiet)
