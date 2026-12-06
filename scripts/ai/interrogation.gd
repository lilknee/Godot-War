class_name Interrogation
extends RefCounted
























































































enum Stage{NONE, PLEAD, CLOSING, CUFFING, MARCH, DONE, HELD, WAIT}
const STAGE_NAME: = ["NONE", "PLEAD", "CLOSING", "CUFFING", "MARCH", "DONE", "HELD", "WAIT"]


const SPEECH: = 0
const SHOUT: = 1
const THOUGHT: = 2

static var enabled: = not UserArgs.args.has("--noprisonertalk")


const THINK_EVERY: = 0.1

const CLOSE_R: = 11.0
const CUFF_R: = 1.9



const PLEAD_FIRST: = 0.35
const PLEAD_EVERY: = 4.6
const PLEAD_JITTER: = 2.6
const ALONE_AFTER: = 28.0

const CLOSE_EVERY: = 3.1
const CLOSE_JITTER: = 1.4

const CUFF_REPLY: = 1.7


const MARCH_OPEN_AT: = 0.9
const MARCH_FIRST_Q: = 3.2
const GAP: = 1.5
const GAP_JITTER: = 1.2

const ANSWER_AFTER: = 0.45
const PART_AFTER: = 0.25

const HOLD_BASE: = 1.7
const HOLD_PER_CHAR: = 0.058
const HOLD_MAX: = 4.3


const RECRUIT_R: = 4.0
const RECRUIT_WITHIN: = 3.0






const HELD_STILL: = 3.0
const HELD_KNEEL: = 0.6



const WAIT_STILL: = 1.0
const WAIT_OPEN_AT: = 0.3
const WAIT_KNEEL_OUT: = 0.3
const HELD_FIRST: = 5.0
const HELD_EVERY: = 22.0
const HELD_JITTER: = 12.0

const HATCH_TELL_R: = 90.0

const TOLD_CONF: = 0.7

const TOLD_LIGHT_R: = 30.0


const MASS_N: = 6
const MASS_R: = 130.0

const MOVING: = 0.5




const PLEAS: Array = [
	"DON'T SHOOT!", "I GIVE UP!", "I SURRENDER!", "PLEASE! DON'T SHOOT!", 
	"NO MORE! I'M DONE!", "I'M UNARMED!", "DON'T KILL ME!", "HANDS UP! SEE? HANDS UP!", 
	"I HAVE CHILDREN!", "IT'S OVER, I QUIT!", "PLEASE... NO MORE...", 
]

const ALONE: Array = [
	"IS ANYBODY THERE?", "HELLO?!", "SOMEBODY COME AND GET ME!", "I SAID I GIVE UP!", 
	"DON'T LEAVE ME OUT HERE!", 
]

const ORDERS: Array = [
	"HANDS UP! DON'T MOVE!", "ON YOUR KNEES!", "DON'T YOU MOVE!", "KEEP 'EM UP!", 
	"DROP IT! DROP EVERYTHING!", "STAY RIGHT THERE!", "HANDS WHERE I CAN SEE THEM!", 
	"I'VE GOT ONE! COVER ME!", "EASY... EASY NOW...", "NOBODY SHOOT! HE'S GIVING UP!", 
]

const CLOSING_REPLIES: Array = [
	"OKAY! OKAY!", "I'M NOT ARMED!", "PLEASE...", "DON'T SHOOT, I'M NOT MOVING!", 
	"I'M DONE FIGHTING!", "IT'S ON THE GROUND! LOOK!", 
]

const CUFF_ORDERS: Array = [
	"TURN AROUND.", "HANDS BEHIND YOUR BACK.", "DON'T TRY ANYTHING.", 
	"YOU'RE COMING WITH ME.", "ARMS BACK. NOW.", "TURN ROUND. SLOWLY.", 
]
const CUFF_REPLIES: Array = [
	"EASY, EASY...", "OKAY... OKAY...", "DON'T HURT ME.", "I'LL DO WHAT YOU SAY.", 
	"THEY'RE TOO TIGHT...", "ALRIGHT. ALRIGHT.", 
]

const WAIT_ORDERS: Array = [
	"DOWN. STAY DOWN.", "GET DOWN AND STAY THERE.", "HEAD DOWN. WE WAIT.", 
	"NOT YET. WE GO WHEN IT'S QUIET.", "STAY LOW. NOBODY MOVES TILL IT'S CLEAR.", 
	"ON YOUR KNEES. AND STAY THERE.", 
]

const MARCH_OPENERS: Array = [
	"MOVE.", "WALK. THAT WAY.", "START WALKING.", "GO ON, MOVE IT.", 
	"KEEP WALKING AND KEEP QUIET.", "THAT WAY. AND NO TRICKS.", 
]


const QUESTIONS: Array = [
	{"id": &"men", "ask": ["HOW MANY OF YOU OUT THERE?", "HOW MANY MEN HAVE YOU GOT?", 
		"WHAT'S YOUR STRENGTH?", "HOW MANY ARE LEFT ON YOUR SIDE?"]}, 
	{"id": &"armour", "ask": ["ANY ARMOUR?", "WHAT ABOUT TANKS?", "YOU GOT VEHICLES OUT THERE?", 
		"TALK. WHAT'S ON TRACKS?"]}, 
	{"id": &"base", "ask": ["WHERE'S YOUR BASE?", "WHERE ARE YOU OPERATING FROM?", 
		"WHERE DO YOUR TRUCKS COME FROM?", "WHERE'S THE REST OF YOUR LOT?"]}, 
	{"id": &"air", "ask": ["ANYTHING IN THE AIR?", "DRONES? HELICOPTERS?", "WHAT ABOUT DRONES?", 
		"WHAT'S FLYING OVER US?"]}, 
	{"id": &"ammo", "ask": ["HOW ARE YOU FIXED FOR AMMO?", "ARE THEY KEEPING YOU SUPPLIED?", 
		"YOUR LOT STILL GOT ROUNDS?"]}, 
	{"id": &"losses", "ask": ["HOW MANY HAVE YOU LOST?", "HOW BAD IS IT OVER THERE?", 
		"HOW MANY OF YOURS ARE DOWN?"]}, 
	{"id": &"plan", "ask": ["WHAT ARE THEY PLANNING?", "WHAT'S YOUR NEXT MOVE?", 
		"WHERE WERE THEY SENDING YOU NEXT?", "WHAT'S THE PLAN OVER THERE?"]}, 
	{"id": &"money", "ask": ["ARE THEY BUYING MORE?", "WHAT'S COMING DOWN THE ROAD?", 
		"IS THERE MORE WHERE YOU CAME FROM?"]}, 


	{"id": &"hatch", "ask": ["WHERE'S YOUR TUNNEL?", "WHERE DO YOU LOT GO TO GROUND?", 
		"THE HOLE. WHERE IS IT?", "WHERE'S THE HATCH?"]}, 
]


