class_name PoseCrew
extends RefCounted




























static var engine_ok: bool = String(Engine.get_version_info().get("build", "")).begins_with("defilade_mt")
static var on: bool = String(Engine.get_version_info().get("build", "")).begins_with("defilade_mt")\
and not UserArgs.args.has("--noposecrew")\
and OS.get_environment("DEFILADE_PLAIN").strip_edges() != "1"





static var mp_on: bool = not UserArgs.args.has("--nompcrews") and not UserArgs.args.has("--nompcrew")\
and OS.get_environment("DEFILADE_NOMPCREW").strip_edges() != "1"



static var direct_nodes: bool = int(String(Engine.get_version_info().get("build", "")).trim_prefix("defilade_mt")) >= 2\
and not UserArgs.args.has("--crewkeepnodes")

static var min_men: = 6

static var tasks: = -1


static var push_on: bool = not UserArgs.args.has("--nocrewpush")


static var downed_on: bool = not UserArgs.args.has("--nocrewdown")

static var _men: Array = []
static var _warm: = false

static var passes: = 0
static var crewed: = 0
static var inline_few: = 0

static var crewed_down: = 0



static var help: bool = WorkerThreadPool.has_method(&"wait_for_group_task_completion_helping")\
and not UserArgs.args.has("--nocrewhelp")
static var _main_thread: int = OS.get_main_thread_id()

static var passing: = false

static var last_wait_us: = 0



static var trace: = false
static var tr_t0: = 0
static var tr_start: = PackedInt64Array()
static var tr_end: = PackedInt64Array()
static var tr_thread: = PackedInt64Array()



static func add(s: Soldier) -> void :
	_men.append(s)
	if s.downed or s.dead:
		crewed_down += 1


static func pending() -> int:
	return _men.size()



static func warm() -> void :
	if _warm:
		return
	_warm = true
	BlindFireAnim.kick_fast(0, 0.0)
	ProneAnim.takes()
	FluidTake.Rig.shared()
	Soldier.duck_clip()
	MedicTent.enabled()





	Soldier.ride_clips()
	CoverTake.takes()
	WallTake.takes()
	RopeTake.rows()



static func run() -> void :
	var n: = _men.size()
	if n == 0:
		return
	passes += 1
	if n < min_men:
		inline_few += n
		for s in _men:
			s.crew_inline()
		_men.clear()
		return
	if not _warm:
		warm()
	if trace:
		tr_start.resize(n)
		tr_end.resize(n)
		tr_thread.resize(n)
	var t0: = Time.get_ticks_usec()
	tr_t0 = t0


	if TickCrew.audit > 0:
		TickCrew._statics_before()
	passing = true
	var id: = WorkerThreadPool.add_group_task(_work, n, tasks, true, "pose crew")
	if help:

		WorkerThreadPool.call(&"wait_for_group_task_completion_helping", id)
	else:
		WorkerThreadPool.wait_for_group_task_completion(id)
	passing = false
	if TickCrew.audit > 0:
		TickCrew._statics_after(" (pose pass)")
	TickCrew.keep_flush()
	last_wait_us = Time.get_ticks_usec() - t0
	crewed += n
	if audit:
		_audit_pass()
	for s in _men:
		s.crew_done()
	_men.clear()




static func _work(i: int) -> void :


	if OS.get_thread_caller_id() != _main_thread:
		Thread.set_thread_safety_checks_enabled(false)
	if trace:
		var t: = Time.get_ticks_usec()
		_men[i].crew_tail()
		tr_end[i] = Time.get_ticks_usec()
		tr_start[i] = t
		tr_thread[i] = OS.get_thread_caller_id()
		return
	_men[i].crew_tail()








static var audit: bool = UserArgs.args.has("--posecrewaudit")
static var audit_men: = 0
static var audit_unstable: = 0
static var audit_differ: = 0
static var audit_worst: = 0.0
static var audit_note: = ""

static var audit_control: = false


static var audit_delay_us: = 0







const AUDIT_SAME: = 5e-05
static var audit_wobble: = 0

static var audit_over_um: = 0

static var audit_notes: Array = []


static func _audit_work(i: int) -> void :
	if OS.get_thread_caller_id() != _main_thread:
		Thread.set_thread_safety_checks_enabled(false)
	_men[i].crew_audit_solve(2)


static func _audit_pass() -> void :
	SoldierPose.clock_hold = SimClock.ms()
	for s in _men:
		s.crew_audit_solve(0)
	for s in _men:
		s.crew_audit_solve(1)
	if audit_delay_us > 0:
		OS.delay_usec(audit_delay_us)
	if audit_control:

		for s in _men:
			s.crew_audit_solve(2)
	else:
		var id: = WorkerThreadPool.add_group_task(_audit_work, _men.size(), -1, true, "pose crew audit")
		WorkerThreadPool.wait_for_group_task_completion(id)
	SoldierPose.clock_hold = -1
	for s in _men:
		var o: Array = s._pose.audit_out
		var a: Array = o[0]
		var b: Array = o[1]
		var c: Array = o[2]
		if a == null or b == null or c == null or a.size() != c.size():
			continue
		audit_men += 1
		if a != b:
			audit_unstable += 1
			continue
		if b != c:
			audit_differ += 1
			var worst: = 0.0
			var worst_k: = -1
			var n_bones: = 0
			for k in b.size():
				var tb: Transform3D = b[k]
				var tc: Transform3D = c[k]
				var d: = tb.origin.distance_to(tc.origin)
				d = maxf(d, (tb.basis.x - tc.basis.x).length())
				d = maxf(d, (tb.basis.y - tc.basis.y).length())
				d = maxf(d, (tb.basis.z - tc.basis.z).length())
				if d > 0.0:
					n_bones += 1
				if d > worst:
					worst = d
					worst_k = k
			var p = s._pose
			audit_notes.append("%s: %d bones differ, the most %.9f at bone %d (%s) | prone %.2f aim %.2f gait %.2f crouch %.2f kneel %.2f lean %.2f duck %.2f flinch %.2f blind %.2f defence %.2f brace %.2f wall %.2f limp %.2f stagger %.2f sign %.2f hit %s" % [
				s.name, n_bones, worst, worst_k, 
				s._skel.get_bone_name(worst_k) if worst_k >= 0 and worst_k < s._skel.get_bone_count() else "the rifle", 
				p.prone, p.aim_blend, p.gait, p.crouch, p.kneel, p.lean, p.duck, p.flinch, p.blind, p.defence, p.brace, 
				p.wall_back, p.limp_w, p.stagger, p.sign_blend, str(p.hit_j != Vector3.ZERO or p.hit_b != Vector3.ZERO)])
			if worst > audit_worst:
				audit_worst = worst
				audit_note = "%s: prone %.2f aim %.2f gait %.2f" % [s.name, s._pose.prone, s._pose.aim_blend, s._pose.gait]
			if worst <= AUDIT_SAME:
				audit_differ -= 1
				audit_wobble += 1
				if worst > 1e-06:
					audit_over_um += 1
		o[0] = null
		o[1] = null
		o[2] = null
