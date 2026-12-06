class_name SkirmishNote
extends CampaignNote




























static var offered: bool = not UserArgs.args.has("--noskirmishnote")






static var old_mode_note: = UserArgs.args.has("--oldmodenote")

const HELD_NAMED: = 8


var game: Game = null

var live: = 0




static func for_match(g) -> bool:
	if not offered or not CampaignNote.enabled or g == null or not is_instance_valid(g):
		return false
	var cfg = g.get("cfg")
	if cfg == null or bool(cfg.backdrop):
		return false
	if int(cfg.mode) == MatchConfig.Mode.RTS:
		return true

	return not old_mode_note and int(cfg.mode) == MatchConfig.Mode.HUNT




static func attach(g: Game, host: Node) -> SkirmishNote:
	if host == null or not for_match(g):
		return null
	var n: = SkirmishNote.new()
	n.game = g
	n.setup(n)
	n.name = "SkirmishNote"
	host.add_child(n)
	if NetNoteTest.on:
		NetNoteTest.start(n)
	return n



static func of(g: Game) -> SkirmishNote:
	if g == null or g.supply == null or not is_instance_valid(g.supply):
		return null
	return g.supply.get_node_or_null(^"SkirmishNote") as SkirmishNote


func report_word() -> String:
	return "%s NOTE" % mode_word()



func mode_word() -> String:

	if MatchConfig.lab_word != "" and load("res://scripts/modes/sim_lab.gd").note_word() != "":
		return String(load("res://scripts/modes/sim_lab.gd").note_word())
	if game == null or game.cfg == null or int(game.cfg.mode) == MatchConfig.Mode.RTS:
		return "SKIRMISH"
	return String(game.cfg.mode_word())


func log_tag() -> String:
	return "RNOTE"




static func map_words(g: Game) -> Array:
	var cfg: MatchConfig = g.cfg
	var gr: = int(cfg.sandbox_ground)
	if gr >= 0 and gr < SandboxGround.NAME.size():
		return [String(SandboxGround.NAME[gr]), SandboxGround.size_words(gr, SandboxNote._size_of(cfg, gr))]
	return [String(TesterMenu.MAP_NAME[clampi(g.tester_map, 0, TesterMenu.MAP_NAME.size() - 1)]), 
		String(cfg.scale_label())]



