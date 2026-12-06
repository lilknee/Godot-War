class_name SignTake
extends RefCounted

































const FILE: = "res://Assets/hand_signals/hand_signals.res"
const MOCAP: = true
static var on: bool = MOCAP and not UserArgs.args.has("--oldsigns")

const FPS: = 30.0

const IN: = 0.34
const OUT: = 0.38



const FIRST: = 15
const KEYS: Array[String] = ["See", "Silence", "Sniper", "hide", "Single_File", "Double_File", "ExtendedLine", 
	"AllRoundDefense", "Security", "Search", "Clear", "Corner", "Mirror", "ShieldUp", "LightOn", "Radio", "Hostage", "Scout", 
	"Talk", "Order", "PutOnStand", "MoveObject", "Danger", "Dangerous", "HurryUp", "Run", "SlowDown", "GetUp", "On_Me", 
	"You_Me", "Understand", "Dont_Understand", "Indicate_Emergency", "Arm", "Alterercation", "Adult", "Child", "Juvenile", 
	"Mental", "MoveOut", "Stop", "Down", "Assemble", "Cover", "Listen", "Wedge", "Bleeding", "Carry", "Close", "Corpsman", 
	"Dark", "DeadBody", "Distance", "Drop", "Female", "GasMask", "GoBackward", "GoRight", "Grab", "Gunner", "LongGun", 
	"Middle", "Pistol", "Shotgun", "Support"]

const SEE: = 15
const SILENCE: = 16
const SNIPER: = 17
const HIDE: = 18
const SINGLE_FILE: = 19
const DOUBLE_FILE: = 20
const LINE: = 21
const ALL_ROUND: = 22
const SECURITY: = 23
const SEARCH: = 24
const CLEAR: = 25
const CORNER: = 26
const MIRROR: = 27
const SHIELD_UP: = 28
const LIGHT_ON: = 29
const RADIO: = 30
const HOSTAGE: = 31
const SCOUT: = 32
const TALK: = 33
const ORDER: = 34
const STAND_BY: = 35
const MOVE_OBJECT: = 36
const DANGER: = 37
const DANGEROUS: = 38
const HURRY: = 39
const RUN: = 40
const SLOW: = 41
const GET_UP: = 42
const ON_ME: = 43
const YOU_ME: = 44
const UNDERSTOOD: = 45
const NOT_UNDERSTOOD: = 46
const EMERGENCY: = 47
const NEGATIVE: = 49
const MOVE_OUT: = 54
const STOP: = 55
const DOWN: = 56
const ASSEMBLE: = 57
const COVER: = 58
const LISTEN: = 59
const WEDGE: = 60
const BLEEDING: = 61
const CARRY: = 62
const CLOSE_UP: = 63
const CORPSMAN: = 64
const DEAD_BODY: = 66
const DISTANCE: = 67
const GO_BACK: = 71
const GO_RIGHT: = 72
const GUNNER: = 74
const SUPPORT: = 79



const OF_OLD: = {
	1: "Danger", 
	2: "HurryUp", 
	3: "Corner", 
	4: "Corner", 
	5: "MoveOut", 
	6: "Stop", 
	7: "Down", 
	8: "Assemble", 
	9: "Cover", 
	10: "Listen", 
	11: "Indicate_Emergency", 
	12: "Indicate_Emergency", 
	13: "Wedge", 
}

const ALSO: = {
	5: ["GetUp", "HurryUp"], 
	8: ["On_Me"], 
}


const POINTS: = {"Danger": true, "Corner": true, "You_Me": false}


const LIFT: = {"Stop": 0.7}


class Row extends RefCounted:
	var key: = ""
	var kind: = 0
	var n: = 0

	var two: = false
	var at: = 0
	var stride: = 10
	var ext_at: = 0

	var t0: = 0.0
	var t1: = 0.0

	var aim: = Vector3.BACK
	var points: = false
	var whole: = false
	var lift: = 0.0

	func length() -> float:
		return t1 - t0



static var _by_kind: Array[Row] = []
static var _by_key: = {}
static var _q: = PackedVector4Array()
static var _ext: = PackedFloat32Array()
static var _loaded: = false
static var summary: = "no hand signals"



