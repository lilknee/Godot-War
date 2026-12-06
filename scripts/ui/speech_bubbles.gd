class_name SpeechBubbles
extends RefCounted

































































































enum Kind{SPEECH, SHOUT, THOUGHT}



const GLASS: = preload("res://scripts/ui/bubble_glass.gd")



const SHOUTS: = preload("res://scripts/fx/battle_shouts.gd")






const LINES: Array = [
	{"id": &"hit", "kind": Kind.SHOUT, "hold": 2.2, "rest": 1.0, "stagger": 1.1, 
		"texts": ["I'M HIT!", "AH! I'M SHOT!", "ARGH! I'M HIT!", "I'M BLEEDING!", "THEY GOT ME!", 
			"AAH! MY ARM!", "MY LEG!", "AGH! THEY HIT ME!", "I'VE BEEN HIT!", "GAH! THAT'S BLOOD!"]}, 
	{"id": &"grenade", "kind": Kind.SHOUT, "hold": 1.6, "rest": 0.5, "stagger": 0.0, 
		"texts": ["GRENADE!", "FRAG OUT!", "GRENADE OUT!", "FIRE IN THE HOLE!", "EAT THIS!", 
			"TAKE COVER!"]}, 



	{"id": &"smoke", "kind": Kind.SHOUT, "hold": 2.2, "rest": 1.0, "stagger": 0.0, 
		"texts": ["SMOKE OUT!", "POPPING SMOKE!", "SMOKE! COVER HIM!", "THROWING SMOKE!", 
			"SMOKE GOING OUT!", "SMOKE! GO WHEN IT'S UP!", "SCREEN HIM!"]}, 
	{"id": &"melee", "kind": Kind.SHOUT, "hold": INF, "rest": 0.0, "stagger": 0.0, 
		"texts": ["HAND TO HAND!", "GET OFF ME!", "COME ON THEN!", "AARGH!", "HE'S ON ME!", 
			"I'LL KILL YOU!"]}, 



	{"id": &"jam", "kind": Kind.SHOUT, "hold": 2.0, "rest": 8.0, "stagger": 0.0, 
		"texts": ["STOPPAGE!", "IT'S JAMMED!"]}, 


	{"id": &"throwback", "kind": Kind.SHOUT, "hold": 1.6, "rest": 0.5, "stagger": 0.0, 
		"texts": ["THROWING IT BACK!"]}, 
	{"id": &"medic", "kind": Kind.SHOUT, "hold": 3.0, "rest": 4.5, "stagger": 2.2, 
		"texts": ["MEDIC!", "HELP!", "CAN'T FEEL MY LEGS!", "HELP ME!", "I'M BLEEDING OUT!", 
			"SOMEBODY!", "DON'T LEAVE ME!", "MEDIC! OVER HERE!", "I CAN'T MOVE!", "PLEASE... HELP...", 
			"MY STOMACH...", "I NEED A MEDIC!", "GET ME OUT OF HERE!", "MAMA..."]}, 
	{"id": &"pinned", "kind": Kind.SHOUT, "hold": INF, "rest": 3.0, "stagger": 0.9, 
		"texts": ["PINNED DOWN!", "CAN'T MOVE!", "WE'RE PINNED!", "KEEP YOUR HEADS DOWN!", 
			"TOO MUCH FIRE!", "I CAN'T GET UP!", "STAY DOWN!"]}, 
	{"id": &"rpg", "kind": Kind.SHOUT, "hold": 1.8, "rest": 1.0, "stagger": 0.0, 
		"texts": ["BACKBLAST CLEAR!", "ROCKET!", "CLEAR BEHIND!", "RPG OUT!", "FIRING!"]}, 
	{"id": &"fire", "kind": Kind.SHOUT, "hold": 2.4, "rest": 7.0, "stagger": 0.7, 
		"texts": ["TAKING FIRE!", "CONTACT!", "INCOMING!", "THEY'RE SHOOTING AT US!", 
			"WHERE'S IT COMING FROM?!", "GET DOWN!", "CONTACT FRONT!", "THEY'VE SEEN US!"]}, 
	{"id": &"dry", "kind": Kind.SHOUT, "hold": INF, "rest": 4.0, "stagger": 0.6, 
		"texts": ["OUT OF AMMO!", "I'M OUT!", "I'M DRY!", "NO AMMO!", "EMPTY! I'M EMPTY!", 
			"ANYONE GOT A MAG?!", "I NEED AMMO!"]}, 
	{"id": &"noroute", "kind": Kind.SPEECH, "hold": 3.0, "rest": 6.0, "stagger": 0.0, 
		"texts": ["CAN'T GET THERE!", "NO WAY THROUGH!", "IT'S BLOCKED!", "HOW DO I GET THERE?", 
			"THERE'S NO PATH!"]}, 
	{"id": &"mandown", "kind": Kind.SHOUT, "hold": 3.0, "rest": 8.0, "stagger": 0.8, 
		"texts": ["MAN DOWN!", "HE'S HIT!", "WE'VE GOT A CASUALTY!", "SOMEBODY'S DOWN!", 
			"COVER ME, I'M GOING!", "HOLD ON, I'M COMING!"]}, 
	{"id": &"drag", "kind": Kind.SPEECH, "hold": 3.0, "rest": 9.0, "stagger": 0.0, 
		"texts": ["GOT YOU, HOLD ON!", "I'VE GOT YOU!", "HANG IN THERE!", "NEARLY THERE!", 
			"DON'T YOU DIE ON ME!", "STAY WITH ME!"]}, 
	{"id": &"heal", "kind": Kind.SPEECH, "hold": 3.0, "rest": 8.0, "stagger": 0.0, 
		"texts": ["STAY WITH ME!", "LOOK AT ME! STAY AWAKE!", "PRESSURE ON IT!", "YOU'LL BE FINE!", 
			"KEEP BREATHING!", "TALK TO ME!"]}, 
	{"id": &"escort", "kind": Kind.SPEECH, "hold": 3.0, "rest": 12.0, "stagger": 0.0, 
		"texts": ["I'VE GOT HIM", "TAKING HIM BACK", "LEAN ON ME", "EASY... ONE STEP AT A TIME", 
			"WE'RE GETTING YOU OUT"]}, 
	{"id": &"withdraw", "kind": Kind.SPEECH, "hold": 3.0, "rest": 8.0, "stagger": 0.0, 
		"texts": ["PULLING BACK!", "FALL BACK!", "WE'RE LEAVING!", "BACK! BACK!", "GO! GO! GO!", 
			"GET OUT OF HERE!"]}, 
	{"id": &"laststand", "kind": Kind.SHOUT, "hold": 3.0, "rest": 10.0, "stagger": 0.0, 
		"texts": ["LAST STAND!", "NOT ONE STEP BACK!", "COME AND GET IT!", "WE HOLD HERE!", 
			"TO THE LAST ROUND!"]}, 
	{"id": &"rearm", "kind": Kind.THOUGHT, "hold": 3.0, "rest": 10.0, "stagger": 0.0, 
		"texts": ["GOING TO REARM", "NEED MORE AMMO", "BACK FOR AMMO", "OFF TO THE CRATE", 
			"MAGS... NEED MAGS"]}, 
	{"id": &"grab", "kind": Kind.THOUGHT, "hold": 2.5, "rest": 10.0, "stagger": 0.0, 
		"texts": ["GRABBING AMMO", "FILLING UP", "LOADING MAGS", "TOPPING UP"]}, 
	{"id": &"drop", "kind": Kind.SPEECH, "hold": 2.5, "rest": 10.0, "stagger": 0.0, 
		"texts": ["AMMO HERE!", "CRATE'S DOWN!", "COME AND GET IT!", "AMMO! HELP YOURSELVES!"]}, 
	{"id": &"scavenge", "kind": Kind.THOUGHT, "hold": 2.5, "rest": 10.0, "stagger": 0.0, 
		"texts": ["TAKING HIS AMMO", "HE WON'T NEED THESE", "SORRY, MATE...", "CHECKING HIS POUCHES"]}, 
	{"id": &"flank", "kind": Kind.SPEECH, "hold": 2.5, "rest": 10.0, "stagger": 0.0, 
		"texts": ["FLANKING!", "GOING ROUND!", "ROUND THE SIDE!", "MOVING TO FLANK!", 
			"I'LL GET BEHIND THEM!"]}, 
	{"id": &"dig", "kind": Kind.THOUGHT, "hold": 3.0, "rest": 14.0, "stagger": 0.0, 
		"texts": ["DIGGING IN", "MORE DIRT...", "DEEPER...", "SPADE WORK", "NEARLY DEEP ENOUGH"]}, 
	{"id": &"hatch", "kind": Kind.THOUGHT, "hold": 2.5, "rest": 10.0, "stagger": 0.0, 
		"texts": ["MOUNTING UP", "GETTING IN", "CLIMBING ABOARD", "INTO THE HULL"]}, 
	{"id": &"repair", "kind": Kind.THOUGHT, "hold": 3.0, "rest": 12.0, "stagger": 0.0, 
		"texts": ["FIXING IT", "NEEDS A WRENCH", "PATCHING HER UP", "WHERE'S THE SPANNER..."]}, 
	{"id": &"lastmag", "kind": Kind.SPEECH, "hold": 3.0, "rest": 15.0, "stagger": 0.0, 
		"texts": ["LAST MAG!", "ONE MAG LEFT!", "I'M NEARLY OUT!", "RUNNING LOW!", "MAKE THEM COUNT..."]}, 


	{"id": &"onrope", "kind": Kind.SHOUT, "hold": 2.6, "rest": 6.5, "stagger": 0.0, 
		"texts": ["GOT IT! PULL!", "I'VE GOT IT!", "PULL ME IN!", "PULL!", "HURRY!", 
			"DON'T STOP!", "GET ME OUT!"]}, 
	{"id": &"surrender", "kind": Kind.SHOUT, "hold": 3.0, "rest": 9.0, "stagger": 0.0, 
		"texts": ["DON'T SHOOT!", "I GIVE UP!", "I SURRENDER!", "PLEASE! DON'T SHOOT!", 
			"NO MORE! NO MORE!", "I'M DONE!"]}, 
]


