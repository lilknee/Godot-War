extends Control

































const STATS: = preload("res://scripts/ui/unit_stats.gd")

signal closed

const W: = 18.0 + 280.0 + 22.0 + 280.0 + 18.0
const PAD: = 18.0

const CELL_H: = 66.0
const MAN_H: = 46.0
const DOTS: = 40
const ARRIVE: = 0.22
const RISE: = 6.0

const PROMOTE: = 1.4

var vm: = {}
var _id: = -1
var _grade: = -1
var _age: = 1.0
var _promo: = -1.0
var _flash: = {}
var _close: = Rect2()
var _hover: = false
var _h: = 0.0
static var _scatter: PackedVector2Array = PackedVector2Array()




var parts: Array = []


func _part(r: Rect2, key: String) -> void :
	parts.append([r, key])


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(W, 200.0)
	size = custom_minimum_size




static func _rounds() -> PackedVector2Array:
	if _scatter.is_empty():
		var rng: = RandomNumberGenerator.new()
		rng.seed = 1592639710
		for i in DOTS:
			var u1: = maxf(rng.randf(), 1e-06)
			var u2: = rng.randf()
			var r: = sqrt(-2.0 * log(u1))
			_scatter.append(Vector2(r * cos(TAU * u2), r * sin(TAU * u2)))
	return _scatter



func show_stats(v: Dictionary) -> void :
	var id: = int(v.get("id", -1))
	var g: = int(v.get("grade", 0))
	if id != _id:
		_id = id
		_grade = g
		_age = 0.0
		_promo = -1.0
		_flash.clear()
	elif g > _grade:
		_flash = _changed(vm, v)
		_promo = 0.0
		_grade = g
	vm = v
	_h = _measure()
	custom_minimum_size = Vector2(W, _h)
	size = custom_minimum_size
	queue_redraw()


func moving() -> bool:
	return _age < ARRIVE or (_promo >= 0.0 and _promo < PROMOTE)


func step(delta: float) -> void :
	if not visible:
		return
	var was: = moving()
	if _age < ARRIVE:
		_age += delta
	modulate.a = clampf(_age / ARRIVE, 0.0, 1.0)
	if _promo >= 0.0 and _promo < PROMOTE:
		_promo += delta
	if was or moving():
		queue_redraw()


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var on: = _close.has_point((e as InputEventMouseMotion).position - Vector2(0.0, _lift()))
		if on != _hover:
			_hover = on
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT\
		and _close.has_point((e as InputEventMouseButton).position - Vector2(0.0, _lift())):
			closed.emit()
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and _hover:
		_hover = false
		queue_redraw()


func _lift() -> float:
	return RISE * (1.0 - clampf(_age / ARRIVE, 0.0, 1.0))



static func _changed(a: Dictionary, b: Dictionary) -> Dictionary:
	var out: = {}
	if a.is_empty():
		return out
	var pairs: = [["reload", "weapon", "reload"], ["shake", "nerve", "shake"], 
		["reaction", "nerve", "reaction"], ["jam", "nerve", "jam_in"], ["ears", "nerve", "ears"], 
		["sight", "weapon", "sight"]]
	for p in pairs:
		var sa = (a.get(p[1], {}) as Dictionary).get(p[2])
		var sb = (b.get(p[1], {}) as Dictionary).get(p[2])
		if sa != sb:
			out[p[0]] = true
	for k in ["fresh", "settled", "crouched", "prone", "mounted", "trench"]:
		var ha = ((a.get("cone", {}) as Dictionary).get("hit", {}) as Dictionary).get(k)
		var hb = ((b.get("cone", {}) as Dictionary).get("hit", {}) as Dictionary).get(k)
		if ha != hb:
			out["hit_" + k] = true
	return out






const COL: = 280.0
const GAP: = 22.0
const KICK_Y: = 24.0
const FIG_ROW: = 45.0
const SECTION: = 24.0
const NOTE: = 15.0
const KIT_ROW: = 32.0


func _left_x() -> float:
	return PAD


func _right_x() -> float:
	return PAD + COL + GAP


