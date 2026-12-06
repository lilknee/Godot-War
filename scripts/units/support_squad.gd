class_name SupportSquad
extends RefCounted














static var on: bool = not UserArgs.args.has("--nosupportsquad")








static var old_men: bool = UserArgs.args.has("--oldsupportsquad")


static var fitter_back_on: bool = not UserArgs.args.has("--oldfitterback")

static var fitter_backs: = 0

const PRICE_K: = 0.6

const MAGS: = 3
const STEADY: = 0.75
const BUILD_K: = 1.1






const POST_NEAR: = 14.0

const STOOD: = 0.4

static func fitter_free(br) -> bool:
	if not on or old_men or br == null or br.body == null or not is_one(br.body):
		return false
	if bool(br.order_direct) or br.order_at == Vector3.INF:
		return false

	var v: Vector3 = br.body.velocity
	return br.body.global_position.distance_to(br.order_at) <= POST_NEAR and v.x * v.x + v.z * v.z < STOOD * STOOD



static func dress(sq) -> void :
	if not on or sq == null or not is_instance_valid(sq):
		return
	sq.set_meta(&"support", true)
	for m in sq.alive():
		var s = m.body if m != null else null
		if s == null or not is_instance_valid(s):
			continue
		s.set_meta(&"support", true)
		s.spare_mags = mini(int(s.spare_mags), MAGS)
		s.steady_rate = float(s.steady_rate) * STEADY



static func is_one(s) -> bool:
	return on and s != null and is_instance_valid(s) and s.has_meta(&"support")



static func build_k(s) -> float:
	return BUILD_K if is_one(s) else 1.0
