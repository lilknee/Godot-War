class_name NetGame
extends Node











































const SNAP_HZ: = 20.0


const INTERP_US: = 110000
const RING: = 10
const LOG_MAX: = 60000
const DEFAULT_TEST_S: = 40.0
const CFG_PATH: = "user://net.cfg"

enum Ev{SPAWN_S = 1, DESPAWN = 2, RETIRE = 3, SINK = 4, SHOT = 5, 
	EXPLOSION = 6, CRUSH = 7, SOUND = 8, FORCE = 9}
enum Kind{SOLDIER = 1}
enum Note{REPORT = 1, SHOOT = 2}

var game: Game



var mute: = 0


var sent_shots: = 0
var sent_blasts: = 0
var sent_crushes: = 0
var applied_shots: = 0
var applied_blasts: = 0
var applied_crushes: = 0


var sent_struck: = 0
var applied_struck: = 0
var applied_world: = 0



var snaps_read: = 0
var snaps_misread: = 0
var _misread_told: = false

var _ids: = {}
var _force_sent: = {}
var _objs: = {}
var _next_id: = 1
var _pending: Array = []
var _log: Array = []
var _fp_cache: = {}
var _tick_usec: = 0
var _snap_acc: = 0.0
var _snap_due: = false
var _seq: = 0
var _told_retired: = {}
var _told_sink: = {}
var _live: = false

var _solo_stated: = false
var _solo_started: = false
var _rings: = {}
var _queue: Array = []
var _last: = {}
var _last_mask: = {}
var _last_rt: = 0
var _cls_cache: = {}
var _in_net_match: = false


var _intro_due: = false








var _menu_port: = Net.PORT
var _modetest: = false
var _modetest_t: = 0.0
var _modetest_step: = 0
var _rematch: = false
var _rematch_t: = -1.0
var _rematch_done: = false

var _menu_note: = ""
var _menu_note_until: = 0
var _schema_checked: = false
var _menu: TesterMenu = null
var _overlay_layer: CanvasLayer = null

var _status: NetStatusLine = null
var _overlay: Label = null
var _overlay_t: = 0.0
var _log_on: = false
var _stat_t: = 0.0


var _test_s: = 0.0
var _test_child: = false
var _test_pid: = -1
var _test_t0: = -1
var _test_hist: = {}
var _test_box: = {}

var _test_box_t: Array = []
var _test_box_every: = 0

var _test_pending: Array = []

var _test_late: = 0.0


var _test_slow_catchup: = 0.0



var _test_tester: = false
var _test_tester_map: = 0



var _test_auto: = false






var _test_hand: = false




var _test_drown: = UserArgs.args.has("--nettest-drown")
var _test_drowned: = false





var _test_free: = UserArgs.args.has("--nettest-free")
var _test_freed: = false




var _test_take: = UserArgs.args.has("--nettest-take")
var _test_taken: = false
var _test_drown_n: = 0






var _test_handup: = UserArgs.args.has("--nettest-handup")
var _handup_staged: = false
var _handup_n: = 0






var _test_rope: = UserArgs.args.has("--nettest-rope")
var _rope_staged: = false
var _rope_n: = 0







var _test_pass: = UserArgs.args.has("--nettest-trenchpass")
var _test_passed: = false
var _pass_pairs: = 0





var _test_prone: = UserArgs.args.has("--nettest-prone")



var _test_panic: = UserArgs.args.has("--nettest-panic")



var _test_jam: = UserArgs.args.has("--nettest-jam")
var _jam_staged: = false





var _test_nestlip: = UserArgs.args.has("--nettest-nestlip")
var _nestlip_staged: = false
var _nestlip_man: Soldier = null
var _nestlip_why: = ""


var _nestlip_nest: MgNest = null
var _nestlip_was_on: = false
var _nestlip_freed: = false
var _nestlip_back: = false
var _nestlip_back_y: = INF
var _nestlip_said: = 0
var _nestlip_say_at: = 0





var _test_ktake: = UserArgs.args.has("--nettest-covertake")
var _ktake_men: Array = []
var _ktake_slots: Array = []
var _ktake_staged: = false
var _ktake_freed: = false
var _prone_men: Array[Soldier] = []
var _prone_stage: = 0
var _hand_stage: = 0
var _hand_at: = 0
var _hand_men: = 0
var _hand_yaws: = {}




var _test_byhand: = false
var _byhand_grades: = 0
var _byhand_drop_men: = -1

var _byhand_joiner_men: = 0


var _byhand_preset: = {}
var _test_played: = false
var _test_var_n: = 0
var _test_var_ok: = 0
var _test_var_said: = 0
var _test_var_late: = {}
var _test_var_stuck: = 0



var _follow_cam: = false
var _cam_ring: Array = []
var _cam_took: = false




const SHOT_EVERY: = 5.0
var _shots_dir: = ""
var _shot_t: = 0.0
var _shot_seq: = 0
var _shot_at: Array = []


var _netmenu: = ""
var _menu_tick_t: = 0.0






const CHATTEST_CHECKS: = 15
var _chattest: = false
var _chattest_t: = -1.0
var _chattest_step: = 0
var _chattest_pivot: = Vector3.ZERO
var _chattest_passed: = 0
var _chattest_ran: = 0

var _chat: ChatBox = null
var _roster: TeamRoster = null
var _no_chat: = false

var _test_chat: Array = []
var _test_chat_sent: = false



var _test_punch: = false
var _test_return_written: = false
var _test_let_in_ms: = -1
var _test_return_code: = ""
var _test_counts: Array = []
var _test_err: Array = []
var _test_err_walk: Array = []
var _test_err_stand: Array = []
var _test_stand_said: = 0
var _test_lag_walk: Array = []
var _test_err_aboard: Array = []
var _test_err_afoot: Array = []
var _test_reports: = 0
var _test_report_t: = 0.0
var _test_box_n: = 0
var _test_box_ok: = 0



var _test_box_pre_n: = 0
var _test_box_pre_ok: = 0
var _test_last: Dictionary = {}
var _test_last_sent: Array = []


var parts: Array[NetPart] = []

var nuke: NetNuke = null
var vehicles_part: NetVehicles
var works: NetWorks
var command: NetCommand

var medical: NetMedical

var tunnel: NetTunnel

var blood: NetBlood

const LOBBY_HOST: = preload("res://scripts/core/lobby_host.gd")


const NET_HELMET: = preload("res://scripts/core/net_helmet.gd")
var helmet: NetPart = null

const NET_AID: = preload("res://scripts/core/net_aid.gd")


const NET_BODY: = preload("res://scripts/core/net_body.gd")

const NET_ATGM: = preload("res://scripts/core/net_atgm.gd")
const NET_PENS: = preload("res://scripts/core/net_pens.gd")

const NET_RECON: = preload("res://scripts/core/net_recon.gd")

const NET_HOWITZER: = preload("res://scripts/core/net_howitzer.gd")

const NET_BLAST: = preload("res://scripts/core/net_blast.gd")

const NET_MASTS: = preload("res://scripts/core/net_masts.gd")
const NET_POST_RUNNERS: = preload("res://scripts/core/net_post_runners.gd")

const NET_GARRISON: = preload("res://scripts/core/net_garrison.gd")

const NET_INDUSTRY: = preload("res://scripts/core/net_industry.gd")
const NET_GLASS: = preload("res://scripts/core/net_glass.gd")

const NET_VGLASS: = preload("res://scripts/core/net_village_glass.gd")

const NET_VDOORS: = preload("res://scripts/core/net_village_doors.gd")

const NET_PARL: = preload("res://scripts/core/net_parl.gd")

const NET_FLAK_KILL: = preload("res://scripts/core/net_flak_kill.gd")


const NET_CANNON_HIT: = preload("res://scripts/core/net_cannon_hit.gd")
const CANNON_HIT_FX: = preload("res://scripts/fx/cannon_hit_fx.gd")

const NET_UNIT_MARKS: = preload("res://scripts/core/net_unit_marks.gd")


const NET_FLOOR_VIEW: = preload("res://scripts/core/net_floor_view.gd")

const NET_UI_APART: = preload("res://scripts/core/net_ui_apart.gd")

const NET_FLAK: = preload("res://scripts/core/net_flak.gd")

const NET_DIGGER: = preload("res://scripts/core/net_digger.gd")

const NET_START_BASE: = preload("res://scripts/core/net_start_base.gd")


const NET_ERA: = preload("res://scripts/core/net_era_test.gd")


const NET_DEBRIS: = preload("res://scripts/core/net_debris_test.gd")

const NET_ROOM_SMOKE: = preload("res://scripts/core/net_room_smoke_test.gd")


const NET_HOUSE_HIT: = preload("res://scripts/core/net_house_hit_test.gd")

const NET_BUILDING_FIRE: = preload("res://scripts/core/net_building_fire_test.gd")

const NET_ROOM_BLAST: = preload("res://scripts/core/net_room_blast_test.gd")

const NET_SANDBOX_BUILD: = preload("res://scripts/core/net_sandbox_build.gd")

const NET_SCUD: = preload("res://scripts/core/net_scud.gd")

const NET_IED: = preload("res://scripts/core/net_ied.gd")

const NET_SEATS: = preload("res://scripts/core/net_seats.gd")

const NET_ASSAULT: = preload("res://scripts/core/net_assault.gd")


const NET_HULL_WALK: = preload("res://scripts/core/net_hull_walk.gd")


const NET_DECK_MOUNT: = preload("res://scripts/core/net_deck_mount.gd")
var body: NetPart = null
var _kind_part: = {}


var _soldier_iids: = {}


var campaign_part: NetCampaign = null

var views_part: NetViews = null

var _snap_seq_seen: = 0

var smooth: = NetSmooth.new()

var _test_box_said: = false


var _lobby_host_pending: = false
var _lobby_seats_wanted: = 0
var _lobby_hold_t: = 0.0
const LOBBY_HOLD_S: = 120.0

var _far_phase: = 0


func setup(g: Game) -> void :
	game = g
	name = "NetGame"
	process_mode = Node.PROCESS_MODE_ALWAYS


	process_physics_priority = -60

	process_priority = 10
	var s: = Net.ensure(self)

	s.host_versus = game.cfg.versus
	s.describe_match = describe_match
	s.fingerprint = fingerprint
	s.match_offered.connect(_on_match_offered)
	s.match_ended.connect(_on_match_ended)
	s.client_live.connect(_on_client_live)

	s.seated_late.connect( func(t: int) -> void :
		var r = game.get("royale")
		if r != null and is_instance_valid(r) and r.has_method("person_joined"):
			r.person_joined(t))
	s.closed.connect(_on_closed)
	s.status.connect( func(_t: String) -> void : _refresh_menu())
	s.peers_changed.connect(_refresh_menu)
	s.client_left.connect(_on_client_left)
	s.refused.connect( func(_id: int, r: String) -> void :
		print("[net] turned a player away: %s" % r))
	s.team_of = _chat_team
	s.chat.connect(_on_chat_line)
	s.handlers[Net.Msg.SNAP] = _on_snap
	s.handlers[Net.Msg.EVENTS] = _on_events
	s.handlers[Net.Msg.STATE] = _on_state
	s.handlers[Net.Msg.NOTE] = _on_note

	campaign_part = NetCampaign.new()
	campaign_part.setup(self)
	if NetLobby.i != null:
		NetLobby.i.starting.connect(_lobby_starting)
		NetLobby.i.ready_to_join.connect(_lobby_ready)
		NetLobby.i.changed.connect(_refresh_menu)

	LOBBY_HOST.inputs = _lobby_inputs
	LOBBY_HOST.able = _lobby_able
	vehicles_part = NetVehicles.new()
	works = NetWorks.new()
	command = NetCommand.new()
	medical = NetMedical.new()
	tunnel = NetTunnel.new()
	blood = NetBlood.new()
	parts.append(vehicles_part)


	parts.append(NetCityCars.new())


	parts.append(NET_INDUSTRY.new())

	parts.append(NET_GLASS.new())

	parts.append(NET_VGLASS.new())

	parts.append(NET_VDOORS.new())

	parts.append(NET_PARL.new())


	parts.append(NET_FLAK_KILL.new())

	parts.append(NET_CANNON_HIT.new())
	parts.append(works)
	parts.append(command)
	parts.append(medical)
	parts.append(tunnel)
	parts.append(blood)

	parts.append(NetVeterans.new())

	parts.append(NetCrates.new())

	nuke = NetNuke.new()
	parts.append(nuke)

	helmet = NET_HELMET.new()
	parts.append(helmet)

	parts.append(NET_AID.new())

	body = NET_BODY.new()
	parts.append(body)

	parts.append(NET_ATGM.new())

	parts.append(NET_PENS.new())

	parts.append(NET_RECON.new())

	parts.append(NET_HOWITZER.new())

	parts.append(NET_BLAST.new())

	parts.append(NET_MASTS.new())


	parts.append(NET_POST_RUNNERS.new())

	parts.append(NET_UNIT_MARKS.new())

	parts.append(NET_GARRISON.new())

	parts.append(NET_FLAK.new())
	parts.append(NET_DIGGER.new())

	parts.append(NET_ERA.new())

	parts.append(NET_DEBRIS.new())

	parts.append(NET_ROOM_SMOKE.new())

	parts.append(NET_HOUSE_HIT.new())

	parts.append(NET_BUILDING_FIRE.new())

	parts.append(NET_ROOM_BLAST.new())

	parts.append(NetRoster.new())

	parts.append(NetSupplyDrops.new())

	parts.append(NetBaseAirdrop.new())

	parts.append(NetParaDrop.new())

	parts.append(NetMedevac.new())

	parts.append(NetPause.new())

	parts.append(NetColours.new())
	parts.append(NetRoyale.new())
	parts.append(NetHunt.new())
	parts.append(NetDefend.new())
	parts.append(NetDefendWarn.new())


	parts.append(preload("res://scripts/core/net_lip.gd").new())


	parts.append(preload("res://scripts/core/net_crouch.gd").new())


	parts.append(preload("res://scripts/core/net_takes.gd").new())

	parts.append(NetConquest.new())

	parts.append(NetThreeSides.new())

	parts.append(NET_SEATS.new())

	parts.append(NetBlackFog.new())
	parts.append(NET_START_BASE.new())
	parts.append(NET_SANDBOX_BUILD.new())

	parts.append(NET_SCUD.new())

	parts.append(NET_IED.new())

	views_part = NetViews.new()
	parts.append(views_part)

	parts.append(NET_ASSAULT.new())

	parts.append(preload("res://scripts/core/net_assault_plan.gd").new())


	parts.append(preload("res://scripts/core/net_ride_test.gd").new())

	parts.append(NET_HULL_WALK.new())

	parts.append(NET_DECK_MOUNT.new())

	parts.append(preload("res://scripts/core/net_alerts.gd").new())


	parts.append(NET_FLOOR_VIEW.new())


	parts.append(NET_UI_APART.new())


	parts.append(preload("res://scripts/core/net_limp.gd").new())

	parts.append(preload("res://scripts/core/net_scout_drone.gd").new())


	parts.append(preload("res://scripts/core/net_rifle_smoke.gd").new())


	parts.append(preload("res://scripts/core/net_strike_mix.gd").new())
	for p in parts:
		p.setup(self)
		for k in p.kinds():
			_kind_part[k] = p
	s.handlers[Net.Msg.ORDER] = func(from: int, b: StreamPeerBuffer) -> void :
		command.on_order(from, b)
	FpvPilot.install(self, s)
	NetSoldier.resolver = func(id: int) -> Object: return _obj(id)
	NetSoldier.ider = func(o: Object) -> int: return int(_ids.get(o.get_instance_id(), 0))
	var args: = UserArgs.args
	_log_on = args.has("--log")
	var port: = Net.PORT
	var join: = ""
	var host: = false
	for a in args:
		if a == "--host":
			host = true
		elif a.begins_with("--port="):
			port = int(a.get_slice("=", 1))
			_menu_port = port
		elif a.begins_with("--join="):
			join = a.get_slice("=", 1)
		elif a.begins_with("--netname="):
			s.my_name = a.get_slice("=", 1)
		elif a == "--nettest":
			_test_s = DEFAULT_TEST_S
			host = true
		elif a.begins_with("--nettest="):
			_test_s = maxf(float(a.get_slice("=", 1)), 5.0)
			host = true
		elif a == "--nettest-child":
			_test_child = true
		elif a.begins_with("--nettest-late="):
			_test_late = float(a.get_slice("=", 1))
		elif a.begins_with("--nettest-slowcatchup="):
			_test_slow_catchup = maxf(float(a.get_slice("=", 1)), 0.0)
		elif a == "--nettest-tester":
			_test_tester = true
		elif a.begins_with("--nettest-tester="):
			_test_tester = true
			_test_tester_map = int(a.get_slice("=", 1))
		elif a == "--nettest-auto":
			_test_tester = true
			_test_auto = true
		elif a == "--nettest-auto=hand":
			_test_tester = true
			_test_auto = true
			_test_hand = true
		elif a == "--nettest-auto=byhand":
			_test_tester = true
			_test_auto = true
			_test_hand = true
			_test_byhand = true
		elif a == "--netcam":
			_follow_cam = true
		elif a == "--netrematch":
			_rematch = true
		elif a == "--nettest-punch":
			_test_punch = true
		elif a == "--nochat":
			_no_chat = true
		elif a == "--chattest":
			_chattest = true
		elif a == "--netmodetest":
			_modetest = true
		elif a.begins_with("--netmenu="):
			_netmenu = a.get_slice("=", 1)
		elif a.begins_with("--netshots="):
			_shots_dir = a.get_slice("=", 1)
			DirAccess.make_dir_recursive_absolute(_shots_dir)




	var rr: = ReplayRec.new()
	add_child(rr)
	rr.setup(game, self)
	if ReplayPlay.active:
		var rp: = ReplayPlay.new()
		add_child(rp)
		if rp.setup(game):
			game._skip_menu = false
			rp.start.call_deferred()
		else:
			rp.queue_free()
	if join != "":

		game._skip_menu = false
	if host or join != "":
		flags_host_due = host and join == ""
		_start_from_flags.call_deferred(host, join, port)




var flags_host_due: = false


func _start_from_flags(host: bool, join: String, port: int) -> void :
	_check_schema()
	if join != "":
		Net.session.join(join, port)
	elif host:
		Net.session.host_versus = game.cfg.versus



		var upnp: = UserArgs.args.has("--upnp") and _test_s <= 0.0

		var stun: = UserArgs.args.has("--stun") or upnp
		if _test_punch:
			DirAccess.remove_absolute(_test_return_path(port))
		var hosting: bool = Net.session.host(port, upnp, stun) == OK

		flags_host_due = false
		if hosting and NET_START_BASE.START_BASE.owed:
			NET_START_BASE.START_BASE.lay(game)
		if hosting and game.bunkers_owed:
			game.bunkers_owed = false
			game._place_point_bunkers()
		if hosting and _test_s > 0.0:
			if _test_late > 0.0:
				print("[nettest] host: the joiner comes %.0f s late" % _test_late)
				get_tree().create_timer(_test_late, true).timeout.connect(
					_test_spawn_child.bind(port))
			else:
				_test_spawn_child(port)




func _check_schema() -> void :
	if _schema_checked:
		return
	_schema_checked = true
	NetSoldier.build_clips(game)
	var missing: = NetSoldier.missing_fields()
	if not missing.is_empty():
		push_warning("[net] NetSoldier names fields Soldier does not have: %s"
			%", ".join(missing))





func describe_match() -> Dictionary:
	if game.arena == null or game.cfg == null or game.cfg.backdrop or game._menu_backdrop:
		return {}






	if game.cfg.mode == MatchConfig.Mode.CAMPAIGN and not NetCampaign.offered(game.cfg):
		return {}
	return {
		"cfg": _dump(game.cfg), 
		"rts": _dump(RtsSettings.i()), 
		"statics": _statics(), 
		"round": game.round_no, 




		"armies": _armies(game.cfg), 
	}


static func _armies(c: MatchConfig) -> Array:
	var out: Array = []
	for a in c.sandbox_armies:
		out.append((a as Army).to_dict() if a is Army else {})
	return out





func fingerprint() -> Dictionary:
	if Net.is_host() and not _fp_cache.is_empty():
		return _fp_cache
	return fingerprint_now()





func refresh_spawn_print() -> void :
	if not Net.is_host() or _fp_cache.is_empty() or game.arena == null:
		return
	_fp_cache["spawns"] = _spawns_print(game.arena)


static func _spawns_print(a: Arena) -> String:
	var sv: = PackedFloat32Array()
	for p: Vector3 in a.spawns:
		sv.append(snappedf(p.x, 0.05))
		sv.append(snappedf(p.z, 0.05))
	return "%x" % hash(sv)


func fingerprint_now() -> Dictionary:
	var a: Arena = game.arena
	if a == null:
		return {}
	var fp: = {}
	fp["size"] = "%.1f" % a.half
	fp["boxes"] = boxes_hash(a)
	var hv: = PackedFloat32Array()
	for b in a.buildings:
		if b == null:
			continue
		hv.append(snappedf(b.centre.x, 0.05))
		hv.append(snappedf(b.centre.z, 0.05))
	fp["houses"] = "%d:%x" % [a.buildings.size(), hash(hv)]
	fp["spawns"] = _spawns_print(a)
	if a.plan != null:
		var tv: = PackedFloat32Array()
		for t: Vector3 in a.plan.towns:
			tv.append(snappedf(t.x, 0.05))
			tv.append(snappedf(t.z, 0.05))
		fp["towns"] = "%d:%x" % [a.plan.towns.size(), hash(tv)]
	return fp




static func boxes_hash(a: Arena, upto: = -1) -> String:
	var v: = PackedInt32Array()
	var live: = 0
	var n: int = a.boxes.size() if upto < 0 else mini(upto, a.boxes.size())
	for i in n:
		var b: Dictionary = a.boxes[i]
		if b.dead:
			v.append( - i - 1)
			continue
		live += 1
		var c: Vector3 = b.center
		var z: Vector3 = b.size
		v.append(roundi(c.x * 20.0))
		v.append(roundi(c.y * 20.0))
		v.append(roundi(c.z * 20.0))
		v.append(roundi(z.x * 20.0))
		v.append(roundi(z.y * 20.0))
		v.append(roundi(z.z * 20.0))
	return "%d/%d:%x" % [live, n, hash(v)]




const VHOUSE: = preload("res://scripts/world/village_house.gd")