const TALK: = &"talk"

const URGENT: = {&"hit": true, &"medic": true, &"grenade": true, &"smoke": true, 
	&"melee": true, &"surrender": true, &"onrope": true, &"throwback": true}


const THROWBACK_REACH: = 3.8


const STATE_LINE: = {
	SoldierBrain.State.RESCUE_GO: &"mandown", SoldierBrain.State.RESCUE_DRAG: &"drag", 
	SoldierBrain.State.RESCUE_HEAL: &"heal", SoldierBrain.State.ESCORT: &"escort", 
	SoldierBrain.State.WITHDRAW: &"withdraw", SoldierBrain.State.LAST_STAND: &"laststand", 
	SoldierBrain.State.FETCH_CRATE: &"rearm", SoldierBrain.State.DRAW_AMMO: &"rearm", 
	SoldierBrain.State.RESUPPLY: &"grab", SoldierBrain.State.DEPLOY_CRATE: &"drop", 
	SoldierBrain.State.SCAVENGE: &"scavenge", SoldierBrain.State.MANOEUVRE: &"flank", 
	SoldierBrain.State.DIG: &"dig", SoldierBrain.State.CREW_UP: &"hatch", 
	SoldierBrain.State.REPAIR: &"repair", 
}


const HIT_DROP: = 6.0
const FIRE_SUPPRESSION: = 0.55


