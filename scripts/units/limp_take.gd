class_name LimpTake
extends RefCounted















































static var enabled: = not UserArgs.args.has("--nolimptake")


const WALK: = GaitAnim.LIMP_WALK_SPEED
const RUN: = GaitAnim.JOG_SPEED
const BACK: = GaitAnim.LIMP_BACK_SPEED
const RUN_BACK: = GaitAnim.LIMP_RUN_BACK_SPEED




const TAKE_LEG: = 1


const SEV_FROM: = 0.08

const PACE_LIGHT: = 1.1
const PACE_WORST: = 0.92

const WALK_FROM: = 0.55
const JOG_UNDER: = 0.3

const HURRY_EXTRA: = 0.15


const MIX_NONE: = 0.08
const MIX_FULL: = 0.25

const ONSET: = 0.7

const TENT_W: = 0.32


const HURRY_HOLD: = 3.0
const HURRY_UP: = 0.35
const HURRY_DOWN: = 1.2
const HURT_FRESH: = 4.0



static func on() -> bool:
	return enabled and GaitAnim.limp_ready



static func severity(w: float) -> float:
	return clampf((w - SEV_FROM) / (1.0 - SEV_FROM), 0.0, 1.0)



static func mix(w: float) -> float:
	var k: = clampf((w - MIX_NONE) / (MIX_FULL - MIX_NONE), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)



static func pace(w: float) -> float:
	return lerpf(PACE_LIGHT, PACE_WORST, severity(w))



static func jog_share(w: float) -> float:
	var k: = clampf((WALK_FROM - severity(w)) / (WALK_FROM - JOG_UNDER), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)



static func cap(s: Soldier) -> float:
	var w: = s.limp_w
	var m: = mix(w)
	if m <= 0.0:
		return LimpMotion.cap(w)
	var p: = pace(w)
	var j: = jog_share(w)
	var calm: = lerpf(WALK, RUN, j) * p
	var fast: = RUN * p * (1.0 + HURRY_EXTRA * j)
	var c: = lerpf(calm, maxf(fast, calm), s.limp_hurry)

	var v: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)
	var sp: = v.length()
	if sp > 0.3:
		var local: Vector3 = s.global_transform.basis.inverse() * v
		var back: = clampf(local.z / sp, 0.0, 1.0)
		if back > 0.0:
			var bc: = lerpf(lerpf(BACK, RUN_BACK, j) * p, RUN_BACK * p, s.limp_hurry)
			c = lerpf(c, minf(c, bc), back)
	return lerpf(Soldier.RUN_SPEED, c, m)





static func step_hurry(s: Soldier, delta: float) -> void :
	var want: = s.under_fire()
	var b: SoldierBrain = s.brain as SoldierBrain
	if not want and b != null:
		want = b._now() - b._last_hurt_at < HURT_FRESH or b.state == SoldierBrain.State.WITHDRAW
	if want:
		s._limp_hurry_hold = maxf(s._limp_hurry_hold, HURRY_HOLD)
	else:
		s._limp_hurry_hold = maxf(0.0, s._limp_hurry_hold - delta)
	var to: = 1.0 if s._limp_hurry_hold > 0.0 else 0.0
	var rate: = HURRY_UP if to > s.limp_hurry else HURRY_DOWN
	s.limp_hurry = move_toward(s.limp_hurry, to, delta / rate)






static func cover(s: Soldier, loco: Vector2) -> float:
	var sp: = loco.length()
	var side: = 0.0
	if sp > 0.3:
		side = clampf(absf(loco.x) / sp, 0.0, 1.0)
	return s._limp_take_w * (1.0 - side) * (1.0 - clampf(s._crouch_walk_w, 0.0, 1.0))




