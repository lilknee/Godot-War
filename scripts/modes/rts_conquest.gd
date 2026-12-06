class_name RtsConquest
extends Node

































static var off: = UserArgs.args.has("--noconquest")









static var old_rules: = UserArgs.args.has("--oldconquest")







const CLASSIC_SMALL: = 150
const CLASSIC_LARGE: = 150

const CLASSIC_BLEED_S: = 1800.0




static func classic(cfg) -> bool:
	return not old_rules and rts_on(cfg) and not (InfantryMode.enabled and bool(cfg.get("infantry")))




const FLAGS_ONE: = 3
const FLAGS_TWO: = 5
static var old_flags: = UserArgs.args.has("--oldconquestflags")

static var wire_flags: = -1





static func flags_wanted() -> int:
	if old_flags:
		return 0


	if Game.three_sides:
		return 0
	if wire_flags > 0 and Net.puppet():
		return wire_flags
	var most: = 1
	var s = Net.session
	var seats: Array = (s.side_forces as Array) if s != null else []
	if seats.size() >= 2:
		for v in seats:
			most = maxi(most, int(v))
	else:
		for v in SupplyNet._parse_stand_in():
			most = maxi(most, int(v))
	return FLAGS_TWO if most >= 2 else FLAGS_ONE


const TICKET_STEPS: = [200, 400, 600, 800]
const TICKETS_SMALL: = 250
const TICKETS_MEDIUM: = 400
const TICKETS_LARGE: = 500

const CAPTURE_S: = 40.0

const PER_MAN: = 0.25
const SPEED_MAX: = 3.0

const DRAIN: = 0.5


const BLEED_FULL_S: = 360.0
const MAN_COST: = 1.0
const BASE_COST: = 25.0

const LOW_SHARE: = 0.25

var game: Node = null
var net: Node = null
var start: = float(TICKETS_MEDIUM)
var tickets: Array[float] = [0.0, 0.0]

var bleed: Array[float] = [0.0, 0.0]

var lost: Array = [{"men": 0, "hulls": 0, "bases": 0, "bled": 0.0}, {"men": 0, "hulls": 0, "bases": 0, "bled": 0.0}]

var out: = -1

var _charged: = {}

var _out_said: = {}
var _low_said: Array[bool] = [false, false]
var _lead: = -2
var _hull_t: = 0.0

var _classic: = false

var _log_t: = 0.0
var _clock: = 0.0
static var _log: = UserArgs.args.has("--log")

var hud: ConquestHud = null

signal news(words: String, tone: int)
enum Tone{OURS, THEIRS, NEUTRAL}






class TownMark:
	extends RefCounted
	var letter: = ""
	var word: = ""
	var at: = Vector3.ZERO
	var sector: = -1
	var holder: = -1
	var capture_team: = -1
	var capture_t: = 0.0

	func contested() -> bool:
		return false


var _town_flags: Array = []



static func on(cfg) -> bool:
	return rts_on(cfg) or front_on(cfg)



static func rts_on(cfg) -> bool:
	return not off and cfg != null and int(cfg.mode) == MatchConfig.Mode.RTS\
	and int(cfg.get("rts_rules")) == MatchConfig.RtsRules.CONQUEST and not bool(cfg.backdrop)













static var front_off: = UserArgs.args.has("--nofrontconquest")

static var front_saved: Array = []
static func front_on(cfg) -> bool:
	return not off and not front_off and cfg != null and int(cfg.mode) == MatchConfig.Mode.CAMPAIGN\
	and bool(cfg.get("campaign_conquest")) and OneMapFront.on and not CityAssault.on and not bool(cfg.backdrop)



static func of(g: Node) -> RtsConquest:
	if g == null:
		return null
	var s = g.get("supply")
	if s == null or not is_instance_valid(s):
		return null
	var c = s.get("rts_conquest")
	return c as RtsConquest if c != null and is_instance_valid(c) else null



static func start_tickets(cfg, half: float) -> int:
	var t: = int(cfg.get("rts_tickets")) if cfg != null else 0
	if t > 0:
		return t

	if classic(cfg):
		return CLASSIC_SMALL if half < 360.0 else CLASSIC_LARGE
	if half < 360.0:
		return TICKETS_SMALL
	if half < 820.0:
		return TICKETS_MEDIUM
	return TICKETS_LARGE


