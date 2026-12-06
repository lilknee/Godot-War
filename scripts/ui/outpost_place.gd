extends RefCounted























const SEARCH_US: = 1800.0
const REST_MS: = 90

const LINK_S: = 16.0

const WORDS_UP: = 7.0
static var ROUTE: = Color(0.42, 0.66, 0.95, 0.62)
static var PLANK_COL: = Color(0.8, 0.58, 0.3, 0.85)
static var GOLD: = Color(0.88, 0.7, 0.34, 0.85)
static var FAINT: = Color(0.88, 0.8, 0.6, 0.3)

var cmd: Node = null

var search: OutpostLink.Search = null
var _at: = Vector3.INF
var _front: = Vector2.ZERO
var _rest_ms: = 0

var _why_frame: = -1
var _why_at: = Vector3.INF
var _why: = ""

var linking: WeakRef = null
var link_until: = 0
var _sent_at: = Vector3.INF
var _sent_ms: = 0
var _said: = ""
var _said_until: = 0

var _kept_face: = Vector3.ZERO

var _steps: = PackedVector2Array()
var _steps_of: OutpostLink.Search = null


func _init(c: Node) -> void :
	cmd = c





func facing(face: = Vector3.ZERO) -> Vector2:
	var f: Vector3 = face if face != Vector3.ZERO else cmd._pit_face
	if f == Vector3.ZERO:
		f = _kept_face
	if f != Vector3.ZERO:
		return Vector2(f.x, f.z).normalized()
	return TrenchBrush.enemy_front(cmd.game.arena, cmd.team)



func snap(p: Vector3) -> Vector3:
	if p == Vector3.INF:
		return p
	var ru: = Outpost.ruin_at(cmd.game, p, cmd.team)
	return Vector3(ru.centre.x, 0.0, ru.centre.z) if ru != null else p



func facing_at(at: Vector3, face: = Vector3.ZERO) -> Vector2:
	var ru: = Outpost.ruin_at(cmd.game, at, cmd.team)
	return ru.plan.front if ru != null else facing(face)



func picked() -> Fob:
	var b = cmd._op_base
	if b == null or not is_instance_valid(b) or not (b is Fob) or b.hp <= 0.0 or not b.built:
		return null
	return b



func base_for(at: Vector3) -> Fob:
	var b: = picked()
	if b != null:
		return b if OutpostLink.why_not(cmd.game, at, cmd.team, b) == "" else null
	var old: = _old_link(at)
	return old.to if old != null else OutpostLink.pick(cmd.game, at, cmd.team)



func _old_link(at: Vector3) -> OutpostLink:
	var ru: = Outpost.ruin_at(cmd.game, at, cmd.team)
	if ru == null or ru.link == null or ru.link.kept == 0:
		return null
	return ru.link if OutpostLink.feeds(ru.link.to) and ru.link.to.team == cmd.team else null



func why(at: Vector3) -> String:
	var fr: = Engine.get_process_frames()
	if fr == _why_frame and at.is_equal_approx(_why_at):
		return _why
	_why_frame = fr
	_why_at = at
	_why = _ask(at)
	return _why


func _ask(at: Vector3) -> String:
	var g = cmd.game
	if g == null or g.supply == null:
		return "NO SUPPLY"
	var w: = String(g.supply.outpost_error(at, cmd.team))
	if w != "":
		return w
	var b: = picked()
	w = OutpostLink.why_not(g, at, cmd.team, b) if b != null else OutpostLink.pick_why(g, at, cmd.team)
	if w != "":
		return w
	if search != null and search.done and not search.ok and _is_for(at, facing_at(at), base_for(at)):
		return search.why
	if float(cmd.budget()) < RtsSettings.cost(CommandLayer.Tool.OUTPOST):
		return "NOT ENOUGH SUPPLY"
	return ""


func _is_for(at: Vector3, front: Vector2, base: Fob) -> bool:
	return search != null and base != null and search.base == base and search.at.distance_to(Vector3(at.x, 0.0, at.z)) < 0.06\
	and search.plan.front.dot(front) > 0.9999