func _measure() -> float:
	if vm.is_empty():
		return 120.0
	if bool(vm.get("hull", false)):
		return _measure_hull()
	var top: = KICK_Y + 18.0
	var left: = top + FIG_ROW + SECTION + 4.0 + CELL_H + 34.0 + NOTE * float(_cone_notes().size())
	var kit: Array = vm.get("kit", [])
	if not kit.is_empty():
		left += SECTION + KIT_ROW * float(kit.size())
	var right: = top + SECTION + FIG_ROW + NOTE * float(_body_notes().size())
	right += SECTION + FIG_ROW
	right += SECTION + 48.0 + 18.0 * float(_rank_rows().size()) + NOTE
	return roundf(maxf(left, right) + PAD * 0.6)




func _draw() -> void :
	parts.clear()
	if vm.is_empty():
		return
	Dossier.type()
	draw_set_transform(Vector2(0.0, _lift()))
	Dossier.glass(self, Rect2(Vector2.ZERO, Vector2(W, _h)))
	_sweep()
	if bool(vm.get("hull", false)):
		_draw_hull()
		return
	var lx: = _left_x()
	var rx: = _right_x()
	var y: = KICK_Y


	var kind: = int(vm.get("kind", 0))
	UnitBadge._glyph(self, Vector2(lx + 5.0, y - 3.5), 4.6, kind, false, Color(Dossier.DIM, 0.9))
	var kx: = lx + 17.0
	kx += Dossier.words(self, Dossier.caps_font, Vector2(kx, y), String(vm.get("word", "")), 9, 
		Dossier.MUTE)
	if bool(vm.get("irregular", false)):
		draw_line(Vector2(kx + 7.5, y - 8.0), Vector2(kx + 7.5, y + 1.0), Color(1, 1, 1, 0.18), 1.0)
		Dossier.words(self, Dossier.caps_font, Vector2(kx + 15.0, y), "IRREGULAR", 9, Dossier.FAINT)
	_draw_close(Vector2(W - PAD - 4.0, y - 3.5))
	var top: = y + 18.0
	var g: = int(vm.get("grade", 0))
	var ranked: = g > 0
	var lad: Dictionary = vm.get("ladder", {})


	y = top
	var wp: Dictionary = vm.get("weapon", {})
	var figs: Array = [
		[_n(float(wp.get("damage", 0.0))), "DAMAGE", ""], 
		[str(int(wp.get("hits", 0))), "TO DOWN", ""], 
		[str(int(round(float(wp.get("rpm", 0.0))))), "RPM", ""], 
		["%d" % int(wp.get("rounds", 0)), "ROUNDS", ""], 
		["%.1f s" % float(wp.get("reload", 0.0)), "RELOAD", "reload" if ranked else ""], 
	]
	y = _figures(figs, lx, lx + COL, y + 20.0) + 6.0
	var cone: Dictionary = vm.get("cone", {})
	y = _section(lx, y, "WHERE HIS ROUNDS LAND", "A MAN AT %d M" % int(STATS.AT))
	y = _targets(cone, lx, lx + COL, y + 4.0, ranked)
	for line in _cone_notes():
		_note(lx, y, line)
		y += NOTE
	var kit: Array = vm.get("kit", [])
	if not kit.is_empty():
		y = _section(lx, y, "HIS KIT", "")
		for k in kit:
			var kd: Dictionary = k
			var b: = y + 13.0
			var x: = lx
			_part(Rect2(lx, y, COL, KIT_ROW), "kit:" + String(kd.get("word", "")))
			var fig: = String(kd.get("n", ""))
			if fig != "":
				x += Dossier.words(self, Dossier.num_font, Vector2(x, b + 1.0), fig, 14, Dossier.INK) + 6.0
			Dossier.words(self, Dossier.caps_font, Vector2(x, b), String(kd.get("word", "")), 9, 
				Dossier.DIM)
			_note(lx, b + 2.0, String(kd.get("note", "")), false)
			y += KIT_ROW


	y = top
	var bd: Dictionary = vm.get("body", {})
	y = _section(rx, y - 6.0, "HIS BODY", "")
	var down_now: = float(bd.get("down_now", -1.0))
	var bfigs: Array = [
		["%d" % int(bd.get("hp", 100)), "HP", ""], 
		["%d" % int(bd.get("limp", 55)), "LIMPS AT", ""], 
		["%d s" % int(round(float(bd.get("bleed", 0.0)))), "BLEEDS OUT", ""], 
		["%d" % int(round(float(bd.get("revive", 0.0)))), "BACK UP AT", ""], 
	]
	if down_now >= 0.0:
		bfigs[2] = ["%d s" % int(ceil(down_now)), "LEFT TO LIVE", "bad"]
	y = _figures(bfigs, rx, rx + COL, y + 20.0)
	for line in _body_notes():
		_note(rx, y, line)
		y += NOTE
	var nv: Dictionary = vm.get("nerve", {})
	y = _section(rx, y, "HIS NERVE", "")
	var jam_in: = int(nv.get("jam_in", 0))
	var nfigs: Array = [
		["%.1f s" % float(nv.get("shake", 0.0)), "SHAKES OFF", "shake" if ranked else ""], 
		["%.2f s" % float(nv.get("reaction", 0.0)), "REACTS", "reaction" if ranked else ""], 
		["NEVER" if jam_in <= 0 else "1/%d" % jam_in, "JAMS", "jam" if ranked and jam_in > 0 else ""], 
		["±%.1f m" % float(nv.get("ears", 0.0)), "EARS", "ears" if ranked else ""], 
	]
	y = _figures(nfigs, rx, rx + COL, y + 20.0)
	y = _section(rx, y, "HIS RANK", "")
	_rank(lad, g, rx, rx + COL, y)
	if not lad.is_empty():
		_part(Rect2(rx, y, COL, 30.0), "rank:ladder")




