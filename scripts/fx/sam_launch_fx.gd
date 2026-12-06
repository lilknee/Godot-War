class_name SamLaunchFX
extends RefCounted


































static var enabled: = not UserArgs.args.has("--nokubfx")


const KICK: = 0.42

const FLASH_COL: = Color(1.0, 0.74, 0.42)
const FLASH_NOZZLE: = 18.0
const FLASH_GROUND: = 9.0



const NOZZLE_BLAST: = 2.2
const GROUND_BLAST: = 2.8
const SIDE_BLAST: = 1.6

const NOZZLE_FLASH: = 3.2


const JET_REACH: = 9.0

const ROAR_DB: = -1.0

static var _rng: = RandomNumberGenerator.new()
static var _seeded: = false





static func fire(g: Node, hull: Node3D, from: Vector3, venturi: Vector3, dir: Vector3, 
		deck: float) -> void :
	if g == null or not is_instance_valid(g):
		return
	if not _seeded:
		_seeded = true
		_rng.randomize()
	var fwd: = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.FORWARD
	var back: = - fwd
	var flat: = Vector3(back.x, 0.0, back.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.BACK
	var side: = flat.cross(Vector3.UP).normalized()



	var reach: = JET_REACH
	if back.y < -0.05:
		reach = minf(reach, (venturi.y - deck) / - back.y)
	var strike: = venturi + back * reach
	strike.y = deck + 0.3


	BackblastFX.fire(g, from, venturi, fwd, deck)
	if g.has_method("gun_flash"):
		g.gun_flash(venturi, back, NOZZLE_FLASH, true)
	if g.has_method("flash_light"):
		g.flash_light(venturi, FLASH_COL, FLASH_NOZZLE)
		g.flash_light(strike + Vector3.UP * 0.8, FLASH_COL, FLASH_GROUND)
	_blast(g, venturi, back, NOZZLE_BLAST, &"tank")


	var roll: = (flat + Vector3.UP * 0.22).normalized()
	_blast(g, strike, roll, GROUND_BLAST, &"tank")
	var lean: = _rng.randf_range(-0.25, 0.25)
	_blast(g, strike + flat * 1.2, (side + flat * (0.35 + lean)).normalized(), SIDE_BLAST, &"cannon")
	_blast(g, strike + flat * 1.2, ( - side + flat * (0.35 - lean)).normalized(), SIDE_BLAST, &"cannon")


	if g.has_method("spawn_dust"):
		var tint: Color = g.ground_dust_tint() if g.has_method("ground_dust_tint")\
		else Color(0.66, 0.58, 0.46, 0.0)
		tint = Color(tint.r * 0.82, tint.g * 0.82, tint.b * 0.82, 0.0)
		g.spawn_dust(strike, flat, 14, 2.1, 2.4, tint)
		var at: Vector3 = hull.global_position if hull != null and is_instance_valid(hull) else from
		for k in 6:
			var a: = TAU * float(k) / 6.0 + _rng.randf_range(-0.3, 0.3)
			var out: = Vector3(cos(a), 0.0, sin(a))
			g.spawn_dust(Vector3(at.x, deck + 0.15, at.z) + out * 2.6, out, 5, 1.3, 1.8, tint)
	if g.has_method("kick_camera"):
		g.kick_camera(from, KICK)


	var audio = g.get("audio")
	if audio != null and "gunfire" in audio and audio.gunfire != null\
	and "blast" in audio.gunfire and audio.gunfire.blast != null:
		audio.gunfire.blast.report(from, BlastSound.Gun.TOS, ROAR_DB)





static func _blast(g: Node, at: Vector3, bore: Vector3, scale: float, kind: StringName) -> void :
	if g.has_method("spawn_muzzle_blast") and g.spawn_muzzle_blast(at, bore, scale, kind):
		return
	if g.has_method("spawn_gun_smoke"):
		g.spawn_gun_smoke(at, bore, 10, scale, 8.0)