func _statics() -> Dictionary:
	return {
		"corridor_cull": Arena.corridor_cull, 
		"town_count_override": Arena.town_count_override, 
		"village_backdrop": VillagePlan.backdrop, 
		"trench_runs": TrenchRuns.enabled, 
		"trench_brush": TrenchBrush.enabled, 
		"planting": TerrainProps.planting_on, 
		"no_dunes": GroundStyle.no_dunes, 
		"shore_plants": WaterNet.shore_plants, 
		"town_flag": TownFlag.enabled, 




		"manpower": SupplyNet.manpower_enabled(), 
		"points": CapturePoints.enabled(), 


		"conquest_off": RtsConquest.off, 

		"conquest_old": RtsConquest.old_rules, 

		"conquest_flags": RtsConquest.flags_wanted(), 

		"colour_picks": PlayerColour.picks_text(PlayerColour.picked), 
		"skirmish_crop": OneMapFront.skirmish_crop_on, 



		"mp": [RtsSettings.i().mp_start, RtsSettings.i().mp_refill, RtsSettings.i().mp_max, 
			RtsSettings.i().mp_point_bonus], 

		"stone_walls": StoneWalls.enabled, 


		"old_parapet": BuildingGen.old_parapet, 

		"old_stair_head": BuildingGen.old_stair_head, 

		"old_roof_places": BuildingGen.old_roof_places, 

		"old_deck_walk": RoofWalk.old_things, 

		"old_stair_foot": BuildingGen.old_stair_foot, 

		"old_neighbour_walls": DesertVillages.old_neighbour_walls, 

		"old_para_line": BuildingGen.old_para_line, 

		"old_landing": RoofTerrace.old_landing, 

		"old_roof_clutter": BuildingProps.old_roof_clutter, 

		"city_infill_off": DesertTownDress.infill_off, 

		"market_square": MarketSquare.on, 
		"city_palms": TerrainProps.city_palms, 

		"young_palms": TerrainProps.young_palms, 

		"old_porch": DesertVillages.old_porch, 


		"old_far_piece": Arena.old_far_piece, 
		"old_half_house": Game.old_half_house, 


		"old_town_trees": TerrainProps.old_town_trees, 
		"old_town_layout": VillagePlan.old_layout, 
		"old_town_spawns": VillagePlan.old_town_spawns, 
		"town_park": VillagePlan.park_on, 


		"point_sites": PointSites.enabled, 


		"point_look": PointSites.look, 

		"barn": Barn.on, 

		"village_house": VHOUSE.on, 

		"village_thin": VHOUSE.thin_on, 


		"onemap_flags": OneMapFlags.on, 

		"towns_ground": CampaignTownGround.on, 




		"red_fob": Faction.red_fob, 






		"fob_cap": SupplyNet.rule_on("--nofobcap"), 
		"fob_relink": SupplyNet.rule_on("--nofobrelink"), 
		"base_caps": [RtsSettings.i().base_cap_standard, RtsSettings.i().base_cap_large, 
			RtsSettings.i().base_cap_huge], 


		"skirmish_reach": IndirectReach.skirmish_reach_on, 


		"skirmish_balance": FogEyes.SKIRMISH_BALANCE.allowed, 
		"no_bare_country": game._no_bare_country, 
		"no_front": game._no_front, 


		"no_edge_spawn": game._no_edge_spawn, 
		"dig_at": game._dig_at, 
		"paint_at": game._paint_at, 
	}


func _apply_statics(d: Dictionary) -> void :
	Arena.corridor_cull = bool(d.get("corridor_cull", Arena.corridor_cull))
	Arena.town_count_override = int(d.get("town_count_override", 0))
	VillagePlan.backdrop = bool(d.get("village_backdrop", false))
	TrenchRuns.enabled = bool(d.get("trench_runs", TrenchRuns.enabled))
	TrenchBrush.enabled = bool(d.get("trench_brush", TrenchBrush.enabled))
	TerrainProps.planting_on = bool(d.get("planting", TerrainProps.planting_on))
	GroundStyle.no_dunes = bool(d.get("no_dunes", GroundStyle.no_dunes))
	WaterNet.shore_plants = bool(d.get("shore_plants", WaterNet.shore_plants))
	TownFlag.enabled = bool(d.get("town_flag", TownFlag.enabled))
	SupplyNet._mp_off = 0 if bool(d.get("manpower", true)) else 1
	CapturePoints._off = 0 if bool(d.get("points", true)) else 1
	RtsConquest.off = bool(d.get("conquest_off", false))
	RtsConquest.old_rules = bool(d.get("conquest_old", false))
	RtsConquest.wire_flags = int(d.get("conquest_flags", -1))
	PlayerColour.picked = PlayerColour.picks_from(str(d.get("colour_picks", "")))
	OneMapFront.skirmish_crop_on = bool(d.get("skirmish_crop", true))
	var mp: Array = d.get("mp", [])
	if mp.size() == 4:
		RtsSettings.i().mp_start = float(mp[0])
		RtsSettings.i().mp_refill = float(mp[1])
		RtsSettings.i().mp_max = float(mp[2])
		RtsSettings.i().mp_point_bonus = float(mp[3])
	StoneWalls.enabled = bool(d.get("stone_walls", true))
	TerrainProps.old_town_trees = bool(d.get("old_town_trees", false))

	TerrainProps.city_palms = bool(d.get("city_palms", true))
	TerrainProps.young_palms = bool(d.get("young_palms", true))

	MarketSquare.on = bool(d.get("market_square", true))
	VillagePlan.old_layout = bool(d.get("old_town_layout", false))
	VillagePlan.old_town_spawns = bool(d.get("old_town_spawns", false))
	VillagePlan.park_on = bool(d.get("town_park", true))

	BuildingGen.old_roof_places = bool(d.get("old_roof_places", false))

	RoofWalk.old_things = bool(d.get("old_deck_walk", false))
	BuildingGen.old_stair_foot = bool(d.get("old_stair_foot", false))
	DesertVillages.old_neighbour_walls = bool(d.get("old_neighbour_walls", false))
	PointSites.enabled = bool(d.get("point_sites", true))
	PointSites.look = bool(d.get("point_look", true))
	Barn.on = bool(d.get("barn", true))
	VHOUSE.on = bool(d.get("village_house", true))
	VHOUSE.thin_on = bool(d.get("village_thin", false))
	OneMapFlags.on = bool(d.get("onemap_flags", true))
	CampaignTownGround.on = bool(d.get("towns_ground", true))
	Faction.red_fob = bool(d.get("red_fob", true))
	SupplyNet._rules["--nofobcap"] = bool(d.get("fob_cap", true))
	SupplyNet._rules["--nofobrelink"] = bool(d.get("fob_relink", true))
	var caps: Array = d.get("base_caps", [])
	if caps.size() == 3:
		RtsSettings.i().base_cap_standard = int(caps[0])
		RtsSettings.i().base_cap_large = int(caps[1])
		RtsSettings.i().base_cap_huge = int(caps[2])
	IndirectReach.skirmish_reach_on = bool(d.get("skirmish_reach", true))
	FogEyes.SKIRMISH_BALANCE.allowed = bool(d.get("skirmish_balance", true))
	game._no_bare_country = bool(d.get("no_bare_country", false))
	game._no_front = bool(d.get("no_front", false))
	game._no_edge_spawn = bool(d.get("no_edge_spawn", false))
	game._dig_at = d.get("dig_at", Vector3.INF)
	game._paint_at = d.get("paint_at", Vector3.INF)