const HIT_FOR: = 2.2
const FIRE_FOR: = 2.4


const TICK_EVERY: = 6

const POP: = 0.16
const FADE: = 0.28




const MAX_ON_SCREEN: = 4

static var places: = 28 if UserArgs.args.has("--nobubblecap") else MAX_ON_SCREEN





const KEEP_NEARER: = 0.8

const SAME_PX: = 44.0






const NEAR_ZOOM: = 60.0
const FAR_ZOOM: = 118.0


const MIN_SCALE: = 0.64


const FONT_PX: = 11.0
const FONT_MIN: = 9.0
const PAD: = Vector2(6.0, 4.0)



const LIFT_STEP: = 4.0
const LIFT_MAX: = 96.0
const LIFT_GAP: = 3.0



const ALPHA: = 0.74
const INK_ALPHA: = 0.9
static var PAPER: = Color(0.985, 0.975, 0.93, 1.0)
static var PAPER_THOUGHT: = Color(0.94, 0.96, 0.99, 1.0)
static var INK: = Color(0.07, 0.06, 0.08, 1.0)
static var INK_ALARM: = Color(0.62, 0.06, 0.04, 1.0)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.32)
const OUTLINE_W: = 1.6








const BURST_PITCH: = 13.0
const BURST_OUT: = 3.4
const BURST_IN: = 0.9
const SOFTEN: = 0.27

static var enabled: = not UserArgs.args.has("--nobubbles")
static var _font: Font = null






static func menu_up(game: Node) -> bool:
	if game == null:
		return false
	for key: String in ["menu", "army_menu", "force_menu", "loadout_menu", "tester_menu"]:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and bool(m.get("visible")):
			return true
	return false

static var _meshes: = {}


static func ui_look_changed() -> void :
	_meshes.clear()




var _mem: = {}
var _live: = 0



var _shown: = {}
var _leaving: = {}




func _line_for(s: Soldier, m: Dictionary, now: float) -> Dictionary:
	var br: = s.brain as SoldierBrain
	var hp_was: float = float(m.get("hp", s.hp))
	m["hp"] = s.hp
	if not s.throwing:
		m.erase("tb")
	var hit: = hp_was - s.hp >= HIT_DROP and not s.downed and not s.dead
	if hit:
		m["hit_at"] = now
		m["hit_delay"] = _stagger_of(m, _line(&"hit"))
	if s.surrendered:
		return _line(&"surrender")
	if s.downed:

		if s.rope_by != null and s.rope_hold >= 0.9:
			return _line(&"onrope")
		return _line(&"medic") if not s.being_dragged and not s.being_healed else {}
	if now - float(m.get("hit_at", - INF)) < HIT_FOR + float(m.get("hit_delay", 0.0)):
		return _line(&"hit")
	if s.throwing:
		if s.throw_is_smoke():
			return _line(&"smoke")


		if not m.has("tb"):
			m["tb"] = SHOUTS.enabled and _throwing_back(s)
		return _line(&"throwback") if bool(m["tb"]) else _line(&"grenade")
	if s.in_melee:
		return _line(&"melee")
	if SHOUTS.enabled and s.jammed():
		return _line(&"jam")
	if br != null and br._pinned:
		return _line(&"pinned")
	if s.firing_rpg:
		return _line(&"rpg")
	var sup_was: float = float(m.get("sup", s.suppression))
	m["sup"] = s.suppression
	if s.suppression >= FIRE_SUPPRESSION and sup_was < FIRE_SUPPRESSION:
		m["fire_at"] = now
		m["fire_delay"] = _stagger_of(m, _line(&"fire"))
	if now - float(m.get("fire_at", - INF)) < FIRE_FOR + float(m.get("fire_delay", 0.0))\
	and s.suppression >= FIRE_SUPPRESSION * 0.7:
		return _line(&"fire")
	if s.dry():
		return _line(&"dry")
	if br != null:


		if br._no_route_at > - INF and br._now() - br._no_route_at < 4.0:
			return _line(&"noroute")
		var job = STATE_LINE.get(br.state)
		if job != null:
			return _line(job)
	if s.spare_mags <= 0 and s.ammo > 0 and s.cls != null and s.cls.mags > 0:
		return _line(&"lastmag")
	return {}


static var _by_id: = {}
static func _line(id: StringName) -> Dictionary:
	if _by_id.is_empty():
		for l in LINES:
			_by_id[l["id"]] = l
	return _by_id[id]



static func texts_of(id: StringName) -> Array:
	return _line(id)["texts"]