const TAKES_ROW: = 17.0


func _measure_hull() -> float:
	var top: = KICK_Y + 18.0
	var guns: Array = vm.get("guns", [])
	var left: = top + (SECTION + KIT_ROW * float(guns.size()) if not guns.is_empty() else 0.0)
	left += SECTION + 14.0 + TAKES_ROW * float((vm.get("takes", []) as Array).size()) + NOTE
	var right: = top + SECTION + FIG_ROW + NOTE * 2.0
	right += SECTION + 48.0 + (18.0 * 3.0 if bool(vm.get("has_gun", false)) else 0.0) + NOTE
	return roundf(maxf(left, right) + PAD * 0.6)




func _draw_hull() -> void :
	var lx: = _left_x()
	var rx: = _right_x()
	var y: = KICK_Y
	UnitBadge._glyph(self, Vector2(lx + 5.0, y - 3.5), 4.6, int(vm.get("role", 0)), true, 
		Color(Dossier.DIM, 0.9))
	Dossier.words(self, Dossier.caps_font, Vector2(lx + 17.0, y), String(vm.get("word", "")), 9, Dossier.MUTE)
	_draw_close(Vector2(W - PAD - 4.0, y - 3.5))
	var top: = y + 18.0
	var g: = int(vm.get("grade", 0))

	y = top
	var guns: Array = vm.get("guns", [])
	if not guns.is_empty():
		y = _section(lx, y - 6.0, "ITS GUNS", "")
		for k in guns:
			var kd: Dictionary = k
			var b: = y + 13.0
			var x: = lx
			var gold: = g > 0 and String(kd.get("key", "")) != ""
			_part(Rect2(lx, y, COL, KIT_ROW), "gun:" + String(kd.get("word", "")))
			x += Dossier.words(self, Dossier.num_font, Vector2(x, b + 1.0), String(kd.get("n", "")), 14, 
				_glow(String(kd.get("key", "")), Dossier.GOLD_HI) if gold else Dossier.INK) + 6.0
			Dossier.words(self, Dossier.caps_font, Vector2(x, b), String(kd.get("word", "")), 9, Dossier.DIM)
			_note(lx, b + 2.0, String(kd.get("note", "")), false)
			y += KIT_ROW
	y = _section(lx, y, "WHAT IT TAKES", "FRONT   FLANK   REAR")
	var cols: = [lx + COL - 104.0, lx + COL - 58.0, lx + COL - 12.0]
	for row in vm.get("takes", []):
		var r: Array = row
		var b: = y + 12.0
		_part(Rect2(lx, y, COL, TAKES_ROW), "takes:" + String(r[0]))
		Dossier.words(self, Dossier.caps_font, Vector2(lx, b), String(r[0]), 8, Dossier.FAINT)
		for i in 3:
			var t: = str(int(r[i + 1]))
			Dossier.words(self, Dossier.time_font, Vector2(float(cols[i]) - Dossier.width(Dossier.time_font, t, 11) * 0.5, 
				b + 0.5), t, 11, Dossier.INK)
		y += TAKES_ROW
	_note(lx, y, "A Spike missile kills it %d%% of the time, from any side" % int(round(float(vm.get("spike", 0.95)) * 100.0)))

	y = _section(rx, top - 6.0, "THE HULL", "")
	var seats: = int(vm.get("seats", 0))
	var figs: Array = [
		["%d" % int(round(float(vm.get("hp", 0.0)))), "HP", ""], 
		["%.1f" % float(vm.get("speed", 0.0)), "M/S", ""], 
		["×%.2f" % float(vm.get("road", 1.0)), "ON ROADS", ""], 
		[str(seats) if seats > 0 else "—", "SEATS", ""], 
	]
	y = _figures(figs, rx, rx + COL, y + 20.0)
	var deck: = int(vm.get("deck", 0))
	_note(rx, y, ("%d more ride on the deck, in the open" % deck) if deck > 0 else "Nobody rides on it")
	y += NOTE
	_note(rx, y, "On a road %.1f m/s" % (float(vm.get("speed", 0.0)) * float(vm.get("road", 1.0))))
	y += NOTE
	y = _section(rx, y, "ITS GUNNER'S RANK", "")
	var lad: Dictionary = vm.get("ladder", {})
	var names: Array = lad.get("names", [])
	if names.size() < 2:
		return
	var lx0: = rx + 74.0
	var lx1: = rx + COL - 12.0
	Dossier.draw_ladder(self, names, g, float(g), lx0, lx1, y + 12.0)
	_part(Rect2(rx, y, COL, 30.0), "hrank:ladder")
	var ry: = y + 48.0
	if bool(vm.get("has_gun", false)):
		var xs: Array[float] = []
		for i in names.size():
			xs.append(lerpf(lx0, lx1, float(i) / float(names.size() - 1)))
		for row in [["RELOAD", "reload", "%.1f"], ["LAYS IN", "lay", "%.2f"], ["TURNS", "traverse", "%d°"]]:
			var vals: Array = lad.get(String(row[1]), [])
			_part(Rect2(rx, ry - 12.0, COL, 16.0), "hrank:" + String(row[0]))
			Dossier.words(self, Dossier.caps_font, Vector2(rx, ry), String(row[0]), 8, Dossier.FAINT)
			for i in mini(names.size(), vals.size()):
				var cell: = String(row[2]) % (int(round(float(vals[i]))) if String(row[2]) == "%d°" else float(vals[i]))
				var ink: Color = Dossier.FAINT
				if i == g:
					ink = Dossier.GOLD_HI if g > 0 else Dossier.INK
				elif i < g:
					ink = Color(Dossier.GOLD, 0.62)
				Dossier.words(self, Dossier.time_font, Vector2(xs[i] - Dossier.width(Dossier.time_font, cell, 10) * 0.5, ry), 
					cell, 10, ink)
			ry += 18.0
	var nxt: = float(vm.get("xp_next", -1.0))
	var line: = "The top of the ladder" if nxt < 0.0 else "%s in %d XP" % [String(names[mini(g + 1, names.size() - 1)]), 
		int(ceil(nxt - float(vm.get("xp", 0.0))))]
	_part(Rect2(rx, ry - 8.0, COL, 16.0), "hrank:next" if nxt >= 0.0 else "note:" + line)
	Dossier.words(self, Dossier.body_font, Vector2(rx, ry + 4.0), Dossier.fit(Dossier.body_font, line, 11, COL), 11, 
		Color(Dossier.GOLD, 0.85))