static func _dump(o: Object) -> Dictionary:
	var d: = {}
	for p in o.get_property_list():
		if not (int(p.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var v = o.get(p.name)
		if _plain(v):
			d[p.name] = v
	return d


static func _plain(v) -> bool:
	match typeof(v):
		TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return false
		TYPE_ARRAY:
			for e in v:
				if not _plain(e):
					return false
		TYPE_DICTIONARY:
			for k in v:
				if not _plain(k) or not _plain(v[k]):
					return false
	return true


static func _load(o: Object, d: Dictionary) -> void :
	for k in d:
		var cur = o.get(k)
		var v = d[k]
		if typeof(cur) == TYPE_ARRAY and typeof(v) == TYPE_ARRAY:

			(cur as Array).assign(v)
		elif typeof(cur) == TYPE_FLOAT and typeof(v) == TYPE_INT:
			o.set(k, float(v))
		elif cur == null or typeof(cur) == typeof(v):
			o.set(k, v)







func on_round_built() -> void :
	if Net.is_client():
		return

	if ReplayRec.solo:
		ReplayRec.solo_close("a new round")
	if Net.role == Net.Role.OFF:
		_live = false
	_solo_started = false
	_solo_stated = false
	_reset_host()
	_fp_cache = fingerprint_now() if not describe_match().is_empty() else {}
	if _test_s > 0.0:
		_test_box[0] = boxes_hash(game.arena) if game.arena != null else ""
	if Net.is_host():
		if game.cfg != null and game.cfg.mode == MatchConfig.Mode.CAMPAIGN\
		and not NetCampaign.offered(game.cfg):
			Net.session.stop("THE LIVING FRONT is single player for now.")
		elif describe_match().is_empty():
			Net.session.end_match()
		else:
			Net.session.offer_match()
	elif _lobby_host_pending and not describe_match().is_empty():

		_lobby_host_now()


	elif Net.role == Net.Role.OFF and ReplayRec.arm(game, self):
		_check_schema()
		_tick_usec = Time.get_ticks_usec()
		_snap_acc = 0.0
		_snap_due = false


func _reset_host() -> void :
	_ids.clear()
	_objs.clear()
	_log.clear()
	_pending.clear()
	_told_retired.clear()
	_told_sink.clear()
	_test_hist.clear()
	_test_box.clear()
	_test_box_t.clear()
	_test_counts.clear()
	sent_shots = 0
	sent_blasts = 0
	sent_crushes = 0
	_soldier_iids.clear()
	for p in parts:
		p.reset_host()







func ev_shot(team: int, cls: SoldierClass, shooter: Soldier, from: Vector3, 
		to: Vector3, had_victim: bool, normal: Vector3, did_hit: bool, tracer: bool, 
		skipped: bool, airframe: = false, landing: = false) -> void :
	if not _live or mute > 0:
		return
	sent_shots += 1
	var fl: = (1 if did_hit else 0) | (2 if tracer else 0) | (4 if skipped else 0)\
	| (8 if had_victim else 0) | (16 if airframe else 0) | (32 if landing else 0)
	_rec([Ev.SHOT, team, int(cls.kind), _id_of(shooter), from, to, normal, fl])


func ev_explosion(at: Vector3, team: int, normal: Vector3, size: float, kind: int, 
		db: float, shock: bool, air: = false, spray: = -1, drone: = false, struck: = false, 
		warm: = false) -> void :
	if mute > 0:
		return
	sent_blasts += 1
	if struck:
		sent_struck += 1








	_rec([Ev.EXPLOSION, at, team, normal, size, kind, db, shock, air, spray, drone, struck, warm])



func ev_trap_seen(cell: Vector2i, team: int) -> void :
	if not _live or tunnel == null:
		return
	tunnel.ev_trap_seen(cell, team)


func ev_trap_spring(cell: Vector2i) -> void :
	if not _live or tunnel == null:
		return
	tunnel.ev_trap_spring(cell)


func ev_tunnel_collapse(cells: Array, team: int) -> void :
	if not _live or tunnel == null:
		return
	tunnel.ev_collapse(cells, team)


func ev_crush(at: Vector3, radius: float, power: float, travel: Vector3, 
		mbw: float, throw: float) -> void :
	if mute > 0:
		return
	sent_crushes += 1
	_rec([Ev.CRUSH, at, radius, power, travel, mbw, throw])


func ev_sound(from: Soldier, at: Vector3, kind: int, db: float) -> void :
	if not _live or mute > 0:
		return
	_rec([Ev.SOUND, _id_of(from), at, kind, db])


func _rec(ev: Array) -> void :
	_pending.append([_tick_usec if _tick_usec > 0 else Time.get_ticks_usec(), ev])


func _id_of(o) -> int:
	if o == null or not is_instance_valid(o):
		return 0
	return int(_ids.get((o as Object).get_instance_id(), 0))




func rec(ev: Array) -> void :
	_rec(ev)


func id_of(o) -> int:
	return _id_of(o)


func obj(id: int):
	return _obj(id)



func assign_id(o: Object) -> int:
	var iid: = o.get_instance_id()
	if _ids.has(iid):
		return int(_ids[iid])
	var id: = _next_id
	_next_id += 1
	_ids[iid] = id
	_objs[id] = o
	return id




func forget_id(id: int) -> void :
	var o = _objs.get(id)
	_objs.erase(id)
	if o != null and is_instance_valid(o):
		_ids.erase((o as Object).get_instance_id())
		return
	for iid in _ids.keys():
		if int(_ids[iid]) == id:
			_ids.erase(iid)
			return



func bind(id: int, o: Object) -> void :
	_objs[id] = o
	_ids[o.get_instance_id()] = id


func unbind(id: int) -> void :
	forget_id(id)


func tick_usec() -> int:
	return _tick_usec


func is_live() -> bool:
	return _live


func in_match() -> bool:
	return _in_net_match





func team_of_peer(id: int) -> int:

	if id == ReplayRec.SOLO_ID and ReplayRec.solo:
		return game.player_team

	var c: Dictionary = Net.session.clients.get(id, {}) if Net.session != null else {}
	if c.has("team"):
		return int(c.team)
	return 1 if game.cfg != null and game.cfg.versus else 0




func force_of_peer(id: int) -> int:
	if id == ReplayRec.SOLO_ID and ReplayRec.solo:
		return game.player_force
	var c: Dictionary = Net.session.clients.get(id, {}) if Net.session != null else {}
	return int(c.get("force", 0))


func test_running() -> bool:
	return _test_s > 0.0 or _test_child


func _physics_process(delta: float) -> void :
	if Net.role == Net.Role.OFF:
		if ReplayRec.solo:
			_solo_physics(delta)
		return
	if Net.role == Net.Role.HOST:
		_tick_usec = Time.get_ticks_usec()
		_lobby_hold(delta)
		var tp: int = game._prof_begin()
		for p in parts:
			p.host_physics(delta)
		if campaign_part != null:
			campaign_part.host_tick(delta)
		game._prof_end(&"net_tick", tp)
		_snap_acc += delta
		if _snap_acc >= 1.0 / SNAP_HZ:
			_snap_acc = fmod(_snap_acc, 1.0 / SNAP_HZ)
			_snap_due = true
		if _test_s > 0.0 and _live:
			_test_record()
			_test_box_every += 1
			if _test_box_every % 3 == 0:
				_test_box_tick()
	elif _in_net_match and Net.puppet():

		if not _catch.is_empty():
			return


		var tc: int = game._prof_begin()
		if campaign_part != null:
			campaign_part.client_tick(delta)
		_client_tick(delta)
		game._prof_end(&"net_join", tc)


func _process(delta: float) -> void :
	if _modetest:
		_tick_modetest(delta)
	if _chat == null and Net.role != Net.Role.OFF and not _no_chat and not ReplayPlay.active:

		_chat = ChatBox.new()
		_chat.game = game
		get_tree().root.add_child(_chat)

	if _roster == null and (Net.role != Net.Role.OFF or Hunt.on) and TeamRoster.on and not ReplayPlay.active:
		_roster = TeamRoster.new()
		_roster.game = game
		get_tree().root.add_child(_roster)
	if Net.role == Net.Role.OFF:
		if ReplayRec.solo:
			_solo_process(delta)
		elif _solo_stated:
			_solo_stated = false
			_live = false
			_pending.clear()
		if _overlay_layer != null:
			_set_overlay("")

		if NetStatusLine.on and (_status != null or not NetStatusLine.test_state.is_empty()):
			var ts: Array = NetStatusLine.test_state
			var up: = ts.size() == 3 and game.arena != null and not game._menu_backdrop
			_status_line().show_state(String(ts[0]) if up else "", String(ts[1]) if up else "", 
				String(ts[2]) if up else "")
		return
	_tick_overlay(delta)
	if Net.is_host():
		_live = Net.session.has_live_clients()
		if _rematch and not _rematch_done and _live and game.match_over:
			if _rematch_t < 0.0:
				_rematch_t = 4.0
			_rematch_t -= delta
			if _rematch_t <= 0.0:
				_rematch_done = true
				print("[net] rematch: the host presses RESTART")
				game.restart_match()
		if not _live:


			if not _pending.is_empty():
				_flush()



		elif _snap_due and game.arena != null and (game._idle_frame_ok(delta) or NetPause.holds()):
			_snap_due = false
			var t: int = game._prof_begin()
			_scan()


			game._prof_end(&"net_scan", t)
			var tf: int = game._prof_begin()
			_flush()
			game._prof_end(&"net_flush", tf)
			_send_snapshot()
			game._prof_end(&"net", t)
		if _test_s > 0.0:
			_test_frame()
			_test_host_tick()
		if _chattest and _live and game.arena != null and not game._menu_backdrop:
			_tick_chattest(delta)

		if not Net.session.punching.is_empty() and _menu != null and is_instance_valid(_menu):
			_menu_tick_t -= delta
			if _menu_tick_t <= 0.0:
				_menu_tick_t = 1.0
				_refresh_menu()
		if _shots_dir != "" and _live:
			_shot_t += delta
			if _shot_t >= SHOT_EVERY:
				_shot_t = 0.0
				ask_shot()
			_shots_due(Time.get_ticks_usec())
		_tick_stats(delta)
	elif Net.is_client():
		if not _catch.is_empty():
			var tcu: int = game._prof_begin()
			_catch_step()
			game._prof_end(&"net_catchup", tcu)
		if _test_child:
			_test_frame()
			_test_child_tick(delta)
			if Net.session.return_code != "" and not _test_return_written:
				_test_return_written = true
				var f: = FileAccess.open(_test_return_path(Net.session._port), FileAccess.WRITE)
				if f != null:
					f.store_string(Net.session.return_code)
					f.close()
				print("[nettest] child: no answer -- RETURN CODE %s handed to the host" % Net.session.return_code)
		_tick_stats(delta)




func _scan() -> void :
	var seen: = {}
	for s in game.soldiers:
		_see(s, seen)
	for s in game.retired:
		_see(s, seen)
	for iid in _soldier_iids.keys():
		if not seen.has(iid):
			var id: int = _soldier_iids[iid]
			_soldier_iids.erase(iid)
			_force_sent.erase(iid)
			_ids.erase(iid)
			_objs.erase(id)
			_rec([Ev.DESPAWN, id])
	for s in game.retired:
		if not is_instance_valid(s) or not s.retired:
			continue
		var iid: = s.get_instance_id()
		if _soldier_iids.has(iid) and not _told_retired.has(iid):
			_told_retired[iid] = true
			_rec([Ev.RETIRE, _ids[iid]])
	for n in game._sinking:
		if not is_instance_valid(n):
			continue
		var niid: int = (n as Object).get_instance_id()
		if _soldier_iids.has(niid) and not _told_sink.has(niid):
			_told_sink[niid] = true
			_rec([Ev.SINK, _ids[niid]])
	for p in parts:
		p.host_scan()


func _see(s, seen: Dictionary) -> void :
	if s == null or not is_instance_valid(s):
		return
	var iid: int = (s as Object).get_instance_id()
	seen[iid] = true
	if _soldier_iids.has(iid):




		var f: = int(s.force)
		if f != int(_force_sent.get(iid, 0)):
			_force_sent[iid] = f
			_rec([Ev.FORCE, _soldier_iids[iid], f])
		return
	var id: = assign_id(s)
	_soldier_iids[iid] = id
	_force_sent[iid] = int(s.force)
	_rec([Ev.SPAWN_S, id, NetSoldier.spawn_data(s)])




func _flush(except_id: = 0) -> void :
	if _pending.is_empty():
		return
	var to: Array[int] = []
	for id in Net.session.clients:
		if id != except_id and Net.session.clients[id].stage == Net.Stage.LIVE:
			to.append(id)

	if _solo_stated and ReplayRec.solo and except_id != ReplayRec.SOLO_ID:
		to.append(ReplayRec.SOLO_ID)
	var b: StreamPeerBuffer = null
	if not to.is_empty():
		b = Net.packet(Net.Msg.EVENTS)
		b.put_u32(_pending.size())
	var world: = false
	for e in _pending:
		var ev: Array = e[1]
		if b != null:
			b.put_u64(e[0])
			_put_event(b, ev)

		if not (_solo_stated and ReplayRec.solo) and _is_world(int(ev[0])) and _log.size() < LOG_MAX:
			_log.append(ev)
			world = true
	_pending.clear()
	if b != null:
		for id in to:
			Net.session.send(b, id)
	if _test_s > 0.0:
		_test_counts.append([_tick_usec, sent_shots, sent_blasts, sent_crushes])
		if _test_counts.size() > 400:
			_test_counts.pop_front()








func _test_box_tick() -> void :
	if game.arena == null:
		return
	var h: = boxes_hash(game.arena)
	if _test_box_t.is_empty() or str(_test_box_t[_test_box_t.size() - 1][1]) != h\
	or _tick_usec - int(_test_box_t[_test_box_t.size() - 1][0]) > 400000:
		_test_box_t.append([_tick_usec, h])
		if _test_box_t.size() > 200:
			_test_box_t.pop_front()


func _test_box_at(rt: int) -> String:
	var before: = ""
	var after: = ""
	for e in _test_box_t:
		if int(e[0]) <= rt - 150000:
			before = str(e[1])
		elif int(e[0]) >= rt + 150000:
			after = str(e[1])
			break
	return before if before != "" and before == after else ""



const FAR_EVERY: = 4

const FAR_PAD: = 60.0


func _near_a_view(p: Vector3, views: Array) -> bool:
	var at: = Vector2(p.x, p.z)
	for v in views:
		var centre: Vector2 = v.at
		if game.campaign != null:

			var l: Vector3 = game.campaign.front.local_of(game.campaign.built, centre)\
			if game.campaign.built >= 0 else Vector3(centre.x, 0.0, centre.y)
			centre = Vector2(l.x, l.z)
		if at.distance_to(centre) <= float(v.r) + FAR_PAD:
			return true
	return false




var _pk_men: Array = []
var _pk_ids: = PackedInt32Array()


func _send_snapshot() -> void :
	var b: = Net.packet(Net.Msg.SNAP)
	b.put_u32(_seq)
	_seq += 1
	b.put_u64(_tick_usec)
	_v3(b, game._cam_pivot.position)
	b.put_float(game._cam_zoom)
	b.put_float(game._cam_yaw)
	var at: = b.get_position()
	b.put_u32(0)
	var n: = 0





	_far_phase = (_far_phase + 1) % FAR_EVERY
	var views: Array = campaign_part.peer_views() if campaign_part != null and game.campaign != null else []
	var thin: = game.campaign != null and _far_phase != 0 and not views.is_empty()



	var tsm: int = game._prof_begin()
	_pk_men.clear()
	_pk_ids.clear()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired:
			continue

		if s.dead and s._corpse_settled:
			continue
		var id: int = _ids.get(s.get_instance_id(), 0)
		if id == 0:
			continue


		var man_at: Vector3 = s.global_position
		if thin and not _near_a_view(man_at, views):
			continue
		_pk_men.append(s)
		_pk_ids.append(id)
	NetPack.write(b, _pk_men, _pk_ids, Kind.SOLDIER)
	n += _pk_men.size()
	_pk_men.clear()
	game._prof_end(&"net_men", tsm)
	var tsp: int = game._prof_begin()
	for p in parts:
		n += p.host_pack(b)
	game._prof_end(&"net_parts", tsp)
	var end: = b.get_position()
	b.seek(at)
	b.put_u32(n)
	b.seek(end)
	var tss: int = game._prof_begin()
	Net.session.send(b, 0, true)
	game._prof_end(&"net_send", tss)




func _on_client_live(id: int) -> void :
	_live = true
	_scan()
	_flush(id)
	var b: = Net.packet(Net.Msg.STATE)
	b.put_u64(_tick_usec)
	b.put_u32(_log.size())
	for ev in _log:
		_put_event(b, ev)
	var ents: Array = []
	for nid in _objs:
		var o = _objs[nid]
		if is_instance_valid(o) and o is Soldier:
			ents.append([Ev.SPAWN_S, nid, NetSoldier.spawn_data(o)])
	for p in parts:
		ents.append_array(p.host_join_events())
	b.put_u32(ents.size())
	for ev in ents:
		_put_event(b, ev)
	Net.session.send(b, id)
	print("[net] sent the war so far: %d world events, %d men" % [_log.size(), ents.size()])





func solo_ended() -> void :
	_solo_stated = false
	_live = false
	_pending.clear()





func _solo_physics(delta: float) -> void :
	_tick_usec = Time.get_ticks_usec()
	var tp: int = game._prof_begin()
	for p in parts:
		p.host_physics(delta)
	if campaign_part != null:
		campaign_part.host_tick(delta)
	game._prof_end(&"net_tick", tp)
	_snap_acc += delta
	if _snap_acc >= 1.0 / SNAP_HZ:
		_snap_acc = fmod(_snap_acc, 1.0 / SNAP_HZ)
		_snap_due = true





func _solo_process(delta: float) -> void :
	if not _solo_started:
		_solo_started = true
		_solo_start()
		return
	if not ReplayRec.solo:
		return
	var over: bool = game.match_over


	if _snap_due and game.arena != null and ((game._idle_frame_ok(delta) and not get_tree().paused) or over):
		_snap_due = false
		var t: int = game._prof_begin()
		_scan()
		game._prof_end(&"net_scan", t)
		var tf: int = game._prof_begin()
		_flush()
		game._prof_end(&"net_flush", tf)
		_send_snapshot()
		game._prof_end(&"net", t)


	if _shots_dir != "" and _live:
		_shot_t += delta
		if _shot_t >= SHOT_EVERY:
			_shot_t = 0.0
			ask_shot()
		_shots_due(Time.get_ticks_usec())
	if over:
		ReplayRec.solo_close("the match ended")





func _solo_start() -> void :
	var desc: = describe_match()
	if desc.is_empty():
		ReplayRec.solo_close("a match the network cannot describe")
		return
	desc = desc.duplicate()
	desc["seat"] = {"team": game.player_team, "force": game.player_force}
	var s: = Net.session
	if not s.human_sides.is_empty():
		desc["humans"] = s.human_sides.duplicate()
	if not s.side_forces.is_empty():
		desc["forces"] = s.side_forces.duplicate()
	if not s.ai_forces.is_empty():
		desc["aiseats"] = s.ai_forces.duplicate()
	var b: = Net.packet(Net.Msg.WELCOME)
	b.put_u32(ReplayRec.SOLO_ID)
	b.put_utf8_string("PLAYER")
	b.put_var(desc, false)
	s.send(b, ReplayRec.SOLO_ID)
	s.send(Net.packet(Net.Msg.LIVE), ReplayRec.SOLO_ID)
	_on_client_live(ReplayRec.SOLO_ID)
	_solo_stated = true




func _is_world(k: int) -> bool:
	if k == Ev.EXPLOSION or k == Ev.CRUSH:
		return true
	var p: = _event_part(k)
	return p != null and p.is_world(k)



func _event_part(k: int) -> NetPart:
	if k < 32:
		return null
	for p in parts:
		if p.owns_event(k):
			return p
	return null


static func _v3(b: StreamPeerBuffer, v: Vector3) -> void :
	b.put_float(v.x)
	b.put_float(v.y)
	b.put_float(v.z)


static func _gv3(b: StreamPeerBuffer) -> Vector3:
	var x: = b.get_float()
	var y: = b.get_float()
	var z: = b.get_float()
	return Vector3(x, y, z)


static func _v3h(b: StreamPeerBuffer, v: Vector3) -> void :
	b.put_half(v.x)
	b.put_half(v.y)
	b.put_half(v.z)


static func _gv3h(b: StreamPeerBuffer) -> Vector3:
	var x: = b.get_half()
	var y: = b.get_half()
	var z: = b.get_half()
	return Vector3(x, y, z)



static func put_v3(b: StreamPeerBuffer, v: Vector3) -> void :
	_v3(b, v)


static func get_v3(b: StreamPeerBuffer) -> Vector3:
	return _gv3(b)


static func put_v3h(b: StreamPeerBuffer, v: Vector3) -> void :
	_v3h(b, v)


static func get_v3h(b: StreamPeerBuffer) -> Vector3:
	return _gv3h(b)


func _put_event(b: StreamPeerBuffer, ev: Array) -> void :
	var k: int = ev[0]
	b.put_u8(k)
	if k >= 32:
		var p: = _event_part(k)
		if p != null:
			p.put_event(b, ev)
		return
	match k:
		Ev.SPAWN_S:
			b.put_u32(ev[1])
			b.put_var(ev[2], false)
		Ev.DESPAWN, Ev.RETIRE, Ev.SINK:
			b.put_u32(ev[1])
		Ev.FORCE:
			b.put_u32(ev[1])
			b.put_u8(ev[2])
		Ev.SHOT:
			b.put_8(ev[1])
			b.put_u8(ev[2])
			b.put_u32(ev[3])
			_v3(b, ev[4])
			_v3(b, ev[5])
			_v3h(b, ev[6])
			b.put_u8(ev[7])
		Ev.EXPLOSION:
			_v3(b, ev[1])
			b.put_8(ev[2])
			_v3h(b, ev[3])
			b.put_float(ev[4])
			b.put_u8(ev[5])
			b.put_half(ev[6])


			b.put_u8((1 if ev[7] else 0) | (2 if ev.size() > 8 and ev[8] else 0)
				| (4 if ev.size() > 10 and ev[10] else 0) | (8 if ev.size() > 11 and ev[11] else 0)
				| (16 if ev.size() > 12 and ev[12] else 0))

			b.put_u32(maxi(int(ev[9]), 0) if ev.size() > 9 else 0)
		Ev.CRUSH:
			_v3(b, ev[1])
			b.put_float(ev[2])
			b.put_float(ev[3])
			_v3h(b, ev[4])
			b.put_float(ev[5])
			b.put_float(ev[6])
		Ev.SOUND:
			b.put_u32(ev[1])
			_v3(b, ev[2])
			b.put_u8(ev[3])
			b.put_half(ev[4])


func _get_event(b: StreamPeerBuffer) -> Array:
	var k: = b.get_u8()
	if k >= 32:
		var p: = _event_part(k)
		return p.get_event(k, b) if p != null else []
	match k:
		Ev.SPAWN_S:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [k, id, d if d is Dictionary else {}]
		Ev.DESPAWN, Ev.RETIRE, Ev.SINK:
			return [k, b.get_u32()]
		Ev.FORCE:
			return [k, b.get_u32(), b.get_u8()]
		Ev.SHOT:
			var team: = b.get_8()
			var cls: = b.get_u8()
			var shooter: = b.get_u32()
			var from: = _gv3(b)
			var to: = _gv3(b)
			var normal: = _gv3h(b)
			var fl: = b.get_u8()
			return [k, team, cls, shooter, from, to, normal, fl]
		Ev.EXPLOSION:
			var at: = _gv3(b)
			var team: = b.get_8()
			var normal: = _gv3h(b)
			var size: = b.get_float()
			var kind: = b.get_u8()
			var db: = b.get_half()
			var fl: = b.get_u8()
			var spray: = int(b.get_u32())
			return [k, at, team, normal, size, kind, db, (fl & 1) != 0, (fl & 2) != 0, spray, 
				(fl & 4) != 0, (fl & 8) != 0, (fl & 16) != 0]
		Ev.CRUSH:
			var at: = _gv3(b)
			var radius: = b.get_float()
			var power: = b.get_float()
			var travel: = _gv3h(b)
			var mbw: = b.get_float()
			var throw: = b.get_float()
			return [k, at, radius, power, travel, mbw, throw]
		Ev.SOUND:
			var from: = b.get_u32()
			var at: = _gv3(b)
			var kind: = b.get_u8()
			var db: = b.get_half()
			return [k, from, at, kind, db]
	return []




func _on_match_offered(desc: Dictionary) -> void :
	_reset_client()
	_check_schema()
	var c: = MatchConfig.new()
	_load(c, desc.get("cfg", {}))
	c.sandbox_armies = []
	for d in desc.get("armies", []):
		c.sandbox_armies.append(Army.from_dict(d) if d is Dictionary and not d.is_empty()
			else null)
	_load(RtsSettings.i(), desc.get("rts", {}))
	_apply_statics(desc.get("statics", {}))

	if ReplayPlay.active:
		ReplayPlay.dress(c)
	_in_net_match = true
	_intro_due = true


	if c.mode == MatchConfig.Mode.CAMPAIGN:
		OneMapFront.on = NetCampaign.offered(c)
	print("[net] building the host's match: mode %d, seed %d%s" % [c.mode, c.map_seed, 
		(", seat team %d force %d" % [Net.session.my_team, Net.session.my_force])
		if Net.session.my_team >= 0 else ""])
	await game.net_build_match(c)
	if not Net.is_client() or not _in_net_match:
		return


	for s in game.soldiers.duplicate():
		if not s.net_puppet:
			game.soldiers.erase(s)
			s.queue_free()
	Net.session.built()


func _on_match_ended(_reason: String) -> void :
	if not _in_net_match:
		return
	left_match()
	if game.locked:
		game._quit_to_tester_menu()
	_refresh_menu()


func _on_closed(reason: String) -> void :
	_live = false
	if _in_net_match:
		left_match()
		if game.locked:
			game._quit_to_tester_menu()


	if NetLobby.i != null and NetLobby.i.in_lobby() and (NetLobby.i.i_am_owner() or NetLobby.i.i_am_host()):
		NetLobby.i.reopen()
	_refresh_menu()
	if _test_child:
		print("[nettest] child: session closed (%s)" % reason)
		get_tree().quit()




func left_match() -> void :
	_in_net_match = false
	_catch = {}
	if Net.session != null:
		Net.session.release_game(false)
	_reset_client()


func _reset_client() -> void :
	_snap_seq_seen = 0
	snaps_read = 0
	snaps_misread = 0
	smooth = NetSmooth.new()
	_objs.clear()
	_ids.clear()
	_rings.clear()
	_queue.clear()
	_last.clear()
	_last_mask.clear()
	applied_shots = 0
	applied_blasts = 0
	applied_crushes = 0
	applied_world = 0
	for p in parts:
		p.reset_client()


func _on_snap(_from: int, b: StreamPeerBuffer) -> void :
	if not _in_net_match:
		return
	var seq: = b.get_u32()


	if seq < _snap_seq_seen and _snap_seq_seen - seq < 1000:
		return
	_snap_seq_seen = seq


	var tr: int = game._prof_begin()
	var t: = b.get_u64()
	smooth.on_snapshot(int(t), Net.host_usec())
	var cp: = _gv3(b)
	var cz: = b.get_float()
	var cy: = b.get_float()
	_cam_ring.append([t, cp, cz, cy])
	if _cam_ring.size() > RING:
		_cam_ring.pop_front()
	var n: = b.get_u32()
	var last_kind: = -1

	NetUnpack.begin(Kind.SOLDIER)
	for i in n:
		var id: = b.get_u32()
		var kind: = b.get_u8()
		if kind != Kind.SOLDIER:
			var p: NetPart = _kind_part.get(kind)
			if p == null:

				_misread(n, i, last_kind, kind, b)
				NetUnpack.end()
				game._prof_end(&"nj_read", tr)
				return
			p.client_unpack(kind, id, t, b)
			last_kind = kind
			continue
		last_kind = kind
		if not _rings.has(id):
			_rings[id] = []
		var ring: Array = _rings[id]

		var st: Dictionary = NetUnpack.next(b, n - i) if NetUnpack.on else NetSoldier.unpack(b)


		var cid: = -1
		if lean_tick and not ring.is_empty():
			var was: Array = ring[ring.size() - 1]
			var was_st: Dictionary = was[1]
			if (was_st[&"pos"] as Vector3) == (st[&"pos"] as Vector3) and was_st == st:
				cid = int(was[2])
		if cid < 0:
			_cid_next += 1
			cid = _cid_next
		ring.append([t, st, cid])
		if ring.size() > RING:
			ring.pop_front()
	NetUnpack.end()
	snaps_read += 1
	if b.get_available_bytes() != 0:
		_misread(n, n, last_kind, -1, b)
	game._prof_end(&"nj_read", tr)





func _misread(n: int, at: int, last_kind: int, bad_kind: int, b: StreamPeerBuffer) -> void :
	if at < n:
		snaps_read += 1
	snaps_misread += 1
	if _misread_told:
		return
	_misread_told = true
	push_error("[net] a snapshot did not read to its end: %d entries, stopped at %d, after kind %d%s, %d bytes left" % [
		n, at, last_kind, (", on kind %d" % bad_kind) if bad_kind >= 0 else "", b.get_available_bytes()])


func _on_events(_from: int, b: StreamPeerBuffer) -> void :
	if not _in_net_match:
		return
	var n: = b.get_u32()
	for i in n:
		var t: = b.get_u64()
		var ev: = _get_event(b)
		if ev.is_empty():
			return
		_queue.append([t, ev])














static var old_catchup: = UserArgs.args.has("--oldcatchupframe")
const CATCH_SLICE_MS: = 40

var _catch: = {}

var catch_frames: = 0
var catch_worst_ms: = 0
var catch_secs: = 0.0


func _on_state(_from: int, b: StreamPeerBuffer) -> void :
	if not _in_net_match:
		return
	var t0: = Time.get_ticks_msec()
	b.get_u64()
	var nlog: = b.get_u32()
	if not old_catchup:
		_catch = {"b": b, "t0": t0, "phase": 0, "i": 0, "nlog": nlog, "nent": 0, "frames": 0, "worst": 0}
		Net.session.hold_game = true
		return
	for i in nlog:
		var ev: = _get_event(b)
		if ev.is_empty():
			return
		_apply_world_silently(ev)


	if game.trench != null and game.trench.runs != null:
		game.trench.runs.flush_picture()


	if game.raise_owed != null:
		game.raise_owed.flush()
	var nent: = b.get_u32()
	for i in nent:
		var ev: = _get_event(b)
		if ev.is_empty():
			return
		_apply_event(ev)
	_catch_done(nlog, nent, t0)



func _catch_done(nlog: int, nent: int, t0: int) -> void :


	if _test_child and _test_slow_catchup > 0.0:
		OS.delay_msec(int(_test_slow_catchup * 1000.0))
	var took: = Time.get_ticks_msec() - t0
	catch_secs = took / 1000.0
	print("[net] caught up: %d world events, %d men, in %.1f s%s" % [nlog, nent, took / 1000.0, 
		"" if old_catchup else " over %d frames, the longest slice %d ms" % [catch_frames, catch_worst_ms]])
	Net.session.caught_up(nlog, nent, took)



	for id in _objs:
		smooth.forget(int(id))



func catching_up() -> bool:
	return not _catch.is_empty()



func catch_share() -> float:
	if _catch.is_empty():
		return 1.0
	var all: = float(int(_catch.nlog) + maxi(int(_catch.nent), 1))
	var done: = float(int(_catch.i) + (int(_catch.nlog) if int(_catch.phase) >= 1 else 0))
	return clampf(done / maxf(all, 1.0), 0.0, 1.0)



func _catch_step() -> void :
	if _catch.is_empty():
		return
	if not _in_net_match or Net.session == null:
		_catch = {}
		if Net.session != null:
			Net.session.release_game(false)
		return
	var began: = Time.get_ticks_msec()
	var until: = began + CATCH_SLICE_MS
	var b: StreamPeerBuffer = _catch.b
	_catch.frames = int(_catch.frames) + 1
	var bad: = false
	if int(_catch.phase) == 0:
		while int(_catch.i) < int(_catch.nlog) and Time.get_ticks_msec() < until:
			var ev: = _get_event(b)
			if ev.is_empty():
				bad = true
				break
			_apply_world_silently(ev)
			_catch.i = int(_catch.i) + 1
		if not bad and int(_catch.i) >= int(_catch.nlog):


			if game.trench != null and game.trench.runs != null:
				game.trench.runs.flush_picture()
			if game.raise_owed != null:
				game.raise_owed.flush()
			_catch.nent = b.get_u32()
			_catch.phase = 1
			_catch.i = 0
	elif int(_catch.phase) == 1:
		while int(_catch.i) < int(_catch.nent) and Time.get_ticks_msec() < until:
			var ev: = _get_event(b)
			if ev.is_empty():
				bad = true
				break
			_apply_event(ev)
			_catch.i = int(_catch.i) + 1
		if not bad and int(_catch.i) >= int(_catch.nent):
			_catch.phase = 2
	_catch.worst = maxi(int(_catch.worst), Time.get_ticks_msec() - began)
	if bad or int(_catch.phase) >= 2:
		var c: = _catch
		_catch = {}
		catch_frames = int(c.frames)
		catch_worst_ms = int(c.worst)

		if not bad:
			_catch_done(int(c.nlog), int(c.nent), int(c.t0))
		else:
			push_warning("[net] the war so far ended short: %d of %d events" % [int(c.i), int(c.nlog) if int(c.phase) == 0 else int(c.nent)])
		var held: = Net.session.release_game(true)
		if held > 0:
			print("[net] %d packets that came during the replay let through (%d held at most)" % [held, int(Net.session.held_most)])


func _apply_world_silently(ev: Array) -> void :
	if int(ev[0]) >= 32:
		var p: = _event_part(int(ev[0]))
		if p != null:
			p.apply_world_silently(ev)
		applied_world += 1
		return
	match int(ev[0]):
		Ev.EXPLOSION:
			var kind: = int(ev[5])

			if not (ev.size() > 11 and bool(ev[11])):
				game._damage_terrain(ev[1], float(ev[4]) * game._explosion_preset.tier_size(kind), 
					kind)

			NET_MASTS.replayed(ev)
			applied_blasts += 1
		Ev.CRUSH:
			game._break_ground(ev[1], float(ev[2]), float(ev[3]), float(ev[6]), true, 
				float(ev[5]))
			applied_crushes += 1
	applied_world += 1















static var lean_tick: bool = not UserArgs.args.has("--oldjointick")







static var rest_clock_on: bool = not SpeedSwitch.old("restclock")
static var lean_audit: bool = UserArgs.args.has("--jointickaudit")
var _cid_next: = 0


var apply_checked: = 0
var apply_diffs: = 0
var rest_skips: = 0
var rest_checked: = 0
var rest_diffs: = 0
var _rest_said: = 0




func _client_tick(delta: float) -> void :
	var now: = Net.host_usec()


	var delay: int = smooth.tick(delta) if NetSmooth.on else INTERP_US
	var rt: = now - delay
	_last_rt = rt


	NetSoldier.ms_shift = (delay - (now - Time.get_ticks_usec())) / 1000 - SimClock.lag_ms()



	var tj: int = game._prof_begin()
	while not _queue.is_empty() and int(_queue[0][0]) <= rt:
		var e: Array = _queue.pop_front()
		_apply_event(e[1])
	game._prof_end(&"nj_events", tj)
	if _intro_due:
		for s in game.soldiers:
			if is_instance_valid(s) and s.team == game.player_team and not s.dead:
				_intro_due = false
				if not _follow_cam:
					game._begin_intro()
				break
	var lean: = lean_tick
	var rest_clock: = lean and rest_clock_on
	var now_ms: = Time.get_ticks_msec()
	tj = game._prof_begin()
	for id in _objs:
		var o = _objs[id]
		if not is_instance_valid(o) or not _rings.has(id):
			continue
		var ring: Array = _rings[id]
		if ring.is_empty():
			continue
		var ai: = 0
		if lean:

			var ri: = ring.size() - 1
			while ri > 0 and int(ring[ri][0]) > rt:
				ri -= 1
			ai = ri
		else:
			for i in ring.size():
				if int(ring[i][0]) <= rt:
					ai = i
				else:
					break
		var a: Dictionary = ring[ai][1]
		var bb = null
		var tt: = 0.0
		if ai + 1 < ring.size() and int(ring[ai][0]) <= rt:
			bb = ring[ai + 1][1]
			var t0: = int(ring[ai][0])
			var t1: = int(ring[ai + 1][0])
			tt = clampf(float(rt - t0) / float(maxi(t1 - t0, 1)), 0.0, 1.0)
		if o is Soldier:
			var s: Soldier = o
			if s.retired:
				continue
			var stamp: = int(ring[ai][0])


			var cid: = int(ring[ai][2])
			var same: = lean and bb != null and cid == int(ring[ai + 1][2])\
			and (int(a[&"mask"]) & NetSoldier.RESTLESS) == 0


			if same and s.net_cid == cid and s.transform == s.net_xf\
			and ( not rest_clock or not s.net_msec or s.net_shift == NetSoldier.ms_shift):
				rest_skips += 1
				if lean_audit:
					rest_checked += 1
					var nd: = NetSoldier.rest_differs(s, a)
					if nd > 0:
						rest_diffs += nd
						_rest_said += 1
						if _rest_said <= 12:
							print("[leantick] %s at rest: %d values differ from his sample, the first %s (mask %d)" % [
								s.name, nd, NetSoldier.rest_first, int(a[&"mask"])])
				continue
			if int(_last.get(id, -1)) != stamp:
				NetSoldier.apply(s, a, int(_last_mask.get(id, 0)))
				_last[id] = stamp
				_last_mask[id] = int(a[&"mask"])

				if lean_audit:
					apply_checked += 1
					var ad: = NetSoldier.apply_differs(s, a)
					if ad > 0:
						apply_diffs += ad
						if apply_diffs <= 12:
							print("[wirefast] %s: %d values of the state just written differ from his sample, the first %s (mask %d)" % [
								s.name, ad, NetSoldier.rest_first, int(a[&"mask"])])


			var placed: = (int(a[&"mask"]) & NetSmooth.PLACED) != 0\
			or (bb != null and int(a.get(&"_yaw_snap", 0)) != int((bb as Dictionary).get(&"_yaw_snap", 0)))
			if lean:

				NetSoldier.motion_at(s, a, bb, tt)
				var drawn: = NetSoldier.m_pos
				var settled: = same
				var jumped_l: = false
				if placed:
					smooth.forget(id)
				elif not s.dead:
					if NetSmooth.on:
						var target_l: = drawn
						if bb == null and rt > stamp:
							target_l = smooth.extrapolate(a, rt, stamp)
						drawn = smooth.place(id, target_l, delta)
						settled = settled and smooth.settled
					jumped_l = smooth.note_drawn(id, drawn, delta)
				s.global_transform = Transform3D(Basis(Vector3.UP, NetSoldier.m_yaw), drawn)


				if settled and now_ms >= s.ammo_hold:
					s.net_cid = cid
					s.net_xf = s.transform
				else:
					s.net_cid = -1
				if jumped_l:
					_note_jump(s, id, a, bb, ring, ai, rt, stamp)
				continue
			NetSoldier.motion(s, a, bb, tt)
			if placed:
				smooth.forget(id)
			elif not s.dead:
				if NetSmooth.on:


					var target: = s.global_position
					if bb == null and rt > stamp:
						target = smooth.extrapolate(a, rt, stamp)
					s.global_position = smooth.place(id, target, delta)
				var jumped: bool = smooth.note_drawn(id, s.global_position, delta)
				if jumped:
					_note_jump(s, id, a, bb, ring, ai, rt, stamp)
	game._prof_end(&"nj_men", tj)
	tj = game._prof_begin()
	for p in parts:
		p.client_physics(rt)
	game._prof_end(&"nj_parts", tj)
	if _follow_cam:
		_follow(rt)
	_shots_due(rt)




func _note_jump(s: Soldier, _id: int, a: Dictionary, bb, ring: Array, ai: int, rt: int, stamp: int) -> void :
	if _on_this_screen(s.global_position):
		smooth.jumps_seen += 1
	if smooth.jumps <= 6:
		print("[smooth]   ...%s: %s%s%s, yaw snap %d, mask %d; %.0f m from this camera; sample %d ms old, next %s, %d in the ring" % [s.name, 
			"carried " if s.get("carrier") != null else "", 
			"on a hull " if bool(s.get("on_hull")) else "", 
			"downed " if bool(s.get("downed")) else "", 
			int(a.get(&"_yaw_snap", 0)), int(a[&"mask"]), 
			Vector2(s.global_position.x - game._cam_pivot.position.x, s.global_position.z - game._cam_pivot.position.z).length(), 
			(rt - stamp) / 1000, 
			"none" if bb == null else "%d ms on, %.1f m" % [(int(ring[ai + 1][0]) - stamp) / 1000, (a[&"pos"] as Vector3).distance_to((bb as Dictionary)[&"pos"])], 
			ring.size()])




func _on_this_screen(p: Vector3) -> bool:
	var c = game.campaign
	if c == null or c.onemap == null:
		return true
	var cam: Vector3 = game._cam_pivot.position
	return Vector2(p.x - cam.x, p.z - cam.z).length() <= float(c.onemap.view_r()) + FAR_PAD


func _obj(id: int):
	var o = _objs.get(id)
	return o if o != null and is_instance_valid(o) else null


func _cls(kind: int) -> SoldierClass:
	if not _cls_cache.has(kind):
		_cls_cache[kind] = SoldierClass.make(kind)
	return _cls_cache[kind]


func _apply_event(ev: Array) -> void :
	if int(ev[0]) >= 32:
		var p: = _event_part(int(ev[0]))
		if p != null:
			p.apply_event(ev)
		return
	match int(ev[0]):
		Ev.SPAWN_S:
			_spawn_soldier(int(ev[1]), ev[2])
		Ev.DESPAWN:
			_despawn(int(ev[1]))
		Ev.RETIRE:
			var s = _obj(int(ev[1]))
			if s is Soldier and not s.retired:
				_retire(s)
		Ev.SINK:
			var n = _obj(int(ev[1]))
			if n is Node3D and not game._sinking.has(n):
				game._sink_and_free(n, Game.CLEANUP_BODY_DEPTH, Game.CLEANUP_SINK_BODY)
		Ev.FORCE:


			var fo = _obj(int(ev[1]))
			if fo != null and is_instance_valid(fo):
				fo.set("force", int(ev[2]))
		Ev.SHOT:
			var sh = _obj(int(ev[3]))
			var shooter: Soldier = sh if sh is Soldier else null
			var cls: SoldierClass = shooter.cls if shooter != null else _cls(int(ev[2]))
			var fl: int = ev[7]
			game.net_shot(cls, shooter, ev[4], ev[5], ev[6], (fl & 1) != 0, 
				(fl & 2) != 0, (fl & 4) != 0, (fl & 8) != 0, (fl & 16) != 0, 
				(fl & 32) != 0)
			applied_shots += 1
		Ev.EXPLOSION:

			var struck: bool = ev.size() > 11 and bool(ev[11])
			game.on_explosion(ev[1], int(ev[2]), ev[3], float(ev[4]), int(ev[5]), 
				float(ev[6]), bool(ev[7]), ev.size() > 8 and bool(ev[8]), 
				int(ev[9]) if ev.size() > 9 else -1, ev.size() > 10 and bool(ev[10]), 
				CANNON_HIT_FX.GLARE_TINT if ev.size() > 12 and bool(ev[12]) else Color(1.0, 1.0, 1.0), struck)
			applied_blasts += 1
			if struck:
				applied_struck += 1
			applied_world += 1
		Ev.CRUSH:
			game.crush_terrain(ev[1], float(ev[2]), float(ev[3]), ev[4], float(ev[5]), 
				float(ev[6]))
			applied_crushes += 1
			applied_world += 1
		Ev.SOUND:
			var fs = _obj(int(ev[1]))
			game.on_sound(fs if fs is Soldier else null, ev[2], int(ev[3]), false, 
				float(ev[4]))


func _spawn_soldier(id: int, d: Dictionary) -> void :
	if _obj(id) != null:
		return
	var s: Soldier = game.royale.drop.wake_copy(d) if game.royale != null else null
	if s == null:
		s = NetSoldier.spawn(game, d)
	_objs[id] = s
	_ids[s.get_instance_id()] = id
	var st = d.get("state")
	if st is PackedByteArray and not (st as PackedByteArray).is_empty():
		var b: = StreamPeerBuffer.new()
		b.data_array = st
		var one: = NetSoldier.unpack(b)
		NetSoldier.apply(s, one, 0)
		NetSoldier.motion(s, one, null, 0.0)
		s.reset_physics_interpolation()
	if bool(d.get("retired", false)):
		_retire(s)


func _retire(s: Soldier) -> void :
	if not s.dead:
		s.puppet_die()
	game.soldiers.erase(s)
	s.retire()
	if not game.retired.has(s):
		game.retired.append(s)


func _despawn(id: int) -> void :
	var o = _obj(id)
	_objs.erase(id)
	_rings.erase(id)
	smooth.forget(id)
	_last.erase(id)
	_last_mask.erase(id)
	if o == null:
		return
	_ids.erase((o as Object).get_instance_id())
	if o is Soldier:
		game.soldiers.erase(o)
		game.retired.erase(o)
	if not game._sinking.has(o):
		(o as Node).queue_free()







func _lobby_inputs() -> Dictionary:
	if game == null or game.cfg == null:
		return {}
	return {"drones": bool(game.cfg.drones), "factions": (game.cfg.factions as Array).duplicate()}





func _lobby_able() -> bool:
	return game != null and game.tester_menu != null and is_instance_valid(game.tester_menu)






func _lobby_starting() -> void :
	var lb: = NetLobby.i
	if lb == null or lb.lobby == 0:
		return
	_check_schema()
	var s: = Net.session


	PlayerColour.picked = lb.colours.duplicate() if lb.colours_offered() else {}

	if lb.i_am_host():




		var seat: = lb.my_seat()
		s.stop("")
		s.my_team = NetLobby.side_of(seat) if seat != "" else 0
		s.my_force = NetLobby.force_of(seat) if seat != "" else 0
		s.human_sides = [ not lb.side_members(0).is_empty(), not lb.side_members(1).is_empty()]
		s.side_forces = [maxi(1, lb.side_members(0).size()), maxi(1, lb.side_members(1).size())]
		_lobby_seats_wanted = lb.side_members(0).size() + lb.side_members(1).size() - 1
		if lb.royale():
			s.human_sides = Royale.seats_to_sides(lb)
			s.side_forces = []
			_lobby_seats_wanted = s.human_sides.count(true) - 1
		_lobby_host_pending = true
		print("[net] START from the lobby: %s, host on side %d force %d, humans %s, forces %s; the map first, the host after, %d joiner(s) to wait for" % [
			lb.mode(), s.my_team, s.my_force, str(s.human_sides), str(s.side_forces), _lobby_seats_wanted])

		s.host_versus = lb.mode() == "PvP"
		if lb.royale():
			s.host_versus = true
			Royale.begin_lobby(game, true)
			_refresh_menu()
			return


		if lb.hunt():
			var lay: Vector2i = lb.hunt_layout()
			var hs: Array = []
			var sf: Array = []
			var people: = 0
			for k in lay.x:
				hs.append( not lb.side_members(k).is_empty())
				sf.append(maxi(1, lb.hunt_in_play(k)))
				people += lb.side_members(k).size()
			s.human_sides = hs
			s.side_forces = sf
			_lobby_seats_wanted = people - 1
			s.host_versus = hs.count(true) >= 2
			Hunt.begin_lobby(game, lb, s.host_versus)
			_refresh_menu()
			return



		if lb.rts():
			var rw: = lb.side_members(0).size()
			var re: = lb.side_members(1).size()
			s.side_forces = [maxi(1, rw if rw > 0 else re), maxi(1, re if re > 0 else rw)]




			if MatchSeats.on:
				var bk: Dictionary = RtsLobby.book(lb)
				MatchSeats.seat_session(s, bk, seat)
				s.seat_place = (bk.place as Dictionary).duplicate()
				var seated: = 0
				for st: String in lb.seats_now():
					seated += int(int(lb.seats.get(st, 0)) != 0)
				_lobby_seats_wanted = seated - 1
				s.host_versus = (bk.humans as Array).count(true) >= 2
				var lay: = RtsLobby.layout(lb)
				print("[net] ...%s: humans %s, forces %s, the general's seats %s, %s" % [MatchSeats.word(lay.x, lay.y), 
					str(s.human_sides), str(s.side_forces), str(bk.general), "PvP" if s.host_versus else "CO-OP"])
			RtsLobby.begin_lobby(game, lb, s.host_versus)
			_refresh_menu()
			return

		if lb.sandbox():
			s.side_forces = [1, 1]
			SandboxLobby.begin_lobby(game, lb, s.host_versus)
			_refresh_menu()
			return



		if MatchSeats.on:
			var fpeople: = {}
			for st: String in lb.seats_now():
				if int(lb.seats.get(st, 0)) != 0:
					fpeople[st] = true
			var fb: Dictionary = MatchSeats.book(2, lb.front_seats(), fpeople, false)
			s.seat_place = (fb.place as Dictionary).duplicate()
			if seat != "":
				s.my_force = int(s.seat_place.get(seat, s.my_force))
		TesterCampaign.begin_onemap(game, s.host_versus)
	else:

		_menu_note = "The host is building the map first. Your game joins by itself when it is up."
		var on_other: = String(LOBBY_HOST.wait_words(lb))
		if on_other != "":
			_menu_note = on_other
		_menu_note_until = Time.get_ticks_msec() + 120000
	_refresh_menu()








func _lobby_ready() -> void :
	var lb: = NetLobby.i
	if lb == null or not lb.joinable_now():
		return
	var s: = Net.session
	if Net.role != Net.Role.OFF:
		if Net.old_lobby_join or s.steam_client_of(lb.host_id):
			return
		print("[net] joining %s's match: closing this machine's %s first" % [lb.name_of(lb.host_id), 
			"own hosting (a match hosted before)" if Net.is_host() else "join to another game (%s)" % s._address])
	_check_schema()
	s.join_steam(lb.host_id)
	_refresh_menu()




func _lobby_host_now() -> void :
	_lobby_host_pending = false
	var lb: = NetLobby.i
	var s: = Net.session
	if lb == null or lb.lobby == 0:
		return
	if s.host_steam() != OK:
		LOBBY_HOST.gave_up(lb)
		lb.reopen()
		return
	lb.ready_to_join_now()
	if game.campaign != null and _lobby_seats_wanted > 0:
		game.campaign.set_speed(0)
		_lobby_hold_t = LOBBY_HOLD_S
		if game.campaign.war != null:
			game.campaign.war.say(game.player_team, "The war waits for the others to load in.", Vector2.INF)
	elif _lobby_seats_wanted > 0 and lobby_wait_on:
		lobby_wait()
	else:
		lb.playing_now()
	s.offer_match()
	print("[net] hosting from the lobby: the map is up, %d joiner(s) to wait for" % _lobby_seats_wanted)







static var lobby_wait_on: bool = not UserArgs.args.has("--oldlobbygo")
var _lobby_paused: = false


func lobby_wait() -> void :
	_lobby_hold_t = LOBBY_HOLD_S
	_lobby_paused = true
	game.get_tree().paused = true



func lobby_cancel() -> void :
	_lobby_hold_t = 0.0
	_lobby_paused = false
	_lobby_host_pending = false



func lobby_waiting() -> bool:
	return _lobby_paused




func _lobby_hold(delta: float) -> void :
	if _lobby_hold_t <= 0.0:
		return
	_lobby_hold_t -= delta

	if _lobby_paused and not game.get_tree().paused:
		game.get_tree().paused = true
	var live_n: = 0
	for id in Net.session.clients:
		if Net.session.clients[id].stage == Net.Stage.LIVE:
			live_n += 1
	if live_n >= _lobby_seats_wanted or _lobby_hold_t <= 0.0:
		_lobby_hold_t = 0.0
		if _lobby_paused:
			_lobby_paused = false
			game.get_tree().paused = false
		if game.campaign != null:
			game.campaign.set_speed(1)
			if game.campaign.war != null:
				game.campaign.war.say(game.player_team, "The war begins." if live_n >= _lobby_seats_wanted
					else "The war begins; %d of %d are in." % [live_n, _lobby_seats_wanted], Vector2.INF)
		if NetLobby.i != null:
			NetLobby.i.playing_now()
		print("[net] the war released: %d of %d joiners in" % [live_n, _lobby_seats_wanted])




func attach_menu(m: TesterMenu) -> void :
	_menu = m
	m.host_pressed.connect(_menu_host)
	m.join_requested.connect(_menu_join)
	m.leave_pressed.connect( func() -> void : Net.session.stop("left"))
	m.join_page_toggled.connect( func(on: bool) -> void : Net.session.listen_lan(on))
	m.mode_toggled.connect(_menu_mode)
	m.invite_copy_pressed.connect(_menu_copy_invite)
	m.let_in_requested.connect(_menu_let_in)
	m.return_copy_pressed.connect(_menu_copy_return)
	m.set_join_address(_last_join())
	_refresh_menu()
	if _netmenu == "join":


		m._show_page.call_deferred(false, false, true)
	elif _netmenu == "host":
		m._on_host_btn.call_deferred()
	elif _netmenu == "maps":

		m._on_play.call_deferred()


func _refresh_menu() -> void :
	if _menu == null or not is_instance_valid(_menu):
		return
	var s: = Net.session
	var text: = s.last_status
	if Net.is_host():
		var n: = 0
		for id in s.clients:
			if s.clients[id].stage >= Net.Stage.WAITING:
				n += 1
		var lines: Array[String] = [
			"HOSTING  " + ("VERSUS: you against them, one side each" if s.host_versus
				else "CO-OP: you and them against the AI"), 
			Net.address_line()]
		lines.append_array(s.reach_lines())
		var code: = s.invite()
		if code != "":
			lines.append("Invite code:  " + code + ("  (a Tailscale address: only for a player on your tailnet)"
				if s.invite_is_tailscale() else ""))
		if n > 0:
			lines.append("Your opponent is in. Press PLAY." if s.host_versus else
				"%d player%s with you. Press PLAY and they come too." % [n, "" if n == 1 else "s"])
		else:
			lines.append("Waiting for a player to JOIN.")
		if _menu_note != "" and Time.get_ticks_msec() < _menu_note_until:
			lines.append(_menu_note)
		text = "\n".join(lines)
	elif Net.role == Net.Role.OFF and s.last_reason != "":
		text = s.last_reason
	_menu.set_net_state(Net.role, s.stage, text, s.lan_hosts, s.host_versus, s.invite(), 
		s.return_code)




func _tick_modetest(delta: float) -> void :
	_modetest_t -= delta
	if _modetest_t > 0.0 or _menu == null or not is_instance_valid(_menu):
		return
	_modetest_t = 1.5
	_modetest_step += 1
	var s: = Net.session
	match _modetest_step:
		1:
			print("[modetest] hosting=%s mode=%s focus=%s" % [Net.is_host(), 
				"VERSUS" if s.host_versus else "CO-OP", _modetest_focus()])
		2, 4:
			print("[modetest] press ENTER on %s" % _modetest_focus())
			var e: = InputEventKey.new()
			e.keycode = KEY_ENTER
			e.pressed = true
			Input.parse_input_event(e)
			var u: = InputEventKey.new()
			u.keycode = KEY_ENTER
			u.pressed = false
			Input.parse_input_event(u)
		3:
			print("[modetest] %s  after one press: mode=%s" % [
				"PASS" if s.host_versus else "FAIL", "VERSUS" if s.host_versus else "CO-OP"])
		5:
			print("[modetest] %s  after a second press: mode=%s" % [
				"PASS" if not s.host_versus else "FAIL", "VERSUS" if s.host_versus else "CO-OP"])
			get_tree().quit(0 if not s.host_versus else 1)
	return


func _modetest_focus() -> String:
	var f = _menu.get_viewport().gui_get_focus_owner()
	return (f as Button).text if f is Button else str(f)


func _menu_host() -> void :
	if Net.is_host():
		Net.session.stop("The host stopped hosting.")
	else:
		_check_schema()
		Net.session.host(_menu_port, true)
	_refresh_menu()


func _menu_join(addr: String) -> void :
	addr = addr.strip_edges()
	if addr == "":
		return
	_save_join(addr)
	_check_schema()
	Net.session.join(addr)
	_refresh_menu()




func _menu_mode() -> void :
	var s: = Net.session
	if not s.host_versus and s._others(0) > 1:
		_note("VERSUS is one against one, and %d players are with you." % s._others(0))
		return
	s.host_versus = not s.host_versus
	_refresh_menu()


func _menu_copy_invite() -> void :
	var code: = Net.session.invite()
	if code == "":
		return
	DisplayServer.clipboard_set(code)
	_note("Copied %s. Send it to your tester; they paste it on their JOIN page." % code)



func _menu_let_in(code: String) -> void :
	code = code.strip_edges()
	if code == "":
		return
	_note(Net.session.let_in(code))



func _menu_copy_return() -> void :
	var code: = Net.session.return_code
	if code == "":
		return
	DisplayServer.clipboard_set(code)
	_menu.set_join_note("Copied %s. Send it to the host." % code)





func _chat_team(id: int) -> int:



	if Net.session != null:
		if id == 1 and Net.session.my_team >= 0:
			return int(Net.session.my_team) | (int(Net.session.my_force) << 4)
		var c: Dictionary = Net.session.clients.get(id, {})
		if c.has("team") and int(c.team) >= 0:
			return int(c.team) | (int(c.get("force", 0)) << 4)
	var vs: bool = Net.session.host_versus
	if game.cfg != null and game.arena != null and not game._menu_backdrop:
		vs = game.cfg.versus
	return (0 if id == 1 else 1) if vs else 0


func _on_chat_line(from_id: int, who: String, team: int, text: String) -> void :
	if test_running():
		_test_chat.append([from_id, who, team & 15, text])


func _tick_chattest(delta: float) -> void :
	if _chat == null or _chattest_step >= 16:
		return
	if _chattest_t < 0.0:
		_chattest_t = 9.0
	_chattest_t -= delta
	if _chattest_t > 0.0:
		return

	_chattest_t = 0.6 if DisplayServer.get_name() == "headless" else 2.5
	_chattest_step += 1
	var said: = "flank left, I hold the village"
	var team_said: = "hold the bridge"
	match _chattest_step:
		1:
			_chat_key(KEY_ENTER)
		2:
			_chat_check(_chat.is_open() and ChatBox.typing, "ENTER opens the chat line in a match")
			_chattest_pivot = game._cam_pivot.position
			_chat_key(KEY_W, true)
		3:
			_chat_check(game._cam_pivot.position.distance_to(_chattest_pivot) < 0.01, 
				"a held W does not pan the camera while the line is open")
			_chat_key(KEY_W, false)
			_chat_key(KEY_ESCAPE)
		4:
			_chat_check( not _chat.is_open() and not ChatBox.typing and not get_tree().paused
				and not (game.pause_menu != null and game.pause_menu.is_open), 
				"ESC closes the line and does not open the pause menu")
			_chat_key(KEY_T)
		5:
			_chat_check(_chat.is_open() == game.locked, "T opens it in the locked build%s" % (
				"" if game.locked else " (unlocked: T stays an order)"))

			if not _chat.is_open() and not game.locked:
				_chat.open()
			if _chat.is_open():
				_chat._edit.insert_text_at_caret(said)
		6:

			_chat_key(KEY_ENTER)
		7:
			var last: Array = _test_chat[_test_chat.size() - 1] if not _test_chat.is_empty() else []
			_chat_check( not _chat.is_open() and not last.is_empty() and str(last[3]) == said
				and int(last[0]) == 1, "ENTER sends the line (it came back as the host's) and closes it")
			_chattest_pivot = game._cam_pivot.position
			_chat_key(KEY_W, true)
		8:
			_chat_check(game._cam_pivot.position.distance_to(_chattest_pivot) > 0.05, 
				"with the line closed, a held W pans again (the control)")
			_chat_key(KEY_W, false)

		9:
			_chat_key(KEY_ENTER)
		10:
			_chat_key(KEY_TAB)
		11:
			_chat_check(_chat.is_open() and _chat._team_only, "TAB turns the open line to the team")
			_chat._edit.insert_text_at_caret(team_said)
			_chat_key(KEY_ENTER)
		12:
			_chat_check(_chat_came(ChatBox.TEAM_TAG + team_said) and _chat_shows(ChatBox.TEAM_TAG + team_said), 
				"a TEAM line goes out marked as the team's, and shows on its own side")

			var other: = 1 - (int(game.player_team) & 1)
			_chat.add_line(99, "chattest", other, ChatBox.TEAM_TAG + "their own plan")
			_chat.add_line(99, "chattest", other, "good luck")
		13:
			_chat_check( not _chat_shows(ChatBox.TEAM_TAG + "their own plan") and _chat_shows("good luck"), 
				"the other side's TEAM line is not drawn here, its line to everybody is")
			_chat_check( not _chat.is_open() and _chat._unread >= 1
				and _chat._chip.text == "CHAT   %d NEW" % _chat._unread and _chat._chip.visible, 
				"closed, the chip counts what came in (%s)" % _chat._chip.text)
			_chat._team_only = false
			_chat._submit("/who")
			var who: Array = _chat._lines[_chat._lines.size() - 1] if not _chat._lines.is_empty() else []
			_chat_check( not who.is_empty() and int(who[1]) == 0 and str(who[4]).begins_with("in this game: ")
				and str(who[4]).count(",") >= 1, "/who lists everybody in the game (%s)" % (
					str(who[4]) if not who.is_empty() else "nothing"))
			_chat._submit("/nosuchthing")
			var bad: Array = _chat._lines[_chat._lines.size() - 1] if not _chat._lines.is_empty() else []
			_chat_check( not bad.is_empty() and str(bad[4]).begins_with("no such command"), 
				"a wrong command answered on this screen alone")
			_chat._submit("/fps")
		14:
			var fps: = false
			for l in _test_chat:
				if int(l[0]) == 1 and str(l[3]).contains(" fps ") and str(l[3]).contains(" ms a frame"):
					fps = true
			_chat_check(fps, "/fps says this machine's frame rate and card to everybody")
			_chat._submit("/here")
		15:
			var mark: = false
			for l in _test_chat:
				if int(l[0]) == 1 and str(l[3]).begins_with(ChatBox.MARK_TAG):
					mark = true
			var look: = false
			for r in _chat._rows:
				if r.visible and r.get_parsed_text().contains("LOOK"):
					look = true
			_chat_check(mark and look, "/here sends a mark everybody can LOOK at (sent %s, drawn %s)"
				%[mark, look])
		16:
			_chat_check(ChatLog.kept >= 6 and (ChatLog.sent >= 4 or not SentryReport.on), 
				"every line kept in the play log (%d), and on the host sent to Sentry as logs (%s)" % [
					ChatLog.kept, str(ChatLog.sent) if SentryReport.on else "Sentry off in this run"])



func _chat_came(text: String) -> bool:
	for l in _test_chat:
		if str(l[3]) == text:
			return true
	return false


func _chat_shows(text: String) -> bool:
	for l in _chat._lines:
		if str(l[4]) == text:
			return true
	return false


func _chat_key(k: Key, down: = true) -> void :
	var e: = InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	if down and k != KEY_W:
		var u: = InputEventKey.new()
		u.keycode = k
		u.physical_keycode = k
		u.pressed = false
		Input.parse_input_event(u)


func _chat_check(ok: bool, what: String) -> void :
	_chattest_ran += 1
	if ok:
		_chattest_passed += 1
	print("[chattest] %s  %s" % ["PASS" if ok else "FAIL", what])


func _test_return_path(port: int) -> String:
	return "user://nettest_return_%d.txt" % port


func _note(t: String) -> void :
	_menu_note = t
	_menu_note_until = Time.get_ticks_msec() + 8000
	_refresh_menu()





func _on_client_left(_id: int, who: String, was_live: bool) -> void :

	if NetLeaveTest.on and _test_pid > 0:
		NetLeaveTest.pending = true
		call_deferred("_test_leave_judge")

	if game.royale != null:
		game.royale.person_left(Net.session.left_team, who)
		return

	if game.hunt != null:
		game.hunt.person_left(Net.session.left_team, Net.session.left_force, who)
		return

	if was_live and game.campaign != null:
		CampaignLeaver.hand_over(game, Net.session.left_team, Net.session.left_force)
	if not was_live or game.cfg == null or not game.cfg.versus:
		return

	if game.campaign != null:
		return
	if game.arena == null or game._menu_backdrop or game.match_over:
		return


	if VersusLeaver.on:
		VersusLeaver.left(game, who)
		return
	game.net_forfeit(0, "%s left the match" % who)


func _last_join() -> String:
	var c: = ConfigFile.new()
	if PlainVar.load_config(c, CFG_PATH) != OK:
		return ""
	return str(c.get_value("net", "last_join", ""))


func _save_join(addr: String) -> void :
	var c: = ConfigFile.new()
	PlainVar.load_config(c, CFG_PATH)
	c.set_value("net", "last_join", addr)
	c.save(CFG_PATH)




func _tick_overlay(delta: float) -> void :
	_overlay_t -= delta
	if _overlay_t > 0.0:
		return
	_overlay_t = 0.5


	if NetStatusLine.on:
		var st: = _status_words()
		_status_line().show_state(st[0], st[1], st[2])
		if _overlay_layer != null:
			_overlay_layer.visible = false
		return
	var text: = ""
	if game.arena != null and not game._menu_backdrop:
		if Net.is_host():
			var n: = 0
			for id in Net.session.clients:
				if Net.session.clients[id].stage == Net.Stage.LIVE:
					n += 1
			if _lobby_paused:
				text = "WAITING FOR THE OTHERS TO LOAD IN. %d of %d" % [n, _lobby_seats_wanted]
			elif game.cfg != null and game.cfg.versus:

				text = "VERSUS. You are %s. Your opponent is in." % Game.TEAM_NAME[clampi(game.player_team, 0, Game.TEAM_NAME.size() - 1)]\
				if n > 0 else "VERSUS. You are %s, waiting for your opponent to join."\
				%Game.TEAM_NAME[clampi(game.player_team, 0, Game.TEAM_NAME.size() - 1)]
			else:
				text = ("CO-OP. Hosting, %d with you." % n) if n > 0\
				else "HOSTING. Nobody has joined yet."
		elif _in_net_match:


			var quiet: int = Net.session.silence_ms(1)


			var tag: = "VERSUS. You are %s." % Game.TEAM_NAME[clampi(game.player_team, 0, Game.TEAM_NAME.size() - 1)]\
			if game.cfg != null and game.cfg.versus else "CO-OP"
			if quiet > 3000:
				text = "%s. %s's game is NOT RESPONDING, %d s" % [tag, 
					Net.session.host_name, quiet / 1000]
			else:
				text = "%s. %s's game, %d ms" % [tag, Net.session.host_name, 
					int(Net.session.rtt_ms)]
	_set_overlay(text)


func _set_overlay(text: String) -> void :
	if text == "":
		if _overlay_layer != null:
			_overlay_layer.visible = false
		return
	if _overlay_layer == null:
		_overlay_layer = CanvasLayer.new()
		_overlay_layer.layer = 45
		add_child(_overlay_layer)
		_overlay = Label.new()
		_overlay.add_theme_font_size_override("font_size", 15)
		_overlay.add_theme_color_override("font_color", Color(0.83, 0.68, 0.36))
		_overlay.add_theme_constant_override("outline_size", 6)
		_overlay.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))



		_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_overlay.offset_left = PauseMenu.ICON_INSET + PauseMenu.ICON_W + 14.0
		_overlay.offset_top = PauseMenu.ICON_INSET + 11.0
		_overlay.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_overlay_layer.add_child(_overlay)
	_overlay_layer.visible = true
	_overlay.text = text



