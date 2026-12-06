class_name SandboxSquads
extends RefCounted





















const UNIT_STATS: = preload("res://scripts/ui/unit_stats.gd")

const ROWS: = 9
const ROW_H: = 17.0

const COLS: = [0.0, 24.0, 64.0, 140.0, 206.0, 246.0, 282.0]

const K0: = &"sandbox_k0"



static func number_of(game: Node, sq) -> int:
	if int(sq.callsign) > 0:
		return int(sq.callsign)
	var n: = 0
	for o in game.squads:
		if is_instance_valid(o) and o.team == sq.team and not o.medical:
			n += 1
			if o == sq:
				return n
	return 0



static func mark_start(game: Node) -> void :
	for s in game.soldiers:
		if is_instance_valid(s) and s.record != null:
			s.record.set_meta(K0, int(s.record.downs) + int(s.record.hulls))


static func _kills(s: Soldier) -> int:
	if s.record == null:
		return 0
	var now: = int(s.record.downs) + int(s.record.hulls)
	if not s.record.has_meta(K0):
		s.record.set_meta(K0, now)
	return now - int(s.record.get_meta(K0))



static func commander(game: Node, sb, t: int) -> Dictionary:
	var gen = sb.general if sb != null else null
	var sd = gen.sides.get(t) if gen != null and is_instance_valid(gen) else null
	var out: = {"who": "", "phase": "", "why": "", "lines": []}
	if sd == null:
		if SandboxGoals.holds(game.cfg, t):
			out.who = "NO GENERAL"
			out.phase = "HOLD"
			out.why = "every section fights where it stands"
		elif game.human_team(t):
			out.who = "A PERSON COMMANDS IT"
			out.phase = "YOURS" if t == game.player_team else "A PLAYER'S"
			out.why = "every section to its own plan until it is told"
		else:
			out.who = "NO GENERAL"
			out.phase = "ON ITS OWN"
		return out
	var now: float = gen._now()
	out.who = "THE GENERAL"
	out.phase = String(FieldGeneral.PHASE_NAME[int(sd.phase)])
	out.why = String(sd.why)
	var lines: Array = out.lines
	lines.append(["IN THIS PHASE", "%d S" % int(now - float(sd.phase_t))])
	lines.append(["ODDS AS IT READS THEM", "%.1f   %d v %d" % [float(sd.ratio), roundi(float(sd.ours)), 
		roundi(float(sd.theirs))]])
	var c: Vector3 = gen._centre(sd)
	if sd.attack_at != Vector3.INF and c != Vector3.INF:
		lines.append(["OBJECTIVE", "%d M OFF" % roundi(Vector2(sd.attack_at.x - c.x, sd.attack_at.z - c.z).length())])
	else:
		lines.append(["OBJECTIVE", "NONE KNOWN"])
	lines.append(["ENEMY IT KNOWS OF", str((sd.seen as Dictionary).size())])
	var troop: = 0
	for v in sd.troop:
		if is_instance_valid(v) and not v.dead:
			troop += 1
	lines.append(["HULLS IN ITS OWN HAND", str(troop)])
	if not (sd.route as Array).is_empty():
		lines.append(["WAYPOINTS", "%d OF %d" % [mini(int(sd.route_i) + 1, sd.route.size()), sd.route.size()]])
	return out



static func rows(game: Node, sb, t: int) -> Array:
	var gen = sb.general if sb != null else null
	var sd = gen.sides.get(t) if gen != null and is_instance_valid(gen) else null
	var out: Array = []
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != t or sq.medical:
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue
		var id: int = sq.get_instance_id()
		var job: = ""
		var job_col: Color = Dossier.DIM
		if sd != null and gen.in_hand.has(id):
			job = "IN HAND"
			job_col = CommandLayer.MAN_COL
		elif sd != null and sd.roles.has(id):
			var role: = int(sd.roles[id])
			job = String(FieldGeneral.ROLE_NAME[role])
			job_col = SandboxView.ROLE_COL[role % SandboxView.ROLE_COL.size()]
		elif sd != null and sq == sd.support:
			job = "SUPPORT"
		else:
			job = String(Squad.CMD_NAME[int(sq.cmd)])
		var supp: = 0.0
		var ammo: = 0.0
		var k: = 0
		for m in live:
			var s: Soldier = m.body
			supp += s.suppression
			var per: int = maxi(s.cls.mag_size, 1)
			ammo += clampf(float(s.ammo + s.spare_mags * per) / float(per * (s.cls.mags + 1)), 0.0, 1.0)
		for m in sq.members:
			if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
				k += _kills(m.body)
		var n: = float(live.size())
		out.append({"sq": sq, "no": number_of(game, sq), "men": live.size(), "of": sq.members.size(), 
			"job": job, "job_col": job_col, "plan": sq.plan_name(), "contact": sq.in_contact(), 
			"supp": supp / n, "ammo": ammo / n, "k": k, "l": sq.members.size() - live.size()})
	out.sort_custom( func(a, b): return int(a.no) < int(b.no))
	return out



