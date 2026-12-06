class_name RadioFront
extends RefCounted




























const READ_EVERY: = 0.4


const FIGHT_GAP: = Vector2(3.5, 8.0)

const FIGHT_WAR_S: = 8.0

const NEAR: = 120.0



const WORDS: = [
	[["front command: operation"], &"hq_attack", true], 
	[["front command: the enemy is massing"], &"hq_hold", true], 
	[["front command:"], &"hq_ready", true], [["supreme command"], &"hq_advance", true], 
	[["h-hour"], &"hq_attack", true], [["called off"], &"hq_fall_back", true], 
	[["has stalled"], &"status_bad", false], [["has broken through"], &"objective_taken", false], 
	[["pocket", "closed"], &"objective_taken", false], [["objective", "taken"], &"objective_taken", false], 
	[["they are in our line"], &"contact", false], [["counterattacking"], &"hq_attack", true], 
	[["attacking at"], &"hq_attack", true], [["going in at"], &"hq_attack", true], 
	[["has been overrun"], &"objective_lost", false], [["is lost"], &"objective_lost", false], 
	[["lost."], &"objective_lost", false], [["the way back is cut"], &"need_backup", false], 
	[["is cut off"], &"need_backup", false], [["has broken"], &"fall_back", false], 
	[["found a way back"], &"fall_back", false], [["has rallied"], &"regroup", false], 
	[["has surrendered"], &"surrender", false], [["is giving up"], &"surrender", false], 
	[["has finished training"], &"reinforced", false], [["has come into"], &"reinforced", false], 
	[["air strike", "bombs on target"], &"armour_kill", true], 
	[["air strike", "over the target in"], &"hq_ready", true], 
	[["radar has fixed"], &"contact", true], [["engineers have"], &"engineer", false], 
	[["low on fuel"], &"low_fuel", false], [["out of fuel"], &"low_fuel", false], 
	[["ammo dump", "empty"], &"ammo_out", false], [["of our men", "taken"], &"status_bad", false], 
	[["is ours"], &"objective_taken", false], [["ours again"], &"objective_taken", false], 
]


class Paper:
	extends RefCounted
	var id: = 0
	var side: = 0
	var label: = ""
	var kind: = 0
	var hull: = false
	var pos: = Vector2.ZERO
	var order: = 0
	var goal: = Vector2.INF
	var morale: = 1.0
	var men: = 1.0
	var live: = false

	var press: = 0.0
	var fighting: = false
	var next: = 0.0
	var bursts: = 0

	func is_hull() -> bool:
		return hull


var chatter = null
var _read_at: = - INF
var _held: Array = []
var _units: = {}
var _seen_t: = - INF


func _init(c) -> void :
	chatter = c


func clear() -> void :
	_held.clear()
	_units.clear()
	_seen_t = - INF


func _campaign():
	var c = chatter.game.get("campaign")
	return c if c != null and is_instance_valid(c) else null



func map_up() -> bool:
	var c = _campaign()
	if c == null:
		return false
	var m = c.get("map")
	return m != null and is_instance_valid(m) and m.shown()



func held() -> Array:
	return _held



func listen() -> Array:
	var out: Array = []
	var ids: = {}
	for u in _held:
		if u.live:
			ids[u.id] = true
	if ids.is_empty():
		return out
	for sq in chatter.game.squads:
		if not is_instance_valid(sq):
			continue
		for b in sq.members:
			if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body)\
			and b.body.has_meta(&"campaign_unit") and ids.has(int(b.body.get_meta(&"campaign_unit"))):
				out.append(sq)
				break
	return out



func tick(now: float, net: int) -> void :
	var c = _campaign()
	if c == null or (c.snap as Dictionary).is_empty():
		return
	if now - _read_at >= READ_EVERY:
		_read_at = now
		_read(c, now)
	if net == RadioChatter.Net.COMMAND:
		_war_lines(c)
		return
	for u in _held:
		if not u.live:
			_paper(u, now)


