class_name FirstBattle
extends Node





































const LINES: = preload("res://scripts/modes/first_battle_lines.gd")
const STEPS: = preload("res://scripts/modes/first_battle_steps.gd")
const WATCH: = preload("res://scripts/modes/first_battle_watch.gd")
const STAGE: = preload("res://scripts/modes/first_battle_stage.gd")

const ACTS: = preload("res://scripts/modes/first_battle_acts.gd")
const COACH: = preload("res://scripts/ui/coach.gd")
const VOICE: = preload("res://scripts/fx/coach_voice.gd")
const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")

const START_STAND: = preload("res://scripts/modes/start_stand.gd")

const GATE: = preload("res://scripts/modes/first_battle_gate.gd")


const SEED: = 4242
const SIZE: = 1


const START_SUPPLY: = 1600



const PICKET_TOOL: = "SQ_SUPPORT"


const ATTACK_TOOLS: = ["SQ_RIFLES"]




const PRESS_EVERY: = 3.5


const APPROACH_FAR: = 62.0
const APPROACH_NEAR: = 10.0
const APPROACH_PIN: = 44.0
const APPROACH_CAM: = 20.0



const MOVE_ON_IN: = 12.0
const MOVE_ON_EMPTY: = 35.0


const WITHDRAW_AT: = 0.5
const WITHDRAW_MIN: = 3

const OPENING: = 1.2
const BEAT_GAP: = 0.3
const DONE_GAP: = 0.55

const INTRO_WAIT: = 7.0

const MOMENT_STALE: = 9.0

const GLIDE: = 0.95
const HANDS_OFF: = 2.2

const PREFS: = "user://tutorial.cfg"


static var live: Node = null






static var enabled: bool = (OS.has_feature("tester") or UserArgs.args.has("--firstbattle")\
or UserArgs.args.has("--tutorialmission")) and not UserArgs.args.has("--nofirstbattle")

static var coach_on: bool = not UserArgs.args.has("--nocoach")

var game: Node = null
var command: Node = null
var team: = 0
var enemy: = 1
var coach: Node = null
var voice: Node = null
var watch: RefCounted = null
var acts: RefCounted = null

var attack_log: = {}
var attack_name: = ""


var spots: = {}
var picket: Array = []
var attackers: Array = []
var attack_target = null
var attack_target_at: = Vector3.INF
var _press_t: = 0.0
var presses: = 0

var withdrawn: = {}
var _atk_peak: = {}

var called_off: = false

var attack_home: = false

var released: = false

var outcome: = {}

var _t: = 0.0
var _opened: = -1.0
var _intro_done: = -1.0
var _step: = -1
var _beat: = -1
var _beat_t: = 0.0
var _started: = false
var _line: = ""
var _gap: = 0.0
var _shown: Array = []
var _shown_from: = 0.0
var _fresh_given: = false
var _point_i: = -1
var _town_i: = -1

var _glide_from: = Vector3.ZERO
var _glide_to: = Vector3.INF
var _glide_t: = 1000000000.0
var _cam_set: = Vector3.INF
var _cam_last: = Vector3.INF
var _hands_t: = -100.0
var _look_want: = Vector3.INF
var _end_choice: = ""





static func configure(c: MatchConfig) -> void :
	c.mode = MatchConfig.Mode.RTS
	MapPick.configure(c, TesterMenu.Map.REALEAST, SIZE)
	c.map_seed = SEED
	c.set_factions(Faction.Kind.BLUE, Faction.Kind.RED)
	c.teams = 2
	c.third_side = false
	c.page_sides = 0
	c.spectator = false
	c.versus = false
	c.rts_rules = MatchConfig.RtsRules.LEGACY
	c.rts_tickets = 0
	c.rts_fog = true
	c.black_fog = false
	c.drones = false
	c.rts_supply = START_SUPPLY
	c.tutorial = true



static func play_from_menu(g: Node) -> void :
	var c: = MatchConfig.new()
	configure(c)
	c.graphics = int(g.cfg.graphics)
	c.fps_cap = int(g.cfg.fps_cap)
	if g.tester_menu != null:
		g.tester_menu.queue_free()
		g.tester_menu = null
	g._menu_backdrop = false
	if g.hud != null:
		g.hud.ui_on = true
	var loading = g._show_loading("building the mission ...")
	await g.get_tree().process_frame
	await g.get_tree().process_frame
	await LoadSlices.build(g, c)
	await g._settle_first_frames()
	if is_instance_valid(loading):
		loading.queue_free()
	g._open_pause_menu()



static func attach(g: Node) -> void :
	var c = g.get("cfg")
	if c == null or not bool(c.get("tutorial")) or g.get("command") == null or g.get("supply") == null:
		return
	if bool(c.spectator) or Net.role != Net.Role.OFF:
		return
	var m = load("res://scripts/modes/first_battle.gd").new()
	m.name = "FirstBattle"
	m.game = g
	m.command = g.command
	g.command.add_child(m)



static func holds(g: Node) -> bool:
	return live != null and is_instance_valid(live) and live.game == g and not bool(live.released)



static func on_in(g: Node) -> bool:
	return holds(g)




static func hover_in(g: Node) -> bool:
	return of(g) != null



static func of(g: Node) -> Node:
	return live if live != null and is_instance_valid(live) and live.game == g else null



static func coach_of(g: Node) -> Node:
	var m: = of(g)
	return m.coach if m != null else null



static func finished_once() -> bool:
	var cf: = ConfigFile.new()
	return PlainVar.load_config(cf, PREFS) == OK and bool(cf.get_value("tutorial", "done", false))


static func _mark_finished() -> void :
	if UserArgs.args.has("--tutorialtest"):
		return
	var cf: = ConfigFile.new()
	PlainVar.load_config(cf, PREFS)
	cf.set_value("tutorial", "done", true)
	cf.save(PREFS)




func _enter_tree() -> void :
	live = self
	GATE.live = self


func _exit_tree() -> void :

	Vehicle.cook_always = false
	if live == self:
		live = null
	if GATE.live == self:
		GATE.live = null


func _ready() -> void :
	team = int(game.player_team)
	enemy = 1 - team
	watch = WATCH.new()
	watch.setup(self)
	voice = VOICE.new()
	voice.name = "Voice"
	add_child(voice)
	coach = COACH.new()
	coach.name = "Coach"
	add_child(coach)
	coach.setup(self)
	coach.skip_pressed.connect(skip_step)
	coach.look_pressed.connect( func() -> void :
		if _look_want != Vector3.INF:
			_glide(_look_want, true))
	coach.end_chosen.connect(_on_end)

	var help = command.get("_help_panel")
	if help != null and is_instance_valid(help) and help.has_method("disarm"):
		help.disarm()
	_hold_their_sections()
	_make_our_squad()
	_stand_still()
	_lay_places()
	acts = ACTS.new()
	acts.setup(self)
	var ground: bool = acts.lay_ground(spots.men, spots.enemy_hq)

	if ground:
		var s0: Vector3 = acts.start_place(spots.men, spots.hq)
		if s0 != Vector3.INF:
			for sq in game.squads:
				if is_instance_valid(sq) and int(sq.team) == team and not bool(sq.medical) and not (sq.alive() as Array).is_empty():
					STAGE.put_squad(game, sq, s0)
			_note("his men put down %s, %.0f m behind their trench (they stood %.0f m from it)" % [_v(s0), 
				_flat(s0).distance_to(_flat(acts.trench.mid)), _flat(spots.men).distance_to(_flat(acts.trench.mid))])
			spots.men = _men_centre()
	_note("start: his men %s, HQ %s, point %s, square %s" % [_v(spots.get("men")), _v(spots.get("hq")), _v(spots.get("point")), 
		_v(spots.get("square"))])
	if ground:
		_note("the ground: %s %s (%d slots or sections, %.0f m from his men), the house %s (%.0f x %.0f m, %d rooms, %.0f m beyond the trench)%s" % [
			"a trench of the lesson's own" if bool(acts.laid) else "the map's trench", 
			_v(acts.trench.mid), int(acts.trench.n), _flat(acts.trench.mid).distance_to(spots.men), _v(acts.house.at), 
			(acts.house.b.rect as Rect2).size.x, (acts.house.b.rect as Rect2).size.y, (acts.house.b.rooms as Array).size(), 
			float(acts.house.d), ("; the map's own: " + String(acts.map_trench)) if String(acts.map_trench) != "" else ""])
	else:
		_note("the ground: NO trench or house for the first act on this map (trench %s, house %s): its steps are passed over" % [
			str( not acts.trench.is_empty()), str( not acts.house.is_empty())])