func settle(at: Vector3, face: Vector3) -> void :
	var g = cmd.game
	_kept_face = face
	_why_frame = -1
	if g == null or g.supply == null or String(g.supply.outpost_error(at, cmd.team)) != "":
		return
	var front: = facing_at(at, face)
	var b: = picked()
	if b != null:
		if OutpostLink.why_not(g, at, cmd.team, b) == "":
			_look(at, front, b)
			search.step()
		return

	if _old_link(at) != null:
		search = null
		return
	var tried: = 0
	for e: Array in OutpostLink.candidates(g, at, cmd.team):
		if String(e[2]) != "":
			continue
		_look(at, front, e[0])
		search.step()
		tried += 1
		if search.ok or tried >= 3:
			return



func found_base() -> Fob:
	return search.base if search != null and search.done and search.ok and is_instance_valid(search.base) else null


func _look(at: Vector3, front: Vector2, base: Fob) -> void :
	if _is_for(at, front, base):
		return
	search = OutpostLink.Search.new(cmd.game, OutpostPlan.make(at, front), base)





static func _seg(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, a: Vector2, b: Vector2, w: float, 
		col: Color, y: = 0.12) -> void :
	var d: = b - a
	var ln: = d.length()
	if ln < 0.01:
		return
	d /= ln
	var s: = Vector2( - d.y, d.x) * (w * 0.5)
	var q: Array[Vector3] = [Vector3(a.x - s.x, y, a.y - s.y), Vector3(b.x - s.x, y, b.y - s.y), 
		Vector3(b.x + s.x, y, b.y + s.y), Vector3(a.x + s.x, y, a.y + s.y)]
	for k in [0, 1, 2, 0, 2, 3]:
		v.append(q[k])
		n.append(Vector3.UP)
		cl.append(col)



func _tick(at: Vector3) -> void :
	var front: = facing_at(at)
	var now: = Time.get_ticks_msec()
	if _at == Vector3.INF or at.distance_to(_at) > 0.35 or front.dot(_front) < 0.996:
		_rest_ms = now
		_at = at
		_front = front
	var b: = base_for(at)
	if b == null or (picked() == null and _old_link(at) != null):
		return
	if not _is_for(at, front, b):
		if now - _rest_ms < REST_MS:
			return
		_look(at, front, b)
	if not search.done:
		search.step(SEARCH_US)




static var _shape: = {}


static func shape() -> Dictionary:
	if not _shape.is_empty():
		return _shape
	var p: = OutpostPlan.new()
	for e in OutpostPlan.ENDS:
		p.ends.append(e)
	var segs: Array = []
	var step: = 6
	for deg in range(-120, 120, step):
		var a: = float(deg)
		var b: = float(deg + step)
		var mid: = (a + b) * 0.5
		if absf(mid) <= OutpostPlan.BAG_ARC and absf(absf(mid) - OutpostPlan.GUN_AT) > 15.0:
			segs.append([OutpostPlan.dir_at(a) * (p.radius(a) + 0.66), OutpostPlan.dir_at(b) * (p.radius(b) + 0.66), 0.5, 0.7])
		if absf(mid) <= OutpostPlan.WIRE_ARC and (deg / step) % 2 == 0:
			segs.append([OutpostPlan.dir_at(a) * (p.radius(a) + OutpostPlan.WIRE_OUT), 
				OutpostPlan.dir_at(b) * (p.radius(b) + OutpostPlan.WIRE_OUT), 0.26, 0.5])
	for s in [-1.0, 1.0]:
		var g: float = OutpostPlan.GUN_AT * float(s)
		var d: = OutpostPlan.dir_at(g)
		var r: = p.radius(g)
		segs.append([d * (r - 0.1), d * (r + 0.9), 0.9, 1.0])
		segs.append([d * (r + 0.9), d * (r + 5.6), 0.16, 1.0])
	_shape = {"pit": p.outline(40), "segs": segs, "back": OutpostPlan.dir_at(180.0) * (p.radius(180.0) + 0.4)}
	return _shape




