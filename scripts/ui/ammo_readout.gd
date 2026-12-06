class_name AmmoReadout
extends RefCounted


















































static var on: bool = not UserArgs.args.has("--noammocard")


const WORD: = ["FIRE AT WILL", "STEADY FIRE", "SAVING ROUNDS", "SINGLE SHOTS", "DRY"]


const PRESERVING: = "PRESERVING"

const SQUAD_CELLS: = 5




const CELLS_MAX: = 16

const CELL_W: = 7.0
const CELL_H: = 12.0
const CELL_GAP: = 3.0



const CELLS_FIT: = 9
const CELL_GAP_TIGHT: = 2.0

const MARK_W: = 5.0
const MARK_H: = 9.0

static var CELL_HI: = Color(1.0, 1.0, 1.0, 0.22)
static var CELL_RIM: = Color(1.0, 1.0, 1.0, 0.22)




static func band_of(load: float) -> int:
	for i in SoldierBrain.AMMO_FLOOR.size():
		if load >= float(SoldierBrain.AMMO_FLOOR[i]):
			return i
	return SoldierBrain.Ammo.DRY





static func load_of(s: Soldier) -> float:
	if s == null or s.cls == null:
		return 0.0
	var have: = float(maxi(s.ammo, 0) + maxi(s.spare_mags, 0) * s.cls.mag_size)
	return have / maxf(float(s.cls.total_rounds()), 1.0)




static func band_for(s: Soldier) -> int:
	if s == null or not is_instance_valid(s) or s.cls == null:
		return -1
	var br = s.brain
	if br != null and br is SoldierBrain and not br.net_stub:
		return int(br.ammo_band)
	return band_of(load_of(s))



static func low(band: int) -> bool:
	return band >= SoldierBrain.Ammo.HUSBAND





static func man_vm(s: Soldier) -> Dictionary:
	var band: = band_for(s)
	if band < 0:
		return {}
	var cls: SoldierClass = s.cls
	var mag: = maxi(cls.mag_size, 1)
	var spare: = maxi(s.spare_mags, 0)
	var in_gun: = clampi(s.ammo, 0, mag)

	var n: = clampi(maxi(cls.mags + 1, spare + 1), 1, CELLS_MAX)
	var full: = mini(spare, n - 1)
	var word: String = PRESERVING if s.ammo_save and not low(band) else String(WORD[band])
	var near: bool = near_on and AmmoAura.near(s.game, int(s.team), s.global_position)
	return {"n": n, "full": full, "frac": snappedf(float(in_gun) / float(mag), 0.05), 
		"band": band, "word": NEAR_WORD if near else word, "rounds": in_gun + spare * mag, "near": near}





static func squad_vm(sq: Squad) -> Dictionary:
	if sq == null or not is_instance_valid(sq):
		return {}
	var load: = clampf(sq.ammo_state(), 0.0, 1.0)
	var fifths: = load * float(SQUAD_CELLS)
	var full: = mini(int(floor(fifths + 0.0001)), SQUAD_CELLS)
	var frac: = snappedf(fifths - float(full), 0.05) if full < SQUAD_CELLS else 0.0
	var short: = 0
	var men: = 0
	for m in sq.alive():
		var b: = band_for(m.body)
		if b < 0:
			continue
		men += 1
		if low(b):
			short += 1
	var band: = band_of(load)
	var word: String = PRESERVING if sq.ammo_save and not low(band) else String(WORD[band])

	var in_ring: = 0
	if near_on and men > 0:
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body) and AmmoAura.near(sq.game, int(m.body.team), m.body.global_position):
				in_ring += 1
	var near: = men > 0 and in_ring * 2 >= men
	return {"n": SQUAD_CELLS, "full": full, "frac": frac, "band": band, "word": NEAR_WORD if near else word, 
		"low": short, "men": men, "near": near}






static var near_on: bool = not UserArgs.args.has("--noammoglow")
const NEAR_WORD: = "AMMO IN REACH"
static var NEAR_INK: = Color(1.0, 0.82, 0.48)



