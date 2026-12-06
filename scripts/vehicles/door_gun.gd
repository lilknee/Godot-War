class_name DoorGun
extends Node3D































































const RANGE: = 88.0
const MIN_RANGE: = 5.0



const ARC: = deg_to_rad(74.0)
const ELEV_UP: = deg_to_rad(16.0)
const ELEV_DOWN: = deg_to_rad(74.0)



const SWING_WN: = 8.5
const SWING_ZETA: = 0.74
const SWING_MAX: = deg_to_rad(170.0)




const LAY: = deg_to_rad(5.5)
const RATE: = 0.056

const BURST: = Vector2(1.1, 2.5)
const GAP: = Vector2(0.8, 2.2)


const SPIN_UP: = 0.32
const SPIN_DOWN: = 1.7
const SPIN_FIRE: = 0.82




const SPIN_DRAW: = 2.5

const BELT: = 900


const LOOK: = 0.45
const HOLD: = 2.4

const LOOK_RAYS: = 4


const SPREAD: = 1.05

const SMOKE_EVERY: = 6





const BODY_SWING: = 0.45
const BODY_SHIFT: = 0.6
const BODY_SHIFT_MAX: = 0.32

const STOW_YAW: = deg_to_rad(48.0)
const STOW_PITCH: = deg_to_rad(-28.0)


const SIDES: = ["L", "R"]

var veh: Vehicle = null
var heli: Helicopter = null
var game: Node = null
var cls: SoldierClass = null



var guns: Array[Dictionary] = []
var _ray: = PhysicsRayQueryParameters3D.new()
var _t: = 0.0

var rounds: = 0
var hits: = 0



var bursts: = 0
var yaw_lo: = INF
var yaw_hi: = - INF




func setup(h: Helicopter, v: Vehicle, g: Node, model: Node3D) -> bool:
	heli = h
	veh = v
	game = g
	cls = Vehicle.mg_class(false)





	cls.fire_interval = RATE
	cls.spread = SPREAD
	cls.sight_range = RANGE
	cls.suppress_radius = 6.0
	cls.suppression_weight = 4.4
	cls.tracer_every = 1
	cls.tracer_color = Color(1.0, 0.36, 0.16)



	cls.tracer_width = 0.085 if Vehicle.old_mg_tracers else Vehicle.MG_TRACER_LIGHT.x
	cls.tracer_len = 4.6 if Vehicle.old_mg_tracers else Vehicle.MG_TRACER_LIGHT.y + 0.2
	cls.muzzle_scale = 1.45
	for i in SIDES.size():
		var root: = model.get_node_or_null("Gun" + SIDES[i]) as Node3D
		if root == null:
			continue
		var gun: = {
			"side": i, "root": root, "rest": root.transform, 
			"cradle": _child(root, "Cradle"), "barrels": null, "muzzle": null, 
			"grip_l": null, "grip_r": null, "eject": null, 
			"seat": model.get_node_or_null("Gunner" + SIDES[i]) as Node3D, 
			"yaw": STOW_YAW * _out_sign(i), "pitch": STOW_PITCH, "yaw_v": 0.0, "pitch_v": 0.0, 
			"spin": 0.0, "barrel_a": 0.0, "firing": false, 
			"target": null, "hold": 0.0, "look": randf() * LOOK, 
			"burst": 0.0, "gap": randf_range(GAP.x, GAP.y) * 0.5, "next": 0.0, 
			"belt": BELT, "fired": 0, "scan": randf() * TAU, 
			"man": null, "brass": null, "shake": 0.0, "kick": Vector3.ZERO, 
			"bed": -1, "was_firing": false, "seen_firing": false, 
		}
		var cradle: Node3D = gun["cradle"]
		if cradle == null:
			continue
		gun["barrels"] = _child(cradle, "Barrels")
		gun["muzzle"] = _child(cradle, "Muzzle")
		gun["grip_l"] = _child(cradle, "GripL")
		gun["grip_r"] = _child(cradle, "GripR")
		gun["eject"] = _child(cradle, "Eject")
		gun["cradle_rest"] = cradle.transform
		if gun["muzzle"] == null or gun["barrels"] == null:
			continue
		gun["brass"] = _build_brass(cradle, gun["eject"])
		gun["man"] = _build_gunner(gun, i)
		guns.append(gun)
	_ray.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.exclude = [veh.get_rid()]
	_lay_all(0.0)
	return not guns.is_empty()