func ghost(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, at: Vector3, refused: String, 
		col: Color) -> void :
	_tick(at)
	var front: = facing_at(at)
	var right: = Vector2( - front.y, front.x)
	var o: = Vector2(at.x, at.z)
	var sh: = shape()
	var pit: PackedVector2Array = sh.pit
	var k: = pit.size()

	var fill: = Color(col, col.a * 0.6)
	col = Color(col, minf(col.a * 2.2, 0.95))
	var prev: = o + right * pit[k - 1].x + front * pit[k - 1].y
	for i in k:
		var q: = o + right * pit[i].x + front * pit[i].y
		_seg(v, n, cl, prev, q, 0.34, col)
		for w: Vector2 in [o, prev, q]:
			v.append(Vector3(w.x, 0.1, w.y))
			n.append(Vector3.UP)
			cl.append(fill)
		prev = q
	for e: Array in sh.segs:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		_seg(v, n, cl, o + right * a.x + front * a.y, o + right * b.x + front * b.y, float(e[2]), Color(col, col.a * float(e[3])))
	_facing_marks(v, n, cl, o, right, front, col, held())
	var b0: = base_for(at)
	if b0 == null:
		b0 = picked()
	var old: = _old_link(at)
	if old != null and b0 == old.to:
		_mark_base(v, n, cl, b0, GOLD if refused == "" else Color(col, 0.8))
		return
	if b0 == null:

		for e: Array in OutpostLink.candidates(cmd.game, at, cmd.team):
			cmd._ghost_dashes(v, n, cl, (e[0] as Fob).global_position, OutpostLink.reach(e[0]), FAINT)
			break
		return
	_mark_base(v, n, cl, b0, GOLD if refused == "" else Color(col, 0.8))
	if refused.begins_with("TOO FAR") or refused.begins_with("TOO CLOSE TO THE"):
		cmd._ghost_dashes(v, n, cl, b0.global_position, OutpostLink.reach(b0), FAINT)
	if _is_for(at, front, b0) and search.done and search.ok:
		_route(v, n, cl, search.line, search.planks, ROUTE if refused == "" else Color(col, 0.55))
		return

	var bl: Vector2 = sh.back
	var bp: = Vector2(b0.global_position.x, b0.global_position.z)
	var way: = o + right * bl.x + front * bl.y - bp
	var total: = way.length()
	var dir: = way / maxf(total, 0.01)
	var d0: = 4.0
	while d0 < total - 1.0:
		_seg(v, n, cl, bp + dir * d0, bp + dir * minf(d0 + 1.8, total), 0.4, Color(ROUTE if refused == "" else col, 0.45))
		d0 += 3.2




func _facing_marks(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, o: Vector2, right: Vector2, front: Vector2, 
		col: Color, hot: bool) -> void :

	var gold: = Color(cmd._men_gold(), 0.95)
	var lit: = gold if hot else Color(col, col.a * 0.6)
	var r0: = 10.2
	var tip: = o + front * (r0 + (6.0 if hot else 3.8))
	var wide: = 0.62 if hot else 0.46
	_seg(v, n, cl, o + front * r0, tip, wide, lit, 0.14)
	for s: float in [-1.0, 1.0]:
		var back: = ( - front).rotated(deg_to_rad(34.0) * s)
		_seg(v, n, cl, tip, tip + back * (2.9 if hot else 2.3), wide, lit, 0.14)
	var fan: = Color(gold, 0.55) if hot else Color(col, col.a * 0.2)
	for s2: float in [-1.0, 1.0]:
		for off: float in [-26.0, -13.0, 0.0, 13.0, 26.0]:
			var d: = OutpostPlan.dir_at(OutpostPlan.GUN_AT * s2 + off)
			var w: = right * d.x + front * d.y
			_seg(v, n, cl, o + w * 7.2, o + w * (FAN_M if hot else FAN_M * 0.62), (0.18 if absf(off) < 20.0 else 0.3) * (1.25 if hot else 1.0), 
				fan, 0.13)



const FAN_M: = 17.0



func held() -> bool:
	return cmd._dragging and cmd._pit_press != Vector3.INF and cmd.tool == CommandLayer.Tool.OUTPOST



static func wind(front: Vector2) -> String:
	const W: = ["NORTH", "NORTH EAST", "EAST", "SOUTH EAST", "SOUTH", "SOUTH WEST", "WEST", "NORTH WEST"]
	return W[posmod(roundi(rad_to_deg(atan2(front.x, - front.y)) / 45.0), 8)]



func _mark_base(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, f: Fob, col: Color) -> void :
	var r: = f.traffic_rect().grow(0.8)
	var q: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = q[i]
		var b: Vector2 = q[(i + 1) % 4]
		var t: = minf(a.distance_to(b) * 0.24, 4.0)
		var d: = (b - a).normalized()
		_seg(v, n, cl, a, a + d * t, 0.4, col)
		_seg(v, n, cl, b - d * t, b, 0.4, col)



