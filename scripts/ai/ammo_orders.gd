extends RefCounted




































static var on: bool = not UserArgs.args.has("--noammoorders")


const KEEP: = -1





static func sync(b) -> void :
	var sq = b.squad
	if sq == null or not is_instance_valid(sq):
		return
	var sid: int = sq.get_instance_id()
	if b.body.ammo_seen_id == sid and b.body.ammo_seen_rev == int(sq.ammo_rev):
		return
	b.body.ammo_seen_id = sid
	b.body.ammo_seen_rev = int(sq.ammo_rev)
	b.body.ammo_auto = bool(sq.ammo_auto)
	b.body.ammo_save = bool(sq.ammo_save)




static func set_men(men: Array, auto: int, save: int) -> void :
	for m in men:
		var s = m.body if m is SoldierBrain else m
		if s == null or not is_instance_valid(s) or not (s is Soldier):
			continue
		if auto != KEEP:
			s.ammo_auto = auto != 0
		if save != KEEP:
			s.ammo_save = save != 0


		var b = s.brain
		if b != null and b is SoldierBrain and b.squad != null and is_instance_valid(b.squad):
			s.ammo_seen_id = b.squad.get_instance_id()
			s.ammo_seen_rev = int(b.squad.ammo_rev)



static func set_squad(sq, auto: int, save: int) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	if auto != KEEP:
		sq.ammo_auto = auto != 0
	if save != KEEP:
		sq.ammo_save = save != 0
	sq.ammo_rev = int(sq.ammo_rev) + 1
	for b in sq.members:
		if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body):
			b.body.ammo_auto = bool(sq.ammo_auto)
			b.body.ammo_save = bool(sq.ammo_save)
			b.body.ammo_seen_id = sq.get_instance_id()
			b.body.ammo_seen_rev = int(sq.ammo_rev)



static func set_hull(v, auto: int, save: int) -> void :
	if v != null and is_instance_valid(v) and HowitzerLauncher.gun_switch_on and v.get("launcher") is HowitzerLauncher:
		if auto != KEEP:
			v.launcher.auto_rearm = auto != 0
		return
	if v == null or not is_instance_valid(v) or v.get("hull_ammo") == null:
		return
	var h = v.hull_ammo
	if auto != KEEP:
		h.auto = auto != 0
	if save != KEEP:
		h.save = save != 0




static func hold(x) -> void :
	var until: = Time.get_ticks_msec() + 1500
	if x is Squad:
		x.ammo_hold = until
		for b in x.members:
			if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body):
				b.body.ammo_hold = until
	elif x is Soldier:
		x.ammo_hold = until
	elif x is Vehicle and x.hull_ammo != null:
		x.hull_ammo.hold_until = until




static func state_of(x) -> Dictionary:
	if not on or x == null or not is_instance_valid(x):
		return {}
	if x is Squad:
		return {"auto": bool(x.ammo_auto), "save": bool(x.ammo_save)}
	if x is SoldierBrain:
		x = x.body
	if x is Soldier:
		if x.cls == null or x.dead:
			return {}
		return {"auto": bool(x.ammo_auto), "save": bool(x.ammo_save)}
	if x is Vehicle and x.get("hull_ammo") != null:
		return {"auto": bool(x.hull_ammo.auto), "save": bool(x.hull_ammo.save)}

	if x is Vehicle and HowitzerLauncher.gun_switch_on and x.get("launcher") is HowitzerLauncher:
		return {"auto": bool(x.launcher.auto_rearm), "save": false, "only_auto": true}
	return {}