const HELD_QUESTIONS: Array = [
	{"id": &"where_men", "ask": ["WHERE ARE YOUR MEN RIGHT NOW?", "WHERE'S THE REST OF YOUR LOT?", 
		"WHERE ARE THEY? NOW. THINK.", "WHERE WOULD THEY BE THIS MINUTE?"]}, 
	{"id": &"building", "ask": ["WHAT ARE THEY BUILDING?", "WHAT'S GOING UP OVER THERE?", 
		"ANY NEW BASES? SHEDS?", "WHERE ARE THEY DIGGING IN NEXT?"]}, 
]


const HELD_PROMPTS: Array = [
	"AGAIN.", "ONE MORE TIME.", "THINK HARDER.", "SAME QUESTION.", "TALK.", 
	"WE'VE GOT ALL DAY.", "YOU'RE NOT GOING ANYWHERE.", "FROM THE TOP.", 
]
const HELD_GROANS: Array = [
	"I TOLD YOU ALREADY.", "IT'S CHANGED. I DON'T KNOW.", "HOW WOULD I KNOW, DOWN HERE?", 
	"ALRIGHT. ALRIGHT.", "YOU KEEP ASKING.", "WATER FIRST.", "...FINE.", 
]



const SMALLTALK: Array = [
	{"c": ["WHAT'S YOUR NAME?", "YOU GOT A NAME?"], "p": ["{NAME}.", "PRIVATE {NAME}.", 
		"{NAME}. DOES IT MATTER?"]}, 
	{"c": ["WHAT UNIT?", "WHO ARE YOU WITH?"], "p": ["{UNIT}. WHAT'S LEFT OF IT.", 
		"{UNIT}."]}, 
	{"c": ["HOW LONG HAVE YOU BEEN OUT HERE?"], "p": ["SINCE DAWN.", "TOO LONG.", 
		"THREE DAYS. NO SLEEP.", "I STOPPED COUNTING."]}, 
	{"c": ["NO TRICKS."], "p": ["I'M DONE WITH TRICKS.", "I'M TOO TIRED FOR TRICKS."]}, 
	{"c": ["WATCH YOUR STEP."], "p": ["I SEE IT.", "THANKS..."]}, 
	{"c": ["YOU'RE LUCKY IT WAS ME."], "p": ["I KNOW.", "...I KNOW."]}, 
	{"c": ["KEEP MOVING."], "p": ["I'M MOVING, I'M MOVING.", "MY LEGS ARE GONE."]}, 
	{"p": ["WHAT HAPPENS TO ME NOW?"], "c": ["YOU'LL BE FED. KEEP WALKING.", 
		"NOTHING, IF YOU BEHAVE.", "NOT MY PROBLEM."]}, 
	{"p": ["I JUST WANT TO GO HOME."], "c": ["DON'T WE ALL.", "SO DO I."]}, 
	{"p": ["MY FEET ARE KILLING ME."], "c": ["KEEP MOVING.", "NEARLY THERE."]}, 
	{"p": ["IS THERE WATER?"], "c": ["AT THE BASE.", "WHEN WE GET THERE."]}, 
	{"p": ["YOU'LL LOSE, YOU KNOW."], "c": ["WE'LL SEE."]}, 
	{"p": ["WILL THEY SHOOT ME?"], "c": ["NOT IF YOU WALK.", "NO. WE'RE NOT THEM."]}, 
	{"p": ["MY BROTHER'S STILL OUT THERE."], "c": ["THEN HE SHOULD DO WHAT YOU DID."]}, 
]

const HANDOVER: Array = [
	"HE'S ALL YOURS.", "DELIVERED. BACK TO IT.", 
	"THAT'S HIM SORTED.", "HE'S SOMEBODY ELSE'S PROBLEM NOW.", 
]
const RECRUIT: Array = [
	"I'M WITH YOU NOW.", "GIVE ME A RIFLE.", "I'LL FIGHT. JUST FEED ME.", 
	"BETTER THAN A BULLET.", "WHERE DO YOU WANT ME?", 
]

const LOST: Array = ["NO! HE'S GONE.", "SHELL GOT HIM.", "THAT WAS OUR PRISONER!"]



const THANKS: Array = [
	"THANK YOU. THANK YOU.", "I KNEW YOU'D COME.", "I OWE YOU ONE.", 
	"GET ME OUT OF HERE.", "THEY NEVER STOPPED ASKING QUESTIONS.", 
	"MY HANDS. CUT ME LOOSE. THANK YOU.", "I THOUGHT THAT WAS IT.", 
]
const RESCUER: Array = [
	"ON YOUR FEET. WE'RE LEAVING.", "GOT YOU. MOVE.", "GRAB YOUR RIFLE.", 
	"YOU'RE ALL RIGHT. STAY CLOSE.", "NOBODY LEAVES ONE BEHIND.", 
]

const RESCUE_NEAR: = 9.0

const NAMES: Array = [
	"KOVAL", "MARTIN", "DUBOIS", "OKAFOR", "NOVAK", "SANTOS", "REYES", "HANSEN", 
	"PETROV", "AKHTAR", "BRENNAN", "SCHMIDT", "TANAKA", "ADEBAYO", "ILIC", "SOUSA", 
	"KOWALSKI", "MORENO", "BAKER", "LINDQVIST", "HAIDER", "OSEI", "ROSSI", "KIM", 
]
const UNITS: Array = [
	"FIRST PLATOON", "SECOND PLATOON", "THIRD PLATOON", "B COMPANY", "C COMPANY", 
	"RECON SECTION", "THE WEAPONS PLATOON", "FOURTH SECTION", 
]
const DIRS: Array = ["EAST", "NORTH-EAST", "NORTH", "NORTH-WEST", "WEST", "SOUTH-WEST", 
	"SOUTH", "SOUTH-EAST"]
const NUMBER_WORDS: Array = ["NO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", 
	"EIGHT", "NINE", "TEN", "ELEVEN", "TWELVE"]



class Talk extends RefCounted:
	var man: Soldier = null
	var captor: Soldier = null
	var seed: = 0
	var stage: = Stage.NONE
	var stage_at: = 0.0

	var beat: = 0
	var next_at: = 0.0

	var said: = {}


	var asked: = 0
	var dealt: Array = []
	var awaiting: = false

	var told: = {}

	var prev: = {}


	var side: = 0
	var last_pos: = Vector3.ZERO
	var last_cuffed: = false

	var ended: = false




	var still_since: = -1.0
	var still_pos: = Vector3.INF
	var held_i: = 0
	var rounds: = 0


	var taken_at: = Vector3.INF
	var pen_done: = false


	var pen_asker: Soldier = null


var game: Node = null

var _talks: = {}


var _live: = {}


var _vanished: Array = []

var _known: = {}


var _engaged: = {}






var _last_think: = - INF

var exchanges: = 0
var answers: = 0