func tick(game: Node) -> void :
	_live = 0
	if game == null or not (enabled or for_voices(game)):
		return
	if enabled and GLASS.on:
		GLASS.warm()
		_learn_names(game)


	var now: float = SimClock.s()
	var ours: int = game.player_team
	var talk = game.get("interrogation")
	if talk != null and not is_instance_valid(talk):
		talk = null
	var sqt = game.get("squad_talk")
	var cfg = game.get("cfg")
	var watch_all: bool = cfg != null and bool(cfg.get("spectator"))
	var seen: = {}
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or s.carrier != null:
			continue



		var talking: bool = talk != null and talk.in_talk(s)
		var engaged: bool = talking or (talk != null and talk.engaged(s))

		var chatter: Dictionary = sqt.saying(s) if sqt != null else {}
		var theirs: bool = s.team != ours and not engaged and watch_all\
		and not chatter.is_empty()
		if s.team != ours and not engaged and not theirs:
			continue
		var id: = s.get_instance_id()
		var m: Dictionary = _mem.get(id, {})
		if m.is_empty():
			_mem[id] = m
			m["seed"] = Interrogation.seed_of(game, s)
		m["who"] = s
		seen[id] = true
		var rests: Dictionary = m.get("rests", {})
		if rests.is_empty():
			m["rests"] = rests
		var said: StringName = m.get("line", &"")


		if talking:
			var u: Dictionary = Interrogation.part_now(talk.saying(s), now)
			if not u.is_empty():
				if said != TALK or float(m.get("since", - INF)) != float(u["since"]):
					if said != &"" and said != TALK:
						rests[said] = now + float(_line(said)["rest"])
					m["last"] = m.get("line", &"")
					m["last_text"] = m.get("text", "")
					m["last_kind"] = m.get("kind", Kind.SPEECH)
					m["fading"] = now if said != &"" else - INF
					m["line"] = TALK
					m["text"] = u["text"]
					m["kind"] = int(u["kind"])
					m["since"] = float(u["since"])
					m["show_at"] = float(u["since"])
					m["until"] = float(u["until"])
				_live += 1
				continue
		var line: Dictionary = {} if engaged or theirs else _line_for(s, m, now)


		if not engaged and not chatter.is_empty()\
		and (line.is_empty() or not URGENT.has(line.get("id", &""))):
			if said != TALK or float(m.get("since", - INF)) != float(chatter["since"]):
				if said != &"" and said != TALK:
					rests[said] = now + float(_line(said)["rest"])
				m["last"] = m.get("line", &"")
				m["last_text"] = m.get("text", "")
				m["last_kind"] = m.get("kind", Kind.SPEECH)
				m["fading"] = now if said != &"" else - INF
				m["line"] = TALK
				m["text"] = chatter["text"]
				m["kind"] = int(chatter["kind"])
				m["since"] = float(chatter["since"])
				m["show_at"] = float(chatter["since"])
				m["until"] = float(chatter["until"])
			_live += 1
			continue
		var want: StringName = line.get("id", &"") if not line.is_empty() else &""
		if want != said:

			if want != &"" and now < float(rests.get(want, - INF)):
				want = &""
			if want != said:
				if said != &"":
					if said != TALK:
						rests[said] = now + float(_line(said)["rest"])
					m["last"] = said
					m["last_text"] = m.get("text", "")
					m["last_kind"] = m.get("kind", Kind.SPEECH)
					m["fading"] = now
				m["line"] = want
				if want != &"":

					var delay: float = _stagger_of(m, line)
					if want == &"hit":
						delay = float(m.get("hit_delay", delay))
					elif want == &"fire":
						delay = float(m.get("fire_delay", delay))
					m["text"] = _deal(m, line)
					m["kind"] = int(line["kind"])
					m["show_at"] = now + delay
					m["since"] = now + delay
					m["until"] = now + delay + float(line["hold"])
					_shout(game, s, want, String(m["text"]), delay)
				else:
					m["since"] = now
				said = want
		elif said != &"" and now > float(m.get("until", INF)):

			if said != TALK:
				rests[said] = now + float(_line(said)["rest"])
			m["last"] = said
			m["last_text"] = m.get("text", "")
			m["last_kind"] = m.get("kind", Kind.SPEECH)
			m["fading"] = now
			m["line"] = &""
			said = &""
		if said != &"" or (now - float(m.get("fading", - INF)) < FADE and m.get("last", &"") != &""):
			_live += 1



	var freed: Array = []
	for id in _mem:
		if seen.has(id):
			continue
		var m: Dictionary = _mem[id]
		var who = m.get("who")
		if who == null or not is_instance_valid(who):
			freed.append(id)
			continue
		if String(m.get("line", "")) != "":
			m["last"] = m["line"]
			m["last_text"] = m.get("text", "")
			m["last_kind"] = m.get("kind", Kind.SPEECH)
			m["fading"] = now
			m["line"] = &""


	for id in freed:
		_mem.erase(id)
	if _mem.size() > seen.size() + 32:
		for id in _mem.keys():
			if not seen.has(id):
				_mem.erase(id)

	if not enabled:
		_live = 0




static func _shout(game: Node, s: Soldier, id: StringName, text: String, delay: float) -> void :
	if not SHOUTS.OWN.has(id):
		return
	var sh = game.get("shouts")
	if sh != null and is_instance_valid(sh):
		sh.said(s, id, text, delay)






static func _throwing_back(s: Soldier) -> bool:
	var g = s.game
	if g == null or not is_instance_valid(g):
		return false
	var at: = s.global_position
	for n in g.grenades:
		if n == null or not is_instance_valid(n) or not (n is Grenade) or n is SmokeGrenade or not (n as Grenade).live:
			continue
		if int((n as Grenade).team) != int(s.team) and (n as Node3D).global_position.distance_to(at) < THROWBACK_REACH:
			return true
	return false




static func for_voices(game: Node) -> bool:
	if game == null or not SHOUTS.enabled or menu_up(game):
		return false
	var sh = game.get("shouts")
	return sh != null and is_instance_valid(sh) and sh.listening()




