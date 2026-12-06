class_name FrontSf
extends RefCounted























static var _mx: = Mutex.new()

static var _asked: Array = []

static var pending: = {}

static var field: = {}
static var _places: = {}

static var dropped: = 0
static var woken: = 0
static var ai_trained: = 0
static var ai_dropped: = 0
static var refused: = {}



const AI_AFTER_S: = 420.0
const AI_RICH_K: = 1.4

const AI_STEP: = 25.0


static func sf_def() -> int:
	return CampaignBook.i().unit_index(SpecialForces.BOOK_ID)


static func is_def(d: Dictionary) -> bool:
	return String(d.get("id", "")) == SpecialForces.BOOK_ID






static func held_by(war, side: int, force: = -1) -> bool:
	var di: = sf_def()
	if di < 0 or war == null:
		return false
	var eco = war.system("economy")
	if eco != null:
		for q in eco.queue[side]:
			if int(q.def) == di and (force < 0 or int(q.get("force", 0)) == force):
				return true
	var fr: = FrontReserve.of(war)
	if fr != null:
		for r in fr.held[side]:
			if int(r.def) == di and (force < 0 or int(r.force) == force):
				return true
	var out: = false
	_mx.lock()
	for k in pending:
		var p: Dictionary = pending[k]
		if int(p.side) == side and (force < 0 or int(p.force) == force):
			out = true
	for uid in field.keys():
		var u = war.unit(int(uid))
		if u == null or u.empty():
			continue
		var f: Dictionary = field[uid]
		if int(f.side) == side and (force < 0 or int(f.force) == force):
			out = true
	_mx.unlock()
	return out



static func train_why(war, side: int, d: Dictionary) -> String:
	if not is_def(d):
		return ""
	if not SpecialForces.on:
		return "not in this war"
	var eco = war.system("economy")
	var force: = CampaignUnit.ordering_force if eco != null and eco.split(side) else -1
	if held_by(war, side, force):
		return "one team at a time"
	return ""




static func waiting(game: Node, team: int, force: = -1) -> bool:
	if game == null or not SpecialForces.on:
		return false
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or not (c.get("snap") is Dictionary):
		return false
	var sn: Dictionary = c.snap
	var di: = sf_def()
	var eco: Array = sn.get("economy", [])
	if team >= 0 and team < eco.size():
		for q in (eco[team] as Dictionary).get("queue", []):
			if int(q.get("def", -1)) == di and (force < 0 or int(q.get("force", 0)) == force):
				return true
	var res: Dictionary = sn.get("reserve", {})
	var held: Array = res.get("held", [])
	if team >= 0 and team < held.size():
		for r in held[team]:
			if String(r.get("id", "")) == SpecialForces.BOOK_ID and (force < 0 or int(r.get("force", 0)) == force):
				return true


	for u in sn.get("units", []):
		if int(u.get("side", -1)) == team and int(u.get("def", -1)) == di and float(u.get("men_now", 0.0)) > 0.0\
		and (force < 0 or int(u.get("force", 0)) == force):
			return true
	return false








static func take(fr: FrontReserve, side: int, mine: Array, at: Vector2, player: bool) -> Variant:
	var di: = sf_def()
	if di < 0:
		return null
	var sf_rows: Array = []
	for r in mine:
		if int(r.def) == di:
			sf_rows.append(r)
	if sf_rows.is_empty():
		return null
	var game = _game()
	var why: = "no battle to drop into"
	if game != null:
		var w: = _world(game, at)
		why = "no battle to drop into" if w == Vector3.INF else SpecialForces.why_not(game, side, w)
		if why == "":
			var row: Dictionary = sf_rows[0]
			var pd: = ParaDrop.ensure(game)
			why = "no aircraft" if pd == null else pd.call_down(side, int(row.force), w, true, true, di)
			if why == "":
				(fr.held[side] as Array).erase(row)
				mine.erase(row)
				var st: ParaDrop.Stick = pd.sticks[pd.sticks.size() - 1]
				_mx.lock()
				pending[st.id] = {"side": side, "force": int(row.force), "def": di, "player": player, "at2": at, 
					"group": int(row.get("group", 0))}
				_mx.unlock()
				dropped += 1
				fr.war.say(side, "Special forces on their way in by air.", at)
	if why != "":
		refused[why] = int(refused.get(why, 0)) + 1

		for r in sf_rows:
			mine.erase(r)
		return why if mine.is_empty() else null
	return "" if mine.is_empty() else null



