class_name EraFX
extends Node3D



































const FLASH_REACH: = 1.15

const LIGHT_COL: = Color(1.0, 0.86, 0.62)
const LIGHT_ENERGY: = 8.0

const BANG_SIZE: = 1.25
const BANG_DB: = 1.5



const PUFFS: = 11
const PUFF_REACH: = 1.8
const PUFF_TINT: = Color(0.47, 0.455, 0.43, 0.0)
const PUFF_PEAK: = 0.78





const VARIANTS: = 6


const POOL: = 8




const SIZE_JITTER: = Vector2(0.82, 1.2)
const TINT_VALUE: = Vector2(0.86, 1.04)
const TINT_WARM: = 0.06

static var no_take: = UserArgs.args.has("--noerataket")

var game: Node = null


var takes: Array[MuzzleBlastFX] = []

var take: MuzzleBlastFX = null

var fired: = 0

var took: = 0
var _rng: = RandomNumberGenerator.new()


func setup(g: Node) -> void :
	game = g



	var paths: PackedStringArray = []
	for a: String in UserArgs.args:
		if a.begins_with("--eraatlas="):
			paths = [a.substr(11)]
		elif a.begins_with("--eravariants="):
			paths = a.substr(14).split(",", false)
	for k in VARIANTS:
		var t: = MuzzleBlastFX.new()
		t.name = "EraTakes%d" % (k + 1)
		t.kind = StringName("era%d" % (k + 1))
		t.pool = POOL
		t.lanes = 2


		t.drifts = true

		t.by_bearing = true

		t.borrow_family = &"smoke"
		t.shadow_opacity = 0.5
		t.tints = true
		if k < paths.size():
			t.atlas_override = paths[k]
		add_child(t)
		t.setup()
		takes.append(t)
	take = takes[0]




func set_style(s: String) -> void :
	for t in takes:
		t.set_style(s)
		t.set_process(t.enabled)



func release() -> void :
	for t in takes:
		t.release()
		t.set_process(false)



func set_sun(sun: Vector3) -> void :
	for t in takes:
		t.map_sun = sun



func takes_in() -> int:
	var n: = 0
	for t in takes:
		if t.enabled:
			n += 1
	return n


func summary() -> String:
	return "reactive armour: %d blocks drawn (%d with a take); %d of %d takes in; %s" % [fired, took, 
		takes_in(), takes.size(), take.summary() if take != null else "no take"]





func fire(at: Vector3, axis: Vector3, power: float, seed: int, _hull: Node3D = null) -> void :
	var g = game
	if g == null or not is_instance_valid(g):
		return
	fired += 1
	_rng.seed = seed
	var n: = axis.normalized() if axis.length_squared() > 1e-06 else Vector3.UP
	var deck: float = g._deck_under(at)
	var layer: = TunnelNet.fx_layer(at)
	var ex = g.get("_explosions")
	if ex != null and ex._flash != null:
		(ex._flash as BlastFlashFX).fire(at + n * 0.3, deck, 
			BlastFlashFX.reach_of(ExplosionFX.Kind.GRENADE, 1.0) * FLASH_REACH * power, layer, true)
	g.flash_light(at + n * 0.5, LIGHT_COL, LIGHT_ENERGY * power)
	var ric = g.get("_ricochets")
	if ric != null:
		(ric as RicochetFX).era(at, n, power, _rng, deck)
	var drew: = false
	if not no_take:
		var t: = pick(seed)
		if t != null:

			var size: = _rng.randf_range(SIZE_JITTER.x, SIZE_JITTER.y)
			var warm: = _rng.randf_range(-1.0, 1.0) * TINT_WARM
			var val: = _rng.randf_range(TINT_VALUE.x, TINT_VALUE.y)
			var tint: = Color(val * (1.0 + warm), val * (1.0 + warm * 0.2), val * (1.0 - warm * 1.3))
			drew = t.fire(at, n, power * size, tint)
	if drew:
		took += 1
	else:
		_puffs(at, n, power)
	var a = g.get("audio")
	if a != null and a.get("gunfire") != null:
		var gf = a.gunfire
		gf.boom(at, gf.boom_class(ExplosionFX.Kind.GRENADE, false, false, BANG_SIZE * power), 
			BANG_DB, BANG_SIZE * power)




func pick(seed: int) -> MuzzleBlastFX:
	var n: = takes_in()
	if n == 0:
		return null
	var k: = posmod(seed >> 4, n)
	for t in takes:
		if t.enabled:
			if k == 0:
				return t
			k -= 1
	return null




func _puffs(at: Vector3, n: Vector3, power: float) -> void :
	var g = game
	var side: = n.cross(Vector3.UP)
	if side.length_squared() < 0.0001:
		side = n.cross(Vector3.RIGHT)
	side = side.normalized()
	var lift: = side.cross(n).normalized()
	var pb: PuffBatch = g._puff_batch(at)
	for k in PUFFS:
		var t: = float(k) / float(PUFFS - 1)
		var dir: = RicochetFX._cone_from(_rng, n, 0.75)
		var pos: = at + n * (0.15 + t * PUFF_REACH * power)\
		+ (side * _rng.randf_range(-0.25, 0.25) + lift * _rng.randf_range(-0.2, 0.2))
		var size: = _rng.randf_range(1.2, 1.9) * power * (0.7 + t * 0.7)
		var span: = _rng.randf_range(2.2, 3.8)
		var vel: = dir * _rng.randf_range(2.5, 6.5) * power + Vector3.UP * _rng.randf_range(0.3, 0.8)
		var i: = pb.claim(int(g._puff_cap))
		pb.configure(i, pos, size, span, PUFF_PEAK, 0.03, vel, PUFF_TINT, size * 0.35)