func _read(c, now: float) -> void :
	var snap: Dictionary = c.snap
	var m = c.get("map")
	var ids: Array = m.get("_sel") if m != null and is_instance_valid(m) else []
	var held: Array = []
	var clock: = float(snap.get("clock", 0.0))
	for d in snap.get("units", []):
		var id: = int(d.get("id", -1))
		if not ids.has(id) or int(d.get("side", -1)) != int(c.player_side):
			continue
		var u: Paper = _units.get(id)
		var fresh: = u == null
		if fresh:
			u = Paper.new()
			u.id = id
			_units[id] = u
		var men: = float(d.get("men_now", 1.0))
		var order: = int(d.get("order", 0))
		var goal: Vector2 = d.get("goal", Vector2.INF)
		var was_order: = u.order
		var was_goal: = u.goal
		var was_men: = u.men
		var was_morale: = u.morale
		u.side = int(d.get("side", 0))
		u.label = String(d.get("label", ""))
		u.kind = int(d.get("kind", 0))
		u.hull = String(d.get("who", "")).ends_with("hulls")
		u.pos = d.get("pos", Vector2.ZERO)
		u.order = order
		u.goal = goal
		u.morale = float(d.get("morale", 1.0))
		u.men = men
		u.live = bool(d.get("live", false))
		var newly: = fresh or not _held.has(u)
		_pressure(snap, u, clock, newly)
		if newly:

			u.next = now + 2.0
			chatter.paper_line(u, &"select", 4, true)
		elif not u.live:
			if order != was_order or goal != was_goal:
				var mo: StringName = &"ack_attack" if order == CampaignUnit.Order.ATTACK else (&"fall_back"
					if order == CampaignUnit.Order.WITHDRAW else (&"ack_hold" if order == CampaignUnit.Order.HOLD
					else &"ack_move"))
				chatter.paper_line(u, mo, 4, true)
			if men < was_men - 0.001:
				chatter.paper_line(u, &"man_down", 5, false)
			if u.morale < 0.25 and was_morale >= 0.25:
				chatter.paper_line(u, &"fall_back", 5, false)
		held.append(u)
	_held = held




func _pressure(snap: Dictionary, u: Paper, clock: float, newly: = false) -> void :
	var lines: = 0
	var mine: = 0
	for f in snap.get("fire", []):
		if clock - float(f.get("t", - INF)) > FIGHT_WAR_S:
			continue
		if int(f.get("side", -1)) != u.side and (f.get("b", Vector2.INF) as Vector2).distance_to(u.pos) < NEAR:
			lines += 1
		elif int(f.get("side", -1)) == u.side and (f.get("a", Vector2.INF) as Vector2).distance_to(u.pos) < NEAR:
			mine += 1
	var bursts: = 0
	var heavy: = false
	for f in snap.get("fights", []):
		if clock - float(f.get("t", - INF)) > 3.0 or int(f.get("side", -1)) == u.side:
			continue
		if (f.get("pos", Vector2.INF) as Vector2).distance_to(u.pos) < NEAR:
			bursts += 1
			heavy = heavy or bool(f.get("heavy", false))
	u.press = clampf(0.12 * float(lines) + 0.2 * float(bursts) + (0.3 if u.morale < 0.4 else 0.0), 0.0, 1.0)
	u.fighting = lines > 0 or mine > 0 or bursts > 0
	if bursts > u.bursts:
		chatter.paper_stress(u, 0.15 * float(bursts - u.bursts), heavy)

		if heavy and bursts - u.bursts >= 2 and not u.live and not newly:
			chatter.paper_line(u, &"incoming", 5, false)
	u.bursts = bursts
	if u.fighting:
		chatter.paper_stress(u, 0.04 + 0.06 * u.press, false)