func _section(x0: float, y: float, word: String, right: String) -> float:
	var top: = y + 6.0
	_part(Rect2(x0, top + 2.0, COL, 17.0), "sec:" + word)
	draw_line(Vector2(x0, top + 0.5), Vector2(x0 + COL, top + 0.5), Dossier.HAIR, 1.0)
	Dossier.words(self, Dossier.caps_font, Vector2(x0, top + 15.0), word, 8, Dossier.FAINT)
	if right != "":
		Dossier.words(self, Dossier.caps_font, Vector2(x0 + COL, top + 15.0), right, 8, 
			Dossier.FAINT, true)
	return top + 18.0






func _figures(figs: Array, x0: float, x1: float, base: float) -> float:
	var n: = figs.size()
	var col: = (x1 - x0) / float(n)
	for i in n:
		var f: Array = figs[i]
		var x: = x0 + col * float(i)
		var key: = String(f[2])
		_part(Rect2(x - 2.0, base - 17.0, col, 34.0), "fig:" + String(f[1]))
		var ink: Color = Dossier.INK
		if key == "bad":
			ink = Dossier.BAD
		elif key != "":
			ink = _glow(key, Dossier.GOLD_HI)
		Dossier.words(self, Dossier.num_font, Vector2(x, base), 
			Dossier.fit(Dossier.num_font, String(f[0]), 17, col - 4.0), 17, ink)
		Dossier.words(self, Dossier.caps_font, Vector2(x, base + 13.0), 
			Dossier.fit(Dossier.caps_font, String(f[1]), 8, col - 4.0), 8, Dossier.MUTE)
	return base + 13.0 + 6.0


