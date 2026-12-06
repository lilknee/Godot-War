class_name IndirectReach
extends RefCounted


const BORDER: = preload("res://scripts/modes/campaign_border.gd")














































const EDGE_MARGIN: = 120.0

static var mortar: = 0.0
static var grad: = 0.0
static var gun: = 0.0

static var tos: = 0.0
static var edge: = 0.0


static var will: = PackedInt32Array([-1, -1, -1, -1, -1, -1])

const SKIRMISH_K: = 2.0

static var k: = 1.0

static var skirmish_reach_on: = not UserArgs.args.has("--oldskirmishreach")





static func waits(team: int, force: int, player: bool) -> bool:
	var slot: = (4 + team) if force >= 2 and will.size() > 4 + team else team * 2 + clampi(force, 0, 1)
	var w: = will[slot] if team >= 0 and team < 2 else -1
	return w == 0 or (w < 0 and player)




static func tell(slot: int, w: int) -> void :
	if slot >= 0 and slot < will.size():
		will[slot] = w



static func campaign_on(on: bool) -> void :

	will = PackedInt32Array([-1, -1, -1, -1, -1, -1])
	if not on or UserArgs.args.has("--oldgunreach"):
		mortar = 0.0
		grad = 0.0
		gun = 0.0
		tos = 0.0
		edge = 0.0
		return
	var bk: = CampaignBook.i()
	mortar = _range_of(bk, "mortar")
	grad = _range_of(bk, "grad")
	gun = _range_of(bk, "artillery")
	tos = _range_of(bk, "tos")
	edge = BORDER.map_half() + EDGE_MARGIN



static func skirmish_on(on: bool) -> void :
	k = SKIRMISH_K if on and skirmish_reach_on else 1.0


static func _range_of(bk: CampaignBook, id: String) -> float:
	var i: = bk.unit_index(id)
	if i < 0:
		return 0.0
	return float((bk.unit(i).get("indirect", {}) as Dictionary).get("range", 0.0))



static func gone(p: Vector3) -> bool:
	return edge > 0.0 and maxf(absf(p.x), absf(p.z)) > edge
