class_name NetMedevac
extends NetPart










enum K{STATE = 53}
const EVERY_MS: = 1000

var _sent_at: = -1000000
var applied: = 0
var dressed: = 0


var painted: = 0
var seat_most: = -1.0



const STAGE_MS: = 6000
var _test: = UserArgs.args.has("--nettest-ambulance")
var _stage_from: = -1
var _staged: = false


func kinds() -> Array[int]:
	return [K.STATE]


func reset_client() -> void :
	applied = 0


func reset_host() -> void :
	_sent_at = -1000000


func host_physics(_delta: float) -> void :
	if not _test or _staged or game == null or game.get("supply") == null or game.supply == null:
		return
	var now: = Time.get_ticks_msec()
	if _stage_from < 0:
		_stage_from = now
	if now - _stage_from < STAGE_MS or not Ambulance.all.is_empty():
		return
	_staged = true

	var home: Vector3 = game._home(0) + game._inward(0) * 30.0
	var round: Array[Vector3] = []
	for f in game.supply.fobs:
		if is_instance_valid(f) and f.team == 0 and f.built:
			round.append(f.global_position)
	round.append(home)
	var tent: Facility = null
	var why: = ""
	for c in round:
		for k in 24:
			var a: = float(k) * TAU / 24.0
			var p: = c + Vector3(cos(a), 0.0, sin(a)) * (26.0 + float(k % 3) * 8.0)
			p.y = 0.0
			why = Facility.placement_error(game, p, 0, Facility.Kind.MEDIC_TENT)
			if why != "":
				continue
			var cost: = float(Facility.cost(Facility.Kind.MEDIC_TENT))
			if float(game.supply.balance(0)) < cost + 50.0:
				game.supply.credit(0, cost + 50.0 - float(game.supply.balance(0)))
			tent = game.supply.build_facility(p, 0, Facility.Kind.MEDIC_TENT)
			if tent != null:



				if not tent.built and game.trench != null:
					var done: Array = [tent.get("site_cell")]
					NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
				if not tent.built:
					why = "staked, not finished"
					tent = null
					continue
				break
			why = "not built"
		if tent != null:
			break
	var hull: Vehicle = game.spawn_rts_vehicle(0, tent.global_position + Vector3(9.0, 0.0, 6.0), 
		Vehicle.Kind.APC) if tent != null else null
	if hull != null:
		if hull.bay != null:
			hull.bay.release_everyone()
		Ambulance.make(hull, tent)
	print("[nettest] the host staged %s" % ("an ambulance at a tent of side 0's" if hull != null
		else "NO ambulance (%s)" % ("no place for a tent round %d bases: %s" % [round.size() - 1, why] if tent == null else "no hull")))


func host_pack(b: StreamPeerBuffer) -> int:
	if Ambulance.all.is_empty():
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	var rows: Array = []
	for a in Ambulance.all:
		if not is_instance_valid(a) or a.v == null or not is_instance_valid(a.v) or a.tent == null\
		or not is_instance_valid(a.tent):
			continue
		var hid: int = ng.id_of(a.v)
		var tid: int = ng.id_of(a.tent)
		if hid > 0 and tid > 0:
			rows.append([hid, tid])
	if rows.is_empty():
		return 0
	b.put_u32(0)
	b.put_u8(K.STATE)
	var n: = mini(rows.size(), 32)
	b.put_u8(n)
	for i in n:
		b.put_u32(int(rows[i][0]))
		b.put_u32(int(rows[i][1]))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	var n: = b.get_u8()
	applied += 1
	for i in n:
		var hull = ng.obj(b.get_u32())
		var tent = ng.obj(b.get_u32())
		if hull is Vehicle and is_instance_valid(hull) and not Ambulance.is_ambulance(hull) and tent is Facility:
			Ambulance.make(hull as Vehicle, tent as Facility, true)
			dressed += 1

			if Ambulance.plate_of(hull) is MeshInstance3D:
				painted += 1

				if ng != null and ng.test_running():
					var st: = Ambulance.seat(hull as Vehicle)
					seat_most = maxf(seat_most, float(st[1]) if st.size() == 4 else 9.0)


func test_report(r: Dictionary) -> void :
	r["medevac_applied"] = applied
	r["medevac_dressed"] = dressed
	r["medevac_painted"] = painted
	r["medevac_seat_most"] = seat_most


func test_finish(last: Dictionary) -> int:
	if not UserArgs.args.has("--nettest-ambulance"):
		return 0
	var most: = float(last.get("medevac_seat_most", -1.0))
	var ok: bool = int(last.get("medevac_dressed", 0)) >= 1\
	and ( not Ambulance.paint_on or (int(last.get("medevac_painted", 0)) >= int(last.get("medevac_dressed", 0))
		and most > 0.0 and most <= Ambulance.SEAT_MOST))
	print("[nettest] %s the joiner's copy of the ambulance is one, its cross painted on its roof (%d entries, %d dressed, %d painted, %.3f m over the hull at most)" % [
		"PASS" if ok else "FAIL", int(last.get("medevac_applied", 0)), int(last.get("medevac_dressed", 0)), 
		int(last.get("medevac_painted", 0)), most])
	return 0 if ok else 1
