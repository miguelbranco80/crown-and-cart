extends RefCounted
# The rival lord issues the same build, training and movement orders as a player.
const PLANS = [
	["Hall", Vector2i(-5, -3)],
	["Farm", Vector2i(-5, 2)],
	["Stable", Vector2i(0, 6)],
	["Tower", Vector2i(6, 1)],
	["Works", Vector2i(-5, 6)],
	["Farm", Vector2i(4, 6)],
	["Tower", Vector2i(6, -4)],
	["Farm", Vector2i(-5, -7)]
]
const LINEUP = ["Pike", "Bow", "Pike", "Rider", "Ram", "Bow", "Rider", "Ram", "Onager", "Pike"]
var side: int
var level: int
var next_wave: int
var recruited := 0
var raids := 0
var scouts := {}
const FLANK = [
	Vector2i(25, 6), Vector2i(26, 2), Vector2i(20, 7), Vector2i(23, 10), Vector2i(25, 11), Vector2i(24, 4)
]


func _init(difficulty = 1, team = 1):
	side = team
	level = difficulty
	next_wave = [1350, 960, 740][level]


func think(game):
	if game.winner >= 0 or game.tick % 10 != 0:
		return
	var home = game.land.homes[side]
	var enemy = game.castles[1 - side]
	var keep = game.castles[side]
	var army = []
	for u in game.actors.values():
		if u.side == side and u.kind in game.Rules.FIGHTERS:
			army.append(u)
	var defenders = {}
	if level > 0:
		defenders = sortie(game, army)
		raid_mines(game, army)
		if (
			level == 2
			and keep.hp < game.DATA.Castle.hp * 0.6
			and not keep.repairing
			and game.gold[side] > 200
		):
			game.repair(keep)
	if game.tick >= next_wave and army.size() >= 5:
		raids += 1
		next_wave = game.tick + [1050, 760, 550][level]
		for u in army:
			if scouts.has(u.id) or defenders.has(u.id):
				continue
			if u.kind in ["Ram", "Onager"]:
				game.order([u], "attack", null, enemy.id)
			else:
				u.mode = "assault"
				u.target = 0
				u.goal = Vector2i(enemy.pos)
	for u in army:
		if not scouts.has(u.id) and u.mode == "guard" and u.pos.distance_to(keep.pos) > 12:
			u.mode = "assault"
			u.goal = Vector2i(enemy.pos)
	var carts = game.find(side, "Cart").size() + keep.queue.size()
	if not carts:
		if game.land.mines.values().any(func(gold): return gold > 0):
			restart_trade(game)
		return
	if carts < [1, 2, 3][level] and game.tick > 100:
		game.train(side, "Cart")
	var built = {}
	for i in PLANS.size():
		var kind = PLANS[i][0]
		built[kind] = built.get(kind, 0) + 1
		if game.find(side, kind, false).size() >= built[kind]:
			continue
		if i >= 3 and recruited < 3 or i >= 5 and recruited < 8:
			break
		if level == 0 and i == 6:
			break
		var p = home + PLANS[i][1] * (1 - 2 * side)
		if game.requirement(side, kind) == "":
			for delta in [
				Vector2i.ZERO,
				Vector2i.LEFT,
				Vector2i.RIGHT,
				Vector2i.DOWN,
				Vector2i.UP,
				Vector2i(-2, 0),
				Vector2i(2, 0),
				Vector2i(0, 2),
				Vector2i(0, -2),
				Vector2i(-3, -2),
				Vector2i(3, 2),
				Vector2i(-3, 2),
				Vector2i(3, -2),
				Vector2i(-4, -4),
				Vector2i(4, 4)
			]:
				if game.build(side, kind, p + delta) == "":
					return
		if i == 0 or (i == 4 and recruited >= 6) or game.population(side) >= game.capacity(side):
			return
		break
	if game.tick % [100, 50, 30][level] == 0 and army.size() < [14, 22, 32][level]:
		var kind = LINEUP[recruited % LINEUP.size()]
		if game.find(side, game.DATA[kind].from).is_empty():
			kind = "Pike"
		if game.train(side, kind) == "":
			recruited += 1