static func push(s: Soldier, loco: Vector2, delta: float) -> void :



	if not s._limp_tree_ok:
		if s._limp_refused or s.limp_w <= 0.0 or s.limp_leg < 0 or not on():
			return
		if OS.get_thread_caller_id() != OS.get_main_thread_id():
			return
		s._limp_tree_ok = splice(s, s._tree.tree_root as AnimationNodeBlendTree, s._loco, s._anims)
		if not s._limp_tree_ok:
			s._limp_refused = true
			return
	var w: = 0.0
	if s.limp_leg >= 0 and not s.dead and not s.downed:
		w = s.limp_w
		s._limp_leg_drawn = s.limp_leg
	s._limp_take_w = move_toward(s._limp_take_w, mix(w), delta / ONSET)
	var tw: = s._limp_take_w
	var tree: = s._tree
	if tw <= 0.0005:
		if s._limp_take_set > 0.0:
			s._limp_take_set = 0.0
			tree.set(&"parameters/limp_mix/blend_amount", 0.0)
		return
	if absf(tw - s._limp_take_set) > 0.002 or (tw >= 0.9995 and s._limp_take_set < 0.9995):
		s._limp_take_set = tw
		tree.set(&"parameters/limp_mix/blend_amount", tw)
	var mirror: = 1 if s._limp_leg_drawn >= 0 and s._limp_leg_drawn != TAKE_LEG else 0
	if mirror != s._limp_mirror_set:
		s._limp_mirror_set = mirror
		tree.set(&"parameters/limp_side/blend_amount", float(mirror))
	var p: = pace(w) if w > 0.0 else PACE_LIGHT
	if absf(p - s._limp_pace_set) > 0.002:
		s._limp_pace_set = p
		tree.set(&"parameters/limp_pace/scale", p)
	var k: = maxf(s._cadence * p, 0.05)
	if mirror == 1:
		tree.set(&"parameters/limp_locom/blend_position", loco / k)
	else:
		tree.set(&"parameters/limp_loco/blend_position", loco / k)




static func splice(s: Soldier, tree: AnimationNodeBlendTree, loco: AnimationNodeBlendSpace2D, 
		anims: AnimationLibrary) -> bool:
	if not on() or anims == null or tree == null or loco == null:
		return false
	for k: String in GaitAnim.LIMP_KEYS:
		if not anims.has_animation(StringName(k)) or not anims.has_animation(StringName(k + "_m")):
			return false
	var run_clip: = s._run_clip
	if run_clip == "" or not anims.has_animation(StringName(run_clip)):
		run_clip = "running_gun"
	var at: = &"cmix" if tree.has_node(&"cmix") else &"pace"
	tree.disconnect_node(at, 0)
	tree.add_node(&"limp_loco", _space(loco, "", run_clip))
	tree.add_node(&"limp_locom", _space(loco, "_m", run_clip))
	tree.add_node(&"limp_side", AnimationNodeBlend2.new())
	tree.add_node(&"limp_pace", AnimationNodeTimeScale.new())
	tree.add_node(&"limp_mix", AnimationNodeBlend2.new())
	tree.connect_node(&"limp_side", 0, &"limp_loco")
	tree.connect_node(&"limp_side", 1, &"limp_locom")
	tree.connect_node(&"limp_pace", 0, &"limp_side")
	tree.connect_node(&"limp_mix", 0, &"loco")
	tree.connect_node(&"limp_mix", 1, &"limp_pace")
	tree.connect_node(at, 0, &"limp_mix")
	return true



static func _space(loco: AnimationNodeBlendSpace2D, suf: String, run_clip: String) -> AnimationNodeBlendSpace2D:
	var b: = AnimationNodeBlendSpace2D.new()
	b.min_space = loco.min_space
	b.max_space = loco.max_space
	b.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
	var side: float = Soldier.STRAFE_SPEED
	b.add_blend_point(_clip("limp_idle" + suf), Vector2.ZERO, -1, &"idle")
	b.add_blend_point(_clip("limp_walk" + suf), Vector2(0.0, WALK), -1, &"walk")
	b.add_blend_point(_clip("jog_hurt" + suf), Vector2(0.0, RUN), -1, &"run")
	b.add_blend_point(_clip(run_clip), Vector2(0.0, Soldier.RUN_SPEED), -1, &"sprint")
	b.add_blend_point(_clip("limp_back" + suf), Vector2(0.0, - BACK), -1, &"back")
	b.add_blend_point(_clip("limp_run_back" + suf), Vector2(0.0, - RUN_BACK), -1, &"run_back")

	b.add_blend_point(_clip("strafe_left"), Vector2(side, 0.0), -1, &"right")
	b.add_blend_point(_clip("strafe_right"), Vector2( - side, 0.0), -1, &"left")
	return b


static func _clip(n: String) -> AnimationNodeAnimation:
	var a: = AnimationNodeAnimation.new()
	a.animation = StringName("robot/" + n)
	return a
