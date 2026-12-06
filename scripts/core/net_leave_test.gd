class_name NetLeaveTest
extends RefCounted












static var on: bool = UserArgs.args.has("--nettest-leave")
static var judged: = false

static var pending: = false
static var _t: = 0.0
static var _left: = false



static func child_tick(ng: Node, delta: float) -> bool:
	if _left:
		return true
	_t += delta
	if _t < 12.0:
		return false
	_left = true
	print("[nettest] joiner: leaving the match 12 s in, as a player quitting does")
	Net.session.stop("%s left the match." % Net.session.my_name)
	ng.get_tree().create_timer(1.5).timeout.connect( func(): ng.get_tree().quit(0))
	return true



static func judge(g: Game) -> int:
	judged = true
	var live: = []
	for id in Net.session.clients:
		var c: Dictionary = Net.session.clients[id]
		if int(c.get("stage", -1)) == Net.Stage.LIVE and c.has("team"):
			live.append(int(c.team))


	if ThreeSides.active(g):
		var s3: int = int(Net.session.left_team)
		var stays: bool = s3 == g.player_team or live.has(s3)
		var ok3: bool = s3 >= 0 and s3 < int(g.cfg.teams) and ((stays and not ThreeSides.is_out(s3) and not g.match_over)
			or ( not stays and ThreeSides.is_out(s3) and not g.match_over and ThreeSides.standing(int(g.cfg.teams)).size() == 2
				and ThreeSides.why(s3).contains("left the match")))
		print("[nettest] leave: three sides, the leaver's side %s, the host's %s; out now %s (%s), the match %s"
			%[Game.TEAM_NAME[clampi(s3, 0, Game.TEAM_NAME.size() - 1)], Game.TEAM_NAME[g.player_team], 
			str(ThreeSides.order), ThreeSides.why(s3), "over" if g.match_over else "going on"])
		print("[nettest] %s  LEAVE: a player leaving a three-sided match -- %s" % ["PASS" if ok3 else "FAIL", 
			"his side plays on, somebody is still on it" if stays else "his side is out and the other two play on"])
		return 0 if ok3 else 1
	var side: = VersusLeaver.side_of(Net.session.left_team, g.player_team)
	var force: = Net.session.left_force
	var want: = VersusLeaver.verdict(side, g.player_team, live)

	var skirmish: = g.campaign == null and g.cfg != null and g.cfg.versus
	if not skirmish:
		want = -1
	var still: = 0
	for s in g.soldiers:
		if is_instance_valid(s) and int(s.team) == side and int(s.force) == force and force != g.player_force:
			still += 1
	print("[nettest] leave: the leaver's side %s force %d, the host's %s, the rule says %s; the match %s, winner %s, %d of his men still his"
		%[Game.TEAM_NAME[side], force, Game.TEAM_NAME[g.player_team], 
		"play on" if want < 0 else "%s wins" % Game.TEAM_NAME[want], 
		"over" if g.match_over else "going on", Game.TEAM_NAME[g.winner] if g.match_over and g.winner >= 0 else "-", still])
	var ok: = false
	if want < 0:
		ok = not g.match_over and ( not skirmish or side != g.player_team or still == 0)
	else:
		ok = g.match_over and g.winner == want
	print("[nettest] %s  LEAVE: a VERSUS player leaving -- %s" % ["PASS" if ok else "FAIL", 
		("his side plays on with his units the host's" if skirmish else "the match goes on without him") if want < 0
		else "the other side wins"])
	return 0 if ok else 1