var _names_for: = -1
var _names_tick: = 0
static var _bank_names: = false


func _learn_names(game: Node) -> void :
	if not _bank_names:
		_bank_names = true
		for bank in SquadTalk.NAMES:
			for nm in bank:
				GLASS.learn(String(nm))
		for nm in Interrogation.NAMES:
			GLASS.learn(String(nm))
	_names_tick += 1
	var n: int = game.soldiers.size()
	if n == _names_for and _names_tick % 32 != 0:
		return
	_names_for = n
	for s in game.soldiers:
		if is_instance_valid(s) and s is Soldier and (s as Soldier).record != null:
			GLASS.learn((s as Soldier).record.call_name())




static func _wears_badge(s: Soldier) -> bool:
	if s.cls != null and s.cls.kind != SoldierClass.Kind.RIFLEMAN:
		return true
	return s.record != null and (s.record.grade > 0 or s.record.trade == ServiceRecord.Trade.AIR)




static func _plates(game: Node) -> Array:
	var cmd = game.get("command")
	if cmd == null or not is_instance_valid(cmd):
		return []
	var marks = cmd.get("_unit_marks")
	if marks == null or not is_instance_valid(marks) or not marks.has_method("rects"):
		return []
	return marks.rects()






func _deal(m: Dictionary, line: Dictionary) -> String:
	var texts: Array = line["texts"]
	var n: = texts.size()
	if n <= 1:
		return String(texts[0]) if n == 1 else String(line.get("text", ""))
	var id: StringName = line["id"]
	var counts: Dictionary = m.get("counts", {})
	if counts.is_empty():
		m["counts"] = counts
	var count: int = int(counts.get(id, 0))
	counts[id] = count + 1
	var seed: int = int(m.get("seed", 0))
	var k: = Interrogation.mix(seed, hash(id), count) % n
	var lasts: Dictionary = m.get("lasts", {})
	if lasts.is_empty():
		m["lasts"] = lasts
	var prev: int = int(lasts.get(id, -1))
	if k == prev:
		k = (k + 1 + Interrogation.mix(seed, count, 7) % (n - 1)) % n
	lasts[id] = k
	return String(texts[k])





func _stagger_of(m: Dictionary, line: Dictionary) -> float:
	var most: float = float(line.get("stagger", 0.0))
	if most <= 0.0:
		return 0.0
	var seed: int = int(m.get("seed", 0))
	var moment: int = Time.get_ticks_msec() / 50
	return most * float(Interrogation.mix(seed, moment, 3) % 1000) / 1000.0





func draw(c: CanvasItem, game: Node, cam: Camera3D, badge_scale: float, 
		held: Callable, marked: bool) -> void :
	if not enabled or game == null or cam == null or _live == 0:
		_shown.clear()
		_leaving.clear()
		return
	var zoom_k: float = 1.0 - smoothstep(NEAR_ZOOM, FAR_ZOOM, cam.size)
	if zoom_k <= 0.0:
		_shown.clear()
		_leaving.clear()
		return


	var now: float = SimClock.s()
	var size: Vector2 = c.get_viewport_rect().size
	var mid: = size * 0.5
	var rows: Array = []
	for id in _mem:
		var m: Dictionary = _mem[id]
		var s = m.get("who")



		if s == null or not is_instance_valid(s) or not (s is Soldier) or s.retired\
		or not s.visible:
			continue



		if (s.get("below") == true) != (game.get("view_below") == true):
			continue
		var draw_line: StringName = m.get("line", &"")
		var text: String = String(m.get("text", ""))
		var kind: int = int(m.get("kind", Kind.SPEECH))
		var fading: = false
		if draw_line != &"" and now < float(m.get("show_at", - INF)):

			draw_line = &""
		if draw_line == &"":

			var f: = float(m.get("fading", - INF))
			if now - f < FADE and m.get("last", &"") != &"":
				draw_line = m["last"]
				text = String(m.get("last_text", ""))
				kind = int(m.get("last_kind", Kind.SPEECH))
				fading = true
			else:
				continue
		if text == "":
			continue
		var world: Vector3 = s.global_position + Vector3.UP * UnitBadge.ANCHOR_UP
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		if p.x < -120.0 or p.y < -60.0 or p.x > size.x + 120.0 or p.y > size.y + 60.0:
			continue




		var age: float = POP * 2.0 if fading else maxf(now - float(m.get("since", now)), 0.0)
		var a: float = zoom_k
		if fading:
			a *= 1.0 - clampf((now - float(m["fading"])) / FADE, 0.0, 1.0)






		var over: bool = (held.call(s) and _wears_badge(s)) if GLASS.on else (held.call(s) or marked)
		rows.append([rank_key(p.distance_squared_to(mid), _shown.has(id)), p, text, kind, 
			age, a, over, id])
	rows.sort_custom( func(x, y): return x[0] < y[0])
	var s: float = clampf(badge_scale, MIN_SCALE, 1.0)
	if GLASS.on and GLASS.close:
		_draw_close(c, game, cam, rows, s, now, size)
		return
	var font: = _the_font()
	var fs: = maxf(FONT_PX * s, FONT_MIN)
	var picked: = pick(rows, s <= MIN_SCALE + 0.001, places)



	var placed: = {}
	for r in picked:
		placed[r[7]] = float(_shown.get(r[7], now))
		_leaving.erase(r[7])
	for id in _shown:
		if not placed.has(id):
			_leaving[id] = now
	_shown = placed
	var rects: Array = []
	if GLASS.on:
		rects.append_array(_plates(game))
	for r in picked:
		_draw_row(c, r, clampf(now - float(placed[r[7]]), 0.0, r[4]), r[5], s, fs, font, rects)
	for r in rows:
		if placed.has(r[7]) or not _leaving.has(r[7]):
			continue
		var t: float = (now - float(_leaving[r[7]])) / FADE
		if t < 1.0:
			_draw_row(c, r, r[4], r[5] * (1.0 - t), s, fs, font, rects)
	for id in _leaving.keys():
		if now - float(_leaving[id]) >= FADE:
			_leaving.erase(id)






