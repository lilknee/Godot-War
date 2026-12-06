class_name SandboxNote
extends CampaignNote



















func _battle_wants_l() -> bool:
	if bool(c.game.get("locked")):
		return false
	var cl = c.game.command
	if cl == null or not is_instance_valid(cl):
		return false
	if cl.held_gunners() > 0:
		return true
	for v in cl.selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.bay != null and v.bay.aboard() > 0:
			return true
	for m in cl.selected_men:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and m.body.carrier != null:
			return true
	return false


func report_word() -> String:
	return "SANDBOX NOTE"


func log_tag() -> String:
	return "SNOTE"



func context() -> Dictionary:
	var g: Game = c.game
	var cfg: MatchConfig = g.cfg
	var gr: int = int(cfg.sandbox_ground)
	var ground: String = String(SandboxGround.NAME[gr]) if gr >= 0 and gr < SandboxGround.NAME.size()\
	else String(MatchConfig.LAYOUT_NAME[cfg.layout])
	var size: = SandboxGround.size_words(gr, _size_of(cfg, gr)) if gr >= 0 else ""
	var fighting: bool = c.fighting()
	var men: = []
	var hulls: = []
	var dead: = []
	var held: = 0
	var brains: = 0
	for t in cfg.teams:
		men.append(0)
		hulls.append(0)
		dead.append(0)
	for s in g.soldiers:
		if not is_instance_valid(s) or s.team < 0 or s.team >= cfg.teams:
			continue
		if s.dead:
			dead[s.team] += 1
		else:
			men[s.team] += 1
			if s.brain != null and is_instance_valid(s.brain):
				if s.brain.suspended:
					held += 1
				else:
					brains += 1
	for v in g.vehicles:
		if is_instance_valid(v) and not v.dead and v.team >= 0 and v.team < cfg.teams:
			hulls[v.team] += 1
	var fps: = Engine.get_frames_per_second()
	var frame_ms: = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var phys_ms: = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var sides: = []
	for t in cfg.teams:
		var a: Army = cfg.sandbox_army(t)
		sides.append({"side": String(Game.TEAM_NAME[t % Game.TEAM_NAME.size()]), 
			"army": String(Faction.NAME[Game.faction_of(t)]), "person": bool(g.human_team(t)), 
			"men": men[t], "vehicles": hulls[t], "dead": dead[t], "picked_men": a.total_men(), 
			"picked_vehicles": a.total_hulls(), "by_hand": bool(c.hand.by_hand(t)) if c.hand != null else false, 
			"goal": SandboxGoals.words(cfg, t), 
			"general": String(c.general.summary(t)) if c.general != null else ""})
	var at: Vector3 = g.view_camera().global_position if g.view_camera() != null else Vector3.ZERO
	var zoom: = float(g._cam_zoom)
	var gpu: = RenderingServer.get_video_adapter_name()
	var q = g.get("quality")
	var preset: = String(q.label()) if q != null else ""
	var px: = Quality.target_px(get_viewport())
	var view: = "the battle" if fighting else "the deployment"
	var head: = ["SANDBOX", ground]
	if size != "":
		head.append(size)
	head.append("IN THE BATTLE" if fighting else "THE DEPLOYMENT")
	head.append("%d FPS" % int(round(fps)))
	var total_men: = 0
	for n in men:
		total_men += int(n)
	var where: = "sandbox · %s%s · %s · %d men, %d brains thinking · %d fps, %.1f ms a frame · %s · zoom %.0f" % [
		ground, (" " + size) if size != "" else "", view, total_men, brains, int(round(fps)), frame_ms, preset, zoom]
	return {"head": head, "where": where, "ground": ground, "size": size, "view": view, 
		"fighting": fighting, "sides": sides, "men": men, "vehicles": hulls, "dead": dead, 
		"held": held, "brains": brains, "fps": fps, "frame_ms": snappedf(frame_ms, 0.01), 
		"physics_ms": snappedf(phys_ms, 0.01), "preset": preset, "render_px": [px.x, px.y], 
		"ai_rate": RtsSettings.i().ai_rate, "zoom": snappedf(zoom, 1.0), 
		"camera": [snappedf(at.x, 1.0), snappedf(at.z, 1.0)], 
		"ai_panel": SandboxMind.summary(g), 
		"machine": {"os": OS.get_name(), "version": OS.get_version(), "cpu": OS.get_processor_name(), 
			"cores": OS.get_processor_count(), "gpu": gpu}, 
		"build": BuildStamp.VERSION if BuildStamp.VERSION != "" else "source"}


static func _size_of(cfg: MatchConfig, gr: int) -> int:
	if gr == SandboxGround.Ground.TOWNS:
		return cfg.village_size
	if gr == SandboxGround.Ground.FARMS:
		return cfg.farm_size
	return 0



func notes_path() -> String:
	if PlayLog.on and PlayLog.path != "":
		return PlayLog.path.get_base_dir().path_join(
			PlayLog.path.get_file().get_basename().replace("play_", "snotes_") + ".jsonl")
	return "user://sandbox/notes/snotes.jsonl"




func _save_war() -> String:
	var notes: = notes_path()
	var path: = notes.get_base_dir().path_join("%s_%d.json" % [
		notes.get_file().get_basename().replace("snotes_", "snote_"), sent_n])
	var g: Game = c.game
	var cfg: MatchConfig = g.cfg
	var units: = []
	for t in cfg.teams:
		var row: = []
		for u in (Sandbox._live(c.units[t]) if t < c.units.size() else []):
			var p: Vector3 = u.global_position
			row.append([Sandbox._tag(u), snappedf(p.x, 0.1), snappedf(p.z, 0.1)])
		units.append(row)
	var armies: = []
	for t in cfg.teams:
		armies.append(cfg.sandbox_army(t).to_dict())
	var rec: = {"ground": SandboxGround.id_of(int(cfg.sandbox_ground)) if int(cfg.sandbox_ground) >= 0 else "", 
		"layout": cfg.layout, "style": cfg.style, "seed": cfg.map_seed, "factions": cfg.factions.duplicate(), 
		"spectator": cfg.spectator, "versus": cfg.versus, "armies": armies, 
		"spawns": cfg.sandbox_spawns.map( func(p): return [p.x, p.z] if p != Vector3.INF else []), 
		"poses": cfg.sandbox_poses.duplicate(true), "by_hand": cfg.sandbox_by_hand.duplicate(), 
		"goals": cfg.sandbox_goals.duplicate(true), "units_now": units}
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(JSON.stringify(rec))
	f.close()
	var dir: = DirAccess.open(path.get_base_dir())
	if dir != null:
		var kept: Array = []
		for fn in dir.get_files():
			if fn.begins_with("snote_") and fn.ends_with(".json"):
				kept.append(fn)
		kept.sort_custom( func(a, b): return String(a).naturalnocasecmp_to(String(b)) < 0)
		while kept.size() > KEEP_WARS:
			dir.remove(String(kept.pop_front()))
	return path
