class_name Capital
extends RefCounted





































static var on: = false

const WORD: = "THE CAPITAL"




static var offered: bool = not OS.has_feature("template") or UserArgs.args.has("--capital")



const AVENUE_OFF: = 0.3


const AVENUE_BEND: = 0.012

const CROSS_BEND: = 0.014

const FORECOURT: = 40.0

const AXIS_OFF: = 0.05

const PAVE: = 6.0

const GATE_STREET_W: = 9.0

const COMPOUND_LO: = Vector2(-53.0, -31.5)
const COMPOUND_HI: = Vector2(53.0, 72.0)

const FLAG_Z: = 42.0




const SETS: = [
	[Vector2i(1, 0), [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, -1), Vector2i(-1, -1)]], 
	[Vector2i(-1, 0), [Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1)]], 
	[Vector2i(1, 0), [Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, -1), Vector2i(-1, -1)]], 
	[Vector2i(-1, 0), [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(1, -1)]], 
]

const JITTER: = 70.0


const WORKS_IN: = 0.74



static func sync(cfg) -> void :
	on = cfg != null and bool(cfg.get("capital"))



static func asked() -> bool:
	return UserArgs.args.has("--capital")





static func set_of(front) -> Array:
	return SETS[absi(hash(int(front.seed) ^ 829719)) % SETS.size()]




static func town_spots(front) -> Array:
	var s: Array = set_of(front)
	var out: Array = [s[0]]
	out.append_array(s[1])
	return out



static func mark_works(front) -> void :
	var w: Vector2i = set_of(front)[0]
	var mid: = Vector2i(int(front.cols) / 2, int(front.rows) / 2)
	var i: int = front.sector_index(mid.x + w.x, mid.y + w.y)
	if i < 0 or String(front.sectors[i].town) == "":
		return
	front.sectors[i].city = true
	front.sectors[i].industrial = true




static func pull(front) -> void :
	var ci: int = OneMapFront.centre_sector(front)
	if ci < 0:
		return
	var mid: Vector2 = front.sectors[ci].centre
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(int(front.seed) ^ 509089)
	for sc in front.sectors:
		if String(sc.town) == "" or int(sc.i) == ci:
			continue
		if bool(sc.city) and bool(sc.industrial):
			sc.centre = mid + ((sc.centre as Vector2) - mid) * WORKS_IN
		else:
			sc.centre = (sc.centre as Vector2) + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * JITTER








static func lay_city(P: CityPlan, rng: RandomNumberGenerator) -> Array:
	var r: = P.radius

	var ax: = 0
	var qw: = -1.0
	var m_at: = - qw * r * AVENUE_OFF
	var c_at: = rng.randf_range( - AXIS_OFF, AXIS_OFF) * r
	var amp: = r * AVENUE_BEND
	var front_w: = m_at + qw * (CityPlan.AVENUE_W * 0.5 + VillagePlan.STREET_VERGE + CityPlan.SETBACK + amp)
	var gate_w: = front_w + qw * FORECOURT


	var origin_w: = gate_w + qw * COMPOUND_HI.y
	P.parl_at = Vector2(c_at, origin_w)
	P.parl_face = 0
	var c_lo: = Vector2(c_at + COMPOUND_LO.x, origin_w - qw * COMPOUND_HI.y)
	var c_hi: = Vector2(c_at + COMPOUND_HI.x, origin_w - qw * COMPOUND_LO.y)
	P.parl_compound = Rect2(Vector2(minf(c_lo.x, c_hi.x), minf(c_lo.y, c_hi.y)), (c_hi - c_lo).abs())
	var f0: = minf(front_w, gate_w)
	P.parl_forecourt = Rect2(Vector2(c_at + COMPOUND_LO.x, f0), Vector2(COMPOUND_HI.x - COMPOUND_LO.x, FORECOURT))
	P.parl_ground = P.parl_compound.merge(P.parl_forecourt).grow(PAVE)
	P.parl_flag = Vector2(c_at, origin_w - qw * FLAG_Z)
	P.parl_gate = Vector2(c_at, gate_w)
	return [ax, m_at, c_at, qw, amp]




static func lay_forecourt(P: CityPlan, main: VillagePlan.Street, c_at: float, qw: float) -> void :
	var fc: = P.parl_forecourt
	var gs: = P._street(1, c_at, minf(main.at, P.parl_gate.y), maxf(main.at, P.parl_gate.y), GATE_STREET_W, false)
	P._straighten(gs, 0.0)
	gs.closed = [true, true]
	P.village_junctions.append(Vector2(c_at, main.at))
	var hw: = GATE_STREET_W * 0.5 + VillagePlan.STREET_VERGE
	var halves: = [Rect2(fc.position, Vector2(c_at - hw - fc.position.x, fc.size.y)), 
		Rect2(Vector2(c_at + hw, fc.position.y), Vector2(fc.end.x - c_at - hw, fc.size.y))]


	for g: Rect2 in halves:
		if g.size.x < 8.0:
			continue
		var pl: = TownPlan.Plot.new()
		pl.rect = g
		pl.square = true
		pl.park = false
		pl.front = Vector2(0.0, - qw)
		P._add_plot(pl, 0)
	P.square_at = P.parl_flag

	P._occupied.append(P.parl_ground)





static func cut_clear(P: CityPlan, s_axis: int, t: float, lo: float, hi: float, room: float) -> float:
	var g: = P.parl_ground.grow(CityPlan.GRID_W * 0.5 + 1.0)
	if g.size == Vector2.ZERO:
		return t

	var a0: = g.position.y if s_axis == 0 else g.position.x
	var a1: = g.end.y if s_axis == 0 else g.end.x
	if t <= a0 or t >= a1:
		return t
	var past: = a0 if absf(t - a0) <= absf(a1 - t) else a1
	if past - lo < room or hi - past < room:
		past = a1 if past == a0 else a0
		if past - lo < room or hi - past < room:
			return NAN
	return past






static func raise_on(arena: Node, P: CityPlan, map_seed: int) -> Node:
	if not on or P == null or P.parl_at == Vector2.INF or not Parliament.enabled:
		return null
	if not ParlTiles.ready():
		push_warning("[capital] no parliament surfaces: python3 tools/bake_parliament.py, then --import")
		return null
	var parl: = Parliament.new()
	arena.add_child(parl)

	parl.set_meta("forecourt_m", FORECOURT)
	parl.raise(arena, Vector3(P.parl_at.x, 0.0, P.parl_at.y), P.parl_face, int(arena.get("style")), map_seed ^ 39489)
	print("[capital] %s at %v, face %d" % [parl.summary(), Vector3(P.parl_at.x, 0.0, P.parl_at.y).round(), P.parl_face])
	return parl




static func after_props(arena: Node) -> void :
	for p in Parliament.all:
		if is_instance_valid(p) and p.arena == arena:
			p.park_late()




static func parl_flag_near(at: Vector3) -> Node:
	for p in Parliament.all:
		if not is_instance_valid(p) or not p.has_meta("flag_at"):
			continue
		var f: Vector3 = p.get_meta("flag_at")
		if Vector2(f.x - at.x, f.z - at.z).length() < 3.0:
			return p
	return null
