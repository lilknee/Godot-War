class_name BaseComing
extends RefCounted


























static var on: bool = not UserArgs.args.has("--oldlorrycoming")


static var _book: = {}

static var _guess: = {}

static var _net_id: = 0

static var _fresh: = {}
const FRESH_MS: = 100

const MOST: = 3

const DIAL_H: = 24.0



static func attach(net: SupplyNet) -> void :
	if net == null or not is_instance_valid(net):
		return
	var id: = net.get_instance_id()
	if id == _net_id:
		return
	_net_id = id
	_book.clear()
	_guess.clear()
	_fresh.clear()
	if _ear == null:
		_ear = _Ear.new()
	if not net.delivered.is_connected(_ear.heard):
		net.delivered.connect(_ear.heard)



static var _ear: _Ear = null


class _Ear:
	extends RefCounted

	func heard(f, amount: float) -> void :
		BaseComing._on_delivered(f, amount)





static func pace() -> float:
	return maxf(float(Vehicle.TOP_SPEED[Vehicle.Kind.TRUCK]) * SupplyNet.HAUL_PACE, 0.5)



static func stagger(slot: int) -> float:
	return RtsSettings.i().delivery_interval * 0.5 * float(slot)



static func estimate(net: SupplyNet, f: Fob, slot: int) -> float:
	return stagger(slot) + net.haul_length(f) / pace()


static func _on_delivered(f, _amount: float) -> void :
	if f == null or not is_instance_valid(f):
		return
	var n = (f as Fob).net
	if n == null or not is_instance_valid(n) or not (n is SupplyNet):
		return
	var net: = n as SupplyNet
	var book: = _sync(net, f)
	for e: Array in book:
		var run: Dictionary = e[0]
		if int(run.get("state", -1)) == SupplyNet.Run.UNLOADING and float(run.get("t", 1.0)) <= 0.0:
			e[1] = true
	_fresh.erase(f.get_instance_id())



static func _sync(net: SupplyNet, f: Fob) -> Array:
	var id: = f.get_instance_id()
	var runs: Array = net._runs.get(id, [])
	var old: Array = _book.get(id, [])
	var book: Array = []
	for run in runs:
		var e: Array = []
		for o: Array in old:
			if is_same(o[0], run):
				e = o
				break
		if e.is_empty():
			e = [run, false, -1.0]
		if int((run as Dictionary).get("state", -1)) == SupplyNet.Run.RETURNING:
			e[1] = true
		book.append(e)
	_book[id] = book
	return book



static func _left(net: SupplyNet, f: Fob, run: Dictionary) -> float:
	var road: = net.haul_length(f)
	var st: = int(run.get("state", -1))
	if st == SupplyNet.Run.WAITING:
		return maxf(float(run.get("t", 0.0)), 0.0) + road / pace()
	if st == SupplyNet.Run.INBOUND:
		var t = run.get("truck")
		if t != null and is_instance_valid(t):
			return _route_left(t as Vehicle, road) / pace()
		return road / pace()
	return 0.0



static func _route_left(v: Vehicle, fallback: float) -> float:
	var route: PackedVector3Array = v._route
	var leg: int = v._leg
	if route.is_empty() or leg >= route.size():
		return fallback
	var p: = Vector3(v.global_position.x, 0.0, v.global_position.z)
	var d: = p.distance_to(route[maxi(leg, 0)])
	for i in range(maxi(leg, 0) + 1, route.size()):
		d += route[i - 1].distance_to(route[i])
	return d