func _hold_their_sections() -> void :
	for sq in game.squads:
		if is_instance_valid(sq) and int(sq.team) != team and not bool(sq.medical):
			SandboxGoals.hold_squad(sq)



func _make_our_squad() -> void :
	for sq in (game.squads as Array).duplicate():
		if not is_instance_valid(sq) or int(sq.team) != team or sq.formed or sq.medical or sq.has_meta(&"recon"):
			continue
		if (sq.alive() as Array).is_empty():
			continue
		SQUAD_BOOK.make_whole(game, sq)









static var stand_still_on: = not UserArgs.args.has("--oldtutorialwalk")


func _stand_still() -> void :
	if not stand_still_on:
		return
	for sq in game.squads:
		if not is_instance_valid(sq) or int(sq.team) != team or bool(sq.medical):
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue


		if START_STAND.stand(game, sq):
			continue
		var c: = Vector3.ZERO
		for m in live:
			c += (m.body as Node3D).global_position
		c /= float(live.size())
		sq.objective = Vector3(c.x, 0.0, c.z)
		for m in live:
			m.hold_here()


func _lay_places() -> void :
	var net = game.supply
	var hq: Fob = watch.hq()
	spots.hq = _flat(hq.global_position) if hq != null else _men_centre()
	spots.men = _men_centre()

	spots.enemy_hq = Vector3.INF
	for f in net.fobs:
		if is_instance_valid(f) and f.team == enemy and f.og:
			spots.enemy_hq = _flat(f.global_position)
	if spots.enemy_hq == Vector3.INF:
		spots.enemy_hq = - spots.hq

	var best: = INF
	if net.points != null:
		for i in net.points.points.size():
			var d: float = _flat(net.points.points[i].at).distance_to(spots.men)
			if d < best:
				best = d
				_point_i = i
	best = INF
	for i in net.towns.size():
		var d: float = _flat(net.towns[i].at).distance_to(spots.men)
		if d < best:
			best = d
			_town_i = i
	spots.square = _flat(net.towns[_town_i].at) if _town_i >= 0 else Vector3.INF
	spots.point = _flat(net.points.points[_point_i].at) if _point_i >= 0 else spots.square
	if spots.point == Vector3.INF:
		spots.point = spots.men.lerp(spots.enemy_hq, 0.4)
	spots.fence = STAGE.fence(game, spots.men, spots.point)
	spots.picket = STAGE.picket_post(game, spots.men, spots.point)



func point_obj():
	var net = game.supply
	if _point_i < 0 or net.points == null or _point_i >= net.points.points.size():
		return null
	return net.points.points[_point_i]



func town_obj():
	var net = game.supply
	if _town_i < 0 or _town_i >= net.towns.size():
		return null
	return net.towns[_town_i]




func _process(delta: float) -> void :
	if game == null or not is_instance_valid(game):
		return
	_t += delta
	if bool(game.get("match_over")):
		voice.stop()
		coach.set_items([])
		coach.set_card({})
		coach.set_caption([], [], -1.0)
		coach.show_end(false)
		return
	watch.tick(delta)
	_camera(delta)
	if not released:
		_run(delta)
		_notice()
		_moments()
		_tips()
		_press_attack(delta)
		if acts != null:
			acts.tick(delta)
	coach.set_caption(voice.words, voice.chunks, voice.t if voice.busy() else -1.0)
	if released or not coach_on:
		coach.set_items([])
		coach.set_card({})
		return
	coach.set_items(_items())
	coach.set_card(_card())



func _run(delta: float) -> void :
	if _opened < 0.0:
		if game.get_node_or_null(^"Loading") != null:
			return
		_opened = _t
		return

	var intro_on: = float(game.get("_intro_t")) >= 0.0
	if intro_on and _t - _opened < INTRO_WAIT:
		return
	if intro_on and game.has_method("_end_intro"):
		game._end_intro()
	if _intro_done < 0.0:
		_intro_done = _t
	if _t - _intro_done < OPENING:
		return
	if _step >= STEPS.count():
		return
	if _step < 0:
		_enter_step(0)
		return
	if _gap > 0.0:
		_gap -= delta
		return
	var b: = _beat_now()
	if b.is_empty():
		_next_step("done")
		return
	if not _started:
		if not _beat_ok(b):
			_next_beat()
			return
		if b.has("say") and voice.busy():

			return
		_start_beat(b)
	_beat_t += delta
	if b.has("say"):
		if voice.line != _line:
			_next_beat()
			_gap = BEAT_GAP
	elif b.has("wait"):
		var cond: = String(b.wait)
		_fresh_squad()
		var timed: = b.has("timeout") and _beat_t >= float(b.timeout)
		if watch.done(cond) or timed:

			if bool(b.get("tips", false)) and (voice.line == "X05" or voice.line.begins_with("TIP")):
				voice.stop()
			if not timed:
				_flash_shown()
			_note("done: %s%s" % [cond, " (timed out)" if timed else ""])
			_next_beat()
			_gap = DONE_GAP
	else:
		_next_beat()


func _beat_now() -> Dictionary:
	var s: = STEPS.at(_step)
	if s.is_empty():
		return {}
	var bs: Array = s.beats
	return bs[_beat] if _beat >= 0 and _beat < bs.size() else {}


func _beat_ok(b: Dictionary) -> bool:
	if b.has("if") and not watch.done(String(b["if"])):
		return false
	if b.has("unless") and watch.done(String(b["unless"])):
		return false
	return true


func _start_beat(b: Dictionary) -> void :
	_started = true
	_beat_t = 0.0
	if b.has("show"):
		_shown = b.show
		_shown_from = _t
	if b.has("cam"):
		_glide(_place(String(b.cam)), false)
	if b.has("say"):
		_line = String(b.say)
		voice.play(_line)
		watch.mark_said(_line)
	elif b.has("wait"):
		if String(b.wait) == "camera_all":
			watch.mark_camera()
		if String(b.wait) == "advanced":
			watch.point_d0 = -1.0
	elif b.has("do"):
		_do(String(b.do))


func _next_beat() -> void :
	_beat += 1
	_started = false
	_beat_t = 0.0
	_line = ""


func _enter_step(i: int) -> void :
	while true:
		_step = i
		_beat = -1
		var s: = STEPS.at(i)
		if s.is_empty():
			return
		var why: = ""
		if s.has("ready") and not watch.done(String(s.ready)):
			why = "passed (not ready: %s)" % s.ready
		elif s.has("passed") and watch.done(String(s.passed)):
			why = "passed (already done)"
		if why == "":
			break
		outcome[String(s.id)] = "passed"
		_note("step %s %s" % [s.id, why])
		i += 1
	var st: = STEPS.at(_step)
	_prepare(String(st.id))
	_note("step %d/%d %s" % [_step + 1, STEPS.count(), st.id])
	_next_beat()


func _next_step(how: String) -> void :
	var s: = STEPS.at(_step)
	if not s.is_empty() and not outcome.has(String(s.id)):
		outcome[String(s.id)] = how
	_gap = BEAT_GAP
	_enter_step(_step + 1)