func context() -> Dictionary:
	var g: = game
	var cfg: MatchConfig = g.cfg
	var net: SupplyNet = g.supply if g.supply != null and is_instance_valid(g.supply) else null
	var teams: = int(cfg.teams)
	var men: = []
	var hulls: = []
	var dead: = []
	for t in teams:
		men.append(0)
		hulls.append(0)
		dead.append(0)
	for s in g.soldiers:
		if not is_instance_valid(s) or s.team < 0 or s.team >= teams:
			continue
		if s.dead:
			dead[s.team] += 1
		else:
			men[s.team] += 1
	for v in g.vehicles:
		if is_instance_valid(v) and not v.dead and v.team >= 0 and v.team < teams:
			hulls[v.team] += 1
	var sides: = []
	var side_words: = PackedStringArray()
	for t in teams:
		var row: = {"side": PlayLog.side(t), 
			"army": String(Faction.NAME[clampi(Game.faction_of(t), 0, Faction.NAME.size() - 1)]), 
			"person": bool(g.human_team(t)), "men": men[t], "vehicles": hulls[t], "dead": dead[t]}
		var w: = "%s %d men %d hulls" % [PlayLog.side(t), men[t], hulls[t]]
		if net != null:
			var bases: = 0
			var sheds: = 0
			for f in net.fobs:
				if is_instance_valid(f) and f.team == t and f.built:
					bases += 1
			for f in net.facilities:
				if is_instance_valid(f) and f.team == t and f.built:
					sheds += 1
			row["bases"] = bases
			row["sheds"] = sheds
			row["supply"] = int(net.balance(t))
			row["manpower"] = int(net.men(t))
			w += ", supply %d" % int(net.balance(t))
		sides.append(row)
		side_words.append(w)
	var held_men: = 0
	var held: = []
	var cl = g.command
	if cl != null and is_instance_valid(cl):
		for m in cl.selected_men:
			if m != null and is_instance_valid(m):
				held_men += 1
		for v in cl.selected_vehicles:
			if is_instance_valid(v) and held.size() < HELD_NAMED:
				held.append(PlayLog.thing(v))
	var secs: = int(g._round_t)
	var clock: = "%d:%02d" % [floori(secs / 60.0), secs % 60]
	var how: = "single player"
	var how_word: = ""
	if Net.role != Net.Role.OFF:
		how_word = "VERSUS" if cfg.versus else "CO-OP"
		how = ("joined " if Net.is_client() else "hosting ") + how_word
	if cfg.spectator:
		how += ", watching the AI play"
	var mw: = map_words(g)
	var map: = String(mw[0])
	var size: = String(mw[1])
	var fps: = Engine.get_frames_per_second()
	var frame_ms: = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var phys_ms: = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var q = g.get("quality")
	var preset: = String(q.label()) if q != null else ""
	var px: = Quality.target_px(get_viewport())
	var cam: Vector3 = g.camera_focus()
	var zoom: = float(g._cam_zoom)
	var view: = "the end screen" if g.match_over else "the battle"

	var head: = [mode_word(), map]
	if size != "":
		head.append(size)
	head.append(clock)

	var wave: = -1
	if Defend.on and Defend.i != null and is_instance_valid(Defend.i):
		wave = int(Defend.i.wave)
		head.append("WAVE %d" % wave)
	if how_word != "":
		head.append(how_word)
	if g.match_over:
		head.append("MATCH OVER")
	head.append("%d FPS" % int(round(fps)))
	var where: = "%s · %s%s · m%s%s · %s · %s · %d fps, %.1f ms a frame · %s · camera %.0f,%.0f zoom %.0f" % [
		mode_word().to_lower(), map, (" " + size) if size != "" else "", clock, 
		(" · wave %d" % wave) if wave >= 0 else "", how, " v ".join(side_words), int(round(fps)), frame_ms, 
		preset, cam.x, cam.z, zoom]
	return {"head": head, "where": where, "map": map, "size": size, "mode": mode_word(), "wave": wave, 
		"layout": String(MatchConfig.LAYOUT_NAME[clampi(int(cfg.layout), 0, MatchConfig.LAYOUT_NAME.size() - 1)]), 
		"style": String(MatchConfig.STYLE_NAME[clampi(int(cfg.style), 0, MatchConfig.STYLE_NAME.size() - 1)]), 
		"seed": int(cfg.map_seed), "clock": clock, "match_s": snappedf(float(g._round_t), 0.1), "view": view, 
		"how": how, "versus": bool(cfg.versus), "spectator": bool(cfg.spectator), "fog": bool(cfg.rts_fog), 
		"player_side": PlayLog.side(int(g.player_team)), "sides": sides, "held_men": held_men, "held": held, 
		"fps": fps, "frame_ms": snappedf(frame_ms, 0.01), "physics_ms": snappedf(phys_ms, 0.01), 
		"preset": preset, "render_px": [px.x, px.y], "zoom": snappedf(zoom, 1.0), 
		"camera": [snappedf(cam.x, 1.0), snappedf(cam.z, 1.0)], 
		"machine": {"os": OS.get_name(), "version": OS.get_version(), "cpu": OS.get_processor_name(), 
			"cores": OS.get_processor_count(), "gpu": RenderingServer.get_video_adapter_name()}, 
		"build": BuildStamp.VERSION if BuildStamp.VERSION != "" else "source"}



func notes_path() -> String:
	if PlayLog.on and PlayLog.path != "":
		return PlayLog.path.get_base_dir().path_join(
			PlayLog.path.get_file().get_basename().replace("play_", "rnotes_") + ".jsonl")
	return "user://skirmish/notes/rnotes.jsonl"




func _save_war() -> String:
	return ""