func _note(x: float, y: float, s: String, record: = true) -> void :
	if record:
		_part(Rect2(x, y, COL, NOTE), "note:" + s)
	Dossier.words(self, Dossier.body_font, Vector2(x, y + 11.0), 
		Dossier.fit(Dossier.body_font, s, 11, COL), 11, Dossier.DIM)


func _cone_notes() -> Array:
	var cone: Dictionary = vm.get("cone", {})
	if cone.is_empty():
		return []
	var out: Array = []
	var settled: = maxf(float(cone.get("settled", 1.0)), 1e-05)
	out.append("Settled after %.1f s, %.1f s lying" % [float(cone.get("settle_time", 0.0)), 
		float(cone.get("prone_settle", 0.0))])
	out.append("Wider walking %s, pinned %s, hit %s" % [
		_times(float(cone.get("walking", 0.0)) / settled), 
		_times(float(cone.get("pinned", 0.0)) / settled), 
		_times(float(cone.get("one_hit", 0.0)) / settled)])
	var rl: Array = cone.get("range_line", [])
	var rs: Array = cone.get("ranges", [])
	var ranges: Array = []
	for i in mini(rl.size(), rs.size()):
		ranges.append("%d%% at %d" % [int(round(float(rl[i]) * 100.0)), int(rs[i])])
	out.append("Crouched " + ", ".join(ranges) + " m")
	var side: = float(cone.get("side", 1.0))
	if side > 1.01:
		out.append("His side's rounds go %s wider. A hit is a hit" % _times(side))
	else:
		out.append("A hit is a hit, near or far")
	return out


func _body_notes() -> Array:
	var bd: Dictionary = vm.get("body", {})
	if bd.is_empty():
		return []
	var bl: Array = bd.get("bleeds", [])
	var rv: Array = bd.get("revives", [])
	var out: Array = []
	if bl.size() >= 3 and rv.size() >= 3:
		out.append("Down again: %d s, then %d s; up at %d, then %d" % [
			int(round(float(bl[1]))), int(round(float(bl[2]))), int(round(float(rv[1]))), 
			int(round(float(rv[2])))])
	out.append("A rifle round into him down takes %d s off" % int(round(float(
		bd.get("rifle_round", 0.0)))))
	out.append("A medic has him up in %.0f s, anyone else %.1f s" % [float(bd.get("heal_medic", 0.0)), 
		float(bd.get("heal", 0.0))])
	out.append("On a hull's deck, a round that downs him kills")
	return out



func _rank_rows() -> Array:
	var lad: Dictionary = vm.get("ladder", {})
	if lad.is_empty():
		return []
	var rows: Array = [["HITS", "hit"], ["RELOAD", "reload"], ["SHAKE OFF", "shake"]]
	var jams: Array = lad.get("jam", [])
	if not jams.is_empty() and int(jams[0]) > 0:
		rows.append(["JAMS", "jam"])
	return rows