func skip_step() -> void :
	if released or _step < 0 or _step >= STEPS.count():
		return
	if voice.line == _line or not (voice.line.begins_with("C") or voice.line.begins_with("P")):
		voice.stop()
	var s: = STEPS.at(_step)
	_note("skipped %s" % s.id)
	outcome[String(s.id)] = "skipped"
	_shown = []
	_enter_step(_step + 1)




func _prepare(id: String) -> void :
	match id:
		"move":


			spots.men = _men_centre()
			spots.fence = STAGE.fence(game, spots.men, spots.point)
			_note("the fence at %s, %d m from his men" % [_v(spots.fence), roundi(spots.fence.distance_to(spots.men))])
		"fob":
			spots.fob_site = STAGE.fob_site(game, team, spots.square if spots.square != Vector3.INF else spots.point, spots.hq)
		"outpost":
			var f: Fob = watch.fob(true)
			var at: Vector3 = _flat(f.global_position) if f != null else spots.get("fob_site", spots.point)
			spots.post_site = STAGE.post_site(game, team, at, spots.enemy_hq)
		"dig":

			var tr = game.get("trench")
			var top: = 0
			if tr != null and tr.get("strokes") is Dictionary:
				for sid in tr.strokes:
					top = maxi(top, int(sid))
			watch.strokes_before = top
			var f: Fob = watch.fob(true)
			var at: Vector3 = _flat(f.global_position) if f != null else spots.get("fob_site", spots.point)
			var ends: Array = STAGE.trench_line(game, at, spots.enemy_hq)
			spots.trench_a = ends[0]
			spots.trench_b = ends[1]
			spots.mg_site = STAGE._inside(game, at + STAGE._dir(at, spots.enemy_hq) * 14.0, 20.0)
		"train":
			if watch.squads_before < 0:
				watch.squads_before = watch.our_squads().size()


func _do(what: String) -> void :
	if acts != null and acts.do(what):
		return
	match what:
		"counterattack":
			_counterattack()
		"end_card":
			coach.show_end(true)
			_mark_finished()

			if theme_on and game.has_method("_music"):
				game._music().play()



static var theme_on: bool = not UserArgs.args.has("--notutorialtheme")







static var notice_on: bool = not UserArgs.args.has("--notutorialnotice")
const NOTICE_FIRST: = 8.0
const NOTICE_EVERY: = 150.0
const NOTICE_UP: = 7.0
const NOTICE_WORDS: = "TUTORIAL STILL UNDER DEVELOPMENT!"
var _notice_next: = -1.0

var notices: = 0


func _notice() -> void :
	if not notice_on or released or _step < 0 or _step >= STEPS.count() or String(STEPS.at(_step).id) == "end":
		return
	if _notice_next < 0.0:
		_notice_next = _t + NOTICE_FIRST
	if _t < _notice_next:
		return
	_notice_next = _t + NOTICE_EVERY
	plate("notice", NOTICE_WORDS, "", NOTICE_UP, HighCommandAlerts.MARK_YELLOW, false)
	notices += 1
	_note("the notice up (%d)" % notices)










static var tips_on: bool = not UserArgs.args.has("--notutorialtips")
static var OLD_TIPS: bool = UserArgs.args.has("--oldtutorialtips")
const LOADING_TIPS: = preload("res://scripts/ui/loading_tips.gd")
const TIPS: = ["Right click any vehicle with your troops", "AIRBURST on the M119", "Hold shift or alt and right click", 
	"X throws smoke, C throws a grenade", "Your soldiers use real cover", "A man hit badly goes down"]
const TIPS_AFTER: = 6.0
const TIP_GAP: = 1.2
var _tip_i: = -1
var _tip_quiet: = 0.0

var tips_said: = 0


func _tips() -> void :

	if not tips_on or voice.busy() or _gap > 0.0 or not (watch.moments as Dictionary).is_empty():
		_tip_quiet = 0.0
		return
	var b: = _beat_now()
	if b.is_empty() or not b.has("wait") or not bool(b.get("tips", false)) or not _started or _beat_t < TIPS_AFTER:
		return
	_tip_quiet += get_process_delta_time()
	if _tip_i >= 0 and _tip_quiet < TIP_GAP:
		return
	_tip_quiet = 0.0
	if _tip_i < 0:
		_tip_i = 0
		voice.play("X05")
		watch.mark_said("X05")
		_note("tips while they run: X05")
		return


	if not OLD_TIPS:
		var said: Array = LINES.TIPS_SAID
		if _tip_i < said.size():
			var id: = String(said[_tip_i])
			_tip_i += 1
			voice.play(id)
			watch.mark_said(id)
			tips_said += 1
		return
	while _tip_i < TIPS.size():
		var words: = _tip_words(String(TIPS[_tip_i]))
		_tip_i += 1
		if words != "":
			voice.play_text("TIP%d" % _tip_i, words)
			tips_said += 1
			return



static func _tip_words(start: String) -> String:
	for tp: Array in LOADING_TIPS.TIPS:
		if String(tp[0]).begins_with(start):
			return String(tp[0]) if int(tp[1]) == LOADING_TIPS.ALL else ""
	return ""



func plate(key: String, title: String, sub: String, life: float, col: Color, ping: bool, at: = Vector3.INF) -> void :
	var cmd = game.get("command") if game != null and is_instance_valid(game) else null
	var al = cmd.get("_hc_alerts") if cmd != null and is_instance_valid(cmd) else null
	if al != null and is_instance_valid(al) and al.has_method("lesson_plate"):
		al.lesson_plate(key, title, sub, life, col, ping, at)



func fight_on() -> bool:
	var s: = STEPS.at(_step)
	return not released and not s.is_empty() and int(s.chapter) >= 2 and int(s.chapter) <= 4





func _send_attack(target_at: Vector3, target, tools: Array, from: Vector3, label: String, limits: = {}) -> void :
	_log_attack()
	watch.attack_max_s = float(limits.get("max_s", WATCH.ATTACK_MAX_S))
	watch.attack_broke_s = float(limits.get("broke_s", WATCH.ATTACK_BROKE_S))
	watch.attack_stall_s = float(limits.get("stall_s", WATCH.ATTACK_STALL_S))
	watch.attack_held_r = float(limits.get("held_r", WATCH.ATTACK_HELD_R))
	attack_name = label
	attack_target = target
	attack_target_at = _flat(target_at)
	spots.attack_from = from
	withdrawn = {}
	_atk_peak = {}
	called_off = false
	attack_home = false
	attackers = STAGE.attack(game, enemy, from, attack_target_at, tools)
	watch.attack_came = false
	watch.attack_best = INF
	watch.attack_best_t = -1.0
	watch.attack_end = ""
	watch.attack_end_t = -1.0
	watch.attack_t0 = watch._t
	watch.attack_n0 = watch.standing(attackers, Vector3.INF, 0.0)
	_note("attack %s: %d men from %s on %s, %.0f m out, %s" % [label, watch.attack_n0, _v(from), _v(attack_target_at), 
		_flat(from).distance_to(attack_target_at), 
		"out of his sight" if STAGE.unseen(game, team, from) else "IN HIS SIGHT (no ground hidden from him)"])
	_press_t = PRESS_EVERY



func _log_attack() -> void :
	if attack_name == "":
		return

	if attack_log.has(attack_name) and String((attack_log[attack_name] as Dictionary).get("end", "")) != "":
		return
	attack_log[attack_name] = {"end": watch.attack_end, "t": watch.attack_end_t, "n0": watch.attack_n0, 
		"n": watch.standing(attackers, Vector3.INF, 0.0), "best": watch.attack_best, "presses": presses, 
		"ours": watch.our_men().size()}




