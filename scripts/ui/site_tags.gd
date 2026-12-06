class_name SiteTags
extends Control






























































const GAP: = 9.0
const BASE_WALLS: = 3.0

const RD: = 15.5
const RING: = 12.0
const RING_W: = 2.2

const TAIL_W: = 4.5
const TAIL_H: = 6.0

const TAB_H: = 21.0
const TAB_GAP: = 5.0
const TAB_PAD: = 9.0
const TAB_CUT: = 5.0



const SHRINK: = 0.6

const TAB_MIN: = 0.72
const FIGURE_MIN: = 0.6


const SCALE_STEP: = 0.04
const ARRIVE: = 0.22
const RISE: = 5.0
const FADE: = 0.5

enum Tone{CALM, IDLE, HALTED}

var command: CommandLayer = null



var _born: = {}
var _done_at: = {}
var _shape: = {}

var _sig: = PackedFloat64Array()

var _items: Array = []


static var _bodies: = {}
static var _arcs: = {}


static func ui_look_changed() -> void :
	_bodies.clear()
	_arcs.clear()


func _ready() -> void :
	name = "SiteTags"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE



	process_mode = Node.PROCESS_MODE_ALWAYS
	Dossier.type()


	for px in range(7, 14):
		Dossier.num_font.get_string_size("0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	for px in [8, 9, 10]:
		Dossier.caps_font.get_string_size("ENEMY NEAR", HORIZONTAL_ALIGNMENT_LEFT, -1, px)


func _game() -> Game:
	return command.game as Game if command != null and is_instance_valid(command) else null





func _allowed(g: Game) -> bool:
	if g == null or g.supply == null:
		return false
	if g.hud != null and not g.hud.ui_on:
		return false
	return not g.view_below and not SpeechBubbles.menu_up(g)


func _process(_delta: float) -> void :
	var g: = _game()
	_items = []
	if g != null and g.supply != null and g.trench != null:
		_items = _gather(g, float(Time.get_ticks_msec()) * 0.001)
	var cam: Camera3D = null
	if not _items.is_empty():
		cam = g.view_camera() if _allowed(g) else null
		if cam == null:
			_items = []
	var sig: = PackedFloat64Array()
	if not _items.is_empty():
		var x: = cam.global_transform
		var vp: = get_viewport_rect().size
		sig.append_array([x.origin.x, x.origin.y, x.origin.z, x.basis.z.x, x.basis.z.z, 
			cam.size, vp.x, vp.y])
		for it: Dictionary in _items:
			if it.has("ammo"):
				sig.append_array([float(it.id), float(it.ammo), float(it.tone)])
				for d: Array in it.get("coming", []):
					sig.append_array([floorf(float(d[1]) * 120.0), ceilf(float(d[2])), float(String(d[0]).length())])
				continue
			sig.append_array([float(it.id), floorf(float(it.done) * 400.0), float(it.men), 
				float(it.tone), floorf(float(it.a) * 64.0), floorf(float(it.rise) * 8.0)])
	if sig != _sig:
		_sig = sig
		queue_redraw()




func _gather(g: Game, now: float) -> Array:
	var net: SupplyNet = g.supply
	var t: TrenchNet = g.trench
	if t == null:
		return []
	var me: int = g.player_team
	var all: bool = g.cfg != null and g.cfg.spectator
	var menu: SiteMenu = command._site_menu
	var open_on: Node = menu.site if menu != null and menu.visible else null
	var out: Array = []
	var seen: = {}




	for o in net.fobs:
		if is_instance_valid(o):
			var f: = o as Fob
			if ( not f.built or _born.has(f.get_instance_id())) and f.hp > 0.0\
			and (all or f.team == me) and ( not Fob.tree_guard or f.is_inside_tree()):
				_take(out, seen, f, f.built, f.site_cell, f.builders, f.halted, t, now, open_on)
	if Facility.site_words_on:
		for o in net.facilities:
			if is_instance_valid(o):
				var f: = o as Facility
				if ( not f.built or _born.has(f.get_instance_id())) and f.hp > 0.0\
				and (all or f.team == me) and ( not Fob.tree_guard or f.is_inside_tree()):
					_take(out, seen, f, f.built, f.site_cell, f.builders, false, t, now, 
						open_on)


	var fm: FobMenu = command._fob_menu
	var open_base: Node = fm.fob if fm != null and fm.visible else null
	for o in net.fobs:
		if is_instance_valid(o):
			var f: = o as Fob
			if f.built and f.hp > 0.0 and (all or f.team == me) and f != open_base\
			and ( not Fob.tree_guard or f.is_inside_tree()):
				var low: = 0 if f.ammo >= Fob.ammo_warn() else (1 if f.ammo >= Fob.ammo_low() else 2)
				var item: = {"ammo": f.crates(), "id": f.get_instance_id(), "at": f.readout_point(), "tone": low}

				if BaseComing.on and f.team == me:
					var dials: Array = BaseComing.state_of(net, f).dials
					if not dials.is_empty():
						item["coming"] = dials
				out.append(item)

	if _born.size() > seen.size():
		for id in _born.keys():
			if not seen.has(id):
				_born.erase(id)
				_done_at.erase(id)
				_shape.erase(id)
	return out



func _take(out: Array, seen: Dictionary, o: Node3D, built: bool, cell: Vector2i, men: int, 
		halted: bool, t: TrenchNet, now: float, open_on: Node) -> void :
	var id: = o.get_instance_id()


	if built and not _born.has(id):
		return
	if not built and cell.x < -9000:
		return
	if not _born.has(id):
		_born[id] = now
		_shape[id] = outline(o, 1.0)
	var e: = clampf((now - float(_born[id])) / ARRIVE, 0.0, 1.0)
	var a: = e
	var done: = 1.0
	if built:
		if not _done_at.has(id):
			_done_at[id] = now
		var k: = (now - float(_done_at[id])) / FADE
		if k >= 1.0:
			return
		a *= 1.0 - k * k
	else:
		done = clampf(t.work_progress(cell), 0.0, 1.0)
	seen[id] = true
	if o == open_on:
		return
	var tone: = Tone.CALM
	if halted:
		tone = Tone.HALTED
	elif men <= 0 and not built:
		tone = Tone.IDLE
	var sh: Dictionary = _shape[id]
	out.append({"id": id, "at": sh.at, "x": sh.x, "z": sh.z, 
		"high": float(sh.high) * clampf(done, Fob.GROW_MIN, 1.0), "done": done, 
		"men": men, "tone": tone, "a": a, "rise": RISE * pow(1.0 - e, 3.0)})


func _draw() -> void :
	var g: = _game()
	if _items.is_empty() or not _allowed(g):
		return
	var cam: Camera3D = g.view_camera()
	if cam == null:
		return
	var s: float = lerpf(1.0, UnitBadge.scale_for_zoom(cam.size), SHRINK)
	var far: float = UnitBadge.gauge_alpha(cam.size)
	for it: Dictionary in _items:
		if it.has("ammo"):
			var at: Vector3 = it.at
			if not cam.is_position_behind(at):
				var pm: = cam.unproject_position(at).round()
				draw_ammo(self, pm, int(it.ammo), int(it.tone), far, s)

				if it.has("coming"):
					var si: = roundi(clampf(s, UnitBadge.MIN_SCALE, 1.0) / SCALE_STEP)
					var ps: = float(si) * SCALE_STEP
					BaseComing.draw_dials(self, pm.x, pm.y - roundf(TAB_H * ps * 0.9) * 0.5 - 6.0, it.coming, 
						far, ps)
			continue
		var m: = place(cam, it, s)
		if m == Vector2.INF:
			continue
		draw_tag(self, (m + Vector2(0.0, float(it.rise))).round(), float(it.done), 
			int(it.men), int(it.tone), float(it.a) * far, s)







static func outline(o: Node3D, done: float) -> Dictionary:
	var b: = o.global_transform.basis.orthonormalized()
	var half: = Vector3(1.0, 0.0, 1.0) * float(Fob.PAD_CELLS) * TrenchNet.CELL * 0.5
	var full: = BASE_WALLS
	if o is Facility:
		var hull: Vector3 = (o as Facility)._hull()
		half = Vector3(hull.x, 0.0, hull.z) * 0.5
		full = hull.y
	return {"at": o.global_position, "x": b.x * half.x, "z": b.z * half.z, 
		"high": full * clampf(done, Fob.GROW_MIN, 1.0)}








static func place(cam: Camera3D, it: Dictionary, s: float) -> Vector2:
	var at: Vector3 = it.at
	var high: float = it.high
	var mid: = at + Vector3.UP * high
	if cam.is_position_behind(mid):
		return Vector2.INF
	var bs: = UnitBadge.scale_for_zoom(cam.size)
	var crew: = smoothstep(0.62, 0.9, bs)
	var centre: = cam.unproject_position(mid)
	var top: = centre.y
	var men: = top
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var corner: Vector3 = at + (it.x as Vector3) * sx + (it.z as Vector3) * sz
			top = minf(top, cam.unproject_position(corner + Vector3.UP * high).y)
			if crew > 0.0:
				var a: = cam.unproject_position(corner + Vector3.UP * UnitBadge.ANCHOR_UP)
				men = minf(men, UnitBadge.plate_centre(a, 1.0, bs).y
					- UnitBadge.R * bs * UnitBadge.ASPECT)
	top = minf(top, lerpf(top, men, crew))
	return Vector2(centre.x, top - (RD + GAP) * s)





static func draw_tag(c: CanvasItem, m: Vector2, done: float, men: int, tone: int, 
		alpha: float, s: float) -> void :
	if alpha <= 0.004:
		return
	Dossier.type()
	var si: = roundi(clampf(s, UnitBadge.MIN_SCALE, 1.0) / SCALE_STEP)
	s = float(si) * SCALE_STEP
	var at: = Transform2D(0.0, m)
	var tint: = Color(1.0, 1.0, 1.0, alpha)
	var rd: = RD * s

	var tab: = s >= TAB_MIN
	var word: = ""
	var f: Font = Dossier.num_font
	var wpx: = 0
	var tw: = 0
	if tab:
		word = "ENEMY NEAR" if tone == Tone.HALTED else str(men)
		f = Dossier.caps_font if tone == Tone.HALTED else Dossier.num_font
		wpx = maxi(8, roundi((9.5 if tone == Tone.HALTED else 12.5) * s))
		tw = roundi(rd + TAB_GAP * s + _man_w(s, tone) + Dossier.width(f, word, wpx)
			+ TAB_PAD * s)
	c.draw_mesh(_body(si, tw, tone), null, at, tint)
	var pct: = int(floor(clampf(done, 0.0, 1.0) * 100.0))
	if pct > 0:
		c.draw_mesh(_arc(si, pct, tone), null, at, tint)
	if tab:
		Dossier.words(c, f, Vector2(m.x + rd + TAB_GAP * s + _man_w(s, tone), 
			roundf(m.y + float(wpx) * 0.36)), word, wpx, Color(_ink(tone), alpha))
	if s >= FIGURE_MIN:
		var px: = maxi(7, roundi(12.0 * s))
		var fig: = str(pct)
		var fw: = Dossier.width(Dossier.num_font, fig, px)
		Dossier.words(c, Dossier.num_font, Vector2(roundf(m.x - fw * 0.5), 
			roundf(m.y + float(px) * 0.36)), fig, px, Color(Dossier.INK, alpha))





static func draw_ammo(c: CanvasItem, m: Vector2, ammo: int, tone: int, alpha: float, 
		s: float) -> void :
	if alpha <= 0.004:
		return
	Dossier.type()
	var si: = roundi(clampf(s, UnitBadge.MIN_SCALE, 1.0) / SCALE_STEP)
	s = float(si) * SCALE_STEP
	var lpx: = maxi(7, roundi(8.5 * s))
	var npx: = maxi(8, roundi(12.0 * s))
	var fig: = str(ammo)
	var lw: = Dossier.width(Dossier.caps_font, "AMMO", lpx)
	var fw: = Dossier.width(Dossier.num_font, fig, npx)
	var w: = roundi(TAB_PAD * s * 2.0 + lw + 7.0 * s + fw)
	var x0: = roundf(m.x - float(w) * 0.5)
	c.draw_mesh(_pill(si, w), null, Transform2D(0.0, Vector2(x0, m.y)), Color(1.0, 1.0, 1.0, alpha))
	var base: = roundf(m.y + float(npx) * 0.36)
	Dossier.words(c, Dossier.caps_font, Vector2(x0 + TAB_PAD * s, base - 0.5), "AMMO", lpx, 
		Color(Dossier.MUTE, alpha))
	var ink: Color = Dossier.INK if tone == 0 else (Dossier.WARN if tone == 1 else Dossier.BAD)
	Dossier.words(c, Dossier.num_font, Vector2(x0 + float(w) - TAB_PAD * s - fw, base), fig, npx, 
		Color(ink, alpha))




static func _pill(si: int, w: int) -> ArrayMesh:
	var key: = - (si * 2048 + w) - 1 - (40000000 if new_look() else 0)
	var mesh: ArrayMesh = _bodies.get(key)
	if mesh != null:
		return mesh
	var s: = float(si) * SCALE_STEP
	var pen: = UnitBadge._MeshPen.new()
	var h: = roundf(TAB_H * s * 0.9)
	var y0: = roundf( - h * 0.5)
	var y1: = y0 + h
	var cut: = TAB_CUT * s
	var tab: = PackedVector2Array([Vector2(0.0, y0), Vector2(float(w) - cut, y0), 
		Vector2(float(w), y0 + cut), Vector2(float(w), y1), Vector2(0.0, y1)])
	if new_look():
		tab = _round_box(Rect2(0.0, y0, float(w), h), float(HudLook.R_TILE) * s)
	var shadow: = PackedVector2Array()
	for p in tab:
		shadow.append(p + Vector2(0.5, 2.0 * s))
	_solid(pen, shadow, _flat(Color(0.0, 0.0, 0.0, 0.16), shadow.size()), 2.0)
	var g0: = Color(Dossier.GLASS, 0.62)
	var g1: = Color(Dossier.GLASS.lerp(Color.BLACK, 0.4), 0.78)
	if new_look():
		g0 = SMOKE_TOP
		g1 = SMOKE_FOOT
	var cols: = PackedColorArray()
	for p in tab:
		cols.append(g0.lerp(g1, clampf((p.y - y0) / h, 0.0, 1.0)))
	_solid(pen, tab, cols)
	if new_look():
		_rim(pen, Rect2(0.0, y0, float(w), h), float(HudLook.R_TILE) * s)
	mesh = pen.mesh()
	_bodies[key] = mesh
	return mesh





static func new_look() -> bool:
	return BaseComing.on and HudLook.on


static var SMOKE_TOP: = Color(0.071, 0.067, 0.059, 0.6)
static var SMOKE_FOOT: = Color(0.045, 0.043, 0.039, 0.7)



static func _round_box(b: Rect2, r: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	r = minf(r, minf(b.size.x, b.size.y) * 0.5)
	var cs: = [[Vector2(b.position.x + r, b.position.y + r), PI], [Vector2(b.end.x - r, b.position.y + r), PI * 1.5], 
		[Vector2(b.end.x - r, b.end.y - r), 0.0], [Vector2(b.position.x + r, b.end.y - r), PI * 0.5]]
	for c: Array in cs:
		for i in 5:
			var a: float = float(c[1]) + PI * 0.5 * float(i) / 4.0
			out.append((c[0] as Vector2) + Vector2(cos(a), sin(a)) * r)
	return out



static func _rim(pen: UnitBadge._MeshPen, b: Rect2, r: float) -> void :
	pen.stroke(PackedVector2Array([Vector2(b.position.x + r, b.position.y + 0.5), Vector2(b.end.x - r, b.position.y + 0.5)]), 
		Color(1.0, 1.0, 1.0, 0.22), 1.0, false)


static func _ink(tone: int) -> Color:
	if tone == Tone.IDLE:
		return Dossier.WARN
	if tone == Tone.HALTED:
		return Dossier.BAD
	return Dossier.INK



static func _man_w(s: float, tone: int) -> float:
	return 0.0 if tone == Tone.HALTED else 14.5 * s





static func _body(si: int, tw: int, tone: int) -> ArrayMesh:
	var key: = (si * 2048 + tw) * 3 + tone + (40000000 if new_look() else 0)
	var mesh: ArrayMesh = _bodies.get(key)
	if mesh != null:
		return mesh
	var s: = float(si) * SCALE_STEP
	var pen: = UnitBadge._MeshPen.new()
	var rd: = RD * s
	var glass: = Color(Dossier.GLASS, 0.8)
	if new_look():
		glass = SMOKE_FOOT
	if tw > 0:
		var h: = roundf(TAB_H * s)
		var y0: = roundf( - h * 0.5)
		var y1: = y0 + h
		var x1: = float(tw)
		var cut: = TAB_CUT * s



		var tab: = PackedVector2Array()
		var al: = asin(clampf(h * 0.5 / rd, 0.0, 1.0))
		for i in 9:
			var a: = lerpf( - al, al, float(i) / 8.0)
			tab.append(Vector2(cos(a), sin(a)) * rd)
		tab.append_array(PackedVector2Array([Vector2(x1, y1), Vector2(x1, y0 + cut), 
			Vector2(x1 - cut, y0)]))
		var shadow: = PackedVector2Array()
		for p in tab:
			shadow.append(p + Vector2(0.5, 2.0 * s))
		_solid(pen, shadow, _flat(Color(0.0, 0.0, 0.0, 0.16), shadow.size()), 2.0)

		var g0: = Color(Dossier.GLASS, 0.62)
		var g1: = Color(Dossier.GLASS.lerp(Color.BLACK, 0.4), 0.78)
		if new_look():
			g0 = SMOKE_TOP
			g1 = SMOKE_FOOT
		var cols: = PackedColorArray()
		for p in tab:
			cols.append(g0.lerp(g1, clampf((p.y - y0) / h, 0.0, 1.0)))
		_solid(pen, tab, cols)
		if tone != Tone.HALTED:
			_man(pen, Vector2(rd + TAB_GAP * s + 5.0 * s, 0.5 * s), s * 1.12, 
				Dossier.WARN if tone == Tone.IDLE else Dossier.DIM)


	_solid(pen, _circle(Vector2(0.0, 1.5 * s), rd + 1.5 * s), _flat(Color(0.0, 0.0, 0.0, 0.14), 
		48), 2.5)
	var pin: = PackedVector2Array()
	var d: = asin(clampf(TAIL_W * s / rd, 0.0, 0.9))
	for i in 49:

		var a: = PI * 0.5 + d + (TAU - 2.0 * d) * float(i) / 48.0
		pin.append(Vector2(cos(a), sin(a)) * rd)
	pin.append(Vector2(0.0, rd + TAIL_H * s))
	_solid(pen, pin, _flat(glass, pin.size()))
	pen.draw_arc(Vector2.ZERO, RING * s, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.13), 
		maxf(RING_W * s, 1.25))
	mesh = pen.mesh()
	_bodies[key] = mesh
	return mesh



static func _arc(si: int, pct: int, tone: int) -> ArrayMesh:
	var key: = (si * 101 + pct) * 3 + tone
	var mesh: ArrayMesh = _arcs.get(key)
	if mesh != null:
		return mesh
	var s: = float(si) * SCALE_STEP
	var pen: = UnitBadge._MeshPen.new()
	var a0: = - PI * 0.5
	pen.draw_arc(Vector2.ZERO, RING * s, a0, a0 + TAU * float(pct) / 100.0, 
		maxi(4, ceili(64.0 * float(pct) / 100.0)), Color(_ink(tone), 0.95), 
		maxf(RING_W * s, 1.25))
	mesh = pen.mesh()
	_arcs[key] = mesh
	return mesh







static func _solid(pen: UnitBadge._MeshPen, poly: PackedVector2Array, cols: PackedColorArray, 
		feather: = 1.0) -> void :
	var n: = poly.size()
	var c: = Vector2.ZERO
	for p in poly:
		c += p
	c /= float(n)
	var base: = pen.pts.size()
	for i in n:
		pen.pts.append(poly[i])
		pen.cols.append(cols[i])
	for i in Geometry2D.triangulate_polygon(poly):
		pen.idx.append(base + i)
	var edge: = pen.pts.size()
	for i in n:
		var p: = poly[i]
		var n1: = (p - poly[(i + n - 1) % n]).orthogonal().normalized()
		var n2: = (poly[(i + 1) % n] - p).orthogonal().normalized()
		var nm: = (n1 + n2).normalized()
		if nm.dot(p - c) < 0.0:
			nm = - nm
		pen.pts.append(p)
		pen.cols.append(cols[i])
		pen.pts.append(p + nm * feather)
		pen.cols.append(Color(cols[i], 0.0))
	for i in n:
		var a0: = edge + i * 2
		var b0: = edge + ((i + 1) % n) * 2
		pen.idx.append_array(PackedInt32Array([a0, b0, b0 + 1, a0, b0 + 1, a0 + 1]))


static func _circle(m: Vector2, r: float, steps: = 48) -> PackedVector2Array:
	var ring: = PackedVector2Array()
	for i in steps:
		var a: = TAU * float(i) / float(steps)
		ring.append(m + Vector2(cos(a), sin(a)) * r)
	return ring


static func _flat(col: Color, n: int) -> PackedColorArray:
	var cols: = PackedColorArray()
	cols.resize(n)
	cols.fill(col)
	return cols



static func _man(pen: UnitBadge._MeshPen, m: Vector2, s: float, col: Color) -> void :
	_solid(pen, _circle(m + Vector2(0.0, -3.1 * s), 2.0 * s, 16), _flat(col, 16), 0.8)
	pen.draw_arc(m + Vector2(0.0, 4.4 * s), 4.1 * s, PI * 1.12, PI * 1.88, 10, col, 
		maxf(1.5 * s, 1.1))