static func draw_near(c: CanvasItem, am: Dictionary, at: Vector2, w: float, h: = CELL_H) -> void :
	if not bool(am.get("near", false)):
		return
	for k in 4:
		var g: = 2.0 + float(k) * 2.0
		c.draw_rect(Rect2(at - Vector2(g, g), Vector2(w + g * 2.0, h + g * 2.0)), Color(NEAR_INK, 0.15 - float(k) * 0.032))
	c.draw_rect(Rect2(at + Vector2(-2.0, h + 2.0), Vector2(w + 4.0, 1.0)), Color(NEAR_INK, 0.85))



static func near_ink(am: Dictionary, ink: Color) -> Color:
	return NEAR_INK if bool(am.get("near", false)) else ink



static func cells_w(n: int) -> float:
	var k: = mini(n, CELLS_FIT)
	return float(k) * CELL_W + float(maxi(k - 1, 0)) * CELL_GAP





static func ink(band: int) -> Color:
	if band >= SoldierBrain.Ammo.DRY:
		return Dossier.BAD
	if low(band):
		return Dossier.WARN
	return Dossier.INK



static func word_ink(band: int) -> Color:
	return Dossier.DIM if not low(band) else ink(band)






static func draw_cells(c: CanvasItem, at: Vector2, n: int, full: int, frac: float, band: int, 
		a: = 1.0, w: = CELL_W, h: = CELL_H, gap: = CELL_GAP) -> float:


	if n > CELLS_FIT and w == CELL_W and gap == CELL_GAP:
		var room: = float(CELLS_FIT) * CELL_W + float(CELLS_FIT - 1) * CELL_GAP
		gap = CELL_GAP_TIGHT
		w = maxf(floorf((room + gap) / float(n)) - gap, 2.0)
	var lit: = ink(band)
	var dry: = band >= SoldierBrain.Ammo.DRY
	var rim: = Color(Dossier.BAD, 0.55 * a) if dry else Color(CELL_RIM, CELL_RIM.a * a)
	for i in n:
		var r: = Rect2(at + Vector2(float(i) * (w + gap), 0.0), Vector2(w, h))
		if i < full:
			c.draw_rect(r, Color(lit, 0.88 * a))
			c.draw_rect(Rect2(r.position + Vector2(1.0, 1.0), Vector2(w - 2.0, 1.0)), 
				Color(CELL_HI, CELL_HI.a * a))
		elif i == full and frac > 0.004:
			_rim(c, r, Color(lit, 0.38 * a))
			var fh: = maxf(roundf(h * clampf(frac, 0.0, 1.0)), 1.0)
			c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - fh), Vector2(w, fh)), Color(lit, 0.88 * a))
		else:
			_rim(c, r, rim)
	return float(n) * w + float(maxi(n - 1, 0)) * gap





static func draw_mark(c: CanvasItem, at: Vector2, load: float, band: int, a: = 1.0) -> void :
	var r: = Rect2(at, Vector2(MARK_W, MARK_H))
	var dry: = band >= SoldierBrain.Ammo.DRY


	var rim: = Color(1.0, 1.0, 1.0, 0.28 * a)
	if dry:
		rim = Color(Dossier.BAD, 0.6 * a)
	elif low(band):
		rim = Color(ink(band), 0.55 * a)
	_rim(c, r, rim)
	if dry or load <= 0.0:
		return
	var fh: = maxf(roundf(MARK_H * clampf(load, 0.0, 1.0)), 1.0)
	var col: Color = Color(Dossier.DIM, 0.62) if not low(band) else Color(ink(band), 0.92)
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - fh), Vector2(MARK_W, fh)), Color(col, col.a * a))



static func _rim(c: CanvasItem, r: Rect2, col: Color) -> void :
	c.draw_rect(Rect2(r.position + Vector2(0.5, 0.5), r.size - Vector2(1.0, 1.0)), col, false, 1.0)