static func _world(game: Node, at: Vector2) -> Vector3:
	var c = game.get("campaign")
	var o: = SpecialForces._front_origin(c)
	if o == Vector2.INF:
		return Vector3.INF
	return Vector3(at.x - o.x, 0.0, at.y - o.y)


static func _game() -> Node:
	var pd = ParaDrop.i
	if pd != null and is_instance_valid(pd) and pd.game != null:
		return pd.game
	var loop: = Engine.get_main_loop()
	if loop is SceneTree:
		for n in (loop as SceneTree).root.get_children():
			if n is Game:
				return n
	return null




static func landed(game: Node, st: ParaDrop.Stick) -> void :
	_mx.lock()
	var p: Dictionary = pending.get(st.id, {})
	pending.erase(st.id)
	_mx.unlock()
	if p.is_empty():
		return
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or c.get("war") == null:
		return
	c._sync()
	var war = c.war
	var side: = int(p.side)
	var at2: Vector2 = SpecialForces.world_to_front(game, st.at)
	if at2 == Vector2.INF:
		at2 = p.at2
	var u = war.add_unit_def(side, int(p.def), at2)
	if u == null:
		return
	u.force = int(p.force)
	ORDERED_SQUAD.mark(u)
	u.player_order = bool(p.player)
	if bool(p.player):
		u.held = true

	for man in u.men:
		var r: = SpecialForces.record_for(game, side, int(man.cls))
		man["rec"] = r.to_net()
	var fr: = FrontReserve.of(war)
	if fr != null:
		fr.deployed[side] = int(fr.deployed[side]) + 1
	war.post("trained", side, at2, {"unit": u.id, "def": u.def_id(), "group": int(p.get("group", 0))})
	_mx.lock()
	field[u.id] = {"side": side, "force": int(p.force)}
	_places[u.id] = {"spots": st.spots.duplicate(), "stick": st.id, "yaws": _yaws(st)}
	_mx.unlock()
	c._publish()


static func _yaws(st: ParaDrop.Stick) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	for c in st.chutes:
		out.append((c as ParaCanopy).yaw if c != null and is_instance_valid(c) else 0.0)
	return out


const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")



static func is_unit(u) -> bool:
	return u != null and String(u.def_id()) == SpecialForces.BOOK_ID




static func woke(c, u, sq: Squad) -> void :
	if not is_unit(u) or sq == null or not is_instance_valid(sq):
		return
	SpecialForces.mark(sq)
	var pl: Dictionary = _places.get(u.id, {})
	_places.erase(u.id)
	var pd = ParaDrop.i
	var spots: Array = pl.get("spots", [])
	var yaws: PackedFloat32Array = pl.get("yaws", PackedFloat32Array())
	var k: = 0
	for b in sq.alive():
		var s: Soldier = b.body
		if s == null or not is_instance_valid(s):
			continue
		SpecialForces.dress(s)
		if k < spots.size():
			var at: Vector3 = spots[k]
			var yaw: float = yaws[k] if k < yaws.size() else 0.0
			s.global_transform = Transform3D(Basis(Vector3.UP, yaw), at)
			s.velocity = Vector3.ZERO
			s.desired_facing = - s.global_transform.basis.z
			s.reset_physics_interpolation()
			if pd != null and is_instance_valid(pd):
				pd.land_take(s, k + int(pl.get("stick", 0)))
		k += 1
	woken += 1
	if pd != null and is_instance_valid(pd):
		pd.figures_down(int(pl.get("stick", -1)))