func _counterattack() -> void :
	var f: Fob = watch.fob(false)
	if f == null:
		f = watch.outpost()
	if f != null:
		attack_target = f
		attack_target_at = _flat(f.global_position)
	elif spots.get("square", Vector3.INF) != Vector3.INF:
		attack_target_at = spots.square
	else:
		attack_target_at = _men_centre()

	var lines: Array = watch.trench_lines()
	if not lines.is_empty():
		var l: PackedVector2Array = (lines.back() as Dictionary).line
		if l.size() >= 2:
			var mid: = l[l.size() / 2]
			var at: = Vector3(mid.x, 0.0, mid.y)
			if at.distance_to(attack_target_at) < 60.0:
				attack_target_at = at
	spots.attack_from = STAGE.attack_from(game, attack_target_at, spots.enemy_hq, team)
	var tools: Array = []
	for t in ATTACK_TOOLS:
		tools.append(CommandLayer.Tool.get(t))
	attackers = STAGE.attack(game, enemy, spots.attack_from, attack_target_at, tools)
	watch.attack_t0 = watch._t
	watch.attack_n0 = watch.standing(attackers, Vector3.INF, 0.0)
	_note("counterattack: %d sections from %s on %s, %.0f m out, %s, his eyes on its way in to %.0f m" % [attackers.size(), 
		_v(spots.attack_from), _v(attack_target_at), _flat(spots.attack_from).distance_to(attack_target_at), 
		"out of his sight" if STAGE.unseen(game, team, spots.attack_from) else "IN HIS SIGHT (no ground hidden from him)", 
		STAGE.way_seen_to])
	_press_t = PRESS_EVERY









func _press_attack(delta: float) -> void :

	if attackers.is_empty() or attack_target_at == Vector3.INF or attack_home:
		return
	_press_t -= delta
	if _press_t > 0.0:
		return
	_press_t = PRESS_EVERY
	if watch.done("target_lost"):
		return
	_move_on_if_empty()
	if not called_off and watch.attack_stalled():
		called_off = true
		_note("the attack \"%s\" called off: %s" % [attack_name, "out of time" if watch.attack_timed_out() else "stopped coming, %.0f m short" % watch.attack_best])
	for sq in attackers:
		if sq == null or not is_instance_valid(sq):
			continue
		var n: int = watch.standing([sq], Vector3.INF, 0.0)
		if n == 0:
			continue
		var sid: int = sq.get_instance_id()
		var peak: int = maxi(int(_atk_peak.get(sid, 0)), n)
		_atk_peak[sid] = peak
		if not withdrawn.has(sid) and (called_off or (peak >= WITHDRAW_MIN and float(n) < WITHDRAW_AT * float(peak))):
			withdrawn[sid] = _rally_for(sq)
			if not called_off:
				_note("the attack \"%s\": a section at %d of %d falls back" % [attack_name, n, peak])
		if withdrawn.has(sid):
			var rally: Vector3 = withdrawn[sid]
			if int(sq.cmd) != Squad.Cmd.WITHDRAW and _flat(sq.centre()).distance_to(rally) > 12.0:
				STAGE.withdraw(sq, rally)
			continue
		if int(sq.cmd) == Squad.Cmd.ASSAULT and (sq.cmd_at as Vector3).distance_to(attack_target_at) < 1.0:
			continue
		STAGE.send(sq, attack_target_at)
		presses += 1



func _move_on_if_empty() -> void :
	if attack_target == null or not is_instance_valid(attack_target) or called_off:
		return
	var base: = _flat((attack_target as Node3D).global_position)
	if base.distance_to(attack_target_at) < 3.0:
		return
	if watch.standing(attackers, attack_target_at, MOVE_ON_IN) == 0:
		return
	for s in watch.our_men():
		if _flat(s.global_position).distance_to(attack_target_at) < MOVE_ON_EMPTY:
			return
	_note("counterattack: his trench taken empty, on to the base")
	attack_target_at = base
	watch.attack_best = INF
	watch.attack_best_t = -1.0



func attack_falling_back() -> bool:
	var any: = false
	for sq in attackers:
		if sq == null or not is_instance_valid(sq) or watch.standing([sq], Vector3.INF, 0.0) == 0:
			continue
		if not withdrawn.has(sq.get_instance_id()):
			return false
		any = true
	return any




func _rally_for(sq) -> Vector3:
	var here: = _flat(sq.centre())
	var best: Vector3 = spots.get("enemy_hq", here)
	var best_d: = INF
	var net = game.get("supply")
	if net != null:
		for f in net.fobs:
			if not is_instance_valid(f) or int(f.team) != enemy or not bool(f.built) or float(f.hp) <= 0.0:
				continue
			var d: = _flat(f.global_position).distance_to(here)
			if d < best_d:
				best_d = d
				best = _flat(f.global_position)
	return best




func _fresh_squad() -> void :
	if acts != null and acts.on():
		return
	if _fresh_given or STEPS.at(_step).get("id", "") != "assault" or watch.done("picket_beaten"):
		return
	if watch.our_squads().size() >= 2 or watch.squads_before < 0:
		return
	_fresh_given = true
	var b: Facility = watch.barracks(true)
	var at: Vector3 = _flat(b.global_position) if b != null else spots.hq
	var sq = game.spawn_squad_card(team, at, CommandLayer.Tool.SQ_RIFLES)
	if sq != null:
		watch._moment("C07")
		_note("a fresh squad after the first was lost")





func _moments() -> void :
	if voice.busy() or _step < 0 or _gap > 0.0:
		return
	var b: = _beat_now()
	if b.is_empty() or not b.has("wait") or _beat_t < 1.0:
		return
	var k: String = watch.take_moment(MOMENT_STALE)
	if k != "":
		voice.play(k)
		_note("moment %s" % k)




func _on_end(choice: String) -> void :
	if _end_choice != "":
		return
	_end_choice = choice
	watch.end_choice = choice
	coach.show_end(false)
	_note("end: %s" % choice)
	match choice:
		"keep":
			released = true
			if acts != null:
				acts.release()
			voice.play("C09")
			if theme_on and game.has_method("_music"):
				game._music().stop()
		"skirmish", "menu":
			voice.stop()
			if bool(game.get("locked")):
				TesterMenu.next_page = "skirmish" if choice == "skirmish" else ""
				game._quit_to_tester_menu()
			else:
				game.leave_match()




func _place(what: String) -> Vector3:
	if acts != null:
		var ap: Vector3 = acts.place(what)
		if ap != Vector3.INF:
			return ap
	match what:
		"start", "men":
			return _men_centre()
		"squads":
			return _squads_centre()
		"fence":
			return _men_centre().lerp(spots.get("fence", _men_centre()), 0.6)
		"hq":
			return spots.hq
		"lorry":
			var v: Vehicle = watch.vehicle(Vehicle.Kind.TRUCK)
			return _flat(v.global_position) if v != null else spots.hq
		"point":
			return _squads_centre().lerp(spots.point, 0.55)
		"contact":
			for sq in watch.our_squads():
				if sq.in_contact():
					return _flat(sq.centre())
			return _squads_centre()
		"square":
			return spots.get("square", spots.point)
		"fob_site", "post_site":
			return spots.get(what, _squads_centre())
		"fob":
			var f: Fob = watch.fob(true)
			return _flat(f.global_position) if f != null else spots.get("fob_site", _squads_centre())
		"trench_line":
			if spots.has("trench_a"):
				return (spots.trench_a + spots.trench_b) * 0.5
		"pull_back":
			var f: Fob = watch.fob(true)
			return _flat(f.global_position) if f != null else _squads_centre()
		"attack":

			if attack_target_at != Vector3.INF and spots.has("attack_from"):
				var dir: = _flat(spots.attack_from) - attack_target_at
				if dir.length() > 1.0:
					return attack_target_at + dir.normalized() * APPROACH_CAM
				return attack_target_at
	return Vector3.INF



