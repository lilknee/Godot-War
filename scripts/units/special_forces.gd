class_name SpecialForces
extends RefCounted






























static var on: bool = not UserArgs.args.has("--nosf")

static var test_fast: bool = UserArgs.args.has("--sftest")


const BOOK_ID: = "sf"
const MEN: = 5


const PRICE_K: = 6

const FOB_R: = 400.0

const BEHIND: = 150.0

const EDGE_KEEP: = 40.0

const ZONE_R: = 14.0

const GRADE: = Veterancy.GRADES - 1



static var making: = false

const GRENADES: = 2
const KIT_NADES: = 2
const SMOKES: = 2
const MAGS: = 10



static func side_has(team: int) -> bool:
	return on and Game.faction_of(team) != Faction.Kind.REBELS



static func frontlines(game: Node) -> bool:
	if game == null:
		return false
	var c = game.get("campaign")
	return c != null and is_instance_valid(c) and c.get("war") != null and int(c.get("live")) >= 0



static func book_def() -> Dictionary:
	var bk: = CampaignBook.i()
	var idx: = bk.unit_index(BOOK_ID)
	return bk.unit(idx) if idx >= 0 else {}






static func why_not(game: Node, team: int, at: Vector3) -> String:
	if not on or game == null or game.get("arena") == null or game.arena == null:
		return "NOT IN THIS MATCH"
	if not side_has(team):
		return "NO SPECIAL FORCES"
	var half: float = float(game.arena.half)
	if absf(at.x) > half - EDGE_KEEP or absf(at.z) > half - EDGE_KEEP:
		return "TOO NEAR THE MAP'S EDGE"
	if near_base(game, team, at):
		return ""
	if frontlines(game) and front_covers(game, team, at):
		return ""
	return "BEYOND REACH OF YOUR BASES" if not frontlines(game) else "TOO DEEP BEHIND THEIR LINES"



static func near_base(game: Node, team: int, at: Vector3) -> bool:
	for a: Vector3 in bases(game, team):
		if _flat(a, at) <= FOB_R:
			return true
	return false




static func bases(game: Node, team: int) -> Array:
	var out: Array = []
	if game == null:
		return out
	var sn = game.get("supply")
	if sn != null and sn.get("fobs") != null:
		for f in sn.fobs:
			if not is_instance_valid(f) or int(f.team) != team or not bool(f.built) or float(f.hp) <= 0.0:
				continue
			out.append(Vector3(f.global_position.x, 0.0, f.global_position.z))
	if frontlines(game):
		var c = game.campaign
		var sp: Dictionary = c.get("snap") if c.get("snap") is Dictionary else {}
		var o: = _front_origin(c)
		if o != Vector2.INF:
			for e in sp.get("fobs", []):
				if not (e is Dictionary) or int(e.get("side", -1)) != team:
					continue
				var p = e.get("pos", null)
				if p is Vector2:
					var w: = Vector3((p as Vector2).x - o.x, 0.0, (p as Vector2).y - o.y)
					if _flat(w, Vector3.ZERO) < float(game.arena.half) * 1.5:
						out.append(w)
	return out






static func _front_origin(c) -> Vector2:
	if c == null or not is_instance_valid(c) or c.get("front") == null or int(c.get("live")) < 0:
		return Vector2.INF
	return c.front.centre_of(int(c.live))



static func world_to_front(game: Node, at: Vector3) -> Vector2:
	var o: = _front_origin(game.get("campaign") if game != null else null)
	return Vector2.INF if o == Vector2.INF else Vector2(at.x + o.x, at.z + o.y)


static var _sight: = {}





static func front_covers(game: Node, team: int, at: Vector3) -> bool:
	var c = game.get("campaign") if game != null else null
	var p: = world_to_front(game, at)
	if p == Vector2.INF:
		return false
	var fs: FrontLineSight = _sight.get(team, null)
	if fs == null:
		fs = FrontLineSight.new(team)
		_sight[team] = fs
	if not fs.from_snap(c):
		return false
	return fs.covers(p, BEHIND)







static func live_team(game: Node, team: int, force: = -1) -> Squad:
	if game == null:
		return null


	if Net.puppet():
		return _puppet_field(game, team, force)
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != team or not sq.has_meta(&"sf"):
			continue
		if force >= 0 and SupplyNet.squad_force(sq) != force:
			continue
		for b in sq.members:
			if not is_instance_valid(b):
				continue
			var s = b.body
			if s != null and is_instance_valid(s) and not s.dead and not s.surrendered:
				return sq
	return null




static func busy(game: Node, team: int, force: = -1) -> bool:
	var pd = ParaDrop.i
	if pd != null and is_instance_valid(pd) and pd.busy(team, force):
		return true
	if live_team(game, team, force) != null:
		return true
	if frontlines(game) and FrontSf.waiting(game, team, force):
		return true
	return false



static func busy_words(game: Node, team: int, force: = -1) -> String:
	var pd = ParaDrop.i
	if pd != null and is_instance_valid(pd) and pd.busy(team, force):
		return "IN THE AIR"
	if live_team(game, team, force) != null:
		return "IN THE FIELD"
	if frontlines(game) and FrontSf.waiting(game, team, force):
		return "IN THE RESERVE"
	return ""






static func record_for(game: Node, team: int, kind: int) -> ServiceRecord:
	var r: = Veterancy.make_record(game, team, ServiceRecord.Trade.INFANTRY, kind)
	r.grade = GRADE
	r.xp = float(Veterancy.XP_AT[GRADE])
	r.discipline = maxf(r.discipline, 0.92)
	r.patience = maxf(r.patience, 1.2)
	r.aggression = maxf(r.aggression, 0.7)
	r.reaction = minf(r.reaction, 0.26)
	return r





static func raise(s: Soldier) -> void :
	if s == null or not is_instance_valid(s):
		return
	var r: ServiceRecord = s.record
	if r != null:
		r.grade = GRADE
		r.xp = maxf(r.xp, float(Veterancy.XP_AT[GRADE]))
		r.discipline = maxf(r.discipline, 0.92)
		r.patience = maxf(r.patience, 1.2)
		r.aggression = maxf(r.aggression, 0.7)
		r.reaction = minf(r.reaction, 0.26)
		Veterancy.apply(s, s.brain)
	dress(s)



static func dress(s: Soldier) -> void :
	if s == null or not is_instance_valid(s):
		return
	s.set_meta(&"sf", true)
	s.grenades = maxi(s.grenades, GRENADES)
	s.kit_nades = maxi(s.kit_nades, KIT_NADES)
	s.smokes = maxi(s.smokes, SMOKES)
	s.smokes_issued = maxi(s.smokes_issued, SMOKES)
	s.spare_mags = maxi(s.spare_mags, MAGS)



static func mark(sq: Squad) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	sq.set_meta(&"sf", true)
	for b in sq.alive():
		var s = b.body if b != null else null
		if s != null and is_instance_valid(s):
			s.set_meta(&"sf", true)


static func is_sf(s) -> bool:
	return s != null and is_instance_valid(s) and s.has_meta(&"sf")



static func _puppet_field(game: Node, team: int, force: = -1) -> Squad:
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.surrendered or int(s.team) != team:
			continue
		if force >= 0 and int(s.force) != force:
			continue
		if String(s.name).contains("_sf") and s.brain != null and is_instance_valid(s.brain) and s.brain.squad != null:
			return s.brain.squad
	return null


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