func _rank(lad: Dictionary, g: int, x0: float, x1: float, y: float) -> void :
	var names: Array = lad.get("names", [])
	if names.size() < 2:
		return
	var label: = 62.0
	var lx0: = x0 + label + 12.0
	var lx1: = x1 - 12.0
	var xp: = float(vm.get("xp", 0.0))
	var nxt: = float(vm.get("xp_next", -1.0))
	var level: = float(g)
	if nxt > 0.0 and g + 1 < (lad.get("xp_at", []) as Array).size():
		var at0: = float((lad.xp_at as Array)[g])
		level += clampf((xp - at0) / maxf(nxt - at0, 1.0), 0.0, 1.0)
	Dossier.draw_ladder(self, names, g, level, lx0, lx1, y + 12.0)

	if _promo >= 0.0 and _promo < PROMOTE:
		var t: = _promo / PROMOTE
		var sx: = lerpf(lx0 - 30.0, lx1 + 30.0, ease(t, 0.6))
		for k in 6:
			var off: = float(k) * 6.0
			draw_line(Vector2(sx - off - 6.0, y + 12.0), Vector2(sx - off, y + 12.0), 
				Color(Dossier.GOLD_HI, (1.0 - t) * (1.0 - float(k) / 6.0)), 2.0, true)
	var n: = names.size()
	var xs: Array[float] = []
	for i in n:
		xs.append(lerpf(lx0, lx1, float(i) / float(n - 1)))
	var ry: = y + 48.0
	for row in _rank_rows():
		var key: = String(row[1])
		var vals: Array = lad.get(key, [])
		_part(Rect2(x0, ry - 12.0, x1 - x0, 16.0), "rank:" + String(row[0]))
		Dossier.words(self, Dossier.caps_font, Vector2(x0, ry), String(row[0]), 8, Dossier.FAINT)
		for i in mini(n, vals.size()):
			var s: = _rank_cell(key, vals[i])
			var ink: Color = Dossier.FAINT
			if i == g:
				ink = Dossier.GOLD_HI if g > 0 else Dossier.INK
			elif i < g:
				ink = Color(Dossier.GOLD, 0.62)
			var cw: = Dossier.width(Dossier.time_font, s, 10)
			Dossier.words(self, Dossier.time_font, Vector2(xs[i] - cw * 0.5, ry), s, 10, ink)
		ry += 18.0

	var line: = ""
	if nxt < 0.0:
		line = "The top of the ladder"
	else:
		var gain: Array = []
		var hits: Array = lad.get("hit", [])
		if hits.size() > g + 1:
			gain.append("hits %+d%%" % int(round((float(hits[g + 1]) - float(hits[g])) * 100.0)))
		var rel: Array = lad.get("reload", [])
		if rel.size() > g + 1:
			gain.append("reload %.2f s" % float(rel[g + 1]))
		line = "%s in %d XP: %s" % [String(names[g + 1]), int(ceil(nxt - xp)), ", ".join(gain)]
	_part(Rect2(x0, ry - 8.0, x1 - x0, 16.0), "rank:next" if nxt >= 0.0 else "note:" + line)
	Dossier.words(self, Dossier.body_font, Vector2(x0, ry + 4.0), 
		Dossier.fit(Dossier.body_font, line, 11, x1 - x0), 11, 
		Color(Dossier.GOLD, 0.85) if nxt >= 0.0 else Dossier.GOLD)


func _rank_cell(key: String, v) -> String:
	match key:
		"hit":
			return "%d%%" % int(round(float(v) * 100.0))
		"reload":
			return "%.2f" % float(v)
		"shake":
			return "%.1f" % float(v)
		"jam":
			return "—" if int(v) <= 0 else str(int(v))
	return str(v)




func _targets(cone: Dictionary, x0: float, x1: float, y: float, ranked: = false) -> float:
	var hit: Dictionary = cone.get("hit", {})
	var cells: Array = [["fresh", "FIRST SHOT", "FIRST"], ["settled", "SETTLED", "SETTLED"], 
		["crouched", "CROUCHED", "CROUCH"], ["prone", "LYING", "LYING"]]
	if float(cone.get("mounted", -1.0)) > 0.0:
		cells.append(["mounted", "ON A WALL", "BIPOD"])

	if float(cone.get("trench", -1.0)) > 0.0:
		cells.append(["trench", "IN A TRENCH", "TRENCH"])
	var n: = cells.size()
	var col: = (x1 - x0) / float(n)
	var px_m: = MAN_H / STATS.BODY_H
	var dots: = _rounds()
	for i in n:
		var key: = String(cells[i][0])
		var spread: = float(cone.get(key, 0.0))
		var mid: = Vector2(x0 + col * (float(i) + 0.5), y + CELL_H * 0.5)
		var box: = Rect2(mid.x - col * 0.5 + 3.0, y, col - 6.0, CELL_H)
		_part(Rect2(box.position, Vector2(box.size.x, CELL_H + 34.0)), "cell:" + key)

		var foot: = mid.y + MAN_H * 0.5
		var r: = STATS.BODY_R * px_m
		var chest: = foot - (CoverPoint.STAND_EYE - 0.28) * px_m
		_pill(Vector2(mid.x, foot - MAN_H * 0.5), r, MAN_H, Color(1.0, 1.0, 1.0, 0.3))
		draw_line(Vector2(mid.x - 3.0, chest), Vector2(mid.x + 3.0, chest), Color(1, 1, 1, 0.35), 1.0)

		var sh: = spread * STATS.AT * px_m
		var sv: = spread * STATS.VERTICAL * STATS.AT * px_m
		for q in dots:
			var at: = Vector2(mid.x + q.x * sh, chest - q.y * sv)
			if not box.has_point(at):
				continue
			var inside: = _in_pill(at, Vector2(mid.x, foot - MAN_H * 0.5), r, MAN_H)
			draw_circle(at, 1.3 if inside else 1.0, 
				Color(Dossier.INK, 0.95) if inside else Color(1.0, 1.0, 1.0, 0.22), true, -1.0, true)

		var pct: = "%d%%" % int(round(float(hit.get(key, 0.0)) * 100.0))
		var pw: = Dossier.width(Dossier.num_font, pct, 15)
		Dossier.words(self, Dossier.num_font, Vector2(mid.x - pw * 0.5, y + CELL_H + 17.0), pct, 15, 
			_glow("hit_" + key, Dossier.GOLD_HI) if ranked else Dossier.INK)
		var word: = String(cells[i][1])
		if Dossier.width(Dossier.caps_font, word, 8) > col - 6.0:
			word = String(cells[i][2])
		var ww: = Dossier.width(Dossier.caps_font, word, 8)
		Dossier.words(self, Dossier.caps_font, Vector2(mid.x - ww * 0.5, y + CELL_H + 30.0), word, 8, 
			Dossier.MUTE)
	return y + CELL_H + 34.0