var test_clock: = - INF


func _init(in_game: Node) -> void :
	game = in_game



func clear() -> void :
	_talks.clear()
	_live.clear()
	_engaged.clear()
	_vanished.clear()
	_known.clear()
	_last_think = - INF
	exchanges = 0
	answers = 0




func saying(s: Soldier) -> Dictionary:
	return _live.get(s.get_instance_id(), {})




static func part_now(u: Dictionary, now: float) -> Dictionary:
	if u.is_empty():
		return u
	if not u.has("parts"):
		return u
	for p in u["parts"]:
		if now >= float(p["since"]) and now < float(p["until"]):
			return p
	return {}




func in_talk(s: Soldier) -> bool:
	return _live.has(s.get_instance_id())




func engaged(s: Soldier) -> bool:
	return _engaged.has(s.get_instance_id())


func talk_of(s: Soldier) -> Talk:
	return _talks.get(s.get_instance_id())






func any_prisoner() -> bool:
	return not enabled or not _talks.is_empty()




func tick(_delta: float) -> bool:
	if not enabled or game == null:
		return false
	var now: = _now()
	if now - _last_think < THINK_EVERY:
		return false
	_last_think = now
	var seen: = {}
	var fresh: Array = []
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired:
			continue
		var id: = s.get_instance_id()
		if not _known.has(id):
			fresh.append(s)
		if not s.surrendered or s.downed:
			continue
		var t: Talk = _talks.get(id)
		if t == null:
			t = Talk.new()
			t.man = s
			t.seed = seed_of(game, s)
			t.side = s.team
			t.taken_at = s.global_position
			_talks[id] = t
		elif t.ended:


			t.ended = false
			t.stage = Stage.NONE
			t.taken_at = s.global_position
			t.pen_done = false
		t.captor = s.captor if s.captor != null and is_instance_valid(s.captor)\
		and not s.captor.dead else null
		t.last_pos = s.global_position
		seen[id] = true
		_advance(t, now)
		t.last_cuffed = s.cuffed


	for id in _talks.keys():
		if seen.has(id):
			continue
		var t: Talk = _talks[id]
		if not t.ended:
			_end_talk(t, now)
		elif now > t.next_at + 1.0:
			_talks.erase(id)

	for s in fresh:
		if not _vanished.is_empty():
			_recruit_check(s, now)
		_known[s.get_instance_id()] = true
	for i in range(_vanished.size() - 1, -1, -1):
		if now - float(_vanished[i][1]) > RECRUIT_WITHIN:
			_vanished.remove_at(i)
	if _vanished.is_empty() and _known.size() > game.soldiers.size() + 64:
		_known.clear()
		for s in game.soldiers:
			if is_instance_valid(s):
				_known[s.get_instance_id()] = true

	_live.clear()
	_engaged.clear()
	for id in _talks:
		var t: Talk = _talks[id]
		if not t.ended:
			_engaged[id] = true
			if t.captor != null and is_instance_valid(t.captor):
				_engaged[t.captor.get_instance_id()] = true
		for who_id in t.said.keys():
			var u: Dictionary = t.said[who_id]
			if now > float(u["until"]):
				t.said.erase(who_id)
			else:
				_live[who_id] = u
	return true




func _advance(t: Talk, now: float) -> void :
	var m: = t.man
	var st: = _stage_of(t)
	if st != t.stage:
		t.stage = st
		t.stage_at = now
		t.beat = 0
		t.awaiting = false
		match st:
			Stage.PLEAD:
				t.next_at = now + PLEAD_FIRST
			Stage.CLOSING:
				t.next_at = now + 0.2
			Stage.CUFFING:
				t.next_at = now + 0.3
			Stage.MARCH:
				t.next_at = now + MARCH_OPEN_AT
			Stage.HELD:
				t.next_at = now + HELD_FIRST
				t.awaiting = false
			Stage.WAIT:
				t.next_at = now + WAIT_OPEN_AT
			_:
				t.next_at = INF
	if now < t.next_at:
		return
	match st:
		Stage.PLEAD:
			var bank: Array = ALONE if now - t.stage_at > ALONE_AFTER else PLEAS
			_say(t, m, _deal(bank, t), SHOUT, now)
			t.next_at = now + PLEAD_EVERY + PLEAD_JITTER * _roll(t, 1)
		Stage.CLOSING:
			if t.beat % 2 == 0:
				_say(t, t.captor, _deal(ORDERS, t), SHOUT, now)
			else:
				_say(t, m, _deal(CLOSING_REPLIES, t), SPEECH, now)
			t.next_at = now + CLOSE_EVERY + CLOSE_JITTER * _roll(t, 1)
		Stage.CUFFING:
			if t.beat == 0:
				_say(t, t.captor, _deal(CUFF_ORDERS, t), SPEECH, now)
				t.next_at = now + CUFF_REPLY
			elif t.beat == 1:
				_say(t, m, _deal(CUFF_REPLIES, t), SPEECH, now)
				t.next_at = INF
		Stage.MARCH:
			_march_beat(t, now)
		Stage.HELD:
			_held_beat(t, now)
		Stage.WAIT:
			_wait_beat(t, now)
	t.beat += 1


func _stage_of(t: Talk) -> int:
	var m: = t.man

	if m.penned:
		return Stage.HELD
	if m.cuffed:


		var now: = _now()
		var moved: bool = t.still_pos == Vector3.INF\
		or _flat_dist(m.global_position, t.still_pos) > 0.35
		if moved:
			t.still_pos = m.global_position
			t.still_since = now
		var still: bool = not moved and t.captor != null\
		and _flat_dist(m.global_position, t.captor.global_position) <= CLOSE_R
		if not still and t.captor == null:
			t.still_since = now



		var keeps: bool = t.captor != null and Surrender.keeper(t.captor.team)
		var for_s: float = now - t.still_since if still and t.still_since >= 0.0 else -1.0
		if for_s >= HELD_STILL and (m.below or (keeps and m.crouch_amount >= HELD_KNEEL)):
			return Stage.HELD
		if t.stage == Stage.HELD and still:
			return Stage.HELD
		if not m.below and not keeps:
			if for_s >= WAIT_STILL and m.crouch_amount >= HELD_KNEEL:
				return Stage.WAIT
			if t.stage == Stage.WAIT and still and m.crouch_amount >= WAIT_KNEEL_OUT:
				return Stage.WAIT
		return Stage.MARCH
	if t.captor == null:
		return Stage.PLEAD
	var d: = _flat_dist(m.global_position, t.captor.global_position)
	if d <= CUFF_R:
		return Stage.CUFFING
	if d <= CLOSE_R:
		return Stage.CLOSING
	return Stage.PLEAD