static func warm() -> bool:
	if _loaded:
		return not _by_kind.is_empty()
	_loaded = true
	if not on:
		summary = "hand signals: the old poses (--oldsigns)"
		return false
	if not ResourceLoader.exists(FILE):

		summary = "hand signals: cannot load %s" % FILE
		push_error(summary)
		on = false
		return false
	var res: = load(FILE)
	if res == null:
		summary = "hand signals: cannot load %s" % FILE
		push_error(summary)
		on = false
		return false
	_q = res.get_meta(&"q")
	_ext = res.get_meta(&"ext")
	var got: Array = res.get_meta(&"rows")
	var made: = {}
	for d: Dictionary in got:
		var r: = Row.new()
		r.key = d.key
		r.n = d.n
		r.two = d.two
		r.at = d.at
		r.stride = d.stride
		r.ext_at = d.ext_at
		r.t0 = float(d.k0) / FPS
		r.t1 = float(d.k1) / FPS
		r.aim = d.aim
		r.points = POINTS.has(r.key) and r.aim.length_squared() > 0.5
		r.whole = bool(POINTS.get(r.key, false))
		r.lift = float(LIFT.get(r.key, 0.0))
		made[r.key] = r
	_by_key = made
	var top: = FIRST + KEYS.size()
	var list: Array[Row] = []
	list.resize(top)
	for k: int in OF_OLD:
		list[k] = made.get(String(OF_OLD[k]))
	for i in KEYS.size():
		var r: Row = made.get(KEYS[i])
		if r != null:
			r.kind = FIRST + i
		list[FIRST + i] = r
	_by_kind = list
	summary = "hand signals: %d takes, %d turns" % [made.size(), _q.size()]
	return true


static func row(kind: int) -> Row:
	if kind <= 0 or kind >= _by_kind.size():
		return null
	return _by_kind[kind]


static func has(kind: int) -> bool:
	return on and row(kind) != null


static func kind_of(key: String) -> int:
	var i: = KEYS.find(key)
	return FIRST + i if i >= 0 else 0


static func name_of(kind: int) -> String:
	if kind >= FIRST and kind < FIRST + KEYS.size():
		return KEYS[kind - FIRST]
	var names: Array = SoldierPose.Sign.keys()
	return String(names[kind]) if kind >= 0 and kind < names.size() else "?"



static func length(kind: int) -> float:
	var r: = row(kind)
	return r.length() + 0.05 if r != null else 1.3




static func deal(s: Soldier, kind: int) -> int:
	if not ALSO.has(kind):
		return kind
	var more: Array = ALSO[kind]
	s.sign_count += 1
	var k: = (s.get_instance_id() / 64 + s.sign_count) % (more.size() + 1)
	if k == 0:
		return kind
	var other: = kind_of(String(more[k - 1]))
	return other if row(other) != null else kind


static func turn(r: Row, slot: int, f: int, k: float) -> Quaternion:
	var i: = r.at + f * r.stride + slot
	var a: Vector4 = _q[i]
	var qa: = Quaternion(a.x, a.y, a.z, a.w)
	if k <= 0.001:
		return qa
	var b: Vector4 = _q[i + r.stride]
	return qa.slerp(Quaternion(b.x, b.y, b.z, b.w), k)


static func out_at(r: Row, f: int, k: float) -> float:
	var i: = r.ext_at + f
	return lerpf(_ext[i], _ext[mini(i + 1, r.ext_at + r.n - 1)], k)





static func calm(s: Soldier) -> bool:
	return s._pose != null and not s.aiming and s.crouch_amount < 0.25\
	and Vector2(s._planar_velocity.x, s._planar_velocity.z).length() < 0.6






static var carry_cut: bool = not UserArgs.args.has("--oldcarrysigns")



static func busy(s: Soldier) -> bool:
	return s.throwing or s.firing_rpg or s.reloading or s.drag_target != null or s.heal_target != null\
	or s.mortar_loading or s.mortar_kneel or s.mortar_sight or s.glassing or s.gun_act != 0 or s.jammed()\
	or s.digging or s.carried_crate != null or (carry_cut and s.carry2 != null)\
	or s.in_melee or s.surrendered or s.being_dragged or s.salvaging\
	or s.crawling or s.vault_state != Soldier.Vault.NONE or s.blast_state != Soldier.Blast.NONE\
	or s.cover_entry_active() or s.traversing_trench() or s.traversing_ladder() or s.carrier != null\
	or s.seated or (s.prone != null and s.prone.active()) or s.dive_weight > 0.002




static func tick(s: Soldier) -> void :
	if s._sign_len - s._sign_t <= OUT:
		return


	if s.sign_cut or busy(s) or SimClock.ms() - s.fired_ms < 90:
		s._sign_len = s._sign_t + OUT
		s.sign_cut = false