func _glide(to: Vector3, force: bool) -> void :
	if to == Vector3.INF or not game.has_method("camera_position"):
		return
	if not force and _t - _hands_t < HANDS_OFF:
		_look_want = to
		return
	_look_want = Vector3.INF
	_glide_from = game.camera_position()
	_glide_to = Vector3(to.x, 0.0, to.z)
	_glide_t = 0.0


func _camera(delta: float) -> void :
	var p: Vector3 = game.camera_position()

	if float(game.get("_intro_t")) >= 0.0:
		_cam_last = p
		return

	if _cam_last != Vector3.INF and Vector2(p.x - _cam_last.x, p.z - _cam_last.z).length() > 0.05:
		var ours: = _cam_set != Vector3.INF and Vector2(p.x - _cam_set.x, p.z - _cam_set.z).length() < 0.05
		if not ours:
			_hands_t = _t
			_glide_t = 1000000000.0
	_cam_set = Vector3.INF
	if _glide_t < GLIDE and _glide_to != Vector3.INF:
		_glide_t += delta
		var k: = clampf(_glide_t / GLIDE, 0.0, 1.0)
		k = 1.0 - pow(1.0 - k, 3.0)
		var at: = _glide_from.lerp(_glide_to, k)
		game.look_at_ground(at)
		_cam_set = game.camera_position()
	_cam_last = game.camera_position()

	if _look_want != Vector3.INF and _t - _hands_t > 12.0:
		_look_want = Vector3.INF




func _card() -> Dictionary:
	var s: = STEPS.at(_step)
	if s.is_empty() or _step < 0:
		return {}
	var b: = _beat_now()
	var line: = String(s.goal)
	var mouse: = ""
	var keys: Array = []
	var ticks: Array = []
	if not b.is_empty() and b.has("wait") and _started:
		if String(b.get("card", "")) != "":
			line = String(b.card)


		var ci = b.get("card_if", [])
		if ci is Array and (ci as Array).size() == 2 and watch.done(String(ci[0])):
			line = String(ci[1])
		mouse = String(b.get("mouse", ""))
		keys = b.get("keys", [])
		if String(b.wait) == "camera_all":
			ticks = [["MOVE", watch.cam_moved], ["ZOOM", watch.cam_zoomed], ["TURN", watch.cam_turned]]
		elif String(b.wait) in ["house_ours", "at_the_house"] and acts != null:
			ticks = acts.drill_ticks()
	if String(s.id) == "end":
		line = ""
	return {"chapter": int(s.chapter), "line": line, "mouse": mouse, "keys": keys, "ticks": ticks, "at": _step, 
		"of": STEPS.count(), "done": float(_step) / float(STEPS.count()), "skip": true, 
		"look": _look_want != Vector3.INF}



func _cues() -> Array:
	var b: = _beat_now()
	var p: = 0.0
	if not b.is_empty() and b.has("say") and voice.line == _line and _line != "":
		p = voice.progress()
	var best: = -1.0
	var out: Array = []
	for e: Array in _shown:
		var f: = float(e[0])
		if f <= p + 0.0001 and f >= best:
			if f > best:
				out = []
				best = f
			out.append_array(e.slice(1))
	return out




func _items() -> Array:
	var out: Array = []
	for cue: Dictionary in _cues():
		var n: = out.size()
		_resolve(cue, out)
		if out.size() > n:
			var g: = str(cue)
			for i in range(n, out.size()):
				var it: Dictionary = out[i]




				if String(it.get("t", "")) == "ghost":
					continue


				it["g"] = g + String(it.get("sub", ""))
	return out



static func _sub(out: Array, from: int, tag: String) -> void :
	for i in range(from, out.size()):
		(out[i] as Dictionary)["sub"] = tag


func _resolve(cue: Dictionary, out: Array) -> void :
	if cue.has("flow"):
		_flow(cue, out)
	elif cue.has("ui"):
		_ui(cue, out)
	elif cue.has("world"):
		_world(String(cue.world), out)
	elif cue.has("keys"):
		var kset: = String(cue["keys"])
		if kset == "camera":
			out.append({"t": "keys", "id": "keys:camera", "set": "camera", 
				"done": {"move": watch.cam_moved, "zoom": watch.cam_zoomed, "turn": watch.cam_turned}})
		elif kset == "help":
			out.append({"t": "keys", "id": "keys:help", "set": "list", "keys": ["?"]})
	elif cue.has("ghost"):
		_ghost(String(cue.ghost), out)






func _pick_one(out: Array) -> void :
	var sq = _assault_squad()
	var r: = _mark_of(sq)
	if r.size.x > 1.0:
		out.append({"t": "frame", "id": "mark:one", "r": r, "click": "left"})
	else:
		_ui({"ui": "unit_marks"}, out)
	if sq != null and is_instance_valid(sq):
		out.append({"t": "ring", "id": "pick_one", "at": _flat(sq.centre()), "r": 6.0})



func _assault_squad():
	var foe_at: Vector3 = spots.get("picket", Vector3.INF)
	var best = null
	var best_d: = INF
	for sq in watch.our_squads():
		var d: = 0.0
		if foe_at != Vector3.INF:
			d = _flat(sq.centre()).distance_to(foe_at)
		if sq.in_contact():
			d -= 10000.0
		if d < best_d:
			best_d = d
			best = sq
	return best



func _mark_of(sq) -> Rect2:
	if sq == null or not is_instance_valid(sq):
		return Rect2()
	var bar = command.get("_unit_roster")
	if bar == null or not is_instance_valid(bar):
		return Rect2()
	var items = bar.get("_items")
	if not (items is Array):
		return Rect2()
	for it in items:
		if it == null or not is_instance_valid(it) or not (it is Control) or not (it as Control).is_visible_in_tree():
			continue
		var e = it.get("e")
		if e is Dictionary and (e as Dictionary).get("sq") == sq:
			return (it as Control).get_global_rect()
	return Rect2()


func _holds_any() -> bool:
	return not (command.held_squads() as Array).is_empty() or not (command.selected_men as Array).is_empty()



const ON_CARD: = ["squad_ammo", "ammo_auto", "assault_plays", "assault_tile", "squad_rows", "foot_throws", "squad_card"]