func setup(n: Node) -> void :
	net = n
	game = n.game
	_classic = classic(game.get("cfg"))
	var half: float = float(game.arena.half) if game.arena != null else 500.0
	start = float(start_tickets(game.cfg, half))

	var sides: int = maxi(int(game.cfg.teams), 2) if game.get("cfg") != null else 2
	tickets.clear()
	bleed.clear()
	lost.clear()
	_low_said.clear()
	for _t in sides:
		tickets.append(start)
		bleed.append(0.0)
		lost.append({"men": 0, "hulls": 0, "bases": 0, "bled": 0.0})
		_low_said.append(false)

	if front_on(game.cfg) and front_saved.size() == tickets.size():
		for t2 in tickets.size():
			tickets[t2] = clampf(float(front_saved[t2]), 0.0, start)
	front_saved = []
	if net.has_signal("fob_lost"):
		net.fob_lost.connect(_on_base_lost)
	if net.has_signal("fob_captured"):
		net.fob_captured.connect(_on_base_taken)
	var pts = net.get("points")
	if pts != null and pts.has_signal("point_taken"):
		pts.point_taken.connect(_on_flag)
	print("[conquest] %d flags, %d tickets a side%s%s" % [_flags().size(), int(start), 
		"  (LEGACY's flags and rule, a whole count bled in %d s)" % int(CLASSIC_BLEED_S) if _classic else "", 
		("  " + flags_summary()) if not _flags().is_empty() else ""])
	if DisplayServer.get_name() != "headless":
		hud = ConquestHud.new()

		if front_on(game.cfg):
			hud.top = ConquestHud.TOP_FRONT
		hud.setup(self)
		add_child(hud)
	if UserArgs.args.has("--conquesttest") and not Net.puppet():
		_stage_test.call_deferred()




func _stage_test() -> void :
	var fl: = _flags()
	var n: = fl.size()
	if n < 3:
		return
	for k in n:
		fl[k].holder = -1
		fl[k].capture_team = -1
		fl[k].capture_t = 0.0
	fl[0].holder = 0
	fl[1].holder = 0
	fl[2].capture_team = 0
	fl[2].capture_t = CAPTURE_S * 0.55
	fl[n - 1].holder = 1
	if n > 4:
		fl[n - 2].holder = 1
		fl[1].holder = 0
		fl[n - 3].holder = 0
	tickets[0] = start * 0.81
	tickets[1] = start * 0.62
	for t3 in range(2, tickets.size()):
		tickets[t3] = start * 0.7
	var p = fl[1]
	news.emit(("%s  %s  TAKEN" % [p.letter, p.word]) if String(p.word) != "" else "%s  TAKEN" % p.letter, Tone.OURS)
	print("[conquest] staged for the screen: %s" % flags_summary())


func _flags() -> Array:
	var pts = net.get("points") if net != null else null
	return pts.points if pts != null else _town_flags



func _war_towns():
	if net == null or net.get("points") != null or game == null or not front_on(game.get("cfg")):
		return null
	var c = game.get("campaign")
	var w = c.get("war") if c != null and is_instance_valid(c) else null
	if w == null:
		return null
	var ts = w.system("towns")
	return ts if ts != null and not (ts._of as Dictionary).is_empty() else null




func read_towns() -> void :
	var ts = _war_towns()
	if ts == null:
		return
	if _town_flags.is_empty():
		var front = ts.war.front
		var ci: int = OneMapFront.centre_sector(front)
		var keys: Array = (ts._of as Dictionary).keys()
		keys.sort()
		for k in keys:
			var f: = TownMark.new()
			f.sector = int(k)
			f.letter = char(65 + _town_flags.size() % 26)
			f.word = String(front.sectors[int(k)].town).to_upper()
			f.at = front.local_of(ci, front.centre_of(int(k)))
			f.holder = int(ts.holder_of(int(k)))
			_town_flags.append(f)
		print("[conquest] the war's towns are the flags, held by their ground: %d  %s" % [_town_flags.size(), flags_summary()])
		return
	for i in _town_flags.size():
		var f2: TownMark = _town_flags[i]
		var now: int = int(ts.holder_of(f2.sector))
		if now != f2.holder:
			var was: int = f2.holder
			f2.holder = now
			_on_flag(i, now, was)