func _route(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, ln: PackedVector2Array, 
		planks: Array[Vector2], col: Color) -> void :
	if ln.size() < 2:
		return
	var w: = TrenchBrush.width_of(OutpostLink.KIND)
	if _steps_of != search:
		_steps_of = search
		_steps = TrenchBrush.walk(ln, 1.4)
	for i in _steps.size() - 1:
		_seg(v, n, cl, _steps[i], _steps[i + 1], w, col)
	if planks.is_empty():
		return
	var arc: = TrenchBrush.arc_of(ln)
	for pk in planks:
		var d: = pk.x + 0.3
		while d < pk.y:
			var a: = TrenchBrush.point_at(ln, arc, d, 0.0)
			var b: = TrenchBrush.point_at(ln, arc, minf(d + 0.3, pk.y), 0.0)
			if a.distance_to(b) > 0.01:

				var t: = (b - a).normalized()
				var side: = Vector2( - t.y, t.x) * (w * 0.5 + 0.55)
				var mid: = (a + b) * 0.5
				_seg(v, n, cl, mid - side, mid + side, 0.34, PLANK_COL, 0.16)
			d += 0.46





func under() -> Fob:
	var f: Fob = cmd._fob_under_mouse()
	if f != null:
		return f
	var p: Vector3 = cmd._ground_under_mouse()
	if p == Vector3.INF:
		return null
	var o: = Outpost.at(cmd.game, p, 1.2)
	if o != null and o.fob != null and is_instance_valid(o.fob) and o.team == cmd.team and o.built:
		return o.fob
	return null



func pick() -> bool:
	var f: = under()
	if f == null:
		return false
	var at: Vector3 = cmd._area_at()
	if not OutpostLink.feeds(f):
		say(OutpostLink.why_not(cmd.game, at, cmd.team, f))
		return true
	cmd._op_base = null if cmd._op_base == f else f
	search = null
	_why_frame = -1
	return true



func placed(building) -> void :
	cmd._op_base = null
	_fresh()
	if building is Fob and building.outpost != null and cmd.net_mouse == null:
		_begin(building)


func _fresh() -> void :
	search = null
	_at = Vector3.INF
	_kept_face = Vector3.ZERO
	_steps = PackedVector2Array()
	_steps_of = null
	_why_frame = -1


func _begin(f: Fob) -> void :
	linking = weakref(f)
	link_until = Time.get_ticks_msec() + int(LINK_S * 1000.0)



func sent(at: Vector3) -> void :
	_sent_at = at
	_sent_ms = Time.get_ticks_msec()
	cmd._op_base = null
	_fresh()



func live() -> Fob:
	if _sent_at != Vector3.INF:
		if Time.get_ticks_msec() - _sent_ms > 6000:
			_sent_at = Vector3.INF
		else:
			for o in Outpost.live:
				if o.game == cmd.game and o.fob != null and o.team == cmd.team\
				and Vector2(o.centre.x - _sent_at.x, o.centre.z - _sent_at.z).length() < 1.0:
					_sent_at = Vector3.INF
					_begin(o.fob)
					break
	if linking == null:
		return null
	var f = linking.get_ref()
	if f == null or not is_instance_valid(f) or Time.get_ticks_msec() > link_until or f.outpost == null or f.outpost.ruin:
		linking = null
		return null
	return f




func up() -> bool:
	if cmd._op_base != null and not (cmd.build_mode and cmd.tool == CommandLayer.Tool.OUTPOST):
		cmd._op_base = null
		_fresh()
	return live() != null or _sent_at != Vector3.INF or Time.get_ticks_msec() < _said_until




func click() -> bool:
	var p: = live()
	if p == null:
		return false
	var f: = under()
	if f == null or f == p:
		linking = null
		return false
	var o: Outpost = p.outpost
	if o.link != null and o.link.to == f:
		return true
	var w: = OutpostLink.why_not(cmd.game, o.centre, cmd.team, f, o)
	if w != "":
		say(w)
		return true
	link_until = Time.get_ticks_msec() + int(LINK_S * 1000.0)
	cmd._op_link(p, f)
	return true


func say(word: String) -> void :
	_said = word
	_said_until = Time.get_ticks_msec() + 2600




static func metres(a: Vector3, b: Vector3) -> int:
	return roundi(Vector2(a.x - b.x, a.z - b.z).length())