func _status_line() -> NetStatusLine:
	if _status == null or not is_instance_valid(_status):
		_status = NetStatusLine.new()
		_status.game = game
		add_child(_status)
	return _status




func _status_words() -> Array:
	if game.arena == null or game._menu_backdrop:
		return ["", "", ""]


	if ReplayPlay.active and _in_net_match:
		return ["", "", ""]
	var team: = String(Game.TEAM_NAME[clampi(game.player_team, 0, Game.TEAM_NAME.size() - 1)])
	var versus: bool = game.cfg != null and game.cfg.versus
	if Net.is_host():
		var n: = 0
		for id in Net.session.clients:
			if Net.session.clients[id].stage == Net.Stage.LIVE:
				n += 1
		if _lobby_paused:
			return ["", "", "WAITING FOR THE OTHERS TO LOAD IN · %d OF %d" % [n, _lobby_seats_wanted]]
		if versus:
			if n > 0:
				return ["VERSUS · YOU ARE %s" % team, "VERSUS · %s" % team, ""]
			return ["", "", "VERSUS · YOU ARE %s · WAITING FOR YOUR OPPONENT TO JOIN" % team]
		if n > 0:
			return ["CO-OP · %d WITH YOU" % n, "CO-OP", ""]
		return ["", "", "HOSTING · NOBODY HAS JOINED YET"]
	if not _in_net_match:
		return ["", "", ""]

	if not _catch.is_empty():
		return ["", "", "CATCHING UP WITH THE WAR · %d %%" % int(round(catch_share() * 100.0))]
	var tag: = ("VERSUS · YOU ARE %s" % team) if versus else "CO-OP"

	if Net.session.watching:
		tag = "WATCHING · NO ARMY HERE IS YOURS"
	var host: = String(Net.session.host_name).to_upper()
	var quiet: int = Net.session.silence_ms(1)
	if quiet > 3000:
		return ["", "", "%s'S GAME IS NOT RESPONDING · %d S" % [host, quiet / 1000]]
	var ms: = int(Net.session.rtt_ms)
	return ["%s · %s'S GAME · %d MS" % [tag, host, ms], "%d MS" % ms, ""]


