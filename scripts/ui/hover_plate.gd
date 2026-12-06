class_name HoverPlate
extends CanvasLayer















































const DWELL: = 0.35
const PICK_EVERY: = 0.1
const TEXT_EVERY: = 0.2
const OFFSET: = Vector2(18.0, 20.0)


const OFFSET_MARKED: = Vector2(30.0, 30.0)
const EDGE: = 8.0





const W_MIN: = 212.0
const W_MAX: = 330.0
const PAD: = 14.0
const TITLE_Y: = 24.0
const METER_Y: = 33.5
const ROWS_Y: = 53.0
const ROWS_Y_BARE: = 45.0
const ROW_H: = 19.0
const FOOT: = 12.0

const ARRIVE: = 0.18
const RISE: = 4.0

static var enabled: = true

static var units: = UserArgs.args.has("--hoverunits")

var command: Node = null

var _panel: _Plate
var _target: Object = null
var _rest: = 0.0
var _pick_t: = 0.0
var _text_t: = 0.0
var _age: = 0.0




var title: = ""
var tag: = ""
var tag_ink: = Dossier.DIM
var tag_num: = true
var meter: = -1.0
var meter_ink: = Dossier.INK
var hair: = Dossier.GOLD
var rows: Array = []


var grade: = 0
var faction: = 0
var air: = false
var _said: Array = []



class _Plate:
	extends Control
	var plate: HoverPlate = null

	func _draw() -> void :
		plate._draw_plate(self)


func _ready() -> void :
	layer = 12
	_panel = _Plate.new()
	_panel.plate = self
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_panel.visible = false
	Dossier.warm()


	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;/-+()'%—"
	Dossier.caps_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
	Dossier.num_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)





var pinned: = false


func tick(delta: float) -> void :
	if pinned:
		return
	if not _allowed():
		_hide()
		return
	_pick_t -= delta
	if _pick_t <= 0.0:
		_pick_t = PICK_EVERY
		var t: Object = _pick()
		if t != _target:
			_target = t
			_rest = 0.0
			_panel.visible = false
	if _target == null or not is_instance_valid(_target):
		_hide()
		return
	_rest += delta
	if _rest < DWELL:
		return
	_text_t -= delta
	if not _panel.visible or _text_t <= 0.0:
		_text_t = TEXT_EVERY
		if not _panel.visible:
			_age = 0.0
			_said = []
		if not _fill(_target):
			_hide()
			return
	_panel.visible = true
	if _age < ARRIVE:
		_age = minf(_age + delta, ARRIVE)
		_panel.modulate.a = _age / ARRIVE
	_place()


func _hide() -> void :
	_target = null
	_rest = 0.0
	if _panel != null:
		_panel.visible = false







func _pick() -> Object:
	if not units:
		var g = command.game
		if g == null or g.get("supply") == null:
			return null
	var t: Object = command.hover_target()
	if not units and (t is SoldierBrain or t is Soldier or t is Vehicle):
		return null
	return t



func _allowed() -> bool:
	if not enabled or command == null or not is_instance_valid(command):
		return false
	var g = command.game
	if g == null or g.hud == null or not g.hud.ui_on:
		return false
	if command.build_mode or command.spectating or command.is_gesturing():
		return false



	var over: = get_viewport().gui_get_hovered_control()
	if over != null and over.mouse_filter == Control.MOUSE_FILTER_STOP:
		return false
	return true


func _place() -> void :
	var vp: = get_viewport()
	var screen: = vp.get_visible_rect().size
	var mp: = vp.get_mouse_position()
	var sz: = _panel.size
	var right_limit: = screen.x - EDGE - float(command.console_width())
	var off: = OFFSET_MARKED if command.reticle_up() else OFFSET
	var at: = mp + off
	if at.x + sz.x > right_limit:
		at.x = mp.x - off.x - sz.x
	if at.y + sz.y > screen.y - EDGE:
		at.y = mp.y - off.y - sz.y
	at.x = clampf(at.x, EDGE, maxf(EDGE, right_limit - sz.x))
	at.y = clampf(at.y, EDGE, maxf(EDGE, screen.y - EDGE - sz.y))
	_panel.position = (at + Vector2(0.0, RISE * (1.0 - _age / ARRIVE))).round()