func _paper(u: Paper, now: float) -> void :
	if now < u.next:
		return
	u.next = now + lerpf(FIGHT_GAP.y, FIGHT_GAP.x, u.press) * (1.0 if u.fighting else 8.0)
	var r: float = chatter._rng.randf()
	if not u.fighting:
		if r < 0.25:
			chatter.paper_line(u, &"idle", 1, false)
		return
	var m: StringName = &"contact"
	if u.press > 0.65:
		m = [&"heavy_fire", &"taking_fire", &"need_backup", &"suppress"][int(r * 4.0) % 4]
	elif u.morale < 0.4:
		m = [&"need_backup", &"heavy_fire", &"fall_back"][int(r * 3.0) % 3]
	elif u.order == CampaignUnit.Order.ATTACK:
		m = [&"moving", &"assault", &"suppress", &"contact", &"covering"][int(r * 5.0) % 5]
	else:
		m = [&"contact", &"taking_fire", &"suppress", &"covering", &"hold"][int(r * 5.0) % 5]
	chatter.paper_line(u, m, 3, false)




func _war_lines(c) -> void :
	var snap: Dictionary = c.snap
	var lines: Array = snap.get("radio", [])
	if _seen_t == - INF:
		_seen_t = float(lines[lines.size() - 1].get("t", 0.0)) if not lines.is_empty() else 0.0
		return
	for e in lines:
		var t: = float(e.get("t", - INF))
		if t <= _seen_t:
			continue
		_seen_t = t
		if int(e.get("side", -1)) != int(c.player_side):
			continue
		var text: = String(e.get("text", "")).to_lower()


		if text.contains(" is promoted "):
			chatter.general_promoted(&"rank_general" if text.contains("brigadier") else (&"rank_colonel"
				if text.contains("colonel") else &"rank_major"))
			continue
		for w in WORDS:
			var all: = true
			for word in w[0]:
				if not text.contains(String(word)):
					all = false
					break
			if all:
				chatter.war_line(_nearest(snap, int(e.side), e.get("pos")), w[1], bool(w[2]), text)
				break



func _nearest(snap: Dictionary, side: int, at) -> Paper:
	if not (at is Vector2):
		return null
	var best = null
	var bd: = 900.0
	for d in snap.get("units", []):
		if int(d.get("side", -1)) != side:
			continue
		var dd: float = (d.get("pos", Vector2.INF) as Vector2).distance_to(at)
		if dd < bd:
			bd = dd
			best = d
	if best == null:
		return null
	var id: = int(best.get("id", -1))
	var u: Paper = _units.get(id)
	if u == null:
		u = Paper.new()
		u.id = id
		u.side = side
		u.label = String(best.get("label", ""))
		u.kind = int(best.get("kind", 0))
		u.hull = String(best.get("who", "")).ends_with("hulls")
		_units[id] = u
	return u






static func din(rig: RadioRig, game, u, secs: float, west: bool, rng: RandomNumberGenerator) -> void :
	var a = game.get("audio")
	if a == null or a.gunfire == null:
		return
	var press: float = clampf(float(u.press) + 0.3, 0.0, 1.0)
	var n: = int(secs * lerpf(2.0, 9.0, press))
	var own: = Gunfire.Fam.R556 if west else Gunfire.Fam.AK
	var foe: = Gunfire.Fam.AK if west else Gunfire.Fam.R556
	for i in n:
		var close: = rng.randf() < 0.55
		var d: = rng.randf_range(3.0, 15.0) if close else rng.randf_range(60.0, 320.0)
		var fam: int = own if close else foe
		var k: = rng.randi()
		rig.bleed( func(): return a.gunfire.radio_fam(fam, d, k), 
			clampf(2.0 - 17.0 * log(maxf(d, 3.0) / 3.0) / log(10.0), -34.0, 2.0), 
			rng.randf_range(0.05, secs))
	if press > 0.5:
		var kb: = rng.randi()
		var db: = rng.randf_range(80.0, 300.0)
		rig.bleed( func(): return a.gunfire.radio_boom(Game.Sfx.BLAST, -1, db, kb), -8.0, 
			rng.randf_range(0.2, secs))