static func ai_step(war, side: int) -> void :
	if not SpecialForces.on or war == null or not war.ai_buys(side):
		return
	if float(war.clock) < AI_AFTER_S or held_by(war, side, -1):
		return
	var di: = sf_def()
	if di < 0:
		return
	var d: = CampaignBook.i().unit(di)
	if not CampaignBook.side_may(d, side):
		return
	var eco = war.system("economy")
	if eco == null:
		return
	var cost: Dictionary = d.get("cost", {})
	if eco.amount(side, "supply") < float(cost.get("supply", 0)) * AI_RICH_K\
	or eco.amount(side, "manpower") < float(cost.get("manpower", 0)) * 2.0:
		return
	var why = eco.order(side, "train", {"def": SpecialForces.BOOK_ID})
	if String(why) == "":
		ai_trained += 1
		war.say(side, "Special forces in training.", war.front.depots[side])




static func ai_take(fr: FrontReserve, side: int, rows: Array, want: Vector2) -> void :
	var di: = sf_def()
	for r in rows.duplicate():

		if int(r.def) != di or bool(r.get("lorry", false)):
			continue
		rows.erase(r)
		(fr.held[side] as Array).erase(r)
		_mx.lock()
		_asked.append({"side": side, "force": int(r.force), "def": di, "want": want, "row": r})
		_mx.unlock()




static func drain(game: Node) -> void :
	if _asked.is_empty():
		return
	_mx.lock()
	var asks: = _asked.duplicate()
	_asked.clear()
	_mx.unlock()
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or c.get("war") == null:
		return
	var pd: = ParaDrop.ensure(game)
	for a: Dictionary in asks:
		var side: = int(a.side)
		var zone: = _ai_zone(game, pd, side, a.want as Vector2)
		var why: = "nowhere to drop"
		if zone != Vector3.INF and pd != null:
			why = pd.call_down(side, int(a.force), zone, true, true, int(a.def))
		if why == "":
			var st: ParaDrop.Stick = pd.sticks[pd.sticks.size() - 1]
			_mx.lock()
			pending[st.id] = {"side": side, "force": int(a.force), "def": int(a.def), "player": false, 
				"at2": SpecialForces.world_to_front(game, zone), "group": 0}
			_mx.unlock()
			ai_dropped += 1
		else:
			refused[why] = int(refused.get(why, 0)) + 1
			c._sync()
			var fr: = FrontReserve.of(c.war)
			if fr != null:

				var row: Dictionary = a.row
				row["lorry"] = true
				(fr.held[side] as Array).append(row)






static func _ai_zone(game: Node, pd: ParaDrop, side: int, want: Vector2) -> Vector3:
	var w: = _world(game, want)
	if w == Vector3.INF or pd == null:
		return Vector3.INF
	var c = game.campaign
	var home2: Vector2 = c.war.front.depots[side] if c.get("war") != null else want
	var home: = _world(game, home2)
	var back: = Vector3(home.x - w.x, 0.0, home.z - w.z)
	var span: = back.length()
	back = back.normalized() if span > 1.0 else Vector3.FORWARD
	var side_v: = Vector3( - back.z, 0.0, back.x)
	var steps: = clampi(int(span / AI_STEP) + 1, 1, 80)
	for k in steps:
		for lat: float in [0.0, 35.0, -35.0]:
			var z: = w + back * (float(k) * AI_STEP) + side_v * lat
			z = Vector3(z.x, 0.0, z.z)
			if SpecialForces.why_not(game, side, z) == "" and pd._spots(z, SpecialForces.MEN).size() >= SpecialForces.MEN:
				return z
	return Vector3.INF



static func reset() -> void :
	_mx.lock()
	_asked.clear()
	pending.clear()
	field.clear()
	_places.clear()
	_mx.unlock()