func _draw_close(c: CanvasItem, game: Node, cam: Camera3D, rows: Array, s: float, now: float, 
		screen: Vector2) -> void :
	var at_floor: bool = s <= MIN_SCALE + 0.001
	var k: float = maxf(s, GLASS.MIN_K)
	var px: int = GLASS.px_for(k)
	var font: Font = GLASS.the_font()
	var plates: Array = _plates(game)
	var hard: Array = []

	var picked: Array = []
	for r in rows:
		if picked.size() >= places:
			break
		var twice: = false
		for q in picked:
			var qr: Array = q[0]
			if (at_floor or qr[2] == r[2])\
			and (qr[1] as Vector2).distance_squared_to(r[1]) < SAME_PX * SAME_PX:
				twice = true
				break
		if twice:
			continue
		var id = r[7]
		var m: Dictionary = _mem.get(id, {})
		var who = m.get("who")
		if who == null or not is_instance_valid(who):
			continue
		var text: String = GLASS.sentence(r[2])
		var w: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		var body: Vector2 = GLASS.body_for(w, px, k)
		var tip: Vector2 = GLASS.head_tip(who, cam, s, m, now, bool(r[6]))
		var up: bool = _shown.has(id)
		var prev: Array = m.get("g_place", []) if up else []
		var got: Array = GLASS.place(tip, body, k, hard, plates, screen, prev, up, 
			now - float(m.get("g_since", - INF)) > GLASS.DWELL, _leans_left(r, rows), 
			float(m.get("g_up", 0.0)))
		if got.is_empty():
			continue


		if prev.is_empty() or bool(prev[0]) != bool(got[0]):
			m["g_since"] = now
		m["g_place"] = got
		hard.append(Rect2(tip + GLASS.corner_of(body, k, got[0], got[1], float(m.get("g_up", 0.0))), 
			body).grow(1.5))
		picked.append([r, tip, text, w, body, got, m])

	var placed: = {}
	for q in picked:
		var id = (q[0] as Array)[7]
		placed[id] = float(_shown.get(id, now))
		_leaving.erase(id)
	for id in _shown:
		if not placed.has(id):
			_leaving[id] = now
	_shown = placed
	for q in picked:
		var r: Array = q[0]
		GLASS.draw_close(c, q[1], q[2], q[3], q[4], px, int(r[3]) == Kind.THOUGHT, 
			clampf(now - float(placed[r[7]]), 0.0, r[4]), r[5], k, q[5], q[6])
	for r in rows:
		var id = r[7]
		if placed.has(id) or not _leaving.has(id):
			continue
		var t: float = (now - float(_leaving[id])) / FADE
		var m: Dictionary = _mem.get(id, {})
		var who = m.get("who")
		if t >= 1.0 or not m.has("g_place") or who == null or not is_instance_valid(who):
			continue
		var text: String = GLASS.sentence(r[2])
		var w: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		GLASS.draw_close(c, GLASS.head_tip(who, cam, s, m, now, bool(r[6])), text, w, 
			GLASS.body_for(w, px, k), px, int(r[3]) == Kind.THOUGHT, r[4], r[5] * (1.0 - t), k, 
			m["g_place"], m)
	for id in _leaving.keys():
		if now - float(_leaving[id]) >= FADE:
			_leaving.erase(id)




static func _leans_left(r: Array, rows: Array) -> bool:
	var at: Vector2 = r[1]
	var best: = INF
	var left: = false
	for q in rows:
		if q[7] == r[7]:
			continue
		var d: Vector2 = (q[1] as Vector2) - at
		if absf(d.y) > 44.0 or absf(d.x) > 170.0:
			continue
		if d.length_squared() < best:
			best = d.length_squared()
			left = d.x > 0.0
	return left




static func rank_key(d2: float, shown: bool) -> float:
	return d2 * (KEEP_NEARER * KEEP_NEARER if shown else 1.0)










static func pick(rows: Array, at_floor: bool, cap: int) -> Array:
	var out: Array = []
	for r in rows:
		if out.size() >= cap:
			break
		var twice: = false
		for q in out:
			if (at_floor or q[2] == r[2])\
			and (q[1] as Vector2).distance_squared_to(r[1]) < SAME_PX * SAME_PX:
				twice = true
				break
		if not twice:
			out.append(r)
	return out


func _draw_row(c: CanvasItem, r: Array, age: float, alpha: float, s: float, fs: float, 
		font: Font, rects: Array) -> void :
	var text: String = r[2]
	var kind: int = r[3]
	if GLASS.on:
		var at: Vector2 = _tip_of(r[1], s, true) if r[6] else (r[1] as Vector2) - Vector2(0.0, GLASS.OVER_MAN * s)
		GLASS.draw_row(c, at, text, kind == Kind.THOUGHT, age, alpha, s, rects)
		return
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fs))).x
	var body: = Vector2(w + PAD.x * 2.0 * s, fs + PAD.y * 2.0 * s)
	var tip: Vector2 = _tip_of(r[1], s, r[6])
	var lift: = _lay_out(tip, kind, body, s, rects)
	_draw_one(c, tip, text, kind, body, w, fs, age, alpha, s, lift)