func _flow(cue: Dictionary, out: Array) -> void :
	match String(cue.flow):
		"select":
			var then: Dictionary = cue.then
			if ON_CARD.has(String(then.get("ui", ""))) and (command.held_squads() as Array).size() != 1:
				_pick_one(out)
			elif not _holds_any():
				_ui({"ui": "unit_marks"}, out)
				_ghost("click_men", out)
			else:
				_resolve(then, out)
		"build":
			var tool: int = CommandLayer.Tool.get(String(cue.tool), -1)
			var tab: = String(cue.tab)
			var cat: int = {"base": RtsSidebar.CAT_BUILDINGS, "def": RtsSidebar.CAT_DEFENCES, 
				"inf": RtsSidebar.CAT_INFANTRY}.get(tab, RtsSidebar.CAT_BUILDINGS)
			var side = command.get("_rts_sidebar")
			var in_hand: = bool(command.get("build_mode")) and int(command.get("tool")) == tool
			if in_hand and String(cue.get("where", "")) != "":
				var where: = String(cue.where)
				_world(where, out)
				match String(cue.tool):
					"OUTPOST":
						_ghost("press_drag_post", out)
					"TRENCH":
						_ghost("draw_trench", out)
					_:
						_ghost("click_" + where, out)
				return
			var on_tab: = side != null and is_instance_valid(side) and int(side.get("_category")) == cat
			var card: Rect2 = coach.ui_rect("card_build", {"tool": String(cue.tool)})
			if card.size.x < 1.0:
				card = coach.ui_rect("card_unit", {"tool": String(cue.tool)})
			if card.size.x < 1.0:
				card = coach.ui_rect("card_works", {"tool": String(cue.tool)})
			if on_tab and card.size.x > 1.0:
				out.append({"t": "frame", "id": "card:" + String(cue.tool), "r": card, "click": "left"})
				return
			var key: String = "tab_" + String({"base": "base", "def": "def", "inf": "inf"}.get(tab, "base"))
			var r: Rect2 = coach.ui_rect(key)
			if r.size.x > 1.0:
				out.append({"t": "frame", "id": key, "r": r, "click": "left"})
			else:
				var tuck: Rect2 = coach.ui_rect("tuck")
				if tuck.size.x > 1.0:
					out.append({"t": "frame", "id": "tuck", "r": tuck, "click": "left"})
		"panel":
			var f: Fob = watch.hq() if String(cue.base) == "hq" else watch.fob(false)
			if f == null:
				return
			var button: = String(cue.button)
			if watch._panel_on(f):
				var r: Rect2 = coach.ui_rect(button)
				if r.size.x > 1.0:
					out.append({"t": "frame", "id": "panel:" + button, "r": r, "click": "" if button == "fob_menu" else "left"})
				return
			_world("hq" if String(cue.base) == "hq" else "fob", out)
			var s: Vector2 = coach.screen_of(f.global_position)
			if s != Vector2.INF:
				out.append({"t": "ghost", "id": "ghost:base", "g": "click", "b": s})
		"assault_auto":

			if acts == null:
				return
			var held: Array = command.held_squads()
			if held.size() != 1:
				if not _holds_any():
					_ui({"ui": "unit_marks"}, out)
					_ghost("click_men", out)
				else:
					_pick_one(out)
				return
			var hs = held[0]
			if hs.assault == null or int(hs.assault.pick) != AssaultPlay.Play.AUTO:
				var tr: Rect2 = coach.play_tile(AssaultPlay.card_of(AssaultPlay.Play.AUTO))
				if tr.size.x > 1.0:
					out.append({"t": "frame", "id": "tile:auto", "r": tr, "click": "left"})
				else:
					_ui({"ui": "assault_plays"}, out)
			else:
				acts.world("house", out)
				_ghost("rclick_house", out)
		"garrison":

			if acts == null:
				return
			if not _holds_any():
				_ui({"ui": "unit_marks"}, out)
				_ghost("click_men", out)
				return
			var fm = command.get("_fort_menu")
			if fm != null and is_instance_valid(fm) and (fm as CanvasItem).is_visible_in_tree():
				var hb = fm.get("_hold")
				if hb != null and is_instance_valid(hb) and (hb as Control).is_visible_in_tree():
					out.append({"t": "frame", "id": "fort:garrison", "r": (hb as Control).get_global_rect(), "click": "left"})
					return
			acts.world("house", out)
			_ghost("rclick_house", out)
		"rocket":

			if acts == null or acts.at_sq == null or not is_instance_valid(acts.at_sq):
				return
			var hold: Array = command.held_squads()
			if hold.size() != 1 or hold[0] != acts.at_sq:
				var mr: = _mark_of(acts.at_sq)
				if mr.size.x > 1.0:
					out.append({"t": "frame", "id": "mark:at", "r": mr, "click": "left"})
				else:
					_ui({"ui": "unit_marks"}, out)
				out.append({"t": "ring", "id": "at_team", "at": _flat(acts.at_sq.centre()), "r": 5.0})
				return
			var dp = command.get("direct_plan")
			if dp == null or not dp.is_open() or int(dp.tool) != int(dp.ROCKET):
				var rr: Rect2 = coach.ui_rect("orders_rocket", {"all": true})
				if rr.size.x > 1.0:
					out.append({"t": "frame", "id": "ui:orders_rocket", "r": rr, "click": "left"})
				return
			acts.world("tank", out)
			_ghost("click_tank", out)
		"back":





			if acts == null:
				return
			var hb: Array = command.held_squads()
			var nb: = out.size()
			if hb.is_empty() and not _holds_any():
				_ui({"ui": "unit_marks"}, out)
				_ghost("click_men", out)
				_sub(out, nb, ":men")
				return
			var playing = null
			for bsq in hb:
				if bsq.assault != null and int(bsq.assault.pick) != AssaultPlay.Play.DEFAULT:
					playing = bsq
			if playing != null:

				if hb.size() != 1:
					var one: = _mark_of(playing)
					if one.size.x > 1.0:
						out.append({"t": "frame", "id": "mark:back", "r": one, "click": "left", "sub": ":one"})
					else:
						_ui({"ui": "unit_marks"}, out)
						_sub(out, nb, ":one")
					return
				var dt: Rect2 = coach.play_tile(AssaultPlay.card_of(AssaultPlay.Play.DEFAULT))
				if dt.size.x > 1.0:


					out.append({"t": "frame", "id": "tile:default", "r": dt, "click": "left", "sub": ":tile", "hook": true})
				else:
					_ui({"ui": "assault_plays"}, out)
					_sub(out, nb, ":tile")
				return
			acts.world("trench0", out)
			_ghost("rclick_trench0", out)
			_sub(out, nb, ":trench")
		"crew":



			if watch.fob(true) == null:
				return
			var nc: = out.size()
			if not _holds_any():
				_ui({"ui": "unit_marks"}, out)
				_ghost("click_men", out)
				_sub(out, nc, ":men")
				return
			_world("fob", out)
			_ghost("rclick_fob", out)
			_sub(out, nc, ":site")
		"assault":
			if not _holds_any():
				_flow({"flow": "select", "then": {}}, out)
				return
			var picked: = false
			for sq in command.held_squads():
				if sq.assault != null and int(sq.assault.pick) != AssaultPlay.Play.DEFAULT:
					picked = true
			if not picked:
				var r: Rect2 = coach.play_tile(AssaultPlay.Play.ASSAULT)
				if r.size.x > 1.0:
					out.append({"t": "frame", "id": "tile:2", "r": r, "click": "left"})
			else:
				_ghost("rclick_enemy", out)


func _ui(cue: Dictionary, out: Array) -> void :
	var key: = String(cue.ui)
	var click: = String(cue.get("click", ""))
	var r: = Rect2()
	match key:
		"roof_button":

			var fv = game.get("floor_view")
			if fv != null and is_instance_valid(fv) and fv.has_method("roof_rect") and acts != null:
				r = fv.roof_rect(acts.house_b())
			if r.size.x > 1.0:
				out.append({"t": "frame", "id": "roof_button", "r": r, "click": "left"})
			return
		"step_skip":

			r = coach.skip_rect()
			if r.size.x > 1.0:
				out.append({"t": "frame", "id": "step_skip", "r": r, "click": "left"})
			return
		"unit_marks":
			r = coach.ui_rect("unit_mark", {"all": true})
		"squad_card":
			r = coach.ui_rect("squad_deck")
			if r.size.x < 1.0:
				r = coach.ui_rect("squad_card")
		"squad_ammo":
			r = coach.ui_rect("squad_deck")
		"squad_rows":
			for k in ["orders_stance", "orders_fire", "orders_breach", "orders_blow", "orders_secure", "orders_bound"]:
				var g: Rect2 = coach.ui_rect(k, {"all": true})
				if g.size.x > 1.0:
					r = g if r.size.x < 1.0 else r.merge(g)
		"foot_throws":
			for k in ["orders_smoke", "orders_grenade", "orders_rocket"]:
				var g: Rect2 = coach.ui_rect(k, {"all": true})
				if g.size.x > 1.0:
					r = g if r.size.x < 1.0 else r.merge(g)
		"assault_tile":
			var tile = cue.get("tile", 0)
			var i: = 0
			if tile is String and tile == "sweep":
				i = int(fmod((_t - _shown_from) / 0.24, float(AssaultPlay.PICKS)))
			elif tile is String and tile == "running":
				i = -1
				for sq in watch.our_squads():
					if sq.assault != null and sq.assault.active():
						i = AssaultPlay.card_of(int(sq.assault.play))
				if i < 0:
					return
			else:
				i = int(tile)
			r = coach.play_tile(i)
			if r.size.x > 1.0:
				out.append({"t": "frame", "id": "tile:%s" % str(tile), "r": r, "click": click})
			return
		"card":
			r = coach.ui_rect("card_build", {"tool": String(cue.get("tool", ""))})
		_:
			r = coach.ui_rect(key)
	if r.size.x > 1.0:
		out.append({"t": "frame", "id": "ui:" + key, "r": r, "click": click})