static func _out_sign(side: int) -> float:
	return -1.0 if side == 0 else 1.0




static func _child(n: Node, prefix: String) -> Node3D:
	if n == null:
		return null
	for c in n.get_children():
		if String(c.name).begins_with(prefix):
			return c as Node3D
	return null









func _build_gunner(gun: Dictionary, side: int) -> Soldier:
	if not (game is Game) or game._model == null or game._anims == null:
		return null
	var seat: Node3D = gun["seat"]
	if seat == null:
		return null
	var man: = Soldier.new()
	man.name = "DoorGunner" + SIDES[side]
	seat.add_child(man)
	var f: = Game.faction_of(veh.team)
	var look: = Faction.crew_look(f)
	if look < 0:
		look = Faction.look_for_name(f, String(veh.name) + SIDES[side])
	man.look = look
	man.setup(game.model_for(veh.team, look), game.anims_for(veh.team, look), 
		veh.team, game, SoldierClass.make(SoldierClass.Kind.CREW))
	man.carrier = veh
	man.on_hull = true
	man.collision_layer = 0
	man.collision_mask = 0
	for shape in man.find_children("*", "CollisionShape3D", true, false):
		(shape as CollisionShape3D).disabled = true
	man.set_weapon_hidden(true)
	man.stop_aiming()
	return man







func _push_gunner(gun: Dictionary) -> void :
	var man: Soldier = gun["man"]
	if man == null or not is_instance_valid(man) or man._pose == null:
		return
	var pose: = man._pose
	var skel: = pose.get_skeleton()
	if skel == null:
		return





	var seat: Node3D = gun["seat"]
	var gl: Node3D = gun["grip_l"]
	var gr: Node3D = gun["grip_r"]
	var shift: = 0.0
	if gl != null and gr != null:
		var mid: Vector3 = seat.global_transform.affine_inverse()\
		* ((gl.global_position + gr.global_position) * 0.5)
		shift = clampf(mid.x * BODY_SHIFT, - BODY_SHIFT_MAX, BODY_SHIFT_MAX)
	man.transform = Transform3D(Basis(Vector3.UP, float(gun["yaw"]) * BODY_SWING), 
		Vector3(shift, 0.0, 0.0))
	man.desired_facing = - man.global_transform.basis.z
	var inv: = skel.global_transform.affine_inverse()
	pose.gun_w = 1.0
	pose.gun_grips = [inv * gl.global_position if gl != null else Vector3.INF, 
		inv * gr.global_position if gr != null else Vector3.INF]
	var muzzle: Node3D = gun["muzzle"]
	pose.gun_mid = inv * (gun["cradle"] as Node3D).global_position
	pose.gun_look = inv * (muzzle.global_position - muzzle.global_transform.basis.z * 12.0)
	pose.gun_shake = float(gun["shake"])





func tick(delta: float) -> void :
	_t += delta
	var up: = heli.airborne() and not veh.dead and heli.state != Helicopter.State.CRASHING
	for gun in guns:
		if up:
			_look(gun, delta)
		else:
			gun["target"] = null
		_aim(gun, delta, up)
		_fire(gun, delta, up)
	_lay_all(delta)



func net_tick(delta: float) -> void :
	_t += delta
	for gun in guns:
		var on: = bool(gun["firing"])
		gun["spin"] = move_toward(float(gun["spin"]), 1.0 if on else 0.0, 
			delta / (SPIN_UP if on else SPIN_DOWN))
		gun["shake"] = move_toward(float(gun["shake"]), 1.0 if on else 0.0, delta * 9.0)
		var brass: GPUParticles3D = gun["brass"]
		if brass != null:
			brass.emitting = on
	_lay_all(delta)