func live() -> bool:
	return _live > 0




static func _tip_of(p: Vector2, s: float, over_badge: bool) -> Vector2:
	if over_badge:
		var m: = UnitBadge.plate_centre(p, 1.0, s)
		return Vector2(p.x, m.y - UnitBadge.R * s * UnitBadge.ASPECT - 3.0 * s)
	return p - Vector2(0.0, UnitBadge.TIP_GAP * s)





static func _lay_out(tip: Vector2, kind: int, body: Vector2, s: float, rects: Array) -> float:
	var lift: = 0.0
	var pad: = (BURST_OUT + 2.0) * s
	for _try in 8:
		var cen: = tip + _body_centre(kind, body, s, lift)
		var rect: = Rect2(cen - body * 0.5 - Vector2(pad, pad), body + Vector2(pad, pad) * 2.0)
		var over: Rect2 = Rect2()
		var hit: = false
		for q in rects:
			if (q as Rect2).intersects(rect):
				hit = true
				over = q
				break
		if not hit:
			rects.append(rect)
			return lift

		var need: float = rect.end.y - over.position.y + LIFT_GAP
		lift = minf(ceilf((lift + need) / LIFT_STEP) * LIFT_STEP, LIFT_MAX)
		if lift >= LIFT_MAX:
			break
	var cen: = tip + _body_centre(kind, body, s, lift)
	rects.append(Rect2(cen - body * 0.5 - Vector2(pad, pad), body + Vector2(pad, pad) * 2.0))
	return lift



func _draw_one(c: CanvasItem, tip: Vector2, text: String, kind: int, body: Vector2, w: float, 
		fs: float, age: float, alpha: float, s: float, lift: float) -> void :
	var s_pop: = 1.0
	if age < POP:
		var t: = clampf(age / POP, 0.0, 1.0)
		s_pop = lerpf(0.6, 1.1, t)
	elif age < POP * 1.8:
		s_pop = lerpf(1.1, 1.0, (age - POP) / (POP * 0.8))
	var font: = _the_font()
	var mesh: = _bubble_mesh(kind, body, s, lift)
	var col: = Color(1.0, 1.0, 1.0, alpha * ALPHA)
	c.draw_mesh(mesh, null, Transform2D(0.0, Vector2(s_pop, s_pop), 0.0, tip), col)
	var ink: = INK_ALARM if kind == Kind.SHOUT else INK
	ink.a = alpha * INK_ALPHA
	var box_c: = _body_centre(kind, body, s, lift)
	var at: = tip + (box_c + Vector2( - w * 0.5, fs * 0.36)) * s_pop
	c.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fs * s_pop)), ink)


static func _the_font() -> Font:
	if _font == null:
		_font = MenuStyle.font(800, 14, 0.4)
	return _font




static func _body_centre(kind: int, body: Vector2, s: float, lift: = 0.0) -> Vector2:
	var tail: float = (10.0 if kind != Kind.THOUGHT else 13.0) * s
	return Vector2(body.x * 0.18, - (tail + lift + body.y * 0.5))




static func _bubble_mesh(kind: int, body: Vector2, s: float, lift: float) -> ArrayMesh:
	var key: = "%d|%d|%d|%d|%d" % [kind, int(round(body.x)), int(round(body.y)), 
		int(round(s * 20.0)), int(round(lift))]
	var have: ArrayMesh = _meshes.get(key)
	if have != null:
		return have
	var pen: = UnitBadge._MeshPen.new()
	var outline: = _outline(kind, body, s, lift)
	var paper: = PAPER_THOUGHT if kind == Kind.THOUGHT else PAPER
	var shadow_off: = Vector2(2.0, 2.5) * s
	var moved: = PackedVector2Array()
	for q in outline:
		moved.append(q + shadow_off)
	pen.fill(moved, SHADOW)
	pen.fill(outline, paper)
	pen.stroke(outline, INK, OUTLINE_W * maxf(s, 0.7), true)
	if kind == Kind.THOUGHT:

		var c0: = _body_centre(kind, body, s, lift)
		for k in 2:
			var t: = 0.3 + 0.34 * float(k)
			var cen: = Vector2(c0.x * (1.0 - t) * 0.3, lerpf(c0.y + body.y * 0.5, 0.0, t))
			var r: = (3.4 - 1.3 * float(k)) * s
			var ring: = _circle(cen, r, 12)
			var ring_s: = PackedVector2Array()
			for q in ring:
				ring_s.append(q + shadow_off)
			pen.fill(ring_s, SHADOW)
			pen.fill(ring, paper)
			pen.stroke(ring, INK, OUTLINE_W * maxf(s, 0.7) * 0.85, true)
	var mesh: = pen.mesh()
	_meshes[key] = mesh
	return mesh