func _world(what: String, out: Array) -> void :
	if acts != null and acts.world(what, out):
		return
	match what:
		"men":
			for s in watch.our_men():
				out.append({"t": "dot", "id": "man:%d" % s.get_instance_id(), "at": s.global_position, "r": 0.9})
		"covered":
			for s in watch.our_men():
				if s.brain != null and int(s.brain.state) in SoldierBrain.HOLD_STATES:
					out.append({"t": "dot", "id": "man:%d" % s.get_instance_id(), "at": s.global_position, "r": 0.9})
		"squad_new":
			var sqs: Array = watch.our_squads()
			if not sqs.is_empty():
				for m in (sqs.back() as Squad).alive():
					if is_instance_valid(m.body):
						out.append({"t": "dot", "id": "man:%d" % m.body.get_instance_id(), "at": m.body.global_position, "r": 0.9})
		"hq":
			var f: Fob = watch.hq()
			if f != null:
				out.append({"t": "ring", "id": "hq", "at": f.global_position, "r": 11.0})
				out.append({"t": "pin", "id": "hq:pin", "at": f.global_position, "word": "HQ"})
		"road_hq":
			_road(watch.hq(), "road:hq", out)
		"road_fob":
			_road(watch.fob(false), "road:fob", out)
		"lorry":
			var v: Vehicle = watch.vehicle(Vehicle.Kind.TRUCK)
			if v != null:
				out.append({"t": "ring", "id": "lorry", "at": v.global_position, "r": 3.8})
		"digger":
			var v: Vehicle = watch.vehicle(Vehicle.Kind.EXCAVATOR)
			if v != null:
				out.append({"t": "ring", "id": "digger", "at": v.global_position, "r": 3.6})
				out.append({"t": "pin", "id": "digger:pin", "at": v.global_position, "word": "DIGGER"})
		"fence":
			out.append({"t": "ring", "id": "fence", "at": spots.fence, "r": 3.0})
			out.append({"t": "pin", "id": "fence:pin", "at": spots.fence, "word": "HERE"})
		"point", "point_ring":
			var p = point_obj()
			var word: String = ("POINT %s" % String(p.letter)) if p != null else "POINT"
			out.append({"t": "ring", "id": "point", "at": spots.point, "r": 9.0})
			out.append({"t": "pin", "id": "point:pin", "at": spots.point, "word": word})
		"square":
			if spots.get("square", Vector3.INF) != Vector3.INF:
				out.append({"t": "ring", "id": "square", "at": spots.square, "r": 8.0})
				out.append({"t": "pin", "id": "square:pin", "at": spots.square, "word": "VILLAGE SQUARE"})
		"build_ground":
			var f: Fob = watch.hq()
			if f != null:
				out.append({"t": "ghostring", "id": "ground", "at": f.global_position, "r": 24.0})
		"barracks":
			var b: Facility = watch.barracks(false)
			if b != null:
				out.append({"t": "ring", "id": "barracks", "at": b.global_position, "r": 7.0})
				out.append({"t": "pin", "id": "barracks:pin", "at": b.global_position, "word": "BARRACKS"})
		"crates":
			var f: Fob = watch.hq()
			if f != null:
				out.append({"t": "pin", "id": "crates:pin", "at": f.global_position, "word": "AMMUNITION"})
		"enemy":
			for sq in picket + attackers + (acts.garrison if acts != null else []):
				if not is_instance_valid(sq):
					continue
				for m in sq.members:
					if not is_instance_valid(m) or not is_instance_valid(m.body):
						continue
					var s = m.body
					if s.dead or s.downed or s.surrendered or not (s as Node3D).is_visible_in_tree():
						continue
					out.append({"t": "dot", "id": "foe:%d" % s.get_instance_id(), "at": s.global_position, "r": 1.0, "red": true})
		"fob_site":
			var f: Fob = watch.fob(true)
			if f != null:
				_world("fob", out)
			elif spots.has("fob_site"):
				out.append({"t": "ring", "id": "fob_site", "at": spots.fob_site, "r": 10.0})
				out.append({"t": "pin", "id": "fob_site:pin", "at": spots.fob_site, "word": "FORWARD BASE"})
		"fob":
			var f: Fob = watch.fob(true)
			if f != null:
				out.append({"t": "ring", "id": "fob", "at": f.global_position, "r": 11.0})
				out.append({"t": "pin", "id": "fob:pin", "at": f.global_position, "word": "FORWARD BASE"})
		"post_site":
			if watch.outpost() == null and spots.has("post_site"):
				out.append({"t": "ring", "id": "post_site", "at": spots.post_site, "r": 7.0})
				out.append({"t": "pin", "id": "post_site:pin", "at": spots.post_site, "word": "OUTPOST"})
		"chain":
			var pts: Array = []
			var words: Array = []
			for pair in [[watch.hq(), "HQ"], [watch.fob(false), "FORWARD BASE"], [watch.outpost(), "OUTPOST"]]:
				if pair[0] != null:
					pts.append(_flat((pair[0] as Node3D).global_position))
					words.append(pair[1])
			if pts.size() >= 2:
				out.append({"t": "chain", "id": "chain", "pts": pts, "words": words})
		"runner":
			var o: Fob = watch.outpost()
			if o != null:
				var best = null
				var bd: = INF
				for s in watch.our_men():
					if s.cls == null or s.cls.kind != SoldierClass.Kind.PORTER:
						continue
					var d: float = s.global_position.distance_to(o.global_position)
					if d < bd:
						bd = d
						best = s
				if best != null:
					out.append({"t": "ring", "id": "runner", "at": best.global_position, "r": 1.6})
					out.append({"t": "pin", "id": "runner:pin", "at": best.global_position, "word": "RUNNER"})
		"trench_line":
			if spots.has("trench_a"):
				out.append({"t": "line3", "id": "trench_line", "a": spots.trench_a, "b": spots.trench_b})
		"trench":
			var lines: Array = watch.trench_lines()
			if not lines.is_empty():
				var l: PackedVector2Array = (lines.back() as Dictionary).line
				if l.size() >= 2:
					var path: = PackedVector3Array()
					for q in l:
						path.append(Vector3(q.x, 0.0, q.y))
					out.append({"t": "road", "id": "trench", "path": path})
		"mg_site":
			if spots.has("mg_site") and watch.nests().is_empty():
				out.append({"t": "ring", "id": "mg_site", "at": spots.mg_site, "r": 3.5})
				out.append({"t": "pin", "id": "mg_site:pin", "at": spots.mg_site, "word": "MACHINE GUN"})
		"mg":
			var ns: Array = watch.nests()
			if not ns.is_empty():
				out.append({"t": "ring", "id": "mg", "at": (ns[0] as Node3D).global_position, "r": 2.6})
			else:

				var at: Vector3 = watch.mg_work_at()
				if at != Vector3.INF:
					out.append({"t": "ring", "id": "mg", "at": at, "r": 2.6})
					out.append({"t": "pin", "id": "mg:pin", "at": at, "word": "MACHINE GUN"})
		"attack":



			if spots.has("attack_from") and attack_target_at != Vector3.INF:
				var dir: = _flat(spots.attack_from) - attack_target_at
				dir = dir.normalized() if dir.length() > 1.0 else Vector3.FORWARD
				out.append({"t": "line3", "id": "attack:way", "a": attack_target_at + dir * APPROACH_FAR, 
					"b": attack_target_at + dir * APPROACH_NEAR, "red": true})
				out.append({"t": "pin", "id": "attack:pin", "at": attack_target_at + dir * APPROACH_PIN, "word": "ENEMY", 
					"red": true})