func _lay_all(delta: float) -> void :
	for gun in guns:
		_lay(gun, delta)
		_push_gunner(gun)
		if bool(gun["firing"]) and not bool(gun["seen_firing"]):
			bursts += 1
		gun["seen_firing"] = bool(gun["firing"])
		_sound(gun)
	if not guns.is_empty() and heli != null and heli.airborne():
		var y: = float(guns[0]["yaw"])
		yaw_lo = minf(yaw_lo, y)
		yaw_hi = maxf(yaw_hi, y)








func _sound(gun: Dictionary) -> void :
	var audio: Audio = game.get("audio") as Audio if game != null else null
	if audio == null:
		return
	var on: = bool(gun["firing"])
	var at: Vector3 = (gun["muzzle"] as Node3D).global_position
	var pitch: = 0.985 if int(gun["side"]) == 0 else 1.02
	if on:
		if int(gun["bed"]) < 0:
			gun["bed"] = audio.bed_start("minigun_bed")
		if int(gun["bed"]) >= 0:
			audio.bed_set(int(gun["bed"]), at, 0.0, pitch)
	elif int(gun["bed"]) >= 0:
		audio.bed_stop(int(gun["bed"]), 0.06)
		gun["bed"] = -1
		audio.play("minigun_tail", at, pitch)
	gun["was_firing"] = on



func _exit_tree() -> void :
	if game == null or not is_instance_valid(game):
		return
	var audio: Audio = game.get("audio") as Audio
	if audio == null or not is_instance_valid(audio):
		return
	for gun in guns:
		if int(gun["bed"]) >= 0:
			audio.bed_stop(int(gun["bed"]))
			gun["bed"] = -1



func _lay(gun: Dictionary, delta: float) -> void :
	var root: Node3D = gun["root"]
	var rest: Transform3D = gun["rest"]
	root.transform = Transform3D(rest.basis * Basis(Vector3.UP, float(gun["yaw"])), rest.origin)
	var cradle: Node3D = gun["cradle"]
	var crest: Transform3D = gun["cradle_rest"]
	var kick: = Vector3.ZERO
	var shake: = float(gun["shake"])
	if shake > 0.01:


		kick = Vector3(randf_range(-1.0, 1.0) * 0.006, randf_range(-1.0, 1.0) * 0.0045, 
			randf_range(-1.0, 1.0) * 0.006) * shake
	gun["kick"] = kick
	cradle.transform = Transform3D(crest.basis * Basis(Vector3.RIGHT, float(gun["pitch"]) + kick.x)
		* Basis(Vector3.UP, kick.y), crest.origin + Vector3(0.0, 0.0, kick.z * 2.0))
	gun["barrel_a"] = fposmod(float(gun["barrel_a"]) + float(gun["spin"]) * SPIN_DRAW * TAU * delta, TAU)
	var barrels: Node3D = gun["barrels"]
	barrels.transform = Transform3D(Basis(Vector3.BACK, float(gun["barrel_a"])), Vector3.ZERO)




func _look(gun: Dictionary, delta: float) -> void :
	gun["hold"] = maxf(0.0, float(gun["hold"]) - delta)
	gun["look"] = float(gun["look"]) - delta
	var t: Soldier = gun["target"]
	var ordered: = _ordered_man()


	if ordered != null and t != ordered and _can_engage(gun, ordered, true):
		gun["target"] = ordered
		gun["hold"] = HOLD
		return
	if t != null and ( not _valid(t) or not _can_engage(gun, t, false)):
		gun["target"] = null
		t = null
	if float(gun["look"]) > 0.0 or (t != null and float(gun["hold"]) > 0.0):
		return
	gun["look"] = LOOK
	var best: = _pick(gun)
	if best != t:
		gun["target"] = best
		gun["hold"] = HOLD if best != null else 0.0



func _ordered_man() -> Soldier:
	if heli.target_man != null and is_instance_valid(heli.target_man)\
	and _valid(heli.target_man):
		return heli.target_man
	return null