func _march_beat(t: Talk, now: float) -> void :
	var m: = t.man
	var c: = t.captor
	if c == null:

		_say(t, m, _deal(ALONE, t), SPEECH, now)
		t.next_at = now + PLEAD_EVERY * 1.5 + PLEAD_JITTER * _roll(t, 1)
		return
	if t.beat == 0:
		_say(t, c, _deal(MARCH_OPENERS, t), SPEECH, now)
		t.next_at = now + MARCH_FIRST_Q
		return

	while t.asked < QUESTIONS.size() and not _applies(QUESTIONS[t.asked]["id"], t):
		t.asked += 1
	if not t.awaiting:
		t.awaiting = true
		if t.asked < QUESTIONS.size():
			var q: Dictionary = QUESTIONS[t.asked]
			var u: = _say(t, c, _deal(q["ask"], t), SPEECH, now)
			t.next_at = float(u["until"]) + ANSWER_AFTER
		else:
			var ex: = _deal_smalltalk(t)
			var captor_first: = _captor_first(ex)
			var bank: Array = ex["c"] if captor_first else ex["p"]
			var u: = _say(t, c if captor_first else m, _deal(bank, t), SPEECH, now)
			t.next_at = float(u["until"]) + ANSWER_AFTER
		return
	t.awaiting = false
	if t.asked < QUESTIONS.size():
		var q: Dictionary = QUESTIONS[t.asked]
		var parts: Array = answer(q["id"], t)
		t.asked += 1
		answers += 1
		var last: = _say_parts(t, m, parts, now)
		t.next_at = last + GAP + GAP_JITTER * _roll(t, 2)
	else:
		var ex: Dictionary = SMALLTALK[t.dealt[t.dealt.size() - 1]]
		var captor_first: = _captor_first(ex)
		var bank: Array = ex["p"] if captor_first else ex["c"]
		var u: = _say(t, m if captor_first else c, _deal(bank, t), SPEECH, now)
		t.next_at = float(u["until"]) + GAP + GAP_JITTER * _roll(t, 2)
	exchanges += 1





func _wait_beat(t: Talk, now: float) -> void :
	if t.beat == 0 and t.captor != null:
		_say(t, t.captor, _deal(WAIT_ORDERS, t), SHOUT, now)
		t.next_at = now + MARCH_FIRST_Q
		return
	_march_beat(t, now)






func _held_beat(t: Talk, now: float) -> void :
	var m: = t.man
	if m.penned:
		_pen_beat(t, now)
		return
	var c: = t.captor
	if c == null:
		_say(t, m, _deal(ALONE, t), SPEECH, now)
		t.next_at = now + PLEAD_EVERY * 1.5 + PLEAD_JITTER * _roll(t, 1)
		return
	var bank: Array = HELD_QUESTIONS + QUESTIONS
	if not t.awaiting:


		var tries: = 0
		while tries < bank.size() and not _applies((bank[t.held_i % bank.size()] as Dictionary)["id"], t):
			t.held_i += 1
			tries += 1
		var q: Dictionary = bank[t.held_i % bank.size()]
		var ask: String = _deal(q["ask"], t)
		if t.rounds > 0 and _roll(t, 3) < 0.6:
			ask = _deal(HELD_PROMPTS, t) + " " + ask
		var u: = _say(t, c, ask, SPEECH, now)
		t.awaiting = true
		t.next_at = float(u["until"]) + ANSWER_AFTER
		return
	t.awaiting = false
	var q2: Dictionary = bank[t.held_i % bank.size()]
	t.held_i += 1
	t.rounds += 1
	var last: float
	if t.rounds % 3 == 0 and _roll(t, 5) < 0.7:

		var g: = _say(t, m, _deal(HELD_GROANS, t), SPEECH, now)
		var parts: Array = answer(q2["id"], t)
		last = _say_parts(t, m, parts, float(g["until"]) + PART_AFTER)
	else:
		var parts2: Array = answer(q2["id"], t)
		last = _say_parts(t, m, parts2, now)
	answers += 1
	exchanges += 1
	t.next_at = last + HELD_EVERY + HELD_JITTER * _roll(t, 2)






const PEN_QUESTION: = {"id": &"pen_unit", "ask": ["WHERE'S YOUR UNIT?", 
	"WHO WERE YOU WITH? WHERE ARE THEY NOW?", "YOUR SECTION. WHERE IS IT?", 
	"WHERE ARE YOUR PEOPLE?"]}


const TALK_PVT_R: = 45.0
const TALK_NCO_R: = 150.0
const TALK_SSG_R: = 300.0


func _pen_beat(t: Talk, now: float) -> void :
	var c: = t.captor
	if t.pen_done:
		t.next_at = now + 1.0
		return
	if not t.awaiting:
		if c == null:
			t.next_at = now + 1.0
			return
		var u: = _say(t, c, _deal(PEN_QUESTION["ask"], t), SPEECH, now)
		t.awaiting = true
		t.pen_asker = c
		t.next_at = float(u["until"]) + ANSWER_AFTER
		return


	t.awaiting = false
	t.pen_done = true
	_say_parts(t, t.man, pen_answer(t), now)
	answers += 1
	exchanges += 1
	t.next_at = now + 2.0






func pen_answer(t: Talk) -> Array:
	var r: = _roll(t, 11)
	var rec: ServiceRecord = t.man.record
	var grade: int = clampi(rec.grade, 0, 4) if rec != null else 0
	var reach: = TALK_PVT_R
	if (rec != null and rec.trade == ServiceRecord.Trade.AIR) or grade >= 4:
		reach = TALK_SSG_R
	elif grade >= 2:
		reach = TALK_NCO_R
	var at: Vector3 = t.taken_at if t.taken_at != Vector3.INF else t.last_pos
	var n: = 0
	var sum: = Vector3.ZERO
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.team != t.side or s.dead or s.downed or s.surrendered\
		or s.retired or s.stowed():
			continue
		if _flat_dist(s.global_position, at) <= reach:
			n += 1
			sum += s.global_position
	t.told["pen_unit"] = null
	t.told["pen_n"] = n
	if n <= 0:
		return [_pick(["THEY'RE GONE. I DON'T KNOW WHERE.", "NOBODY. THEY PULLED BACK.", 
			"I DON'T KNOW. THEY WERE THERE WHEN YOU TOOK ME."], r)]
	var c: = sum / float(n)
	var dm: = int(round(_flat_dist(t.last_pos, c) / 10.0)) * 10
	var dir: = dir_word(t.last_pos, c)
	var said: = _count(n, "MAN", "MEN")
	var out: Array
	if reach == TALK_PVT_R:
		out = [_pick(["MY SECTION. %s, %d METRES %s." % [said, dm, dir], 
			"%s LEFT IN MY SECTION. %s, ABOUT %d METRES." % [said, dir, dm]], r)]
	elif reach == TALK_NCO_R:
		out = [_pick(["%s ROUND WHERE YOU TOOK ME. %d METRES %s." % [said, dm, dir], 
			"EVERYBODY NEAR MY POSITION. %s, %s, %d METRES." % [said, dir, dm]], r)]
	else:
		out = [_pick(["%s ALONG THE LINE THERE. %d METRES %s." % [said, dm, dir], 
			"THE WHOLE LINE. %s, %s, ABOUT %d METRES OUT." % [said, dir, dm]], r)]
	t.told["pen_unit"] = c
	var keep: = t.captor
	if (keep == null or not is_instance_valid(keep)) and t.pen_asker != null and is_instance_valid(t.pen_asker):
		t.captor = t.pen_asker
	_men_told(t, c, n)
	t.captor = keep
	return out



