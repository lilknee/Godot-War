class_name BaseWorth
extends RefCounted


























static var on: bool = not UserArgs.args.has("--oldbaseworth")


static var deliveries: = 0


const CARD_W: = 252.0
const PAD: = 10.0
const GAP: = 18.0
const FIG_PX: = 26

const TRACK_H: = 6.0
const TRACK_SMALL: = 5.0


static var RAMP_LO: = Color(0.66, 0.61, 0.5, 0.78)
static var RAMP_HI: = Color(0.98, 0.8, 0.44, 1.0)






const HEAD_RUN: = true

static var _warmed: = false



static func warm() -> void :
	if _warmed:
		return
	_warmed = true
	Dossier.type()
	var figs: = "+-0123456789x.,~ "
	for px in [9, 10, 11, 21, FIG_PX]:
		Dossier.num_font.get_string_size(figs, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	for px in [8, 9, 10]:
		Dossier.caps_font.get_string_size("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ·,'~", HORIZONTAL_ALIGNMENT_LEFT, -1, px)





static func far_rise() -> bool:
	return SupplyNet.far_haul_on and not SupplyNet.old_haul and SkirmishBalance.list_on()






static func scale_end() -> float:
	var d: Dictionary = _scan
	if d.is_empty():
		return SupplyNet.HAUL_FAR
	return float(d.best) if bool(d.done) and float(d.best) > 1.0 else maxf(float(d.best), SupplyNet.HAUL_FAR)



static var _scan: = {}

const SCAN_M: = 50.0
const SCAN_STEP: = 10


const SCAN_NEVER: = ["OFF MAP", "RIVER", "ENEMY", "WATER", "no map", "CLIFF", "STEEP", "DEEP"]




static func scan(net: SupplyNet, team: int, budget: = SCAN_STEP) -> void :
	if net == null or not is_instance_valid(net) or net.game == null or net.game.get("arena") == null:
		return
	var key: = "%d|%d" % [net.get_instance_id(), team]
	if _scan.get("key", "") != key:
		var pts: Array = []
		var half: float = float(net.game.arena.half) - 20.0
		var n: = int(floor(half * 2.0 / SCAN_M))
		for j in n + 1:
			for i in n + 1:
				pts.append(Vector3( - half + float(i) * SCAN_M, 0.0, - half + float(j) * SCAN_M))
		_scan = {"key": key, "pts": pts, "best": 0.0, "done": false}
	if bool(_scan.done):
		return
	var pts: Array = _scan.pts
	var k: = 0
	while k < budget and not pts.is_empty():
		k += 1
		var q: Vector3 = pts.pop_back()
		var why: = net.placement_error(q, team, true)
		var never: = false
		for w: String in SCAN_NEVER:
			if why.contains(w):
				never = true
				break
		if never:
			continue
		_scan.best = maxf(float(_scan.best), float(net.rate_at(q, team, true).haul))
	if pts.is_empty():
		_scan.done = true



static func k_max() -> float:
	return maxf(SupplyNet.haul_k_at(scale_end()), 1.0)



static func ticks() -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var end: = scale_end()
	for t: float in [SupplyNet.HAUL_NEAR, SupplyNet.HAUL_FAR, SupplyNet.HAUL_TOP_AT]:
		if t < end - 1.0 and (t != SupplyNet.HAUL_TOP_AT or far_rise()):
			out.append(t)
	return out




static func _of(metres: float, load: float) -> Dictionary:
	var run_s: = SupplyNet.run_secs(metres)
	return {"metres": metres, "k": SupplyNet.haul_k_at(metres), "load": load, "run_s": run_s, 
		"per_min": load * 60.0 / maxf(run_s, 1.0), "ammo_k": SupplyNet.ammo_haul_k_at(metres)}



static func at_spot(net: SupplyNet, at: Vector3, team: int, guess: = true) -> Dictionary:
	var r: Dictionary = net.rate_at(at, team, guess)
	var out: = _of(float(r.haul), float(r.load))

	out["per_min"] = float(r.per_min)
	return out



static func of_base(net: SupplyNet, f: Fob) -> Dictionary:
	if net == null or f == null or not is_instance_valid(f):
		return _of(0.0, 0.0)
	var out: = _of(net.haul_length(f), net.delivery_value(f))
	out["k"] = net.haul_k(f)
	return out



static func earns(net: SupplyNet, f: Fob) -> bool:
	return net != null and f != null and is_instance_valid(f) and f.built and f.hp > 0.0 and not net.campaign_rules()\
	and not net.hunt_rules() and net.is_live(f) and not net.no_road(f)



static func base_rate(net: SupplyNet, f: Fob) -> float:
	if not earns(net, f):
		return 0.0
	return float(net.lorries_of(f)) * float(of_base(net, f).per_min)



static func side_rate(net: SupplyNet, team: int, force: = -1) -> float:
	if net == null:
		return 0.0
	var sum: = 0.0
	for o in net.fobs:
		if not is_instance_valid(o):
			continue
		var f: = o as Fob
		if f.team != team or (force >= 0 and int(f.force) >= 0 and int(f.force) != force):
			continue
		sum += base_rate(net, f)
	return sum


static func mult_words(k: float) -> String:
	return "x%.1f" % k



static func metres_words(m: float) -> String:
	var n: = int(snappedf(maxf(m, 0.0), 10.0))
	var s: = str(n)
	if n >= 1000:
		s = "%d,%03d" % [n / 1000, n % 1000]
	return s + " M"



static func ramp(k: float) -> Color:
	var u: = clampf((k - 1.0) / maxf(k_max() - 1.0, 0.01), 0.0, 1.0)
	return RAMP_LO.lerp(RAMP_HI, u)







static func draw_meter(c: CanvasItem, x0: float, x1: float, y: float, metres: float, k: float, dim: = false, 
		small: = false, unit: = "A DELIVERY") -> float:
	var a: = 0.38 if dim else 1.0
	var th: = TRACK_SMALL if small else TRACK_H
	var end: = scale_end()
	var w: = x1 - x0
	c.draw_rect(Rect2(x0, y - th * 0.5, w, th), Color(0.0, 0.0, 0.0, 0.28 * a))
	c.draw_rect(Rect2(x0, y - th * 0.5, w, th), Color(1.0, 1.0, 1.0, 0.12 * a))
	var u: = clampf(metres / maxf(end, 1.0), 0.0, 1.0)
	var xf: = x0 + w * u
	if xf > x0 + 0.5:
		var lo: = Color(RAMP_LO, RAMP_LO.a * a)
		var hi: = ramp(k)
		hi.a *= a
		c.draw_polygon(PackedVector2Array([Vector2(x0, y - th * 0.5), Vector2(xf, y - th * 0.5), 
			Vector2(xf, y + th * 0.5), Vector2(x0, y + th * 0.5)]), PackedColorArray([lo, hi, hi, lo]))
	var tick_h: = 4.0 if small else 5.0
	for t in ticks():
		var tx: = roundf(x0 + w * clampf(t / maxf(end, 1.0), 0.0, 1.0)) - 0.5
		var lit: = t <= metres
		c.draw_line(Vector2(tx, y - tick_h), Vector2(tx, y + tick_h), 
			Color(1.0, 1.0, 1.0, (0.55 if lit else 0.32) * a), 1.0)

	var px: = 9 if small else 10
	var words: = mult_words(k)

	var upx: = 7 if small else 8
	var uw: = Dossier.width(Dossier.caps_font, unit, upx) + 4.0 if unit != "" else 0.0
	var cw: = Dossier.width(Dossier.num_font, words, px) + uw + (9.0 if small else 11.0)
	var ch: = 13.0 if small else 15.0
	var cx: = clampf(xf, x0 + cw * 0.5, x1 - cw * 0.5)
	var chip: = Rect2(roundf(cx - cw * 0.5), roundf(y - ch * 0.5), roundf(cw), ch)
	var far: = k > 1.04
	if not dim:
		HudLook.tile(c, chip, HudLook.ON if far else HudLook.PLAIN)
	else:
		HudLook.tile(c, chip, HudLook.QUIET)
	var ink: Color = (Dossier.GOLD_HI if far else Dossier.INK)
	var tx: = chip.position.x + (cw - Dossier.width(Dossier.num_font, words, px) - uw) * 0.5
	var ty: = chip.position.y + ch * 0.5 + float(px) * 0.36
	tx += Dossier.words(c, Dossier.num_font, Vector2(tx, ty), words, px, Color(ink, 0.96 * a))
	if unit != "":
		Dossier.words(c, Dossier.caps_font, Vector2(tx + 4.0, ty - 0.5), unit, upx, Color(Dossier.DIM, 0.96 * a))
	return chip.position.x + cw * 0.5





static func card_of(cmd: Node) -> Card:
	if cmd == null or not is_instance_valid(cmd):
		return null
	var c = cmd.get_meta(&"base_worth_card") if cmd.has_meta(&"base_worth_card") else null
	if c != null and is_instance_valid(c):
		return c as Card
	var ov = cmd.get("_ui_overlay")
	if ov == null or not is_instance_valid(ov) or (ov as Node).get_parent() == null:
		return null
	var card: = Card.new()
	card.cmd = cmd
	(ov as Node).get_parent().add_child(card)
	cmd.set_meta(&"base_worth_card", card)
	return card






static func ghost(cmd: Node, lo: Vector2, hi: Vector2, why: String, words: String, fig: Dictionary) -> void :
	var card: = card_of(cmd)
	if card == null:
		return
	card.put(lo, hi, why, words, fig)


class Card:
	extends Control

	var cmd: Node = null
	var why: = ""
	var words: = ""
	var fig: = {}
	var _seen: = -10
	var _taken: Array[Rect2] = []
	var _taken_at: = -100000
	var _sig: Array = []

	func _ready() -> void :
		name = "BaseWorthCard"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		set_process(false)
		BaseWorth.warm()


	func put(lo: Vector2, hi: Vector2, refusal: String, mode_words: String, figures: Dictionary) -> void :
		_seen = Engine.get_process_frames()

		if cmd != null and is_instance_valid(cmd) and cmd.get("game") != null and cmd.game.get("supply") != null:
			BaseWorth.scan(cmd.game.supply, int(cmd.get("team")))
		why = refusal
		words = mode_words
		fig = figures
		var sz: = _measure()
		if size != sz:
			ScreenFit.resize(self, sz)
		_place(lo, hi, sz)
		if not visible:
			visible = true
			set_process(true)
		var sig: = [why, words, roundi(float(fig.get("per_min", 0.0))), roundi(float(fig.get("metres", 0.0))), 
			snappedf(float(fig.get("k", 1.0)), 0.01), roundi(float(fig.get("load", 0.0))), roundi(float(fig.get("run_s", 0.0))), 
			snappedf(float(fig.get("ammo_k", 1.0)), 0.01)]
		if sig != _sig:
			_sig = sig
			queue_redraw()

	func _process(_delta: float) -> void :
		if Engine.get_process_frames() - _seen > 2:
			visible = false
			set_process(false)


	func _measure() -> Vector2:
		if fig.is_empty():
			var s: = why if why != "" else words
			return Vector2(ceilf(Dossier.width(Dossier.caps_font, s, 10) + BaseWorth.PAD * 2.0 + 8.0), 34.0)
		return Vector2(BaseWorth.CARD_W, (125.0 if BaseWorth.HEAD_RUN else 110.0) if why == "" else 72.0)


	func _place(lo: Vector2, hi: Vector2, sz: Vector2) -> void :
		var view: = get_viewport_rect()
		var keep: = HudLook.EDGE
		var mid_y: = (lo.y + hi.y) * 0.5
		var p: = Vector2(hi.x + BaseWorth.GAP, mid_y - sz.y * 0.5)
		if p.x + sz.x > view.end.x - keep:
			p.x = lo.x - BaseWorth.GAP - sz.x
		p.x = clampf(p.x, view.position.x + keep, maxf(view.end.x - sz.x - keep, keep))
		p.y = clampf(p.y, view.position.y + keep, maxf(view.end.y - sz.y - keep, keep))
		var now: = Time.get_ticks_msec()
		if now - _taken_at > 250 or now < _taken_at:
			_taken_at = now
			_taken = BaseWorth.taken_rects(cmd, self)
		if not _taken.is_empty():
			p = ScreenFit.clear_of(Rect2(p, sz), _taken, view, 8.0, keep)
		position = p.round()


	func lines() -> Dictionary:
		if fig.is_empty():
			return {"words": why if why != "" else words}
		if BaseWorth.HEAD_RUN:
			return {"head": "+%d" % roundi(float(fig.load)), "mult": BaseWorth.mult_words(float(fig.k)), 
				"road": "ROAD ~" + BaseWorth.metres_words(float(fig.metres)), "top": "SUPPLY A DELIVERY", "under": "", 
				"minute": "+%d A MINUTE A LORRY" % roundi(float(fig.per_min)), 
				"line": "ROUND TRIP %d S  ·  AMMO %s" % [roundi(float(fig.run_s)), BaseWorth.mult_words(float(fig.ammo_k))], 
				"why": why}
		return {"head": "+%d" % roundi(float(fig.per_min)), "mult": BaseWorth.mult_words(float(fig.k)), 
			"road": "ROAD ~" + BaseWorth.metres_words(float(fig.metres)), "top": "SUPPLY A MINUTE", "under": "A LORRY", 
			"line": "%d A RUN  ·  RUN %d S  ·  AMMO %s" % [roundi(float(fig.load)), roundi(float(fig.run_s)), 
				BaseWorth.mult_words(float(fig.ammo_k))], "why": why}

	func _draw() -> void :
		var r: = Rect2(Vector2.ZERO, size)
		var say: = lines()
		Dossier.glass(self, r)
		var pad: = BaseWorth.PAD
		var x0: = pad + 2.0
		var x1: = size.x - pad - 2.0
		if fig.is_empty():
			var s: = why if why != "" else words
			var ink: Color = Dossier.DIM if why == "" else BaseWorth.refusal_ink(why)
			Dossier.words(self, Dossier.caps_font, Vector2(roundf((size.x - Dossier.width(Dossier.caps_font, s, 10)) * 0.5), 
				roundf(size.y * 0.5 + 3.6)), s, 10, ink)
			return
		var base_y: = pad + 24.0
		if why != "":

			base_y = pad + 14.0
			Dossier.words(self, Dossier.caps_font, Vector2(x0, base_y), 
				Dossier.fit(Dossier.caps_font, why, 10, x1 - x0), 10, BaseWorth.refusal_ink(why))
		else:
			var head: String = say.head
			var nw: = Dossier.words(self, Dossier.num_font, Vector2(x0 - 1.0, base_y), head, BaseWorth.FIG_PX, Dossier.INK)
			var wx: = x0 + nw + 9.0
			if String(say.under) == "":
				Dossier.words(self, Dossier.caps_font, Vector2(wx, base_y - 5.0), String(say.top), 9, Dossier.DIM)
			else:
				Dossier.words(self, Dossier.caps_font, Vector2(wx, base_y - 11.0), String(say.top), 9, Dossier.DIM)
				Dossier.words(self, Dossier.caps_font, Vector2(wx, base_y), String(say.under), 9, Dossier.MUTE)
		var bar_y: = base_y + 21.0
		var cx: = BaseWorth.draw_meter(self, x0, x1, bar_y, float(fig.metres), float(fig.k), why != "")
		var road: String = say.road
		var rw: = Dossier.width(Dossier.caps_font, road, 8)
		var rx: = clampf(cx - rw * 0.5, x0, x1 - rw)
		Dossier.words(self, Dossier.caps_font, Vector2(roundf(rx), bar_y + 20.0), road, 8, 
			Color(Dossier.MUTE, 0.5) if why != "" else Dossier.MUTE)
		if why != "":
			return
		HudLook.hair(self, pad, size.x - pad, bar_y + 29.5, 0.12)


		var ly: = bar_y + 45.0
		if say.has("minute"):
			Dossier.words(self, Dossier.caps_font, Vector2(x0, ly), String(say.minute), 9, Dossier.INK)
			ly += 15.0
		Dossier.words(self, Dossier.caps_font, Vector2(x0, ly), String(say.line), 9, Dossier.DIM)






static var everything: bool = not UserArgs.args.has("--oldworthlist")


static func taken_rects(cmd: Node, skip: Node = null) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if cmd == null or not is_instance_valid(cmd):
		return out





	if everything and skip != null and is_instance_valid(skip) and skip.is_inside_tree():
		var vr: = skip.get_viewport().get_visible_rect()
		out = ScreenFit.standing(skip.get_tree().root, Rect2(Vector2.ZERO, vr.size), skip)
	if cmd.has_method(&"panel_rects"):
		out.append_array(cmd.panel_rects(true))
	var sb = cmd.get("_rts_sidebar")
	if sb != null and is_instance_valid(sb) and bool(sb.get("visible")):
		for key in [&"_panel", &"_column", &"_bay"]:
			var c = sb.get(key)
			if c is Control and is_instance_valid(c) and (c as Control).is_visible_in_tree():
				var r: = (c as Control).get_global_rect()
				if r.has_area():
					out.append(r)
		var col = sb.get(&"_column")
		if col is Control and is_instance_valid(col):
			for ch in (col as Control).get_children():
				if ch is Control and (ch as Control).is_visible_in_tree():
					var r: = (ch as Control).get_global_rect()
					if r.has_area():
						out.append(r)
	for chip in TopRow.showing():
		var r: = (chip as Control).get_global_rect()
		if r.has_area():
			out.append(r)


	var g = cmd.get("game")
	var hud = g.get("hud") if g != null and is_instance_valid(g) else null
	if hud != null and is_instance_valid(hud):
		var tb = hud.get("_town")
		if tb is Control and is_instance_valid(tb) and (tb as Control).is_visible_in_tree():
			var r: = (tb as Control).get_global_rect()
			if r.has_area():
				out.append(r)
	return out



static func refusal_ink(why: String) -> Color:
	return Dossier.BAD if why.contains("ENEMY") else Dossier.WARN





class Meter:
	extends Control

	var metres: = 0.0
	var k: = 1.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0.0, 30.0)

	func show_road(m: float, kk: float) -> void :
		if absf(m - metres) < 5.0 and absf(kk - k) < 0.005:
			return
		metres = m
		k = kk
		queue_redraw()

	func _draw() -> void :
		var cx: = BaseWorth.draw_meter(self, 1.0, size.x - 1.0, 9.0, metres, k, false, true)
		var road: = "ROAD " + BaseWorth.metres_words(metres)
		var rw: = Dossier.width(Dossier.caps_font, road, 8)
		Dossier.words(self, Dossier.caps_font, Vector2(roundf(clampf(cx - rw * 0.5, 0.0, size.x - rw)), 27.0), road, 8, 
			Dossier.MUTE)