func _valid(s: Soldier) -> bool:
	return is_instance_valid(s) and not s.dead and not s.downed and s.team != veh.team\
	and not s.below and not s.stowed() and not s.surrendered




func _can_engage(gun: Dictionary, s: Soldier, see: bool) -> bool:
	var muzzle: Node3D = gun["muzzle"]
	var at: = s.chest_position()
	var d: = muzzle.global_position.distance_to(at)
	if d < MIN_RANGE or d > RANGE:
		return false
	var lay: = _lay_for(gun, at)
	if absf(lay.x) > ARC or lay.y > ELEV_UP or lay.y < - ELEV_DOWN:
		return false
	return not see or _line(muzzle.global_position, at, s)




func _pick(gun: Dictionary) -> Soldier:
	if game == null or game.get("soldiers") == null:
		return null
	var muzzle: Node3D = gun["muzzle"]
	var from: = muzzle.global_position
	var cands: Array = []
	for s: Soldier in game.soldiers:
		if not _valid(s) or s.concealed:
			continue
		var at: = s.chest_position()
		var d: = from.distance_to(at)
		if d < MIN_RANGE or d > RANGE:
			continue
		var lay: = _lay_for(gun, at)
		if absf(lay.x) > ARC or lay.y > ELEV_UP or lay.y < - ELEV_DOWN:
			continue
		if not heli._known(s.global_position, 0.0):
			continue
		var threat: = s.cls != null and (s.cls.kind == SoldierClass.Kind.ROCKET\
		or s.cls.kind == SoldierClass.Kind.MANPADS)
		cands.append([d * (0.55 if threat else 1.0), s])
	if cands.is_empty():
		return null
	cands.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	for k in mini(LOOK_RAYS, cands.size()):
		var s: Soldier = cands[k][1]
		if _line(from, s.chest_position(), s):
			return s
	return null




func _line(from: Vector3, at: Vector3, s: Soldier) -> bool:
	var space: = get_world_3d().direct_space_state
	if space == null:
		return true
	_ray.from = from
	_ray.to = at
	var hit: = space.intersect_ray(_ray)
	return hit.is_empty() or hit.collider == s




func _lay_for(gun: Dictionary, at: Vector3) -> Vector2:
	var root: Node3D = gun["root"]
	var rest: Transform3D = gun["rest"]
	var parent: = root.get_parent() as Node3D
	var pivot_w: Transform3D = parent.global_transform * rest
	var local: Vector3 = pivot_w.affine_inverse() * at
	var flat: = Vector2(local.x, local.z).length()
	return Vector2(atan2( - local.x, - local.z), atan2(local.y, flat))




func _aim(gun: Dictionary, delta: float, up: bool) -> void :
	var want: = Vector2(STOW_YAW * _out_sign(int(gun["side"])), STOW_PITCH)
	var t: Soldier = gun["target"]
	if up and t != null and is_instance_valid(t):
		want = _lay_for(gun, t.chest_position())
	elif up:


		gun["scan"] = float(gun["scan"]) + delta * 0.42
		var s: = float(gun["scan"])
		want = Vector2(sin(s) * deg_to_rad(34.0) + sin(s * 2.7) * deg_to_rad(6.0), 
			deg_to_rad(-14.0) + sin(s * 0.61) * deg_to_rad(7.0))
	want.x = clampf(want.x, - ARC, ARC)
	want.y = clampf(want.y, - ELEV_DOWN, ELEV_UP)
	var y: = float(gun["yaw"])
	var p: = float(gun["pitch"])
	var yv: = float(gun["yaw_v"])
	var pv: = float(gun["pitch_v"])
	yv += (SWING_WN * SWING_WN * wrapf(want.x - y, - PI, PI) - 2.0 * SWING_ZETA * SWING_WN * yv) * delta
	pv += (SWING_WN * SWING_WN * (want.y - p) - 2.0 * SWING_ZETA * SWING_WN * pv) * delta
	yv = clampf(yv, - SWING_MAX, SWING_MAX)
	pv = clampf(pv, - SWING_MAX, SWING_MAX)
	gun["yaw"] = clampf(y + yv * delta, - ARC, ARC)
	gun["pitch"] = clampf(p + pv * delta, - ELEV_DOWN, ELEV_UP)
	gun["yaw_v"] = yv
	gun["pitch_v"] = pv




