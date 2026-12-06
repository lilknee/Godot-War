class_name SandboxNet
extends RefCounted



















const DROP: = "@sandbox_drop"
const GOAL: = "@sandbox_goal"
const SQUAD: = "@sandbox_squad"
const PRESET: = "@sandbox_preset"


const LAYER: = "@sandbox_layer"

static var taken: = 0
static var refused: = 0



static func send(game: Node, fn: String, args: Array) -> bool:
	var ng = game.get("net_game") if game != null else null
	if ng == null or ng.command == null:
		return false
	return ng.command.send_sandbox(fn, args)



static func squad_spec(picks: Array) -> String:
	var parts: = PackedStringArray()
	for p in picks:
		if p is Array and (p as Array).size() == 2 and p[0] is Dictionary:
			parts.append("%d:%d" % [int(p[0].kind), int(p[1])])
	return ",".join(parts)



static func drop_args(card: Dictionary, at: Vector3, n: int, r: float) -> Array:
	return [int(card.get("hull", -1)) if not card.is_empty() else -2, int(card.get("kind", -1)), 
		at, n, r]



static func host_call(game: Game, team: int, fn: String, args: Array) -> void :
	var sb: Sandbox = game.sandbox
	if sb == null or not game.human_team(team) or team < 0 or team >= game.cfg.teams:
		refused += 1
		return
	match fn:
		DROP:
			if args.size() != 5 or not (args[2] is Vector3):
				refused += 1
				return
			var at: Vector3 = args[2]
			if not sb._hand_refusal(at).is_empty():
				refused += 1
				return
			var card: = {}
			var row: = int(args[0])
			var kind: = int(args[1])
			if row != -2:
				card = _card(game, team, row, kind)
				if card.is_empty():
					refused += 1
					return
			var was: = sb.side
			sb.side = team
			var made: Array = []
			var n: = int(args[3])
			var r: = float(args[4])
			if r > 0.0:
				made = sb.hand.scatter(team, card, at, r)
			elif card.is_empty() or n < 0:
				if not sb.fighting() and not sb.is_placed(team) and Sandbox._live(sb.units[team]).is_empty():
					sb.place(at)
				else:
					made = sb.hand.drop_rest(team, at)
			else:
				made = sb.hand.drop(team, card, at, clampi(n, 1, 500))
			if sb.fighting():
				sb._release_live(made)
			sb.side = was
			taken += 1
			sb._draw()
			sb._refresh()
		SQUAD:
			if args.size() != 2 or not (args[0] is String) or not (args[1] is Vector3):
				refused += 1
				return
			var at2: Vector3 = args[1]
			if not sb._hand_refusal(at2).is_empty():
				refused += 1
				return
			var picks: Array = []
			for part in String(args[0]).split(",", false):
				var kv: = part.split(":")
				if kv.size() != 2:
					continue
				var card2: = _card(game, team, -1, int(kv[0]))
				if card2.is_empty():
					refused += 1
					return
				picks.append([card2, clampi(int(kv[1]), 0, SquadBook.CAP)])
			if picks.is_empty():
				refused += 1
				return
			var was2: = sb.side
			sb.side = team
			var put: Array = sb.hand.squad(team, picks, at2)
			if sb.fighting():
				sb._release_live(put)
			sb.side = was2
			taken += 1
			sb._draw()
			sb._refresh()
		PRESET:
			if args.size() != 2 or not (args[0] is String) or not (args[1] is Vector3):
				refused += 1
				return
			var at3: Vector3 = args[1]
			if not sb._hand_refusal(at3).is_empty():
				refused += 1
				return
			var pc: = SandboxSquadCards.card_of(team, String(args[0]))
			if pc.is_empty():
				refused += 1
				return
			var was3: = sb.side
			sb.side = team
			var put3: Array = sb.hand.preset(team, int(pc.def), at3)
			if sb.fighting():
				sb._release_live(put3)
			sb.side = was3
			taken += 1
			sb._draw()
			sb._refresh()
		LAYER:
			if sb.build == null:
				refused += 1
				return
			sb.build.host_layer()
			taken += 1
		LAYER:
			if sb.build == null:
				refused += 1
				return
			sb.build.host_layer()
			if not sb.fighting():
				NetSandboxBuild.layers_asked += 1
			taken += 1
		GOAL:
			if args.size() != 1:
				refused += 1
				return
			var k: = int(args[0])
			if k != SandboxGoals.Kind.ATTACK and k != SandboxGoals.Kind.HOLD:
				refused += 1
				return
			SandboxGoals.set_kind(game.cfg, team, k)
			if sb.fighting():
				sb._goal_live(team)
			taken += 1
			sb._refresh()
		_:
			refused += 1



static func _card(game: Game, team: int, row: int, kind: int) -> Dictionary:
	for c in AutoBattle.cards(Game.faction_of(team), true):
		if (row >= 0 and int(c.hull) == row) or (row < 0 and int(c.hull) < 0 and int(c.kind) == kind):
			return c
	return {}