func _tick_stats(delta: float) -> void :
	if not _log_on:
		return
	_stat_t += delta
	if _stat_t < 5.0:
		return
	_stat_t = 0.0
	var st: = Net.session.take_stats()
	var out_kb: = 0.0
	var in_kb: = 0.0
	for k in st.out:
		out_kb += float(st.out[k]) / 1024.0
	for k in st["in"]:
		in_kb += float(st["in"][k]) / 1024.0
	print("[net] %s out %.1f KB/s in %.1f KB/s rtt %.0f ms men %d queue %d shots %d/%d blasts %d/%d" % [
		"host" if Net.is_host() else "client", out_kb, in_kb, float(st.rtt), 
		game.soldiers.size(), _queue.size(), sent_shots, applied_shots, 
		sent_blasts, applied_blasts])





func _follow(rt: int) -> void :
	if _cam_ring.is_empty() or game._cam_pivot == null:
		return
	var ai: = 0
	for i in _cam_ring.size():
		if int(_cam_ring[i][0]) <= rt:
			ai = i
		else:
			break
	var a: Array = _cam_ring[ai]
	var e: Array = a
	var k: = 0.0
	if ai + 1 < _cam_ring.size() and int(a[0]) <= rt:
		e = _cam_ring[ai + 1]
		k = clampf(float(rt - int(a[0])) / float(maxi(int(e[0]) - int(a[0]), 1)), 0.0, 1.0)
	if not _cam_took:
		_cam_took = true
		game._end_intro()
	game._cam_pivot.position = (a[1] as Vector3).lerp(e[1], k)
	game._cam_zoom = lerpf(float(a[2]), float(e[2]), k)
	game._zoom_to = game._cam_zoom
	game._cam_yaw = lerpf(float(a[3]), float(e[3]), k)
	game._apply_camera()




func ask_shot() -> void :
	if _shots_dir == "" or not _live or not Net.tells():
		return
	_shot_seq += 1
	var when : = Time.get_ticks_usec() + 250000
	_shot_at.append([ when , _shot_seq])
	var nb: = Net.packet(Net.Msg.NOTE)
	nb.put_u8(Note.SHOOT)
	nb.put_u64( when )
	nb.put_u32(_shot_seq)
	Net.session.send(nb, 0)





func _shots_due(now: int) -> void :
	if _shots_dir == "":
		return
	while not _shot_at.is_empty() and int(_shot_at[0][0]) <= now:
		var e: Array = _shot_at.pop_front()
		_grab("%s/%s_%02d.png" % [_shots_dir, "host" if Net.tells() else "join", int(e[1])])


func _grab(path: String) -> void :


	await get_tree().process_frame
	RenderingServer.force_draw(false, 0.0)
	await get_tree().process_frame
	var tex: = get_viewport().get_texture()
	if tex == null:
		return
	var img: = tex.get_image()
	if img != null and img.save_png(path) == OK:
		print("[netshot] %s" % path)