static func _circle(cen: Vector2, r: float, n: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in n:
		var a: = TAU * float(i) / float(n)
		out.append(cen + Vector2(cos(a), sin(a)) * r)
	return out



static func _outline(kind: int, body: Vector2, s: float, lift: float) -> PackedVector2Array:
	var c: = _body_centre(kind, body, s, lift)
	var hw: = body.x * 0.5
	var hh: = body.y * 0.5
	var out: = PackedVector2Array()
	match kind:
		Kind.SPEECH:

			var r: = minf(6.0 * s, hh * 0.8)
			var tail_x: = c.x - hw * 0.35
			var tail_w: = 5.0 * s
			_arc(out, Vector2(c.x + hw - r, c.y - hh + r), r, - PI * 0.5, 0.0, 6)
			_arc(out, Vector2(c.x + hw - r, c.y + hh - r), r, 0.0, PI * 0.5, 6)
			out.append(Vector2(tail_x + tail_w, c.y + hh))
			out.append(Vector2.ZERO)
			out.append(Vector2(tail_x - tail_w * 0.6, c.y + hh))
			_arc(out, Vector2(c.x - hw + r, c.y + hh - r), r, PI * 0.5, PI, 6)
			_arc(out, Vector2(c.x - hw + r, c.y - hh + r), r, PI, PI * 1.5, 6)
		Kind.SHOUT:
			out = _burst(c, hw, hh, s)
		_:

			var n: = 14
			var rx: = hw + 7.0 * s
			var ry: = hh + 4.5 * s
			for i in n:
				var a0: = TAU * float(i) / float(n)
				var a1: = TAU * float(i + 1) / float(n)

				for k in 4:
					var t: = float(k) / 4.0
					var a: = lerpf(a0, a1, t)
					var bulge: = sin(t * PI) * 3.2 * s
					out.append(c + Vector2(cos(a) * (rx + bulge), sin(a) * (ry + bulge)))
	return out





static func _burst(c: Vector2, hw: float, hh: float, s: float) -> PackedVector2Array:
	var bw: = hw + 3.5 * s
	var bh: = hh + 2.5 * s
	var rc: = minf(7.0 * s, bh * 0.7)
	var walk: = _round_rect_walk(c, bw, bh, rc, BURST_PITCH * maxf(s, 0.7))
	var n: = walk.size()
	if n < 6:
		return _circle(c, bw, 12)


	var tail_at: = Vector2(c.x - hw * 0.3, c.y + bh)
	var tail_i: = 0
	var best: = INF
	for i in n:
		var d: float = (walk[i][0] as Vector2).distance_squared_to(tail_at)
		if d < best:
			best = d
			tail_i = i
	var teeth: = PackedVector2Array()
	for i in n:
		var j: = (tail_i + i) % n
		var p: Vector2 = walk[j][0]
		var nm: Vector2 = walk[j][1]
		var k: float = (BURST_OUT if i % 2 == 1 else - BURST_IN) * s
		teeth.append(p + nm * k)


	var soft: = _soften(teeth)
	var out: = PackedVector2Array()
	var base_l: = (walk[tail_i][0] as Vector2) + Vector2(-3.2, 0.0) * s
	var base_r: = (walk[tail_i][0] as Vector2) + Vector2(2.6, 0.0) * s



	out.append(base_r)
	out.append(Vector2.ZERO)
	out.append(base_l)
	for i in range(1, soft.size() - 1):
		out.append(soft[i])
	return out




static func _soften(poly: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var n: = poly.size()
	for i in n:
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		out.append(a.lerp(b, SOFTEN))
		out.append(a.lerp(b, 1.0 - SOFTEN))
	return out





static func _round_rect_walk(c: Vector2, hw: float, hh: float, rc: float, 
		pitch: float) -> Array:
	var segs: Array = []

	var ex: = hw - rc
	var ey: = hh - rc
	var corners: = [
		[Vector2(ex, - ey), - PI * 0.5, 0.0], [Vector2(ex, ey), 0.0, PI * 0.5], 
		[Vector2( - ex, ey), PI * 0.5, PI], [Vector2( - ex, - ey), PI, PI * 1.5]]
	var edges: = [
		[Vector2( - ex, - hh), Vector2(ex, - hh), Vector2(0, -1)], [Vector2(hw, - ey), Vector2(hw, ey), Vector2(1, 0)], 
		[Vector2(ex, hh), Vector2( - ex, hh), Vector2(0, 1)], [Vector2( - hw, ey), Vector2( - hw, - ey), Vector2(-1, 0)]]
	var total: = 0.0
	for i in 4:
		var e: Array = edges[i]
		var l: float = (e[1] as Vector2).distance_to(e[0])
		segs.append(["edge", e[0], e[1], e[2], l])
		total += l
		var k: Array = corners[i]
		var al: float = rc * PI * 0.5
		segs.append(["arc", k[0], k[1], k[2], al])
		total += al
	var n: = maxi(int(round(total / pitch)), 6)
	if n % 2 == 1:
		n += 1
	var step: = total / float(n)
	var out: Array = []
	var seg_i: = 0
	var seg_t: = 0.0
	for i in n:
		var d: = step * float(i)
		while seg_i < segs.size() - 1 and d - seg_t > float(segs[seg_i][4]):
			seg_t += float(segs[seg_i][4])
			seg_i += 1
		var sg: Array = segs[seg_i]
		var along: float = clampf((d - seg_t) / maxf(float(sg[4]), 0.001), 0.0, 1.0)
		if sg[0] == "edge":
			out.append([c + (sg[1] as Vector2).lerp(sg[2], along), sg[3]])
		else:
			var a: float = lerpf(float(sg[2]), float(sg[3]), along)
			var nm: = Vector2(cos(a), sin(a))
			out.append([c + (sg[1] as Vector2) + nm * rc, nm])
	return out


static func _arc(into: PackedVector2Array, cen: Vector2, r: float, a0: float, a1: float, 
		n: int) -> void :
	for i in n + 1:
		var a: = lerpf(a0, a1, float(i) / float(n))
		into.append(cen + Vector2(cos(a), sin(a)) * r)