func _fire(gun: Dictionary, delta: float, up: bool) -> void :
	gun["gap"] = maxf(0.0, float(gun["gap"]) - delta)
	var t: Soldier = gun["target"]
	var laid: = false
	if up and t != null and is_instance_valid(t) and int(gun["belt"]) > 0:
		var want: = _lay_for(gun, t.chest_position())
		laid = absf(wrapf(want.x - float(gun["yaw"]), - PI, PI)) <= LAY\
		and absf(want.y - float(gun["pitch"])) <= LAY


	if float(gun["burst"]) <= 0.0 and laid and float(gun["gap"]) <= 0.0:
		gun["burst"] = randf_range(BURST.x, BURST.y)
	var on: = float(gun["burst"]) > 0.0 and up and t != null and is_instance_valid(t)\
	and int(gun["belt"]) > 0
	gun["spin"] = move_toward(float(gun["spin"]), 1.0 if on else 0.0, 
		delta / (SPIN_UP if on else SPIN_DOWN))
	var shooting: = on and float(gun["spin"]) >= SPIN_FIRE
	gun["firing"] = shooting
	gun["shake"] = move_toward(float(gun["shake"]), 1.0 if shooting else 0.0, delta * 9.0)
	var brass: GPUParticles3D = gun["brass"]
	if brass != null:
		brass.emitting = shooting
	if not on:
		if float(gun["burst"]) > 0.0:
			_end_burst(gun)
		return
	gun["burst"] = float(gun["burst"]) - delta
	if float(gun["burst"]) <= 0.0:
		_end_burst(gun)
		return
	if not shooting:
		return
	gun["next"] = float(gun["next"]) - delta
	while float(gun["next"]) <= 0.0 and int(gun["belt"]) > 0:
		gun["next"] = float(gun["next"]) + RATE
		_round(gun, t)


func _end_burst(gun: Dictionary) -> void :
	gun["burst"] = 0.0
	gun["gap"] = randf_range(GAP.x, GAP.y)
	gun["next"] = 0.0




func _round(gun: Dictionary, t: Soldier) -> void :
	gun["belt"] = int(gun["belt"]) - 1
	gun["fired"] = int(gun["fired"]) + 1
	rounds += 1
	var muzzle: Node3D = gun["muzzle"]
	var mb: = muzzle.global_transform.basis


	var a: = float(gun["barrel_a"]) + float(int(gun["fired"]) % 6) * TAU / 6.0
	var origin: = muzzle.global_position + mb * Vector3(cos(a) * 0.04, sin(a) * 0.04, 0.0)
	var dir: = (t.chest_position() - origin).normalized()
	var spread: float = Soldier.BASE_SPREAD * cls.spread\
	* (1.0 + heli.velocity().length() / 24.0 * 0.5)
	dir = (dir + Vector3(randfn(0.0, spread), randfn(0.0, spread * 0.7), 
		randfn(0.0, spread))).normalized()
	var to: = origin + dir * (RANGE + 12.0)
	var space: = get_world_3d().direct_space_state
	_ray.from = origin
	_ray.to = to
	var res: = space.intersect_ray(_ray)
	var end: = to
	var hit_normal: = - dir
	var victim: Soldier = null
	var did_hit: = not res.is_empty()
	if did_hit:
		end = res.position
		hit_normal = res.normal
		if res.collider is Soldier and not (res.collider as Soldier).dead:
			victim = res.collider
	if victim != null and victim.team != veh.team:
		victim.take_damage(cls.damage, veh)
		hits += 1
	game.on_vehicle_shot(veh.team, cls, origin, end, victim, hit_normal, did_hit, 
		int(gun["fired"]) % maxi(cls.tracer_every, 1) == 0, false)
	if int(gun["fired"]) % SMOKE_EVERY == 0 and game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(origin, dir, 2, 0.75, 6.5)