func flags_summary() -> String:
	var s: = ""
	for p in _flags():
		s += "%s%s@(%d,%d) " % [p.letter, (":" + String(p.word)) if String(p.word) != "" else "", 
			roundi(p.at.x), roundi(p.at.z)]
	return s.strip_edges()





static func speed(net_men: int) -> float:
	return minf(1.0 + PER_MAN * float(maxi(net_men - 1, 0)), SPEED_MAX)







static func rule(holder: int, taker: int, clock: float, by: Dictionary, step: float, need: float) -> Array:
	var most: = 0
	var second: = 0
	var lead: = -1
	for team in by:
		var n: = int(by[team])
		if n <= 0:
			continue
		if n > most:
			second = most
			most = n
			lead = int(team)
		elif n > second:
			second = n
	var net_men: = most - second
	if most <= 0:

		if clock > 0.0:
			clock = maxf(clock - step * DRAIN, 0.0)
		if clock <= 0.0:
			taker = -1
			clock = 0.0
		return [holder, taker, clock]
	if net_men <= 0:
		return [holder, taker, clock]
	var go: = step * speed(net_men)
	if lead == holder:

		clock = maxf(clock - go, 0.0)
		if clock <= 0.0:
			taker = -1
		return [holder, taker, clock]
	if taker >= 0 and taker != lead:

		clock -= go
		if clock <= 0.0:
			taker = lead
			clock = 0.0
		return [holder, taker, clock]
	taker = lead
	clock += go
	if clock < need:
		return [holder, taker, clock]
	if holder >= 0:

		return [-1, lead, 0.0]
	return [lead, -1, 0.0]



func held(team: int) -> int:
	var n: = 0
	for p in _flags():
		if int(p.holder) == team:
			n += 1
	return n





func tick(step: float) -> void :
	if _over() or game == null or game.get("match_over"):
		return
	read_towns()
	var fl: = _flags()
	var n: = fl.size()
	var sides: = tickets.size()
	var h: Array = []




	var pts = net.get("points") if net != null else null
	var top: = 0.0
	var top_team: = -1
	for team in sides:
		h.append(float(pts.held_worth(team)) if pts != null else float(held(team)))
		if in_it(team) and float(h[team]) > top:
			top = float(h[team])
			top_team = team
		bleed[team] = 0.0
	if n > 0:
		var whole: float = float(pts.all_worth(top_team)) if pts != null and top_team >= 0 else float(n)
		var per_s: = start / bleed_full_s() / maxf(whole, 1.0)
		for team in sides:
			if not in_it(team):
				continue
			var behind: float = top - float(h[team])
			if behind > 0.0001:
				bleed[team] = per_s * behind
				var take: = minf(bleed[team] * step, tickets[team])
				tickets[team] -= take
				lost[team].bled = float(lost[team].bled) + take

	_hull_t += step
	if _hull_t >= 1.0:
		_hull_t = 0.0
		_scan_hulls()
	_say_state()
	_clock += step
	if _log:
		_log_t += step
		if _log_t >= 60.0:
			_log_t = 0.0
			_log_line()
	for team in sides:
		if tickets[team] <= 0.0 and not _out_said.has(team):
			tickets[team] = 0.0
			_out_said[team] = true
			if out < 0:
				out = team
			print("[conquest] %s is out of tickets (flags %s, lost %s)" % [Game.TEAM_NAME[team], _per_side(h), 
				str(lost[team])])




func _over() -> bool:
	return out >= 0 and tickets.size() <= 2




func bleed_full_s() -> float:
	return CLASSIC_BLEED_S if _classic else BLEED_FULL_S



func in_it(team: int) -> bool:
	return team >= 0 and team < tickets.size() and tickets[team] > 0.0 and not ThreeSides.is_out(team)



static func _per_side(v: Array) -> String:
	var parts: = PackedStringArray()
	for x in v:
		parts.append(str(roundi(float(x))))
	return " / ".join(parts)



func best_other(team: int) -> float:
	var most: = 0.0
	for t in tickets.size():
		if t != team and in_it(t):
			most = maxf(most, tickets[t])
	return most