func _test_spawn_child(port: int) -> void :



	var pass_args: Array[String] = []
	if UserArgs.args.has("--log"):
		pass_args.append("--log")
	if UserArgs.args.has("--lock"):
		pass_args.append("--lock")

	if UserArgs.args.has("--bench"):
		pass_args.append("--bench")
	if _test_punch:
		pass_args.append("--netpunchtest")

	if UserArgs.args.has("--nettest-forfeit"):
		pass_args.append("--nettest-forfeit")


	if UserArgs.args.has("--nettest-marks"):
		pass_args.append("--nettest-marks")


	for a in ["--nettest-floorview", "--oldfloorfill", "--oldfloorhover"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-housefob", "--nohousefob", "--nettest-housefall"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--oldhousestand", "--noroadretry", "--oldflagroads", "--nooghq", "--oldflagrings", "--oldflagcover", 
			"--oldhousedress", "--oldhousestores", "--oldhouseroofnet", "--oldbview", "--oldcellar", "--nobigbase", 
			"--oldmouths", "--nowildflank", "--oldstackhead", "--olddemomap", "--oldhousefell"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--nettest-click"):
		pass_args.append("--nettest-click")


	if UserArgs.args.has("--oldplaystanding"):
		pass_args.append("--oldplaystanding")
	if UserArgs.args.has("--oldmarkfollow"):
		pass_args.append("--oldmarkfollow")


	for a in ["--oldtoprow", "--oldchatplace", "--oldrowwrap", "--oldlayerwalk", "--oldalertline", "--oldchatsearch"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if NetLeaveTest.on:
		pass_args.append("--nettest-leave")


	for a in ["--nettest-drag", "--dragtestlog", "--olddragjoin"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--nettest-endbattle"):
		pass_args.append("--nettest-endbattle")

	for a in ["--nettest-wayback", "--nowayback"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nettest-strike", "--oldstrikeclick"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	if UserArgs.args.has("--nettest-fpv"):
		pass_args.append("--nettest-fpv")



	if UserArgs.args.has("--nettest-bridgetank"):
		pass_args.append("--nettest-bridgetank")

	if UserArgs.args.has("--nettest-free"):
		pass_args.append("--nettest-free")

	if UserArgs.args.has("--nettest-take"):
		pass_args.append("--nettest-take")

	if UserArgs.args.has("--nettest-rooftake"):
		pass_args.append("--nettest-rooftake")


	if UserArgs.args.has("--frameposeall"):
		pass_args.append("--frameposeall")


	if UserArgs.args.has("--oldriglimp"):
		pass_args.append("--oldriglimp")



	for a in UserArgs.args:
		if String(a).begins_with("--bodyrigs="):
			pass_args.append(String(a))




	if UserArgs.args.has("--noshroud"):
		pass_args.append("--noshroud")


	if UserArgs.args.has("--noraiseowed"):
		pass_args.append("--noraiseowed")


	if UserArgs.args.has("--oldcitycars"):
		pass_args.append("--oldcitycars")

	if UserArgs.args.has("--noglass"):
		pass_args.append("--noglass")

	for vflag: String in ["--novillageglass", "--novillagedoors"]:
		if UserArgs.args.has(vflag):
			pass_args.append(vflag)




	for zflag: String in UserArgs.args:
		if zflag.begins_with("--netzoom="):
			pass_args.append("--zoom=" + zflag.substr(10))
		elif zflag == "--nocrackair" or zflag == "--nocrackthump" or zflag.begins_with("--crackair=")\
		or zflag.begins_with("--crackthump=") or zflag == "--cracktest":


			pass_args.append(zflag)


	if UserArgs.args.has("--gunfirelog"):
		pass_args.append("--gunfirelog")


	if UserArgs.args.has("--nettest-lines"):
		pass_args.append("--nettest-lines")

	if UserArgs.args.has("--nettest-brush"):
		pass_args.append("--nettest-brush")

	for a in ["--oldgatecorridor", "--oldtrenchfit"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--nettest-carry"):
		pass_args.append("--nettest-carry")


	if UserArgs.args.has("--nettest-netlines"):
		pass_args.append("--nettest-netlines")


	if _test_nestlip:
		pass_args.append("--nettest-nestlip")


	if UserArgs.args.has("--nettest-pit"):
		pass_args.append("--nettest-pit")


	if UserArgs.args.has("--nettest-bunker"):
		pass_args.append("--nettest-bunker")


	if UserArgs.args.has("--nettest-mortarroof"):
		pass_args.append("--nettest-mortarroof")


	if UserArgs.args.has("--nuketest=joiner"):
		pass_args.append("--nuketest=joiner")


	if UserArgs.args.has("--nuke"):
		pass_args.append("--nuke")


	for a in UserArgs.args:
		if String(a).begins_with("--nettest-silo") or String(a).begins_with("--silocountdown="):
			pass_args.append(String(a))


	for a in UserArgs.args:
		if String(a).begins_with("--covertakedir=") or String(a) == "--nocovertake":
			pass_args.append(String(a))


	if UserArgs.args.has("--oldedge"):
		pass_args.append("--oldedge")


	for a in ["--nettest-atgm", "--noatgm"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-recon", "--norecon"]:
		if UserArgs.args.has(a):
			pass_args.append(a)





	for a in ["--nettest-roofdrop", "--cityblocks", "--oldroofrope", "--notownblocks"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-m113", "--nohatchgunner", "--oldscreen", "--oldmgtracers"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--royalego", "--royaleplain", "--noroyalequiet", "--nettest-carrier", "--nettest-stack", "--nettest-mechsquad", "--mechsquads", "--nomechsquad", "--noroofrockets", "--nocarrierweave", 
			"--norpglead", "--olddischargers", "--oldpiecestack"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nettest-utility", "--oldcratesdeck", "--oldwalkin", "--nohullwarm"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-mrap", "--nomrap", "--nohatchgunner"]:
		if UserArgs.args.has(a):
			pass_args.append(a)




	for a in ["--nettest-riflesmoke", "--oldrifleblast", "--norifleblast", "--nettest-vehiclesmoke", "--oldvehiclesmoke", 
			"--oldmuzzlewind"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-impacts", "--oldimpacts", "--nostrikelumps"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	for a in ["--nettest-jeep", "--nojeep", "--nojeepteam", "--nojeepsmoke"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-ugv", "--nougv", "--nougvcook", "--nougvlamp", "--nougvcard", "--nougvhunt", "--noaiugv"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-ied", "--noied", "--noaiied"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-hullwalk", "--oldhullcover", "--nohullhand"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-deckmount", "--nodeckmount", "--nodeckrack", "--oldmanpadsrange"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-bought", "--noapcs", "--oldapcguns", "--oldbmpguns", "--nettest-squadcard=atgm", 
			"--nettest-squadcard=support"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-sf", "--nosf"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-ordered", "--oldorderedsquad"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-liptake", "--liptake", "--noliptake"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--aidtake", "--noaidtake", "--aidlog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--crouchset", "--nocrouchset"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--runcovertake", "--noruncovertake", "--dragtake", "--nodragtake", "--scoottake", "--noscoottake", 
			"--nettakeslog", "--nonettakes"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--takefilm"):
		pass_args.append("--netcam")

	for a in ["--nettest-blindtake", "--blindtake", "--noblindtake", "--nosnapturn"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--oldblindgate", "--oldblindtactics", "--oldblinddive", "--oldblindtip"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nooutpostgarrison", "--nonetgarrison", "--oldnest", "--oldnestrate", "--oldnestlook", "--oldnestsound", 
			"--oldmortarreach", "--oldmortarpace", "--oldmortarfall", "--nomortarpost", "--oldtrenchgears", "--oldtrenchstay", 
			"--oldtrenchbound", "--nooverpass", "--oldplankstill", "--oldposttake", "--nopostmarks", "--nettest-garrison", 
			"--nettest-posttake"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--outpostmen", "--nooutpost", "--nooutpostrunners", "--nooutpostmedics", "--nooutpostfight", 
			"--nooutpostshelter", "--nooutpostrally", "--nonetpostrunners", "--noplankduck"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--oldsigns", "--nosignwords", "--nettest-signs"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-droptake", "--droptake", "--nodroptake"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-climbtake", "--climbtake", "--noclimbtake"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-ammocook", "--noammocook"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-hesco", "--nohescofob"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-outpost", "--nooutpost", "--oldfobdoor", "--oldpostclick"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--oldflakair", "--oldkubfirst", "--noairevade", "--noaiairthreat"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-tos", "--notos", "--notoscook"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-scud", "--noscud", "--noscudfx", "--noaiscud", "--scudfast", "--noscudshock"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--nettest-grad"):
		pass_args.append("--nettest-grad")

	for a in ["--nettest-bm13", "--nobm13"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-paper", "--oldpaperwire", "--nettest-repair"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	for a in ["--nettest-pithulls", "--oldpitfit", "--oldpitnet", "--oldpitdig", "--oldpitdrape"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nettest-t90", "--nettest-t72", "--not72", "--nogunlay", "--noaerialsway"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-zu", "--oldtechnical"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nettest-blockfall", "--oldbreachscan", "--oldrubbleedge", "--oldstoreyredraw"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-flags", "--nettest-assault", "--noonemapflags", "--nodigin"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-depots", "--noonemapdepots", "--olddepotkinds", "--notankcapture"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-fireatwill", "--oldfreefire", "--nettest-cnote", "--nettest-massblow"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-squads", "--oldsquadwire", "--nettest-ownsquads", "--oldsquadnumbers"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-ctrlgroups", "--oldctrlgroup", "--oldhullpoint", "--nohulldetach"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--oldspares", "--oldmags"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-skirmishnote", "--noskirmishnote"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if _test_slow_catchup > 0.0:
		pass_args.append("--nettest-slowcatchup=%s" % str(_test_slow_catchup))

	for a in ["--nettest-gununit", "--oldgunzero"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nohowitzer", "--nettest-howitzer", "--nettest-gunorders", "--oldgunorders", "--nettest-digger", "--nodigger", 
			"--oldtrenchcost"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-gunair", "--noairburst", "--noairplate", "--noairsteel"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--oldflakburst", "--oldshotpuff", "--oldflakstrike"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-alerts", "--noalerts", "--noalertping", "--alertlog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-masts", "--nomastreplay", "--notowers", "--nodesertriverwater"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-frontsight", "--nofrontsight", "--nofoghold", "--campaignfog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-mortarsmoke", "--nomortarsmoke", "--nomortarsmokecall", "--oldmortarstub"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	for a in ["--nettest-quiet", "--quietunits", "--noquietunits", "--nettest-direct", "--nettest-cease", 

			"--nettest-dugplace", "--oldfobplace", "--oldfobroof", "--nofobantenna", "--startfob"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-ride", "--oldmounted", "--oldparkcover", "--oldhullchase"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-neworders", "--newcommandui", "--oldcommandui", "--nodirectrocket", "--oldshiftclick"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	if UserArgs.args.has("--noassaultplays"):
		pass_args.append("--noassaultplays")

	if UserArgs.args.has("--nettest-auto=byhand"):
		pass_args.append("--nettest-auto=byhand")

	for a in ["--nettest-pause", "--nompause"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nothird", "--oldfoe", "--nettest-three", "--oldjoinerteams", "--oldseats", "--nofrontthree"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-black", "--noblackfog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-debris", "--noblastdebris", "--nodebrisstrikes", "--nodebristrails", "--nodebrisground", "--nodebrisrogue"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-roomsmoke", "--roomsmokelog", "--noroomsmoke", "--nosmokekeepout"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in UserArgs.args:
		if a in ["--nettest-buildingfire", "--nobuildingfire"] or String(a).begins_with("--bfchance="):
			pass_args.append(a)


	for a in ["--househitshadow", "--oldhousehitshadow"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-househit", "--nohousehit", "--nohouserockets"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--nettest-cannonhit", "--oldcannonhit", "--oldcannonglare", "--oldairmiss", "--oldflaktos", 
			"--oldflakshare", "--oldflaklink", "--oldifvcannon"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-roomblast", "--roomblastlog", "--noroomblast"]:
		if UserArgs.args.has(a):
			pass_args.append(a)




	for a in ["--olddebrisreach", "--olddebrisfar", "--olddebristrails"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in ["--nettest-sbuild", "--nosandboxbuild", "--nodeploybuild"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--noairfield", "--oldtownflags", "--nochase", "--olddefencekits", "--nokeytips", "--oldtunnelkey", 
			"--nofreeform", "--nosupportsquad", "--oldmarksmanglass", "--olddiggerkinds", "--olddiggerauto", "--oldnetline", 
			"--oldliveraise", "--burrowslice", "--olddoublefob", "--oldwetleg", "--oldunitcentre", "--nohighground", 
			"--oldparkedfight", "--oldgunroom", "--olddigon", "--oldhatchcancel", "--olddiggerwheel"]:
		if UserArgs.args.has(a):
			pass_args.append(a)

	for a in UserArgs.args:
		if a.begins_with("--netlag=") or a == "--oldnetdraw":
			pass_args.append(a)

	if UserArgs.args.has("--nolobbyhost"):
		pass_args.append("--nolobbyhost")





	for a in ["--pupcrew", "--oldpupcrew", "--oldnetunpack", "--netunpackverify", "--netunpackpool", "--oldstubwalk"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	for a in ["--nojoinhz", "--oldjointick", "--jointickaudit", "--oldwirefast", "--oldrestclock", "--nolorrybudget", "--nolorryfar", "--nolivehz", "--nompcrews", 
			"--baseairdropplane", "--nolorrypoint", "--noquietfield", "--oldlobbyasks"]:
		if UserArgs.args.has(a):
			pass_args.append(a)
	for a in UserArgs.args:
		if a.begins_with("--livehz=") or a.begins_with("--lorrybudget="):
			pass_args.append(a)


	for a in ["--oldwallfar", "--oldkitfar", "--oldfarout", "--oldhullfar"]:
		if UserArgs.args.has(a):
			pass_args.append(a)




	for a in UserArgs.args:
		if a in ["--mpcrew", "--mpcrewtick", "--nompcrew", "--nompcrewtick", "--crewaudit", "--crewauditstrict", 
				"--nomulticore", "--noposecrew"]\
				or a.begins_with("--crewmin="):
			pass_args.append(a)



	for a in ["--noidletakes", "--nohurttakes", "--idlefast", "--idlelog", "--hurtfast", "--hurtlog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nogunfit", "--gunfitlog"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	if UserArgs.args.has("--westseasonkit"):
		pass_args.append("--westseasonkit")

	if UserArgs.args.has("--oldwestrifle"):
		pass_args.append("--oldwestrifle")


	for a in UserArgs.args:
		if a == "--oldloadframe" or a == "--loadslices" or a == "--loadparts" or a.begins_with("--loadslice="):
			pass_args.append(a)



	for a in ["--oldcatchupframe", "--oldpausesilence", "--oldwatcherwords", "--oldfoblink", "--oldwoodcap"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--noinfantrymode", "--nomalls", "--oldplotwalk", "--oldshedwalk", "--oldmallrooms"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in ["--oldblockground", "--oldhouserooms", "--oldhouseclick", "--oldmanclick"]:
		if UserArgs.args.has(a):
			pass_args.append(a)



	for a in ["--nofrontmorale", "--nofrontline", "--nofrontcollapse", "--oldfrontcap", "--oldsidelimits", 
			"--oldfrontlorry", "--nofrontzones", "--nozonerings", "--nofrontreserve", "--nofrontreservechip", 
			"--noammoradius", "--noammoring", "--oldammotrips", "--notruckfollow", "--oldfrontmags", "--nocutoff", 
			"--oldmechprice", 



			"--oldmapui", "--oldtraindrawer", "--nozonehint", "--nofrontnews", "--noammoglow", "--oldpitplace", 
			"--oldroadcut", "--oldfoblorries", "--oldtruckload", 


			"--oldfrontpurse", "--oldfrontmen", "--frontaa", "--nofrontaa", "--oldfobshare", 


			"--oldzonelimit", "--nozonelimit", "--zonelimit", "--oldzoneletters", "--oldzonemap", "--oldzonesaid", "--oldzoneerrands", 
			"--oldzonetake", 



			"--oldlorryback", "--oldlorrydown", "--oldlorrydust", "--oldreserverow", "--oldcardsend"]:
		if UserArgs.args.has(a):
			pass_args.append(a)


	for a in UserArgs.args:
		if a.begins_with("--nettest-replayrec="):
			pass_args.append("--replayrec=" + a.substr(20))
		elif a == "--replaytrace":
			pass_args.append(a)
	var args: Array[String] = ["--headless", "--path", 
		ProjectSettings.globalize_path("res://"), "--quit-after", "400000"]



	if UserArgs.args.has("--childdebug"):
		args.insert(0, "-d")


	for a in UserArgs.args:
		if a.begins_with("--childlog="):
			args.append("--log-file")
			args.append(ProjectSettings.globalize_path(a.substr(11)) if a.substr(11).begins_with("res://") else a.substr(11))
	args.append("--")
	args.append_array(pass_args)
	args.append("--join=127.0.0.1:%d" % port)
	args.append("--nettest-child")
	_test_pid = OS.create_process(OS.get_executable_path(), args)
	print("[nettest] host: spawned the joiner, pid %d" % _test_pid)


func _test_record() -> void :
	for id in _objs:
		var o = _objs[id]
		if not is_instance_valid(o) or not (o is Node3D) or (o is Soldier and o.retired):
			continue
		if not _test_hist.has(id):
			_test_hist[id] = []
		var h: Array = _test_hist[id]
		h.append([_tick_usec, (o as Node3D).global_position])
		if h.size() > 360:
			h.pop_front()


func _test_host_tick() -> void :
	if NetLeaveTest.pending:
		return
	var now: = Time.get_ticks_msec()
	while not _test_pending.is_empty()\
	and int(_test_pending[0].get("rt", 0)) < _tick_usec - 400000:
		_test_judge(_test_pending.pop_front())
	if _test_punch and _test_let_in_ms < 0 and FileAccess.file_exists(_test_return_path(Net.session._port)):
		_test_return_code = FileAccess.get_file_as_string(_test_return_path(Net.session._port)).strip_edges()
		DirAccess.remove_absolute(_test_return_path(Net.session._port))
		_test_let_in_ms = now
		print("[nettest] host: LET PLAYER IN with %s -- %s" % [_test_return_code, 
			Net.session.let_in(_test_return_code)])
	if _live and _test_t0 >= 0 and not _test_chat_sent and now - _test_t0 > 2500:
		_test_chat_sent = true
		Net.session.send_chat("host says [b]hello[/b]")
	if _test_tester and not _test_played and game.tester_menu != null:
		for cid in Net.session.clients:
			if Net.session.clients[cid].stage == Net.Stage.WAITING:
				_test_played = true
				if _test_auto:



					print("[nettest] host: the SANDBOX's PLAY, as a tester would, %s"
						%("deployed by hand once the joiner is live" if _test_hand else "deployed for it"))
					Sandbox.autodeploy = not _test_hand
					game._on_tester_auto_battle(false)
				else:
					print("[nettest] host: PLAY on the tester menu, as a tester would")
					game._on_tester_play(_test_tester_map)
				break


	if _test_pid > 0 and not OS.is_process_running(_test_pid):
		print("[nettest] FAIL  the joiner's process ended before the test did")
		_test_quit(1)
		return
	if _test_t0 >= 0 and not _live:
		print("[nettest] FAIL  the joiner left the match")
		_test_quit(1)
		return
	if _test_hand and _test_t0 >= 0:
		_test_hand_tick(now)
	if _test_t0 < 0:
		if _live:
			_test_t0 = now
			print("[nettest] host: the joiner is live")
		elif now > 300000:
			print("[nettest] FAIL  the joiner never went live")
			_test_quit(1)
		return
	if _test_handup and not _handup_staged and now - _test_t0 > 3000:
		_handup_staged = true
		_stage_handup()
	if _test_rope and not _rope_staged and now - _test_t0 > 3000:
		_rope_staged = true
		_stage_rope()
	if _test_drown and not _test_drowned and now - _test_t0 > 3000:
		_test_drowned = true
		_stage_drown()
	if _test_prone:
		_stage_prone(now - _test_t0)
	if _test_ktake and _test_t0 >= 0:
		_stage_ktake(now - _test_t0)
	if _test_jam and not _jam_staged and now - _test_t0 > 9000:
		_jam_staged = true
		var n: = 0
		for s in game.soldiers:
			if n < 3 and is_instance_valid(s) and not s.dead and not s.downed\
			and s.cls != null and not s.cls.has_bipod and not s.jammed():
				s.jam_now()
				n += 1
		print("[nettest] host: %d rifles jammed" % n)
	if _test_free and not _test_freed and now - _test_t0 > 18000:
		_test_freed = true
		_stage_free()
	if _test_take and not _test_taken and now - _test_t0 > 14000:
		_test_taken = true
		_stage_take()
	if _test_pass and not _test_passed and now - _test_t0 > 14000:
		_test_passed = true
		_stage_pass()
	if _test_nestlip and not _nestlip_staged and now - _test_t0 > 3000:
		_nestlip_staged = true
		_stage_nest_lip()
	if _test_nestlip and _nestlip_nest != null and is_instance_valid(_nestlip_nest):
		_watch_nest_lip()
	if now - _test_t0 >= int(_test_s * 1000.0):
		_test_finish()




func _stage_nest_lip() -> void :
	var tr = game.trench
	if tr == null or tr.runs == null or game.arena == null or game.arena.spawns.is_empty():
		_nestlip_why = "no trench field"
		return


	if game.has_method("human_team") and game.human_team(1):
		var l1: = _dig_front(1)
		print("[nettest] host: a fire trench dug in front of team 1 for the joiner's own gun: %s"
			%("yes" if not l1.is_empty() else "NO ground"))
	var front: = TrenchBrush.enemy_front(game.arena, 0)
	var line: = _dig_front(0)
	if line.is_empty():
		_nestlip_why = "no ground for a trench in front of team 0"
		return
	var arc: = TrenchBrush.arc_of(line)
	var mid: = TrenchBrush.point_at(line, arc, arc[arc.size() - 1] * 0.5, 0.0)
	var f3: = Vector3(front.x, 0.0, front.y)
	var site: Dictionary = tr.nest_lip(Vector3(mid.x, 0.0, mid.y) + f3 * 1.4, 0, f3)
	if not bool(site.get("ok", false)):
		_nestlip_why = "the edge refused: %s" % site.get("why", "nothing near")
		return
	var n = game.build_mg_nest(site.at, 0, site.out, site.out)
	if n == null or not n.lip:
		_nestlip_why = "the gun was not built on the edge"
		return


	var best: = _pass_man(n.station())
	if best == null:
		_nestlip_why = "no rifleman of team 0"
		return
	best.global_position = n.station()
	best.reset_physics_interpolation()
	n.mount(best, best.brain)
	_nestlip_man = best
	_nestlip_nest = n
	print("[nettest] host: a gun on a trench's edge at %s, %s put on it" % [n.global_position, 
		best.name])




func _watch_nest_lip() -> void :
	var n: = _nestlip_nest
	if n.manned() and n.gunner == _nestlip_man:
		if _nestlip_freed and not _nestlip_back:
			_nestlip_back = true
			_nestlip_back_y = _nestlip_man.global_position.y
			print("[nettest] host: %s back on the gun on the trench's edge (y %.2f)"
				%[_nestlip_man.name, _nestlip_back_y])
		_nestlip_was_on = true
	elif _nestlip_was_on and not n.manned() and not _nestlip_freed:
		_nestlip_freed = true
		print("[nettest] host: the gun on the trench's edge is free")

	if _nestlip_freed and not _nestlip_back and _nestlip_said < 12\
	and is_instance_valid(_nestlip_man) and Time.get_ticks_msec() >= _nestlip_say_at:
		_nestlip_said += 1
		_nestlip_say_at = Time.get_ticks_msec() + 2000
		var m: = _nestlip_man
		var b = m.brain
		print("[nettest] host: %s off the gun %.1f m from its station (y %.2f), act %d, its walker %s, order %s, state %s, his squad %s"
			%[m.name, Vector2(m.global_position.x - n.station().x, m.global_position.z - n.station().z).length(), 
				m.global_position.y, m.gun_act, n.walker == m, 
				b.order_at if b != null and b.has_order() else "none", 
				b.state if b != null else -1, b.squad.name if b != null and b.squad != null else "-"])



func _dig_front(team: int) -> PackedVector2Array:
	var tr = game.trench
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var side: = Vector2( - front.y, front.x)
	var sp: Vector3 = game.arena.spawns[team % game.arena.spawns.size()]
	var kind: = TrenchBrush.kind_named("fire")
	var style: = TrenchBrush.style_named("drawn")
	var scale: = clampf(game.arena.half / 120.0, 0.25, 1.0)
	var line: = PackedVector2Array()
	for dist: float in [24.0, 36.0, 50.0, 66.0]:
		for lat: float in [0.0, -20.0, 20.0, -40.0, 40.0]:
			var o: = Vector2(sp.x, sp.z) + (front * dist + side * lat) * scale
			var raw: = PackedVector2Array()
			for i in 17:
				raw.append(o + side * (float(i) - 8.0))
			var made: = TrenchBrush.make(raw, style, front, tr.runs)
			var l: PackedVector2Array = made.line
			if l.size() < 2:
				continue
			var bad: = false
			for f in TrenchBrush.check_line(made.dense, kind, tr, tr.runs, game.arena.half, 
					made.snap_a != Vector2.INF, made.snap_b != Vector2.INF):
				bad = bad or f != TrenchBrush.Bad.OK
			if bad:
				continue
			var id: int = tr.plan_stroke(l, kind, front, team)
			if id == 0:
				continue
			tr.dig_stroke_now(id, true)
			line = l
			break
		if not line.is_empty():
			break
	return line









func _stage_pass() -> void :
	var tr = game.get("trench")
	var runs: TrenchRuns = tr.runs if tr != null else null
	if runs == null:
		print("[nettest] host: no trenches to pass in")
		return
	if runs._gp.is_empty():
		runs._build_graph()
	var tp = Soldier.TRENCH_PASS
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4242
	var used: Array[Vector2] = []
	var tries: = 0
	while _pass_pairs < 3 and tries < 4000 and runs._gp.size() > 1:
		tries += 1
		var a2: Vector2 = runs._gp[rng.randi_range(0, runs._gp.size() - 1)]
		var b2: Vector2 = runs._gp[rng.randi_range(0, runs._gp.size() - 1)]
		var dd: = a2.distance_to(b2)
		if dd < 10.0 or dd > 18.0:
			continue
		var clear: = true
		for u in used:
			if u.distance_to(a2) < 25.0 or u.distance_to(b2) < 25.0:
				clear = false
				break
		if not clear:
			continue
		var a: = Vector3(a2.x, - TrenchRuns.DEPTH + 0.02, a2.y)
		var b: = Vector3(b2.x, - TrenchRuns.DEPTH + 0.02, b2.y)
		var r: = runs.route(a, b)
		if r.is_empty():
			continue

		var narrow: = true
		var p: = a
		for w in r:
			var d: = Vector2(w.x - p.x, w.z - p.z)
			if d.length() > 0.3:
				var m: = Vector2(p.x + w.x, p.z + w.z) * 0.5
				var n: = Vector2( - d.y, d.x).normalized()
				if tp._wall(runs, m, n, 2.6) + tp._wall(runs, m, - n, 2.6) > tp.NARROW:
					narrow = false
					break
			p = w
		if not narrow:
			continue
		var back: = runs.route(b, a)
		if back.is_empty():
			continue


		var ma: = _pass_man(a)
		var mb: = _pass_man(b)
		if ma == null or mb == null:
			break
		ma.global_position = a
		mb.global_position = b
		ma.reset_physics_interpolation()
		mb.reset_physics_interpolation()
		ma.follow(r, Soldier.RUN_SPEED)
		mb.follow(back, Soldier.RUN_SPEED)
		used.append(a2)
		used.append(b2)
		_pass_pairs += 1
	print("[nettest] host: %d pairs of men sent past each other down a narrow trench" % _pass_pairs)





func _stage_handup() -> void :
	var free: Array = []
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and s.team == 0\
		and s.carrier == null and not s.below and not s.blast_helpless()\
		and s.brain != null and not s.brain.suspended\
		and s.cls != null and s.cls.kind == SoldierClass.Kind.RIFLEMAN:
			free.append(s)
	var i: = 0
	while i + 1 < free.size() and _handup_n < 2:
		var man: Soldier = free[i]
		var mate: Soldier = free[i + 1]
		i += 2
		var p: = man.global_position
		mate.global_position = Vector3(p.x + 3.5, p.y, p.z + 1.0)
		mate.reset_physics_interpolation()
		man.knock_back(p + Vector3(-1.2, 0.0, 0.5), 8.0, true, Soldier.FLING_GRENADE)
		man._lie_more = 6.0
		_handup_n += 1
	print("[nettest] host: %d men knocked flat with a mate beside each" % _handup_n)







func _stage_rope() -> void :
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != 1:
			continue
		var able: Array = sq.alive()
		if able.size() < 4:
			continue
		var mid: = Vector3.ZERO
		for a in able:
			mid += a.body.global_position
		mid /= float(able.size())
		var m = able[able.size() - 1]
		var s: Soldier = m.body
		if s.carrier != null or s.below:
			continue
		var spot: = Vector3.INF
		for k in 8:
			var ang: = TAU * float(k) / 8.0
			var p: = mid + Vector3(cos(ang), 0.0, sin(ang)) * 7.0
			if game.map != null and game.map.covers(p) and not game.map.is_solid_world(p)\
			and game.map.walk_clear(mid, p) and _open_round(p, 3.0):
				spot = Vector3(p.x, s.global_position.y, p.z)
				break
		if spot == Vector3.INF:
			continue
		s.global_position = spot
		s.reset_physics_interpolation()


		var from: Soldier = null
		for o in game.soldiers:
			if is_instance_valid(o) and o.team != 1 and not o.dead and not o.downed:
				from = o
				break
		s.take_damage(999.0, from)
		sq.rope_wanted[m] = SimClock.ms()
		_rope_n += 1
		break
	print("[nettest] host: %d man put down in the open and wanted on a rope" % _rope_n)




func _open_round(p: Vector3, r: float) -> bool:
	var k: = - r
	while k <= r:
		var l: = - r
		while l <= r:
			var q: = p + Vector3(k, 0.0, l)
			if not game.map.covers(q) or game.map.is_solid_world(q):
				return false
			l += 0.5
		k += 0.5
	return true




func _pass_man(at: Vector3) -> Soldier:
	var sq = game._spawn_squad(0, game.squads.size(), at, [SoldierClass.Kind.RIFLEMAN])
	if sq == null or sq.leader == null:
		return null
	sq.player = game.human_team(0)
	sq.objective = at
	var s: Soldier = sq.leader.body
	s.brain.suspended = true
	s.halt()
	return s




func _stage_drown() -> void :
	var a = game.arena
	var w = a.water if a != null else null
	if w == null:
		print("[nettest] host: no river to drown anybody in")
		return
	var spots: Array[Vector3] = []
	var lim: float = a.half - 20.0
	for r in w.rivers:
		for k in range(4, r.pts.size() - 4, 7):
			var c: Vector2 = r.pts[k]
			if absf(c.x) < lim and absf(c.y) < lim and w.depth_at(c) > DrownMotion.DEEP + 0.4:
				spots.append(Vector3(c.x, WaterNet.WATER_Y - 0.3, c.y))
			if spots.size() >= 3:
				break
		if spots.size() >= 3:
			break
	for s in game.soldiers:
		if _test_drown_n >= spots.size():
			break
		if s.dead or s.downed or s.team != 0 or s.carrier != null or s.below\
		or s.drown_t >= 0.0:
			continue
		s.global_position = spots[_test_drown_n]
		s.into_the_river(0.5)
		_test_drown_n += 1
	print("[nettest] host: %d men put into the river" % _test_drown_n)






const FREE_CLEAR: = 14.0
const FREE_FAR: = 60.0


func _stage_free() -> void :
	var sur = game.get("surrender")
	if sur == null or command == null or game.map == null:
		print("[nettest] host: no surrender layer to stage a prisoner with")
		return
	var jt: int = command._joiner_team()
	var home: Vector3 = game._home(jt)
	var inward: Vector3 = game._inward(jt)
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var spot: = Vector3.INF
	for d in [50.0, 65.0, 80.0, 40.0, 95.0]:
		for o in [0.0, 18.0, -18.0, 36.0, -36.0]:
			var p: Vector3 = home + inward * d + side * o
			p.y = 0.0
			if not game.map.covers(p) or game.map.is_solid_world(p):
				continue
			var w = game.arena.water if game.arena != null else null
			if w != null and w.wet(Vector2(p.x, p.z), 2.0):
				continue
			var clear: = true
			for s in game.soldiers:
				if not is_instance_valid(s) or s.dead or s.retired:
					continue
				var fd: = Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length()
				if fd < (FREE_CLEAR if s.team == jt else FREE_FAR):
					clear = false
					break
			if clear:
				spot = p
				break
		if spot != Vector3.INF:
			break
	if spot == Vector3.INF:
		print("[nettest] host: no open ground clear of everybody to stage a prisoner on")
		return
	var man: Soldier = null
	var best: = INF
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != jt or s.dead or s.downed or s.surrendered\
		or s.retired or s.carrier != null or s.below or s.brain == null\
		or s.brain.suspended or s.cls.kind != SoldierClass.Kind.RIFLEMAN:
			continue
		var d2: = s.global_position.distance_squared_to(spot)
		if d2 < best:
			best = d2
			man = s
	if man == null:
		print("[nettest] host: no rifleman of side %d to stage as a prisoner" % jt)
		return
	man.brain.clear_order(true)
	man.halt()
	man.global_position = spot
	var gave: bool = sur.force(man)
	print("[nettest] host: a man of side %d put %.0f m out from his base with his hands up: %s"
		%[jt, home.distance_to(spot), "yes" if gave else "could not be made to give up"])





func _stage_take() -> void :
	var sur = game.get("surrender")
	if sur == null or command == null or game.map == null:
		print("[nettest] host: no surrender layer to stage a prisoner with")
		return
	var jt: int = command._joiner_team()
	var home: Vector3 = game._home(jt)
	var inward: Vector3 = game._inward(jt)
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var spot: = Vector3.INF
	for d in [45.0, 60.0, 75.0, 90.0]:
		for o in [0.0, 18.0, -18.0, 36.0, -36.0]:
			var p: Vector3 = home + inward * d + side * o
			p.y = 0.0
			if not game.map.covers(p) or game.map.is_solid_world(p):
				continue
			var w = game.arena.water if game.arena != null else null
			if w != null and w.wet(Vector2(p.x, p.z), 2.0):
				continue
			var clear: = true
			for s in game.soldiers:
				if not is_instance_valid(s) or s.dead or s.retired:
					continue
				var fd: = Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length()
				if fd < (FREE_CLEAR if s.team == jt else FREE_FAR):
					clear = false
					break
			if clear:
				spot = p
				break
		if spot != Vector3.INF:
			break
	if spot == Vector3.INF:
		print("[nettest] host: no open ground clear of everybody to stage a prisoner on")
		return
	var man: Soldier = null
	for s in game.soldiers:
		if is_instance_valid(s) and s.team != jt and not s.dead and not s.downed and not s.surrendered\
		and not s.retired and s.carrier == null and not s.below and s.brain != null\
		and not s.brain.suspended and s.cls.kind == SoldierClass.Kind.RIFLEMAN:
			man = s
			break
	if man == null:
		print("[nettest] host: no rifleman of the joiner's enemy to stage as a prisoner")
		return
	man.brain.clear_order(true)
	man.halt()
	man.global_position = spot
	man.reset_physics_interpolation()
	var gave: bool = sur.force(man)
	var c = sur.record_of(man)
	if c != null:

		if c.captor != null:
			sur._free_guard(c.captor)
			c.captor = null
			man.captor = null
			c.phase = Surrender.Phase.HANDS_UP
			c.t = 0.0

			sur.taken = maxi(0, int(sur.taken) - 1)
		c.parked = true


	var stood: = 0
	for k in 3:
		var at: Vector3 = spot + (home - spot).normalized() * 14.0 + side * float(k - 1) * 3.0
		var b = game._spawn_rts_man(jt, Vector3(at.x, 0.0, at.z), SoldierClass.Kind.RIFLEMAN)
		if b != null:
			b.clear_order(true)
			stood += 1
	print("[nettest] host: a man of side %d put %.0f m out from the joiner's base, his hands up and left standing: %s; %d of the joiner's men stood by him"
		%[man.team, home.distance_to(spot), "yes" if gave and c != null else "could not be made to give up", stood])




func _stage_ktake(t: int) -> void :
	var cb = preload("res://scripts/units/cover_body.gd")
	if not _ktake_staged and t > 11000:
		_ktake_staged = true
		var taken: = {}


		var not_joiners: = 1 if command != null and command._joiner_team() == 0 else 0
		var men: Array = []
		for side in [not_joiners, 1 - not_joiners]:
			for s in game.soldiers:
				if s.team == side:
					men.append(s)


		for s in men:
			if _ktake_men.size() >= 3:
				break
			if s.cover_body != null and not s.cover_body._dealt:
				s.cover_body.deal()
			if s.dead or s.downed or s.carrier != null or s.below or s.brain == null\
			or s.cover_body == null or not s.cover_body.mine\
			or (s.team != not_joiners and (s.brain.build_ordered or s.brain.has_order())):
				continue
			var best: CoverPoint = null
			for cp: CoverPoint in game.cover.points:
				if cp.kind != CoverPoint.Kind.LOW or taken.has(cp) or cp.window or cp.upper\
				or cp.carrier != null or cp.brace_at.y == INF\
				or cp.brace_at.y - cp.position.y > cb.MAX_TOP:
					continue
				if best == null or cp.position.distance_squared_to(s.global_position)\
				< best.position.distance_squared_to(s.global_position):
					best = cp
			if best == null:
				continue
			taken[best] = true
			s.brain.suspended = true
			s.halt()
			s.global_position = best.position + Vector3.UP * 0.05
			_ktake_men.append(s)
			_ktake_slots.append(best)


		var highs: = 0
		for s in men:
			if highs >= 2 or not cb.high_on:
				break
			if _ktake_men.has(s) or s.dead or s.downed or s.carrier != null or s.below\
			or s.brain == null or s.cover_body == null or not s.cover_body.mine\
			or (s.team != not_joiners and (s.brain.build_ordered or s.brain.has_order())):
				continue
			var best: CoverPoint = null
			for cp: CoverPoint in game.cover.points:
				if cp.kind != CoverPoint.Kind.HIGH or cp.low or taken.has(cp) or cp.window\
				or cp.upper or cp.carrier != null or cp.is_tree()\
				or cp.lean_axis.length_squared() < 0.01:
					continue
				if best == null or cp.position.distance_squared_to(s.global_position)\
				< best.position.distance_squared_to(s.global_position):
					best = cp
			if best == null:
				break
			taken[best] = true
			s.brain.suspended = true
			s.halt()
			s.global_position = best.position + Vector3.UP * 0.05
			_ktake_men.append(s)
			_ktake_slots.append(best)
			highs += 1
		var why: = {}
		for s in men:
			for k in ["dead", "downed", "aboard", "below", "no set", "not dealt"]:
				var on: = false
				match k:
					"dead": on = s.dead
					"downed": on = s.downed
					"aboard": on = s.carrier != null
					"below": on = s.below
					"no set": on = s.cover_body == null
					"not dealt": on = s.cover_body != null and not s.cover_body.mine
				if on:
					why["t%d %s" % [s.team, k]] = int(why.get("t%d %s" % [s.team, k], 0)) + 1
		var lows: = 0
		for cp: CoverPoint in game.cover.points:
			if cp.kind == CoverPoint.Kind.LOW and not cp.window and not cp.upper\
			and cp.carrier == null and cp.brace_at.y < INF\
			and cp.brace_at.y - cp.position.y <= cb.MAX_TOP:
				lows += 1
		print("[nettest] host: %d men of Kubold's cover set put on low walls and %d at tall walls' corners (%d low slots; %s)"
			%[_ktake_men.size() - highs, highs, lows, str(why)])
	if not _ktake_staged or _ktake_freed:
		return
	if t > 40000:
		_ktake_freed = true
		for s in _ktake_men:
			if is_instance_valid(s) and s.brain != null:
				s.brain.suspended = false
		return
	var up: = (t / 3000) % 2 == 1
	for i in _ktake_men.size():
		var s: Soldier = _ktake_men[i]
		if not is_instance_valid(s) or s.dead or s.downed:
			continue
		var cp: CoverPoint = _ktake_slots[i]
		if cp.kind == CoverPoint.Kind.HIGH:
			var right: = cp.normal.cross(Vector3.UP)
			s.cover_body.say(cb.Want.HIGH, up, 1.0 if cp.lean_axis.dot(right) >= 0.0 else -1.0, 
				cp.position, cp.normal, cb._edge_of(cp))
			s.set_stance(0.0)
			s.face( - cp.normal)
			if up:
				s.aim(cp.position + cp.lean_axis * 8.0 - cp.normal * 20.0 + Vector3.UP * 0.5, 0.016, true)
			else:
				s.stop_aiming()
			continue
		s.cover_body.say(cb.Want.LOW, up, 1.0, cp.position, cp.normal, Vector3.INF, cp.brace_at)
		s.set_stance(0.06 if up else 1.0)
		s.set_brace(cp.brace_at, up)
		s.face( - cp.normal)
		if up:
			s.aim(cp.position - cp.normal * 20.0 + Vector3.UP * 0.5, 0.016, true)
		else:
			s.stop_aiming()



func _stage_prone(t: int) -> void :



	if _prone_stage == 0 and t > 11000:
		_prone_stage = 1

		var not_joiners: = 1 if command != null and command._joiner_team() == 0 else 0
		for side in [not_joiners, 1 - not_joiners]:
			for s in game.soldiers:
				if _prone_men.size() >= 3:
					break
				if s.dead or s.downed or s.team != side or s.carrier != null or s.below\
				or s.brain == null or s.brain.build_ordered or not s.may_go_prone():
					continue
				s.brain.suspended = true
				s.halt()
				if _test_panic and s.prone != null:
					s.prone.panic = 1.0
				if s.go_prone(0.6):
					_prone_men.append(s)
				else:
					s.brain.suspended = false
		print("[nettest] host: %d men down%s" % [_prone_men.size(), 
			", panicked" if _test_panic else ""])
	elif _prone_stage == 1 and t > 15500:
		_prone_stage = 2
		if _prone_men.size() > 0 and is_instance_valid(_prone_men[0]):
			var a: = _prone_men[0]
			a.prone_crawl(PackedVector3Array([a.global_position
				- a.global_transform.basis.z * 2.5]), 0.3, false)
		var rolled: = false
		var r: Soldier = null


		for k in range(1, _prone_men.size()):
			if rolled or not is_instance_valid(_prone_men[k]):
				continue
			r = _prone_men[k]
			rolled = r.prone.roll(1, 0.5) or r.prone.roll(-1, 0.5)
		if r != null:
			if not rolled:
				var what: = []
				var space: = r.get_world_3d().direct_space_state
				for side in [1, -1]:
					var o: Vector3 = r.global_position + Vector3.UP * 0.22
					var q: = PhysicsRayQueryParameters3D.create(o, 
						o + r.prone.right() * float(side) * ProneBody.ROLL_ROOM, 
						Soldier.LAYER_WORLD, [r.get_rid()])
					var hit: = space.intersect_ray(q)
					what.append("%s at %s" % [str(hit.get("collider")), 
						str(hit.get("position", Vector3.INF))] if not hit.is_empty() else "clear")
				print("[nettest] host: no room to roll at %s (phase %d, move %d, act %s): %s" % [
					r.global_position, r.prone.phase, r.prone.move, 
					r.prone.clip.key if r.prone.clip != null else "-", " / ".join(what)])
		print("[nettest] host: a crawl and a roll (%s)" % rolled)
	elif _prone_stage == 2 and t > 21500:
		_prone_stage = 3
		if _prone_men.size() > 2 and is_instance_valid(_prone_men[2]):
			_prone_men[2].get_up_from_prone(0.4, false)


		var back: = false
		for k in [1, 0]:
			if back or k >= _prone_men.size() or not is_instance_valid(_prone_men[k]):
				continue
			var a: = _prone_men[k]
			if a.prone != null and a.prone.lying() and a.prone.move == ProneBody.Move.NONE\
			and not a.prone.rolling():
				if _test_panic:
					a.prone.panic = 1.0
				back = a.go_recline(a.global_transform.basis.z)
		print("[nettest] host: one up again, one onto his back (%s)" % back)
	elif _prone_stage == 3 and t > 25500:
		_prone_stage = 4
		for s in _prone_men:
			if is_instance_valid(s) and s.brain != null:
				s.brain.suspended = false


func _on_note(_from: int, b: StreamPeerBuffer) -> void :
	if not Net.is_host():

		if b.get_u8() == Note.SHOOT:
			var when : = b.get_u64()
			_shot_at.append([int( when ), b.get_u32()])
		return
	var sub: = b.get_u8()
	if sub != Note.REPORT:
		return
	var r = b.get_var(false)
	if typeof(r) != TYPE_DICTIONARY:
		return


	_test_pending.append(r)


func _test_judge(r: Dictionary) -> void :
	var rt: int = int(r.get("rt", 0))
	var pos: Dictionary = r.get("pos", {})
	var compared: = 0
	for id in pos:
		var hp = _hist_at(int(id), rt)
		if hp == null:
			continue
		var err: float = (hp as Vector3).distance_to(pos[id])
		_test_err.append(err)



		var ho = obj(int(id))


		var hp_was = _hist_at(int(id), rt - 500000)
		var moved_m: = Vector2((hp as Vector3).x - (hp_was as Vector3).x, (hp as Vector3).z
			- (hp_was as Vector3).z).length() if hp_was != null else 0.0
		var aboard: bool = ho is Soldier and is_instance_valid(ho) and ((ho as Soldier).carrier != null\
		or (ho as Soldier).bay_hidden)
		if aboard:
			_test_err_aboard.append(err)
		else:
			_test_err_afoot.append(err)
		if moved_m > 0.25:
			_test_err_walk.append(err)


			_test_lag_walk.append(err / (moved_m / 0.5) * 1000.0)
		else:
			_test_err_stand.append(err)
			if err > 0.25 and _test_stand_said < 24 and UserArgs.args.has("--log") and ho is Soldier\
			and is_instance_valid(ho):
				_test_stand_said += 1
				var hs: Soldier = ho
				var wn = game.arena.water if game != null and game.arena != null else null
				print("[nettest] standing %.2f m off: %s %s at %v (joiner %v)%s" % [err, hs.name, 
					hs.brain.state_name() if hs.brain != null and is_instance_valid(hs.brain) else "?", 
					hs.global_position.round(), (pos[id] as Vector3).round(), 
					(" water %.1f m" % wn.edge_at(Vector2(hs.global_position.x, hs.global_position.z))) if wn != null else ""])


		if err > 0.9 and UserArgs.args.has("--log"):
			var o = obj(int(id))
			if o is Soldier and is_instance_valid(o):
				var so: Soldier = o
				print("[nettest] off %.2f m: %s %s%s%s%s at %v (joiner %v)" % [err, so.name, 
					so.brain.state_name() if so.brain != null and is_instance_valid(so.brain) else "?", 
					"/ladder" if so.traversing_ladder() else "", "/below" if so.below else "", 
					"/cuffed" if so.cuffed else "", so.global_position.round(), (pos[id] as Vector3).round()])
		compared += 1
	_test_reports += 1
	var vary: Dictionary = r.get("vary", {})
	for vid in vary:
		var vs = _obj(int(vid))
		if vs is Soldier:
			_test_var_n += 1



			var mine: = "%s|%s|%d|%d|%d|%s" % [vs._run_clip, vs._idle_clip, vs._walk_variant, 
				vs.look, vs.winter_kit, rifle_tag(vs)]
			if str(vary[vid]) == mine:
				_test_var_ok += 1
				_test_var_late.erase(vid)
			else:
				_test_var_late[vid] = int(_test_var_late.get(vid, 0)) + 1
				_test_var_stuck += 1 if int(_test_var_late[vid]) >= 3 else 0
				if _test_var_said < 12 and UserArgs.args.has("--log"):


					_test_var_said += 1
					print("[nettest] vary off: %s (%s) host %s, joiner %s" % [vs.name, 
						SoldierClass.NAME[vs.cls.kind] if vs.cls != null else "?", mine, str(vary[vid])])
	_test_last = r
	_test_last_sent = _counts_at(rt)
	if command != null:
		command.test_watch(r)
	var world: = int(r.get("world", -1))
	var box_word: = "-"
	var host_box: = _test_box_at(rt)
	if host_box != "":
		_test_box_n += 1
		var same: = host_box == str(r.get("box", ""))
		if same:
			_test_box_ok += 1
		box_word = "same" if same else "DIFFERENT (host %s, joiner %s)" % [
			host_box, str(r.get("box", ""))]
		if not same and game.arena != null and not _test_box_t.is_empty()\
		and str(_test_box_t[_test_box_t.size() - 1][1]) == host_box:
			var jb: = str(r.get("box", ""))
			var jn: = int(jb.get_slice("/", 1).get_slice(":", 0))
			if jn > 0 and jn < game.arena.boxes.size():
				_test_box_pre_n += 1
				if boxes_hash(game.arena, jn) == jb:
					_test_box_pre_ok += 1
		if not same and not _test_box_said and game.arena != null:


			_test_box_said = true
			var jt: = int(str(r.get("box", "")).get_slice("/", 1).get_slice(":", 0))
			var bx: Array = game.arena.boxes
			for i in range(maxi(jt - 2, 0), mini(jt + 6, bx.size())):
				var bd: Dictionary = bx[i]
				print("        host box %d: %s at %s size %s%s" % [i, 
					str(bd.get("kind", bd.get("tag", bd.get("owner", "?")))), 
					str((bd.center as Vector3).round()), str((bd.size as Vector3).snapped(Vector3.ONE * 0.1)), 
					" dead" if bool(bd.dead) else ""])
	print("[nettest] report %d: %d men compared; joiner draws %d men; shots %d/%d blasts %d/%d crushes %d/%d; map after %d world events: %s" % [
		_test_reports, compared, int(r.get("men", 0)), 
		int(r.get("shots", 0)), int(_test_last_sent[1]), 
		int(r.get("blasts", 0)), int(_test_last_sent[2]), 
		int(r.get("crushes", 0)), int(_test_last_sent[3]), world, box_word])





static func rifle_tag(s: Soldier) -> String:
	var pose: = s._pose
	if pose == null or pose.rifle_node == null or not is_instance_valid(pose.rifle_node)\
	or pose.rifle_node.get_child_count() == 0:
		return "-"
	return String(pose.rifle_node.get_child(0).name)


func _hist_at(id: int, rt: int):
	var h: Array = _test_hist.get(id, [])
	if h.size() < 2 or int(h[0][0]) > rt or int(h[h.size() - 1][0]) < rt:
		return null
	for i in range(1, h.size()):
		if int(h[i][0]) >= rt:
			var t0: = int(h[i - 1][0])
			var t1: = int(h[i][0])
			var k: = clampf(float(rt - t0) / float(maxi(t1 - t0, 1)), 0.0, 1.0)
			return (h[i - 1][1] as Vector3).lerp(h[i][1], k)
	return null


func _counts_at(rt: int) -> Array:
	var best: Array = [0, 0, 0, 0]
	for c in _test_counts:
		if int(c[0]) <= rt:
			best = c
		else:
			break
	return best



func _test_hand_tick(now: int) -> void :
	var sb: Sandbox = game.sandbox
	if sb == null or sb.fighting() or _hand_stage >= 2:
		return
	if _hand_stage == 0:
		if now - _test_t0 < 2000:
			return
		sb.auto_place()
		var p0: Vector3 = game.cfg.sandbox_spawn(0)
		var p1: Vector3 = game.cfg.sandbox_spawn(1)
		game.cfg.forget_sandbox_spawns()
		sb.set_side(0)
		var ok0: = sb.place(p0)
		sb.set_side(1)
		var ok1: = true
		if _test_byhand:

			var rifle: = {}
			for c in AutoBattle.cards(Game.faction_of(1)):
				if int(c.tool) == CommandLayer.Tool.RIFLEMAN:
					rifle = c
			sb.hand.drop(1, rifle, p1, 4)
			sb.hand.scatter(1, {}, p1 + Vector3(0.0, 0.0, 18.0), 24.0)

			if sb.mind != null:
				sb.mind.scope = SandboxMind.Scope.BLUE
				sb.mind.step_rank(1)
			_byhand_grades = 0
			for s in game.soldiers:
				if is_instance_valid(s) and s.team == 0 and not s.dead and s.record != null:
					_byhand_grades += s.record.grade
		else:
			ok1 = sb.place(p1)
		sb.set_side(0)
		sb.select_all()
		var list: Array = sb.selected.duplicate()
		sb._rotate(list, sb._snapshot(list), Sandbox._middle(list), deg_to_rad(60.0))
		sb._settle(list)
		sb._select([])
		_hand_men = 0
		for t in 2:
			for u in sb.units[t]:
				if u is Soldier:
					_hand_men += 1
		print("[nettest] host: by hand -- BLUE down %s, RED down %s, %d men held, BLUE turned 60 deg"
			%[ok0, ok1, _hand_men])
		_hand_stage = 1
		_hand_at = now
		return
	if now - _hand_at < 4000:
		if SandboxNet.taken > 0 and _byhand_joiner_men == 0:
			_byhand_joiner_men = 0
			for u in sb.units[0]:
				if is_instance_valid(u) and u is Soldier:
					_byhand_joiner_men += 1
			_byhand_joiner_men -= _hand_men - _byhand_red_men()
		return
	for u in sb.units[0]:
		if u is Soldier and is_instance_valid(u):
			_hand_yaws[String(u.name)] = Sandbox._yaw(u)
	sb.start()
	print("[nettest] host: START, %.1f s after the armies went down" % ((now - _hand_at) / 1000.0))

	if _test_byhand:
		for q in game.squads:
			if is_instance_valid(q) and String(q.get_meta(&"sandbox_squad", "")) == "rifles":
				_byhand_preset = {"formed": q.formed, "hold": q.cmd == Squad.Cmd.HOLD, "team": q.team, 
					"men": q.alive().size()}
		print("[nettest] host: the joiner's ready-made squad at START: %s" % str(_byhand_preset))
	_hand_stage = 2
	if _test_byhand:
		_byhand_bring.call_deferred()



func _byhand_red_men() -> int:
	var n: = 0
	for u in game.sandbox.units[1]:
		if is_instance_valid(u) and u is Soldier:
			n += 1
	return n




func _byhand_bring() -> void :
	await game.get_tree().create_timer(3.0).timeout
	var sb: Sandbox = game.sandbox
	if sb == null or not sb.fighting():
		return
	sb.show_tray(true)
	sb.side = 1
	var rifle: = {}
	for c in AutoBattle.cards(Game.faction_of(1)):
		if int(c.tool) == CommandLayer.Tool.RIFLEMAN:
			rifle = c
	var at: Vector3 = game.cfg.sandbox_spawn(1)
	var made: = sb.hand.drop(1, rifle, at, 5)
	sb._release_live(made)
	sb.show_tray(false)
	_byhand_drop_men = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead:
			_byhand_drop_men += 1
	print("[nettest] host: %d of RED's men brought into the fight, %d men on the map" % [made.size(), _byhand_drop_men])



func _test_hand_judge() -> int:
	var fails: = 0
	var men: = int(_test_last.get("sb_deploy_men", 0))
	fails += _test_check(_hand_stage >= 2 and men >= _hand_men and _hand_men > 0, 
		"the joiner saw both armies put down while its deployment was up: %d men (host held %d)"
		%[men, _hand_men])
	var held: = int(_test_last.get("sb_held_ms", 0))
	fails += _test_check(held >= 2500, 
		"...held there, the joiner's fight not begun, until the host's START: %d ms" % held)
	fails += _test_check(bool(_test_last.get("sb_fight", false)), 
		"the joiner's fight began off the host's START (the economy's bit)")
	var theirs: Dictionary = _test_last.get("sb_yaw", {})
	var worst: = 0.0
	var seen: = 0
	for nm in _hand_yaws:
		var k: = "%s_n" % nm
		if not theirs.has(k):
			continue
		seen += 1
		worst = maxf(worst, absf(wrapf(float(theirs[k]) - float(_hand_yaws[nm]), - PI, PI)))
	fails += _test_check(seen >= maxi(_hand_yaws.size() - 1, 1) and worst < deg_to_rad(5.0), 
		"BLUE's men stood on the joiner turned as the host's: %d of %d, worst %.1f deg"
		%[seen, _hand_yaws.size(), rad_to_deg(worst)])
	if _test_byhand:
		fails += _test_check(SandboxNet.taken >= 1 and _byhand_joiner_men >= 3, 
			"the joiner's own drop on the deployment, through the host: %d taken, %d of its men put down" % [
				SandboxNet.taken, _byhand_joiner_men])
		var grades: = int(_test_last.get("sb_grades", -1))
		fails += _test_check(_byhand_grades > 0 and grades == _byhand_grades, 
			"BLUE's ranks off the AI PANEL on the joiner as on the host: grades %d (host %d)" % [grades, _byhand_grades])
		var most: = int(_test_last.get("sb_fight_bodies", 0))
		fails += _test_check(_byhand_drop_men > 0 and most >= _byhand_drop_men - 2, 
			"the men brought into the fight drawn on the joiner: %d at most (host %d then)" % [most, _byhand_drop_men])

		var figs: = int(_test_last.get("sb_preset_fig", 0))
		fails += _test_check( not _byhand_preset.is_empty() and bool(_byhand_preset.formed) and figs >= 1, 
			"READY-MADE SQUADS: the joiner's RIFLE SQUAD put down through the host, a made squad of %d (%s), its figure on the joiner's screen (%d)"
			%[int(_byhand_preset.get("men", 0)), str(_byhand_preset.get("formed", false)), figs])
		if SandboxGoals.hold_default:
			var jg: = int(_test_last.get("sb_goal", -1))
			var hg: = SandboxGoals.kind(game.cfg, int(_byhand_preset.get("team", 0)))
			fails += _test_check(bool(_byhand_preset.get("hold", false)) and jg == hg and hg == SandboxGoals.Kind.HOLD, 
				"...on the HOLD order at START, the joiner's tray reading its side's goal as the host's (%d, host %d)" % [jg, hg])
	return fails


func _test_finish() -> void :
	var errs: = _test_err.duplicate()
	errs.sort()
	var n: = errs.size()
	var med: float = errs[n / 2] if n > 0 else INF
	var p95: float = errs[mini(int(n * 0.95), n - 1)] if n > 0 else INF
	var mx: float = errs[n - 1] if n > 0 else INF
	var fails: = 0


	print("        (%s)" % NetPack.line())
	if NetPack.verify:


		if NetPack.most_men < NetPack.MIN_MEN:
			fails += _test_check(NetPack.passes == 0 and NetPack.differed == 0, 
				"THE HOST'S SNAPSHOT ON THE OTHER CORES: %d men in a snapshot at the most (under %d): the loop wrote every one, as ever" % [
					NetPack.most_men, NetPack.MIN_MEN])
		else:
			fails += _test_check(NetPack.passes > 0 and NetPack.checked > 0 and NetPack.differed == 0, 
				"THE HOST'S SNAPSHOT ON THE OTHER CORES: %d men packed twice over %d passes, %d differed (want passes, and none)" % [
					NetPack.checked, NetPack.passes, NetPack.differed])
	fails += _test_check(n >= 50, "positions compared: %d (want 50+)" % n)
	fails += _test_check(med < 0.1, "median puppet error %.3f m (want under 0.10)" % med)
	fails += _test_check(p95 < 0.5, "95th percentile error %.3f m (want under 0.50)" % p95)
	print("        (worst %.2f m over %d reports)" % [mx, _test_reports])

	var lags: Array = _test_lag_walk.duplicate()
	lags.sort()
	var spd: Array = []
	for k in mini(_test_err_walk.size(), _test_lag_walk.size()):
		spd.append(float(_test_err_walk[k]) / maxf(float(_test_lag_walk[k]) / 1000.0, 1e-06))
	spd.sort()
	print("        (walking men a median %.0f ms behind the host, at a median %.2f m/s)" % [
		float(lags[lags.size() / 2]) if not lags.is_empty() else -1.0, float(spd[spd.size() / 2]) if not spd.is_empty() else -1.0])
	for split: Array in [["walking", _test_err_walk], ["standing", _test_err_stand], ["aboard a hull", _test_err_aboard], 
			["on foot", _test_err_afoot]]:
		var e2: Array = (split[1] as Array).duplicate()
		e2.sort()
		print("        (median %s %.3f m over %d samples)" % [String(split[0]), 
			float(e2[e2.size() / 2]) if not e2.is_empty() else -1.0, e2.size()])
	var sent_s: = int(_test_last_sent[1]) if not _test_last_sent.is_empty() else 0
	var got_s: = int(_test_last.get("shots", 0))
	fails += _test_check(sent_s == 0 or got_s >= int(sent_s * 0.9), 
		"rounds drawn on the joiner: %d of %d the host fired by then" % [got_s, sent_s])
	var sent_b: = int(_test_last_sent[2]) if not _test_last_sent.is_empty() else 0
	var got_b: = int(_test_last.get("blasts", 0))
	fails += _test_check(got_b >= sent_b - 1, 
		"blasts replayed on the joiner: %d of %d" % [got_b, sent_b])
	var pre: = "" if _test_box_pre_n == 0 else " (where it differed, the host's first boxes up to the joiner's count the joiner's in %d of %d)" % [
		_test_box_pre_ok, _test_box_pre_n]
	fails += _test_check(_test_box_n >= 1 and _test_box_ok * 10 >= _test_box_n * 8, 
		"joiner's map matched the host's box for box: %d of %d checks%s" % [_test_box_ok, _test_box_n, pre])
	var draw: Array = _test_last.get("draw", [])
	if draw.size() >= 7:
		print("        (joiner's draw: playout delay %d ms, worst lateness %d ms, stand-in lag %d ms; %d dry ticks, %d corrections blended, %d snaps)" % [
			int(draw[4]), int(draw[5]), int(draw[6]), int(draw[3]), int(draw[1]), int(draw[2])])
		if NetSmooth.on:
			var seen: int = int(draw[7]) if draw.size() >= 8 else int(draw[0])
			fails += _test_check(seen == 0, 
				"the joiner's drawn men never jump: %d moves over %.1f m in a tick on its screen (%d off it)" % [seen, NetSmooth.JUMP_M, int(draw[0]) - seen])
		else:
			print("        (control --oldnetdraw: %d jumps over %.1f m in a tick)" % [int(draw[0]), NetSmooth.JUMP_M])

	var ln: Array = _test_last.get("lean", [])
	if ln.size() >= 7:
		print("        (joiner's tick: %d Hz%s against this host's %d; leaner tick %s, %d man-ticks left alone at rest)" % [
			int(ln[0]), "" if int(ln[5]) == 1 else " (control --nojoinhz)", Engine.physics_ticks_per_second, 
			"on" if int(ln[4]) == 1 else "off (control --oldjointick)", int(ln[1])])
		if int(ln[6]) == 1 and int(ln[4]) == 1:
			fails += _test_check(int(ln[2]) > 0 and int(ln[3]) == 0, 
				"THE LEANER TICK: a man left alone at rest already holds every value of his sample: %d read back, %d values differed" % [
					int(ln[2]), int(ln[3])])

		if ln.size() >= 11 and int(ln[6]) == 1:
			fails += _test_check(int(ln[7]) > 0 and int(ln[8]) == 0, 
				"a state written onto a copy is there, every value (%s; the resting clock %s): %d states read back, %d values differed" % [
					"the new way" if int(ln[9]) == 1 else "the old way, control --oldwirefast", "on" if int(ln[10]) == 1 else "off", 
					int(ln[7]), int(ln[8])])


	var rd: Array = _test_last.get("snaps", [])
	if rd.size() >= 2:
		fails += _test_check(int(rd[0]) > 0 and int(rd[1]) == 0, 
			"every snapshot the joiner read came out at its last byte: %d of %d" % [int(rd[0]) - int(rd[1]), int(rd[0])])


	var cu: Array = Net.session.catchups
	var cu_s: = float(cu[0][1]) / 1000.0 if not cu.is_empty() else -1.0
	if _test_slow_catchup > 0.0:
		fails += _test_check(Net.session.cuts == 0 and cu_s >= _test_slow_catchup, 
			"a joiner frozen %.0f s catching up stays in the match: cut %d times, its catch-up %.1f s by its own word%s" % [
				_test_slow_catchup, Net.session.cuts, cu_s, "" if Net.catchup_on else " (control --oldcatchupcut)"])
	else:
		fails += _test_check(Net.session.cuts == 0 and not cu.is_empty(), 
			"the joiner said it had caught up (%d, in %.1f s) and nobody was cut for silence (%d)" % [
				cu.size(), cu_s, Net.session.cuts])
	if game.cfg != null and game.cfg.mode == MatchConfig.Mode.CAMPAIGN:
		var camp_in: = int(_test_last.get("camp", 0))
		fails += _test_check(camp_in >= 5, 
			"the campaign's paper war reached the joiner: %d snaps (host: %s)" % [camp_in, 
				campaign_part.stats_line() if campaign_part != null else "no part"])

	var var_ok: bool = _test_var_ok == _test_var_n or (game.royale != null and _test_var_stuck == 0)
	fails += _test_check(_test_var_n > 0 and var_ok, 
		"puppets walk like the host's men, wear his rig and carry his rifle (variety draws, look, rifle): %d of %d" % [_test_var_ok, _test_var_n])
	fails += _test_check(NetSoldier.unnumbered.is_empty(), 
		"every take the host's men wore is numbered for the wire%s" % (""
			if NetSoldier.unnumbered.is_empty() else " -- not: %s" % NetSoldier.unnumbered))



	if Soldier.puppet_prints_on:
		var jb: Array = _test_last.get("boots", [0, 0])
		var hb: = Soldier.boot_prints
		var hl: = Soldier.boot_prints_low
		fails += _test_check((hb < 40 or int(jb[0]) > 0) and (hl < 20 or int(jb[1]) > 0), 
			"boot prints: the host's men laid %d (%d on a trench's floor), the joiner's drawn men %d (%d) on its own ground"
				%[hb, hl, int(jb[0]), int(jb[1])])
	fails += _test_chat_finish()
	if _test_punch:
		fails += _test_check(_test_let_in_ms >= 0, 
			"the joiner, kept out, showed a RETURN CODE (%s) and it came back to the host" % _test_return_code)
		fails += _test_check(_test_let_in_ms >= 0 and _test_t0 >= _test_let_in_ms, 
			"LET PLAYER IN with it let the joiner in: live %.1f s after" % (
				float(_test_t0 - _test_let_in_ms) / 1000.0))
	for p in parts:
		fails += p.test_finish(_test_last)

	fails += _test_check(load("res://scripts/modes/skirmish_lab.gd").hosted_untouched(game), 
		"the simulation lab stays out of a shared match: no button, no lab opens over it, the match and its numbers the game's own")
	if _test_hand:
		fails += _test_hand_judge()
	if _test_drown:
		var d: Array = _test_last.get("drown", [0, 0])
		fails += _test_check(_test_drown_n > 0 and int(d[0]) >= _test_drown_n, 
			"the men the host put into the river were seen drowning on the joiner: %d of %d"
				%[int(d[0]), _test_drown_n])
		fails += _test_check(_test_drown_n > 0 and int(d[1]) >= _test_drown_n, 
			"...and seen go under and die there: %d of %d" % [int(d[1]), _test_drown_n])
	if _test_handup:
		var hu: Array = _test_last.get("handup", [0, 0, 0])
		var pulled: int = Soldier.HAND_UP.pulled
		fails += _test_check(_handup_n > 0 and pulled > 0, 
			"A HAND UP on the host: %d men knocked flat with a mate beside each, %d pulled up"
				%[_handup_n, pulled])
		fails += _test_check(_handup_n > 0 and int(hu[0]) >= _handup_n, 
			"...their parked bodies reached the joiner to draw them lying: %d of %d"
				%[int(hu[0]), _handup_n])
		fails += _test_check(int(hu[1]) >= mini(pulled, _handup_n) and int(hu[1]) > 0, 
			"...the mates' act reached the joiner: %d" % int(hu[1]))
		fails += _test_check(int(hu[2]) >= mini(pulled, _handup_n) and int(hu[2]) > 0, 
			"...and the men pulled up on the helped take: %d" % int(hu[2]))
	if _test_rope:
		var rp: Array = _test_last.get("rope", [0, 0, 0, 0])
		var inn: int = Soldier.ROPE_RESCUE.pulled_in
		fails += _test_check(_rope_n > 0 and inn > 0, 
			"THE ROPE RESCUE on the host: %d man wanted on a rope, %d hauled in" % [_rope_n, inn])
		fails += _test_check(int(rp[0]) > 0, "...the throw reached the joiner: %d" % int(rp[0]))
		fails += _test_check(int(rp[1]) > 0, "...the man on the ground holding it: %d" % int(rp[1]))
		fails += _test_check(int(rp[2]) > 0, "...hauled on it: %d" % int(rp[2]))
		fails += _test_check(int(rp[3]) > 0, "...and the rope drawn: %d" % int(rp[3]))
	if _test_pass:
		var pp: Array = _test_last.get("pass", [0, 0])
		var made: int = Soldier.TRENCH_PASS.yields
		fails += _test_check(_pass_pairs > 0 and made > 0, 
			"the host's men met in a narrow trench and one made room: %d pairs sent, %d made room"
				%[_pass_pairs, made])
		fails += _test_check(int(pp[0]) >= 1, 
			"...and the joiner drew a man with his back on the trench's wall, muzzle down: %d"
				%int(pp[0]))
		fails += _test_check(int(pp[1]) >= 1, 
			"...and a man going by him side-on, muzzle down: %d" % int(pp[1]))
	if _test_prone:
		var pr: Array = _test_last.get("prone", [0, {}, 0])
		var keys: Dictionary = pr[1] if pr.size() > 1 and pr[1] is Dictionary else {}
		fails += _test_check(_prone_men.size() > 0 and int(pr[0]) >= _prone_men.size(), 
			"the men the host put down were drawn lying on the joiner: %d of %d"
				%[int(pr[0]), _prone_men.size()])
		fails += _test_check(keys.has("crawl") and (keys.has("roll_r") or keys.has("roll_r_fast")
				or keys.has("roll_l") or keys.has("roll_l_fast")), 
			"...crawling and rolling in the host's takes (%s)" % ", ".join(PackedStringArray(keys.keys())))
		fails += _test_check(int(pr[2]) >= 1, "...and one drawn getting up: %d" % int(pr[2]))
		fails += _test_check(keys.has("prone_recline") or keys.has("recline_idle"), 
			"...and one drawn going over onto his back (THE RECLINE: %s)"
				%("prone_recline" if keys.has("prone_recline") else "missing"))



	var jd = preload("res://scripts/units/jam_drill.gd")
	if int(jd.drills) > 0:
		fails += _test_check(int(_test_last.get("jam", 0)) > 0, 
			"the host's men cleared %d stoppages; the joiner drew %d of the drills"
				%[int(jd.drills), int(_test_last.get("jam", 0))])
	else:
		print("[nettest] SKIP  no rifle jammed on the host (--jamtest=6 makes them)")



	var kc = preload("res://scripts/units/cover_body.gd")
	if kc.host_seen.size() > 0:
		fails += _test_check(int(_test_last.get("ktake", 0)) > 0, 
			"Kubold's cover set: %d of the host's men went into it; the joiner drew %d on it"
				%[kc.host_seen.size(), int(_test_last.get("ktake", 0))])
	elif _test_ktake:
		fails += _test_check(false, "Kubold's cover set staged on the host: %d men put on low walls, none went into it"
			%_ktake_men.size())
	else:
		print("[nettest] SKIP  nobody went into Kubold's cover set on the host (--nettest-covertake stages it)")



	if _test_nestlip:
		if _nestlip_man == null or not is_instance_valid(_nestlip_man):
			fails += _test_check(false, "a gun on a trench's edge staged on the host: %s"
				%(_nestlip_why if _nestlip_why != "" else "nobody on it"))
		else:
			var gid: = id_of(_nestlip_man)
			var gs: Dictionary = _test_last.get("gunners", {})
			var gv = gs.get(gid, null)
			fails += _test_check(int(_test_last.get("lipguns", 0)) >= 1, 
				"the joiner drew %d gun(s) on a trench's edge" % int(_test_last.get("lipguns", 0)))
			fails += _test_check(gv is Array and int(gv[0]) == 2 and float(gv[1]) > 0.9
					and bool(gv[2]) and bool(gv[4]), 
				"...the host's gunner on it there, on the gun (act %s), his hands on its grips (%s)"
					%[str(gv[0]) if gv is Array else "-", str(gv[1]) if gv is Array else "-"])
			fails += _test_check(gv is Array and String(gv[3]) == rifle_tag(_nestlip_man), 
				"...his own rifle drawn on the joiner (%s), as on the host (%s): no gun of his own"
					%[String(gv[3]) if gv is Array else "-", rifle_tag(_nestlip_man)])




			var ga = _test_last.get("gunacts", [])
			var vs: bool = game.human_team(1)
			fails += _test_check(ga is Array and ga.size() >= 4 and int(ga[0]) >= 1
					and float(ga[2]) > 0.5 and (vs or (int(ga[1]) >= 1 and float(ga[3]) < 0.5)), 
				"...the act drawn on the joiner: %s mount(s), %s dismount(s), the hands up to %s on the grips getting on and down to %s getting off"
					%([str(ga[0]), str(ga[1]), "%.2f" % float(ga[2]), "%.2f" % float(ga[3])]
						if ga is Array and ga.size() >= 4 else ["-", "-", "-", "-"]))


			if game.human_team(1):
				print("[nettest] SKIP  VERSUS: the host's gun is not the joiner's to order off and on")
			else:
				var nl = _test_last.get("cmd_nl", [])
				var off_sent: bool = nl is Array and nl.size() >= 5 and bool(nl[2])
				var back_sent: bool = nl is Array and nl.size() >= 5 and bool(nl[3])
				fails += _test_check(off_sent and _nestlip_freed, 
					"the joiner's GET OFF THE GUN (sent %s) freed the host's gun (%s)%s"
						%[off_sent, _nestlip_freed, "" if not (nl is Array and nl.size() >= 5)
							or String(nl[4]) == "" else ": " + String(nl[4])])
				fails += _test_check(back_sent and _nestlip_back and _nestlip_back_y < -0.6, 
					"...and its right-click on the gun sent him back on it (sent %s), from the trench floor (y %.2f)"
						%[back_sent, _nestlip_back_y])


	if InfantryMode.on:
		var inf = _test_last.get("inf", [])
		var host_flags: int = game.supply.points.points.size() if game.supply != null and game.supply.points != null else -1
		var host_tank: = int(RtsSettings.cost(CommandLayer.Tool.TANK))
		fails += _test_check(inf is Array and inf.size() >= 5 and int(inf[0]) == 1 and int(inf[1]) == Mall.live.size()
				and int(inf[2]) == host_tank and int(inf[3]) == 0 and int(inf[4]) == host_flags, 
			"INFANTRY: the joiner plays the host's mode on the host's city (joiner %s; host: %d malls, a tank at %d, %d flags)"
				%[str(inf), Mall.live.size(), host_tank, host_flags])
	print("[nettest] %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	_test_quit(1 if fails > 0 else 0)




func _test_chat_finish() -> int:
	var fails: = 0
	var theirs: Array = _test_last.get("chat", [])


	var jid: = -1
	for id in Net.session.clients:
		jid = id
		break
	var side: = team_of_peer(jid)
	var host_line: = false
	for c in theirs:
		if int(c[0]) == 1 and str(c[3]) == "host says [b]hello[/b]" and int(c[2]) == 0\
		and str(c[1]) == Net.clean_name(Net.session.my_name):
			host_line = true
	fails += _test_check(host_line, 
		"chat: the host's line reached the joiner with the host's name, BLUE, markup as text")
	var want: = Net.clean_chat(TEST_CHAT)
	var got_here: = false
	for c in _test_chat:
		if int(c[0]) != 1 and str(c[3]) == want and int(c[2]) == side:
			got_here = true
	fails += _test_check(got_here and want.length() == Net.CHAT_MAX and not want.contains("\n"), 
		"chat: the joiner's line reached the host as %s, one line cut at %d" % [
			Game.TEAM_NAME[side % Game.TEAM_NAME.size()], Net.CHAT_MAX])
	var echo: = false
	for c in theirs:
		if int(c[0]) != 1 and str(c[3]) == want and int(c[2]) == side:
			echo = true
	fails += _test_check(echo, "chat: the joiner's own screen shows its line as the host relayed it")
	if _chattest:
		fails += _test_check(_chattest_ran == CHATTEST_CHECKS and _chattest_passed == CHATTEST_CHECKS, 
			"the chat (--chattest): %d of %d steps passed, %d wanted" % [_chattest_passed, _chattest_ran, 
				CHATTEST_CHECKS])
	if _test_s < 16.0:
		print("[nettest] SKIP  chat flood limit: the run is too short to reach it")
	else:
		var burst_here: = 0
		var burst_there: = 0
		for c in _test_chat:
			if str(c[3]).begins_with("burst "):
				burst_here += 1
		for c in theirs:
			if str(c[3]).begins_with("burst "):
				burst_there += 1
		fails += _test_check(burst_here == Net.CHAT_BURST and burst_there == Net.CHAT_BURST, 
			"chat: a flood of 8 lines is held to %d on the host and on the joiner (%d, %d)" % [
				Net.CHAT_BURST, burst_here, burst_there])
	return fails


const TEST_CHAT: = "joiner says\nhi [i]there[/i] and a very long line that goes on and on past the limit of what one chat line may carry, and on, and on, and on"


func _test_check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1


func _test_leave_judge() -> void :
	_test_quit(NetLeaveTest.judge(game))






var _fl_len: = PackedFloat32Array()
var _fl_work: = PackedFloat32Array()
var _fl_last: = 0
var _fl_reports: = 0


func _test_frame() -> void :
	var now: = Time.get_ticks_usec()
	var live: bool = _live if Net.is_host() else Net.session.stage == Net.Stage.LIVE
	if _fl_last > 0 and live and game.arena != null and not game._menu_backdrop:
		_fl_len.append(float(now - _fl_last) * 0.001)
		_fl_work.append(float(Performance.get_monitor(Performance.TIME_PROCESS)
			+ Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
	_fl_last = now


func _test_frame_line() -> String:
	var n: = _fl_len.size()
	if n < 20:
		return "[frameline] %s: too few frames (%d)" % ["host" if Net.is_host() else "joiner", n]
	var a: = _fl_len.duplicate()
	a.sort()
	var w: = _fl_work.duplicate()
	w.sort()
	var over: = 0
	for v in a:
		if v > 25.0:
			over += 1
	return "[frameline] %s: %d frames | its own work a frame: median %.2f ms, 95th %.2f, 99th %.2f, worst %.2f | the frame's length: median %.2f ms, 95th %.2f, 99th %.2f, worst %.2f, %d over 25 ms" % [
		"host" if Net.is_host() else "joiner", n, w[n / 2], w[int(n * 0.95)], w[int(n * 0.99)], w[n - 1], 
		a[n / 2], a[int(n * 0.95)], a[int(n * 0.99)], a[n - 1], over]


func _test_quit(code: int) -> void :
	print(_test_frame_line())

	print("[crewline] %s | pose crew: %s, %d passes, %d poses on the workers" % [TickCrew.line(), 
		"on" if PoseCrew.on and (Net.role == Net.Role.OFF or PoseCrew.mp_on) else "off", PoseCrew.passes, PoseCrew.crewed])
	Net.session.stop("test finished")
	if _test_pid > 0 and OS.is_process_running(_test_pid):
		OS.kill(_test_pid)
	get_tree().quit(code)


func _test_child_tick(delta: float) -> void :
	if Net.session.stage != Net.Stage.LIVE or game.arena == null:
		return
	if NetLeaveTest.on and NetLeaveTest.child_tick(self, delta):
		return
	_test_report_t += delta
	if _test_report_t < 1.0:
		return
	_test_report_t = 0.0
	_fl_reports += 1
	if _fl_reports % 10 == 0:
		print(_test_frame_line())
	var pos: = {}
	for id in _objs:
		var o = _objs[id]
		if is_instance_valid(o) and o is Node3D and pos.size() < 160\
		and not (o is Soldier and o.retired):
			pos[id] = (o as Node3D).global_position
	var vary: = {}
	for id in _objs:
		var o = _objs[id]
		if is_instance_valid(o) and o is Soldier and vary.size() < 40:
			vary[id] = "%s|%s|%d|%d|%d|%s" % [o._run_clip, o._idle_clip, o._walk_variant, o.look, 
				o.winter_kit, rifle_tag(o)]
	_test_reports += 1
	if _test_reports == 3:
		Net.session.send_chat(TEST_CHAT)
	elif _test_reports == 8:
		for i in 8:
			Net.session.send_chat("burst %d" % i)
	var r: = {"rt": _last_rt, "pos": pos, "men": game.soldiers.size(), 
		"camp": campaign_part.snaps_in if campaign_part != null else 0, 
		"draw": [smooth.jumps, smooth.corrections, smooth.snaps, smooth.dry_ticks, 
			smooth.delay_us / 1000, smooth.worst_late_ms, Net.session.lag_ms, smooth.jumps_seen], 
		"shots": applied_shots, "blasts": applied_blasts, "crushes": applied_crushes, 
		"snaps": [snaps_read, snaps_misread], 


		"lean": [Engine.physics_ticks_per_second, rest_skips, rest_checked, rest_diffs, 
			1 if lean_tick else 0, 1 if Game.join_hz else 0, 1 if lean_audit else 0, 
			apply_checked, apply_diffs, 1 if NetSoldier.fast_wire else 0, 1 if rest_clock_on else 0], 
		"world": applied_world, "box": boxes_hash(game.arena), "chat": _test_chat.slice(-24), 
		"drown": [Soldier.puppet_drowns, Soldier.puppet_drowned], 
		"handup": [Soldier.puppet_lies, Soldier.puppet_hand_ups, Soldier.puppet_pulled], 
		"rope": [Soldier.puppet_rope_throws, Soldier.puppet_rope_holds, 
			Soldier.puppet_rope_hauls, Soldier.puppet_rope_lines], 
		"prone": [Soldier.puppet_prone_downs, Soldier.puppet_prone_keys, Soldier.puppet_prone_ups], 
		"pass": [Soldier.puppet_pass_walls, Soldier.puppet_pass_bys]}
	for p in parts:
		p.test_report(r)
	r["vary"] = vary

	r["jam"] = Soldier.puppet_jam_drills

	if InfantryMode.on:
		var out_here: = 0
		if game.command != null:
			for t: int in InfantryMode.OUT:
				if game.command.tool_available(t):
					out_here += 1
		r["inf"] = [1, Mall.live.size(), int(RtsSettings.cost(CommandLayer.Tool.TANK)), out_here, 
			game.supply.points.points.size() if game.supply != null and game.supply.points != null else -1]

	r["ktake"] = preload("res://scripts/units/cover_body.gd").drawn_seen.size()


	r["boots"] = [Soldier.boot_prints, Soldier.boot_prints_low]




	var gunners: = {}
	for id in _objs:
		var o = _objs[id]
		if is_instance_valid(o) and o is Soldier and o.on_gun != null\
		and is_instance_valid(o.on_gun) and o._pose != null:
			gunners[id] = [o.gun_act, o._pose.gun_w, o._pose.gun_grips[0] != Vector3.INF, 
				rifle_tag(o), bool(o.on_gun.get("lip"))]
	r["gunners"] = gunners
	var lips: = 0
	for nn in game.nests:
		if is_instance_valid(nn) and nn.lip:
			lips += 1
	r["lipguns"] = lips

	r["gunacts"] = [Soldier.puppet_gun_mounts, Soldier.puppet_gun_offs, 
		Soldier.puppet_gun_mount_w, Soldier.puppet_gun_off_w]
	var b: = Net.packet(Net.Msg.NOTE)
	b.put_u8(Note.REPORT)
	b.put_var(r, false)
	Net.session.send(b, 1)