static func _captor_first(ex: Dictionary) -> bool:
	return ex.keys()[0] == "c"


func _deal_smalltalk(t: Talk) -> Dictionary:


	var n: = SMALLTALK.size()
	var pool: Array = []
	for i in n:
		if not t.dealt.has(i):
			pool.append(i)
	if pool.is_empty():
		var last: int = t.dealt[t.dealt.size() - 1] if not t.dealt.is_empty() else -1
		t.dealt.clear()
		for i in n:
			if i != last:
				pool.append(i)
	var pick: int = pool[int(_roll(t, 3) * float(pool.size())) % pool.size()]
	t.dealt.append(pick)
	return SMALLTALK[pick]



func _applies(id: StringName, t: Talk = null) -> bool:
	match id:
		&"money":
			return game.get("supply") != null
		&"hatch":
			return t != null and Faction.can_tunnel(Game.faction_of(t.side))\
			and game.get("tunnels") != null and TunnelNet.enabled
	return true





func answer(id: StringName, t: Talk) -> Array:
	var asker: int = t.captor.team if t.captor != null else -1
	var info: = intel_of(t.side, t.last_pos, asker)
	var r: = _roll(t, 7)
	var out: Array = []
	match id:
		&"men":
			var n: int = info["men"]
			var said: = _count(n, "MAN", "MEN")
			if n <= 0:
				out = [_pick(["NOBODY. I WAS THE LAST.", "THERE'S NOBODY LEFT."], r)]
			elif n <= 12:
				out = [_pick(["%s. THAT'S ALL." % said, "%s, LAST I COUNTED." % said, 
					"JUST %s NOW." % said], r)]
			else:
				out = [_pick(["%s... MAYBE LESS NOW." % said, "%s OF US." % said, 
					"%s, LAST I COUNTED." % said, "MAYBE %s. WE'VE LOST A LOT." % said], r)]
			t.told["men"] = n
		&"armour":
			var list: String = _hull_words(info)
			if list == "":
				out = [_pick(["NO TANKS. NOTHING ON TRACKS.", "NOTHING. IT'S ALL ON FOOT.", 
					"NO ARMOUR. NOT ANY MORE."], r)]
			else:
				out = [_pick(["%s." % list, "%s. THAT I KNOW OF." % list, 
					"%s. SOMEWHERE BACK THERE." % list], r)]
			t.told["armour"] = (info["hull_list"] as Array).size()
		&"air":
			var hinds: int = info["hinds"]
			var drones: int = info["drones"]
			if hinds == 0 and drones == 0:
				out = [_pick(["NO AIR. NOT ANY MORE.", "NOTHING FLYING. NOT OURS.", 
					"NO DRONES. NO HELICOPTERS."], r)]
			else:
				var bits: Array = []
				if hinds > 0:
					bits.append(_count(hinds, "GUNSHIP", "GUNSHIPS"))
				if drones > 0:
					bits.append(_count(drones, "DRONE TEAM", "DRONE TEAMS"))
				var list: = " AND ".join(bits)
				out = [_pick(["%s." % list, "%s. KEEP YOUR HEADS DOWN." % list], r)]
				if hinds > 0 and r > 0.5:


					out.append("THE %s'S BEEN OVER US ALL DAY." % Helicopter.name_for(
						Helicopter.gunship_of(Game.faction_of(t.side))))
			t.told["air"] = hinds + drones
		&"base":
			var f = info["base"]
			if f != null:
				var dm: = int(round(float(info["base_dist"]) / 10.0)) * 10
				var dir: String = info["base_dir"]
				out = [_pick(["ABOUT %d METRES %s OF HERE." % [dm, dir], 
					"%s. %d METRES. YOU CAN'T MISS IT." % [dir, dm], 
					"%d METRES TO THE %s." % [dm, dir]], r)]
				var bases: int = info["bases"]
				if bases > 1:
					var n_word: String = NUMBER_WORDS[bases] if bases < NUMBER_WORDS.size() else str(bases)
					out.append(_pick(["THAT'S THE NEAREST. THERE ARE %s." % n_word, 
						"THERE'S %s OF THEM." % n_word], r))
				t.told["base"] = f
				_base_told(t, f)
			elif int(info["men"]) > 0:
				var dir: String = info["centre_dir"]
				out = [_pick(["MOST OF THEM ARE %s OF HERE." % dir, 
					"THEY'RE HOLDING THE GROUND TO THE %s." % dir, 
					"NO BASE. THE REST ARE %s." % dir], r)]
				t.told["base"] = null
			else:
				out = ["THERE'S NOBODY LEFT TO GO BACK TO."]
				t.told["base"] = null
		&"ammo":
			var frac: float = info["dry_frac"]
			if int(info["men"]) <= 0:
				out = ["DOESN'T MATTER NOW, DOES IT."]
			elif frac >= 0.5:
				out = [_pick(["WE'RE RUNNING ON EMPTY.", "HALF OF US ARE DRY.", 
					"NOBODY'S GOT ANYTHING LEFT."], r)]
			elif frac >= 0.2:
				out = [_pick(["IT'S GETTING THIN.", "SOME OF US ARE OUT.", 
					"ENOUGH FOR A DAY. MAYBE."], r)]
			else:
				out = [_pick(["PLENTY. THE TRUCKS KEEP COMING.", "ENOUGH.", 
					"WE'RE FINE FOR ROUNDS."], r)]
			t.told["ammo"] = frac
		&"losses":
			var dead: int = info["dead"]
			if dead <= 0:
				out = [_pick(["NONE YET. YOU'RE THE FIRST TO HIT US.", "NOBODY. NOT YET."], r)]
			else:
				var said: = _count(dead, "DEAD", "DEAD")
				out = [_pick(["%s THAT I KNOW OF." % said, "TOO MANY. %s AT LEAST." % said, 
					"%s. AND THE WOUNDED." % said], r)]
				if int(info["downed"]) > 0 and r > 0.4:
					out.append("%s STILL LYING OUT THERE." % _count(int(info["downed"]), "MAN", "MEN"))
			t.told["losses"] = dead
		&"plan":
			var plan: String = info["plan"]
			match plan:
				"mass":
					out = ["THEY'RE MASSING %s OF YOUR BASE." % info["mass_dir"], 
						"%s. AND THEY'RE COMING." % _count(int(info["mass_n"]), "MAN", "MEN")]
				"armour":
					out = [_pick(["THE TANKS ARE MOVING UP. IT'S COMING.", "AN ARMOURED PUSH. SOON."], r)]
				"dig":
					out = [_pick(["THEY'RE DIGGING IN.", "THEY'RE NOT GOING ANYWHERE. THEY'RE DIGGING."], r)]
				"air":
					out = ["THE GUNSHIP GOES IN FIRST. THEN US."]
				_:
					out = [_pick(["NOBODY TELLS US ANYTHING.", "HOLD THE LINE. THAT'S ALL WE WERE TOLD.", 
						"I'M A RIFLEMAN. THEY DON'T ASK ME."], r)]
			t.told["plan"] = plan
		&"where_men":
			var n2: int = info["men"]
			if n2 <= 0:
				out = [_pick(["THERE'S NOBODY LEFT OUT THERE.", "NOWHERE. THEY'RE ALL GONE."], r)]
				t.told["where_men"] = null
			else:
				var dm2: = int(round(_flat_dist(t.last_pos, info["centre"]) / 10.0)) * 10
				var dir2: String = info["centre_dir"]
				var said2: = _count(n2, "MAN", "MEN")
				out = [_pick(["%s, ABOUT %d METRES %s OF HERE." % [said2, dm2, dir2], 
					"MOST OF THEM %d METRES TO THE %s. %s." % [dm2, dir2, said2], 
					"%s. %s, %d METRES OUT." % [said2, dir2, dm2]], r)]
				var far_n: int = info["far_n"]
				if far_n > 0 and r > 0.45:
					out.append("AND %s FURTHER OFF, %s." % [_count(far_n, "MAN", "MEN"), info["far_dir"]])
				t.told["where_men"] = info["centre"]
				_men_told(t, info["centre"], n2)
		&"building":
			var site = info["site"]
			if site != null:
				var dm3: = int(round(float(info["site_dist"]) / 10.0)) * 10
				var what3: String = info["site_kind"]
				out = [_pick(["%s. %d METRES %s OF HERE." % [what3, dm3, info["site_dir"]], 
					"THEY'RE PUTTING UP %s, %d METRES TO THE %s." % [what3, dm3, info["site_dir"]], 
					"%s, GOING UP %s OF HERE." % [what3, info["site_dir"]]], r)]
				t.told["building"] = site
				if site is Fob:
					_base_told(t, site)
			else:
				out = [_pick(["NOTHING. THEY'VE STOPPED BUILDING.", "NOTHING NEW THAT I SAW.", 
					"NO SITES. THEY'RE HOLDING WHAT THEY HAVE."], r)]
				t.told["building"] = null
		&"hatch":
			var e = info["hatch"]
			if e != null:
				var dm4: = int(round(float(info["hatch_dist"]) / 10.0)) * 10
				out = [_pick(["THERE'S A HOLE %d METRES %s OF HERE." % [dm4, info["hatch_dir"]], 
					"%s. %d METRES. UNDER %s." % [info["hatch_dir"], dm4, 
						"A HOUSE" if bool(info["hatch_cellar"]) else "A LID IN THE GROUND"], 
					"A HATCH, %d METRES TO THE %s. DON'T GO DOWN IT." % [dm4, info["hatch_dir"]]], r)]
				t.told["hatch"] = e
				_hatch_told(t, e)
			else:
				out = [_pick(["NO TUNNEL NEAR HERE.", "NOT ROUND HERE. I DON'T KNOW WHERE.", 
					"THEY DON'T TELL US WHERE THE HOLES ARE."], r)]
				t.told["hatch"] = null
		&"money":
			match String(info["purse"]):
				"broke":
					out = [_pick(["THEY'RE BROKE.", "THERE'S NO MONEY. NOTHING'S COMING."], r)]
				"some":
					out = [_pick(["SOME. NOT MUCH.", "A LORRY OR TWO. THAT'S IT."], r)]
				_:
					out = [_pick(["THEY'VE GOT MONEY TO BURN.", "MORE TANKS SOON. THEY CAN AFFORD IT."], r)]
			t.told["money"] = info["purse"]
	if out.is_empty():
		out = ["I DON'T KNOW."]
	var pic: = _picture_for(t)
	if pic != null:
		pic.told_by_prisoner(id, info, TOLD_CONF)
	if bool(game.get("_log")):
		print("[talk] %s %s told %s: %s" % [Game.TEAM_NAME[t.side % Game.TEAM_NAME.size()], 
			SoldierClass.TAG[t.man.cls.kind] if t.man != null and is_instance_valid(t.man)\
			and t.man.cls != null else "?", 
			id, " / ".join(PackedStringArray(out))])
	return out


