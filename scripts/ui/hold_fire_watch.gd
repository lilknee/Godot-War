class_name HoldFireWatch
extends RefCounted
















static var on: bool = not UserArgs.args.has("--noholdwatch")


const EVERY_S: = 0.25

const TAG_S: = 3.5
const FRESH_S: = 1.0

const BELOW_PX: = 12.0
const MARK_H: = 18.0


static var marks: = {}

static var _last: = {}
static var _t: = 0.0

static var alerts: = 0


static func live() -> bool:
	return not marks.is_empty()



static func alert_at(sq) -> float:
	if sq == null or not is_instance_valid(sq):
		return - INF
	return float(_last.get(sq.get_instance_id(), - INF))



static func fresh(sq) -> bool:
	return float(Time.get_ticks_msec()) * 0.001 - alert_at(sq) < FRESH_S


static func tick(cl, delta: float) -> void :
	if not on or not CommandLayout.on or cl.game == null or cl.spectating:
		if not marks.is_empty():
			marks.clear()
		return
	_t += delta
	if _t < EVERY_S:
		return
	_t = 0.0
	var now: = float(Time.get_ticks_msec()) * 0.001
	var seen: = {}
	var puppet: bool = Net.puppet()
	for sq in cl.game.squads:
		if sq == null or not is_instance_valid(sq) or int(sq.team) != int(cl.team):
			continue
		var n: = 0
		for m in sq.alive():
			var s = m.body
			if s != null and is_instance_valid(s) and not s.dead and not s.downed and int(s.fire_rule) == 2:
				n += 1
		if n == 0:
			continue
		var id: int = sq.get_instance_id()
		var contact: bool = sq.in_contact() or (puppet and sq.plan != Squad.Plan.ADVANCE)
		var e: Dictionary = marks.get(id, {})
		if e.is_empty():
			e = {"sq": weakref(sq), "n": n, "contact": false, "since": - INF}
		e["n"] = n
		if contact and not bool(e["contact"]):
			e["since"] = now
			_last[id] = now
			alerts += 1
		e["contact"] = contact
		marks[id] = e
		seen[id] = true
	for id in marks.keys():
		if not seen.has(id):
			marks.erase(id)
	if _last.size() > 64:
		_last.clear()



static func draw(cl) -> void :
	if marks.is_empty() or cl.game == null or cl.spectating:
		return

	if UnitMarks.unit_ui_all and cl.has_method(&"unit_ui_on") and not cl.unit_ui_on():
		return
	var ov: CanvasItem = cl.get("_ui_overlay")
	var cam: Camera3D = cl.game.view_camera()
	if ov == null or cam == null:
		return
	var now: = float(Time.get_ticks_msec()) * 0.001
	var below: = bool(cl.game.get("view_below"))
	var size: Vector2 = ov.get_viewport_rect().size
	Dossier.type()
	for id in marks:
		var e: Dictionary = marks[id]
		var sq = (e["sq"] as WeakRef).get_ref()
		if sq == null or not is_instance_valid(sq) or sq.centre_below() != below:
			continue


		var sx: = 0.0
		var low: = - INF
		var k: = 0
		for m in sq.alive():
			var hs = m.body
			if hs == null or not is_instance_valid(hs) or hs.dead or hs.downed or int(hs.fire_rule) != 2:
				continue
			var mp: Vector3 = hs.global_position
			if cam.is_position_behind(mp):
				continue
			var q: Vector2 = cam.unproject_position(mp)
			sx += q.x
			low = maxf(low, q.y)
			k += 1
		if k == 0:
			continue
		var p: = Vector2(sx / float(k), low + BELOW_PX)
		if p.x < -60.0 or p.y < -40.0 or p.x > size.x + 60.0 or p.y > size.y + 40.0:
			continue
		var tag: bool = bool(e["contact"]) and now - float(e["since"]) < TAG_S
		var word: = "CONTACT" if tag else "HOLD FIRE"
		var w: float = 29.0 + Dossier.width(Dossier.caps_font, word, 9)
		var r: = Rect2(roundf(p.x - w * 0.5), roundf(p.y), w, MARK_H)
		var ink: = Color(Dossier.WARN, 1.0 if tag else 0.88)
		Dossier.tab_glass(ov, r, tag)
		StanceMenu.glyph(ov, StanceMenu.FIRE_HOLD, r.position + Vector2(11.0, MARK_H * 0.5), 4.6, ink, 1.2)
		Dossier.words(ov, Dossier.caps_font, r.position + Vector2(21.0, 12.5), word, 9, ink)