func words(at: Vector3) -> String:
	var b: = base_for(at)
	if b == null:
		return ""
	var head: = "LINKS TO THE OUTPOST" if b.outpost != null else "LINKS TO THE FOB"
	if search != null and search.done and search.ok and _is_for(at, facing_at(at), b):
		var ln: = 0.0
		for i in search.line.size() - 1:
			ln += search.line[i].distance_to(search.line[i + 1])
		return "%s  %d M  TRENCH %d M%s" % [head, metres(at, b.global_position), roundi(ln), 
			"  UNDER A ROAD" if not search.planks.is_empty() else ""]
	return "%s  %d M" % [head, metres(at, b.global_position)]



func turn_words(at: Vector3) -> String:
	if Outpost.ruin_at(cmd.game, at, cmd.team) != null:
		return ""
	if held():
		return "FACING %s  RELEASE TO PLACE" % wind(facing_at(at))
	return "HOLD AND DRAG TO TURN IT"



func draw(c: CanvasItem) -> void :
	var g = cmd.game
	if g == null or g.supply == null or cmd.spectating:
		return
	var cam: Camera3D = g.view_camera()
	if cam == null:
		return
	var in_hand: bool = cmd.build_mode and cmd.tool == CommandLayer.Tool.OUTPOST and not cmd._erasing
	if in_hand:
		var at: Vector3 = cmd._area_at()
		if at == Vector3.INF:
			return
		var b: = base_for(at)
		var hot: = under()

		var tw: = turn_words(at)
		var foot: = at
		if tw != "" and not cam.is_position_behind(foot):
			var low: = cam.unproject_position(foot).y
			for k in 8:
				var rim: = at + Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0)) * (OutpostPlan.REACH + 1.0)
				low = maxf(low, cam.unproject_position(rim).y)
			WorldWords.plate(c, Vector2(cam.unproject_position(foot).x, low + 18.0), tw, 
				WorldWords.Tone.SAY if held() else WorldWords.Tone.QUIET, true)
		for e: Array in OutpostLink.candidates(g, at, cmd.team):
			var f: Fob = e[0]
			var w: = String(e[2])
			if f == b:
				_plate(c, cam, f, "LINKS HERE  %d M" % metres(at, f.global_position), WorldWords.Tone.SAY)
			elif f == picked():
				_plate(c, cam, f, w, WorldWords.Tone.WARN)
			elif f == hot:
				_plate(c, cam, f, "CLICK TO LINK HERE  %d M" % metres(at, f.global_position) if w == "" else w, 
					WorldWords.Tone.SAY if w == "" else WorldWords.Tone.WARN)
			elif w == "":
				_plate(c, cam, f, "%d M" % metres(at, f.global_position), WorldWords.Tone.QUIET)
		if hot != null and not OutpostLink.feeds(hot):
			_plate(c, cam, hot, OutpostLink.why_not(g, at, cmd.team, hot), WorldWords.Tone.WARN)
	else:
		var p: = live()
		if p != null:
			var o: Outpost = p.outpost
			var to: Fob = o.link.to if o.link != null and is_instance_valid(o.link.to) else null
			var hot2: = under()
			if to != null:
				_plate(c, cam, to, "LINKED  %d M" % metres(o.centre, to.global_position), WorldWords.Tone.SAY)
			for e: Array in OutpostLink.candidates(g, o.centre, cmd.team, o):
				var f2: Fob = e[0]
				if f2 == to or f2 == p:
					continue
				var w2: = String(e[2])
				if f2 == hot2:
					_plate(c, cam, f2, "CLICK TO LINK HERE  %d M" % metres(o.centre, f2.global_position) if w2 == "" else w2, 
						WorldWords.Tone.SAY if w2 == "" else WorldWords.Tone.WARN)
				elif w2 == "":
					_plate(c, cam, f2, "%d M" % metres(o.centre, f2.global_position), WorldWords.Tone.QUIET)
	if Time.get_ticks_msec() < _said_until and _said != "":
		var mp: Vector2 = cmd.pointer()
		WorldWords.plate(c, mp + Vector2(0.0, -30.0), _said, WorldWords.Tone.WARN, true)


func _plate(c: CanvasItem, cam: Camera3D, f: Fob, text: String, tone: int) -> void :
	if text == "":
		return
	var up3: = f.global_position + Vector3.UP * (WORDS_UP if f.outpost == null else 3.4)
	if cam.is_position_behind(up3):
		return
	WorldWords.plate(c, cam.unproject_position(up3), text, tone)