static func _coming(net: SupplyNet, f: Fob) -> Array:
	var out: Array = []
	if Net.puppet():
		var id: = f.get_instance_id()

		var n: = net.lorries_of(f) if f.built else 0
		var now: = Time.get_ticks_msec()
		var g: Dictionary = _guess.get(id, {})
		if g.is_empty():

			g = {"n": n, "clocks": []}
			_guess[id] = g
		var clocks: Array = g.clocks
		if n > int(g.n):
			for slot in range(int(g.n), n):
				clocks.append([now, estimate(net, f, slot)])
		elif n < int(g.n):
			while clocks.size() > n:
				clocks.pop_back()
		g.n = n
		for i in range(clocks.size() - 1, -1, -1):
			var gone: = float(now - int(clocks[i][0])) * 0.001
			var total: = float(clocks[i][1])
			if gone >= total:
				clocks.remove_at(i)
				continue
			out.append([clampf(gone / maxf(total, 0.1), 0.0, 1.0), total - gone, total])
	elif f.built:
		var alive: = 0
		for e: Array in _sync(net, f):
			var run: Dictionary = e[0]
			var st: = int(run.get("state", -1))
			if st != SupplyNet.Run.LOST:
				alive += 1
			if bool(e[1]) or not (st == SupplyNet.Run.WAITING or st == SupplyNet.Run.INBOUND):
				continue
			var left: = _left(net, f, run)
			if float(e[2]) < left:
				e[2] = left
			out.append([clampf(1.0 - left / maxf(float(e[2]), 0.1), 0.0, 1.0), left, float(e[2])])


		for slot in range(alive, net.lorries_of(f)):
			var est: = estimate(net, f, slot)
			out.append([0.0, est, est])
	out.sort_custom( func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
	return out



static func training(f: Fob) -> Array:
	var out: Array = []
	if f == null or not is_instance_valid(f):
		return out
	if f.ammo_train_t >= 0.0:
		out.append(["AMMO TRUCK", f.ammo_train_progress(), f.ammo_train_left(), f.ammo_train_cycle()])
	if f.digger_train_t >= 0.0:
		var c: = f.ammo_train_cycle()
		out.append(["DIGGER", clampf(f.digger_train_t / maxf(c, 0.1), 0.0, 1.0), maxf(c - f.digger_train_t, 0.0), c])
	return out




static func state_of(net: SupplyNet, f: Fob) -> Dictionary:
	if net == null or f == null or not is_instance_valid(f):
		return {"slots": [], "coming": [], "dials": []}
	attach(net)
	var id: = f.get_instance_id()
	var now: = Time.get_ticks_msec()
	var c: Array = _fresh.get(id, [])
	if c.size() == 2 and now - int(c[0]) < FRESH_MS and now >= int(c[0]):
		return c[1]
	var coming: = _coming(net, f)
	var n: = net.lorries_of(f) if f.built else 0
	var room: = 1 + SupplyNet.extra_lorries()
	var slots: Array = []
	var road: = maxi(n - coming.size(), 0)
	for i in room:
		if i < road:
			slots.append([&"road", 1.0, 0.0])
		elif i < road + coming.size() and i < n:
			var k: Array = coming[i - road]
			slots.append([&"coming", float(k[0]), float(k[1])])
		else:
			slots.append([&"empty", 0.0, 0.0])
	var dials: Array = []
	for k: Array in coming:
		if dials.size() < MOST:
			dials.append(["LORRY", float(k[0]), float(k[1])])
	for t: Array in training(f):
		if dials.size() < MOST:
			dials.append([String(t[0]), float(t[1]), float(t[2])])
	var out: = {"slots": slots, "coming": coming, "dials": dials}
	_fresh[id] = [now, out]
	return out



static func secs_words(s: float) -> String:
	return "%d S" % int(ceil(maxf(s, 0.0)))



static func card_base(cmd: Node) -> Fob:
	if cmd == null or not is_instance_valid(cmd):
		return null
	var held = cmd.get("selected_fob")
	if held != null and is_instance_valid(held) and int(held.team) == int(cmd.get("team")):
		return held as Fob
	var plate = cmd.get("_hover_plate")
	if plate != null and is_instance_valid(plate):
		var t = plate.get("_target")
		if t != null and is_instance_valid(t) and t is Fob and int(t.team) == int(cmd.get("team")):
			return t as Fob
	return null



static func card_into(net: SupplyNet, f: Fob, out: Dictionary) -> void :
	if f == null or not is_instance_valid(f):
		return
	var coming: Array = state_of(net, f).coming
	if coming.is_empty():
		return
	var k: Array = coming[0]
	out.count = coming.size()
	out.front = true
	out.progress = float(k[0])
	var live: = net.is_live(f)
	out.running = live
	out.seconds = int(ceil(float(k[1])))
	out["rate"] = 1.0 / maxf(float(k[2]), 0.1) if live else 0.0




static var _chip: StyleBoxFlat = null





static func draw_dials(c: CanvasItem, mid_x: float, foot_y: float, dials: Array, alpha: float, s: float) -> void :
	if dials.is_empty() or alpha <= 0.004:
		return
	Dossier.type()



	s = 1.0
	var h: = DIAL_H
	var rr: = 7.5
	var wpx: = 10
	var npx: = 12
	var pad: = 8.0
	var widths: Array = []
	var total: = 0.0
	for d: Array in dials:
		var w: = pad + rr * 2.0 + 5.0 * s + Dossier.width(Dossier.caps_font, String(d[0]), wpx) + 5.0 * s\
		+ Dossier.width(Dossier.num_font, secs_words(float(d[2])), npx) + pad + 1.0
		widths.append(roundf(w))
		total += roundf(w)
	total += 4.0 * s * float(dials.size() - 1)
	var x: = roundf(mid_x - total * 0.5)
	var y: = roundf(foot_y - h - 3.0 * s)
	if _chip == null:
		_chip = StyleBoxFlat.new()
		_chip.set_corner_radius_all(HudLook.R_TILE)
		_chip.corner_detail = 4
		_chip.shadow_size = 4
		_chip.shadow_offset = Vector2(0.0, 1.5)
	for i in dials.size():
		var d: Array = dials[i]
		var w: float = widths[i]
		var r: = Rect2(x, y, w, h)
		_chip.bg_color = Color(HudLook.SMOKE, 0.66 * alpha)
		_chip.shadow_color = Color(0.0, 0.0, 0.0, 0.16 * alpha)
		c.draw_style_box(_chip, r)
		HudLook.rim(c, r, alpha * 0.8)
		var m: = Vector2(x + pad + rr, y + h * 0.5)
		c.draw_arc(m, rr, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.18 * alpha), maxf(1.6 * s, 1.2), true)
		var fr: = clampf(float(d[1]), 0.0, 1.0)
		if fr > 0.005:
			var a0: = - PI * 0.5
			c.draw_arc(m, rr, a0, a0 + TAU * fr, maxi(4, ceili(24.0 * fr)), Color(HudLook.GOLD, 0.95 * alpha), 
				maxf(1.9 * s, 1.4), true)
		var tx: = x + pad + rr * 2.0 + 5.0 * s
		var base: = roundf(y + h * 0.5 + float(npx) * 0.36)
		tx += Dossier.words(c, Dossier.caps_font, Vector2(roundf(tx), base - 0.5), String(d[0]), wpx, 
			Color(Dossier.DIM, alpha)) + 5.0 * s
		Dossier.words(c, Dossier.num_font, Vector2(roundf(tx), base), secs_words(float(d[2])), npx, Color(Dossier.INK, alpha))
		x += w + 4.0 * s