static func _pick(options: Array, r: float) -> String:
	return String(options[mini(int(r * float(options.size())), options.size() - 1)])






func intel_of(side: int, from: Vector3, asker: int) -> Dictionary:
	var out: = {"men": 0, "downed": 0, "dead": 0, "dry": 0, "dry_frac": 0.0, "digging": 0, 
		"drones": 0, "hinds": 0, "hulls": {}, "base": null, "bases": 0, "base_dist": 0.0, 
		"base_dir": "", "centre_dir": "", "mass_dir": "", "mass_n": 0, "plan": "none", 
		"purse": "", "men_list": [], "hull_list": [], "centre": Vector3.ZERO, "side": side, 
		"far_n": 0, "far_dir": "", "site": null, "site_kind": "", "site_dist": 0.0, "site_dir": "", 
		"hatch": null, "hatch_dist": 0.0, "hatch_dir": "", "hatch_cellar": false}
	var centre: = Vector3.ZERO
	var n: = 0
	var men_list: Array = out["men_list"]
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.team != side:
			continue
		if s.dead:
			out["dead"] += 1
			continue
		if s.retired or s.surrendered:
			continue
		if s.downed:
			out["downed"] += 1
			continue
		out["men"] += 1
		n += 1
		centre += s.global_position
		men_list.append(s)
		if s.dry():
			out["dry"] += 1
		if s.digging:
			out["digging"] += 1
		if s.cls != null and s.cls.kind == SoldierClass.Kind.DRONE:
			out["drones"] += 1
	var retired = game.get("retired")
	if retired is Array:
		for s in retired:
			if is_instance_valid(s) and s.team == side and s.dead:
				out["dead"] += 1
	if n > 0:
		centre /= float(n)
		out["centre"] = centre
		out["dry_frac"] = float(out["dry"]) / float(n)
		out["centre_dir"] = dir_word(from, centre)

		var far_c: = Vector3.ZERO
		var far_n: = 0
		for s in men_list:
			if _flat_dist(s.global_position, centre) > 70.0:
				far_c += s.global_position
				far_n += 1
		if far_n >= 3:
			out["far_n"] = far_n
			out["far_dir"] = dir_word(from, far_c / float(far_n))
	var hulls: Dictionary = out["hulls"]
	var hull_list: Array = out["hull_list"]
	var moving: = 0
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != side or v.dead:
			continue
		if v.kind == Vehicle.Kind.HIND or v.heli != null:
			out["hinds"] += 1
			continue
		var role: int = Vehicle.ROLE[v.kind] if v.kind < Vehicle.ROLE.size() else v.kind
		hulls[role] = int(hulls.get(role, 0)) + 1
		hull_list.append(v)
		if absf(float(v._speed)) > MOVING:
			moving += 1

	var sn = game.get("supply")
	if sn != null and is_instance_valid(sn):
		var best = null
		var best_d: = INF
		for f in sn.fobs:
			if not is_instance_valid(f) or f.team != side or not f.built or f.hp <= 0.0:
				continue
			out["bases"] += 1
			var d: = _flat_dist(from, f.global_position)
			if d < best_d:
				best_d = d
				best = f
		if best != null:
			out["base"] = best
			out["base_dist"] = best_d
			out["base_dir"] = dir_word(from, best.global_position)

		var site = null
		var site_d: = INF
		var site_kind: = ""
		for f in sn.fobs:
			if is_instance_valid(f) and f.team == side and not f.built:
				var d2: = _flat_dist(from, f.global_position)
				if d2 < site_d:
					site_d = d2
					site = f
					site_kind = "A NEW BASE"

		var facs = sn.get("facilities")
		for fac in (facs if facs is Array else []):
			if is_instance_valid(fac) and fac.team == side and not fac.built:
				var d3: = _flat_dist(from, fac.global_position)
				if d3 < site_d:
					site_d = d3
					site = fac
					site_kind = "A " + Facility.KIND_NAME[fac.kind]
		if site != null:
			out["site"] = site
			out["site_kind"] = site_kind
			out["site_dist"] = site_d
			out["site_dir"] = dir_word(from, site.global_position)
		var bal: float = sn.balance(side)
		var anchor: float = maxf(float(RtsSettings.i().fob_cost), 1.0)
		out["purse"] = "broke" if bal < anchor * 0.5 else ("some" if bal < anchor * 2.0 else "rich")

		if asker >= 0:
			var mass_best: = 0
			var mass_at: = Vector3.ZERO
			var mass_c: = Vector3.ZERO
			for f in sn.fobs:
				if not is_instance_valid(f) or f.team != asker or not f.built or f.hp <= 0.0:
					continue
				var k: = 0
				var c: = Vector3.ZERO
				for s in men_list:
					if _flat_dist(s.global_position, f.global_position) <= MASS_R:
						k += 1
						c += s.global_position
				if k > mass_best:
					mass_best = k
					mass_at = f.global_position
					mass_c = c / float(k)
			if mass_best >= MASS_N:
				out["plan"] = "mass"
				out["mass_n"] = mass_best
				out["mass_dir"] = dir_word(mass_at, mass_c)

	var tn = game.get("tunnels")
	if tn != null and is_instance_valid(tn):
		var best_e = null
		var best_ed: = HATCH_TELL_R
		for e in tn.entrances:
			if not is_instance_valid(e) or not e.built or e.team != side:
				continue
			var de: = _flat_dist(from, e.surface_point())
			if de < best_ed:
				best_ed = de
				best_e = e
		if best_e != null:
			out["hatch"] = best_e
			out["hatch_dist"] = best_ed
			out["hatch_dir"] = dir_word(from, best_e.surface_point())
			out["hatch_cellar"] = bool(best_e.cellar)
	if out["plan"] == "none":
		var armour: int = int(hulls.get(Vehicle.Kind.TANK, 0)) + int(hulls.get(Vehicle.Kind.APC, 0))
		if armour >= 2 and moving >= 1:
			out["plan"] = "armour"
		elif n > 0 and float(out["digging"]) >= maxf(3.0, float(n) * 0.25):
			out["plan"] = "dig"
		elif int(out["hinds"]) > 0:
			out["plan"] = "air"
	return out