func _road(f: Fob, id: String, out: Array) -> void :
	if f == null:
		return
	var net = game.supply
	if net.has_method("haul_path"):
		var path: PackedVector3Array = net.haul_path(f)
		if path.size() >= 2:
			out.append({"t": "road", "id": id, "path": path})


func _ghost(g: String, out: Array) -> void :
	var c = coach
	match g:
		"click_men":
			var m: = _men_centre()
			var s: Vector2 = c.screen_of(m)
			if s != Vector2.INF:
				out.append({"t": "ghost", "id": "ghost:" + g, "g": "click", "b": s})
		"rclick_fence", "rclick_point":
			var p: Vector3 = spots.get(g.substr(7), Vector3.INF)
			var s: Vector2 = c.screen_of(p) if p != Vector3.INF else Vector2.INF
			if s != Vector2.INF:
				out.append({"t": "ghost", "id": "ghost:" + g, "g": "rclick", "b": s, "btn": "right"})
		"box_squads":
			var box: = Rect2()
			var any: = false
			for sq in watch.our_squads():
				for m in sq.alive():
					if not is_instance_valid(m.body):
						continue
					var s: Vector2 = c.screen_of(m.body.global_position)
					if s == Vector2.INF:
						continue
					box = box.expand(s) if any else Rect2(s, Vector2.ZERO)
					any = true
			if any:
				box = box.grow(26.0)
				out.append({"t": "ghost", "id": "ghost:box", "g": "box", "a": box.position, "b": box.end})
		"rclick_enemy":
			for sq in picket + attackers:
				if not is_instance_valid(sq):
					continue
				for m in sq.members:
					if is_instance_valid(m) and is_instance_valid(m.body) and not m.body.dead and not m.body.surrendered\
					and (m.body as Node3D).is_visible_in_tree():
						var s: Vector2 = c.screen_of(m.body.global_position)
						if s != Vector2.INF:
							out.append({"t": "ghost", "id": "ghost:enemy", "g": "rclick", "b": s, "btn": "right"})
							return
		"digger_site", "digger_trench":
			var v: Vehicle = watch.vehicle(Vehicle.Kind.EXCAVATOR)
			var to: = Vector3.INF
			if g == "digger_site":
				var b: Facility = watch.barracks(false)
				to = b.global_position if b != null else Vector3.INF
			else:
				var lines: Array = watch.trench_lines()
				if not lines.is_empty():
					var l: PackedVector2Array = (lines.back() as Dictionary).line
					if not l.is_empty():
						var mid: = l[l.size() / 2]
						to = Vector3(mid.x, 0.0, mid.y)
			if v != null and to != Vector3.INF:
				var s0: Vector2 = c.screen_of(v.global_position)
				var s1: Vector2 = c.screen_of(to)
				if s0 != Vector2.INF and s1 != Vector2.INF:
					out.append({"t": "ghost", "id": "ghost:" + g, "g": "two", "a": s0, "b": s1})
		"rclick_fob":

			var fg: Fob = watch.fob(true)
			var sf: Vector2 = c.screen_of(fg.global_position) if fg != null else Vector2.INF
			if sf != Vector2.INF:
				out.append({"t": "ghost", "id": "ghost:fob", "g": "rclick", "b": sf, "btn": "right"})
		"rclick_mg":
			var ns: Array = watch.nests()
			var gun_at: Vector3 = (ns[0] as Node3D).global_position if not ns.is_empty() else watch.mg_work_at()
			if gun_at != Vector3.INF:
				var s: Vector2 = c.screen_of(gun_at)
				if s != Vector2.INF:
					out.append({"t": "ghost", "id": "ghost:mg", "g": "rclick", "b": s, "btn": "right"})
		"rclick_trench0", "rclick_house", "click_tank":

			if acts == null or not acts.on():
				return
			var at: = Vector3.INF
			if g == "rclick_trench0":
				at = acts.trench.at
			elif g == "rclick_house":
				at = acts.house.at
			elif acts.tank != null and is_instance_valid(acts.tank) and not acts.tank.dead and (acts.tank as Node3D).visible:
				at = acts.tank.global_position
			var s: Vector2 = c.screen_of(at) if at != Vector3.INF else Vector2.INF
			if s != Vector2.INF:
				if g == "click_tank":
					out.append({"t": "ghost", "id": "ghost:" + g, "g": "click", "b": s})
				else:
					out.append({"t": "ghost", "id": "ghost:" + g, "g": "rclick", "b": s, "btn": "right"})
		"rclick_trench":
			var lines: Array = watch.trench_lines()
			if not lines.is_empty():
				var l: PackedVector2Array = (lines.back() as Dictionary).line
				if not l.is_empty():
					var mid: = l[l.size() / 2]
					var s: Vector2 = c.screen_of(Vector3(mid.x, 0.0, mid.y))
					if s != Vector2.INF:
						out.append({"t": "ghost", "id": "ghost:trench", "g": "rclick", "b": s, "btn": "right"})
		"press_drag_post":
			if spots.has("post_site"):
				var s0: Vector2 = c.screen_of(spots.post_site)
				var s1: Vector2 = c.screen_of(spots.post_site + STAGE._dir(spots.post_site, spots.enemy_hq) * 14.0)
				if s0 != Vector2.INF and s1 != Vector2.INF:
					out.append({"t": "ghost", "id": "ghost:post", "g": "hold", "a": s0, "b": s1})
		"draw_trench":
			if spots.has("trench_a"):
				var s0: Vector2 = c.screen_of(spots.trench_a)
				var s1: Vector2 = c.screen_of(spots.trench_b)
				if s0 != Vector2.INF and s1 != Vector2.INF:
					out.append({"t": "ghost", "id": "ghost:trench_draw", "g": "line", "a": s0, "b": s1})
		_:

			if g.begins_with("click_"):
				var at: Vector3 = Vector3.INF
				var where: = g.substr(6)
				if where == "build_ground":
					var f: Fob = watch.hq()
					if f != null:
						at = f.global_position + STAGE._dir(f.global_position, spots.point) * 14.0
				else:
					at = spots.get(where, Vector3.INF)
				var s: Vector2 = c.screen_of(at) if at != Vector3.INF else Vector2.INF
				if s != Vector2.INF:
					out.append({"t": "ghost", "id": "ghost:" + g, "g": "click", "b": s})



func _flash_shown() -> void :
	for it: Dictionary in _items():
		if String(it.get("t", "")) == "frame":
			coach.flash(it.r)




func _men_centre() -> Vector3:
	var men: Array = watch.our_men() if watch != null else []
	if men.is_empty():
		return spots.get("hq", Vector3.ZERO)
	var c: = Vector3.ZERO
	for s in men:
		c += s.global_position
	return _flat(c / float(men.size()))


func _squads_centre() -> Vector3:
	var sqs: Array = watch.our_squads()
	if sqs.is_empty():
		return _men_centre()
	var c: = Vector3.ZERO
	for sq in sqs:
		c += sq.centre()
	return _flat(c / float(sqs.size()))


static func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)


static func _v(p) -> String:
	if p is Vector3 and p != Vector3.INF:
		return "(%d, %d)" % [roundi(p.x), roundi(p.z)]
	return "--"


func _note(s: String) -> void :
	if UserArgs.args.has("--log"):
		print("[tutorial] %.1f  %s" % [_t, s])
	if PlayLog.on:
		PlayLog.note("TUTORIAL", s)




func step_id() -> String:
	return String(STEPS.at(_step).get("id", ""))


func beat_index() -> int:
	return _beat


func waiting_on() -> String:
	var b: = _beat_now()
	return String(b.wait) if not b.is_empty() and b.has("wait") and _started else ""


func items_now() -> Array:
	return _items()