static func dial_top(cam: Camera3D, net: SupplyNet, f: Fob) -> float:
	if cam == null or f == null or not is_instance_valid(f) or (state_of(net, f).dials as Array).is_empty():
		return INF
	var at: = f.readout_point()
	if cam.is_position_behind(at):
		return INF
	var s: = lerpf(1.0, UnitBadge.scale_for_zoom(cam.size), SiteTags.SHRINK)
	s = float(roundi(clampf(s, UnitBadge.MIN_SCALE, 1.0) / SiteTags.SCALE_STEP)) * SiteTags.SCALE_STEP
	var pill_top: = cam.unproject_position(at).y - roundf(SiteTags.TAB_H * s * 0.9) * 0.5
	return pill_top - 6.0 - 3.0 - DIAL_H



class Pips:
	extends Control

	var slots: Array = []

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(52.0, 12.0)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func show_slots(s: Array) -> void :
		var sig: = []
		for k: Array in s:
			sig.append([k[0], snappedf(float(k[1]), 0.02)])
		var was: = []
		for k: Array in slots:
			was.append([k[0], snappedf(float(k[1]), 0.02)])
		slots = s
		custom_minimum_size.x = 16.0 * float(maxi(s.size(), 1)) + 2.0
		if sig != was:
			queue_redraw()

	func _draw() -> void :
		var r: = 4.6
		for i in slots.size():
			var k: Array = slots[i]
			var m: = Vector2(8.0 + 16.0 * float(i), size.y * 0.5)
			match StringName(k[0]):
				&"road":
					draw_circle(m, r, Color(Dossier.INK, 0.92), true, -1.0, true)
				&"coming":
					draw_arc(m, r, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.3), 1.4, true)
					draw_circle(m, 1.7, Color(HudLook.GOLD, 0.95), true, -1.0, true)
					var fr: = clampf(float(k[1]), 0.0, 1.0)
					if fr > 0.005:
						draw_arc(m, r, - PI * 0.5, - PI * 0.5 + TAU * fr, maxi(4, ceili(24.0 * fr)), 
							Color(HudLook.GOLD, 0.98), 1.8, true)
				_:
					draw_arc(m, r, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.22), 1.1, true)



class Bar:
	extends Control

	var frac: = -1.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func show_frac(f: float) -> void :
		if absf(f - frac) < 0.002:
			return
		frac = f
		queue_redraw()

	func _draw() -> void :
		if frac < 0.0:
			return
		var x0: = 8.0
		var x1: = size.x - 2.0
		var y: = size.y - 2.0
		draw_rect(Rect2(x0, y - 1.0, x1 - x0, 2.0), Color(1.0, 1.0, 1.0, 0.1))
		draw_rect(Rect2(x0, y - 1.0, (x1 - x0) * clampf(frac, 0.0, 1.0), 2.0), Color(HudLook.GOLD, 0.92))
