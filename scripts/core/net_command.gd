class_name NetCommand
extends NetPart






































































const WAY_BACK: = preload("res://scripts/vehicles/way_back.gd")

const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")


const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")
const SQUAD_DRILL: = preload("res://scripts/ai/squad_drill.gd")
const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")
const STANDING: = preload("res://scripts/ai/standing_order.gd")

const AMMO_READOUT: = preload("res://scripts/ui/ammo_readout.gd")

const AMMO_ORDERS: = preload("res://scripts/ai/ammo_orders.gd")

const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")

enum Ev{SQUAD_SPAWN = 128, SQUAD_GONE = 129, DELIVERED = 130, SQUAD_TALK = 131}
enum Kind{SQUAD = 20, BRAIN = 21, CONTACTS = 22, ECONOMY = 23}
enum Sub{CALL = 1, ACK = 2}







static var squad_wire_on: = not UserArgs.args.has("--oldsquadwire")

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")




const UNIT_FIGURES: = preload("res://scripts/ui/unit_figures.gd")
static var figure_wire_on: = not UserArgs.args.has("--nofigurewire") and not UserArgs.args.has("--oldunitmarks")

const SQ_FORMED: = 8



const KEEPALIVE_US: = 1000000

const DUE_MAX: = 6000

const PATH_MAX: = 6000

const FOREIGN: = "names another side's units"


const BF_ORDER: = 1
const BF_PINNED: = 2
const BF_NOROUTE: = 4
const BF_TARGET: = 8
const BF_GARRISON: = 16
const BF_BUILD: = 32
const BF_DIRECT: = 64
const BF_OP: = 128
const BF_MORTAR: = 256


const BF_DEFEND: = 512


const BF_AMBUSH: = 1024



const BF_SQEND: = 2048



const BF_ATTACK: = 4096
const BF_SECURE: = 8192


const BF_ROUTE: = 16384


const BF_HAND: = 32768




const CALLS: = {


	"_order_men_to": 2, "_order_vehicles_to": 2, "_order_at": 1, 
	"_attack_click": 1, "_garrison": 3, "_fort_chose": 1, "_tower_click": 1, 

	"land_hull": 1, 


	"order_way_back": 2, 

	"set_digger_auto": 2, 

	"_bunker_click": 1, 


	"_dug_click": 3, 


	"_medic_click": 1, "@send_wave": 0, 
	"@royale": 2, 
	"@hunt": 2, 
	"_rescue_click": 1, "_build_click": 1, "_repair_order": 1, "_gear_order": 1, 

	"_salvage_click": 1, 

	"_pickup_click": 1, 

	"_cover_hull": 1, 


	"mount_top": 1, "get_off_top": 0, 


	"_truck_follow": 1, 

	"train_ambulance": 1, 


	"_post_train": 2, "_gun_word": 2, 
	"_fob_buy_digger": 1, 

	"_post_buy_runner": 1, "_post_buy_medevacs": 1, 
	"_load": 1, "_unload": 1, "_dismount_key": 0, "_nest_click": 1, 


	"_guns_off": 0, 

	"atgm_order": 1, 

	"atgm_place": 2, 



	"recon_order": 1, "scope_net": 3, 

	"recon_drone": 2, 


	"_renet_click": 1, 


	"_op_link": 2, 
	"_grad_click": 1, "_commit_fire_mission": 1, "_relaunch": 0, "_stand_down": 0, 

	"_commit_fire_unit": 1, 

	"fire_card_cease": 0, 

	"_commit_tos_plan": 2, 

	"detonate_ugv": 1, 

	"stake_ied": 4, "detonate_ied": 1, 
	"_commit_drop": 1, "_commit": 0, "_undo_click": 0, "_buy_unit": 3, 
	"@force_rescue": 0, "@backspace": 0, "@call_in": 0, "@deploy": 1, 
	"@drone_launch": 3, "@rally": 2, "@forfeit": 0, 

	"@end_battle": 0, 

	"@radar_rally": 2, 

	"blow_charge": 1, 

	"_commit_sf": 1, 

	"_commit_airstrike": 2, 


	"_commit_nuke": 2, 


	"_set_stance": 1, "_order_plan": 2, 



	"_order_attack": 1, "_order_secure": 4, 



	"set_direct": 1, "_order_direct": 3, "direct_throw": 2, "direct_suppress": 2, "direct_cease": 0, 


	"direct_posture": 1, "direct_rule": 1, "direct_field": 2, "direct_field_clear": 0, "direct_get_him": 1, 
	"direct_bound": 3, "direct_breach": 2, "direct_blow": 3, 
	"hull_direct": 1, "hull_pop": 0, "hull_shell": 1, "hull_cease": 0, 

	"direct_rocket": 1, 

	"_queue_move": 1, 



	"cancel_unit": 1, "cancel_site": 1, 


	"cancel_stake": 1, "erase_stakes": 1, "undo_stroke": 0, 




	"create_squad": 0, "assign_group": 1, "disband_squad": 1, "make_leader": 1, 

	"dismount_squad": 1, "mount_squad": 1, 

	"detach_hull": 1, 

	"train_medevac": 1, 
	"set_formation": 2, 


	"set_assault_play": 2, 


	"set_standing": 2, 


	"set_ammo_orders": 3, 


	"_free_click": 1, 


	"_take_click": 1, 
}



const SENT: Array[String] = ["selected_men", "selected_vehicles", "squad_held", "verb", 
	"tool", "build_mode", "_aim_radius", "_pick_radius", "_picking", "_aiming", 
	"_dropping", "_from", "_hover", "_dragging", "_erasing", "_rdrag", "_rdrag_far", "_brush_raw", 
	"_erase_path", "_brush_kind", "_brush_style", "_brush_flip", "_fort_b", 
	"_fort_men", "_ride_at", "selected_fob", "selected_facility", 


	"_nest_face", "_nest_site", 

	"_line_rows", 


	"_pit_press", "_pit_face", 


	"_op_base", 



	"_secure_r", "_standing_dragged", 


	"_defence_raw", "_defence_face", "_defence_kit", 

	"_fire_all", 



	"_block_look", "_block_click", 

	"_aim_smoke", 

	"_aim_air"]


const SAVED: Array[String] = ["selected_men", "selected_vehicles", "squad_held", "verb", 
	"tool", "build_mode", "_aim_radius", "_pick_radius", "_picking", "_aiming", 
	"_dropping", "_from", "_hover", "_dragging", "_erasing", "_rdrag", "_rdrag_far", "_brush_raw", 
	"_erase_path", "_brush_kind", "_brush_style", "_brush_flip", "_fort_b", 
	"_fort_men", "_ride_at", "selected_fob", "selected_facility", "selected", 
	"_last_click", "_brush", "_brush_flags", "_brush_ok", "_brush_cost", 
	"_brush_lines", "_brush_keep", "_brush_gaps", "_nest_face", "_nest_site", "_line_rows", "_line_lay", 
	"_line_pieces", "_line_cost", "_pit_press", "_pit_face", "_op_base", "_secure_r", "_standing_dragged", 
	"_defence_raw", "_defence_face", "_defence_kit", "_fire_all", "_block_look", "_block_click", 

	"_aim_smoke", 

	"_aim_air", 


	"net_held"]


var orders_run: = 0
var orders_refused: = 0

var orders_foreign: = 0


var strikes_flown: = 0

const STRIKE_CLICKS: = preload("res://scripts/ui/strike_clicks.gd")


var strike_got: Array = []




static var strike_stage: = UserArgs.args.has("--nettest-strike")
var _strike_stocked: = false


func host_physics(_delta: float) -> void :
	if not strike_stage or _strike_stocked or game == null or game.get("supply") == null or game.supply == null:
		return
	if ng == null or not ng.test_running() or not ng.is_live():
		return
	_strike_stocked = true
	var n: = 0
	for t in int(game.cfg.teams):
		if game.human_team(t):
			game.supply.stock_strike(t)
			n += 1
	print("[nettest] host: an air strike stocked for each of the %d sides people command (--nettest-strike)" % n)
var _sq_ids: = {}
var _last_sent: = {}
var _scratch: = StreamPeerBuffer.new()


var _last_click: = {}





var hands: = {}
const HANDS_MS: = 6000
var _sq_hist: Array = []
var _bal_hist: Array = []
var _test_asked: = 0
var _test_took: = 0
var _ct_hist: Array = []
var _test_buy: = {}
var _test_cancel: = {}
var _test_crew: = {}
var _dlv_sent: = 0
var _dlv_hist: Array = []

var talk_sent: = 0


var talk_voiced: = 0


var orders_sent: = 0
var acks: = 0
var _seq: = 0
var _squads: = {}
var _sq_index: = {}
var _due: Array = []
var _contacts: = {}
var _stubs: Array = []
var _selected_set: = false
var _paused: = false
var _pause_layer: CanvasLayer = null
var _live_at: = -1
var _test_ids: Array = []



var _pris_max: = 0



var _sb_deploy_men: = 0

var _sb_fight_bodies: = 0
var _sb_held_from: = -1
var _sb_fight_at: = -1
var _sb_yaw: = {}
var _pris_cap_max: = 0
var _talk_keys: = {}
var _test_at: = Vector3.INF
var _test_rt: = 0
var _test_step: = 0


var _test_map_order: Array = []

var _test_rally_fob: = -1


var _test_mo_last: = ""
var _test_mo_gone: = -1.0



var _test_mo_seen: = false







var _sq_step: = 0
var _sq_asked: = 0
var _sq_seen: = [0, 0, 0, false, 0]


var _sq_join_id: = 0
var _sq_join: = [0, false, false]
var _sq_host_made: = 0
var _sq_host_moved: = 0



var _sq_alone_asked: = 0
var _sq_alone: = [0, 0, 0]
var _st_step: = 0




var _ord_step: = 0
var _ord_asked: = 0
var _ord_at: = Vector3.INF
var _ord_sec_at: = Vector3.INF
var _ord_seen: = [0, 0, 0]
var _ord_host: = [0, 0, 0]




var _stand_asked: = 0
var _stand_at: = Vector3.INF


var _ammo_sq = null
var _ammo_hull = null
var _ammo_man = null


var _ammo_staged: = false
var _stand_seen: = [false, 0]
var _stand_host: = 0



const AREA_R: = 23.0
var _area_asked: = 0
var _area_at: = Vector3.INF
var _area_seen: = [0, false]
var _area_host: = [0, 0.0]
var _st_spots: = {}
var _st_def: = 0
var _st_spot: = 0
var _st_asked: = 0
var _st_took: = 0




var _st_want: = SoldierBrain.Stance.DEFEND
var _st_hid: = 0
var _st_hid_host: = 0

var _test_struck: = false

var _test_lines_done: = false


var _test_netlines_done: = false


var _test_bunker: Array = []
var _test_bunker_why: = ""
var _test_bunker_retry: = 0
const NET_LINE: = preload("res://scripts/world/net_line.gd")
const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")
var _test_foreign_seq: = -1
var _test_foreign_ret: = -1
var _test_foreign_why: = ""
var _test_buy_tool: = ""

var _test_squad_again: = false
var _test_buy_why: = ""


var _test_buy_t: = -1
var _test_site_at: = Vector3.INF
var _test_cancelled: = false
var _test_cancel_what: = ""
var _test_cancel_why: = ""


var _test_nest: = []
var _test_nest_why: = ""
var _test_nested: = false






var _test_pit: = []
var _test_pit_why: = ""
var _test_pit_step: = 0



var _test_nl: = [0, 0, false, false, ""]




var _mask_step: = 0
var _mask_tool: = ""
var _mask_res: = {}
var _mask_why: = ""
var _mask_t0: = 0
var _mask_keep: Array = []


var _test_bt_done: = false
var _test_bt_said: = ""




var _free_step: = 0
var _free_pr: Soldier = null
var _free_who: Soldier = null
var _free_min: = INF
var _free_gap: = -1.0
var _free_why: = ""




var _take_step: = 0
var _take_pr: Soldier = null
var _take_t: = 0
var _take_why: = ""




var _roof_step: = 0
var _roof_why: = ""
var _roof_blk = null
var _roof_ids: Array = []
var _roof_t: = 0
var _roof_seen: = ""






var _wb_done: = false
var _wb_asked: = 0
var _wb_took: = 0


const WB_SEEN_M: = 4.0
var _wb_hulls: Array = []
var _wb_last: Array = []
var _wb_back: Array = []
var _wb_until: = 0
var _wb_seen: = -1
var _wb_why: = ""
var _wb_said: = ""


var _wb_host: Array = []

var _wb_any: Array = []
var _hf_done: = false
var _hf_held: = 0
var _hf_ghosts: = 0
var _hf_why: = ""
var _hf_asked: = 0
var _hf_took: = 0
var _filled: = {}
var _stub_born: = {}
var _dlv_typed: = 0


func event_range() -> Vector2i:
	return Vector2i(128, 191)


func kinds() -> Array[int]:
	return [Kind.SQUAD, Kind.BRAIN, Kind.CONTACTS, Kind.ECONOMY]


static func _key(kind: int, id: int) -> int:
	return (kind << 32) | id




func reset_host() -> void :
	_sq_ids.clear()
	_last_sent.clear()
	_last_click.clear()
	hands.clear()
	_sq_hist.clear()
	_bal_hist.clear()
	_ct_hist.clear()
	_test_buy = {}
	_test_cancel = {}
	_test_crew = {}
	_dlv_sent = 0
	_dlv_hist.clear()




func talk_out(who: Soldier, text: String, kind: int, dur: float, bank: StringName = &"") -> void :
	if not Net.tells() or Net.session == null or not (Net.session.has_live_clients() or ReplayRec.solo and Net.role == Net.Role.OFF):
		return
	if who == null or not is_instance_valid(who) or not _joiner_teams().has(int(who.team)):
		return
	var id: = ng.id_of(who)
	if id == 0:
		return
	ng.rec([Ev.SQUAD_TALK, id, kind, dur, text, String(bank)])
	talk_sent += 1
	if RadioChatter.TALK.has(bank):
		talk_voiced += 1




func talk_team() -> int:
	if not Net.is_host() or Net.session == null or not Net.session.has_live_clients():
		return -1
	return _joiner_team()





func _joiner_team() -> int:

	if ReplayRec.solo and Net.role == Net.Role.OFF and game != null:
		return int(game.player_team)


	if Net.is_client() and game != null:
		return int(game.player_team)
	var id: = 0
	if Net.session != null:
		for k in Net.session.clients:
			id = int(k)
			break
	return ng.team_of_peer(id)
















static var lean_walk: bool = not SpeedSwitch.old("stubwalk")
const WALK_NET: = 30
var _walk_n: = -1
var _walk_last: = 0
var _walk_owed: = true
var _walk_tick: = 0
var _prune_owed: = true
static var joiner_teams_on: bool = not UserArgs.args.has("--oldjoinerteams")


func _joiner_teams() -> Array[int]:
	var out: Array[int] = [_joiner_team()]

	if ReplayRec.solo and Net.role == Net.Role.OFF:
		if joiner_teams_on and game != null and game.cfg != null and game.cfg.spectator:
			for t in int(game.cfg.teams):
				if not out.has(t):
					out.append(t)
		return out
	if not joiner_teams_on or Net.session == null or Net.is_client():
		return out
	for k in Net.session.clients:
		var t: = ng.team_of_peer(int(k))
		if t >= 0 and not out.has(t):
			out.append(t)
	return out






func _joiner_squads() -> Array:
	var team: = _joiner_team()
	var cl = game.command
	var f: int = int(cl.force) if Net.is_client() and cl != null and is_instance_valid(cl) else _joiner_force()
	return SQUAD_NUMBERS.squads_of(game, team, SQUAD_NUMBERS.list_force(team, f))


func _joiner_force() -> int:
	if ReplayRec.solo and Net.role == Net.Role.OFF and game != null:
		return int(game.player_force)
	var id: = 0
	if Net.session != null:
		for k in Net.session.clients:
			id = int(k)
			break
	return ng.force_of_peer(id)




func host_scan() -> void :
	if not _wb_host.is_empty():
		_wb_host_watch()


	var net = game.supply
	if net != null and not net.delivered.is_connected(_on_delivered):
		net.delivered.connect(_on_delivered)
	var seen: = {}
	for i in game.squads.size():
		var sq = game.squads[i]
		if sq == null or not is_instance_valid(sq):
			continue
		var iid: int = sq.get_instance_id()
		seen[iid] = true
		if _sq_ids.has(iid):
			continue
		var id: = ng.assign_id(sq)
		_sq_ids[iid] = id
		ng.rec([Ev.SQUAD_SPAWN, id, int(sq.team), i, _squad_name(sq)])
	for iid in _sq_ids.keys():
		if not seen.has(iid):
			var id: int = _sq_ids[iid]
			_sq_ids.erase(iid)
			_last_sent.erase(_key(Kind.SQUAD, id))
			ng.forget_id(id)
			ng.rec([Ev.SQUAD_GONE, id])
	if ng.test_running() and (_sq_hist.is_empty()
			or int(_sq_hist[_sq_hist.size() - 1][1]) != _sq_ids.size()):
		_sq_hist.append([ng.tick_usec(), _sq_ids.size()])
	if ng.test_running() and not _ammo_staged and ng.is_live():
		_stage_ammo_hulls()





func _stage_ammo_hulls() -> void :
	_ammo_staged = true
	if not AMMO_ORDERS.on:
		return
	var spots: Array[Vector3] = []
	for team in maxi(int(game.cfg.teams), 2):
		if not game.human_team(team):
			continue
		var at: Vector3 = game._free_vehicle_spot(game._home(team) + game._inward(team) * 40.0, spots)
		spots.append(at)
		var v: Vehicle = game.spawn_rts_vehicle(team, at, Vehicle.Kind.TANK)
		if v != null and v.hull_ammo != null:
			v.cancel_orders()
			v.hull_ammo.shells = 7
			v.hull_ammo.stow = 2 * Vehicle.COAX_BELT + 13







func _on_delivered(f, gained: float) -> void :

	if not Net.tells() or not (f is Fob) or not is_instance_valid(f)\
	or not _joiner_teams().has(int(f.team)) or game.supply == null:
		return
	var plain: = float(game.supply.delivery_load(f))
	var after: = float(f.ammo)

	var crates: = float(f.crates() - int(floor(after - float(game.supply.ammo_for(f)) + 0.001)))\
	if after < float(f.ammo_max()) - 0.01 else -1.0
	ng.rec([Ev.DELIVERED, ng.id_of(f), f.global_position, plain, gained, crates, after])

	if int(f.team) != _joiner_team():
		return
	_dlv_sent += 1
	if ng.test_running():
		_dlv_hist.append([ng.tick_usec(), _dlv_sent])


func host_pack(b: StreamPeerBuffer) -> int:
	var now: = ng.tick_usec()
	var n: = 0
	for iid in _sq_ids:
		var id: int = _sq_ids[iid]
		var sq = ng.obj(id)
		if not (sq is Squad):
			continue
		_scratch.clear()
		_pack_squad(sq, _scratch)
		n += _put(b, Kind.SQUAD, id, now)



	var jts: = _joiner_teams()
	var jt: int = jts[0]
	var hid: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired or s.dead or not jts.has(int(s.team)):
			continue
		if s.concealed and s.team == jt:
			hid += 1
		var br = s.brain
		if not (br is SoldierBrain) or not is_instance_valid(br):
			continue
		var id: = ng.id_of(s)
		if id == 0:
			continue
		_scratch.clear()
		_pack_brain(br, _scratch)
		n += _put(b, Kind.BRAIN, id, now)
	_st_hid_host = maxi(_st_hid_host, hid)


	for ct: int in jts:
		_scratch.clear()
		var sight: = _pack_contacts(_scratch, ct)
		n += _put(b, Kind.CONTACTS, ct if joiner_teams_on else 0, now)
		if ct == jt and ng.test_running() and (_ct_hist.is_empty()
				or _ct_hist[_ct_hist.size() - 1][1] != sight):
			_ct_hist.append([now, sight])
			if _ct_hist.size() > 600:
				_ct_hist.pop_front()
	_scratch.clear()
	_pack_economy(_scratch)
	if _put(b, Kind.ECONOMY, 0, now) > 0:
		n += 1
		if ng.test_running() and game.supply != null:

			_bal_hist.append([now, game.supply.balance(jt, _joiner_force())])
			if _bal_hist.size() > 600:
				_bal_hist.pop_front()
	return n




func _put(b: StreamPeerBuffer, kind: int, id: int, now: int) -> int:
	var bytes: = _scratch.data_array
	var key: = _key(kind, id)
	var last = _last_sent.get(key)
	if last != null and now - int(last[1]) < KEEPALIVE_US and last[0] == bytes:
		return 0
	_last_sent[key] = [bytes, now]
	b.put_u32(id)
	b.put_u8(kind)
	b.put_data(bytes)
	return 1


func _sid(m) -> int:
	if m == null or not is_instance_valid(m) or not (m is SoldierBrain):
		return 0
	return ng.id_of(m.body)


func _pack_squad(sq: Squad, t: StreamPeerBuffer) -> void :
	t.put_u16(maxi(game.squads.find(sq), 0))
	t.put_8(sq.team)
	t.put_u8((1 if sq.player else 0) | (2 if sq.force_rescue else 0)\
	| (4 if sq.garrison else 0) | (SQ_FORMED if squad_wire_on and sq.formed else 0)
		| ((UNIT_FIGURES.wire_of(sq) & 15) << 4 if figure_wire_on else 0))
	t.put_u8(sq.cmd)
	NetGame.put_v3(t, sq.cmd_at)
	NetGame.put_v3(t, sq.objective)
	t.put_u8(sq.plan)
	t.put_u8(sq.breach)
	t.put_u32(_sid(sq.leader))
	var ids: = PackedInt32Array()
	var tms: = PackedByteArray()
	for m in sq.members:
		var sid: = _sid(m)
		if sid != 0:
			ids.append(sid)
			tms.append(clampi(int(sq._team.get(m, 0)), 0, 255) if Squad.fire_teams_on else 0)
	t.put_u16(ids.size())
	for sid in ids:
		t.put_u32(sid)


	t.put_u8(sq.team_count if Squad.fire_teams_on else 1)
	for x in tms:
		t.put_u8(x)



	t.put_u8(sq.callsign if sq.formed else 0)
	if sq.formed:
		var d: SQUAD_DRILL = sq.drill
		t.put_u8(sq.formation)
		t.put_u8(d.shape if d != null else 0)
		t.put_float(sq.bond)
		var fl: = 0
		if d != null and d.firm:
			fl |= 1
		if d != null and d.marching():
			fl |= 2
		if d != null and d.riding():
			fl |= 4
		if sq.chosen_leader != null and is_instance_valid(sq.chosen_leader):
			fl |= 8
		t.put_u8(fl)


		t.put_u8(clampi(sq.standing, 0, 63) | (64 if sq.ammo_auto else 0)
			| (128 if sq.ammo_save else 0))
		var hv: = PackedInt32Array()
		for v in sq.hulls:
			var vid: int = ng.id_of(v) if is_instance_valid(v) else 0
			if vid != 0:
				hv.append(vid)
		t.put_u8(hv.size())
		for vid in hv:
			t.put_u32(vid)

		var nw: int = mini(sq.waypoints.size(), SoldierBrain.WAYPOINTS_MAX)
		t.put_u8(nw)
		for i in nw:
			NetGame.put_v3(t, sq.waypoints[i])





func _pack_brain(br: SoldierBrain, t: StreamPeerBuffer) -> void :
	var s: Soldier = br.body
	var f: = 0
	var ordered: = br.order_at != Vector3.INF
	if ordered:
		f |= BF_ORDER
	if br._pinned:
		f |= BF_PINNED
	if br._now() - br._no_route_at < 4.0:
		f |= BF_NOROUTE
	var tid: = ng.id_of(br._target) if br.has_target() else 0
	if tid != 0:
		f |= BF_TARGET
	if br.order_garrison:
		f |= BF_GARRISON
	if br.build_ordered:
		f |= BF_BUILD
	if br.order_direct:
		f |= BF_DIRECT
	if br.stance == SoldierBrain.Stance.DEFEND:
		f |= BF_DEFEND
	elif br.stance == SoldierBrain.Stance.AMBUSH:
		f |= BF_AMBUSH
	var op = s.drone_op
	if op != null and is_instance_valid(op) and op is DroneOperator:
		f |= BF_OP
	var mt = s.mortar_team
	if mt != null and is_instance_valid(mt) and mt is MortarTeam and mt.no1 == s:
		f |= BF_MORTAR
	var sq_end: = Vector3.INF if ordered else CommandLayer.squad_end_of(br)
	if sq_end != Vector3.INF:
		f |= BF_SQEND


	var atk_goal: Vector3 = CommandLayer.attack_goal_of(br)
	if atk_goal != Vector3.INF:
		f |= BF_ATTACK
	elif br.order_kind == SoldierBrain.OrderKind.SECURE and br.secure_at != Vector3.INF:
		f |= BF_SECURE
	if not br.waypoints.is_empty():
		f |= BF_ROUTE
	if br.direct_on:
		f |= BF_HAND
	t.put_u8(br.state)
	t.put_u16(f)
	if ordered:
		NetGame.put_v3(t, br.order_at)
		t.put_half(br.order_radius)
	if f & BF_SQEND:
		NetGame.put_v3(t, sq_end)
	if tid != 0:
		t.put_u32(tid)
	if f & BF_OP:
		t.put_u8(op.state)
		t.put_u8(clampi(op.drones_left, 0, 255))
		NetGame.put_v3(t, op.area)
		t.put_half(op.area_radius)
		t.put_u32(ng.id_of(op.flying))
	if f & BF_MORTAR:
		t.put_u32(ng.id_of(mt.no2))
		t.put_u8(clampi(mt.rounds, 0, 255))
		t.put_u8(mt.state)


		t.put_u8(clampi(mt.owed, 0, 255))
		NetGame.put_v3(t, mt.target if mt.target.x != INF else Vector3(0.0, -1000.0, 0.0))
		t.put_half(mt.sheaf)

		NetGame.put_v3(t, mt.standing_at if mt.standing_at.x != INF else Vector3(0.0, -1000.0, 0.0))
		t.put_half(mt.standing_r)
	if f & BF_ATTACK:
		NetGame.put_v3(t, atk_goal)
	elif f & BF_SECURE:
		NetGame.put_v3(t, br.secure_at)
		t.put_half(br.secure_r)
	if f & BF_ROUTE:
		var n: int = mini(br.waypoints.size(), SoldierBrain.WAYPOINTS_MAX)
		t.put_u8(n)
		for i in n:
			NetGame.put_v3(t, br.waypoints[i][0])
	if f & BF_HAND:
		var dj = br.direct_job
		t.put_u8(0 if dj == null else int(dj.kind) + 1)
		if dj != null:
			NetGame.put_v3(t, dj.at)
			t.put_half(dj.r)

		t.put_u8(int(br.body.posture) | (int(br.body.fire_rule) << 4))
		t.put_half(br.fof_r)
		if br.fof_r > 0.0:
			NetGame.put_v3(t, br.fof_at)





func _pack_contacts(t: StreamPeerBuffer, team: int) -> Array:
	var seen: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead or s.downed:
			continue
		var br = s.brain
		if not (br is SoldierBrain) or not is_instance_valid(br):
			continue
		for k in br.contacts:
			var c = br.contacts[k]
			if c.visible and c.enemy != null and is_instance_valid(c.enemy):
				var eid: = ng.id_of(c.enemy)
				if eid != 0:
					seen[eid] = true
	var ids: Array = seen.keys()
	ids.sort()
	t.put_u16(ids.size())
	for e in ids:
		t.put_u32(e)
	return ids


