class_name BackblastFX
extends RefCounted


































const FLAME_SCALE: = 3.4

const MUZZLE_FLAME_SCALE: = 1.5

const PLUME_SCALE: = 0.42


const SMOKE_PUFFS: = 16
const SMOKE_SIZE: = 1.25
const SMOKE_SPEED: = 11.0


const SMOKE_TINT: = Color(0.7, 0.69, 0.66, 0.0)



const SMOKE_TINT_SNOW: = Color(0.36, 0.37, 0.4, 0.0)

const FRONT_PUFFS: = 6
const FRONT_SIZE: = 0.75
const FRONT_SPEED: = 5.0


const GROUND_SEATS: = 3
const GROUND_FIRST: = 0.7
const GROUND_STEP: = 1.35
const GROUND_PUFFS: = 9
const GROUND_SIZE: = 1.6
const GROUND_SPEED: = 4.2

const GROUND_SHADE: = 0.78

const LIGHT_COL: = Color(1.0, 0.64, 0.28)
const LIGHT_ENERGY: = 9.0






const BACK_BLAST_SCALE: = 2.0
const FRONT_BLAST_SCALE: = 0.8






static func fire(g: Node, muzzle: Vector3, venturi: Vector3, dir: Vector3, 
		ground_y: float) -> void :
	if g == null:
		return
	var fwd: = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.FORWARD
	var back: = - fwd
	if g.has_method("gun_flash"):
		g.gun_flash(venturi, back, FLAME_SCALE, true)
		g.gun_flash(muzzle, fwd, MUZZLE_FLAME_SCALE, false)
	if g.has_method("flash_light"):
		g.flash_light(venturi, LIGHT_COL, LIGHT_ENERGY)

	var back_blast: bool = g.has_method("spawn_muzzle_blast")\
	and g.spawn_muzzle_blast(venturi, back, BACK_BLAST_SCALE, &"cannon")
	var front_blast: bool = g.has_method("spawn_muzzle_blast")\
	and g.spawn_muzzle_blast(muzzle, fwd, FRONT_BLAST_SCALE, &"hmg")
	if g.has_method("spawn_turret_plume"):
		if back_blast:
			g.spawn_turret_plume(venturi, back, PLUME_SCALE, false)
		else:
			g.spawn_turret_plume(venturi, back, PLUME_SCALE)
	if not g.has_method("spawn_gun_smoke"):
		return
	var tint: Color = g.ground_dust_tint() if g.has_method("ground_dust_tint")\
	else Color(0.62, 0.57, 0.46, 0.0)
	var smoke: = SMOKE_TINT_SNOW if tint.get_luminance() > 0.8 else SMOKE_TINT
	if back_blast and g.has_method("skip_gun_smoke"):
		g.skip_gun_smoke(SMOKE_PUFFS)
	else:
		g.spawn_gun_smoke(venturi, back, SMOKE_PUFFS, SMOKE_SIZE, SMOKE_SPEED, smoke)
	if front_blast and g.has_method("skip_gun_smoke"):
		g.skip_gun_smoke(FRONT_PUFFS)
	else:
		g.spawn_gun_smoke(muzzle, fwd, FRONT_PUFFS, FRONT_SIZE, FRONT_SPEED, smoke)



	var height: = venturi.y - ground_y
	if height > 3.2:
		return
	var reach: = clampf(1.0 - (height - 1.2) / 2.0, 0.35, 1.0)
	var flat: = Vector3(back.x, 0.0, back.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.BACK


	tint = Color(tint.r * GROUND_SHADE, tint.g * GROUND_SHADE, tint.b * GROUND_SHADE, 0.0)
	for k in GROUND_SEATS:
		var f: = float(k)
		var fade: = f / float(maxi(GROUND_SEATS - 1, 1))
		var seat: = Vector3(venturi.x, ground_y + 0.2, venturi.z)\
		+ flat * (GROUND_FIRST + f * GROUND_STEP)
		g.spawn_gun_smoke(seat, (flat + Vector3.UP * 0.28).normalized(), 
			GROUND_PUFFS, GROUND_SIZE * reach * (1.0 - fade * 0.35), 
			GROUND_SPEED * (1.0 - fade * 0.35), tint)
