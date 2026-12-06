class_name NoteMen
extends RefCounted













static var on: = not UserArgs.args.has("--nonotemen")
const LIMIT: = 60

const ACTS: = ["cqb_w", "lip_take_w", "run_cover_w", "drag_take_w", "scoot_w", "cover_take_w", "wall_take_w", 
	"blind_take_w", "aid_take_w", "aid_w", "idle_w", "hurt_w", "rope_w", "limp_w", "_daze_w", "lie_w", "_snap_w"]



static func of(g, cam: Camera3D) -> Array:
	var out: Array = []
	if not on or g == null or cam == null or g.get("soldiers") == null:
		return out
	var vp: = cam.get_viewport()
	var mid: = vp.get_visible_rect().size * 0.5 if vp != null else Vector2.ZERO
	var seen: Array = []
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var at: Vector3 = s.global_position + Vector3.UP
		if not cam.is_position_in_frustum(at):
			continue
		var px: = cam.unproject_position(at)
		seen.append([px.distance_squared_to(mid), s, px])
	seen.sort_custom( func(a, b): return a[0] < b[0])
	for i in mini(seen.size(), LIMIT):
		out.append(_man(seen[i][1], seen[i][2], cam))
	return out


static func _r(v: float, step: = 0.01) -> float:
	return snappedf(v, step)


static func _man(s, px: Vector2, cam: Camera3D) -> Dictionary:
	var pos: Vector3 = s.global_position
	var real: Vector3 = s.get_real_velocity()
	var fed: Vector3 = s.get("_planar_velocity") if s.get("_planar_velocity") != null else Vector3.ZERO
	var d: = {
		"name": String(s.name), 
		"team": int(s.team), 
		"at": [_r(pos.x, 0.1), _r(pos.y), _r(pos.z, 0.1)], 
		"screen": [int(px.x), int(px.y)], 
		"camera_m": _r(cam.global_position.distance_to(pos), 0.1), 
		"went": _r(Vector2(real.x, real.z).length()), 
		"legs_fed": _r(Vector2(fed.x, fed.z).length()), 
		"hp": _r(float(s.hp), 0.1), 
		"downed": bool(s.downed), 
		"puppet": bool(s.net_puppet), 
	}


	var cls = s.get("cls")
	if cls != null:
		d["kind"] = str(SoldierClass.Kind.keys()[int(cls.kind)]) if int(cls.kind) < SoldierClass.Kind.size() else str(cls.kind)
		d["bipod"] = bool(cls.has_bipod)
	var pp = s.get("_pose")
	var rn = pp.get("rifle_node") if pp != null else null
	if rn != null and is_instance_valid(rn):
		d["weapon_shown"] = bool(rn.is_visible_in_tree())
		d["weapon_off_m"] = _r((rn.global_position - (pos + Vector3.UP)).length())
	else:
		d["weapon_shown"] = false
	d["firing"] = float(s.get("_fire_cd")) > 0.0
	d["blind_fire"] = bool(s.blind_fire)
	d["on_gun"] = s.get("on_gun") != null
	d["carrier"] = String(s.carrier.name) if s.get("carrier") != null and is_instance_valid(s.carrier) else ""
	var b = s.get("brain")
	if b != null and is_instance_valid(b):
		var st: = int(b.state)
		d["state"] = str(SoldierBrain.State.keys()[st]) if st >= 0 and st < SoldierBrain.State.size() else str(st)
		d["obeying"] = bool(b._obeying())
		var sq = b.get("squad")
		if sq != null and is_instance_valid(sq):
			d["squad"] = String(sq.name)
			d["squad_cmd"] = str(Squad.Cmd.keys()[int(sq.cmd)])
	var acts: = {}
	var p = s.get("_pose")
	if p != null:
		for f in ACTS:
			var w = p.get(f)
			if w != null and float(w) > 0.01:
				acts[f] = _r(float(w))
		d["kneel"] = _r(float(p.kneel))
		d["gait"] = _r(float(p.gait))
	d["acts"] = acts
	d["crouch"] = _r(float(s.crouch_amount))
	d["stride"] = s.get("_lod_stride")
	d["anim_on"] = s.get("_anim_on")
	d["traverse"] = int(s.trench_traverse)
	d["blast"] = str(Soldier.Blast.keys()[int(s.blast_state)])
	if bool(s.aiding) or s.get("aid_body") != null:
		var aid: = {"aiding": bool(s.aiding), "act": str(SelfAid.Act.keys()[int(s.aid_act)]) if int(s.aid_act) < SelfAid.Act.size() else str(s.aid_act), 
			"t": _r(float(s.aid_t))}
		var ab = s.get("aid_body")
		if ab != null:
			aid["take_w"] = _r(float(ab.w))
			aid["owns"] = bool(ab.owns)
			aid["out_owed"] = bool(ab.get("_hand_out_due"))
		d["bandage"] = aid
	var db = s.get("drag_body")
	if db != null and int(db.act) != 0:
		d["drag"] = "%s%s" % [str(Soldier.DRAG_BODY.Act.keys()[int(db.act)]), " mate" if bool(db.mate) else ""]
	var rc = s.get("run_cover")
	if rc != null and int(rc.act) != 0:
		d["run_cover"] = str(Soldier.RUN_COVER_BODY.Act.keys()[int(rc.act)])
	return d