static func mind_of(game: Node, s: Soldier) -> Array:
	var out: Array = []
	var b = s.brain
	if b == null or not is_instance_valid(b):
		return out
	var word: String = b.status_word()
	out.append(["DOING", b.state_name() + ("   " + word if word != "" and word != b.state_name() else "")])
	if b.suspended:
		out.append(["HIS MIND", "OFF" if SandboxTest.ai_off(s) else "HELD", Dossier.WARN])
	out.append(["LAST MOVED BECAUSE", String(b._why).to_upper() if String(b._why) != "?" else "-"])
	var t = b._target
	if t != null and is_instance_valid(t) and not t.dead:
		out.append(["SHOOTING AT", "%s   %d M" % [UNIT_STATS.class_word(t.cls.kind), 
			roundi(s.global_position.distance_to(t.global_position))], SandboxView.FIRE_COL])
	else:
		out.append(["SHOOTING AT", "NOBODY"])
	var seen: = 0
	var heard: = 0
	for c in b.contacts.values():
		if c.visible:
			seen += 1
		else:
			heard += 1
	out.append(["ENEMY KNOWN", "%d SEEN   %d REMEMBERED" % [seen, heard]])
	out.append(["SUPPRESSION", "%d%%%s" % [roundi(s.suppression * 100.0), "   PINNED" if b._pinned else ""]])
	out.append(["ROUNDS", "%d IN   %d MAGS   %d NADES%s" % [s.ammo, s.spare_mags, s.grenades, 
		("   %d ROCKETS" % s.rockets) if s.cls.rockets > 0 else ""]])
	var hurt: = "%d%%" % roundi(s.hp / Soldier.MAX_HP * 100.0)
	if s.hit_limp > 0.0 or s.limp_w > 0.01:
		hurt += "   LIMPING"
	if SandboxTest.on and SandboxTest.guarded(s):
		hurt += "   INVINCIBLE"
	out.append(["HEALTH", hurt])
	out.append(["LOOKS / THINKS EVERY", "%.2f S / %.2f S" % [b._perception_interval(), b._think_interval()]])
	if b.order_at != Vector3.INF:
		out.append(["HIS ORDER", "%d M OFF" % roundi(s.global_position.distance_to(b.order_at)), CommandLayer.MAN_COL])
	var sq = b.squad
	if sq != null and is_instance_valid(sq):
		out.append(["HIS SQUAD", "SQ %d   %s   %s" % [number_of(game, sq), Squad.CMD_NAME[int(sq.cmd)], 
			sq.plan_name()]])
	return out



static func hull_of(v: Vehicle) -> Array:
	var out: Array = []
	out.append(["HEALTH", "%d%%" % roundi(v.hp / maxf(v.max_hp(), 1.0) * 100.0)])
	var crew: = "WHOLE"
	if v.crew != null and is_instance_valid(v.crew) and v.crew.status() != "":
		crew = v.crew.status()
	out.append(["CREW", crew, Dossier.WARN if crew != "WHOLE" else null])
	out.append(["RUNNING GEAR", "DAMAGED" if v.gear_damaged() else "WHOLE", Dossier.WARN if v.gear_damaged() else null])
	if SandboxTest.on and SandboxTest.ai_off(v):
		out.append(["ITS MIND", "OFF", Dossier.WARN])
	var t = v._target
	if t != null and is_instance_valid(t) and not t.dead:
		out.append(["SHOOTING AT", "%s   %d M" % [UNIT_STATS.class_word(t.cls.kind), 
			roundi(v.global_position.distance_to(t.global_position))], SandboxView.FIRE_COL])
	if v.dest != Vector3.INF:
		out.append(["DRIVING TO", "%d M OFF" % roundi(Vector2(v.dest.x - v.global_position.x, 
			v.dest.z - v.global_position.z).length())])
	out.append(["DRIVEN BY", "YOU" if v.player else "THE AI"])
	return out