func text() -> String:
	var out: Array[String] = [title + ("  " + tag if tag != "" else "")]
	for r: Dictionary in rows:
		var bits: Array[String] = []
		for k in ["l", "note", "v"]:
			if String(r.get(k, "")) != "":
				bits.append(String(r[k]))
		out.append("  ".join(bits))
	return "\n".join(out)


func _rows_y() -> float:
	return ROWS_Y if meter >= 0.0 else ROWS_Y_BARE




func _layout() -> void :
	Dossier.type()
	var ins: = RankInsignia.width(grade, faction, 13.0, air) + 6.0 if grade > 0 or air else 0.0
	var w: = ins + Dossier.width(Dossier.caps_font, title, 13)
	if tag != "":
		w += 22.0 + Dossier.width(Dossier.num_font if tag_num else Dossier.caps_font, tag, 
			12 if tag_num else 9)
	for r: Dictionary in rows:
		var rw: = 0.0
		if String(r.l) == "":
			rw = Dossier.width(Dossier.caps_font, String(r.v), 10)
		else:
			rw = Dossier.width(Dossier.caps_font, String(r.l), 9) + 24.0\
			+ Dossier.width(Dossier.num_font if bool(r.n) else Dossier.caps_font, 
				String(r.v), 12 if bool(r.n) else 10)
			if String(r.note) != "":
				rw += 7.0 + Dossier.width(Dossier.caps_font, String(r.note), 9)
		w = maxf(w, rw)
	var width: = clampf(ceilf(w + PAD * 2.0), W_MIN, W_MAX)
	var height: = (_rows_y() + ROW_H * float(rows.size() - 1) + FOOT) if not rows.is_empty()\
	else ((METER_Y + 9.0) if meter >= 0.0 else TITLE_Y + 11.0)
	_panel.custom_minimum_size = Vector2(width, roundf(height))
	_panel.size = _panel.custom_minimum_size


func _draw_plate(c: Control) -> void :
	Dossier.type()
	var w: = c.size.x
	var right: = w - PAD
	Dossier.glass(c, Rect2(Vector2.ZERO, c.size), hair)
	var x: = PAD
	if grade > 0 or air:
		var iw: = RankInsignia.width(grade, faction, 13.0, air)
		RankInsignia.draw(c, Vector2(x + iw * 0.5, TITLE_Y - 4.5), grade, faction, 13.0, 
			0.95, air)
		x += iw + 6.0
	var tag_w: = 0.0
	if tag != "":
		var f: Font = Dossier.num_font if tag_num else Dossier.caps_font
		tag_w = Dossier.words(c, f, Vector2(right, TITLE_Y + (0.5 if tag_num else -0.5)), tag, 
			12 if tag_num else 9, tag_ink, true) + 14.0
	Dossier.words(c, Dossier.caps_font, Vector2(x, TITLE_Y), 
		Dossier.fit(Dossier.caps_font, title, 13, right - tag_w - x), 13, Dossier.INK)

	if meter >= 0.0:
		c.draw_line(Vector2(PAD, METER_Y), Vector2(right, METER_Y), Dossier.HAIR, 1.0)
		if meter > 0.0:
			c.draw_line(Vector2(PAD, METER_Y), Vector2(lerpf(PAD, right, clampf(meter, 0.0, 1.0)), 
				METER_Y), meter_ink, 1.0)
	var y: = _rows_y()
	for r: Dictionary in rows:
		var tone: = int(r.t)
		var ink: = Dossier.tone_ink(tone)
		if String(r.l) == "":
			Dossier.words(c, Dossier.caps_font, Vector2(PAD, y - 0.5), 
				Dossier.fit(Dossier.caps_font, String(r.v), 10, right - PAD), 10, ink)
		else:
			Dossier.words(c, Dossier.caps_font, Vector2(PAD, y - 0.5), String(r.l), 9, 
				Dossier.MUTE)
			var num: = bool(r.n)
			if num and tone == Dossier.Tone.CALM:
				ink = Dossier.INK
			var vw: = Dossier.words(c, Dossier.num_font if num else Dossier.caps_font, 
				Vector2(right, y + (0.5 if num else -0.5)), String(r.v), 12 if num else 10, ink, 
				true)
			if String(r.note) != "":
				Dossier.words(c, Dossier.caps_font, Vector2(right - vw - 7.0, y - 0.5), 
					String(r.note), 9, Dossier.FAINT, true)
		y += ROW_H