# Route light cavalry past the main clash. The rival knows the geography,
# but riders must get within sight before they can target a cart.
func raid_mines(game, army):
	for id in scouts.keys():
		if not game.actors.has(id):
			scouts.erase(id)
	var flank = FLANK[game.land.index]
	var mine = Vector2i(13, 15)
	if side == 0:
		flank = game.land.mirror(flank)
		mine = game.land.mirror(mine)
	for u in army:
		if u.kind != "Rider":
			continue
		if not scouts.has(u.id):
			if scouts.size() >= level or game.tick < next_wave - 160 or u.mode != "guard":
				continue
			scouts[u.id] = "flank"
			game.order([u], "move", flank)
		if scouts[u.id] == "flank" and u.pos.distance_to(Vector2(flank)) < 1.2:
			scouts[u.id] = "mine"
			game.order([u], "march", mine)
		if scouts[u.id] == "mine":
			for cart in game.find(1 - side, "Cart"):
				if game.Rules.sees(u, cart.pos):
					scouts[u.id] = "pursue"
					game.order([u], "attack", null, cart.id)
					break
		if u.mode == "guard":
			scouts.erase(u.id)
			u.mode = "assault"
			u.goal = game.land.homes[1 - side]


# A cart raid hurts. Recover using actual queue refunds or sales, with
# a dry run first so a penniless lord never dismantles the whole base.
func restart_trade(game):
	var needed = game.DATA.Cart.cost - game.gold[side]
	var space = game.capacity(side) - game.population(side)
	var remove = []
	var refunds = []
	for kind in ["Works", "Stable", "Hall"]:
		for site in game.find(side, kind):
			for i in range(site.queue.size() - 1, -1, -1):
				if needed <= 0 and space > 0:
					break
				needed -= game.DATA[site.queue[i]].cost
				space += 1
				refunds.append(site)
	if space <= 0:
		return false
	if needed > 0:
		for kind in ["Depot", "Tower", "Works", "Stable", "Hall"]:
			for site in game.find(side, kind, false):
				if needed <= 0:
					break
				if game.refund(site) == 0:
					continue
				remove.append(site)
				needed -= game.refund(site)
			if needed <= 0:
				break
	if needed > 0:
		return false
	for site in refunds:
		game.cancel(site)
	for site in remove:
		game.sell(site)
	return game.train(side, "Cart") == ""


# A small relief party can break a siege without calling the whole army home.
# Only threats in the castle's sight count. The rest of an outgoing wave
# keeps marching, and raiders assigned to the far mines stay on that mission.
func sortie(game, army):
	var keep = game.castles[side]
	var targets = []
	var at_risk = game.find(side, "Cart")
	for v in game.actors.values():
		if v.side == side or not game.Rules.sees(keep, v.pos):
			continue
		var priority = 0
		if v.kind == "Onager":
			priority = 4
		elif v.kind == "Ram":
			priority = 3
		elif v.kind in ["Rider", "Bow", "Pike"]:
			if at_risk.any(func(c): return c.pos.distance_squared_to(v.pos) < 14.):
				priority = 2
			elif v.pos.distance_squared_to(keep.pos) < 36.:
				priority = 1
		if priority > 0:
			targets.append([v, priority * 20. - keep.pos.distance_to(v.pos)])
	targets.sort_custom(func(a, b): return a[1] > b[1])
	var reserved = {}
	var guards = []
	for u in army:
		if u.kind not in ["Rider", "Pike", "Bow"] or scouts.has(u.id):
			continue
		if u.mode == "attack":
			var threat = game.actors.get(u.target)
			if not threat or not game.Rules.sees(keep, threat.pos):
				game.order([u], "march", Vector2i(keep.pos))
		if u.pos.distance_squared_to(keep.pos) < 144.:
			guards.append(u)
	for slot in range(level + 1):
		if targets.is_empty() or guards.is_empty():
			break
		var target = targets[slot % targets.size()][0]
		var best = INF
		var choice = null
		for guard in guards:
			var time = (
				maxf(0., guard.pos.distance_to(target.pos) - game.DATA[guard.kind].reach)
				/ game.DATA[guard.kind].speed
			)
			if guard.kind == "Rider" and target.kind in ["Onager", "Bow"]:
				time -= 2.
			if guard.kind == "Pike" and target.kind == "Rider":
				time -= 2.
			if guard.kind == "Bow" and target.kind == "Ram":
				time += 4.
			if time < best:
				best = time
				choice = guard
		guards.erase(choice)
		reserved[choice.id] = true
		game.order([choice], "attack", null, target.id)
	return reserved