func _log_line() -> void :
	var who: = ""
	for p in _flags():
		who += "%s%s " % [p.letter, "-" if int(p.holder) < 0 else str(int(p.holder))]
	if tickets.size() > 2:

		var hh: Array = []
		var men: Array = []
		var hulls: Array = []
		var bases: Array = []
		for t in tickets.size():
			hh.append(held(t))
			men.append(int(lost[t].men))
			hulls.append(int(lost[t].hulls))
			bases.append(int(lost[t].bases))
		print("[conquest] %d:%02d tickets %s flags %s (%s) bleed %s men lost %s hulls %s bases %s" % [
			int(_clock) / 60, int(_clock) % 60, _per_side(tickets), _per_side(hh), who.strip_edges(), 
			"/".join(PackedStringArray(bleed.map( func(x): return "%.2f" % x))), _per_side(men), _per_side(hulls), 
			_per_side(bases)])
		return
	print("[conquest] %d:%02d tickets %d/%d flags %d/%d (%s) bleed %.2f/%.2f men lost %d/%d hulls %d/%d bases %d/%d" % [
		int(_clock) / 60, int(_clock) % 60, roundi(tickets[0]), roundi(tickets[1]), held(0), held(1), who.strip_edges(), 
		bleed[0], bleed[1], int(lost[0].men), int(lost[1].men), int(lost[0].hulls), int(lost[1].hulls), int(lost[0].bases), 
		int(lost[1].bases)])



func man_lost(who) -> void :
	if who == null or _over() or Net.puppet():
		return
	var team: = int(who.team)
	if team < 0 or team >= tickets.size():
		return
	tickets[team] = maxf(tickets[team] - MAN_COST, 0.0)
	lost[team].men = int(lost[team].men) + 1



static func hull_cost(v) -> float:
	if v == null:
		return 0.0
	if v.get("heli") != null:
		return 4.0
	if v.has_method("is_tank") and v.is_tank():
		return 4.0
	if (v.has_method("is_ifv") and v.is_ifv()) or (v.has_method("is_apc") and v.is_apc()):
		return 3.0
	if v.has_method("is_logistics") and v.is_logistics():
		return 1.0
	return 2.0


func _scan_hulls() -> void :
	var hulls = game.get("vehicles")
	if hulls == null:
		return
	for v in hulls:
		if not is_instance_valid(v) or not v.dead:
			continue
		var id: int = v.get_instance_id()
		if _charged.has(id):
			continue

		if bool(v.get("dressing")):
			_charged[id] = true
			continue
		_charged[id] = true
		var team: = int(v.team)
		if team < 0 or team >= tickets.size():
			continue
		var c: = hull_cost(v)
		tickets[team] = maxf(tickets[team] - c, 0.0)
		lost[team].hulls = int(lost[team].hulls) + 1


func _on_base_lost(f) -> void :
	if f == null or not is_instance_valid(f) or not bool(f.get("built")) or Net.puppet():
		return
	_charge_base(int(f.team))


func _on_base_taken(_f, from_team: int) -> void :
	if Net.puppet():
		return
	_charge_base(from_team)


func _charge_base(team: int) -> void :
	if team < 0 or team >= tickets.size() or _over():
		return
	tickets[team] = maxf(tickets[team] - BASE_COST, 0.0)
	lost[team].bases = int(lost[team].bases) + 1
	_tell(team, "BASE LOST  -%d" % int(BASE_COST), "BASE TAKEN  -%d" % int(BASE_COST))


func _on_flag(i: int, team: int, from_team: int) -> void :
	var fl: = _flags()
	if i < 0 or i >= fl.size():
		return
	var p = fl[i]
	var word: String = String(p.word)
	var name: = ("%s  %s" % [p.letter, word]) if word != "" else String(p.letter)
	var me: = _me()

	if me < 0:
		if team >= 0:
			news.emit("%s  TAKEN BY %s" % [name, Game.TEAM_NAME[team % Game.TEAM_NAME.size()]], Tone.NEUTRAL)
		elif from_team >= 0:
			news.emit("%s  NEUTRALISED" % name, Tone.NEUTRAL)
		return
	if team == me:
		news.emit("%s  TAKEN" % name, Tone.OURS)
	elif team < 0:

		if from_team == me:
			news.emit("%s  LOST" % name, Tone.THEIRS)
		elif from_team >= 0:
			news.emit("%s  NEUTRALISED" % name, Tone.OURS)
	elif from_team == me:
		news.emit("%s  LOST" % name, Tone.THEIRS)
	else:
		news.emit("%s  TAKEN BY THE ENEMY" % name, Tone.THEIRS)