static func _row(l: String, v: String, tone: = Dossier.Tone.CALM, note: = "") -> Dictionary:
	return {"l": l, "v": Dossier.typeset(v), "t": tone, 
		"n": v != "" and v.substr(0, 1).is_valid_int(), "note": note}






func _making(f: Facility) -> String:
	if f.queue.is_empty():
		return ""
	var unit: int = f.queue[0]
	for t: int in CommandLayer.UNIT_TOOLS:
		if t < CommandLayer.TOOL_UNIT.size() and int(CommandLayer.TOOL_UNIT[t]) == unit\
		and t < CommandLayer.TOOL_TRAINER.size() and int(CommandLayer.TOOL_TRAINER[t]) == int(f.kind):
			return String(command.tool_label(t))
	return ""


func _fill(t: Object) -> bool:
	rows = []
	tag = ""
	tag_num = true
	tag_ink = Dossier.DIM
	meter = -1.0
	meter_ink = Dossier.INK
	hair = Dossier.GOLD
	grade = 0
	faction = 0
	air = false
	var ok: = false
	if t is SoldierBrain:
		ok = _fill_man((t as SoldierBrain).body, t as SoldierBrain)
	elif t is Soldier:
		ok = _fill_man(t as Soldier, null)
	elif t is Vehicle:
		ok = _fill_hull(t as Vehicle)
	elif t is Fob:
		ok = _fill_base(t as Fob)
	elif t is Facility:
		ok = _fill_building(t as Facility)
	elif t is StructureDamage.Target:
		var h: Node3D = (t as StructureDamage.Target).host
		if h is Fob:
			ok = _fill_base(h as Fob)
		elif h is Facility:
			ok = _fill_building(h as Facility)
	if not ok:
		return false

	var said: = [text(), snappedf(meter, 0.004), grade, air, hair]
	if said != _said:
		_said = said
		_layout()
		_panel.queue_redraw()
	return true




func _ours() -> int:
	var g = command.game if command != null else null
	var v = g.get("player_team") if g != null else null
	return v if v is int else 0




func _head(name: String, team: int, frac: float, rec: ServiceRecord = null, force: = 0) -> void :
	var mine: = team == _ours()

	var show: = mine and rec != null and (rec.grade > 0 or rec.trade == ServiceRecord.Trade.AIR)
	grade = rec.grade if show else 0
	faction = rec.faction if show else 0
	air = show and rec.trade == ServiceRecord.Trade.AIR
	title = name
	if not mine:
		var accent: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
		hair = accent
		tag = "ENEMY"
		tag_num = false
		tag_ink = accent.lerp(Color.WHITE, 0.3)
	elif force > 0 and CampaignUnit.forces_of(team) > 1:

		hair = Game.force_accent(team, force)
	_health(frac)




func _health(frac: float) -> void :
	if frac >= 0.995:
		return
	var f: = clampf(frac, 0.0, 1.0)
	meter = f
	meter_ink = Color(Dossier.INK, 0.6) if f > 0.6 else (Dossier.WARN if f > 0.3 else Dossier.BAD)
	if tag == "":
		tag = "%d%%" % int(ceil(f * 100.0))
		tag_ink = Dossier.DIM if f > 0.6 else meter_ink





static var their_health_on: bool = not UserArgs.args.has("--oldtheirhealth")


func _their_health(frac: float) -> void :
	if not their_health_on:
		return
	var f: = clampf(frac, 0.0, 1.0)
	rows.append(_row("HEALTH", "%d%%" % int(ceil(f * 100.0)), 
		Dossier.Tone.CALM if f > 0.6 else (Dossier.Tone.WARN if f > 0.3 else Dossier.Tone.BAD)))