static func _hull_words(info: Dictionary) -> String:
	var hulls: Dictionary = info["hulls"]
	var bits: Array = []
	var tanks: = int(hulls.get(Vehicle.Kind.TANK, 0))
	var apcs: = int(hulls.get(Vehicle.Kind.APC, 0))
	var grads: = int(hulls.get(Vehicle.Kind.GRAD, 0))
	var guns: = int(hulls.get(Vehicle.Kind.ARTILLERY, 0))
	var soft: = int(hulls.get(Vehicle.Kind.TRUCK, 0)) + int(hulls.get(Vehicle.Kind.TECHNICAL, 0))\
	+ int(hulls.get(Vehicle.Kind.AMMO, 0))
	if tanks > 0:
		bits.append(_count(tanks, "TANK", "TANKS"))
	if apcs > 0:
		bits.append(_count(apcs, "CARRIER", "CARRIERS"))
	if grads > 0:
		bits.append(_count(grads, "ROCKET LAUNCHER", "ROCKET LAUNCHERS"))
	if guns > 0:
		bits.append(_count(guns, "GUN", "GUNS"))
	if bits.is_empty():
		return "JUST TRUCKS" if soft > 0 else ""
	if bits.size() == 1:
		return bits[0]
	var last: String = bits.pop_back()
	return ", ".join(PackedStringArray(bits)) + " AND " + last




static func _count(n: int, one: String, many: String) -> String:
	if n <= 0:
		return "NO " + many
	if n == 1:
		return "ONE " + one
	if n <= 12:
		return "%s %s" % [NUMBER_WORDS[n], many]
	var step: = 5 if n < 40 else 10
	return "ABOUT %d %s" % [int(round(float(n) / float(step))) * step, many]




static func dir_word(a: Vector3, b: Vector3) -> String:
	var dx: = b.x - a.x
	var dz: = b.z - a.z
	if dx * dx + dz * dz < 1.0:
		return "RIGHT HERE"
	var ang: = atan2( - dz, dx)
	var k: = int(round(ang / (TAU / 8.0)))
	return DIRS[posmod(k, 8)]




func _fill(text: String, t: Talk) -> String:
	if text.contains("{NAME}"):
		text = text.replace("{NAME}", NAMES[mix(t.seed, 101, 0) % NAMES.size()])
	if text.contains("{UNIT}"):
		text = text.replace("{UNIT}", UNITS[mix(t.seed, 103, 0) % UNITS.size()])
	return text







func _base_told(t: Talk, f) -> void :
	if t.captor == null:
		return
	var asker: int = t.captor.team
	if asker != int(game.get("player_team")):
		return
	RtsRadar.report_fob(f, asker)
	var sh = game.get("shroud")
	if sh != null and is_instance_valid(sh) and sh.has_method("reveal_told"):
		sh.reveal_told(f, f.global_position, TOLD_LIGHT_R)