func _pack_economy(t: StreamPeerBuffer) -> void :
	var fl: = 0
	if game.match_over:
		fl |= 1
	if game.get_tree() != null and game.get_tree().paused:
		fl |= 2



	if game.sandbox != null and game.sandbox.fighting():
		fl |= 4
	t.put_u8(fl)
	t.put_8(game.winner)
	t.put_utf8_string(game.win_reason if game.match_over else "")
	t.put_u32(maxi(int(game._round_t), 0))
	var net = game.supply
	if net == null:
		t.put_u8(0)
		return
	t.put_u8(1)
	t.put_u8(net.supply.size())
	for v in net.supply:
		t.put_float(v)



	for team in net.supply.size():
		var fp: Array = net.purses_of(team)
		t.put_u8(fp.size())
		for v in fp:
			t.put_float(v)
	var had: = 0
	for team in net._had_base:
		if net._had_base[team]:
			had |= 1 << (int(team) & 7)
	t.put_u8(had)
	t.put_u8(net.towns.size())
	for tw in net.towns:
		t.put_8(tw.holder)
		t.put_8(tw.capture_team)
		t.put_half(tw.capture_t)
		var eyes: = 0
		for team in tw.seen:
			if tw.seen[team]:
				eyes |= 1 << (int(team) & 7)
		t.put_u8(eyes)
		t.put_u8(tw.present.size())
		for team in tw.present:
			t.put_u8(int(team))
			t.put_u16(clampi(int(tw.present[team]), 0, 65535))


	t.put_u8(net.strikes.size())
	for team in net.strikes:
		t.put_u8(int(team) & 255)
		t.put_u8(clampi(int(net.strikes[team]), 0, 255))

	t.put_u8(net.nukes.size())
	for team in net.nukes:
		t.put_u8(int(team) & 255)
		t.put_u8(clampi(int(net.nukes[team]), 0, 255))


	t.put_u8(net.manpower.size())
	for v in net.manpower:
		t.put_float(v)


	for team in net.manpower.size():
		var mpools: Array = net.men_pools_of(team)
		t.put_u8(mpools.size())
		for v in mpools:
			t.put_float(v)
	if net.points != null:
		net.points.pack(t)
	else:
		t.put_u8(0)



	var sur = game.get("survival")
	if sur == null:
		t.put_u8(0)
		return
	t.put_u8(1)
	var a: Array = sur.net_pack()
	t.put_u8(int(a[0]))
	t.put_u16(clampi(int(a[1]), 0, 65535))
	t.put_float(float(a[2]))
	t.put_float(float(a[3]))
	t.put_u16(clampi(int(a[4]), 0, 65535))
	t.put_u16(clampi(int(a[5]), 0, 65535))
	t.put_utf8_string(String(a[6]))
	t.put_u16(clampi(int(a[7]), 0, 65535))
	t.put_u16(clampi(int(a[8]), 0, 65535))
	t.put_float(float(a[9]))
	var at: Vector3 = a[10]
	t.put_u8(0 if at == Vector3.INF else 1)
	if at != Vector3.INF:
		NetGame.put_v3(t, at)




func host_join_events() -> Array:
	_last_sent.clear()
	var out: Array = []
	for iid in _sq_ids:
		var id: int = _sq_ids[iid]
		var sq = ng.obj(id)
		if sq is Squad:
			out.append([Ev.SQUAD_SPAWN, id, int(sq.team), maxi(game.squads.find(sq), 0), 
				_squad_name(sq)])
	return out







func _squad_name(sq: Squad) -> String:
	var nm: = String(sq.name)
	if not nm.begins_with("@"):
		return nm
	var k: = 0
	for other in game.squads:
		if other == sq:
			break
		if is_instance_valid(other) and other.team == sq.team:
			k += 1
	return "%s_Squad%d" % [Game.TEAM_NAME[sq.team % Game.TEAM_NAME.size()], k]




func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.SQUAD_SPAWN:
			b.put_u32(ev[1])
			b.put_8(ev[2])
			b.put_u16(ev[3])
			b.put_utf8_string(ev[4])
		Ev.SQUAD_GONE:
			b.put_u32(ev[1])
		Ev.DELIVERED:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			b.put_float(ev[3])
			b.put_float(ev[4])
			b.put_float(ev[5])
			b.put_float(ev[6])
		Ev.SQUAD_TALK:
			b.put_u32(ev[1])
			b.put_u8(ev[2])
			b.put_half(ev[3])
			b.put_utf8_string(ev[4])

			b.put_utf8_string(String(ev[5]) if ev.size() > 5 else "")


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.SQUAD_SPAWN:
			var id: = b.get_u32()
			var team: = b.get_8()
			var idx: = b.get_u16()
			var nm: = b.get_utf8_string()
			return [code, id, team, idx, nm]
		Ev.SQUAD_GONE:
			return [code, b.get_u32()]
		Ev.DELIVERED:
			var id: = b.get_u32()
			var at: = NetGame.get_v3(b)
			var plain: = b.get_float()
			var gained: = b.get_float()
			var crates: = b.get_float()
			var after: = b.get_float()
			return [code, id, at, plain, gained, crates, after]
		Ev.SQUAD_TALK:
			var id: = b.get_u32()
			var kind: = b.get_u8()
			var dur: = b.get_half()
			var text: = b.get_utf8_string()
			var bank: = b.get_utf8_string()
			return [code, id, kind, dur, text, bank]
	return []






func send_sandbox(fn: String, args: Array) -> bool:
	if not Net.puppet() or Net.session == null or Net.session.stage != Net.Stage.LIVE:
		return false
	var d: = {"fn": fn, "args": _enc(args), "st": {}, "n": _seq}
	_seq += 1
	var b: = Net.packet(Net.Msg.ORDER)
	b.put_u8(Sub.CALL)
	b.put_var(d, false)
	Net.session.send(b, 1)
	return true


func send_order(cl, fn: String, args: Array) -> bool:
	if not Net.puppet() or Net.session == null or Net.session.stage != Net.Stage.LIVE:
		return false
	if not CALLS.has(fn):
		push_warning("[net] no such order: %s" % fn)
		return false
	var st: = {}
	for f in SENT:
		st[f] = _enc(cl.get(f))



	var ns = cl.get("_nest_site")
	if ns is Dictionary and not (ns as Dictionary).is_empty():
		st["_nest_site"] = [ns.get("at", Vector3.INF), ns.get("out", Vector3.ZERO)]
	st["selected"] = _enc(cl.selected_squad())



	st["held"] = _enc(cl.held_squads())


	var d: = {"fn": fn, "args": _enc(args), "st": st, 
		"g": cl._area_at() if cl.build_mode else cl._ground_under_mouse(), 
		"c": cl._cell_under_mouse(), "n": _seq}
	_seq += 1
	var b: = Net.packet(Net.Msg.ORDER)
	b.put_u8(Sub.CALL)
	b.put_var(d, false)
	Net.session.send(b, 1)
	orders_sent += 1
	return true


func on_order(from: int, b: StreamPeerBuffer) -> void :
	var sub: = b.get_u8()
	if Net.is_host() and sub == Sub.CALL:
		_host_call(from, b.get_var(false))
	elif Net.is_client() and sub == Sub.ACK:
		_client_ack(b.get_var(false))


func _client_ack(v) -> void :
	if typeof(v) != TYPE_ARRAY or (v as Array).size() < 3:
		return
	acks += 1
	if _test_foreign_seq >= 0 and _i(v[0], -2) == _test_foreign_seq:
		_test_foreign_ret = 0 if (typeof(v[1]) == TYPE_BOOL and not v[1]) else 1
	var says = v[2]
	if says is Array and game.has_method("say"):
		for s in says:
			if s is Array and (s as Array).size() == 2:
				game.say(int(s[0]), int(s[1]))





func _ref(o):
	if o == null or not is_instance_valid(o):
		return null
	if o is SoldierBrain:
		return {"@": "s", "i": ng.id_of(o.body), "br": true}
	if o is Soldier:
		return {"@": "s", "i": ng.id_of(o)}
	if o is Squad:
		return {"@": "sq", "i": ng.id_of(o)}
	if o is Vehicle:
		return {"@": "v", "i": ng.id_of(o), "at": o.global_position, "t": int(o.team)}
	if o is DroneOperator:
		return {"@": "op", "i": ng.id_of(o.body)}
	if o is MortarTeam:
		return {"@": "mt", "i": ng.id_of(o.no1)}
	if o is GradLauncher:
		return {"@": "gl", "v": _ref(o.veh)}
	if o is WallNet.Target:
		return {"@": "wt", "c": o.cell}
	if o is StructureDamage.Target:
		return {"@": "sd", "h": _ref(o.host)}
	if o is BuildingGen.Building:
		return {"@": "b", "i": game.arena.buildings.find(o), "at": o.centre}
	var tag: = _node_tag(o)
	if tag != "" and o is Node3D:
		return {"@": "n", "k": tag, "i": ng.id_of(o), "at": (o as Node3D).global_position}
	return null


func _enc(v):
	match typeof(v):
		TYPE_OBJECT:
			return _ref(v)
		TYPE_ARRAY:
			var out: Array = []
			for e in v:
				out.append(_enc(e))
			return out
		TYPE_DICTIONARY, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return null
	return v


static func _node_tag(o) -> String:
	if o is Fob:
		return "fob"
	if o is Facility:
		return "fac"
	if o is Tower:
		return "tower"
	if o is BUNKER_SCRIPT:
		return "bunker"
	if o is TankPit:
		return "pit"
	if o is MgNest:
		return "nest"

	if o is TunnelEntrance:
		return "hatch"
	return ""




func _dec(v):
	match typeof(v):
		TYPE_DICTIONARY:
			return _deref(v) if (v as Dictionary).has("@") else null
		TYPE_ARRAY:
			var out: Array = []
			for e in v:
				out.append(_dec(e))
			return out
	return v


func _deref(d: Dictionary):
	match str(d.get("@", "")):
		"s":
			var s = ng.obj(int(d.get("i", 0)))
			if not (s is Soldier):
				return null
			if d.get("br", false) == true:
				return s.brain if s.brain is SoldierBrain else null
			return s
		"sq":
			var sq = ng.obj(int(d.get("i", 0)))
			return sq if sq is Squad else null
		"v":
			return _vehicle(d)
		"op":
			var s = ng.obj(int(d.get("i", 0)))
			return s.drone_op if s is Soldier and s.drone_op is DroneOperator else null
		"mt":
			var s = ng.obj(int(d.get("i", 0)))
			return s.mortar_team if s is Soldier and s.mortar_team is MortarTeam else null
		"gl":
			var v = _deref(d["v"]) if d.get("v") is Dictionary else null
			return v.launcher if v is Vehicle and v.launcher != null else null
		"wt":
			var c = d.get("c")
			return WallNet.Target.new(game.walls, c)\
			if c is Vector2i and game.walls != null else null
		"sd":
			var h = _deref(d["h"]) if d.get("h") is Dictionary else null


			if h is BUNKER_SCRIPT:
				return h.target()
			return StructureDamage.Target.new(h) if h is Fob or h is Facility else null
		"b":
			return _building(d)
		"n":
			return _structure(d)
	return null


func _vehicle(d: Dictionary):
	var v = ng.obj(int(d.get("i", 0)))
	if v is Vehicle:
		return v
	var at = d.get("at")
	if not (at is Vector3):
		return null
	var team: = int(d.get("t", -1))
	var best = null
	var best_d: = 64.0
	for h in game.vehicles:
		if not is_instance_valid(h) or h.team != team:
			continue
		var dd: float = h.global_position.distance_squared_to(at)
		if dd < best_d:
			best_d = dd
			best = h
	return best


func _building(d: Dictionary):
	var at = d.get("at")
	if game.arena == null or not (at is Vector3):
		return null
	var list: Array = game.arena.buildings
	var i: = int(d.get("i", -1))
	if i >= 0 and i < list.size() and list[i] != null\
	and (list[i].centre as Vector3).distance_to(at) < 0.5:
		return list[i]
	for b in list:
		if b != null and (b.centre as Vector3).distance_to(at) < 0.5:
			return b
	return null


func _structure(d: Dictionary):
	var k: = str(d.get("k", ""))
	var o = ng.obj(int(d.get("i", 0)))
	if o != null and _node_tag(o) == k:
		return o
	var at = d.get("at")
	if not (at is Vector3):
		return null
	var list: Array = []
	match k:
		"fob":
			if game.supply != null:
				list = game.supply.fobs
		"fac":
			if game.supply != null:
				list = game.supply.facilities
		"tower":
			list = game.towers
		"bunker":
			list = game.bunkers
		"pit":
			list = game.pits
		"nest":
			list = game.nests
		"hatch":
			if game.tunnels != null:
				list = game.tunnels.entrances
	var best = null
	var best_d: = 4.0
	for x in list:
		if not is_instance_valid(x):
			continue
		var dd: float = (x.global_position as Vector3).distance_squared_to(at)
		if dd < best_d:
			best_d = dd
			best = x
	return best




static var order_force: = -1




static func _ours(s, team: int) -> bool:
	if s == null or not is_instance_valid(s) or not (s is Soldier) or s.team != team:
		return false
	return order_force < 0 or CampaignUnit.forces_of(team) < 2 or int(s.force) == order_force


static func _own_men(a, team: int) -> Array:
	var out: Array = []
	if not (a is Array):
		return out
	for m in a:
		if m is SoldierBrain and _ours(m.body, team) and not m.body.dead and not out.has(m):
			out.append(m)
			if out.size() >= 400:
				break
	return out


static func _own_hulls(a, team: int) -> Array:
	var out: Array = []
	if not (a is Array):
		return out
	for v in a:
		if v is Vehicle and is_instance_valid(v) and v.team == team and not v.dead\
		and not out.has(v):
			out.append(v)
	return out


static func _own_weapon(w, team: int) -> bool:
	if w is GradLauncher:
		return w.veh != null and is_instance_valid(w.veh) and w.veh.team == team
	return w is MortarTeam and w.team == team








static func _foreign(a, team: int) -> bool:
	if not (a is Array):
		return false
	for o in a:
		if o == null or not is_instance_valid(o):
			continue
		var t: = -1
		if o is SoldierBrain:
			if o.body != null and is_instance_valid(o.body):
				t = int(o.body.team)
		elif o is Soldier or o is Squad or o is Vehicle:
			t = int(o.team)
		if t >= 0 and t != team:
			return true
	return false


static func _b(v) -> bool:
	return v == true