func _site(done: float, men: int, halted: = false, full: = false) -> void :
	meter = clampf(done, 0.0, 1.0)
	meter_ink = Color(Dossier.INK, 0.6)
	tag = "%d%%" % int(floor(meter * 100.0))
	tag_ink = Dossier.DIM
	tag_num = true
	if halted:
		rows.append(_row("", "STOPPED, ENEMY NEAR", Dossier.Tone.BAD))
	elif men <= 0:
		rows.append(_row("BUILDERS", "NONE", Dossier.Tone.WARN))
	else:
		rows.append(_row("BUILDERS", str(men), Dossier.Tone.CALM, "FULL" if full else ""))


func _fill_man(s: Soldier, b: SoldierBrain) -> bool:
	if s == null or not is_instance_valid(s) or s.dead:
		return false
	var name: String = s.cls.name_of().to_upper() if s.cls != null else "SOLDIER"

	var rec: ServiceRecord = s.record
	if rec != null and s.team == _ours():
		name = "%s   %s" % [rec.short_name(), name]

	if s.team == _ours() and command != null and command.game != null and not command.game.owns(s):
		name = "PARTNER'S   " + name
	_head(name, s.team, s.hp / Soldier.MAX_HP, rec, int(s.force))
	if s.team != _ours() or b == null:
		if s.downed:
			rows.append(_row("", "DOWN", Dossier.Tone.BAD))
		return true

	if rec != null:
		var bits: Array = [rec.temperament(), "%d DOWN" % rec.downs]
		if rec.revives > 0:
			bits.append("%d REVIVED" % rec.revives)
		if rec.nick != "":
			bits.push_front("\"%s\"" % rec.nick)
		rows.append(_row("", ", ".join(bits), Dossier.Tone.QUIET))
	var sec: int = command.my_squads().find(b.squad)
	if sec >= 0:
		rows.append(_row("SECTION", str(sec + 1)))
	if s.downed:
		rows.append(_row("", "NEEDS A MEDIC", Dossier.Tone.BAD))
	else:
		if s.dry():
			rows.append(_row("", "OUT OF AMMUNITION", Dossier.Tone.WARN))
		else:
			rows.append(_row("AMMO", str(s.ammo), Dossier.Tone.CALM, "+%d MAGS" % s.spare_mags))
		var doing: String = b.state_name()
		var why: String = b.status_word()
		rows.append(_row("", why if why != "" else doing))
		if s.suppression > 0.3:
			rows.append(_row("", "UNDER FIRE", Dossier.Tone.WARN))
		if b.has_order():
			rows.append(_row("", "HOLDING WHERE YOU SENT HIM" if b.order_at.distance_to(
				s.global_position) < b.order_radius else "MOVING TO YOUR ORDER", 
				Dossier.Tone.QUIET))
	return true