func _build_brass(cradle: Node3D, at: Node3D) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.name = "Brass"
	p.amount = 72
	p.lifetime = 1.5
	p.randomness = 0.4
	p.local_coords = false
	p.emitting = false
	p.visibility_aabb = AABB(Vector3(-30.0, -40.0, -30.0), Vector3(60.0, 50.0, 60.0))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = ParticleProcessMaterial.new()

	m.direction = Vector3(-0.35, -1.0, 0.1)
	m.spread = 22.0
	m.initial_velocity_min = 1.6
	m.initial_velocity_max = 3.4
	m.gravity = Vector3(0.0, -9.8, 0.0)
	m.angular_velocity_min = -720.0
	m.angular_velocity_max = 720.0
	m.scale_min = 0.8
	m.scale_max = 1.25
	p.process_material = m
	var mesh: = CylinderMesh.new()
	mesh.top_radius = 0.009
	mesh.bottom_radius = 0.011
	mesh.height = 0.05
	mesh.radial_segments = 5
	mesh.rings = 0
	var brass: = StandardMaterial3D.new()
	brass.albedo_color = Color(0.72, 0.5, 0.18)
	brass.metallic = 0.7
	brass.roughness = 0.35
	mesh.material = brass
	p.draw_pass_1 = mesh
	if at != null:
		at.add_child(p)
	else:
		cradle.add_child(p)
	return p





func belt() -> int:
	var n: = 0
	for gun in guns:
		n += int(gun["belt"])
	return n


func belt_full() -> int:
	return BELT * guns.size()



func dry() -> bool:
	return not guns.is_empty() and belt() <= 0



func short() -> bool:
	return belt() < belt_full()


func reload() -> void :
	for gun in guns:
		gun["belt"] = BELT




func can_hit(who) -> bool:
	return who is Soldier and _valid(who as Soldier)



func firing() -> bool:
	for gun in guns:
		if bool(gun["firing"]):
			return true
	return false



func on_crash() -> void :
	for gun in guns:
		gun["target"] = null
		gun["burst"] = 0.0
		gun["firing"] = false
		var brass: GPUParticles3D = gun["brass"]
		if brass != null:
			brass.emitting = false



func on_wreck() -> void :
	on_crash()
	for gun in guns:
		var man: Soldier = gun["man"]
		if man != null and is_instance_valid(man):
			man.visible = false








func summary() -> Array:
	var men: = 0
	for gun in guns:
		var m: Soldier = gun["man"]
		if m != null and is_instance_valid(m) and m.visible and m._pose != null\
		and m._pose.gun_w > 0.9:
			men += 1
	return [guns.size(), men, bursts, 
		rad_to_deg(yaw_hi - yaw_lo) if yaw_hi > yaw_lo else 0.0]


func net_pack(b: StreamPeerBuffer) -> void :
	b.put_u8(guns.size())
	for gun in guns:
		b.put_half(float(gun["yaw"]))
		b.put_half(float(gun["pitch"]))
		b.put_u8((1 if bool(gun["firing"]) else 0) | (2 if int(gun["belt"]) > 0 else 0))


static func net_read(b: StreamPeerBuffer, out: Dictionary) -> void :
	var n: = b.get_u8()
	var lay: Array = []
	for i in n:
		lay.append([b.get_half(), b.get_half(), b.get_u8()])
	out[&"dgun"] = lay



func net_apply(a: Dictionary, bd: Dictionary, tt: float) -> void :
	var la: Array = a.get(&"dgun", [])
	var lb: Array = bd.get(&"dgun", la)
	for i in mini(guns.size(), mini(la.size(), lb.size())):
		var gun: Dictionary = guns[i]
		gun["yaw"] = lerp_angle(float(la[i][0]), float(lb[i][0]), tt)
		gun["pitch"] = lerpf(float(la[i][1]), float(lb[i][1]), tt)
		gun["firing"] = (int(lb[i][2]) & 1) != 0
		gun["belt"] = BELT if (int(lb[i][2]) & 2) != 0 else 0