static func _i(v, def: int) -> int:
	return int(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else def


static func _f(v, def: float) -> float:
	return float(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else def


static func _v2i(v) -> Vector2i:
	return v if v is Vector2i else Vector2i(-9999, -9999)


static func _real3(v) -> bool:
	return v is Vector3 and not is_nan(v.x) and not is_nan(v.y) and not is_nan(v.z)







func _args_ok(fn: String, a: Array, team: int) -> bool:
	match fn:
		"@royale":
			return a[0] is String and a[1] is Array
		"@hunt":
			return a[0] is String and a[1] is Array
		"_order_at", "_commit_fire_mission", "_commit_fire_unit", "_commit_drop", "_commit_sf":
			return _real3(a[0])
		"_order_men_to":
			return _real3(a[0]) and _real3(a[1])
		"assign_group":
			return typeof(a[0]) == TYPE_INT and a[0] >= 1 and a[0] <= SQUAD_BOOK.NUMBERS
		"detach_hull":
			return a[0] is Vehicle and int(a[0].team) == team
		"disband_squad":
			return a[0] is Squad and int(a[0].team) == team
		"train_medevac":
			return a[0] is Facility and int(a[0].team) == team
		"land_hull":
			return a[0] is Vehicle and int(a[0].team) == team and a[0].heli != null
		"order_way_back":
			if typeof(a[0]) != TYPE_PACKED_VECTOR3_ARRAY or typeof(a[1]) != TYPE_INT or a[1] < 0 or a[1] > 2\
			or (a[0] as PackedVector3Array).size() > 128:
				return false
			for p in (a[0] as PackedVector3Array):
				if not _real3(p):
					return false
			return true
		"set_digger_auto":
			return a[0] is Vehicle and int(a[0].team) == team and a[0].digger_rig != null\
			and typeof(a[1]) == TYPE_INT and (a[1] == 0 or a[1] == 1)
		"dismount_squad", "mount_squad":
			return a[0] is Squad and int(a[0].team) == team and (order_force < 0\
			or CampaignUnit.forces_of(team) < 2 or a[0].alive().is_empty()\
			or _ours(a[0].alive()[0].body, team))
		"make_leader":
			return a[0] is SoldierBrain and _ours(a[0].body, team)
		"set_formation":
			return a[0] is Squad and int(a[0].team) == team and typeof(a[1]) == TYPE_INT\
			and a[1] >= 0 and a[1] < SQUAD_FORMATION.NAME.size()
		"set_standing":
			return a[0] is Squad and int(a[0].team) == team and typeof(a[1]) == TYPE_INT\
			and a[1] >= 0 and a[1] < STANDING.Kind.size()
		"set_assault_play":
			return a[0] is Squad and int(a[0].team) == team and typeof(a[1]) == TYPE_INT\
			and a[1] >= 0 and a[1] < Squad.ASSAULT_PLAY.NAME.size()
		"set_ammo_orders":
			var t: = -1
			if a[0] is SoldierBrain:
				t = int(a[0].body.team) if a[0].body != null else -1
			elif a[0] is Squad or a[0] is Soldier or a[0] is Vehicle:
				t = int(a[0].team)
			return t == team and typeof(a[1]) == TYPE_INT and (a[1] == 0 or a[1] == 1)\
			and typeof(a[2]) == TYPE_INT and (a[2] == 0 or a[2] == 1)
		"_order_vehicles_to":
			return _real3(a[0]) and _real3(a[1])
		"_commit_airstrike":
			return _real3(a[0]) and _real3(a[1])
		"_commit_nuke":
			return _real3(a[0]) and _real3(a[1])
		"_set_stance":
			return typeof(a[0]) == TYPE_INT and a[0] >= 0\
			and a[0] < SoldierBrain.Stance.size()
		"atgm_order":
			return typeof(a[0]) == TYPE_BOOL

		"atgm_place":
			return _real3(a[0]) and typeof(a[1]) == TYPE_VECTOR3 and (a[1] as Vector3).is_finite()\
			and (a[1] as Vector3).length() < 2.0
		"recon_order":
			return typeof(a[0]) == TYPE_BOOL
		"recon_drone":

			return typeof(a[0]) == TYPE_INT and (a[0] == 0 or a[0] == 1) and typeof(a[1]) == TYPE_VECTOR3\
			and (a[0] == 1 or _real3(a[1]))
		"scope_net":


			return typeof(a[0]) == TYPE_INT and a[0] >= 0 and a[0] <= 3\
			and typeof(a[1]) == TYPE_VECTOR3\
			and (a[0] == 0 or a[0] == 3 or _real3(a[1]))\
			and (typeof(a[2]) == TYPE_FLOAT or typeof(a[2]) == TYPE_INT)\
			and float(a[2]) >= 25.0 and float(a[2]) <= 1500.0
		"_order_attack", "_queue_move":
			return _real3(a[0])
		"set_direct":
			return typeof(a[0]) == TYPE_BOOL
		"_order_direct":
			if not _real3(a[0]) or not _real3(a[1]) or not (a[2] is Array) or (a[2] as Array).size() > 400:
				return false
			for e in a[2]:
				if not (e is Array) or (e as Array).size() != 2 or not _real3(e[1]) or _foreign([e[0]], team):
					return false
			return true
		"direct_posture":
			return typeof(a[0]) == TYPE_INT and a[0] >= 0 and a[0] <= 3
		"direct_rule":
			return typeof(a[0]) == TYPE_INT and a[0] >= 0 and a[0] <= 2
		"direct_field":
			return _real3(a[0]) and (typeof(a[1]) == TYPE_FLOAT or typeof(a[1]) == TYPE_INT) and float(a[1]) > 0.0 and float(a[1]) < 100.0
		"direct_get_him":
			return a[0] is SoldierBrain and not _foreign([a[0]], team)
		"direct_bound":
			return _real3(a[0]) and _real3(a[1]) and (typeof(a[2]) == TYPE_FLOAT or typeof(a[2]) == TYPE_INT) and float(a[2]) >= 0.0 and float(a[2]) < 100.0
		"direct_breach":
			return a[0] is BuildingGen.Building and typeof(a[1]) == TYPE_INT and a[1] >= 0
		"direct_blow":
			return a[0] is BuildingGen.Building and _real3(a[1]) and _real3(a[2])
		"hull_direct":
			return typeof(a[0]) == TYPE_BOOL
		"hull_shell":
			return _real3(a[0])
		"direct_rocket":
			return _real3(a[0])
		"direct_throw":
			return typeof(a[0]) == TYPE_INT and (a[0] == 0 or a[0] == 1) and _real3(a[1])
		"direct_suppress":
			return _real3(a[0]) and (typeof(a[1]) == TYPE_FLOAT or typeof(a[1]) == TYPE_INT)\
			and float(a[1]) > 0.0 and float(a[1]) < 100.0
		"_order_secure":
			return _real3(a[0]) and (typeof(a[1]) == TYPE_FLOAT or typeof(a[1]) == TYPE_INT)\
			and float(a[1]) > 0.0 and float(a[1]) < 200.0\
			and (a[2] == null or a[2] is BuildingGen.Building) and typeof(a[3]) == TYPE_BOOL
		"_order_plan":


			if not _real3(a[0]) or not (a[1] is Array) or (a[1] as Array).size() > 400:
				return false
			for e in a[1]:
				if not (e is Array) or (e as Array).size() != 2 or not _real3(e[1]):
					return false
				if _foreign([e[0]], team):
					return false
			return true
		"_attack_click":
			var t = a[0]
			return t is Soldier or t is Vehicle or t is BuildingGen.Building\
			or t is WallNet.Target or t is StructureDamage.Target
		"_garrison":
			if not (a[0] is BuildingGen.Building or a[0] is Tower):
				return false
			if _foreign(a[1], team):
				return false
			a[1] = _own_men(a[1], team)
			a[2] = _b(a[2]) and game.supply == null
			return not (a[1] as Array).is_empty()
		"_fort_chose":
			return typeof(a[0]) == TYPE_INT
		"_tower_click":
			return a[0] is Tower
		"_medic_click":
			return _real3(a[0]) and game.get("survival") != null
		"_bunker_click":

			return a[0] is BUNKER_SCRIPT and (int(a[0].team) == team or int(a[0].team) < 0)
		"_dug_click":
			return a[0] is Fob and (a[0] as Fob).dug != null and (a[0] as Fob).built\
			and _real3(a[1]) and _real3(a[2])
		"_rescue_click", "_free_click":
			return a[0] is SoldierBrain and _ours(a[0].body, team)
		"_build_click":
			return a[0] is Vector2i
		"_post_buy_runner", "_post_buy_medevacs":
			return a[0] is Fob and (a[0] as Fob).outpost != null and int(a[0].team) == team
		"_post_train":
			return a[0] is Fob and (a[0] as Fob).outpost != null and int(a[0].team) == team and a[1] is int\
			and int(a[1]) >= 0 and int(a[1]) < 4
		"_gun_word":
			return a[0] is MgNest and (int(a[0].team) == team or bool(a[0].neutral)) and a[1] is int
		"_fob_buy_digger":
			return a[0] is Fob and int(a[0].team) == team
		"blow_charge":
			if not (a[0] is Vector2i) or game.get("tunnels") == null:
				return false
			var ch = game.tunnels.fixture_at(a[0])
			return ch is TunnelCharge and int(ch.team) == team
		"_repair_order":
			return (a[0] is Vehicle or a[0] is Fob or a[0] is Facility) and int(a[0].team) == team
		"_salvage_click":
			return a[0] is Vehicle and Salvage.can(game, a[0])
		"_pickup_click":
			return a[0] is SoldierBrain and _ours(a[0].body, team)
		"train_ambulance":
			return a[0] is Facility and int(a[0].team) == team and a[0].kind == Facility.Kind.MEDIC_TENT
		"_gear_order":
			return a[0] is Vehicle and int(a[0].team) == team
		"_load", "_unload":
			return a[0] is Vehicle and a[0].team == team and a[0].bay != null

		"_cover_hull":
			return a[0] is Vehicle and a[0].team == team and not a[0].dead and a[0].heli == null

		"mount_top":
			return a[0] is Vehicle and a[0].team == team and not a[0].dead and a[0].heli == null

		"_truck_follow":
			return a[0] is SoldierBrain and _ours(a[0].body, team)
		"_nest_click":
			return a[0] is MgNest and (a[0].team == team or a[0].team < 0)
		"_grad_click", "@deploy":
			return a[0] is Vehicle and a[0].team == team and a[0].launcher != null
		"detonate_ugv":
			return a[0] is Vehicle and int(a[0].team) == team and a[0].kind == Vehicle.Kind.UGV and not a[0].dead

		"stake_ied":
			return _real3(a[0]) and _real3(a[1]) and typeof(a[2]) == TYPE_INT\
			and (typeof(a[3]) == TYPE_FLOAT or typeof(a[3]) == TYPE_INT)
		"detonate_ied":
			return typeof(a[0]) == TYPE_INT
		"_commit_tos_plan":
			if not (a[0] is Vehicle and a[0].team == team and a[0].launcher is TosLauncher)\
			or not (a[1] is Array) or (a[1] as Array).is_empty()\
			or (a[1] as Array).size() > TosLauncher.MAX_POINTS:
				return false
			for p in a[1]:
				if not _real3(p):
					return false
			return true
		"_buy_unit":
			return typeof(a[0]) == TYPE_INT and a[0] >= 0\
			and a[0] < CommandLayer.TOOL_NAME.size() and typeof(a[1]) == TYPE_BOOL\
			and typeof(a[2]) == TYPE_BOOL
		"cancel_unit":
			return typeof(a[0]) == TYPE_INT and a[0] >= 0\
			and a[0] < CommandLayer.TOOL_NAME.size()
		"cancel_site":


			return SiteMenu.is_site(a[0]) and int(a[0].team) == team\
			and not bool(a[0].built)
		"cancel_stake":

			return typeof(a[0]) == TYPE_VECTOR2I
		"erase_stakes":
			return typeof(a[0]) == TYPE_PACKED_VECTOR2_ARRAY and (a[0] as PackedVector2Array).size() < 4000
		"@drone_launch":
			return _ours(a[0], team) and a[0].drone_op is DroneOperator and _real3(a[1])\
			and (typeof(a[2]) == TYPE_FLOAT or typeof(a[2]) == TYPE_INT)
		"@rally":
			return a[0] is Facility and a[0].team == team and a[1] is Vector3
		"@radar_rally":
			return a[0] is Vehicle and a[0].team == team and a[0].radar != null\
			and a[1] is Vector3
		"_take_click":


			return a[0] is Soldier and is_instance_valid(a[0]) and int(a[0].team) != team\
			and Surrender.takeable(a[0], false)
	return true






func _apply_state(cl, st: Dictionary, from: int) -> String:
	var team: int = cl.team
	var br = st.get("_brush_raw", PackedVector2Array())
	var ep = st.get("_erase_path", PackedVector2Array())
	var dr = st.get("_defence_raw", PackedVector2Array())
	if not (br is PackedVector2Array) or not (ep is PackedVector2Array)\
	or not (dr is PackedVector2Array) or br.size() > PATH_MAX or ep.size() > PATH_MAX\
	or dr.size() > PATH_MAX:
		return "malformed"
	var men = _dec(st.get("selected_men", []))
	var fort = _dec(st.get("_fort_men", []))
	var hulls = _dec(st.get("selected_vehicles", []))
	var drop = _dec(st.get("_dropping", []))
	var sq = _dec(st.get("selected"))
	var whole = _dec(st.get("held", []))
	if _foreign(men, team) or _foreign(fort, team) or _foreign(hulls, team)\
	or _foreign(drop, team) or _foreign([sq], team) or _foreign(whole, team):
		return FOREIGN
	cl.selected_men = _own_men(men, team)
	cl._fort_men = _own_men(fort, team)
	cl.selected_vehicles = _own_hulls(hulls, team)
	cl._dropping = _own_hulls(drop, team)
	cl.selected = cl.my_squads().find(sq) if sq is Squad else -1
	var held_sq: Array = []
	if whole is Array:
		for s in whole:
			if is_instance_valid(s) and s is Squad and s.team == team and s.formed\
			and not held_sq.has(s):
				held_sq.append(s)
	cl.net_held = held_sq
	cl.squad_held = _b(st.get("squad_held"))
	cl.verb = clampi(_i(st.get("verb"), 0), 0, Squad.Cmd.size() - 1)
	cl.tool = clampi(_i(st.get("tool"), 0), 0, CommandLayer.TOOL_NAME.size() - 1)
	cl.build_mode = _b(st.get("build_mode"))
	cl._aim_radius = clampf(_f(st.get("_aim_radius"), 0.0), 0.0, 2000.0)
	cl._fire_all = _b(st.get("_fire_all"))


	cl._block_look = clampi(_i(st.get("_block_look"), -1), -1, 64)
	var bc = _dec(st.get("_block_click"))
	cl._block_click = bc if _real3(bc) else Vector3.INF
	cl._pick_radius = clampf(_f(st.get("_pick_radius"), CommandLayer.PICK_MIN), 
		CommandLayer.PICK_MIN, CommandLayer.PICK_MAX)
	var pk = _dec(st.get("_picking"))
	cl._picking = pk if pk is DroneOperator and _ours(pk.body, team) else null
	var am = _dec(st.get("_aiming"))
	cl._aiming = am if _own_weapon(am, team) else null


	cl._aim_smoke = _b(st.get("_aim_smoke")) and cl._aiming is MortarTeam and MortarSmoke.on

	cl._aim_air = _b(st.get("_aim_air")) and cl._aiming is HowitzerLauncher and HowitzerFuze.on()
	cl._from = _v2i(st.get("_from"))
	cl._hover = _v2i(st.get("_hover"))
	cl._dragging = _b(st.get("_dragging"))
	cl._erasing = _b(st.get("_erasing"))
	cl._rdrag = _b(st.get("_rdrag"))
	cl._rdrag_far = _b(st.get("_rdrag_far"))
	cl._brush_raw = br
	cl._erase_path = ep
	cl._brush_kind = clampi(_i(st.get("_brush_kind"), 0), 0, 
		CommandLayer.BRUSH_KIND_NAME.size() - 1)
	cl._brush_style = clampi(_i(st.get("_brush_style"), 0), 0, 
		CommandLayer.BRUSH_STYLE_NAME.size() - 1)
	cl._brush_flip = _b(st.get("_brush_flip"))
	cl._line_rows = clampi(_i(st.get("_line_rows"), 1), 1, 2)

	cl._defence_raw = dr
	var df = st.get("_defence_face")
	cl._defence_face = (df as Vector2).normalized() if df is Vector2 and (df as Vector2).is_finite()\
	and (df as Vector2).length() > 0.5 else Vector2.ZERO
	cl._defence_kit = clampi(_i(st.get("_defence_kit"), DefenceLine.KIT_ALL), 0, DefenceLine.KIT_ALL)

	var nf = st.get("_nest_face")
	cl._nest_face = Vector3(nf.x, 0.0, nf.z).normalized()\
	if _real3(nf) and Vector2(nf.x, nf.z).length() > 0.5 else Vector3.ZERO


	var ns = st.get("_nest_site")
	cl._nest_site = {}
	if ns is Array and (ns as Array).size() == 2 and _real3(ns[0]) and _real3(ns[1])\
	and is_finite((ns[0] as Vector3).x) and is_finite((ns[0] as Vector3).z):
		cl._nest_site = {"at": ns[0], "out": ns[1]}




	var pp = st.get("_pit_press")
	cl._pit_press = Vector3(pp.x, 0.0, pp.z)\
	if _real3(pp) and is_finite(pp.x) and is_finite(pp.z) else Vector3.INF
	var pf = st.get("_pit_face")
	cl._pit_face = Vector3(pf.x, 0.0, pf.z).normalized()\
	if _real3(pf) and Vector2(pf.x, pf.z).length() > 0.5 else Vector3.ZERO

	var ob = _dec(st.get("_op_base"))
	cl._op_base = ob if ob is Fob and ob.team == team else null

	cl._secure_r = clampf(_f(st.get("_secure_r"), 18.0), CommandLayer.FIELD_ORDER.SECURE_MIN_R, 
		CommandLayer.FIELD_ORDER.SECURE_MAX_R)
	cl._standing_dragged = _b(st.get("_standing_dragged"))
	var fb = _dec(st.get("_fort_b"))
	cl._fort_b = fb if fb is BuildingGen.Building or fb is Tower else null
	var ra = _dec(st.get("_ride_at"))
	cl._ride_at = ra if ra is Vehicle and ra.team == team else null
	var sf = _dec(st.get("selected_fob"))
	cl.selected_fob = sf if sf is Fob and sf.team == team else null
	var sa = _dec(st.get("selected_facility"))
	cl.selected_facility = sa if sa is Facility and sa.team == team else null
	cl._last_click = _last_click.get(from, {})
	cl._brush = {}
	cl._brush_flags = PackedByteArray()
	cl._brush_ok = false
	cl._brush_cost = 0
	cl._brush_lines = []
	cl._brush_keep = PackedByteArray()
	return ""






func _host_call(from: int, d) -> void :
	if typeof(d) != TYPE_DICTIONARY:
		return
	var clients: Dictionary = Net.session.clients
	if not clients.has(from) or clients[from].stage != Net.Stage.LIVE:
		return


	if str(d.get("fn", "")) == NetPause.FN and NetPause.i != null:
		NetPause.i.host_call(from, d.get("args", []) if typeof(d.get("args", [])) == TYPE_ARRAY else [])
		return
	if NetPause.holds():
		NetPause.i.orders_refused += 1
		_refuse(from, d, str(d.get("fn", "")), "the match is paused")
		return


	if str(d.get("fn", "")).begins_with("@sandbox_") and typeof(d.get("args", [])) == TYPE_ARRAY:
		var sargs: Array = []
		for a in d.get("args", []):
			sargs.append(_dec(a))
		SandboxNet.host_call(game, ng.team_of_peer(from), str(d.get("fn", "")), sargs)
		return
	var cl = game.command
	if cl == null or not is_instance_valid(cl) or cl.spectating or game.arena == null:
		return
	var team: = ng.team_of_peer(from)
	var fn: = str(d.get("fn", ""))
	var raw = d.get("args", [])
	var st = d.get("st", {})
	if not game.human_team(team) or not CALLS.has(fn) or typeof(raw) != TYPE_ARRAY\
	or (raw as Array).size() != int(CALLS[fn]) or typeof(st) != TYPE_DICTIONARY:
		_refuse(from, d, fn, ("not a side a person commands (team %d)" % team) if not game.human_team(team) else "")
		return

	if ThreeSides.is_out(team):
		_refuse(from, d, fn, "its side is out of the match (team %d)" % team)
		return
	var args: Array = []
	for a in raw:
		args.append(_dec(a))
	if not _args_ok(fn, args, team):
		_refuse(from, d, fn)
		return
	var saved: = {}
	for f in SAVED:
		saved[f] = cl.get(f)
	var own_team: int = cl.team
	var own_force: int = cl.force
	cl.team = team

	cl.force = ng.force_of_peer(from)
	order_force = cl.force
	var why: = _apply_state(cl, st, from)
	if why != "":
		for f in SAVED:
			cl.set(f, saved[f])
		cl.team = own_team
		cl.force = own_force
		order_force = -1
		_refuse(from, d, fn, why)
		return
	var men: Array = (cl.selected_men as Array).duplicate()
	var held_hulls: Array = (cl.selected_vehicles as Array).duplicate()
	hands[from] = {"men": men, "hulls": held_hulls, "squad": cl.selected_squad(), 
		"ms": Time.get_ticks_msec()}
	var g = d.get("g")
	var c = d.get("c")
	cl.net_mouse = [g if _real3(g) else Vector3.INF, _v2i(c)]
	cl.net_says = []
	var purses: Array = _purses() if (fn == "_buy_unit" or fn == "_commit"
		or fn == "cancel_unit" or fn == "cancel_site") and ng.test_running() else []

	var fpurses: Array = _fpurses() if not purses.is_empty() else []
	var jforce: int = cl.force
	var ret = null
	var flown0: int = game.bombers.size()
	var crew_probe: bool = fn == "_commit" and ng.test_running() and _test_crew.is_empty()\
	and game.supply != null
	var sites0: Array = []
	if crew_probe:
		sites0.append_array(game.supply.fobs)
		sites0.append_array(game.supply.facilities)


	var own_held: Dictionary = cl._held_with
	cl._held_with = {}


	var alone: Dictionary = cl._alone_before()


	var orders: Dictionary = CommandLayer.FIELD_ORDER.snapshot(cl.selected_men)

	var direct_was: Dictionary = SoldierBrain.DIRECT.snapshot(cl.selected_men)

	var walkers: Dictionary = SoldierBrain.HULL_WALK.snapshot(cl.selected_men)
	SoldierBrain.DIRECT.hand += 1
	if fn.begins_with("@"):
		ret = call("_op_" + fn.substr(1), cl, args)
	else:
		ret = cl.callv(fn, args)
	SoldierBrain.DIRECT.hand -= 1
	cl._alone_after(alone)
	CommandLayer.FIELD_ORDER.settle(orders)
	SoldierBrain.DIRECT.settle(direct_was)
	SoldierBrain.HULL_WALK.settle(walkers)
	if ng.test_running() and (fn == "_order_attack" or fn == "_order_secure" or fn == "_queue_move"):
		_note_orders(fn, team)
	if ng.test_running() and (fn == "_order_men_to" or fn == "_order_plan")\
	and not alone.is_empty() and not args.is_empty():
		_note_alone(alone, args[0])
	if crew_probe:
		_note_crew(team, men, sites0)
	if fn == "_commit_airstrike" and game.bombers.size() > flown0:
		strikes_flown += 1


		var sb: Bomber = game.bombers[game.bombers.size() - 1]
		if is_instance_valid(sb) and args.size() == 2:
			strike_got = [args[0], args[1], sb._aims[0] if not sb._aims.is_empty() else Vector3.INF, sb._dir]
	var says: Array = cl.net_says if cl.net_says is Array else []
	cl.net_says = null
	cl.net_mouse = null
	_last_click[from] = cl._last_click
	for f in SAVED:
		cl.set(f, saved[f])
	cl._held_with = own_held
	cl.team = own_team
	cl.force = own_force
	order_force = -1

	if fn == "_commit" or fn == "_undo_click" or cl.build_mode:
		cl._refresh_ghost()
	orders_run += 1


	if PlayLog.on:
		PlayLog.note("NETCMD", "player %d (%s) %s%s, %d men held -> %s" % [from, 
			PlayLog.side(team), fn, _log_args(args), men.size(), str(ret)])
	if not purses.is_empty() and fn.begins_with("cancel_"):
		if _test_cancel.is_empty():
			_test_cancel = {"team": team, "ret": ret, "before": purses, "after": _purses(), 
				"fbefore": fpurses, "fafter": _fpurses(), "force": jforce}
	elif not purses.is_empty() and _test_buy.is_empty():
		_test_buy = {"team": team, "ret": ret, "before": purses, "after": _purses(), 
			"fbefore": fpurses, "fafter": _fpurses(), "force": jforce}
	if fn == "_order_plan" and ng.test_running():
		for e in args[1]:
			if e is Array and (e as Array).size() == 2 and e[0] is SoldierBrain:
				_st_asked += 1
				var sm: SoldierBrain = e[0]
				if sm.defending() and sm.order_at.distance_to(e[1]) < 0.4\
				and is_equal_approx(sm.order_radius, SoldierBrain.DEFEND_RADIUS):
					_st_took += 1
	if fn == "create_squad" and ng.test_running():
		var made: = {}
		for m in men:
			if is_instance_valid(m) and m.squad != null and m.squad.formed:
				made[m.squad] = int(made.get(m.squad, 0)) + 1
		for k in made:
			_sq_host_made = maxi(_sq_host_made, int(made[k]))
	if fn == "_order_men_to" and ng.test_running():
		var moved: = {}
		for m in men:
			if is_instance_valid(m) and m.squad != null and m.squad.formed\
			and m.squad.cmd == Squad.Cmd.MOVE:
				moved[m.squad] = true
		_sq_host_moved = maxi(_sq_host_moved, moved.size())
	if fn == "_order_men_to" and ng.test_running():


		var stood: = {}
		for m in men:
			if is_instance_valid(m) and m.squad != null and m.squad.formed\
			and m.squad.standing == STANDING.Kind.ATTACK and m.squad.field_order != null\
			and is_instance_valid(m.squad.field_order)\
			and m.squad.field_order.kind == CommandLayer.FIELD_ORDER.Kind.ATTACK:
				stood[m.squad] = true
		_stand_host = maxi(_stand_host, stood.size())


		var area: = {}
		for m in men:
			if is_instance_valid(m) and m.squad != null and m.squad.formed\
			and m.squad.standing == STANDING.Kind.SECURE and m.squad.field_order != null\
			and is_instance_valid(m.squad.field_order)\
			and m.squad.field_order.kind == CommandLayer.FIELD_ORDER.Kind.SECURE:
				area[m.squad] = float(m.squad.field_order.radius)
		for sq2 in area:
			_area_host = [int(_area_host[0]) + 1, float(area[sq2])]
	if fn == "_order_men_to" and ng.test_running():
		var at: Vector3 = args[0]
		for m in men:


			if is_instance_valid(m) and m.squad != null and m.squad.formed:
				continue
			_test_asked += 1
			if is_instance_valid(m) and m.has_order() and m.order_at.distance_to(at) < 20.0:
				_test_took += 1

	if fn == "order_way_back" and ng.test_running():
		for v in held_hulls:
			if is_instance_valid(v) and v is Vehicle and v.heli == null:
				_wb_asked += 1
				if v.way_back != null:
					_wb_took += 1
				_wb_host.append([v, (v as Node3D).global_position, (v as Node3D).global_position, 0.0, 
					Time.get_ticks_msec() + 20000])
	if fn == "_order_vehicles_to" and ng.test_running() and args[1] != Vector3.ZERO:
		var bearing: Vector3 = (args[1] as Vector3).normalized()
		for v in held_hulls:
			if is_instance_valid(v) and v is Vehicle and v.can_face():
				_hf_asked += 1
				if v.has_orders() and v.face_dir != Vector3.INF and v.face_dir.dot(bearing) > 0.99:
					_hf_took += 1
	_ack(from, _i(d.get("n"), 0), ret, says)




func holds_unit(uid: int, sq) -> bool:
	var now: = Time.get_ticks_msec()
	for id in hands.keys():
		var h: Dictionary = hands[id]
		if now - int(h.ms) > HANDS_MS or not Net.session.clients.has(id):
			hands.erase(id)
			continue
		var hs = h.get("squad")
		if sq != null and hs != null and is_instance_valid(hs) and hs == sq:
			return true
		for b in h.men:
			if is_instance_valid(b) and b.body != null and is_instance_valid(b.body)\
			and int(b.body.get_meta(&"campaign_unit", -1)) == uid:
				return true
		for v in h.hulls:
			if is_instance_valid(v) and int(v.get_meta(&"campaign_unit", -1)) == uid:
				return true
	return false




static func _log_args(args: Array) -> String:
	var parts: = PackedStringArray()
	for a in args:
		if a is Vector3:
			parts.append("%.0f,%.0f" % [a.x, a.z])
		elif a is Array:
			parts.append("[%d]" % (a as Array).size())
		elif a is Object:
			parts.append(PlayLog.thing(a))
		else:
			parts.append(str(a))
	return (" " + ", ".join(parts)) if not parts.is_empty() else ""


func _refuse(from: int, d: Dictionary, fn: String, why: = "") -> void :
	orders_refused += 1
	if why == FOREIGN:
		orders_foreign += 1
	print("[net] refused an order from %d: %s%s" % [from, fn, 
		(" -- " + why) if why != "" else ""])
	_ack(from, _i(d.get("n"), 0), false, [])



func _purses() -> Array:
	var out: Array = []
	if game.supply != null:
		for v in game.supply.supply:
			out.append(float(v))
	return out




func _fpurses() -> Array:
	var out: Array = []
	if game.supply != null:
		for t in game.supply.supply.size():
			out.append((game.supply.purses_of(t) as Array).duplicate())
	return out



static func _fpurse_line(before: Array, after: Array) -> String:
	var parts: = PackedStringArray()
	for t in mini(before.size(), after.size()):
		if (before[t] as Array).is_empty():
			continue
		var a: = PackedStringArray()
		var z: = PackedStringArray()
		for v in before[t]:
			a.append("%.0f" % float(v))
		for v in after[t]:
			z.append("%.0f" % float(v))
		parts.append("team %d [%s] -> [%s]" % [t, " ".join(a), " ".join(z)])
	return ", ".join(parts) if not parts.is_empty() else "no side has two purses"




static func _fpurse_ok(before: Array, after: Array, team: int, force: int, sign: float) -> bool:
	if team < 0 or team >= before.size() or before.size() != after.size():
		return false
	var mine: Array = before[team]
	if force < 0 or force >= mine.size():
		return false
	for t in before.size():
		var a: Array = before[t]
		var z: Array = after[t]
		if a.size() != z.size():
			return false
		for f in a.size():
			var d: = float(z[f]) - float(a[f])
			if t == team and f == force:
				if d * sign <= 0.01:
					return false
			elif absf(d) > 0.01:
				return false
	return true


func _ack(to: int, seq: int, ret, says: Array) -> void :
	var b: = Net.packet(Net.Msg.ORDER)
	b.put_u8(Sub.ACK)
	var r = ret if typeof(ret) == TYPE_BOOL or typeof(ret) == TYPE_INT else null
	b.put_var([seq, r, says], false)
	Net.session.send(b, to)





func _op_force_rescue(cl, _a: Array) -> bool:
	var sq = cl.selected_squad()
	if sq == null:
		return false
	sq.force_rescue = true
	return true


func _op_backspace(cl, _a: Array) -> bool:
	var held: = false
	for v in cl.selected_vehicles:
		if is_instance_valid(v):
			v.cancel_orders()
			if cl.claim_hulls:
				v.player = false
			held = true
	for m in cl.selected_men:
		if is_instance_valid(m):
			m.clear_order()
			held = true
	if not held:
		var sq = cl.selected_squad()
		if sq != null:
			sq.cmd = Squad.Cmd.NONE
			sq.force_rescue = false
	return true


func _op_call_in(cl, _a: Array) -> bool:
	var op = game.operation
	if op == null:
		return false
	var to: = Vector3.ZERO
	var sq = cl.selected_squad()
	if sq != null:
		to = sq.objective
	if not op.call_in(cl.team, to):
		return false
	if sq != null and sq.leader != null and is_instance_valid(sq.leader):
		game.on_sound(sq.leader.body, sq.leader.body.global_position, Game.Sfx.RADIO)
	return true


func _op_deploy(_cl, a: Array) -> bool:
	var v: Vehicle = a[0]
	if not (v.launcher is HeavyArtilleryLauncher) or v.launcher.deployed_or_deploying():
		return false
	return v.launcher.deploy()


func _op_drone_launch(_cl, a: Array) -> bool:
	var op = (a[0] as Soldier).drone_op
	if op == null or not op.launch_at(a[1], float(a[2])):
		return false
	if is_instance_valid(op.body):
		game.on_sound(op.body, op.body.global_position, Game.Sfx.RADIO)
	return true






func _op_forfeit(cl, _a: Array) -> bool:

	var h = game.get("hunt")
	if Hunt.on and h != null and is_instance_valid(h):
		if not h.joiner_may_forfeit(int(cl.team)):
			return false
		game.forfeit_side(int(cl.team))
		return true

	if not game.cfg.versus and Game.coop_forfeit and int(cl.team) == int(game.player_team):
		game.forfeit_side(int(cl.team))
		return true
	if not game.cfg.versus or int(cl.team) == int(game.player_team):
		return false
	game.forfeit_side(int(cl.team))
	return true






func _op_end_battle(cl, _a: Array) -> bool:
	if not game.cfg.versus or game.sandbox == null:
		return false
	game.end_battle_for(int(cl.team))
	return true




func _op_royale(cl, a: Array) -> bool:
	var n: = NetRoyale.of(game)
	if n == null:
		return false
	n.heard(int(cl.team), a[0], a[1])
	return true


func _op_hunt(cl, a: Array) -> bool:
	var n: = NetHunt.of(game)
	if n == null:
		return false
	n.heard(int(cl.team), int(cl.force), a[0], a[1])
	return true


func _op_send_wave(_cl, _a: Array) -> bool:
	if game.get("survival") == null:
		return false
	game.survival.send_now()
	return true


func _op_rally(_cl, a: Array) -> bool:
	var f: Facility = a[0]
	var at: Vector3 = a[1]
	if at == Vector3.INF:
		f.rally = Vector3.INF
	else:
		f.rally = Vector3(at.x, 0.0, at.z)
		f.rally_sent = 0
	return true



func _op_radar_rally(_cl, a: Array) -> bool:
	var v: Vehicle = a[0]
	var at: Vector3 = a[1]
	if v.radar == null:
		return false
	if at == Vector3.INF:
		v.radar.rally = Vector3.INF
	else:
		v.radar.rally = Vector3(at.x, 0.0, at.z)
		v.radar.rally_sent = 0
	return true




func reset_client() -> void :
	for id in _squads:
		var sq = _squads[id]
		if sq != null and is_instance_valid(sq):
			if game != null:
				game.squads.erase(sq)
			sq.queue_free()
	_squads.clear()
	_sq_index.clear()
	_due.clear()
	_contacts = {}
	_stubs.clear()
	_selected_set = false
	_set_paused(false)
	_live_at = -1
	_test_ids.clear()
	_test_at = Vector3.INF
	_test_rt = 0
	_test_step = 0
	_st_step = 0
	_st_spots.clear()
	_st_def = 0
	_st_spot = 0
	_st_want = SoldierBrain.Stance.DEFEND
	_st_hid = 0
	_st_hid_host = 0
	_test_foreign_seq = -1
	_test_foreign_ret = -1
	_test_foreign_why = ""
	_test_buy_tool = ""
	_test_buy_why = ""
	_test_buy_t = -1
	_test_squad_again = false
	_test_site_at = Vector3.INF
	_test_cancelled = false
	_test_cancel_what = ""
	_test_cancel_why = ""
	_filled.clear()
	_stub_born.clear()
	_dlv_typed = 0


func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var d
	match kind:
		Kind.SQUAD:
			d = _read_squad(b)
		Kind.BRAIN:
			d = _read_brain(b)
		Kind.CONTACTS:
			d = _read_ids(b)
		Kind.ECONOMY:
			d = _read_economy(b)
		_:
			return
	if _due.size() < DUE_MAX:
		_due.append([t, kind, id, d])


func _read_squad(b: StreamPeerBuffer) -> Dictionary:
	var d: = {}
	d["idx"] = b.get_u16()
	d["team"] = b.get_8()
	d["fl"] = b.get_u8()
	d["cmd"] = b.get_u8()
	d["cmd_at"] = NetGame.get_v3(b)
	d["objective"] = NetGame.get_v3(b)
	d["plan"] = b.get_u8()
	d["breach"] = b.get_u8()
	d["leader"] = b.get_u32()
	d["members"] = _read_ids(b)
	d["tc"] = b.get_u8()
	var tl: = PackedByteArray()
	for i in (d["members"] as PackedInt32Array).size():
		tl.append(b.get_u8())
	d["tl"] = tl
	d["call"] = b.get_u8()

	var made: bool = int(d["call"]) > 0 or (squad_wire_on and (int(d["fl"]) & SQ_FORMED) != 0)
	d["made"] = made
	if made:
		d["form"] = b.get_u8()
		d["shape"] = b.get_u8()
		d["bond"] = b.get_float()
		d["dfl"] = b.get_u8()
		d["standing"] = b.get_u8()
		var hv: Array = []
		for i in b.get_u8():
			hv.append(b.get_u32())
		d["hulls"] = hv
		var wp: Array = []
		for i in b.get_u8():
			wp.append(NetGame.get_v3(b))
		d["wps"] = wp
	return d


func _read_brain(b: StreamPeerBuffer) -> Dictionary:
	var d: = {}
	d["state"] = b.get_u8()
	var f: = b.get_u16()
	d["f"] = f
	if f & BF_ORDER:
		d["order_at"] = NetGame.get_v3(b)
		d["radius"] = b.get_half()
	if f & BF_SQEND:
		d["sq_end"] = NetGame.get_v3(b)
	if f & BF_TARGET:
		d["target"] = b.get_u32()
	if f & BF_OP:
		var st: = b.get_u8()
		var left: = b.get_u8()
		var area: = NetGame.get_v3(b)
		var r: = b.get_half()
		var fly: = b.get_u32()
		d["op"] = [st, left, area, r, fly]
	if f & BF_MORTAR:
		var no2: = b.get_u32()
		var rounds: = b.get_u8()
		var mst: = b.get_u8()
		var owed: = b.get_u8()
		var tgt: = NetGame.get_v3(b)
		var sheaf: = b.get_half()
		var sat: = NetGame.get_v3(b)
		var sr: = b.get_half()
		d["mt"] = [no2, rounds, mst, owed, tgt, sheaf, sat, sr]
	if f & BF_ATTACK:
		d["goal"] = NetGame.get_v3(b)
	elif f & BF_SECURE:
		d["sec_at"] = NetGame.get_v3(b)
		d["sec_r"] = b.get_half()
	if f & BF_ROUTE:
		var wps: Array = []
		for i in b.get_u8():
			wps.append([NetGame.get_v3(b), null])
		d["route"] = wps
	if f & BF_HAND:
		var jk: = b.get_u8()
		d["dk"] = jk
		if jk > 0:
			d["dat"] = NetGame.get_v3(b)
			d["dr"] = b.get_half()
		var pr: = b.get_u8()
		d["dp"] = pr & 15
		d["dfr"] = pr >> 4
		var fof: = b.get_half()
		d["dfof_r"] = fof
		if fof > 0.0:
			d["dfof"] = NetGame.get_v3(b)
	return d


func _read_ids(b: StreamPeerBuffer) -> PackedInt32Array:
	var n: = b.get_u16()
	var ids: = PackedInt32Array()
	for i in n:
		ids.append(b.get_u32())
	return ids


func _read_economy(b: StreamPeerBuffer) -> Dictionary:
	var d: = {}
	d["fl"] = b.get_u8()
	d["winner"] = b.get_8()
	d["reason"] = b.get_utf8_string()
	d["round_t"] = b.get_u32()
	if b.get_u8() == 0:
		return d
	var n: = b.get_u8()
	var sup: = PackedFloat32Array()
	for i in n:
		sup.append(b.get_float())
	d["supply"] = sup
	var fsup: Array = []
	for i in n:
		var k: = b.get_u8()
		var fp: = PackedFloat32Array()
		for j in k:
			fp.append(b.get_float())
		fsup.append(fp)
	d["fsupply"] = fsup
	d["had"] = b.get_u8()
	var nt: = b.get_u8()
	var towns: Array = []
	for i in nt:
		var holder: = b.get_8()
		var taker: = b.get_8()
		var clock: = b.get_half()
		var eyes: = b.get_u8()
		var np: = b.get_u8()
		var present: = {}
		for j in np:
			var team: = b.get_u8()
			present[team] = b.get_u16()
		towns.append([holder, taker, clock, eyes, present])
	d["towns"] = towns
	var ns: = b.get_u8()
	var strikes: = {}
	for i in ns:
		var team: = b.get_u8()
		strikes[team] = b.get_u8()
	d["strikes"] = strikes
	var nn: = b.get_u8()
	var nukes: = {}
	for i in nn:
		var team: = b.get_u8()
		nukes[team] = b.get_u8()
	d["nukes"] = nukes
	var nm: = b.get_u8()
	var mp: = PackedFloat32Array()
	for i in nm:
		mp.append(b.get_float())
	d["manpower"] = mp
	var fmen: Array = []
	for i in nm:
		var k: = b.get_u8()
		var fp: = PackedFloat32Array()
		for j in k:
			fp.append(b.get_float())
		fmen.append(fp)
	d["fmen"] = fmen
	d["points"] = CapturePoints.unpack(b)

	if b.get_available_bytes() > 0 and b.get_u8() == 1:
		var sv: Array = [b.get_u8(), b.get_u16(), b.get_float(), b.get_float(), b.get_u16(), 
			b.get_u16(), b.get_utf8_string(), b.get_u16(), b.get_u16(), b.get_float()]
		sv.append(NetGame.get_v3(b) if b.get_u8() == 1 else Vector3.INF)
		d["survival"] = sv
	return d


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.SQUAD_SPAWN:
			_spawn_squad(int(ev[1]), int(ev[2]), int(ev[3]), str(ev[4]))
		Ev.SQUAD_GONE:
			_drop_squad(int(ev[1]))
		Ev.DELIVERED:

			var fb = ng.obj(int(ev[1]))
			if not joiner_teams_on or fb == null or not is_instance_valid(fb) or int(fb.team) == int(game.player_team):
				_delivery_news(ev)
		Ev.SQUAD_TALK:
			var talk = game.get("squad_talk")

			var speaker = ng.obj(int(ev[1]))
			if joiner_teams_on and speaker != null and is_instance_valid(speaker)\
			and int(speaker.team) != int(game.player_team) and not bool(game.cfg.spectator):
				talk = null
			if talk != null:
				talk.receive(ng.obj(int(ev[1])), String(ev[4]), int(ev[2]), float(ev[3]), 
					StringName(String(ev[5])) if ev.size() > 5 else &"")


func client_physics(rt: int) -> void :
	if game == null or game.arena == null:
		return
	_ensure_stubs()
	while not _due.is_empty() and int(_due[0][0]) <= rt:
		var e: Array = _due.pop_front()
		match int(e[1]):
			Kind.SQUAD:
				_apply_squad(int(e[2]), e[3])
			Kind.BRAIN:
				_apply_brain(int(e[2]), e[3])
			Kind.CONTACTS:

				if not joiner_teams_on or int(e[2]) == int(game.player_team):
					_apply_contacts(e[3])
			Kind.ECONOMY:
				_apply_economy(e[3])
	_prune()


	if not _selected_set and game.command != null and not game.squads.is_empty():
		_selected_set = true
		if game.command.selected < 0:
			game.command.selected = 0
	if ng.test_running():
		_test_child_tick()


func _spawn_squad(id: int, team: int, idx: int, nm: String) -> void :
	var have = _squads.get(id)
	if have != null and is_instance_valid(have):
		return
	var sq: = Squad.new()
	sq.name = nm
	sq.team = team
	sq.game = game
	_squads[id] = sq
	_sq_index[id] = idx
	ng.bind(id, sq)
	game.squads.append(sq)
	_sort_squads()


func _drop_squad(id: int) -> void :
	var sq = _squads.get(id)
	_squads.erase(id)
	_sq_index.erase(id)
	ng.unbind(id)
	if sq == null or not is_instance_valid(sq):
		return
	game.squads.erase(sq)
	for m in sq.members:
		if is_instance_valid(m) and m.squad == sq:
			m.squad = null
	sq.queue_free()


func _sort_squads() -> void :
	game.squads.sort_custom( func(a, b) -> bool:
		return int(_sq_index.get(ng.id_of(a), 0)) < int(_sq_index.get(ng.id_of(b), 0)))



func _ensure_stubs() -> void :


	if lean_walk:
		var n: int = game.soldiers.size()
		var last = game.soldiers[n - 1] if n > 0 else null
		var lid: int = last.get_instance_id() if last != null and is_instance_valid(last) else 0
		_walk_tick += 1
		var moved: = n != _walk_n or lid != _walk_last
		if moved:
			_prune_owed = true
		if not moved and not _walk_owed and _walk_tick % WALK_NET != 0:
			return
		_walk_n = n
		_walk_last = lid
		_walk_owed = false
	for s in game.soldiers:
		if not is_instance_valid(s) or s.brain != null or s.retired or not s.net_puppet\
		or s.is_queued_for_deletion():

			if lean_walk and is_instance_valid(s) and s.brain == null and not s.retired\
			and not s.is_queued_for_deletion():
				_walk_owed = true
			continue
		var br: = SoldierBrain.new()
		br.name = "Brain"
		br.process_mode = Node.PROCESS_MODE_DISABLED
		br.net_stub = true
		br.suspended = true
		br.body = s
		br.game = game


		if s.team == game.player_team:
			br.contacts = _contacts
		s.add_child(br)
		s.brain = br
		_stubs.append(br)
		if ng.test_running():
			_stub_born[br.get_instance_id()] = Time.get_ticks_msec()


static func _live_stub(m) -> bool:
	return m != null and is_instance_valid(m) and not m.is_queued_for_deletion()\
	and m.body != null and is_instance_valid(m.body) and not m.body.retired\
	and not m.body.is_queued_for_deletion()


func _stub_of(sid: int) -> SoldierBrain:
	if sid == 0:
		return null
	var s = ng.obj(sid)
	if not (s is Soldier) or s.retired:
		return null
	var br = s.brain
	return br if br is SoldierBrain and _live_stub(br) else null


func _apply_squad(id: int, d: Dictionary) -> void :
	var sq = _squads.get(id)
	if sq == null or not is_instance_valid(sq):
		return
	if int(_sq_index.get(id, -1)) != int(d["idx"]):
		_sq_index[id] = int(d["idx"])
		_sort_squads()
	sq.team = int(d["team"])
	var fl: = int(d["fl"])
	sq.player = (fl & 1) != 0
	sq.force_rescue = (fl & 2) != 0
	sq.garrison = (fl & 4) != 0

	if figure_wire_on:
		UNIT_FIGURES.from_wire(sq, (fl >> 4) & 15)
	sq.cmd = int(d["cmd"])
	sq.cmd_at = d["cmd_at"]
	sq.objective = d["objective"]
	sq.plan = int(d["plan"])
	sq.breach = int(d["breach"])
	var men: Array = []
	for sid in d["members"]:
		var br: = _stub_of(sid)
		if br != null:
			men.append(br)
	for m in sq.members:
		if is_instance_valid(m) and m.squad == sq and not men.has(m):
			m.squad = null
	sq.members = men
	for m in men:
		m.squad = sq

	sq.team_count = maxi(int(d.get("tc", 1)), 1)
	sq._team.clear()
	var tl: PackedByteArray = d.get("tl", PackedByteArray())
	var sids: PackedInt32Array = d["members"]
	for i in mini(sids.size(), tl.size()):
		var tb: = _stub_of(sids[i])
		if tb != null:
			sq._team[tb] = int(tl[i])
	var was = sq.leader
	sq.leader = _stub_of(int(d["leader"]))

	if sq.leader != was:
		if was != null and is_instance_valid(was) and was.body != null\
		and is_instance_valid(was.body):
			was.body.set_leader(false)
		if sq.leader != null and is_instance_valid(sq.leader) and sq.leader.body != null\
		and is_instance_valid(sq.leader.body):
			sq.leader.body.set_leader(true)

	var call: = int(d.get("call", 0))
	sq.formed = bool(d.get("made", call > 0))
	sq.callsign = call
	if sq.formed:
		sq.formation = int(d.get("form", 0))
		sq.bond = float(d.get("bond", 0.0))
		if sq.drill == null:
			sq.drill = SQUAD_DRILL.new(sq)
		sq.drill.shape = int(d.get("shape", SQUAD_FORMATION.Shape.WEDGE))
		var dfl: = int(d.get("dfl", 0))
		sq.drill.firm = (dfl & 1) != 0
		sq.drill.net_marching = (dfl & 2) != 0
		sq.drill.ride = SQUAD_DRILL.Ride.DRIVE if (dfl & 4) != 0 else SQUAD_DRILL.Ride.NONE
		sq.chosen_leader = sq.leader if (dfl & 8) != 0 else null


		if Time.get_ticks_msec() >= sq.standing_until:
			sq.standing = int(d.get("standing", 0)) & 63


		if Time.get_ticks_msec() >= sq.ammo_hold:
			sq.ammo_auto = (int(d.get("standing", 0)) & 64) != 0
			sq.ammo_save = (int(d.get("standing", 0)) & 128) != 0
		var hulls: Array = []
		for vid in d.get("hulls", []):
			var v = ng.obj(int(vid))
			if v is Vehicle and is_instance_valid(v):
				hulls.append(v)
		sq.hulls = hulls
		sq.waypoints = d.get("wps", [])
	else:
		sq.hulls = []
		sq.waypoints = []


func _apply_brain(id: int, d: Dictionary) -> void :
	var s = ng.obj(id)
	if not (s is Soldier) or s.retired:
		return
	var br = s.brain
	if not (br is SoldierBrain) or not br.net_stub:
		return


	if joiner_teams_on and int(s.team) != int(game.player_team) and not bool(game.cfg.spectator):
		return
	if ng.test_running():
		_filled[id] = true
	var f: = int(d["f"])
	br.state = int(d["state"])
	if f & BF_ORDER:
		br.order_at = d["order_at"]
		br.order_radius = maxf(float(d["radius"]), 1.0)
	else:
		br.order_at = Vector3.INF
	br.net_end = d["sq_end"] if f & BF_SQEND else Vector3.INF
	br._pinned = (f & BF_PINNED) != 0


	br._no_route_at = br._now() if f & BF_NOROUTE else - INF
	var tgt = ng.obj(int(d.get("target", 0))) if f & BF_TARGET else null
	if tgt is Soldier:
		br._target = tgt
		br._target_conf = 1.0
		br._target_pos = tgt.global_position
	else:
		br._target = null
		br._target_conf = 0.0
	br.order_garrison = (f & BF_GARRISON) != 0
	br.build_ordered = (f & BF_BUILD) != 0
	br.order_direct = (f & BF_DIRECT) != 0


	if Time.get_ticks_msec() >= br.stance_until:
		br.stance = SoldierBrain.Stance.DEFEND if f & BF_DEFEND\
		else (SoldierBrain.Stance.AMBUSH if f & BF_AMBUSH
			else SoldierBrain.Stance.ATTACK_MOVE)
	if f & BF_OP:
		_apply_op(s, br, d["op"])
	if f & BF_MORTAR:
		_apply_mortar(s, d["mt"])

	if f & BF_ATTACK:
		br.order_kind = SoldierBrain.OrderKind.ATTACK
		br.order_goal = d["goal"]
		br.secure_at = Vector3.INF
	elif f & BF_SECURE:
		br.order_kind = SoldierBrain.OrderKind.SECURE
		br.order_goal = Vector3.INF
		br.secure_at = d["sec_at"]
		br.secure_r = float(d["sec_r"])
	else:
		br.order_kind = SoldierBrain.OrderKind.MOVE
		br.order_goal = Vector3.INF
		br.secure_at = Vector3.INF
	br.waypoints = d["route"] if f & BF_ROUTE else []

	if Time.get_ticks_msec() >= br.direct_until:
		br.direct_on = (f & BF_HAND) != 0
	if br.direct_on:
		br.order_kind = SoldierBrain.OrderKind.DIRECT
	var jk: = int(d.get("dk", 0))
	if jk > 0:
		if br.direct_job == null:
			br.direct_job = SoldierBrain.DIRECT.Job.new()
		br.direct_job.kind = jk - 1
		br.direct_job.at = d["dat"]
		br.direct_job.r = float(d["dr"])
	elif Time.get_ticks_msec() >= br.direct_until:
		br.direct_job = null
	if Time.get_ticks_msec() >= br.direct_until and br.body != null:
		br.body.posture = int(d.get("dp", 0))
		br.body.fire_rule = int(d.get("dfr", 0))
		br.fof_r = float(d.get("dfof_r", 0.0))
		br.fof_at = d.get("dfof", Vector3.INF) if br.fof_r > 0.0 else Vector3.INF




func _apply_op(s: Soldier, br: SoldierBrain, a: Array) -> void :
	var op = s.drone_op
	if op == null or not is_instance_valid(op):
		op = DroneOperator.new()
		op.name = "DroneOp"
		op.process_mode = Node.PROCESS_MODE_DISABLED
		op.body = s
		op.brain = br
		op.game = game
		op.auto_enabled = false
		s.add_child(op)
		s.drone_op = op
	op.state = int(a[0])
	op.drones_left = int(a[1])
	op.area = a[2]
	op.area_radius = float(a[3])
	var fly = ng.obj(int(a[4]))
	op.flying = fly if fly is FPVDrone else null



static var stub_brains_on: bool = not UserArgs.args.has("--oldmortarstub")



func _apply_mortar(s: Soldier, a: Array) -> void :
	var mt = s.mortar_team
	if mt == null or not is_instance_valid(mt):
		mt = MortarTeam.new()
		mt.name = "MortarTeam"
		mt.process_mode = Node.PROCESS_MODE_DISABLED
		mt.game = game
		mt.team = s.team
		mt.auto_enabled = false
		s.add_child(mt)
		s.mortar_team = mt


		var all_mortars = game.get("mortars")
		if all_mortars is Array and not (all_mortars as Array).has(mt):
			(all_mortars as Array).append(mt)
	var no2 = ng.obj(int(a[0]))
	mt.no1 = s
	mt.no2 = no2 if no2 is Soldier else null



	if stub_brains_on:
		mt.brain1 = s.brain if s.brain is SoldierBrain else null
		mt.brain2 = no2.brain if no2 is Soldier and no2.brain is SoldierBrain else null
	mt.rounds = int(a[1])
	mt.state = int(a[2])
	if a.size() >= 6:
		mt.owed = int(a[3])
		var tg: Vector3 = a[4]
		mt.target = tg if tg.y > -500.0 else Vector3.INF
		mt.sheaf = float(a[5])
	if a.size() >= 8:
		var sat: Vector3 = a[6]
		mt.standing_at = sat if sat.y > -500.0 else Vector3.INF
		mt.standing_r = float(a[7])
	if no2 is Soldier:
		no2.mortar_team = mt


func _apply_contacts(ids: PackedInt32Array) -> void :

	var now: = SimClock.s()
	var keep: = {}
	for eid in ids:
		var e = ng.obj(eid)
		if not (e is Soldier) or e.dead or e.retired:
			continue
		var k: int = e.get_instance_id()
		var c = _contacts.get(k)
		if c == null:
			c = SoldierBrain.Contact.new()
			c.enemy = e
			c.first_seen = now
		c.visible = true
		c.actionable = true
		c.last_seen = now
		c.last_pos = e.global_position
		keep[k] = c


	_contacts.clear()
	_contacts.merge(keep)


func _apply_economy(d: Dictionary) -> void :
	var fl: = int(d["fl"])
	game.winner = int(d["winner"])
	game.win_reason = String(d["reason"])
	game._round_t = float(d["round_t"])
	game.match_over = (fl & 1) != 0


	_set_paused((fl & 2) != 0 and not game.match_over)

	if (fl & 4) != 0 and game.sandbox != null and not game.sandbox.fighting():
		game.sandbox.start_remote()

	if d.has("survival") and game.get("survival") != null:
		game.survival.net_state(d["survival"])
	var net = game.supply
	if net == null or not d.has("supply"):
		return
	var sup: PackedFloat32Array = d["supply"]
	for i in mini(sup.size(), net.supply.size()):
		if not is_equal_approx(net.supply[i], sup[i]):
			net.supply[i] = sup[i]
			net.supply_changed.emit(i, sup[i])

	var fsup: Array = d.get("fsupply", [])
	for i in mini(fsup.size(), net.supply.size()):
		var fp: PackedFloat32Array = fsup[i]
		if fp.is_empty():
			net.fsupply.erase(i)
			continue
		var arr: Array = []
		for v in fp:
			arr.append(float(v))
		net.fsupply[i] = arr
	var had: = int(d["had"])
	for team in 8:
		if had & (1 << team):
			net._had_base[team] = true
	var towns: Array = d["towns"]
	var n: = mini(towns.size(), net.towns.size())
	for i in n:
		var tw = net.towns[i]
		var a: Array = towns[i]
		var was: int = tw.holder
		tw.holder = int(a[0])
		tw.capture_team = int(a[1])
		tw.capture_t = float(a[2])
		var eyes: = int(a[3])
		var seen: = {}
		for team in 8:
			if eyes & (1 << team):
				seen[team] = true
		tw.seen = seen
		tw.present = a[4]
		if tw.holder != was and tw.holder >= 0:
			_town_news(net, tw, was)
		net._refresh_town_label(tw)
	if n > 0:
		net._sync_flags()

	if d.has("strikes"):
		var st: Dictionary = d["strikes"]
		for team in st:
			net.strikes[int(team)] = int(st[team])
		for team in net.strikes.keys():
			if not st.has(team) and not st.has(int(team)):
				net.strikes[team] = 0

	if d.has("nukes"):
		var nk: Dictionary = d["nukes"]
		for team in nk:
			net.nukes[int(team)] = int(nk[team])
		for team in net.nukes.keys():
			if not nk.has(team) and not nk.has(int(team)):
				net.nukes[team] = 0

	if d.has("manpower"):
		var mp: PackedFloat32Array = d["manpower"]
		for i in mini(mp.size(), net.manpower.size()):
			if not is_equal_approx(net.manpower[i], mp[i]):
				net.manpower[i] = mp[i]
				net.manpower_changed.emit(i, mp[i])

		var fmen: Array = d.get("fmen", [])
		for i in mini(fmen.size(), net.manpower.size()):
			var fp: PackedFloat32Array = fmen[i]
			if fp.is_empty():
				net.fmen.erase(i)
				continue
			var arr: Array = []
			for v in fp:
				arr.append(float(v))
			net.fmen[i] = arr
	if d.has("points") and net.points != null:
		net.points.apply(d["points"])






func _delivery_news(ev: Array) -> void :
	var net = game.supply
	if net == null:
		return
	_dlv_typed += 1
	var at: Vector3 = ev[2]
	var total: = int(round(float(ev[4])))
	var base_n: = int(round(float(ev[3])))
	var rows: Array = [["+%d" % base_n, "SUPPLY", DeliveryTally.COL_SUPPLY]]
	if total > base_n:
		rows.append(["+%d" % (total - base_n), net.town_word(), DeliveryTally.COL_TOWN])
	var crates: = float(ev[5])
	if crates < 0.0:



		var f = _structure({"k": "fob", "i": int(ev[1]), "at": at})
		crates = float(maxi(int(floor(float(ev[6]) + 0.001)) - int(f.crates()), 0))\
		if f is Fob else 0.0
	var n: = int(round(crates))
	if n > 0:
		rows.append(["+%d" % n, "AMMO", DeliveryTally.COL_AMMO])
	net.announce(at, rows)




func _town_news(net, tw, was: int) -> void :
	var word: String = net.town_word()
	var pct: = roundi(maxf(RtsSettings.i().town_bonus, 0.0) * 100.0)
	var mine: int = game.player_team

	if net.has_method(&"town_step"):
		var held: = int(net.towns_held(mine))
		pct = roundi(float(net.town_step(held if int(tw.holder) == mine else held + 1)) * 100.0)



	if net.has_method(&"towns_posted") and (net.towns_posted() or net.town_posted(int(tw.index))):
		mine = -99
	if tw.holder == mine:
		net.announce(tw.at, [["+%d%%" % pct, "%s TAKEN" % word, Color(0.35, 0.92, 0.4)]])
	elif was == mine:
		net.announce(tw.at, [["-%d%%" % pct, "%s LOST" % word, Color(1.0, 0.34, 0.26)]])
	net.town_taken.emit(tw.index, tw.holder, was)





func _prune() -> void :




	var full: bool = not lean_walk or _prune_owed or _walk_tick % WALK_NET == 0
	if full:
		_prune_owed = false
		_prune_squads()
	var before: = _stubs.size()
	for i in range(_stubs.size() - 1, -1, -1):
		var br = _stubs[i]
		if not _live_stub(br):
			_stubs.remove_at(i)
			continue
		var tgt = br._target
		if tgt == null:
			continue
		if is_instance_valid(tgt) and not tgt.dead:
			br._target_pos = tgt.global_position
		else:
			br._target = null
			br._target_conf = 0.0
	if not full and _stubs.size() != before:
		_prune_squads()



func _prune_squads() -> void :
	for id in _squads:
		var sq = _squads[id]
		if sq == null or not is_instance_valid(sq):
			continue
		var keep: Array = []
		for m in sq.members:
			if _live_stub(m):
				keep.append(m)
		if keep.size() != sq.members.size():
			sq.members = keep
		if sq.leader != null and not _live_stub(sq.leader):
			sq.leader = null


func _set_paused(on: bool) -> void :
	if on == _paused:
		return
	_paused = on
	if on and _pause_layer == null:
		_pause_layer = CanvasLayer.new()
		_pause_layer.layer = 46
		ng.add_child(_pause_layer)
		var l: = Label.new()
		l.text = "PAUSED BY THE HOST"
		l.add_theme_font_size_override("font_size", 28)
		l.add_theme_color_override("font_color", Color(0.83, 0.68, 0.36))
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		l.set_anchors_preset(Control.PRESET_CENTER)
		l.grow_horizontal = Control.GROW_DIRECTION_BOTH
		l.grow_vertical = Control.GROW_DIRECTION_BOTH
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pause_layer.add_child(l)
	if _pause_layer != null and is_instance_valid(_pause_layer):
		_pause_layer.visible = on












var _carry_stage: = 0
var _carry_id: = -1
var _carry_t: = 0
var _carry_to: = Vector2.INF


func _test_carry_tick(now: int) -> void :
	var c = game.campaign
	var cl = game.command
	if c == null or c.onemap == null or cl == null or c.map == null or _carry_stage >= 5 or _carry_stage == 3:
		return
	if _carry_stage == 0:

		var other_test: int = int(_test_map_order[0]) if not _test_map_order.is_empty() else -1
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and int(s.team) == game.player_team\
			and int(s.force) == game.player_force and int(s.get_meta(&"campaign_unit", -1)) >= 0\
			and int(s.get_meta(&"campaign_unit", -1)) != other_test:
				_carry_id = int(s.get_meta(&"campaign_unit", -1))
				break
		if _carry_id < 0:
			if _carry_t == 0:
				_carry_t = now
			elif now - _carry_t > 30000 and _carry_t > 0:
				var own: = 0
				var marked: = 0
				var forces: = {}
				for s2 in game.soldiers:
					if is_instance_valid(s2) and not s2.dead and int(s2.team) == game.player_team:
						own += 1
						forces[int(s2.force)] = int(forces.get(int(s2.force), 0)) + 1
						if int(s2.get_meta(&"campaign_unit", -1)) >= 0:
							marked += 1
				print("[nettest] FAIL  the joiner's map pick carried into its hand: no unit of its own to pick in 30 s (own men %d, marked %d, my force %d, by force %s)"
					%[own, marked, game.player_force, str(forces)])
				_carry_stage = 3
			return
		cl.selected_men.clear()
		cl.selected_vehicles.clear()
		c.map._set_sel([_carry_id])
		c._sel_carry.cross(c, false)
		_carry_stage = 1
		_carry_t = now
		return
	if _carry_stage == 1:
		var held: = 0
		for m in cl.selected_men:
			if is_instance_valid(m) and m.body != null and int(m.body.get_meta(&"campaign_unit", -1)) == _carry_id:
				held += 1
		if held > 0 or now - _carry_t > 4000:
			print("[nettest] %s  the joiner's map pick carried into its hand (`CampaignSelCarry`): unit %d, %d of its men held in %d ms"
				%["PASS" if held > 0 else "FAIL", _carry_id, held, now - _carry_t])
			c._sel_carry.cross(c, true)
			_carry_stage = 2
		return
	if _carry_stage == 2:
		var pick: Array = c.map._sel
		print("[nettest] %s  the joiner's hand carried out onto its map: the pick %s, want [%d]"
			%["PASS" if pick.size() == 1 and int(pick[0]) == _carry_id else "FAIL", str(pick), _carry_id])


		_carry_to = Vector2.INF
		for su in c.snap.get("units", []):
			if int(su.id) == _carry_id:
				var from: Vector2 = c.shown_pos(su)
				var foe_dir: Vector2 = (c.front.depots[1 - c.player_side] - from).normalized() if c.front != null else Vector2.RIGHT
				_carry_to = from + foe_dir * 120.0

		if _carry_to == Vector2.INF and c.front != null:
			for s3 in game.soldiers:
				if is_instance_valid(s3) and not s3.dead and int(s3.get_meta(&"campaign_unit", -1)) == _carry_id:
					var from3: Vector2 = c.front.front_of(c.live, s3.global_position)
					_carry_to = from3 + (c.front.depots[1 - c.player_side] - from3).normalized() * 120.0
					break
		if _carry_to != Vector2.INF:
			c.map._set_sel([_carry_id])
			var ev: = InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_RIGHT
			ev.pressed = true
			ev.position = c.map.to_screen(_carry_to)
			c.map._on_marks_input(ev)
		_carry_stage = 4
		_carry_t = now
		return
	if _carry_stage == 4:
		var got: = Vector2.INF
		for su in c.snap.get("units", []):
			if int(su.id) == _carry_id and su.has("goal"):
				got = su.goal
		var ok: bool = got != Vector2.INF and _carry_to != Vector2.INF and got.distance_to(_carry_to) < 30.0
		if ok or now - _carry_t > 6000:
			print("[nettest] %s  the joiner's right-click on its map taken by the host: unit %d's goal %s, the click %s (%d ms)"
				%["PASS" if ok else "FAIL", _carry_id, str(got.round()) if got != Vector2.INF else "none", str(_carry_to.round()), now - _carry_t])
			_carry_stage = 5


func _test_child_tick() -> void :
	if not Net.is_client() or Net.session == null or Net.session.stage != Net.Stage.LIVE:
		return
	var now: = Time.get_ticks_msec()
	if _live_at < 0:
		_live_at = now


	if not _test_sb_sent and UserArgs.args.has("--nettest-auto=byhand") and game.sandbox != null\
	and not game.sandbox.fighting():
		for s in game.soldiers:
			if is_instance_valid(s) and s.team == game.player_team and not s.dead:
				var rifle: = {}
				for c in AutoBattle.cards(Game.faction_of(game.player_team)):
					if int(c.tool) == CommandLayer.Tool.RIFLEMAN:
						rifle = c
				_test_sb_sent = SandboxNet.send(game, SandboxNet.DROP, 
					SandboxNet.drop_args(rifle, s.global_position + Vector3(12.0, 0.0, 6.0), 3, 0.0))
				print("[nettest] joiner: three of its own riflemen asked for on the deployment (%s)" % _test_sb_sent)

				if not _test_sb_preset and not SandboxSquadCards.card_of(game.player_team, "rifles").is_empty():
					_test_sb_preset = SandboxNet.send(game, SandboxNet.PRESET, 
						["rifles", s.global_position + Vector3(-14.0, 0.0, 8.0)])
					print("[nettest] joiner: a RIFLE SQUAD of its own asked for on the deployment (%s)" % _test_sb_preset)
				break


	if CampaignUnit.forces_of(game.player_team) > 1\
	and (game.command == null or game.command.my_squads().is_empty()):
		_live_at = now
		return
	var since: = now - _live_at
	if _test_ids.is_empty() and since > 6000:
		_test_order()

	if NetBrushTest.on:
		NetBrushTest.client_tick(game, since)



	if not _test_lines_done and since > 3000 and UserArgs.args.has("--nettest-lines"):
		_test_lines_done = true
		_test_lines()
	if not _test_netlines_done and since > 6000 and UserArgs.args.has("--nettest-netlines"):
		_test_netlines_done = true
		_test_netlines()
	if _test_bunker.is_empty() and since > 10000 and now >= _test_bunker_retry\
	and _test_bunker_retry >= 0 and UserArgs.args.has("--nettest-bunker"):
		_test_bunker_retry = -1
		_test_place_bunker()

	if UserArgs.args.has("--nettest-carry") and since > 20000:
		_test_carry_tick(now)

	if _test_map_order.is_empty() and since > 16000 and game.campaign != null\
	and game.campaign.onemap != null and not game.campaign.snap.is_empty():
		_test_map_order_send()
	if _test_step == 0 and since > 7000:
		_test_step = 1
		_test_foreign()
	elif _test_step == 1 and since > 8000:
		_test_step = 2
		_test_purchase()
	elif _test_step == 2 and since > 14000 and test_forfeit:
		_test_step = 3
		_test_forfeit()
	elif _test_step == 2 and since > 14000 and test_end_battle:
		_test_step = 3
		_test_end_battle()

	if _test_step >= 2 and not _test_cancelled and since > 9500:
		_test_cancelled = true
		_test_take_back()


	if _test_cancelled and not _test_squad_again and since > 11000 and SQUAD_CARDS.rts_on(game)\
	and SQUAD_CARDS.is_card(_test_buy_t):
		_test_squad_again = true
		var cls = game.command
		if cls != null and not cls.spectating and cls._buy_unit(_test_buy_t, false):
			print("[nettest] child: a second %s bought once the cancel's men were back" % CommandLayer.TOOL_NAME[_test_buy_t])

	if _test_cancelled and not _test_nested and since > 11000:
		_test_nested = true
		_test_place_nest()


	if UserArgs.args.has("--nettest-pit"):
		if _test_pit_step == 0 and since > 12500:
			_test_pit_step = 1
			_test_place_pit()
		elif _test_pit_step == 1:
			_test_renet_pit()


	if UserArgs.args.has("--nettest-nestlip"):
		if int(_test_nl[0]) == 0 and since > 18000:
			_test_nl[0] = 1
			_test_lip_off()
		elif int(_test_nl[0]) == 1 and since > 24000:
			_test_nl[0] = 2
			_test_lip_back()

	if not _test_struck and since > 9000:
		_test_struck = _test_strike(since)


	if _mask_step == 0 and since > 16000:
		_mask_step = 1
		_test_mask_hold()
	elif _mask_step == 1:
		_test_mask_watch()


	if not _test_bt_done and since > 4000 and UserArgs.args.has("--nettest-bridgetank"):
		_test_bridge_tank()

	if _free_step < 2 and UserArgs.args.has("--nettest-free"):
		_test_free(since)
	if _take_step < 3 and _take_why == "" and UserArgs.args.has("--nettest-take"):
		_test_take(since)

	if _roof_step < 3 and _roof_why == "" and UserArgs.args.has("--nettest-rooftake"):
		_test_rooftake(since)


	if not _hf_done and since > 4500:
		_test_hull_face(since)

	if not _wb_done and since > 9500 and UserArgs.args.has("--nettest-wayback"):
		_test_way_back(since)
	if _wb_until > 0:
		_wb_watch()
	var back: = 0
	for sid in _test_ids:
		var br: = _stub_of(int(sid))
		if br != null and br.has_order() and br.order_at.distance_to(_test_at) < 20.0:
			back += 1
	_test_rt = maxi(_test_rt, back)




	if _st_step == 0 and not _test_ids.is_empty() and since > 10000:
		_st_step = 1
		_test_stance(false)
	elif _st_step == 1 and since > 12000:
		_st_step = 2
		_test_stance(true)



	if _sq_step == 0 and not _test_ids.is_empty() and since > 13000:
		_sq_step = 1
		_test_squad(false)
	elif _sq_step == 1 and since > 14500:
		_sq_step = 2
		_test_squad(true)




	elif _sq_step == 2 and since > 21000:
		_sq_step = 3
		_test_squad_join()


	elif _sq_step == 3 and since > 23000:
		_sq_step = 4
		_test_squad_alone()


	elif _sq_step == 4 and since > 36000:
		_sq_step = 5
		_test_standing()


	elif _sq_step == 5 and since > 40000:
		_sq_step = 6
		_test_standing_area()


	elif _sq_step == 6 and since > 43000:
		_sq_step = 7
		_test_ammo_orders()



	if SoldierBrain.orders_on and not _test_ids.is_empty():
		if _ord_step == 0 and since > 25000:
			_ord_step = 1
			_test_orders(1)
		elif _ord_step == 1 and since > 29000:
			_ord_step = 2
			_test_orders(2)
		elif _ord_step == 2 and since > 33000:
			_ord_step = 3
			_test_orders(3)
		if _ord_step >= 1:
			var att: = 0
			var sec: = 0
			var wp: = 0
			for sid in _test_ids:
				var br: = _stub_of(int(sid))
				if br == null:
					continue
				if br.order_kind == SoldierBrain.OrderKind.ATTACK and br.order_goal != Vector3.INF\
				and Vector2(br.order_goal.x - _ord_at.x, br.order_goal.z - _ord_at.z).length() < 40.0:
					att += 1
				if br.order_kind == SoldierBrain.OrderKind.SECURE and br.secure_at != Vector3.INF:
					sec += 1
				if not br.waypoints.is_empty() or (br.squad != null and is_instance_valid(br.squad)
						and not br.squad.waypoints.is_empty()):
					wp += 1
			_ord_seen[0] = maxi(int(_ord_seen[0]), att)
			_ord_seen[1] = maxi(int(_ord_seen[1]), sec)
			_ord_seen[2] = maxi(int(_ord_seen[2]), wp)
	if _sq_step >= 3 and _sq_join_id != 0:
		var jb: = _stub_of(_sq_join_id)
		if jb != null and jb.squad != null and is_instance_valid(jb.squad) and jb.squad.formed:
			_sq_join[1] = true
			var jl = jb.squad.leader
			if jl != null and is_instance_valid(jl) and jl.body != null and jl != jb:
				var lp: Vector3 = jl.body.global_position
				if (jb.has_order() and Vector2(jb.order_at.x - lp.x, jb.order_at.z - lp.z).length()\
				<= SQUAD_DRILL.JOIN_REACH + 1.0) or CommandLayer.squad_end_of(jb) != Vector3.INF:
					_sq_join[2] = true
				if not bool(_sq_join[2]) and Engine.get_process_frames() % 120 == 0:
					print("[nettest] child: the man given to the squad: order %s %s, %.1f m from its leader %s, its line %s, the squad %s"
						%[jb.has_order(), jb.order_at.snapped(Vector3.ONE * 0.1) if jb.has_order() else Vector3.INF, 
							Vector2(jb.order_at.x - lp.x, jb.order_at.z - lp.z).length() if jb.has_order() else -1.0, 
							jl.body.name, CommandLayer.squad_end_of(jb) != Vector3.INF, 
							"firm" if jb.squad.drill != null and jb.squad.drill.firm else "not firm"])
	if _sq_step >= 1:
		for sq in _joiner_squads():
			_sq_seen[0] = maxi(int(_sq_seen[0]), sq.callsign)
			_sq_seen[1] = maxi(int(_sq_seen[1]), sq.members.size())
			_sq_seen[2] = maxi(int(_sq_seen[2]), sq.hulls.size())
			if sq.drill != null and sq.drill.net_marching:
				_sq_seen[3] = true


				var ends: = 0
				for m in sq.members:
					if is_instance_valid(m) and CommandLayer.squad_end_of(m) != Vector3.INF:
						ends += 1
				_sq_seen[4] = maxi(int(_sq_seen[4]), ends)
	if _sq_step >= 5 and _stand_asked > 0:
		for sq in _joiner_squads():
			if now >= sq.standing_until and sq.standing == STANDING.Kind.ATTACK:
				_stand_seen[0] = true
			var att: = 0
			for m in sq.members:
				if is_instance_valid(m) and m.order_kind == SoldierBrain.OrderKind.ATTACK\
				and m.order_goal != Vector3.INF and Vector2(m.order_goal.x - _stand_at.x, 
						m.order_goal.z - _stand_at.z).length() < 40.0:
					att += 1
			_stand_seen[1] = maxi(int(_stand_seen[1]), att)
	if _sq_step >= 6 and _area_asked > 0:
		for sq in _joiner_squads():
			var sec: = 0
			for m in sq.members:
				if is_instance_valid(m) and m.order_kind == SoldierBrain.OrderKind.SECURE\
				and m.secure_at != Vector3.INF and Vector2(m.secure_at.x - _area_at.x, 
							m.secure_at.z - _area_at.z).length() < 5.0:
					sec += 1
					if absf(m.secure_r - AREA_R) < 0.6:
						_area_seen[1] = true
			_area_seen[0] = maxi(int(_area_seen[0]), sec)
	if _st_step == 2:
		var d: = 0
		var sp: = 0
		for sid in _st_spots:
			var br: = _stub_of(int(sid))
			if br == null:
				continue
			if now >= br.stance_until and br.stance == _st_want:
				d += 1
			if br.has_order() and br.order_at.distance_to(_st_spots[sid]) < 0.4:
				sp += 1
		_st_def = maxi(_st_def, d)
		_st_spot = maxi(_st_spot, sp)
		var hid: = 0
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and s.team == _joiner_team() and s.concealed:
				hid += 1
		_st_hid = maxi(_st_hid, hid)




func _test_mask_hold() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.supply == null:
		_mask_why = "nobody commands here"
		_mask_step = 2
		return
	if cl.build_mask == null:
		_mask_why = "--nobuildmask"
		_mask_step = 2
		return
	var t: int = CommandLayer.Tool.FOB
	for f in game.supply.fobs:
		if is_instance_valid(f) and f.team == cl.team and f.built and f.hp > 0.0:
			t = CommandLayer.Tool.BARRACKS
			break
	_mask_keep = [cl.tool, cl.build_mode, cl.net_mouse]
	cl.net_mouse = null
	cl._ring_chose(t)
	_mask_tool = CommandLayer.TOOL_NAME[t]
	_mask_t0 = Time.get_ticks_msec()
	print("[nettest] child: holding a %s for its green, team %d" % [_mask_tool, int(cl.team)])



func _test_mask_watch() -> void :
	var cl = game.command
	var bm: BuildMask = cl.build_mask if cl != null else null
	var late: = Time.get_ticks_msec() - _mask_t0 > 8000
	if bm == null or not (bm.settled() or late):
		return
	if bm.settled():
		_mask_res = bm.judge(600, 4242)
		print("[nettest] child: its green under a %s: %d spots asked, %s" % [_mask_tool, 
			bm.asked, str(_mask_res)])
	else:
		_mask_why = "the green never settled in 8 s"
	cl.tool = _mask_keep[0]
	cl.build_mode = _mask_keep[1]
	cl.net_mouse = _mask_keep[2]
	_mask_step = 2


func _test_order() -> void :
	var cl = game.command

	if cl == null or cl.spectating:
		return
	for sq in cl.my_squads():
		var men: Array = []
		for m in sq.alive():
			if m.body.carrier == null:
				men.append(m)
		if men.size() < 2:
			continue
		var c: Vector3 = sq.centre()
		var toward: = Vector3( - c.x, 0.0, - c.z)
		if toward.length() < 1.0:
			toward = Vector3.FORWARD
		var at: = c + toward.normalized() * 14.0
		at.y = 0.0
		cl.selected_men = men
		cl.selected_vehicles = []
		cl.squad_held = false
		cl._order_men_to(at)
		for m in men:
			_test_ids.append(ng.id_of(m.body))
		_test_at = at
		print("[nettest] child: sent %d men of %s (team %d) to (%d, %d) through the command layer"
			%[men.size(), sq.name, int(sq.team), roundi(at.x), roundi(at.z)])
		return







func _test_squad(order: bool) -> void :
	var cl = game.command
	if cl == null or cl.spectating or not CommandLayer.squads_on:
		return
	var men: Array = []
	for sid in _test_ids:
		var br: = _stub_of(int(sid))
		if br != null and not br.body.dead and not br.body.downed:
			men.append(br)
	if men.size() < 2:
		return
	cl.selected_men = men
	cl.selected_vehicles = []
	cl.squad_held = false
	if not order:

		if men.size() >= 3:
			men.pop_back()
			cl.selected_men = men
		_sq_asked = men.size()
		cl.create_squad()
		print("[nettest] child: CREATE SQUAD with %d men through the command layer" % men.size())
		return
	cl._order_men_to(_test_at + Vector3(-12.0, 0.0, 9.0))
	print("[nettest] child: the squad's move, %d squads held" % cl.held_squads().size())





func _test_squad_alone() -> void :
	var cl = game.command
	if cl == null or cl.spectating or not CommandLayer.squads_on or CommandLayer.old_pick:
		return
	var sqs: Array = _joiner_squads()
	if sqs.is_empty():
		return
	var sq: Squad = sqs[0]
	var one: SoldierBrain = null
	for m in sq.alive():
		if m != sq.leader and m.body != null and m.body.carrier == null and not m.body.below:
			one = m
			break
	if one == null:
		return
	cl.select_units([one], [], false)
	_sq_alone_asked = 1
	cl._order_men_to(one.body.global_position + Vector3(14.0, 0.0, -10.0))
	print("[nettest] child: one man of squad %d held alone and sent, %d squads held" % [
		sq.callsign, cl.held_squads().size()])









func _test_standing() -> void :
	var cl = game.command
	if cl == null or cl.spectating or not CommandLayer.squads_on or CommandLayer.old_pick\
	or not STANDING.on:
		return
	var sqs: Array = _joiner_squads()
	if sqs.is_empty():
		return
	var sq: Squad = sqs[0]
	cl.select_squad(sq, false, false)
	if cl.held_squads().is_empty():
		return
	_stand_asked = 1
	_stand_at = _test_at + Vector3(10.0, 0.0, 12.0)
	cl.set_standing(sq, STANDING.Kind.ATTACK)
	cl._order_men_to(_stand_at)
	print("[nettest] child: squad %d's chip stepped to ATTACK MOVE and a plain move given with it held (%d squads held)"
		%[sq.callsign, cl.held_squads().size()])







func _test_standing_area() -> void :
	var cl = game.command
	if cl == null or cl.spectating or not CommandLayer.squads_on or CommandLayer.old_pick\
	or not STANDING.on:
		return
	var sqs: Array = _joiner_squads()
	if sqs.is_empty():
		return
	var sq: Squad = sqs[0]
	cl.select_squad(sq, false, false)
	if cl.held_squads().is_empty():
		return
	_area_asked = 1
	_area_at = _test_at + Vector3(-8.0, 0.0, 14.0)
	cl.set_standing(sq, STANDING.Kind.SECURE)
	cl._secure_r = AREA_R
	cl._standing_dragged = true
	cl._order_men_to(_area_at)
	cl._standing_dragged = false
	print("[nettest] child: squad %d's chip on SECURE AREA, a %.0f m circle sized as by a drag, the plain move given"
		%[sq.callsign, AREA_R])




func _note_alone(alone: Dictionary, at) -> void :
	if not (at is Vector3):
		return
	var stayed: = {}
	for m in alone:
		if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad):
			continue
		var sq: Squad = m.squad
		_sq_alone[0] += 1
		if m.has_order() and m.order_at.distance_to(at) < 20.0 and sq.away(m):
			_sq_alone[1] += 1
		if not (sq.cmd == Squad.Cmd.MOVE and sq.cmd_at.distance_to(at) < 20.0):
			stayed[sq] = true
	_sq_alone[2] = maxi(int(_sq_alone[2]), stayed.size())




func _test_squad_join() -> void :
	var cl = game.command
	if cl == null or cl.spectating or not CommandLayer.squads_on:
		return
	var sqs: Array = _joiner_squads()
	if sqs.is_empty():
		return
	var sq: Squad = sqs[0]


	for s2 in sqs:
		if s2.alive().size() < SQUAD_BOOK.MECH_SQUAD.cap(s2):
			sq = s2
			break
	for s in cl.my_squads():
		if s.formed or s.medical:
			continue
		for m in s.alive():
			if m.body == null or m.body.carrier != null or m.body.downed or m.body.below:
				continue


			if _free_who != null and m.body == _free_who:
				continue

			if int(_test_nl[1]) != 0 and ng.id_of(m.body) == int(_test_nl[1]):
				continue
			cl.selected_men = [m]
			cl.selected_vehicles = []
			cl.squad_held = false
			_sq_join_id = ng.id_of(m.body)
			_sq_join[0] = 1


			if CommandLayer.CONTROL_GROUPS.active() and CommandLayer.UNIT_MARKS.on:
				cl._hold_squad(sq, false)
				cl.selected_men.append(m)
				cl.create_squad()
				print("[nettest] child: CREATE SQUAD with squad %d held whole and one more man, through the command layer"\
				%sq.callsign)
				return
			cl.assign_group(sq.callsign)
			print("[nettest] child: Ctrl+%d with one more man held, through the command layer"\
			%sq.callsign)
			return





func _test_free(since: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	if _free_step == 0:


		if since < 15000:
			return
		var pr = null
		for m in cl.my_prisoners():
			pr = m
			break
		if pr == null:
			if since > 32000:
				_free_step = 2
				_free_why = "no man of its side with his hands up reached the joiner"
			return
		var at: Vector3 = pr.body.global_position



		var cand: Array = []
		var squad_men: Array = []
		for m in cl.my_men():
			if m.body == null or m.body.carrier != null or m.body.below or m.body.downed:
				continue
			if m.squad != null and m.squad.formed:
				squad_men.append(m)
			else:
				cand.append(m)
		if cand.is_empty():
			cand = squad_men
		if cand.is_empty():
			_free_step = 2
			_free_why = "no man of its own on his feet to send"
			return
		cand.sort_custom( func(a, b) -> bool:
			return a.body.global_position.distance_squared_to(at)\
			< b.body.global_position.distance_squared_to(at))
		cl.selected_men = cand.slice(0, 3)
		cl.selected_vehicles = []
		cl.squad_held = false
		_free_pr = pr.body
		_free_who = cand[0].body
		var sent: bool = cl._free_click(pr)
		_free_step = 1
		print("[nettest] child: right-clicked a man of ours with his hands up, %d held, the nearest %.0f m off: %s"
			%[cl.selected_men.size(), Vector2(_free_who.global_position.x - at.x, 
				_free_who.global_position.z - at.z).length(), "sent" if sent else "refused"])
		return
	if not is_instance_valid(_free_pr) or not is_instance_valid(_free_who) or _free_pr.dead\
	or _free_pr.downed:
		_free_step = 2
		_free_why = "the prisoner or the man sent was lost"
		return
	var d: = Vector2(_free_who.global_position.x - _free_pr.global_position.x, 
		_free_who.global_position.z - _free_pr.global_position.z).length()
	if _free_pr.surrendered:
		_free_min = minf(_free_min, d)
		return
	_free_gap = d
	_free_step = 2
	print("[nettest] child: our man's hands are down, %.1f m from the man sent" % d)






func _test_take(since: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	if _take_step == 0:
		if since < 20000:
			return
		var pr: Soldier = null
		for s in game.soldiers:
			if is_instance_valid(s) and s.team != cl.team and Surrender.takeable(s):
				pr = s
				break
		if pr == null:
			if since > 50000:
				_take_why = "no man of the enemy's left standing with his hands up reached the joiner"
			return
		var at: Vector3 = pr.global_position
		var cand: Array = []
		for m in cl.my_men():
			if m.body == null or m.body.carrier != null or m.body.below or m.body.downed\
			or m.body.surrendered:
				continue
			cand.append(m)
		if cand.is_empty():
			_take_why = "no man of its own on his feet to send"
			return
		cand.sort_custom( func(a, b) -> bool:
			return a.body.global_position.distance_squared_to(at)\
			< b.body.global_position.distance_squared_to(at))
		cl.selected_men = cand.slice(0, 3)
		cl.selected_vehicles = []
		cl.squad_held = false
		_take_pr = pr
		_take_t = since
		var sent: bool = cl._take_click(pr)
		_take_step = 1
		print("[nettest] child: right-clicked the enemy's man with his hands up, %d held, the nearest %.0f m off: %s"
			%[cl.selected_men.size(), Vector2(cand[0].body.global_position.x - at.x, 
				cand[0].body.global_position.z - at.z).length(), "sent" if sent else "refused"])
		return
	if _take_pr == null or not is_instance_valid(_take_pr) or _take_pr.dead or _take_pr.downed:
		_take_why = "the prisoner was lost"
		return
	if _take_step == 1:
		var cap = _take_pr.captor
		if cap == null or not is_instance_valid(cap) or cap.team != cl.team or cap.brain == null:
			if since - _take_t > 40000:
				_take_why = "nobody of ours took him in 40 s after the click"
			return

		var back: Vector3 = cap.global_position - _take_pr.global_position
		back.y = 0.0
		back = back.normalized() if back.length_squared() > 0.01 else Vector3.RIGHT
		cl.selected_men = [cap.brain]
		cl.selected_vehicles = []
		cl.squad_held = false
		cl._order_men_to(cap.global_position + back * 25.0)
		_take_step = 2
		_take_t = since
		print("[nettest] child: our man took him; sent 25 m off through the layer")
		return
	if _take_step == 2:
		var cap2 = _take_pr.captor
		if _take_pr.surrendered and (cap2 == null or not is_instance_valid(cap2)) and not _take_pr.cuffed:
			_take_step = 3
			print("[nettest] child: the escort stopped, the prisoner stands with his hands up")
			return
		if since - _take_t > 15000:
			_take_why = "the escort did not stop in 15 s after the order (captor %s, cuffed %s)" % [
				"set" if cap2 != null and is_instance_valid(cap2) else "none", _take_pr.cuffed]








func _test_rooftake(since: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	if _roof_step == 0:
		if since < 16000:
			return
		var men: Array = []
		for m in cl.my_men():
			if m.body == null or m.body.carrier != null or m.body.below or m.body.downed\
			or m.body.surrendered:
				continue
			men.append(m)
		if men.size() < 8:
			if since > 60000:
				_roof_why = "fewer than eight of its men on their feet (%d)" % men.size()
			return
		var mid: = Vector3.ZERO
		for m in men:
			mid += m.body.global_position
		mid /= float(men.size())
		var blk = null
		var best: = INF
		for b in (game.arena.blocks if game.arena != null else []):
			if not is_instance_valid(b) or b.building == null or b.building.fallen or b.storeys < 3:
				continue
			var d: float = b.building.centre.distance_to(mid)
			if d < best:
				best = d
				blk = b
		if blk == null:
			_roof_why = "no standing block of three storeys or more on this map"
			return
		men.sort_custom( func(x, y) -> bool:
			return x.body.global_position.distance_squared_to(blk.building.centre)\
			< y.body.global_position.distance_squared_to(blk.building.centre))
		_roof_blk = blk
		_roof_ids = []
		for m in men.slice(0, 8):
			_roof_ids.append(ng.id_of(m.body))
		cl.selected_vehicles = []
		cl.squad_held = false
		cl.selected_men = men.slice(0, 4)
		BlockView.look(blk, 2)
		var sent3: bool = cl._garrison_click(blk.building)
		BlockView.look(blk, BlockView.NONE)
		cl.selected_men = men.slice(4, 8)
		var sent_r: bool = cl._garrison_click(blk.building)
		_roof_step = 1
		_roof_t = since
		print("[nettest] child: a block %.0f m off right-clicked, storey 3 picked with four held: %s; none picked with four more: %s"
			%[best, "sent" if sent3 else "refused", "sent" if sent_r else "refused"])
		return
	if _roof_blk == null or not is_instance_valid(_roof_blk):
		_roof_why = "the block was lost"
		return
	var L = _roof_blk.layout
	var on3: = 0
	var on_r: = 0
	for i in _roof_ids.size():
		var br: = _stub_of(int(_roof_ids[i]))
		if br == null or not br.has_order() or _roof_blk.storey_of(br.order_at) < 0:
			continue
		var k: int = L.storey_of_y(br.order_at.y)
		if i < 4 and k == 2:
			on3 += 1
		elif i >= 4 and k >= _roof_blk.storeys:
			on_r += 1
	_roof_seen = "%d of 4 on storey 3, %d of 4 on the roof" % [on3, on_r]
	if on3 == 4 and on_r == 4:
		_roof_step = 3
		print("[nettest] child: the host took them: %s" % _roof_seen)
	elif since - _roof_t > 15000:
		_roof_why = "15 s after the clicks: %s" % _roof_seen


func _test_stance(order: bool) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var men: Array = []
	for sid in _test_ids:
		var br: = _stub_of(int(sid))
		if br != null and not br.body.dead and not br.body.downed:
			men.append(br)
	if men.is_empty():
		return
	cl.selected_men = men
	cl.selected_vehicles = []
	cl.squad_held = false
	if not order:

		_st_want = SoldierBrain.Stance.AMBUSH\
		if cl.stance_rows().has(SoldierBrain.Stance.AMBUSH) else SoldierBrain.Stance.DEFEND
		cl._set_stance(_st_want)
		print("[nettest] child: %s on %d men through the command layer" % [
			StanceMenu.WORDS[_st_want], men.size()])
		return
	var at: Vector3 = _test_at + Vector3(8.0, 0.0, 6.0)


	if _st_want == SoldierBrain.Stance.AMBUSH and game.cover != null:
		var best: = INF
		for c: CoverPoint in game.cover.near(at, 30.0):
			if not c.is_valid() or c.carrier != null or TunnelNet.under_deck(c.position):
				continue
			var d: = c.position.distance_to(at)
			if d < best:
				best = d
				at = c.position
	for e in cl._men_plan(at, men):
		_st_spots[ng.id_of(e[0].body)] = e[1].position if e[1] != null else e[2]
	cl._order_men_to(at)
	print("[nettest] child: the %s order for %d men, sent as the plan" % [
		StanceMenu.WORDS[_st_want], _st_spots.size()])







func _test_orders(stage: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var men: Array = []
	for sid in _test_ids:
		var br: = _stub_of(int(sid))
		if br != null and not br.body.dead and not br.body.downed:
			men.append(br)
	if men.is_empty():
		return
	cl.selected_men = men
	cl.selected_vehicles = []
	match stage:
		1:
			_ord_asked = men.size()
			_ord_at = _test_at + Vector3(-12.0, 0.0, 9.0)
			cl._order_chose(SoldierBrain.Stance.ATTACK_MOVE)
			cl._commit_attack(_ord_at)
			print("[nettest] child: ATTACK MOVE for %d men through the ORDERS menu" % men.size())
		2:
			_ord_sec_at = _test_at + Vector3(6.0, 0.0, -8.0)
			cl._order_chose(SoldierBrain.Stance.DEFEND)
			cl._commit_secure(_ord_sec_at, 14.0, null)
			print("[nettest] child: SECURE AREA for %d men through the ORDERS menu" % men.size())
		3:
			cl.net_mouse = [_test_at + Vector3(14.0, 0.0, 0.0), Vector2i.ZERO]
			cl._queue_click()
			cl.net_mouse = [_test_at + Vector3(14.0, 0.0, 14.0), Vector2i.ZERO]
			cl._queue_click()
			cl.net_mouse = null
			print("[nettest] child: two MOVE waypoints for %d men" % men.size())




func forget_filled(m: Soldier) -> void :
	_filled.erase(ng.id_of(m))


func _note_orders(fn: String, team: int) -> void :
	var att: = 0
	var sec: = 0
	var wp: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != team or not (s.brain is SoldierBrain):
			continue
		var br: SoldierBrain = s.brain
		if br.field_order != null and br.order_kind == SoldierBrain.OrderKind.ATTACK:
			att += 1
		if br.field_order != null and br.order_kind == SoldierBrain.OrderKind.SECURE:
			sec += 1
		if not br.waypoints.is_empty() or (br.squad != null and is_instance_valid(br.squad)
				and not br.squad.waypoints.is_empty()):
			wp += 1
	match fn:
		"_order_attack":
			_ord_host[0] = maxi(int(_ord_host[0]), att)
		"_order_secure":
			_ord_host[1] = maxi(int(_ord_host[1]), sec)
		"_queue_move":
			_ord_host[2] = maxi(int(_ord_host[2]), wp)









func _test_strike(since: = 0) -> bool:
	var cl = game.command
	if cl == null or cl.spectating:
		return true
	if not cl.free_strikes:

		if not strike_stage:
			return true
		if cl.strikes_ready() <= 0:
			if since > 40000:
				print("[nettest] child: no air strike in stock 40 s in (--nettest-strike)")
				return true
			return false
		_test_strike_any(cl)
		return true
	if not cl.toggle_airstrike():
		print("[nettest] child: no air strike to call (--noairstrike)")
		return true





	var up: Vector3 = game.view_up()
	var side: = Vector3( - up.z, 0.0, up.x)
	var mid: = Vector3.ZERO
	var reach: = 0.0
	if game.arena != null and game.arena.spawns.size() > 1:
		mid = (game.arena.spawns[0] + game.arena.spawns[1]) * 0.5
		for sp: Vector3 in game.arena.spawns:
			reach = maxf(reach, absf((sp - mid).dot(side)))
	var off: = 100.0
	if game.arena != null:
		off = minf(reach + 70.0, float(game.arena.half) - 30.0)
	var at: = Vector3(mid.x, 0.0, mid.z) + side * off
	var from: = at - up * 80.0
	var to: = at + up * 80.0



	if STRIKE_CLICKS.on:
		to = from + (side * 0.8 - up * 0.6) * 160.0
		for p: Vector3 in [from, to]:
			cl.net_mouse = [p, Vector2i.ZERO]
			for down: bool in [true, false]:
				var e: = InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = down
				cl._strike_input(e)
			cl.net_mouse = null
		print("[nettest] child: two clicks for an air strike through the command layer, the first bombs at (%d, %d), toward (%d, %d)%s"
			%[roundi(from.x), roundi(from.z), roundi(to.x), roundi(to.z), "" if not cl.airstrike_active() else "  (STILL IN HAND)"])
		return true
	cl._commit_airstrike(from, to)
	print("[nettest] child: called an air strike through the command layer, (%d, %d) up the screen to (%d, %d)"
		%[roundi(from.x), roundi(from.z), roundi(to.x), roundi(to.z)])
	return true






func _test_strike_any(cl) -> void :
	var my: = int(game.player_team)
	var home: Vector3 = game._home(my)
	var best: Soldier = null
	var best_d: = INF
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != my or s.dead or s.downed or s.surrendered:
			continue
		var d: float = (s as Node3D).global_position.distance_to(home)
		if d < best_d:
			best_d = d
			best = s
	if best == null:
		print("[nettest] child: no man of ours to call an air strike beside (--nettest-strike)")
		return
	var from: = Vector3(best.global_position.x + 6.0, 0.0, best.global_position.z)
	var inward: Vector3 = game._inward(my)
	var across: = Vector3( - inward.z, 0.0, inward.x)
	var to: = from + (across * 0.8 + inward * 0.6) * 160.0
	var seen: bool = cl.strike_point_ok(from)
	if not cl.toggle_airstrike():
		print("[nettest] child: no air strike to call (--noairstrike)")
		return
	for p: Vector3 in [from, to]:
		cl.net_mouse = [p, Vector2i.ZERO]
		for down: bool in [true, false]:
			var e: = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			cl._strike_input(e)
		cl.net_mouse = null
	print("[nettest] child: two clicks for side %d's air strike, the first bombs at (%d, %d) %s on this screen, toward (%d, %d)%s"
		%[my, roundi(from.x), roundi(from.z), "seen" if seen else "NOT SEEN", roundi(to.x), roundi(to.z), 
			"" if not cl.airstrike_active() else "  (STILL IN HAND)"])






func _test_bridge_tank() -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var v: Vehicle = null
	for h in game.vehicles:
		if is_instance_valid(h) and not h.dead and h.team == int(cl.team)\
		and h.bridger != null and h.bridger.has_bridge():
			v = h
	if v == null:
		return
	_test_bt_done = true
	var s: = BridgeLayer.site_near(game, v.global_position, v.global_position, INF)
	if not bool(s.get("ok", false)):
		_test_bt_said = "no site: " + String(s.get("why", "?"))
		print("[nettest] child: the bridge tank has no site (%s)" % _test_bt_said)
		return
	var at: Vector3 = s.at
	cl.selected_men = []
	cl.selected_vehicles = [v]
	cl.net_mouse = [at, Vector2i(-9999, -9999)]
	cl._tick_bridge_ghost(0.033)
	cl._tick_bridge_ghost(0.033)
	_test_bt_said = "%s%s" % ["GREEN " if bool(cl._bg_ok) and cl._bg != null and cl._bg.visible
		else "NO GHOST ", String(cl._bg_words)]
	cl.net_mouse = null
	cl._order_vehicles_to(at)
	print("[nettest] child: its bridge tank held over the river at (%.0f,%.0f): the ghost said %s; right-clicked"
		%[at.x, at.z, _test_bt_said])





func _test_lines() -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		print("[nettest] joiner: nobody commands here -- no lines drawn")
		return
	var w_ok: bool = FIELD_LINES.stage_line(game, cl, CommandLayer.Tool.WIRE, 12.0)
	var t_ok: bool = FIELD_LINES.stage_line(game, cl, CommandLayer.Tool.TANKTRAP, 20.0)


	var d_ok: bool = DefenceBrush.stage(game, cl, 34.0)
	print("[nettest] joiner: drew a wire line %s, a trap line %s and a defence line %s for side %d"
		%["yes" if w_ok else "NO", "yes" if t_ok else "NO", "yes" if d_ok else "NO", int(cl.team)])






func _test_netlines() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.trench == null:
		print("[nettest] joiner: nobody commands here -- no net drawn")
		return
	var tr = game.trench
	for id in tr.strokes:
		var st = tr.strokes[id]
		if int(st.team) != int(cl.team) or st.kind != FrontWorks.Kind.FIRE\
		or st.dug_count() < st.spans.size():
			continue
		var netted: = false
		for lid in tr.lines:
			var L = tr.lines[lid]
			if L.job == TrenchNet.JOB_NET and int(L.meta.get("ri", -1)) == int(st.ri):
				netted = true
		if netted:
			continue
		NET_LINE.draw_with(cl, NET_LINE.stroke_raw(st, 0.15, 0.85))
		print("[nettest] joiner: drew a net along its side's trench %d for side %d" % [int(id), int(cl.team)])
		return
	print("[nettest] joiner: no un-netted dug trench of side %d to draw a net over" % int(cl.team))






func _test_place_bunker() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.trench == null:
		_test_bunker_why = "nobody commands here"
		return
	if not cl.tool_available(CommandLayer.Tool.BUNKER):
		_test_bunker_why = "no BUNKER card"
		return
	var tr = game.trench
	var team: = int(cl.team)
	var whys: = {}
	var strokes: = 0
	for id in tr.strokes:
		var st = tr.strokes[id]
		if int(st.team) != team or st.kind != FrontWorks.Kind.FIRE or st.dug_count() < st.spans.size():
			continue
		strokes += 1
		var total: float = st.arc[st.arc.size() - 1]
		var d: = 1.0
		while d < total - 1.0:
			var q: = TrenchBrush.point_at(st.line, st.arc, d, 0.0)
			var at: = Vector3(q.x, 0.0, q.y)
			d += 0.5
			var clear: = true
			for b in game.bunkers:
				if is_instance_valid(b) and (b.centre as Vector3).distance_to(at) < 9.0:
					clear = false
			if not clear:
				whys["NEAR THE HOST'S"] = int(whys.get("NEAR THE HOST'S", 0)) + 1
				continue
			var f: Dictionary = BUNKER_SCRIPT.fit(game, at, team)
			if not bool(f.ok):
				whys[String(f.why)] = int(whys.get(String(f.why), 0)) + 1
				continue
			var keep: = [cl.tool, cl.build_mode, cl._brush_flip, cl._erasing, cl._dragging]
			cl.tool = CommandLayer.Tool.BUNKER
			cl.build_mode = true
			cl._brush_flip = false
			cl._erasing = false
			cl.net_mouse = [at, tr.cell_of(at)]



			var face: Vector3 = - (f.front as Vector3)
			cl._pit_press = at
			cl._pit_face = face
			cl._commit()
			cl.net_mouse = null
			cl.tool = keep[0]
			cl.build_mode = keep[1]
			cl._brush_flip = keep[2]
			cl._erasing = keep[3]
			cl._dragging = keep[4]
			_test_bunker = [at.x, at.z, face.x, face.z]
			print("[nettest] joiner: put a bunker over its side's trench at (%.1f, %.1f) through its layer, team %d, dragged to face (%.2f, %.2f)" % [at.x, at.z, team, face.x, face.z])
			return
	_test_bunker_why = "no dug trench of side %d takes one yet (%d dug lines: %s)" % [team, strokes, str(whys)]
	if Time.get_ticks_msec() - _live_at < 30000:


		_test_bunker_retry = Time.get_ticks_msec() + 2000








func _test_hull_face(since: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		_hf_done = true
		_hf_why = "nobody commands here"
		return
	if not CommandLayer.hull_face_on:
		_hf_done = true
		_hf_why = "--nohullface"
		return
	var hulls: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == int(cl.team) and v.can_face():


			if NetHowitzer.orders_stage and v.launcher is HowitzerLauncher:
				continue


			var at_pit: = false
			for t in game.pits:
				if is_instance_valid(t) and t.team == v.team\
				and t.carve.grow(30.0).has_point(Vector2(v.global_position.x, v.global_position.z)):
					at_pit = true
			if at_pit:
				continue
			hulls.append(v)
			if hulls.size() >= 3:
				break
	if hulls.is_empty():
		if since > 20000:
			_hf_done = true
			_hf_why = "the joiner's side has no hull that turns on its tracks"
		return
	_hf_done = true
	var c: = Vector3.ZERO
	for v in hulls:
		c += v.global_position
	c /= float(hulls.size())
	var toward: = Vector3( - c.x, 0.0, - c.z)
	toward = toward.normalized() if toward.length() > 1.0 else Vector3.FORWARD
	var at: = c + toward * 30.0
	at.y = 0.0
	var face: = toward.rotated(Vector3.UP, 0.6)
	cl.selected_men = []
	cl.selected_vehicles = hulls
	cl.squad_held = false
	_hf_held = hulls.size()
	if not cl._defend_press_on(at):

		print("[nettest] child: the press at (%.0f,%.0f) did not take its %d hulls"
			%[at.x, at.z, _hf_held])
		return
	cl._defend_face = face
	cl._update_hull_ghosts()
	_hf_ghosts = (cl._hull_ghost_plan as Array).size()
	cl._defend_release()
	print("[nettest] child: %d hulls held, pressed at (%.0f,%.0f) and dragged round: %d ghosts; let go"
		%[_hf_held, at.x, at.z, _hf_ghosts])




func _test_way_back(since: int) -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		_wb_done = true
		_wb_why = "skip:nobody commands here"
		return
	if not WAY_BACK.on:
		_wb_done = true
		_wb_why = "skip:--nowayback"
		return


	var hulls: Array = []
	var lead_nose: = Vector3.ZERO
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != int(cl.team) or v.heli != null or not v.can_face():
			continue
		var nose: Vector3 = - (v as Node3D).global_transform.basis.z
		nose.y = 0.0
		if nose.length_squared() < 0.01:
			continue
		nose = nose.normalized()
		if hulls.is_empty():
			lead_nose = nose
		elif lead_nose.dot(nose) < 0.7:
			continue
		hulls.append(v)
		if hulls.size() >= 3:
			break
	if hulls.is_empty():

		if since > 20000:
			_wb_done = true
			_wb_why = "skip:the joiner's side has no hull that backs"
			print("[nettest] child: no hull of its side to back")
		return
	_wb_done = true

	var c: Vector3 = (hulls[0] as Node3D).global_position
	var across: = Vector3( - lead_nose.z, 0.0, lead_nose.x)
	var pts: = PackedVector3Array()
	for k in 6:
		pts.append(Vector3(c.x, 0.0, c.z) - lead_nose * (float(k) * 5.0) + across * (sin(float(k) / 5.0 * PI) * 3.0))
	cl.selected_men = []
	cl.selected_vehicles = hulls
	cl.squad_held = false
	cl.order_way_back(pts, 0)
	print("[nettest] child: %d hulls held, a way back drawn behind them and let go" % hulls.size())
	_wb_hulls = hulls.duplicate()
	_wb_last = []
	_wb_back = []
	_wb_any = []
	for v in hulls:
		_wb_last.append((v as Node3D).global_position)
		_wb_back.append(0.0)
		_wb_any.append(0.0)

	_wb_until = Time.get_ticks_msec() + 20000




func _wb_watch() -> void :
	for i in _wb_hulls.size():
		var v = _wb_hulls[i]
		if not is_instance_valid(v):
			continue
		var p: Vector3 = (v as Node3D).global_position
		var step: Vector3 = p - (_wb_last[i] as Vector3)
		step.y = 0.0
		_wb_last[i] = p
		var nose: Vector3 = - (v as Node3D).global_transform.basis.z
		nose.y = 0.0
		_wb_any[i] = float(_wb_any[i]) + step.length()
		if step.length_squared() > 1e-06 and nose.length_squared() > 1e-06 and step.dot(nose) < 0.0:
			_wb_back[i] = float(_wb_back[i]) + step.length()
	if Time.get_ticks_msec() < _wb_until:
		return
	_wb_until = 0
	_wb_seen = 0
	var said: = PackedStringArray()
	for i in _wb_back.size():
		said.append("%.1f of %.1f" % [float(_wb_back[i]), float(_wb_any[i])])
		if float(_wb_back[i]) >= WB_SEEN_M:
			_wb_seen += 1
	_wb_said = ", ".join(said)
	print("[nettest] child: its hulls seen backing on its own screen: %d of %d (m tail first of m moved: %s)"
		%[_wb_seen, _wb_hulls.size(), _wb_said])




func _wb_host_watch() -> void :
	for e in _wb_host:

		if not is_instance_valid(e[0]) or Time.get_ticks_msec() > int(e[4]):
			continue
		var p: Vector3 = (e[0] as Node3D).global_position
		var step: Vector3 = p - (e[2] as Vector3)
		step.y = 0.0
		e[2] = p
		var nose: Vector3 = - (e[0] as Node3D).global_transform.basis.z
		nose.y = 0.0
		if step.length_squared() > 1e-06 and step.dot(nose) < 0.0:
			e[3] = float(e[3]) + step.length()




func _test_foreign() -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var theirs: Array = []
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired or s.dead or s.team < 0\
		or s.team == int(cl.team):
			continue
		if s.brain is SoldierBrain and _live_stub(s.brain):
			theirs.append(s.brain)
			if theirs.size() >= 2:
				break
	if theirs.is_empty():
		_test_foreign_why = "the joiner draws nobody of another side yet"
		return
	var keep: Array = cl.selected_men
	var at: Vector3 = (theirs[0].body as Soldier).global_position + Vector3(8.0, 0.0, 8.0)
	at.y = 0.0
	cl.selected_men = theirs
	if send_order(cl, "_order_men_to", [at, Vector3.ZERO]):
		_test_foreign_seq = _seq - 1
	cl.selected_men = keep
	print("[nettest] child: an order naming %d men of team %d, sent as team %d's"
		%[theirs.size(), int(theirs[0].body.team), int(cl.team)])









static var test_forfeit: = UserArgs.args.has("--nettest-forfeit")
var _test_forfeit_sent: = false






static var test_end_battle: = UserArgs.args.has("--nettest-endbattle")
var _test_sb_sent: = false

var _test_sb_preset: = false
var _test_end_sent: = false


func _test_end_battle() -> void :
	if not game.can_end_battle():
		print("[nettest] child: may not end the battle here (versus %s, sandbox %s)" % [
			str(game.cfg.versus), str(game.sandbox != null)])
		return
	game.end_battle()
	_test_end_sent = true
	print("[nettest] child: END BATTLE sent through the pause menu's path, team %d" % game.player_team)


func _test_forfeit() -> void :
	if not game.can_forfeit():
		print("[nettest] child: may not forfeit here (versus %s)" % str(game.cfg.versus))
		return
	game.forfeit_match()
	_test_forfeit_sent = true
	print("[nettest] child: FORFEIT sent through the pause menu's path, team %d" % game.player_team)




func _test_map_order_send() -> void :
	var c = game.campaign
	var side: int = c.player_side
	var force: int = int(game.get("player_force")) if game.get("player_force") != null else 0
	for u in c.snap.get("units", []):
		if int(u.side) != side or int(u.get("force", 0)) != force or not bool(u.get("live", false)):
			continue
		if String(u.get("who", "")).ends_with("hulls"):
			continue
		var p: Vector2 = u.pos
		var at: = p + Vector2(0.0, -150.0 if side == 0 else 150.0)
		var why: String = c.order_all([int(u.id)], at, false)
		_test_map_order = [int(u.id), at.x, at.y]
		print("[nettest] joiner: map order to %s (unit %d) 150 m on: %s" % [String(u.label), int(u.id), 
			"sent" if why == "" else why])




		var rf: = {}
		for f in c.snap.get("fobs", []):
			if int(f.get("side", -1)) == side and (rf.is_empty() or int(f.get("kind", 0)) != CampaignLogistics.Kind.MAIN):
				rf = f
		if not rf.is_empty():
			_test_rally_fob = int(rf.id)
			var wr: String = c.set_rally_at(rf.pos, true)
			print("[nettest] joiner: RALLY POINT on FOB %d, asked by its place: %s" % [_test_rally_fob, "sent" if wr == "" else wr])


		var nc = game.net_game.campaign_part if game.net_game != null else null
		if nc != null:
			var pick: String = nc._cheapest_def(side)
			if pick != "":
				c.submit("train", {"def": pick})
				print("[nettest] joiner: TRAIN %s sent" % pick)
		return



func _test_purchase() -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		return
	if game.supply == null:
		_test_buy_why = "no economy in this mode"
		return
	var first: = ""



	var order: Array = CommandLayer.UNIT_TOOLS.duplicate()



	var squads: bool = SQUAD_CARDS.rts_on(game)
	if squads:

		order.push_front(SQUAD_CARDS.tool_of(SQUAD_CARDS.ATGM_CARD) if UserArgs.args.has("--nettest-squadcard=atgm")
			else (SQUAD_CARDS.tool_of(SQUAD_CARDS.SUPPORT_CARD) if UserArgs.args.has("--nettest-squadcard=support")
			else CommandLayer.Tool.SQ_RIFLES))
	var evac: = CommandLayer.Tool.MEDEVAC
	if cl.tool_available(evac) and cl.tool_locked(evac) == ""\
	and cl.budget() >= int(ceil(cl.price_of(evac))):
		order.push_front(evac)
	for t in order:
		if not cl.tool_available(t):
			continue

		if t == CommandLayer.Tool.TRUCK:
			continue
		var why: String = cl.tool_locked(t)
		if why == "" and cl.budget() < int(ceil(cl.price_of(t))):
			why = "CAN'T AFFORD"
		if why != "":
			if first == "":
				first = "%s: %s" % [CommandLayer.TOOL_NAME[t], why]
			continue
		if cl._buy_unit(t, false):
			_test_buy_tool = CommandLayer.TOOL_NAME[t]
			_test_buy_t = t
			print("[nettest] child: bought a %s through the command layer, team %d, %d supply"
				%[_test_buy_tool, int(cl.team), cl.budget()])
			return




	var spot: = _test_base_spot(cl)
	var site_tool: int = CommandLayer.Tool.FOB


	if spot == Vector3.INF:
		spot = _test_shed_spot(cl)
		site_tool = CommandLayer.Tool.BARRACKS
	if spot == Vector3.INF:
		_test_buy_why = "no unit to train (%s) and no ground for a base" % first
		return
	var keep: = [cl.tool, cl.build_mode, cl.net_mouse, (cl.selected_men as Array).duplicate(), 
		(cl.selected_vehicles as Array).duplicate(), cl.squad_held]


	cl._ring_chose(site_tool)
	cl.net_mouse = [spot, Vector2i(-9999, -9999)]
	cl._commit()
	cl.tool = keep[0]
	cl.build_mode = keep[1]
	cl.net_mouse = keep[2]
	cl.selected_men = keep[3]
	cl.selected_vehicles = keep[4]
	cl.squad_held = keep[5]
	_test_buy_tool = "%s at (%d, %d)" % [CommandLayer.TOOL_NAME[site_tool], roundi(spot.x), roundi(spot.z)]
	_test_site_at = spot
	print("[nettest] child: sited a %s through the command layer, team %d, %d supply"
		%[_test_buy_tool, int(cl.team), cl.budget()])






func _test_take_back() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.supply == null:
		_test_cancel_why = "no economy in this mode"
	elif _test_buy_t >= 0:
		if cl.cancel_unit(_test_buy_t):
			_test_cancel_what = "%s off the book" % CommandLayer.TOOL_NAME[_test_buy_t]
		else:
			_test_cancel_why = "the order did not go"
	elif _test_site_at != Vector3.INF:
		var site: Node3D = null
		for f in game.supply.fobs:
			if is_instance_valid(f) and f.team == cl.team and not f.built\
			and f.global_position.distance_to(_test_site_at) < 12.0:
				site = f
		for f in game.supply.facilities:
			if is_instance_valid(f) and f.team == cl.team and not f.built\
			and f.global_position.distance_to(_test_site_at) < 12.0:
				site = f
		if site == null:
			_test_cancel_why = "the base site never reached this screen"
		elif cl.cancel_site(site) >= 0:
			_test_cancel_what = "the %s site called off" % ("FORWARD BASE" if site is Fob else "BARRACKS")
		else:
			_test_cancel_why = "the order did not go"
	else:
		_test_cancel_why = "nothing was bought (%s)" % _test_buy_why
	print("[nettest] child: cancel -- %s" % (_test_cancel_what if _test_cancel_what != ""
		else _test_cancel_why))






func _test_place_nest() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.trench == null:
		_test_nest_why = "nobody commands in this match"
		return
	if not MgNest.aim_on():
		_test_nest_why = "--nonestaim"
		return
	var c: = Vector3.ZERO
	var k: = 0
	for m in cl.my_men():
		c += m.body.global_position
		k += 1
	if k == 0:
		_test_nest_why = "no men of this side"
		return
	c /= float(k)
	var dir: = Vector3( - c.x, 0.0, - c.z).normalized() if Vector2(c.x, c.z).length() > 1.0\
	else Vector3.FORWARD



	if _test_lip(cl, c):
		return
	var cell: = TrenchNet.NONE
	for r in [20.0, 28.0, 36.0, 14.0]:
		for j in 12:
			var p: Vector3 = c + dir.rotated(Vector3.UP, float(j) * 0.4
				* (1.0 if j % 2 == 0 else -1.0)) * float(r)
			var q: Vector2i = game.trench.cell_of(p)
			if game.trench.can_place_nest(q):
				cell = q
				break
		if cell != TrenchNet.NONE:
			break
	if cell == TrenchNet.NONE:
		_test_nest_why = "no ground ahead takes a gun"
		return
	var face: = dir.rotated(Vector3.UP, 0.6)
	var keep: = [cl.tool, cl.build_mode, cl._from, cl._dragging, cl._nest_face]
	cl.tool = CommandLayer.Tool.HMG
	cl.build_mode = true
	cl._from = cell
	cl._dragging = true
	cl._erasing = false
	cl._nest_face = face
	cl._commit()
	cl.tool = keep[0]
	cl.build_mode = keep[1]
	cl._from = keep[2]
	cl._dragging = keep[3]
	cl._nest_face = keep[4]
	_test_nest = [cell.x, cell.y, atan2(face.x, face.z)]
	print("[nettest] child: placed a machine gun on (%d, %d) aimed %.2f rad through the command layer, team %d"
		%[cell.x, cell.y, atan2(face.x, face.z), int(cl.team)])






func _test_place_pit() -> void :
	var cl = game.command
	if cl == null or cl.spectating or game.trench == null:
		_test_pit_why = "nobody commands in this match"
		return
	if TankPit.old:
		_test_pit_why = "--oldpit"
		return
	var c: = Vector3.ZERO
	var k: = 0
	for m in cl.my_men():
		c += m.body.global_position
		k += 1
	if k == 0:
		_test_pit_why = "no men of this side"
		return
	c /= float(k)
	var team: = int(cl.team)
	for r in [44.0, 56.0, 68.0, 32.0]:
		for j in 16:
			var a: = float(j) * TAU / 16.0
			var at: Vector3 = c + Vector3(sin(a), 0.0, cos(a)) * float(r)
			at.y = 0.0
			var y0: float = TankPit._yaw_for(game, at, team)
			var y1: float = TankPit.snap_yaw(y0 + PI * 0.5)
			if TankPit.placement_error(game, at, team, y1) != "":
				continue
			var face: = Vector3(sin(y1), 0.0, cos(y1))
			var keep: = [cl.tool, cl.build_mode, cl._pit_press, cl._pit_face, cl._dragging, 
				cl._erasing]
			cl.tool = CommandLayer.Tool.TANKPIT
			cl.build_mode = true
			cl._pit_press = at
			cl._pit_face = face
			cl._erasing = false
			var ghost: float = cl._pit_yaw()
			cl._commit()
			cl.tool = keep[0]
			cl.build_mode = keep[1]
			cl._pit_press = keep[2]
			cl._pit_face = keep[3]
			cl._dragging = keep[4]
			cl._erasing = keep[5]
			_test_pit = [at.x, at.z, ghost, y0, false, TankPit.mbt_for(team, game)]
			print("[nettest] child: placed a tank pit at (%.1f, %.1f) dragged to face %.0f deg (unturned %.0f) through the command layer, team %d"
				%[at.x, at.z, rad_to_deg(ghost), rad_to_deg(y0), team])
			return
	_test_pit_why = "no ground near its men takes a pit turned off its facing"




func _test_renet_pit() -> void :
	if _test_pit.size() < 6 or bool(_test_pit[4]):
		return
	var cl = game.command
	if cl == null:
		return
	var at: = Vector3(float(_test_pit[0]), 0.0, float(_test_pit[1]))
	for p in game.pits:
		if not is_instance_valid(p) or p.team != int(cl.team) or not p.built\
		or not p.needs_net() or p.global_position.distance_to(at) > 1.0:
			continue
		var keep = cl.tool
		cl.tool = CommandLayer.Tool.NETTING
		var sent: bool = cl._renet_click(p.bay_centre())
		cl.tool = keep
		_test_pit[4] = sent
		_test_pit_step = 2
		print("[nettest] child: its pit's net torn (%s): NETTING clicked on it through the command layer, %s"
			%[str(p.net_torn), "sent" if sent else "NOT SENT"])
		return









func _test_lip_off() -> void :
	var cl = game.command
	if cl == null or cl.spectating:
		_test_nl[4] = "nobody commands in this match"
		return
	for nn in game.nests:
		if not is_instance_valid(nn) or not nn.lip or nn.team != cl.team:
			continue
		for s2 in game.soldiers:
			if is_instance_valid(s2) and s2.on_gun == nn and s2.gun_act == 2:
				var br: = _stub_of(ng.id_of(s2))
				if br == null:
					continue
				cl.selected_men = [br]
				cl.selected_vehicles = []
				cl.squad_held = false
				_test_nl[1] = ng.id_of(s2)
				_test_nl[2] = cl._guns_off()
				print("[nettest] child: GET OFF THE GUN for %s on the gun on a trench's edge: %s"
					%[s2.name, "sent" if _test_nl[2] else "NOT sent"])
				return
	_test_nl[4] = "no man of this side on a gun on a trench's edge"




func _test_lip_back() -> void :
	var cl = game.command
	var br: = _stub_of(int(_test_nl[1]))
	if cl == null or br == null:
		_test_nl[4] = "the man sent off the gun is gone"
		return
	var best = null
	var best_d: = INF
	for nn in game.nests:
		if is_instance_valid(nn) and nn.lip and nn.team == cl.team:
			var d: float = nn.global_position.distance_to(br.body.global_position)
			if d < best_d:
				best_d = d
				best = nn
	if best == null:
		_test_nl[4] = "no gun on a trench's edge"
		return
	cl.selected_men = [br]
	cl.selected_vehicles = []
	cl.squad_held = false
	_test_nl[3] = cl._nest_click(best)
	print("[nettest] child: %s held, the gun on the trench's edge %.1f m off right-clicked: %s"
		%[br.body.name, best_d, "sent" if _test_nl[3] else "NOT sent"])


func _test_lip(cl, c: Vector3) -> bool:
	var tr = game.trench
	if tr == null or tr.runs == null or not MgNest.lip_on:
		return false



	var site: = {}
	var runs = tr.runs
	var front: = TrenchBrush.enemy_front(game.arena, maxi(int(cl.team), 0))
	var n: int = runs._st_pos.size()
	var best_d: = 120.0
	for i in range(0, n, maxi(1, n / 600)):
		var m: Vector2 = runs._st_nrm[i]
		if m.dot(front) < 0.6:
			continue
		var sp: Vector2 = runs._st_pos[i]
		var dd: = Vector2(c.x, c.z).distance_to(sp)
		if dd >= best_d:
			continue
		var s2: Dictionary = tr.nest_lip(Vector3(sp.x + m.x, 0.0, sp.y + m.y), int(cl.team))
		if bool(s2.get("ok", false)):
			site = s2
			best_d = dd
	if site.is_empty():
		return false
	var out: Vector3 = site.out
	var face: = out.rotated(Vector3.UP, 0.3)
	var keep: = [cl.tool, cl.build_mode, cl._from, cl._dragging, cl._nest_face, cl._nest_site]
	cl.tool = CommandLayer.Tool.HMG
	cl.build_mode = true
	cl._from = site.cell
	cl._dragging = true
	cl._erasing = false
	cl._nest_face = face
	cl._nest_site = site
	cl._commit()
	cl.tool = keep[0]
	cl.build_mode = keep[1]
	cl._from = keep[2]
	cl._dragging = keep[3]
	cl._nest_face = keep[4]
	cl._nest_site = keep[5]
	var cell: Vector2i = site.cell
	_test_nest = [cell.x, cell.y, atan2(face.x, face.z), 1]
	print("[nettest] child: placed a machine gun on a trench's edge (%d, %d) aimed %.2f rad through the command layer, team %d"
		%[cell.x, cell.y, atan2(face.x, face.z), int(cl.team)])
	return true




func _test_base_spot(cl) -> Vector3:
	var net = game.supply
	var team: int = cl.team
	if team >= net.gates.size() or net.gates[team] == Vector3.INF:
		return Vector3.INF
	var gate: Vector3 = net.gates[team]
	var keep: int = cl.tool
	cl.tool = CommandLayer.Tool.FOB
	var found: = Vector3.INF
	for r in [36.0, 48.0, 60.0, 76.0, 96.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = gate + Vector3(cos(a), 0.0, sin(a)) * float(r)
			p.y = 0.0
			if cl._area_error(p) == "":
				found = p
				break
		if found != Vector3.INF:
			break
	cl.tool = keep
	return found



func _test_shed_spot(cl) -> Vector3:
	var keep: int = cl.tool
	cl.tool = CommandLayer.Tool.BARRACKS
	var found: = Vector3.INF
	for f in game.supply.fobs:
		if found != Vector3.INF or not is_instance_valid(f) or f.team != cl.team or not f.built:
			continue
		for r in [20.0, 26.0, 32.0, 38.0]:
			for k in 16:
				var p: Vector3 = f.global_position + Vector3(cos(TAU * float(k) / 16.0), 0.0, 
					sin(TAU * float(k) / 16.0)) * float(r)
				p.y = 0.0
				if found == Vector3.INF and cl._area_error(p) == "":
					found = p
	cl.tool = keep
	return found






func _test_ammo_orders() -> void :
	var cl = game.command
	if cl == null or cl.spectating or not AMMO_ORDERS.on:
		return
	var sqs: Array = _joiner_squads()
	if not sqs.is_empty():
		_ammo_sq = sqs[0]
		cl.set_ammo_orders(_ammo_sq, 1, 1)
	else:

		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and not s.retired and s.cls != null\
			and int(s.team) == _joiner_team():
				_ammo_man = s
				cl.set_ammo_orders(s, 1, 1)
				break
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and int(v.team) == _joiner_team()\
		and v.hull_ammo != null:
			_ammo_hull = v
			cl.set_ammo_orders(v, 0, 0)
			break
	print("[nettest] child: PRESERVE AMMO on a squad (%s), AUTO RE-ARM off on a hull (%s)" % [
		str(_ammo_sq != null), str(_ammo_hull != null)])






func _ammo_orders_seen() -> Array:
	var sid: = -1
	var save: = false
	var men: = 0
	if _ammo_sq != null and is_instance_valid(_ammo_sq):
		sid = ng.id_of(_ammo_sq)
		save = bool(_ammo_sq.ammo_save)
		for m in _ammo_sq.alive():
			if m.body != null and bool(m.body.ammo_save):
				men += 1
	var hid: = -1
	var auto: = true
	if _ammo_hull != null and is_instance_valid(_ammo_hull) and _ammo_hull.hull_ammo != null:
		hid = ng.id_of(_ammo_hull)
		auto = bool(_ammo_hull.hull_ammo.auto)
	var mid: = -1
	var msave: = false
	if _ammo_man != null and is_instance_valid(_ammo_man):
		mid = ng.id_of(_ammo_man)
		msave = bool(_ammo_man.ammo_save)
	return [sid, save, men, hid, auto, mid, msave]


func _hull_stores() -> Array:
	var out: Array = []
	var cl = game.command
	if cl == null:
		return out
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and int(v.team) == int(cl.team)\
		and v.hull_ammo != null:
			var sw: Dictionary = HullReadout.stores(v)
			out.append([ng.id_of(v), int(sw.get("shells", 0)), int(sw.get("belts", 0))])
	return out






func _ammo_bands() -> Array:
	var cl = game.command
	if cl == null:
		return []
	var counts: Array = [0, 0, 0, 0, 0]
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or int(s.team) != int(cl.team)\
		or s.cls == null:
			continue
		var b: int = AMMO_READOUT.band_for(s)
		if b >= 0:
			counts[clampi(b, 0, 4)] += 1
	return counts





func _ammo_bands_host(team: int) -> Array:
	var derived: Array = [0, 0, 0, 0, 0]
	var shown: Array = [0, 0, 0, 0, 0]
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or int(s.team) != team or s.cls == null:
			continue
		derived[clampi(AMMO_READOUT.band_of(AMMO_READOUT.load_of(s)), 0, 4)] += 1
		var b: int = AMMO_READOUT.band_for(s)
		if b >= 0:
			shown[clampi(b, 0, 4)] += 1
	return [derived, shown]




func test_watch(r: Dictionary) -> void :
	var mo: Array = r.get("cmd_map_order", [])
	var c = game.campaign
	if mo.size() < 3 or c == null or c.war == null or _test_mo_gone >= 0.0:
		return
	var u: CampaignUnit = c.war.unit(int(mo[0]))
	if u == null:
		_test_mo_gone = c.war.clock
		return
	var field: = 0
	for b in c._men_of.get(u.id, []):
		if is_instance_valid(b) and not b.dead:
			field += 1
	var sq = c._squad_of.get(u.id)
	if u.goal != Vector2.INF and u.goal.distance_to(Vector2(float(mo[1]), float(mo[2]))) < 30.0:
		_test_mo_seen = true
	var now_s: = "men %d hulls %d live %s goal %s field %d squad %s killed %d" % [
		u.men.size(), u.hulls.size(), str(u.live), str(u.goal.round()) if u.goal != Vector2.INF else "none", 
		field, (str(sq.alive().size()) + " alive") if sq != null and is_instance_valid(sq) else "none", 
		int(c.war.killed[u.side])]

	if UserArgs.args.has("--log") and _test_mo_last.substr(_test_mo_last.find(" ") + 1) != now_s:
		print("[nettest] watch unit %d at t=%.0f: %s" % [u.id, c.war.clock, now_s])
	_test_mo_last = "t=%.0f %s" % [c.war.clock, now_s]


func test_report(r: Dictionary) -> void :
	r["cmd_sent"] = orders_sent
	r["cmd_bt"] = _test_bt_said

	r["cmd_wb"] = [_wb_hulls.size(), _wb_seen, _wb_why if _wb_why != "" else ("" if _wb_seen >= 0
		else ("still watching" if _wb_done else "the joiner never got to it")), _wb_said, _wb_back.duplicate()]
	r["cmd_hf"] = [_hf_held, _hf_ghosts, _hf_why if _hf_done else "the joiner never got to it"]
	r["cmd_acks"] = acks


	var fmen: = 0
	var fmine: = 0
	var fcl = game.command
	if CampaignUnit.forces_of(game.player_team) > 1:
		for s in game.soldiers:
			if not is_instance_valid(s) or s.retired or s.dead or int(s.team) != game.player_team:
				continue
			if int(s.force) == game.player_force:
				fmen += 1
				if fcl != null and fcl._mine(s):
					fmine += 1
	r["cmd_force_men"] = fmen
	r["cmd_force_mine"] = fmine


	var pmen: = 0
	var pmine: = 0
	if CampaignUnit.forces_of(game.player_team) > 1:
		for s in game.soldiers:
			if not is_instance_valid(s) or s.retired or s.dead or int(s.team) != game.player_team:
				continue
			if int(s.force) != game.player_force:
				pmen += 1
				if fcl != null and fcl._mine(s):
					pmine += 1
	r["cmd_partner_men"] = pmen
	r["cmd_partner_mine"] = pmine
	r["cmd_player_force"] = int(game.get("player_force")) if game.get("player_force") != null else 0
	if game.supply != null:
		r["cmd_fsupply"] = (game.supply.purses_of(game.player_team) as Array).duplicate()
		r["cmd_my_purse"] = game.supply.balance(game.player_team, 
			int(fcl.force) if fcl != null and is_instance_valid(fcl) else -1)
	if game.campaign != null and game.campaign.get("snap") != null:
		var eco_s: Array = (game.campaign.snap as Dictionary).get("economy", [])
		var ps: int = clampi(int(game.campaign.player_side), 0, 1)
		if eco_s.size() > ps:
			var fo: Array = (eco_s[ps] as Dictionary).get("forces", [])

			if fo.size() >= 2:
				var fcap: Array = []
				for fe in fo:
					fcap.append(int(fe.get("cap", 0)))
				for fe in fo:
					fcap.append(float(fe.get("held", 0.0)))
				fcap.append(int((eco_s[ps] as Dictionary).get("cap", 0)))
				r["cmd_fcap"] = fcap
	r["cmd_map_order"] = _test_map_order
	r["cmd_rally"] = [_test_rally_fob, game.campaign.player_side if game.campaign != null else -1, 
		int(game.get("player_force")) if game.get("player_force") != null else 0]
	r["cmd_forces"] = CampaignUnit.forces_of(game.player_team)


	var pris: = 0
	var pris_cap: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired or not s.surrendered:
			continue
		pris += 1
		if s.captor != null and is_instance_valid(s.captor):
			pris_cap += 1
	_pris_max = maxi(_pris_max, pris)
	_pris_cap_max = maxi(_pris_cap_max, pris_cap)
	var talk = game.get("interrogation")
	if talk != null:
		for id in talk._live:
			var u: Dictionary = talk._live[id]
			_talk_keys["%d|%.2f" % [id, float(u["since"])]] = true
	r["cmd_pris"] = _pris_max
	r["cmd_pris_cap"] = _pris_cap_max
	r["cmd_free"] = [_free_step, _free_gap, _free_min if _free_min < INF else -1.0, _free_why]
	r["cmd_take"] = [_take_step, _take_why]
	r["cmd_roof"] = [_roof_step, _roof_why, _roof_seen]
	r["cmd_talk"] = _talk_keys.size()
	var sqt = game.get("squad_talk")
	r["cmd_sqtalk"] = sqt.heard if sqt != null else -1
	var rd = game.get("radio")
	r["cmd_barks"] = int(rd.heard_lines) if rd != null and RadioChatter.enabled else -1
	r["cmd_asked"] = _test_ids.size()
	r["cmd_rt"] = _test_rt
	r["cmd_sq"] = [_sq_asked, int(_sq_seen[0]), int(_sq_seen[1]), bool(_sq_seen[3]), 
		int(_sq_seen[4])]
	r["cmd_sqj"] = [int(_sq_join[0]), bool(_sq_join[1]), bool(_sq_join[2])]
	r["cmd_sqa"] = _sq_alone_asked
	r["cmd_stand"] = [_stand_asked, bool(_stand_seen[0]), int(_stand_seen[1])]


	r["cmd_ammo"] = _ammo_bands()
	r["cmd_aord"] = _ammo_orders_seen()
	r["cmd_hstore"] = _hull_stores()
	r["cmd_area"] = [_area_asked, int(_area_seen[0]), bool(_area_seen[1])]
	r["cmd_ord"] = [_ord_asked, int(_ord_seen[0]), int(_ord_seen[1]), int(_ord_seen[2])]
	r["cmd_st_asked"] = _st_spots.size()
	r["cmd_st_def"] = _st_def
	r["cmd_st_spot"] = _st_spot
	r["cmd_st_want"] = _st_want
	r["cmd_st_hid"] = _st_hid
	r["cmd_mask"] = [_mask_tool, int(_mask_res.get("judged", -1)), int(_mask_res.get("wrong", -1)), 
		int(_mask_res.get("slivers", 0)), int(_mask_res.get("green", 0)), _mask_why]
	r["cmd_squads"] = game.squads.size()
	var men: = 0
	var stubs: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired:
			continue
		men += 1
		if s.brain is SoldierBrain:
			stubs += 1



	r["cmd_bodies"] = men
	r["cmd_stubs"] = stubs
	r["cmd_contacts"] = _contacts.size()

	var sb = game.get("sandbox")
	if sb != null and is_instance_valid(sb):
		if not sb.fighting():
			if men > 0 and _sb_held_from < 0:
				_sb_held_from = Time.get_ticks_msec()
			_sb_deploy_men = maxi(_sb_deploy_men, men)
			_sb_yaw.clear()
			for s in game.soldiers:
				if is_instance_valid(s) and s.team == 0 and not s.dead:
					_sb_yaw[String(s.name)] = NetSoldier.yaw_of(s)
		elif _sb_fight_at < 0:
			_sb_fight_at = Time.get_ticks_msec()
		if sb.fighting():
			_sb_fight_bodies = maxi(_sb_fight_bodies, men)
	r["sb_deploy_men"] = _sb_deploy_men
	r["sb_fight_bodies"] = _sb_fight_bodies


	if sb != null and is_instance_valid(sb):
		r["sb_goal"] = SandboxGoals.kind(game.cfg, game.player_team)
		var figs: = 0
		for q in game.squads:
			if is_instance_valid(q) and q.team == game.player_team and q.has_meta(&"unit_figure")\
			and StringName(q.get_meta(&"unit_figure")) == &"rifles":
				figs += 1
		r["sb_preset_fig"] = figs

	var grades: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == 0 and not s.dead and s.record != null:
			grades += s.record.grade
	r["sb_grades"] = grades
	r["sb_held_ms"] = 0 if _sb_held_from < 0 else\
	(_sb_fight_at if _sb_fight_at >= 0 else Time.get_ticks_msec()) - _sb_held_from
	r["sb_fight"] = _sb_fight_at >= 0
	r["sb_yaw"] = _sb_yaw
	r["cmd_over"] = game.match_over
	r["cmd_reason"] = game.win_reason
	r["cmd_winner"] = game.winner
	r["cmd_forfeit_sent"] = _test_forfeit_sent
	r["cmd_end_sent"] = _test_end_sent
	r["cmd_team"] = game.player_team
	r["cmd_foreign_ret"] = _test_foreign_ret
	r["cmd_foreign_why"] = _test_foreign_why
	r["cmd_buy"] = _test_buy_tool
	r["cmd_buy_why"] = _test_buy_why
	r["cmd_cancel"] = _test_cancel_what
	r["cmd_cancel_why"] = _test_cancel_why
	r["cmd_nest"] = _test_nest
	r["cmd_nest_why"] = _test_nest_why
	r["cmd_bunker"] = _test_bunker
	r["cmd_bunker_why"] = _test_bunker_why
	r["cmd_pit"] = _test_pit
	r["cmd_pit_why"] = _test_pit_why
	r["cmd_nl"] = _test_nl



	var side: = 0
	var filled: = 0
	var other: = 0
	var now_ms: = Time.get_ticks_msec()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired or not (s.brain is SoldierBrain):
			continue
		var had: = _filled.has(ng.id_of(s))
		if s.team != game.player_team:
			if had:
				other += 1
			continue
		var born: = int(_stub_born.get(s.brain.get_instance_id(), now_ms))
		if s.dead or now_ms - born < 1000:
			continue
		side += 1
		if had:
			filled += 1
	r["cmd_side"] = side
	r["cmd_filled"] = filled
	r["cmd_other_filled"] = other


	var ct: Array = []
	var own: = 0
	for k in _contacts:
		var c = _contacts[k]
		if c.enemy != null and is_instance_valid(c.enemy):
			ct.append(ng.id_of(c.enemy))
			if c.enemy.team == game.player_team:
				own += 1
	r["cmd_ct"] = ct
	r["cmd_ct_own"] = own
	r["cmd_dlv"] = _dlv_typed
	if game.supply != null:
		r["cmd_supply"] = game.supply.balance(game.player_team)
		var h: Array = []
		for tw in game.supply.towns:
			h.append(int(tw.holder))
		r["cmd_towns"] = h


		r["cmd_men"] = game.supply.men(game.player_team)


		r["cmd_men_max"] = game.supply.men_max(game.player_team)
		r["cmd_tank_men"] = SupplyNet.men_for(Facility.Kind.FACTORY, 
			Vehicle.team_kind(Vehicle.Kind.TANK, game.player_team))
		var ph: Array = []
		var pw: Array = []
		if game.supply.points != null:
			for pt in game.supply.points.points:
				ph.append(int(pt.holder))
				pw.append(snappedf(pt.post.integrity(), 0.001) if pt.post != null else -1.0)
		r["cmd_points"] = ph
		r["cmd_walls"] = pw




func _nest_ok(nest: Array, jt: int) -> bool:
	var c: = Vector2i(int(nest[0]), int(nest[1]))
	var want: = float(nest[2])

	var lip: = nest.size() > 3 and int(nest[3]) == 1
	var tr = game.trench
	if tr == null:
		return false
	if tr.works.has(c):
		var w: Dictionary = tr.works[c]
		var meta: Dictionary = w.get("meta", {})
		return String(meta.get("job", "")) == TrenchNet.JOB_HMG\
		and int(w.get("team", -1)) == jt and meta.has("yaw")\
		and absf(angle_difference(float(meta.get("yaw", 0.0)), want)) < 0.01\
		and ( not lip or bool(meta.get("lip", false)))
	var n = tr.nests.get(c)


	if lip and (n == null or not is_instance_valid(n)):
		for nn in game.nests:
			if is_instance_valid(nn) and nn.lip and nn.team == jt\
			and Vector2(nn.global_position.x - tr.centre_of(c).x, 
					nn.global_position.z - tr.centre_of(c).z).length() < TrenchNet.CELL:
				n = nn
				break
	return n != null and is_instance_valid(n) and n.team == jt\
	and absf(angle_difference(n.home_yaw, want)) < 0.01 and ( not lip or n.lip)


func _nest_line(nest: Array, jt: int) -> String:
	var c: = Vector2i(int(nest[0]), int(nest[1]))
	var tr = game.trench
	var got: = "nothing on (%d, %d)" % [c.x, c.y]
	if tr != null and tr.works.has(c):
		var w: Dictionary = tr.works[c]
		got = "staked for team %d, yaw %.3f" % [int(w.get("team", -1)), 
			float((w.get("meta", {}) as Dictionary).get("yaw", 99.0))]
	elif tr != null and tr.nests.get(c) != null and is_instance_valid(tr.nests.get(c)):
		got = "built for team %d, facing %.3f" % [tr.nests[c].team, tr.nests[c].home_yaw]
	return "asked for team %d at %.3f, the host has it %s" % [jt, float(nest[2]), got]


func test_finish(last: Dictionary) -> int:
	var fails: = 0
	var cl = game.command
	var jt: = _joiner_team()
	var rt: = int(last.get("rt", 0))
	if test_forfeit:


		var want: = "%s forfeited the match" % Game.TEAM_NAME[jt]
		var sent: = bool(last.get("cmd_forfeit_sent", false))
		fails += _check(sent, "the joiner sent FORFEIT through its pause menu's path")
		fails += _check(game.match_over and game.winner != jt and game.win_reason == want, 
			"the host ended the match on it: %s wins, \"%s\"" % [
				Game.TEAM_NAME[game.winner] if game.winner >= 0 else "nobody", game.win_reason])
		fails += _check(bool(last.get("cmd_over", false)) and int(last.get("cmd_winner", -2)) == game.winner
				and str(last.get("cmd_reason", "")) == want, 
			"...and the joiner's screen reads the same verdict: over %s, winner %s, \"%s\"" % [
				str(last.get("cmd_over", false)), str(last.get("cmd_winner", -2)), 
				str(last.get("cmd_reason", ""))])
	if test_end_battle:


		var want: = "%s ended the battle" % Game.TEAM_NAME[jt]
		fails += _check(bool(last.get("cmd_end_sent", false)), 
			"the joiner sent END BATTLE through its pause menu's path")
		fails += _check(game.match_over and game.win_reason == want, 
			"the host ended the battle on it: \"%s\", %s holds the field" % [game.win_reason, 
				Game.TEAM_NAME[game.winner] if game.winner >= 0 else "nobody"])
		fails += _check(bool(last.get("cmd_over", false)) and int(last.get("cmd_winner", -2)) == game.winner
				and str(last.get("cmd_reason", "")) == want, 
			"...and the joiner's screen reads the same: over %s, winner %s, \"%s\"" % [
				str(last.get("cmd_over", false)), str(last.get("cmd_winner", -2)), 
				str(last.get("cmd_reason", ""))])
	if cl == null or cl.spectating:
		print("[nettest] SKIP  the joiner's orders: nobody commands in this match (%s)"
			%("no command layer" if cl == null else "spectator"))
	else:
		fails += _check(orders_run >= 1, 
			"the joiner's orders carried out on the host: %d (%d refused)"
			%[orders_run, orders_refused])
		fails += _check(_test_asked > 0 and _test_took >= _test_asked, 
			"the host's brains of team %d took the joiner's move order: %d of %d men"
			%[jt, _test_took, _test_asked])
		fails += _check(int(last.get("cmd_acks", 0)) >= 1, 
			"the joiner heard back about its orders: %d of %d"
			%[int(last.get("cmd_acks", 0)), int(last.get("cmd_sent", 0))])


		var mo: Array = last.get("cmd_map_order", [])
		if game.campaign != null and game.campaign.onemap != null and Campaign.map_orders_whole:
			if mo.size() < 3:
				fails += _check(false, "THE JOINER'S MAP ORDER: the joiner sent one (none of its units found)")
			else:
				var mc = game.campaign
				var mu: CampaignUnit = mc.war.unit(int(mo[0]))
				var at: = Vector2(float(mo[1]), float(mo[2]))
				var paper: bool = mu != null and mu.goal != Vector2.INF and mu.goal.distance_to(at) < 30.0
				var had: Dictionary = mc._live._given.get(int(mo[0]), {})
				var handed: bool = mu != null and not had.is_empty() and had.get("goal", Vector2.INF) == mu.goal

				var there: bool = mu != null and mu.goal == Vector2.INF and mu.pos.distance_to(at) < 45.0
				var msq = mc._squad_of.get(int(mo[0]))
				var sent_d: = -1.0
				if msq != null and is_instance_valid(msq):
					var la: Vector3 = mc.front.local_of(mc.built, at)
					sent_d = Vector2(msq.cmd_at.x - la.x, msq.cmd_at.z - la.z).length()



				var his_since: bool = CampaignSquads.on and mu != null and not had.is_empty() and not had.has("goal")




				var ended: bool = his_since and _test_mo_seen and mu.goal == Vector2.INF and not CampaignLive.old_stale_goal
				fails += _check(Campaign.wire_map_taken >= 1 and ((paper and (handed or his_since)) or there or ended), 
					"THE JOINER'S MAP ORDER: %d of %d taken; unit %d (side %d) %s, handed to its men %s (squad's point %.0f m off the goal; %.0f m from it now)%s"
					%[Campaign.wire_map_taken, Campaign.wire_map_orders, int(mo[0]), mu.side if mu != null else -1, 
					"on its way" if paper else ("THERE" if there else ("taken, its goal seen standing, then ended by his battle order" if ended else "NOT taken")), str(handed) + (" (his battle order since took it over)" if his_since else ""), sent_d, 
					mu.pos.distance_to(at) if mu != null else -1.0, 
					"" if mu != null else "; the war dropped it at t=%.0f, last seen %s" % [_test_mo_gone, _test_mo_last]])

			var rl: Array = last.get("cmd_rally", [-1, -1, 0])
			var ra = game.campaign.war.system("rally")
			if ra != null and rl.size() >= 3 and int(rl[0]) >= 0:

				var held_id: int = int(ra.rally[clampi(int(rl[1]), 0, 1)][clampi(int(rl[2]), 0, CampaignRally.MOST - 1)])
				fails += _check(held_id == int(rl[0]), "THE JOINER'S RALLY POINT on the host: FOB %d for side %d force %d (asked %d, by its place)"
					%[held_id, int(rl[1]), int(rl[2]), int(rl[0])])


				var s_ok: = int(ra.sent_by[clampi(int(rl[1]), 0, 1)][clampi(int(rl[2]), 0, CampaignRally.MOST - 1)])
				var s_bad: = int(ra.refused_by[clampi(int(rl[1]), 0, 1)][clampi(int(rl[2]), 0, CampaignRally.MOST - 1)])
				if s_ok + s_bad == 0:
					print("[nettest] SKIP  THE JOINER'S UNIT TO HIS RALLY POINT: none of his came out of training in the run")
				else:
					fails += _check(s_bad == 0 and s_ok >= 1, "THE JOINER'S UNIT TO HIS RALLY POINT on the host: %d sent there, %d refused"
						%[s_ok, s_bad])

			var nc2 = game.net_game.campaign_part if game.net_game != null else null
			if nc2 != null:
				var tk: Array = nc2.kinds_in.get("train", [0, 0, ""])
				fails += _check(int(tk[0]) >= 1, "THE JOINER'S TRAIN on the host: %d carried out, %d refused%s"
					%[int(tk[0]), int(tk[1]), (" (\"%s\")" % String(tk[2])) if int(tk[1]) > 0 else ""])


		if int(last.get("cmd_forces", 1)) > 1:
			var fm: = int(last.get("cmd_force_men", 0))
			fails += _check(fm >= 1 and int(last.get("cmd_force_mine", -1)) == fm, 
				"THE FORCE ON THE WIRE: the joiner's own force's men drawn on it: %d, its layer may pick %d"
				%[fm, int(last.get("cmd_force_mine", -1))])



			var jf: = int(last.get("cmd_player_force", 0))
			var pm: = int(last.get("cmd_partner_men", 0))
			if pm == 0:
				print("[nettest] SKIP  THE PARTNER'S MEN on the joiner: none of its partner's men were drawn in the run")
			else:
				fails += _check(int(last.get("cmd_partner_mine", -1)) == 0, 
					"THE PARTNER'S MEN on the joiner: %d drawn, its layer may pick %d" % [pm, int(last.get("cmd_partner_mine", -1))])
			if game.supply != null and game.supply.split(jt):
				if _test_buy.is_empty() or (_test_buy.get("fbefore", []) as Array).is_empty():
					print("[nettest] SKIP  THE FORCE'S PURSE: the joiner made no purchase the host could weigh")
				else:
					fails += _check(_fpurse_ok(_test_buy.fbefore, _test_buy.fafter, jt, jf, -1.0), 
						"THE FORCE'S PURSE: the joiner's purchase (%s) paid from force %d's purse of team %d alone: %s"
						%[str(last.get("cmd_buy", "")), jf, jt, _fpurse_line(_test_buy.fbefore, _test_buy.fafter)])
				if _test_cancel.is_empty() or (_test_cancel.get("fbefore", []) as Array).is_empty():
					print("[nettest] SKIP  THE FORCE'S PURSE, the cancel: the joiner cancelled nothing the host could weigh")
				else:
					fails += _check(_fpurse_ok(_test_cancel.fbefore, _test_cancel.fafter, jt, jf, 1.0), 
						"THE FORCE'S PURSE: the joiner's cancel paid back into force %d's purse of team %d alone: %s"
						%[jf, jt, _fpurse_line(_test_cancel.fbefore, _test_cancel.fafter)])
				var hp: Array = game.supply.purses_of(jt)
				var jp: Array = last.get("cmd_fsupply", [])
				var jmp: = float(last.get("cmd_my_purse", -1.0))
				fails += _check(jp.size() == hp.size() and jf < hp.size() and absf(float(jp[jf]) - float(hp[jf])) <= 80.0
						and absf(jmp - float(jp[jf])) <= 0.5, 
					"THE JOINER'S PURSE as the host's: its console reads %.0f, its force %d's purse %s on it, %s on the host"
					%[jmp, jf, str(jp), str(hp)])

				var mm: = float(last.get("cmd_men_max", 0.0))
				var share: float = SupplyNet.MP_MAX_FORCES / float(maxi(game.supply.forces_of(jt), 1))
				fails += _check(is_equal_approx(mm, share) and is_equal_approx(game.supply.men_max(jt, jf), mm)
						and absf(float(last.get("cmd_men", -9.0)) - game.supply.men(jt, jf)) <= 1.5, 
					"THE JOINER'S POOL his own on both screens, its ceiling %.0f: the joiner reads %.1f of %.0f, the host's force %d %.1f of %.0f"
					%[share, float(last.get("cmd_men", -9.0)), mm, jf, game.supply.men(jt, jf), game.supply.men_max(jt, jf)])
			if game.campaign != null and game.campaign.war != null:
				var eco = game.campaign.war.system("economy")
				var fc: Array = last.get("cmd_fcap", [])
				if eco == null or not eco.split(jt):
					print("[nettest] SKIP  THE CAP SHARED: the joiner's side has one purse on the paper")
				elif fc.size() < 5:
					print("[nettest] SKIP  THE CAP SHARED: the joiner's snap carried no forces (%s)" % str(fc))
				else:
					var side_cap: int = eco.cap_of(jt)
					var other: = 0.0
					for f in CampaignUnit.forces_of(jt):
						if f != jf:
							other += float(eco.held(jt, f))
					var want: int = maxi(side_cap - int(ceil(other - 0.001)), 0)
					var mine_cap: int = eco.cap_of(jt, jf)
					var half: int = int(ceil(float(side_cap) / float(CampaignUnit.forces_of(jt))))
					if CampaignEconomy.fixed_room:

						var share: int = side_cap / maxi(CampaignUnit.forces_of(jt), 1)
						fails += _check(mine_cap == share and side_cap == CampaignEconomy.room_of_side() and int(fc[jf]) == mine_cap, 
							"THE ARMY'S ROOM, FIXED on ONE MAP: force %d's room %d = the side's fixed %d between its %d players, whatever the other holds (%.0f); the joiner's snap says %d"
							%[jf, mine_cap, side_cap, CampaignUnit.forces_of(jt), other, int(fc[jf])])
					else:
						fails += _check(mine_cap == want and (CampaignEconomy.old_cap_split or other <= 0.0 or mine_cap != half)
								and absi(int(fc[jf]) - mine_cap) <= 4, 
							"THE CAP SHARED on ONE MAP: force %d's cap %d = the side's %d less the other's %.0f held (half would be %d); the joiner's snap says %d"
							%[jf, mine_cap, side_cap, other, half, int(fc[jf])])



		if (game.sandbox != null or strike_stage) and not Bomber.enabled:
			print("[nettest] SKIP  the joiner's air strike: --noairstrike")
		elif game.sandbox != null or strike_stage:
			fails += _check(strikes_flown >= 1, 
				("the joiner's air strike flew from the host with nothing in stock: %d aircraft" if game.sandbox != null
					else "the joiner's air strike flew from the host, off its side's stock: %d aircraft")
				%strikes_flown)

			if STRIKE_CLICKS.on and strike_got.size() == 4:
				var sf: Vector3 = strike_got[0]
				var sd: Vector3 = Vector3(strike_got[1].x - sf.x, 0.0, strike_got[1].z - sf.z).normalized()
				var fa: Vector3 = strike_got[2]
				var fd: Vector3 = strike_got[3]
				fails += _check(Vector2(fa.x - sf.x, fa.z - sf.z).length() < 0.1 and fd.dot(sd) > 0.999, 
					"THE STRIKE IN TWO CLICKS: the joiner's strike flown as he clicked it, first bombs at (%.0f, %.0f) %.2f m from his first click, heading %.4f along his"
					%[fa.x, fa.z, Vector2(fa.x - sf.x, fa.z - sf.z).length(), fd.dot(sd)])
		var asked: = int(last.get("cmd_asked", 0))
		fails += _check(asked > 0 and int(last.get("cmd_rt", 0)) >= asked, 
			"the joiner's stand-in brains show that order back: %d of %d men"
			%[int(last.get("cmd_rt", 0)), asked])


		if not SoldierBrain.stances_on:
			print("[nettest] SKIP  the stances: --nostances")
		else:
			fails += _check(_st_asked > 0 and _st_took >= _st_asked, 
				"the host's brains of team %d took the joiner's DEFEND plan, each man on the spot his ghost showed: %d of %d"
				%[jt, _st_took, _st_asked])
			var sa: = int(last.get("cmd_st_asked", 0))
			var want: = int(last.get("cmd_st_want", SoldierBrain.Stance.DEFEND))
			fails += _check(sa > 0 and int(last.get("cmd_st_def", 0)) >= sa
					and int(last.get("cmd_st_spot", 0)) >= sa, 
				"the joiner's stand-ins show %s back (%d of %d), each on his planned spot (%d)"
				%[StanceMenu.WORDS[clampi(want, 0, StanceMenu.WORDS.size() - 1)], 
					int(last.get("cmd_st_def", 0)), sa, int(last.get("cmd_st_spot", 0))])


			if want != SoldierBrain.Stance.AMBUSH:
				print("[nettest] SKIP  hidden men on the wire: the joiner's side does not lie in ambush")
			elif _st_hid_host <= 0:
				print("[nettest] SKIP  hidden men on the wire: none of the joiner's men got hidden on the host")
			else:
				fails += _check(int(last.get("cmd_st_hid", 0)) > 0, 
					"the joiner's men hidden on the host are hidden on the joiner: %d there, %d here"
					%[int(last.get("cmd_st_hid", 0)), _st_hid_host])



		var sqr: Array = last.get("cmd_sq", [0, 0, 0, false])
		if not CommandLayer.squads_on:
			print("[nettest] SKIP  the squads: --nosquads")
		elif int(sqr[0]) <= 0:
			print("[nettest] SKIP  the squads: the joiner had no men of its order left to make one of")
		else:
			fails += _check(_sq_host_made >= int(sqr[0]), 
				"the joiner's CREATE SQUAD made one squad of its %d men on the host (%d in it)"
				%[int(sqr[0]), _sq_host_made])
			fails += _check(int(sqr[1]) > 0 and int(sqr[2]) >= int(sqr[0]), 
				"the joiner's screen has it back: squad %d, %d men" % [int(sqr[1]), int(sqr[2])])
			fails += _check(_sq_host_moved > 0 and bool(sqr[3]), 
				"its move marched it in formation on the host (%d), and the joiner saw it marching (%s)"
				%[_sq_host_moved, sqr[3]])
			fails += _check(sqr.size() > 4 and int(sqr[4]) >= int(sqr[0]), 
				"...and drew every man's line and ring to the post the host will give him (%d of %d)"
				%[int(sqr[4]) if sqr.size() > 4 else 0, int(sqr[0])])

			var sj: Array = last.get("cmd_sqj", [0, false, false])
			if int(sj[0]) <= 0:
				print("[nettest] SKIP  a man given to the squad: the joiner had nobody else to give it")
			else:
				fails += _check(bool(sj[1]) and bool(sj[2]), 
					"one more man the joiner gave its squad (CREATE SQUAD with the squad held whole; Ctrl+number under --oldctrlgroup) is in it on its screen (%s), posted by its leader or in its shape (%s)"
					%[sj[1], sj[2]])


			if int(last.get("cmd_sqa", 0)) <= 0:
				print("[nettest] SKIP  one man of the squad sent alone: %s" % (
					"--oldsquadpick" if CommandLayer.old_pick else "the joiner had no squad left to try it on"))
			else:
				fails += _check(int(_sq_alone[0]) > 0 and int(_sq_alone[1]) == int(_sq_alone[0])
						and int(_sq_alone[2]) > 0, 
					"one man of the joiner's squad held without it and sent goes alone on the host (%d of %d, off his squad), and his squad stays (%d)"
					%[int(_sq_alone[1]), int(_sq_alone[0]), int(_sq_alone[2])])



			var sd: Array = last.get("cmd_stand", [0, false, 0])
			if not STANDING.on:
				print("[nettest] SKIP  the standing order's chip: --nostanding or --oldorders")
			elif int(sd[0]) <= 0:
				print("[nettest] SKIP  the standing order's chip: the joiner had no squad left to try it on")
			else:
				fails += _check(_stand_host > 0 and bool(sd[1]) and int(sd[2]) > 0, 
					"the joiner's squad with its chip on ATTACK MOVE, sent by a plain move, took ATTACK MOVE on the host (%d squads), its chip's step back on its screen (%s), %d of its stand-ins under the attack"
					%[_stand_host, sd[1], int(sd[2])])


			var ar: Array = last.get("cmd_area", [0, 0, false])
			if STANDING.on and int(ar[0]) > 0:
				fails += _check(int(_area_host[0]) > 0 and absf(float(_area_host[1]) - AREA_R) < 0.6
						and int(ar[1]) > 0 and bool(ar[2]), 
					"the joiner's squad with its chip on SECURE AREA, its circle sized to %.0f m as by a drag: a SECURE AREA of %.1f m on the host (%d squads), %d of its stand-ins in it, the size back on its screen (%s)"
					%[AREA_R, float(_area_host[1]), int(_area_host[0]), int(ar[1]), ar[2]])
			elif STANDING.on:
				print("[nettest] SKIP  the chip's SECURE AREA: the joiner had no squad left to try it on")





		var ja: Array = last.get("cmd_ammo", [])
		if not AMMO_READOUT.on:
			print("[nettest] SKIP  the ammunition on the cards: --noammocard")
		elif ja.size() != 5:
			print("[nettest] SKIP  the ammunition on the cards: the joiner sent no counts (%s)" % str(ja))
		else:
			var hb: Array = _ammo_bands_host(jt)
			var derived: Array = hb[0]
			var apart: = 0
			var jn: = 0
			var hn: = 0
			for i in 5:
				apart += absi(int(ja[i]) - int(derived[i]))
				jn += int(ja[i])
				hn += int(derived[i])
			fails += _check(jn > 0 and apart <= maxi(2, hn / 10), 
				"the joiner's cards band its %d men off the snapshot's rounds as the host's rounds do: joiner %s, host %s, %d apart (the host's own cards read %s off its brains)"
				%[jn, str(ja), str(derived), apart, str(hb[1])])




		var ao: Array = last.get("cmd_aord", [])
		if not AMMO_ORDERS.on:
			print("[nettest] SKIP  the ammunition orders: --noammoorders")
		elif ao.size() < 5:
			print("[nettest] SKIP  the ammunition orders: the joiner sent none (%s)" % str(ao))
		else:
			if int(ao[0]) < 0 and (ao.size() < 7 or int(ao[5]) < 0):
				print("[nettest] SKIP  PRESERVE AMMO on a squad: the joiner had no squad and no man")
			elif int(ao[0]) < 0:
				var hm = ng.obj(int(ao[5]))
				fails += _check(hm is Soldier and bool(hm.ammo_save) and bool(ao[6]), 
					"the joiner's man on PRESERVE AMMO (no squad of its yet): held on the host (%s), back on its card (%s)"
					%[str(hm is Soldier and bool(hm.ammo_save)), str(ao[6])])
			else:
				var hsq = ng.obj(int(ao[0]))
				var hmen: = 0
				if hsq is Squad:
					for m in hsq.alive():
						if m.body != null and bool(m.body.ammo_save):
							hmen += 1
				fails += _check(hsq is Squad and bool(hsq.ammo_save) and hmen > 0 and bool(ao[1])
						and int(ao[2]) > 0, 
					"the joiner's squad on PRESERVE AMMO: held on the host (%d men preserving), back on its card (%s, %d men)"
					%[hmen, str(ao[1]), int(ao[2])])
			if int(ao[3]) < 0:
				print("[nettest] SKIP  AUTO RE-ARM off on a hull: the joiner had no hull with a stowage")
			else:
				var hv = ng.obj(int(ao[3]))
				fails += _check(hv is Vehicle and hv.hull_ammo != null and not bool(hv.hull_ammo.auto)
						and not bool(ao[4]), 
					"the joiner's hull with AUTO RE-ARM off: held on the host, back on its card")
		var hs: Array = last.get("cmd_hstore", [])
		if hs.is_empty():
			print("[nettest] SKIP  the hulls' stores on the cards: the joiner has no hull with a stowage")
		else:
			var off: = 0
			for e in hs:
				var hv = ng.obj(int(e[0]))
				if not (hv is Vehicle) or hv.hull_ammo == null:
					off += 1
					continue
				var sw: Dictionary = HullReadout.stores(hv)
				if absi(int(sw.shells) - int(e[1])) > 1 or absi(int(sw.belts) - int(e[2])) > 1:
					off += 1
			fails += _check(off == 0, "the joiner's cards show its %d hulls' rounds and belts as the host's stores (%d apart)"
				%[hs.size(), off])


		var orr: Array = last.get("cmd_ord", [0, 0, 0, 0])
		if not SoldierBrain.orders_on:
			print("[nettest] SKIP  the player's orders: --oldorders")
		elif int(orr[0]) <= 0:
			print("[nettest] SKIP  the player's orders: the joiner had no men of its order left to give them")
		else:
			fails += _check(int(_ord_host[0]) > 0 and int(orr[1]) > 0, 
				"the joiner's ATTACK MOVE: %d of its men under it on the host, %d of its stand-ins show it back"
				%[int(_ord_host[0]), int(orr[1])])
			fails += _check(int(_ord_host[1]) > 0 and int(orr[2]) > 0, 
				"the joiner's SECURE AREA: %d of its men under it on the host, %d of its stand-ins show it back"
				%[int(_ord_host[1]), int(orr[2])])
			fails += _check(int(_ord_host[2]) > 0 and int(orr[3]) > 0, 
				"the joiner's waypoints: %d of its men with a route on the host, %d of its stand-ins show it back"
				%[int(_ord_host[2]), int(orr[3])])


		var hf: Array = last.get("cmd_hf", [0, 0, "the joiner never reported it"])
		if hf.size() < 3 or str(hf[2]) != "":
			print("[nettest] SKIP  the hulls' facing drag: %s"
				%(str(hf[2]) if hf.size() >= 3 else "no report"))
		else:
			fails += _check(int(hf[0]) > 0 and int(hf[1]) >= int(hf[0]), 
				"the joiner's drag put a ghost on each of its tracked hulls: %d for %d"
				%[int(hf[1]), int(hf[0])])
			fails += _check(_hf_asked > 0 and _hf_took >= _hf_asked, 
				"the host's hulls of team %d took the joiner's facing drag, each turned to its bearing: %d of %d"
				%[jt, _hf_took, _hf_asked])
		if UserArgs.args.has("--nettest-wayback"):
			var wb: Array = last.get("cmd_wb", [0, -1, "the joiner never reported it"])
			var wb_why: = str(wb[2]) if wb.size() >= 3 else "no report"
			if wb_why.begins_with("skip:"):
				print("[nettest] SKIP  THE WAY BACK: %s" % wb_why.substr(5))
			else:
				fails += _check(_wb_asked > 0 and _wb_took >= _wb_asked, 
					"THE WAY BACK: the joiner's line taken by the host, each of its held hulls backing along it: %d of %d"
					%[_wb_took, _wb_asked])
				var went: = PackedStringArray()
				for e in _wb_host:
					if is_instance_valid(e[0]):
						var d: Vector3 = (e[0] as Node3D).global_position - (e[1] as Vector3)
						went.append("%.1f tail first, %.1f from its start" % [float(e[3]), Vector2(d.x, d.z).length()])
				print("[nettest] THE WAY BACK, the joiner's screen, m tail first of m moved, each hull: %s"
					%(str(wb[3]) if wb.size() >= 4 else "no report"))



				var host_m: Array = []
				for e in _wb_host:
					host_m.append(float(e[3]))
				var join_m: Array = (wb[4] as Array).duplicate() if wb.size() >= 5 and wb[4] is Array else []
				host_m.sort()
				join_m.sort()
				var need: = 0
				var alike: bool = host_m.size() == join_m.size()
				for k in host_m.size():
					if float(host_m[k]) >= WB_SEEN_M:
						need += 1
					if alike and absf(float(join_m[k]) - float(host_m[k])) > maxf(3.0, float(host_m[k]) * 0.25):
						alike = false
				fails += _check(wb_why == "" and need > 0 and alike, 
					"THE WAY BACK on the joiner's screen is the host's: %d of %d held hulls backed %.0f m or more on the host, the joiner drew each as far%s (host %s; joiner %s m tail first)"
					%[need, host_m.size(), WB_SEEN_M, "" if wb_why == "" else " (" + wb_why + ")", ", ".join(went), 
						str(wb[3]) if wb.size() >= 4 else "no report"])
		var fw: = str(last.get("cmd_foreign_why", ""))
		if fw != "":
			print("[nettest] SKIP  an order naming another side's men: %s" % fw)
		else:
			var heard: = clampi(int(last.get("cmd_foreign_ret", -1)), -1, 1)
			fails += _check(orders_foreign >= 1 and heard == 0, 
				("an order from the joiner (team %d) naming another side's men refused:"
				+ " %d refused so, the joiner heard %s")
				%[jt, orders_foreign, ["nothing", "REFUSED", "carried out"][heard + 1]])
		var bw: = str(last.get("cmd_buy_why", ""))
		if game.supply == null or bw != "":
			print("[nettest] SKIP  a purchase from the joiner: %s"
				%(bw if bw != "" else "no economy in this mode"))
		else:
			fails += _check(_buy_ok(jt), 
				"a purchase from the joiner (%s) paid from team %d's purse alone: %s"
				%[str(last.get("cmd_buy", "")), jt, _buy_line()])


		if _test_crew.is_empty():
			print("[nettest] SKIP  a building sited by the joiner crewed by its held men alone: "
				+ "the joiner sited none")
		else:
			fails += _check(int(_test_crew.team) == jt and bool(_test_crew.chosen)
					and int(_test_crew.others) == 0 and int(_test_crew.held) > 0
					and int(_test_crew.put) == int(_test_crew.held), 
				("a building sited by the joiner (team %d) crewed by its held men alone: "
				+ "%d of %d held put on it, %d others drafted, marked the player's: %s")
				%[jt, int(_test_crew.put), int(_test_crew.held), int(_test_crew.others), 
					str(_test_crew.chosen)])


		var cw: = str(last.get("cmd_cancel_why", ""))
		if game.supply == null or cw != "":
			print("[nettest] SKIP  a cancel from the joiner: %s"
				%(cw if cw != "" else "no economy in this mode"))
		else:
			fails += _check(_cancel_ok(jt), 
				"a cancel from the joiner (%s) paid back to team %d's purse alone: %s"
				%[str(last.get("cmd_cancel", "")), jt, _cancel_line()])



		var nest = last.get("cmd_nest", [])
		if not (nest is Array) or (nest as Array).size() < 3:
			print("[nettest] SKIP  a machine gun aimed by the joiner: %s"
				%str(last.get("cmd_nest_why", "no report")))
		else:
			fails += _check(_nest_ok(nest, jt), "a machine gun aimed by the joiner: %s"
				%_nest_line(nest, jt))


	var mk: Array = last.get("cmd_mask", [])
	if mk.size() < 6 or int(mk[1]) < 0:
		print("[nettest] SKIP  the green under a building on the joiner: %s"
			%(str(mk[5]) if mk.size() >= 6 and str(mk[5]) != "" else "not reached in this run"))
	else:
		fails += _check(int(mk[1]) >= 50 and int(mk[2]) == 0, 
			"the joiner's green under a %s is its own click's answer: %d points judged, %d green, %d wrong, %d in a sliver"
			%[str(mk[0]), int(mk[1]), int(mk[4]), int(mk[2]), int(mk[3])])


	if not SquadTalk.enabled:
		print("[nettest] SKIP  the squad talk on the joiner: --nosquadtalk")
	elif talk_sent == 0:
		print("[nettest] SKIP  the squad talk on the joiner: team %d said nothing in this run" % jt)
	else:
		var heard_n: = int(last.get("cmd_sqtalk", -1))
		fails += _check(heard_n >= talk_sent - maxi(4, talk_sent / 5) and heard_n <= talk_sent, 
			"the squad talk on the joiner: %d of the %d lines team %d said" % [
				heard_n, talk_sent, jt])


		var barks_n: = int(last.get("cmd_barks", -1))
		if barks_n < 0:
			print("[nettest] SKIP  the radio's lines on the joiner: no radio there (--noradio)")
		elif talk_voiced == 0:
			print("[nettest] SKIP  the radio's lines on the joiner: team %d said nothing the radio speaks" % jt)
		else:
			fails += _check(barks_n >= talk_voiced - maxi(3, talk_voiced / 5) and barks_n <= talk_voiced, 
				"the radio's lines on the joiner, named on the wire: %d of the %d lines team %d said" % [
					barks_n, talk_voiced, jt])
	var want: = int(_at(_sq_hist, rt, 0))
	fails += _check(want > 0 and int(last.get("cmd_squads", -1)) == want, 
		"squads on the joiner: %d, the host had %d at its render time"
		%[int(last.get("cmd_squads", -1)), want])
	var men: = int(last.get("cmd_bodies", 0))
	fails += _check(men > 0 and int(last.get("cmd_stubs", -1)) == men, 
		"stand-in brains on the joiner: %d for %d men (%d enemies in its side's sight)"
		%[int(last.get("cmd_stubs", -1)), men, int(last.get("cmd_contacts", 0))])
	var side: = int(last.get("cmd_side", 0))
	var jteam: = int(last.get("cmd_team", -1))
	fails += _check(jteam == jt and side > 0 and int(last.get("cmd_filled", -1)) >= side
			and int(last.get("cmd_other_filled", -1)) == 0, 
		("the joiner's side is team %d (the host has it as %d); its stand-ins filled"
		+ " from the host's brains: %d of %d men, and %d of the other side's")
		%[jteam, jt, int(last.get("cmd_filled", -1)), side, 
			int(last.get("cmd_other_filled", -1))])
	var ct = last.get("cmd_ct", [])
	var ct_n: int = (ct as Array).size() if ct is Array else -1
	fails += _check(int(last.get("cmd_ct_own", -1)) == 0 and _sight_near(ct, rt), 
		("what the joiner's side sees: %d enemies (%d of its own men among them),"
		+ " the host's men of team %d saw %d at its render time")
		%[ct_n, int(last.get("cmd_ct_own", -1)), jt, (_at(_ct_hist, rt, []) as Array).size()])
	if game.supply != null and _dlv_sent == 0:
		print("[nettest] SKIP  deliveries typed on the joiner: no lorry reached a base"
			+ " of team %d in the test" % jt)
	elif game.supply != null:
		var dw: = int(_at(_dlv_hist, rt - 200000, 0))
		var dj: = int(last.get("cmd_dlv", -1))
		fails += _check(dj >= dw and dj <= _dlv_sent, 
			"deliveries to team %d's bases typed on the joiner: %d, the host sent %d by then (%d in all)"
			%[jt, dj, dw, _dlv_sent])
	if game.supply != null:
		var jv: = float(last.get("cmd_supply", -1.0))
		fails += _check(_bal_near(jv, rt), 
			"the joiner's supply %.1f, team %d's on the host %.1f at its render time"
			%[jv, jt, float(_at(_bal_hist, rt, -1.0))])
		var hh: Array = []
		for tw in game.supply.towns:
			hh.append(int(tw.holder))
		fails += _check(str(hh) == str(last.get("cmd_towns", [])), 
			"towns held: joiner %s, host %s" % [str(last.get("cmd_towns", [])), str(hh)])


		if SupplyNet.manpower_enabled():
			var jm: = float(last.get("cmd_men", -1.0))



			var jmf: = int(last.get("cmd_player_force", 0))
			var hm: float = game.supply.men(jt, jmf if game.supply.split(jt) or game.supply.camp_who(jt, jmf) >= 0 else -1)
			fails += _check(jm >= 0.0 and absf(jm - hm) <= 1.0, 
				"the joiner's manpower %.2f, team %d's on the host %.2f" % [jm, jt, hm])


			var jx: = float(last.get("cmd_men_max", -1.0))
			var hx: float = game.supply.men_max(jt)
			var jc: = int(last.get("cmd_tank_men", -1))
			var hc: = SupplyNet.men_for(Facility.Kind.FACTORY, Vehicle.team_kind(Vehicle.Kind.TANK, jt))
			fails += _check(absf(jx - hx) < 0.01 and jc == hc, 
				"the joiner's pool ceiling %.1f and tank crew %d, team %d's on the host %.1f and %d"
				%[jx, jc, jt, hx, hc])
		if game.supply.points != null:
			var hp: Array = []
			var hw: Array = []
			for pt in game.supply.points.points:
				hp.append(int(pt.holder))
				hw.append(snappedf(pt.post.integrity(), 0.001) if pt.post != null else -1.0)
			fails += _check(str(hp) == str(last.get("cmd_points", [])), 
				"capture points held: joiner %s, host %s" % [str(last.get("cmd_points", [])), str(hp)])
			fails += _check(str(hw) == str(last.get("cmd_walls", [])), 
				"capture posts' walls standing: joiner %s, host %s"
				%[str(last.get("cmd_walls", [])), str(hw)])



	var sur = game.get("surrender")
	var gave: int = int(sur.gave) if sur != null else 0
	var taken: int = int(sur.taken) if sur != null else 0
	if gave == 0:
		print("[nettest] SKIP  a surrender reaches the joiner: nobody gave up on the host (--surrendertest stages one)")
	else:
		fails += _check(int(last.get("cmd_pris", 0)) >= 1, 
			"a surrender reaches the joiner: %d men with their hands up there at most (host gave=%d)"
			%[int(last.get("cmd_pris", 0)), gave])
		if taken == 0:
			print("[nettest] SKIP  ...his captor on the joiner: nobody was assigned one on the host")
		else:
			fails += _check(int(last.get("cmd_pris_cap", 0)) >= 1, 
				"...his captor resolved on the joiner: %d prisoners with one there at most"
				%int(last.get("cmd_pris_cap", 0)))
		var talk = game.get("interrogation")
		fails += _check(int(last.get("cmd_talk", 0)) >= 2 or not Interrogation.enabled, 
			"...and the talk over him ran on the joiner: %d lines put up there (host answers=%d exchanges=%d)"
			%[int(last.get("cmd_talk", 0)), int(talk.answers) if talk != null else 0, 
				int(talk.exchanges) if talk != null else 0])



	if UserArgs.args.has("--nettest-free"):
		var fr: Array = last.get("cmd_free", [0, -1.0, -1.0, "no report"])
		if str(fr[3]) != "":
			fails += _check(false, "CUT LOOSE BY HAND: %s" % str(fr[3]))
		else:
			fails += _check(int(fr[0]) == 2 and float(fr[1]) >= 0.0 and float(fr[1]) <= 2.6, 
				"CUT LOOSE BY HAND: the joiner right-clicked its man with his hands up; freed with the man it sent %.1f m off (nearest while still a prisoner %.1f m)"
				%[float(fr[1]), float(fr[2])])
			fails += _check(sur != null and int(sur.rescued) >= 1 and float(sur.last_rescue_gap) >= 0.0
					and float(sur.last_rescue_gap) <= Surrender.UNTIE_AT + 0.6, 
				"...cut loose on the host at his side: %d rescued, the last %.1f m off"
				%[int(sur.rescued) if sur != null else 0, 
					float(sur.last_rescue_gap) if sur != null else -1.0])





	if UserArgs.args.has("--nettest-rooftake"):
		var roof_r: Array = last.get("cmd_roof", [0, "no report", ""])
		fails += _check(int(roof_r[0]) == 3 and str(roof_r[1]) == "", 
			"A BLOCK TAKEN BY A JOINER'S CLICK: %s" % (("its storey 3 and its roof, " + str(roof_r[2]))
				if int(roof_r[0]) == 3 else "stopped at step %d: %s" % [int(roof_r[0]), str(roof_r[1])]))
	if UserArgs.args.has("--nettest-take"):
		var tk: Array = last.get("cmd_take", [0, "no report"])
		fails += _check(int(tk[0]) == 3 and str(tk[1]) == "", 
			"TAKEN UP AND STOPPED BY A JOINER: %s" % ("taken by its click, stopped by its order, his hands up again on its screen"
				if int(tk[0]) == 3 else "stopped at step %d: %s" % [int(tk[0]), str(tk[1])]))
		fails += _check(sur != null and int(sur.resumed) >= 1 and int(sur.stopped) >= 1, 
			"...on the host: %d taken up by a player's click, %d escorts stopped by an order"
			%[int(sur.resumed) if sur != null else 0, int(sur.stopped) if sur != null else 0])
	return fails


static func _at(hist: Array, rt: int, def):
	var best = def
	for e in hist:
		if int(e[0]) <= rt:
			best = e[1]
		else:
			break
	return best




func _bal_near(jv: float, rt: int) -> bool:
	var cand: Array = [_at(_bal_hist, rt, -1.0)]
	for e in _bal_hist:
		var t: = int(e[0])
		if t <= rt and t >= rt - 1500000:
			cand.append(e[1])
	for v in cand:
		if absf(float(v) - jv) < 0.05:
			return true
	return false




func _buy_ok(team: int) -> bool:
	if _test_buy.is_empty() or int(_test_buy["team"]) != team:
		return false

	var r = _test_buy["ret"]
	if typeof(r) == TYPE_BOOL and not r:
		return false
	var a: Array = _test_buy["before"]
	var z: Array = _test_buy["after"]
	if a.size() != z.size() or team >= a.size():
		return false
	for i in a.size():
		if i == team:
			if not (float(z[i]) < float(a[i]) - 0.01):
				return false
		elif not is_equal_approx(float(z[i]), float(a[i])):
			return false
	return true








func _note_crew(team: int, held: Array, before: Array) -> void :
	var t = game.trench
	if t == null:
		return
	for list in [game.supply.fobs, game.supply.facilities]:
		for b in list:
			if not is_instance_valid(b) or b.team != team or b.built or before.has(b)\
			or not t.staked(b.site_cell):
				continue
			var w: Vector3 = t.centre_of(b.site_cell)
			var put: = 0
			var others: = 0
			for s in game.soldiers:
				if s.team != team or s.brain == null or not s.brain.build_ordered:
					continue
				var o: Vector3 = s.brain.order_at
				if Vector2(o.x - w.x, o.z - w.z).length() >= 0.5:
					continue
				if held.has(s.brain):
					put += 1
				else:
					others += 1
			_test_crew = {"team": team, "held": held.size(), "put": put, "others": others, 
				"chosen": bool((t.works[b.site_cell].meta as Dictionary).get("chosen", false))}
			return




func _cancel_ok(team: int) -> bool:
	if _test_cancel.is_empty() or int(_test_cancel["team"]) != team:
		return false
	var r = _test_cancel["ret"]
	if (typeof(r) == TYPE_BOOL and not r) or (typeof(r) == TYPE_INT and r < 0):
		return false
	var a: Array = _test_cancel["before"]
	var z: Array = _test_cancel["after"]
	if a.size() != z.size() or team >= a.size():
		return false
	for i in a.size():
		if i == team:
			if not (float(z[i]) > float(a[i]) + 0.01):
				return false
		elif not is_equal_approx(float(z[i]), float(a[i])):
			return false
	return true


func _cancel_line() -> String:
	if _test_cancel.is_empty():
		return "the host never made it"
	var parts: = PackedStringArray()
	var a: Array = _test_cancel["before"]
	var z: Array = _test_cancel["after"]
	for i in mini(a.size(), z.size()):
		parts.append("team %d %.1f -> %.1f" % [i, float(a[i]), float(z[i])])
	return "%s; the call said %s" % [", ".join(parts), str(_test_cancel["ret"])]


func _buy_line() -> String:
	if _test_buy.is_empty():
		return "the host never made it"
	var parts: = PackedStringArray()
	var a: Array = _test_buy["before"]
	var z: Array = _test_buy["after"]
	for i in mini(a.size(), z.size()):
		parts.append("team %d %.1f -> %.1f" % [i, float(a[i]), float(z[i])])
	return "%s; the call said %s" % [", ".join(parts), str(_test_buy["ret"])]





func _sight_near(ct, rt: int) -> bool:
	if not (ct is Array):
		return false
	var cands: Array = [_at(_ct_hist, rt, [])]
	for e in _ct_hist:
		var t: = int(e[0])
		if t <= rt and t >= rt - 1500000:
			cands.append(e[1])
	for h in cands:
		var ok: = true
		for id in ct:
			if not (h as Array).has(id):
				ok = false
				break
		if not ok:
			continue
		for id in h:
			if (ct as Array).has(id):
				continue
			var s = ng.obj(int(id))
			if s is Soldier and not s.dead and not s.retired:
				ok = false
				break
		if ok:
			return true
	return false


func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
