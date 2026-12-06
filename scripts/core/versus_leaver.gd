class_name VersusLeaver
extends RefCounted

















static var on: bool = not UserArgs.args.has("--oldversusleave")




static func verdict(left_team: int, host_team: int, live_teams: Array) -> int:
	var side: = side_of(left_team, host_team)
	if side == host_team or live_teams.has(side):
		return -1
	return 1 - side



static func side_of(left_team: int, host_team: int) -> int:
	if left_team == 0 or left_team == 1:
		return left_team
	return 1 - clampi(host_team, 0, 1)



static func left(g: Game, who: String) -> void :
	var live: = []
	for id in Net.session.clients:
		var c: Dictionary = Net.session.clients[id]
		if int(c.get("stage", -1)) == Net.Stage.LIVE and c.has("team"):
			live.append(int(c.team))



	if ThreeSides.active(g):
		var s3: int = int(Net.session.left_team)
		if s3 < 0 or s3 >= int(g.cfg.teams):
			return
		var why: = "%s left the match" % who
		if s3 == g.player_team or live.has(s3):
			var n3: = hand_over(g, s3, Net.session.left_force) if s3 == g.player_team else 0
			print("[net] %s left; %s plays on (%d of his units now the host's)" % [who, Game.TEAM_NAME[s3], n3])
			PlayLog.note("NET", "%s left; his side plays on" % who)
			return
		if g.rts_give_up(s3, why):
			PlayLog.note("NET", "%s left; his side is out and the match goes on" % who)
			return
		var w3: = -1
		for t in int(g.cfg.teams):
			if t != s3 and not ThreeSides.is_out(t):
				w3 = t
				break
		g.net_forfeit(w3, why)
		return
	var side: = side_of(Net.session.left_team, g.player_team)
	var w: = verdict(side, g.player_team, live)
	if w >= 0:
		g.net_forfeit(w, "%s left the match" % who)
		return
	var n: = 0
	if side == g.player_team:
		n = hand_over(g, side, Net.session.left_force)
	print("[net] %s left; %s plays on (%d of his units now the host's)" % [who, Game.TEAM_NAME[side], n])
	PlayLog.note("NET", "%s left; his side plays on, %d of his units handed to the host" % [who, n])



static func hand_over(g: Game, side: int, force: int) -> int:
	if side != g.player_team or force == g.player_force or CampaignUnit.forces_of(side) < 2:
		return 0
	var n: = 0
	for s in g.soldiers:
		if is_instance_valid(s) and int(s.team) == side and int(s.force) == force:
			s.force = g.player_force
			n += 1
	for v in g.vehicles:
		if is_instance_valid(v) and int(v.team) == side and int(v.get("force")) == force:
			v.force = g.player_force
			n += 1
	return n