func _say_state() -> void :
	var me: = _me()
	if me < 0 or me >= tickets.size():
		return

	var lead: = -1
	var top: = -1
	for t in tickets.size():
		var ht: = held(t)
		if ht > top:
			top = ht
			lead = t
		elif ht == top:
			lead = -1
	if lead != _lead:
		if _lead != -2 and lead >= 0:
			if lead == me:
				news.emit("WE HOLD MORE FLAGS  THEY BLEED", Tone.OURS)
			else:
				news.emit("THEY HOLD MORE FLAGS  WE BLEED", Tone.THEIRS)
		_lead = lead
	for team in tickets.size():
		if not _low_said[team] and tickets[team] < start * LOW_SHARE:
			_low_said[team] = true

			var theirs: = "THEIR TICKETS ARE LOW" if tickets.size() <= 2\
			else "%s TICKETS ARE LOW" % Game.TEAM_NAME[team % Game.TEAM_NAME.size()]
			news.emit("OUR TICKETS ARE LOW" if team == me else theirs, 
				Tone.THEIRS if team == me else Tone.OURS)


func _tell(team: int, ours: String, theirs: String) -> void :
	if _me() < 0:
		news.emit("%s  %s" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], ours], Tone.NEUTRAL)
		return
	news.emit(ours if team == _me() else theirs, Tone.THEIRS if team == _me() else Tone.OURS)



func _me() -> int:
	if game == null or game.cfg == null or game.cfg.spectator:
		return -1
	var t = game.get("player_team")
	return int(t) if t is int else 0






func alive(team: int, bases: int, men: int, fielded: bool) -> bool:
	if team >= 0 and team < tickets.size() and tickets[team] <= 0.0:
		return false
	return bases > 0 or men > 0 or not fielded


func reason(team: int) -> String:
	var who: String = Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)]
	if team >= 0 and team < tickets.size() and tickets[team] <= 0.0:
		return "%s has run out of tickets" % who
	return "%s has no base and nobody left" % who






func ai_pull(team: int) -> float:
	if team < 0 or team >= tickets.size():
		return 0.0
	var pull: = 0.45
	if bleed[team] > 0.0:
		pull += 0.25
	if tickets[team] < best_other(team):
		pull += 0.15
	return pull




func want_flags(team: int) -> int:
	var n: = _flags().size()
	if n <= 0:
		return 0
	var want: = n / 2 + 1
	if team >= 0 and team < bleed.size() and bleed[team] > 0.0:
		want = n
	return mini(want, n)



func summary(team: int) -> String:
	var t: = clampi(team, 0, tickets.size() - 1)
	if tickets.size() > 2:

		var tk: = PackedStringArray([str(roundi(tickets[t]))])
		var fl: = PackedStringArray([str(held(t))])
		for o in tickets.size():
			if o != t:
				tk.append(str(roundi(tickets[o])))
				fl.append(str(held(o)))
		return "cq=%s f%s" % ["/".join(tk), "/".join(fl)]
	return "cq=%d/%d f%d/%d" % [roundi(tickets[t]), roundi(tickets[1 - t]), held(t), held(1 - t)]




func pack(b: StreamPeerBuffer) -> void :
	b.put_float(start)

	b.put_u8(tickets.size())
	for team in tickets.size():
		b.put_float(tickets[team])
		b.put_float(bleed[team])
		b.put_u16(clampi(int(lost[team].men), 0, 65535))
		b.put_u16(clampi(int(lost[team].hulls), 0, 65535))
		b.put_u8(clampi(int(lost[team].bases), 0, 255))
		b.put_float(float(lost[team].bled))
	b.put_8(out)



static func skip(b: StreamPeerBuffer) -> void :
	b.get_float()
	for team in b.get_u8():
		b.get_float()
		b.get_float()
		b.get_u16()
		b.get_u16()
		b.get_u8()
		b.get_float()
	b.get_8()


func unpack(b: StreamPeerBuffer) -> void :
	start = b.get_float()
	var sides: = b.get_u8()
	for team in sides:
		var tk: = b.get_float()
		var bl: = b.get_float()
		var men: = b.get_u16()
		var hulls: = b.get_u16()
		var bases: = b.get_u8()
		var bled: = b.get_float()
		if team >= tickets.size():
			continue
		tickets[team] = tk
		bleed[team] = bl
		lost[team].men = men
		lost[team].hulls = hulls
		lost[team].bases = bases
		lost[team].bled = bled
	out = b.get_8()

	read_towns()
	_say_state()