func _fill_hull(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.dead:
		return false
	var name: String = Vehicle.KIND_NAME[v.kind]
	if v.kind == Vehicle.Kind.TRUCK:
		name = "SUPPLY LORRY"

	elif v.kind == Vehicle.Kind.SAM:
		name = SamHull.label(Game.faction_of(v.team))
	_head(name, v.team, v.hp / maxf(v.max_hp(), 1.0), null, int(v.force))
	if v.team != _ours():
		return true
	rows.append(_row("", "MOVING" if v.has_orders() else "HOLDING"))



	if v.gear_damaged():
		var gear: Array[String] = []
		if v.track_gone[0]:
			gear.append("LEFT TRACK OFF")
		if v.track_gone[1]:
			gear.append("RIGHT TRACK OFF")
		var tyres: int = int(v.tyres_gone[0]) + int(v.tyres_gone[1])
		if tyres > 0:
			gear.append("%d TYRE%s BLOWN" % [tyres, "S" if tyres > 1 else ""])
		if gear.is_empty():
			gear.append("RUNNING GEAR GONE")
		var fitter: bool = v.has_meta(&"fitter") and v.get_meta(&"fitter") != null\
		and is_instance_valid(v.get_meta(&"fitter"))
		rows.append(_row("", ", ".join(gear) + (", ENGINEER AT WORK" if fitter
			else (", NEEDS AN ENGINEER" if v.tracks_dead else ", SLOWED")), 
			Dossier.Tone.WARN))
	elif v._shed_side >= 0:
		rows.append(_row("", "TRACK COMING OFF", Dossier.Tone.WARN))
	if v.crew != null:
		var seat: String = v.crew.status()
		if seat != "":
			rows.append(_row("", seat, Dossier.Tone.WARN))





	if v.bay != null and (v.bay.inside_capacity() > 0 or Vehicle.OPEN_LORRY.is_open(v)):
		rows.append(_row("CABIN", "%d / %d" % [v.bay.aboard(), 
			v.bay.inside_capacity() + v.bay.top_capacity()]))
		if v.heli != null:
			rows.append(_row("", "LANDED" if not v.heli.airborne() else "IN THE AIR", 
				Dossier.Tone.QUIET))
	elif v.bay != null and v.is_transport():
		rows.append(_row("", "CARRIES INFANTRY", Dossier.Tone.QUIET))
	if v.kind == Vehicle.Kind.TRUCK:
		rows.append(_row("", "DELIVERS SUPPLY FROM THE MAP EDGE TO A BASE", Dossier.Tone.QUIET))


	if v.heli != null:
		var h: Helicopter = v.heli

		if h.hellfires_max > 0:
			rows.append(_row("HELLFIRE", "%d / %d" % [h.hellfires, h.hellfires_max]))
		rows.append(_row("ROCKETS", "%d / %d" % [h.rockets, h.rockets_max]))
		rows.append(_row("FLARES", "%d / %d" % [h.flares, Helicopter.FLARE_SALVOS]))
		if h.rearm_short:
			rows.append(_row("", "RE-ARM WAITS FOR %d SUPPLY"
				%int(h.rearm_cost()), Dossier.Tone.WARN))
		elif h.rearm_left() > 0.0:

			var s: = int(ceil(h.rearm_left()))
			rows.append(_row("RE-ARMING", "%d:%02d LEFT" % [s / 60, s % 60]))
		elif Helicopter.flares_on and h.flares <= 0 and h.airborne():
			rows.append(_row("", "NO FLARES, GOING HOME TO RE-ARM", Dossier.Tone.WARN))


	if v.aad != null:
		var a: AirDefence = v.aad

		rows.append(_row("35 MM ROUNDS" if a.spec.get("guns", false) else "MISSILES", 
			"%d / %d" % [a.rounds, int(a.spec["rounds"])]))
		if a.rounds <= 0:
			rows.append(_row("", "EMPTY, RE-ARMING AT A BASE", Dossier.Tone.WARN))
		elif a.lock_k >= 0.99:
			rows.append(_row("", "LOCKED ON, FIRING", Dossier.Tone.WARN))
		elif a.lock_k > 0.0:
			rows.append(_row("", "LOCKING ON TO A GUNSHIP"))
		else:
			rows.append(_row("", "RADAR SEARCHING", Dossier.Tone.QUIET))

	if v.crates != null:
		rows.append(_row("CRATES", "%d / %d" % [v.crates.stock, v.crates.cap], 
			Dossier.Tone.CALM if v.crates.stock > 0 else Dossier.Tone.WARN))


	if v.ammo != null:
		rows.append(_row("AMMUNITION", "%d / %d" % [int(v.ammo.stock), 
			int(AmmoTruck.stock_max())]))

		if v.ammo.tubes_max() > 0:
			rows.append(_row("LAUNCHERS", "%d / %d" % [v.ammo.tubes, v.ammo.tubes_max()]))
		match v.ammo.state:
			AmmoTruck.State.DEPLOYED:
				rows.append(_row("", "ISSUING"))
			AmmoTruck.State.TO_BASE:
				rows.append(_row("", "LOW, GOING TO A BASE FOR MORE", Dossier.Tone.WARN))
			AmmoTruck.State.LOADING:
				rows.append(_row("", "LOADING AT THE BASE"))
			AmmoTruck.State.RETURNING:
				rows.append(_row("", "LOADED, RETURNING TO ITS SPOT"))
			_:
				rows.append(_row("", "PARKS AND ISSUES WHERE IT IS SENT", Dossier.Tone.QUIET))


	if v.radar != null:
		match v.radar.state:
			RadarTruck.State.ARRIVING:
				rows.append(_row("", "DRIVING IN TO ITS SITE"))
			RadarTruck.State.SETTING_UP:
				rows.append(_row("SETTING UP", "%d%%" % int(v.radar.setup_fraction() * 100.0)))
			RadarTruck.State.DEPLOYED:
				rows.append(_row("", "READY TO CALL IN TANKS AND TECHNICALS"))
				rows.append(_row("RALLY POINT", "SET" if v.radar.rally != Vector3.INF else "NONE", 
					Dossier.Tone.CALM if v.radar.rally != Vector3.INF else Dossier.Tone.QUIET))
			RadarTruck.State.PACKING:
				rows.append(_row("", "PACKING UP TO MOVE"))
			_:
				rows.append(_row("", "ON THE MOVE", Dossier.Tone.QUIET))
		rows.append(_row("CALLED", str(v.radar.calls)))
		rows.append(_row("ON THE WAY", str(v.radar.pending)))
		rows.append(_row("ARRIVED", str(v.radar.arrived)))


	if v.bridger != null:
		var bl: BridgeLayer = v.bridger
		rows.append(_row("BRIDGE", "ABOARD" if bl.has_bridge() else "NONE", 
			Dossier.Tone.CALM if bl.has_bridge() else Dossier.Tone.WARN))
		rows.append(_row("", bl.status_words(), Dossier.Tone.QUIET
			if bl.state == BridgeLayer.State.CARRY else Dossier.Tone.CALM))

	var crew_names: Array = []
	var recs: Array = v.heli.aircrew if v.heli != null else (v.crew.records if v.crew != null else [])
	for r in recs:
		if r != null:
			crew_names.append((r as ServiceRecord).short_name())
	if not crew_names.is_empty():
		rows.append(_row("CREW", ", ".join(crew_names)))
	return true



func _fill_post(f: Fob, frac: float) -> bool:
	if f.team != _ours():
		_head("OUTPOST", f.team, frac)
		_their_health(frac)
		return true
	title = "OUTPOST"
	if not f.built:
		var t = command.game.trench
		_site(float(t.work_progress(f.site_cell)) if t != null else 0.0, f.builders, 
			f.halted, Fob.crew_on() and f.builders >= Fob.CREW_MAX)
		return true
	_health(frac)
	var crates: = f.crates()
	rows.append(_row("AMMUNITION", "%d / %d" % [crates, Outpost.MAX_CRATES], 
		Dossier.Tone.BAD if crates <= 0 else (Dossier.Tone.WARN if crates <= 1 else Dossier.Tone.CALM)))
	var l: OutpostLink = f.outpost.link
	if l == null:
		rows.append(_row("TRENCH", "NONE", Dossier.Tone.WARN))
	elif not l.fed():
		rows.append(_row("FED FROM", "NOBODY, ITS BASE IS LOST", Dossier.Tone.WARN))
	else:
		rows.append(_row("FED FROM", "THE FORWARD BASE" if l.to.outpost == null else "THE OUTPOST BEHIND IT"))
		rows.append(_row("TRENCH", "DUG THROUGH") if l.done()
			else _row("TRENCH", "%d%% DUG" % int(l.progress() * 100.0), Dossier.Tone.WARN))

	if OutpostRunners.on:
		var men: = OutpostPanel.men_of(f.outpost)
		var there: = int(men.runners)
		var more: = int(men.coming)
		rows.append(_row("RUNNERS", "%d / %d%s" % [there, OutpostRunners.MAX_MEN, "  +%d" % more if more > 0 else ""], 
			Dossier.Tone.WARN if there + more == 0 else Dossier.Tone.CALM))
		if int(men.medevacs) > 0:
			rows.append(_row("MEDEVACS", "%d" % int(men.medevacs)))
	return true


func _fill_base(f: Fob) -> bool:
	if f == null or not is_instance_valid(f) or f.hp <= 0.0:
		return false
	var frac: = f.hp / maxf(f.max_hp(), 1.0)
	if f.outpost != null:
		return _fill_post(f, frac)

	var word: = "HQ" if f.og else "FORWARD BASE"
	if f.team != _ours():
		_head(word, f.team, frac)
		_their_health(frac)
		return true
	title = word
	var net = command.game.supply
	if not f.built:

		var t = command.game.trench
		_site(float(t.work_progress(f.site_cell)) if t != null else 0.0, f.builders, 
			f.halted, Fob.crew_on() and f.builders >= Fob.CREW_MAX)
		return true
	_health(frac)
	if net == null:
		return true


	var roadless: bool = net.no_road(f)
	if roadless:
		rows.append(_row("SUPPLY LINE", "NO ROAD", Dossier.Tone.WARN))
	else:
		rows.append(_row("SUPPLY LINE", "LIVE") if net.is_live(f)
			else _row("SUPPLY LINE", "ROAD CUT", Dossier.Tone.WARN))
	var crates: = f.crates()
	rows.append(_row("AMMUNITION", "%d / %d" % [crates, int(f.ammo_max())], 
		Dossier.Tone.BAD if crates <= 0 else (Dossier.Tone.WARN if crates <= 2
			else Dossier.Tone.CALM)))



	if roadless:
		rows.append(_row("LORRIES", "WAITING FOR A ROAD", Dossier.Tone.WARN))
	elif not (net.campaign_rules() and SupplyNet.front_lorry_off):
		rows.append(_row("LORRIES", "NONE", Dossier.Tone.WARN) if net.lorries_of(f) == 0
			else _row("LORRIES", "%d / %d" % [net.lorries_of(f), 1 + SupplyNet.extra_lorries()]))

	if BaseWorth.on and BaseWorth.earns(net, f):
		rows.append(_row("SUPPLY", "+%d A MINUTE  ·  %s A DELIVERY" % [roundi(BaseWorth.base_rate(net, f)), 
			BaseWorth.mult_words(float(BaseWorth.of_base(net, f).k))]))

	if SupplyNet.rule_on("--nofobdefend"):
		rows.append(_row("DEFENDERS", str(f.defenders)) if f.defenders > 0
			else _row("", "UNDEFENDED, LOST IN %d S" % int(SupplyNet.base_capture_time()), 
				Dossier.Tone.WARN))
	return true


func _fill_building(f: Facility) -> bool:
	if f == null or not is_instance_valid(f) or f.hp <= 0.0:
		return false
	var frac: = f.hp / maxf(f.max_hp(), 1.0)
	var name: = String(Facility.KIND_NAME[f.kind])
	if f.team != _ours():
		_head(name, f.team, frac)
		_their_health(frac)
		return true
	title = name
	if not f.built:

		if Facility.site_words_on:
			_site(f.site_done(), f.builders)
		else:
			rows.append(_row("", "NEEDS MEN ON IT", Dossier.Tone.WARN))
		return true
	_health(frac)
	if f.orphaned():
		rows.append(_row("", "OFFLINE, NO BASE", Dossier.Tone.WARN))
	elif not f.supplied():
		rows.append(_row("", "OFFLINE, ROAD CUT", Dossier.Tone.WARN))
	elif f.kind == Facility.Kind.RESEARCH:
		rows.append(_row("STATUS", "ONLINE"))
	elif f.queued() > 0:
		rows.append(_row("IN PRODUCTION", "%d%%" % int(round(f.progress() * 100.0)), 
			Dossier.Tone.CALM, _making(f)))
		if f.queued() > 1:
			rows.append(_row("QUEUED", str(f.queued() - 1)))
	elif f.kind != Facility.Kind.MEDIC_TENT:
		rows.append(_row("PRODUCTION", "IDLE", Dossier.Tone.QUIET))
	if f.kind == Facility.Kind.MEDIC_TENT:


		rows.append(_row("MEDEVAC", "%d / %d" % [f.medic_count(), Facility.MEDICS_PER_TENT]))
		rows.append(_row("BEING TREATED", str(f.patient_count())))
	elif f.kind != Facility.Kind.RESEARCH:
		rows.append(_row("RALLY POINT", "SET") if f.rally != Vector3.INF
			else _row("RALLY POINT", "NONE", Dossier.Tone.QUIET))
	return true
