class_name CloseAssault
extends RefCounted



























const EVERY: = 3.0
const REACH: = 140.0
const BEATEN_SUPP: = 0.45
const BEATEN_DRY: = 0.6
const BEATEN_MORALE: = 0.35
const ODDS: = 1.25
const FIT_DRY: = 0.5
const FIT_SUPP: = 0.4
const MIN_STANDING: = 3
const REGIVE_MOVED: = 25.0
const REGIVE_AFTER: = 30.0
const PROMPT_GAP: = 120.0
const HULL_MEN: = 3.0
const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")

static var enabled: bool = not UserArgs.args.has("--nocloseassault")

var _t: = 0.0

var _on: = {}

var _said: = {}
var assaults: = 0
var prompts: = 0


func tick(c, delta: float) -> void :
	if not enabled or c.live < 0 or c.war == null:
		return
	_t += delta
	if _t < EVERY:
		return
	_t = 0.0
	var w: CampaignWar = c.war
	var st: = {}
	for id in c._men_of.keys():
		var u: CampaignUnit = w.unit(int(id))
		if u == null or not u.live or u.empty():
			continue
		st[int(id)] = _state(c, u)
	for id in st:
		var s: Dictionary = st[id]
		var u: CampaignUnit = s.u
		if int(s.standing) < MIN_STANDING or float(s.dry) >= FIT_DRY or float(s.supp) >= FIT_SUPP:
			continue
		if u.air or u.indirect() or u.kind == CampaignUnit.Kind.AMMO or u.kind == CampaignUnit.Kind.RECON\
		or u.kind == CampaignUnit.Kind.RADAR or u.kind == CampaignUnit.Kind.AA or u.ride != "":
			continue
		var best: Dictionary = {}
		var best_d: = REACH
		for eid in st:
			var e: Dictionary = st[eid]
			var eu: CampaignUnit = e.u
			if eu.side == u.side or int(e.standing) <= 0 or not _beaten(e):
				continue
			var d: float = (s.mid as Vector3).distance_to(e.mid)
			if d > best_d or float(s.weight) < ODDS * float(e.weight):
				continue
			best_d = d
			best = e
		if best.is_empty():
			continue
		if w.ai_buys(u.side):
			_assault(c, u, best)
		elif c.game.human_team(u.side):
			_prompt(c, u, best)




func _state(c, u: CampaignUnit) -> Dictionary:
	var standing: = 0
	var dry: = 0
	var supp: = 0.0
	var sum: = Vector3.ZERO
	var n: = 0
	for b in c._men_of.get(u.id, []):
		if not is_instance_valid(b) or b.dead or b.downed or b.surrendered or b.retired:
			continue
		standing += 1
		if b.dry():
			dry += 1
		supp += float(b.suppression)
		sum += b.global_position
		n += 1
	var hulls: = 0
	for v in c._hulls_of.get(u.id, []):
		if is_instance_valid(v) and not v.dead:
			hulls += 1
			sum += v.global_position
			n += 1
	return {"u": u, "standing": standing, "dry": float(dry) / float(maxi(standing, 1)), 
		"supp": supp / float(maxi(standing, 1)), "mid": sum / float(maxi(n, 1)), "hulls": hulls, 
		"weight": float(standing) + HULL_MEN * float(hulls)}


static func _beaten(e: Dictionary) -> bool:
	if float(e.supp) >= BEATEN_SUPP or float(e.dry) >= BEATEN_DRY:
		return true
	return (e.u as CampaignUnit).morale <= BEATEN_MORALE


func _assault(c, u: CampaignUnit, e: Dictionary) -> void :
	var to: Vector3 = e.mid
	var eu: CampaignUnit = e.u
	var now: float = c.war.clock
	var had: Dictionary = _on.get(u.id, {})
	if not had.is_empty() and int(had.foe) == eu.id and (had.at as Vector3).distance_to(to) < REGIVE_MOVED\
	and now - float(had.t) < REGIVE_AFTER:
		return
	var sq = c._squad_of.get(u.id)
	if sq == null or not is_instance_valid(sq):
		return
	var brains: Array = sq.alive()
	if brains.is_empty():
		return


	c.war.send(u, CampaignUnit.Order.ATTACK, c.front.front_of(c.live, to))
	FIELD_ORDER.give_attack(c.game, u.side, brains, [sq], to)
	c._live._given[u.id] = {"kind": "attack", "at": to, "goal": u.goal, "close": true}
	_on[u.id] = {"foe": eu.id, "at": to, "t": now}
	assaults += 1
	if assaults <= 40 or assaults % 20 == 0:
		print("[close] %s closes on %s: %d standing, %.0f%% dry, suppressed %.2f" % [u.label, eu.label, 
			int(e.standing), float(e.dry) * 100.0, float(e.supp)])


func _prompt(c, u: CampaignUnit, e: Dictionary) -> void :
	var now: float = c.war.clock
	if now - float(_said.get(u.id, - INF)) < PROMPT_GAP:
		return
	_said[u.id] = now
	prompts += 1
	var what: = "breaking"
	if float(e.dry) >= BEATEN_DRY:
		what = "out of ammunition"
	elif float(e.supp) >= BEATEN_SUPP:
		what = "pinned down"
	c.war.say(u.side, "%s: they're %s in front of us, %d of them. Say the word and we'll take them." % [
		u.label, what, int(e.standing)], u.pos)
	PlayLog.note("CLOSE", "%s could take %s (%s)" % [u.label, (e.u as CampaignUnit).label, what])