func _pill(c: Vector2, r: float, h: float, col: Color) -> void :
	var pts: = PackedVector2Array()
	var top: = c.y - h * 0.5 + r
	var bot: = c.y + h * 0.5 - r
	for k in 13:
		var ang: = PI + PI * float(k) / 12.0
		pts.append(Vector2(c.x + cos(ang) * r, top + sin(ang) * r))
	for k in 13:
		var ang: = PI * float(k) / 12.0
		pts.append(Vector2(c.x + cos(ang) * r, bot + sin(ang) * r))
	pts.append(pts[0])
	draw_polyline(pts, col, 1.0, true)


static func _in_pill(p: Vector2, c: Vector2, r: float, h: float) -> bool:
	var top: = c.y - h * 0.5 + r
	var bot: = c.y + h * 0.5 - r
	var y: = clampf(p.y, top, bot)
	return p.distance_to(Vector2(c.x, y)) <= r


func _draw_close(m: Vector2) -> void :
	var ink: Color = Dossier.INK if _hover else Dossier.MUTE
	var s: = 4.0
	draw_line(m + Vector2( - s, - s), m + Vector2(s, s), ink, 1.3, true)
	draw_line(m + Vector2( - s, s), m + Vector2(s, - s), ink, 1.3, true)
	_close = Rect2(m - Vector2(12.0, 12.0), Vector2(24.0, 24.0))




func _sweep() -> void :
	if _promo < 0.0 or _promo >= PROMOTE:
		return
	var t: = _promo / PROMOTE
	var x: = lerpf(-90.0, W + 90.0, ease(t, 0.55))
	var a: = 0.1 * (1.0 - t)
	var band: = 90.0
	draw_polygon(PackedVector2Array([Vector2(x - band, 0.0), Vector2(x, 0.0), Vector2(x + band, 0.0), 
		Vector2(x + band, _h), Vector2(x, _h), Vector2(x - band, _h)]), 
		PackedColorArray([Color(Dossier.GOLD_HI, 0.0), Color(Dossier.GOLD_HI, a), 
			Color(Dossier.GOLD_HI, 0.0), Color(Dossier.GOLD_HI, 0.0), Color(Dossier.GOLD_HI, a), 
			Color(Dossier.GOLD_HI, 0.0)]))
	draw_line(Vector2(0.0, 0.5), Vector2(W - Dossier.CUT - 2.0, 0.5), 
		Color(Dossier.GOLD_HI, 0.75 * (1.0 - t)), 1.0)



func _glow(key: String, ink: Color) -> Color:
	if key == "" or not _flash.has(key) or _promo < 0.0 or _promo >= PROMOTE:
		return ink
	var t: = _promo / PROMOTE
	return Dossier.GOLD_HI.lerp(ink, ease(t, 1.8))


static func _n(v: float) -> String:
	return str(int(round(v))) if absf(v - round(v)) < 0.05 else "%.1f" % v


static func _times(k: float) -> String:
	return "×%.1f" % k