func _hatch_told(t: Talk, e) -> void :
	if t.captor == null or e == null or not is_instance_valid(e):
		return
	var asker: int = t.captor.team
	if asker != int(game.get("player_team")):
		return
	var tn = game.get("tunnels")
	if tn != null and is_instance_valid(tn):
		var fog = tn.get("fog")
		if fog != null and fog.has_method("learn"):
			fog.learn(e.cell)
	var sh = game.get("shroud")
	if sh != null and is_instance_valid(sh) and sh.has_method("reveal_told"):
		sh.reveal_told(e, e.surface_point(), TOLD_LIGHT_R * 0.7)





func _men_told(t: Talk, at: Vector3, n: int) -> void :
	if t.captor == null:
		return
	var asker: int = t.captor.team
	if asker == int(game.get("player_team")):
		RtsRadar.report_men(at, n, asker)
		var sh = game.get("shroud")
		if sh != null and is_instance_valid(sh) and sh.has_method("reveal_told"):
			sh.reveal_told(t.man, at, TOLD_LIGHT_R * 0.8)
	var pic: = _picture_for(t)
	if pic != null:
		pic.note_activity(at, float(n) * 0.5)




func _picture_for(t: Talk) -> RtsPicture:
	if t.captor == null or Net.puppet():
		return null
	var rc = game.get("rts_commander")
	if rc == null or not is_instance_valid(rc):
		return null
	var asker: int = t.captor.team
	if game.has_method("human_team") and bool(game.human_team(asker)):
		return null
	return rc._pic(asker)





func _end_talk(t: Talk, now: float) -> void :
	t.ended = true
	t.said.clear()
	t.stage = Stage.DONE
	t.next_at = now + HOLD_MAX
	var m: = t.man
	var c: = t.captor
	var gone: bool = m == null or not is_instance_valid(m) or m.retired
	var casualty: bool = not gone and (m.dead or m.downed)



	if not gone and not casualty and not m.surrendered\
	and (c == null or not is_instance_valid(c) or c.dead or c.downed):
		var rescuer: Soldier = null
		var best: = RESCUE_NEAR
		for o in game.near(m.global_position, RESCUE_NEAR):
			if o == m or not is_instance_valid(o) or o.team != m.team or o.dead\
			or o.downed or o.surrendered or o.below != m.below:
				continue
			var d: = _flat_dist(o.global_position, m.global_position)
			if d < best:
				best = d
				rescuer = o
		if rescuer != null:
			var u: = _say(t, m, _deal(THANKS, t), SPEECH, now)
			_say(t, rescuer, _deal(RESCUER, t), SPEECH, float(u.until) - 0.3)
			t.next_at = float(u.until) + HOLD_MAX
		return
	if c == null or not is_instance_valid(c) or c.dead or not t.last_cuffed:
		return
	if gone:
		_say(t, c, _deal(HANDOVER, t), SPEECH, now)


		if not PrisonerPens.enabled:
			_vanished.append([t.last_pos, now, c.team, t.seed, c])
	elif casualty:
		_say(t, c, _deal(LOST, t), SHOUT, now)




func _recruit_check(s: Soldier, now: float) -> void :
	for i in _vanished.size():
		var v: Array = _vanished[i]
		if s.team != int(v[2]) or s == v[4] or _flat_dist(s.global_position, v[0]) > RECRUIT_R:
			continue
		var t: = Talk.new()
		t.man = s
		t.captor = v[4] if v[4] != null and is_instance_valid(v[4]) else null
		t.seed = int(v[3])
		t.side = s.team
		t.stage = Stage.DONE
		t.ended = true
		_talks[s.get_instance_id()] = t
		_say(t, s, _deal(RECRUIT, t), SPEECH, now + 0.6)
		t.next_at = now + HOLD_MAX + 1.0
		_vanished.remove_at(i)
		return





func _say(t: Talk, who: Soldier, text: String, kind: int, at: float) -> Dictionary:
	if who == null or not is_instance_valid(who):
		return {"until": at}
	var u: = {"who": who, "text": text, "kind": kind, "since": at, 
		"until": at + hold_for(text)}
	t.said[who.get_instance_id()] = u
	return u





func _say_parts(t: Talk, who: Soldier, parts: Array, at: float) -> float:
	if who == null or not is_instance_valid(who):
		return at
	if parts.size() <= 1:
		return float(_say(t, who, String(parts[0]) if not parts.is_empty() else "...", SPEECH, at)["until"])
	var seq: Array = []
	var when : = at
	for p in parts:
		var hold: = hold_for(String(p))
		seq.append({"who": who, "text": String(p), "kind": SPEECH, "since": when , 
			"until": when + hold})
		when += hold + PART_AFTER
	var until: = when - PART_AFTER
	t.said[who.get_instance_id()] = {"who": who, "text": String(parts[0]), "kind": SPEECH, 
		"since": at, "until": until, "parts": seq}
	return until


static func hold_for(text: String) -> float:
	return clampf(HOLD_BASE + HOLD_PER_CHAR * float(text.length()), 2.0, HOLD_MAX)




func _deal(bank: Array, t: Talk) -> String:
	var n: = bank.size()
	if n == 1:
		return _fill(String(bank[0]), t)
	var k: = mix(t.seed, t.stage * 1000 + t.beat, 11) % n
	var key: = hash(bank)
	var prev: int = int(t.prev.get(key, -1))
	if k == prev:
		k = (k + 1 + mix(t.seed, t.beat, 13) % (n - 1)) % n
	t.prev[key] = k
	return _fill(String(bank[k]), t)



func _roll(t: Talk, salt: int) -> float:
	return float(mix(t.seed, t.stage * 1000 + t.beat, salt) % 10007) / 10007.0




static func mix(a: int, b: int, c: int) -> int:
	var x: int = (a * 1103515245 + b * 12345 + c * 2654435761 + 1013904223) & 2147483647
	x ^= x >> 13
	x = (x * 1274126177) & 2147483647
	x ^= x >> 16
	return x




static func seed_of(g: Node, s: Soldier) -> int:
	var ng = g.get("net_game")
	if ng != null and is_instance_valid(ng) and Net.role != Net.Role.OFF and ng.has_method("id_of"):
		var id: int = int(ng.id_of(s))
		if id != 0:
			return id
	return s.get_instance_id()


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	var dx: = a.x - b.x
	var dz: = a.z - b.z
	return sqrt(dx * dx + dz * dz)


func _now() -> float:
	if test_clock > - INF:
		return test_clock
	return float(SimClock.ms()) * 0.001



func line() -> String:
	var up: = 0
	var marching: = 0
	for id in _talks:
		var t: Talk = _talks[id]
		if not t.ended:
			up += 1
		if t.stage == Stage.MARCH:
			marching += 1
	return "[talk] talks=%d marching=%d exchanges=%d answers=%d" % [up, marching, exchanges, answers]
