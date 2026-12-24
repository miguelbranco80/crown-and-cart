extends RefCounted
const Formation = preload("res://engine/formation.gd")
const Land = preload("res://engine/land.gd")
const Rules = preload("res://engine/rules.gd")
const DATA = Rules.DATA
const DT = 0.1
var land
var actors := {}
var serial := 0
var gold := [850, 850]
var income := [0, 0]
var kills := [0, 0]
var castles := []
var tick := 0
var winner := -1
var events := []
var missiles := []
var arrows := []


func _init(which = 0):
	land = Land.new(which)
	for side in 2:
		var home = land.homes[side]
		var sign_x = 1 - 2 * side
		castles.append(spawn("Castle", side, home))
		spawn("Cart", side, home + Vector2i(3, -2) * sign_x)
		for offset in [Vector2i(4, 1), Vector2i(4, 2), Vector2i(3, 3)]:
			spawn("Bow" if offset.x == 3 else "Pike", side, home + offset * sign_x)


func spawn(kind, side, p, building = false):
	serial += 1
	var d = DATA[kind]
	var u = {
		id = serial,
		kind = kind,
		side = side,
		pos = Vector2(p),
		hp = 10.0 if building else float(d.hp),
		left = float(d.time) if building else 0.0,
		queue = [],
		orders = [],
		repairing = false,
		work = 0.0,
		rally = null,
		mode = "harvest" if kind == "Cart" else "guard",
		goal = null,
		target = 0,
		column = null,
		mine = null,
		cargo = 0,
		loading = 0.0,
		face = 1 - 2 * side,
		walking = false,
		hit = 0.0,
		cool = 0.0
	}
	actors[serial] = u
	if d.has("radius"):
		land.block(p, d.radius, true)
	return u


func find(side, kind, ready = true):
	var found = []
	for u in actors.values():
		if u.side == side and u.kind == kind and (not ready or u.left <= 0):
			found.append(u)
	return found


func population(side):
	var count = 0
	for u in actors.values():
		if u.side == side:
			count += u.queue.size() if DATA[u.kind].has("radius") else 1
	return count


func capacity(side):
	return mini(60, 12 + 10 * find(side, "Farm").size())


func requirement(side, kind):
	var d = DATA[kind]
	var need = d.get("requires", d.get("from", ""))
	if need != "" and find(side, need).is_empty():
		return "Needs " + need
	if d.has("from") and population(side) >= capacity(side):
		return "Unit limit" if capacity(side) == 60 else "Build a farm"
	if gold[side] < d.cost:
		return "Need %d gold" % d.cost
	return ""


func placement(side, kind, p):
	var radius = DATA[kind].radius
	for t in land.cells(land.footprint(p, radius)):
		if not land.free_tile(t) or land.terrain.has(t) or land.mines.has(t):
			return "Ground blocked"
	var near = false
	for u in actors.values():
		var delta = (Vector2(p) - u.pos).abs()
		var r = DATA[u.kind].get("radius", 0)
		if maxf(delta.x, delta.y) < radius + r + 0.95:
			return "Ground occupied"
		if u.side == side and u.left <= 0 and DATA[u.kind].has("radius") and delta.length() <= 8 + r:
			near = true
	return "" if near else "Build closer to your base"


func build(side, kind, p):
	var error = requirement(side, kind)
	if error == "":
		error = placement(side, kind, p)
	if error == "":
		gold[side] -= DATA[kind].cost
		spawn(kind, side, p, true)
	return error


func train(side, kind, preferred = 0):
	var error = requirement(side, kind)
	if error != "":
		return error
	var sites = find(side, DATA[kind].from)
	var site = sites[0]
	for b in sites:
		if b.id == preferred and b.queue.size() < 5:
			site = b
			break
		if b.queue.size() < site.queue.size():
			site = b
	if site.queue.size() >= 5:
		return "Queue full"
	gold[side] -= DATA[kind].cost
	site.queue.append(kind)
	return ""


func cancel(site):
	if not site.queue.is_empty():
		gold[site.side] += DATA[site.queue.pop_back()].cost
		if site.queue.is_empty():
			site.work = 0


func production(b):
	if b.repairing and tick % 5 == 0 and gold[b.side] >= 3:
		gold[b.side] -= 3
		b.hp = minf(DATA[b.kind].hp, b.hp + 12)
		if b.hp >= DATA[b.kind].hp:
			b.repairing = false
	if b.left > 0:
		var d = DATA[b.kind]
		b.left = maxf(0, snappedf(b.left - DT, 0.01))
		b.hp = minf(d.hp, b.hp + DT * d.hp / d.time)
		if b.left == 0:
			events.append(["ready", b])
	elif not b.queue.is_empty():
		b.work = snappedf(b.work + DT, 0.01)
		var kind = b.queue.front()
		if b.work >= DATA[kind].time:
			var tile = Vector2i(b.pos) + Vector2i(0, DATA[b.kind].radius + 1)
			var unit = spawn(kind, b.side, land.nearest(tile))
			b.queue.pop_front()
			b.work = 0
			if b.rally != null and kind == "Cart":
				unit.mine = b.rally
			elif b.rally != null:
				unit.mode = "march"
				unit.goal = b.rally
			events.append(["ready", unit])


func travel(u, p, radius = -1):
	var step
	# Once a soldier leaves the shared column for its rank, keep following
	# the individual goal even when a detour leads away from the center.
	if u.column != null and u.mode in ["move", "march"] and u.target == 0:
		var threshold = maxf(6., Vector2(p).distance_to(Vector2(u.column)) + 1.35)
		if u.pos.distance_squared_to(Vector2(u.column)) <= threshold * threshold:
			u.column = null
	if radius < 0 and u.pos.distance_squared_to(Vector2(p)) <= 49 and land.clear_line(u.pos, Vector2(p)):
		step = Vector2(p)
	elif (
		u.column != null
		and u.mode in ["move", "march"]
		and u.target == 0
		and u.pos.distance_squared_to(Vector2(u.column)) > 36
		and land.free_tile(u.column)
	):
		step = land.next_step(u.pos, u.column, -1)
	else:
		step = land.next_step(u.pos, p, radius)
	var old = u.pos
	u.pos = u.pos.move_toward(step, DT * DATA[u.kind].speed)
	u.walking = u.pos != old
	if absf(u.pos.x - old.x) > 0.01:
		u.face = signf(u.pos.x - old.x)
	return u.pos == step and (radius >= 0 or step == Vector2(p))


# The two cart gates face the starting mines. Their approaches can be
# blocked by buildings, so keep the other walls available as a fallback.
func receiving_gates(b):
	var scale = 3 if b.side == 0 else -3
	return [Vector2i(b.pos) + Vector2i.RIGHT * scale, Vector2i(b.pos) + Vector2i.DOWN * scale]


func harvest(u):
	var tile = Vector2i(u.pos.round())
	if u.cargo > 0:
		var best = INF
		var dest = null
		var radius = -1
		for b in [castles[u.side]] + find(u.side, "Depot"):
			var point = Vector2i(b.pos)
			var margin = DATA[b.kind].radius
			if b.kind == "Castle":
				for gate in receiving_gates(b):
					if land.free_tile(gate):
						var cost = land.field(gate).get(tile, INF)
						if cost < best:
							dest = gate
							radius = -1
							best = cost
				if dest != null:
					continue
			var dist = land.field(point, margin).get(tile, INF)
			if dist < best:
				dest = point
				radius = margin
				best = dist
		if best == 0:
			gold[u.side] += u.cargo
			income[u.side] += u.cargo
			var counter = Vector2(dest)
			if radius < 0:
				counter += counter.direction_to(castles[u.side].pos) * .74
			else:
				var edge = u.pos - counter
				counter += edge * ((float(radius) + .16) / maxf(.1, maxf(absf(edge.x), absf(edge.y))))
			events.append(["gold", u, counter, u.cargo])
			u.cargo = 0
		elif dest != null:
			travel(u, dest, radius)
		return
	if u.mine == null or land.mines.get(u.mine, 0) <= 0 or not land.field(u.mine, 0).has(tile):
		u.loading = 0.0
		var best = INF
		u.mine = null
		for p in land.mines:
			if land.mines[p] > 0:
				var dist = land.field(p, 0).get(tile, INF)
				if dist < best:
					best = dist
					u.mine = p
	if u.mine == null:
		return
	# Dock at an open loading bay on any side of the mine.
	if land.field(u.mine, 0).get(tile, INF) == 0:
		u.loading += DT
		if u.loading >= 4:
			u.loading = 0.0
			u.cargo = mini(75, land.mines[u.mine])
			land.mines[u.mine] -= u.cargo
	else:
		travel(u, u.mine, 0)


func step():
	events.clear()
	if winner >= 0:
		return
	tick += 1
	resolve_missiles()
	if winner < 0:
		resolve_arrows()
	for u in actors.values():
		if u.hp <= 0 or winner >= 0:
			continue
		u.walking = false
		if DATA[u.kind].has("radius"):
			production(u)
		elif u.mode == "harvest":
			harvest(u)
		if u.hp > 0 and u.left <= 0 and (u.kind != "Cart" or u.mode == "move"):
			act(u)
		u.hit = maxf(0, u.hit - DT)
		u.cool = maxf(0, u.cool - DT)
	separate()


const MAX_ORDERS = 16


# Issue once per formation. Each member gets an independent slot at each
# waypoint, allowing a straggler to finish its route after a faster rider.
func arrangement(units, mode, p, shape = 0, facing = Vector2.ZERO, append = false):
	return Formation.plan(land, units, land.nearest(p), shape, facing, append, mode == "march")


func order(units, mode, p = null, target = 0, append = false, layout = {}):
	var full = false
	var center = null
	if mode in ["move", "march"]:
		if layout.is_empty():
			layout = arrangement(units, mode, p, 0, Vector2.ZERO, append)
		center = layout.get("center", land.nearest(p))
	for u in units:
		if mode == "harvest" and p == null and u.kind != "Cart":
			continue
		if DATA[u.kind].has("radius"):
			if u.kind == "Castle":
				u.rally = p if land.mines.get(p, 0) > 0 else null
			elif p != null and u.kind in ["Hall", "Stable", "Works"]:
				u.rally = land.nearest(p)
			continue
		if u.kind == "Cart" and mode in ["march", "attack"]:
			continue
		var command = {mode = mode, column = center, target = target, goal = p}
		if not layout.is_empty() and layout.slots.has(u.id):
			command.goal = layout.slots[u.id]
			command.facing = layout.facing
		if mode == "harvest" and u.kind != "Cart":
			command.mode = "march"
			command.goal = land.nearest(p)
		if append and u.mode in ["march", "move", "attack"] and mode != "hold":
			if u.orders.size() >= MAX_ORDERS:
				full = true
			else:
				u.orders.append(command)
		else:
			u.orders.clear()
			apply_command(u, command)
	return not full


func apply_command(u, command):
	u.erase("station")
	u.mode = command.mode
	u.heading = command.get("facing", Vector2.ZERO)
	u.column = command.column
	u.target = command.target
	u.goal = command.goal
	if u.kind == "Cart":
		u.loading = 0.
		if u.mode == "harvest":
			u.mine = u.goal


func next_order(u):
	while not u.orders.is_empty():
		var command = u.orders.pop_front()
		if command.mode == "attack" and not actors.has(command.target):
			continue
		apply_command(u, command)
		return
	# Keep a rank in order while other soldiers file through it.
	if u.mode in ["march", "move"] and u.kind != "Cart" and u.get("heading", Vector2.ZERO) != Vector2.ZERO:
		u.station = u.goal
	u.mode = "guard"
	u.target = 0
	u.column = null
	u.goal = null


func distance(u, v):
	var r = DATA[v.kind].get("radius", 0)
	return ((u.pos - v.pos).abs() - Vector2.ONE * r).max(Vector2.ZERO).length()


func acquire(u, reach):
	var best = INF
	var choice = null
	for v in actors.values():
		if u.side == v.side or absf(u.pos.x - v.pos.x) > reach + 2:
			continue
		var dist = distance(u, v)
		if dist > reach or dist < DATA[u.kind].get("minimum", 0.):
			continue
		var score = dist
		if DATA[v.kind].has("radius"):
			score += -6 if u.kind in ["Ram", "Onager"] else 2
		if score < best:
			choice = v
			best = score
	return choice


func strike(u, v):
	var d = DATA[u.kind]
	u.cool = d.delay
	if d.has("flight"):
		var shell = {
			source = u.id,
			side = u.side,
			kind = u.kind,
			from = u.pos,
			aim = v.pos,
			target_kind = v.kind,
			start = tick,
			steps = roundi(d.flight / DT)
		}
		missiles.append(shell)
		events.append(["launch", u, shell])
		return
	var amount = d.damage
	if u.kind == "Pike" and v.kind == "Rider":
		amount *= 2
	if u.kind == "Rider" and v.kind in ["Bow", "Cart", "Onager"]:
		amount *= 1.5
	if u.kind == "Ram" and not DATA[v.kind].has("radius"):
		amount = 6
	if d.reach > 3:
		var flight = clampi(roundi(distance(u, v) * .64), 2, 5)
		var shot = {
			source = u.id,
			side = u.side,
			kind = u.kind,
			from = u.pos,
			aim = v.pos,
			target = v.id,
			target_kind = v.kind,
			start = tick,
			steps = flight
		}
		arrows.append(shot)
		events.append(["loose", u, shot])
		return
	events.append(["strike", u, v])
	damage(u.side, v, amount)


# Archery is targeted. Resolve after a short draw and the travel time, so
# deaths and hit reactions coincide with the arrival of a visible shaft.
func resolve_arrows():
	for i in range(arrows.size() - 1, -1, -1):
		var shot = arrows[i]
		var target = actors.get(shot.target)
		if target:
			shot.aim = target.pos
		if tick < shot.start + 1 + shot.steps:
			continue
		arrows.remove_at(i)
		events.append(["pin", shot, target])
		if not target or target.side == shot.side:
			continue
		var amount = DATA[shot.kind].damage
		if target.kind == "Ram" or DATA[target.kind].has("radius"):
			amount *= .35
		damage(shot.side, target, amount)
		if winner >= 0:
			return


# Stones travel towards a fixed position. They stay in flight if the
# launcher is destroyed. Events carry values, never a dead actor reference.
func resolve_missiles():
	for i in range(missiles.size() - 1, -1, -1):
		var shell = missiles[i]
		if tick < shell.start + shell.steps:
			continue
		missiles.remove_at(i)
		events.append(["impact", shell])
		var d = DATA[shell.kind]
		for target in actors.values():
			if target.side == shell.side:
				continue
			var offset = (target.pos - shell.aim).abs()
			var wall = DATA[target.kind].get("radius", -1)
			var dist = (offset - Vector2.ONE * maxi(0, wall)).max(Vector2.ZERO).length()
			if dist > d.splash:
				continue
			var damage_scale = 1. if wall >= 0 else .59
			var amount = d.damage * damage_scale * (1. - .69 * dist / d.splash)
			damage(shell.side, target, amount)
			events.append(["bombard", target])
			if winner >= 0:
				return


func damage(side, v, amount):
	v.hp -= amount
	v.hit = 0.38
	if v.hp <= 0:
		events.append(["lost", v])
		kills[side] += 1
		actors.erase(v.id)
		if DATA[v.kind].has("radius"):
			land.block(Vector2i(v.pos), DATA[v.kind].radius, false)
		if v.kind == "Castle":
			winner = side


func act(u):
	var d = DATA[u.kind]
	var static_defense = d.has("radius")
	if static_defense and (not d.has("damage") or u.cool > 0):
		return
	if u.mode in ["march", "move"] and not land.free_tile(u.goal):
		u.goal = land.nearest(u.goal)
	if u.mode == "move":
		if travel(u, u.goal):
			next_order(u)
		return
	var v = actors.get(u.target)
	if v == null and u.mode == "attack":
		next_order(u)
		return
	if u.mode != "attack":
		var reach = d.reach if static_defense or u.mode == "hold" else maxf(5, d.reach + 0.6)
		if v == null or distance(u, v) > reach + 0.5 or (tick + u.id) % 8 == 0:
			v = acquire(u, reach)
			u.target = v.id if v else 0
	if v:
		u.erase("station")
		var dist = distance(u, v)
		if dist < d.get("minimum", 0.):
			# A close attacker can pin artillery. A march should still advance.
			if u.mode == "march":
				travel(u, u.goal)
			elif u.mode == "assault":
				travel(u, u.goal, 2)
			return
		if dist <= d.reach:
			if v.pos.x != u.pos.x:
				u.face = signf(v.pos.x - u.pos.x)
			if u.cool <= 0:
				strike(u, v)
		elif not static_defense and u.mode != "hold":
			travel(u, Vector2i(v.pos.round()), DATA[v.kind].get("radius", -1))
	elif u.mode == "guard" and u.has("station"):
		if not land.free_tile(u.station):
			u.erase("station")
		elif u.pos.distance_squared_to(Vector2(u.station)) > .0004:
			travel(u, u.station)
	elif u.mode == "assault":
		travel(u, u.goal, 2)
	elif u.mode == "march" and travel(u, u.goal):
		next_order(u)


# Soft separation allows two columns to pass each other on a bridge.
func separate():
	var buckets = {}
	for u in actors.values():
		if DATA[u.kind].has("radius"):
			continue
		var cell = Vector2i(u.pos.floor())
		for x in range(-1, 2):
			for y in range(-1, 2):
				for v in buckets.get(cell + Vector2i(x, y), []):
					var offset = u.pos - v.pos
					if offset.length_squared() >= 0.64:
						continue
					var force = .35
					if u.side == v.side and (u.has("station") or v.has("station")):
						force = .074
					var push = offset.normalized() * (0.8 - offset.length()) * force
					if push == Vector2.ZERO:
						push = Vector2(0.12, 0.08)
					if land.free_tile(Vector2i((u.pos + push).round())):
						u.pos += push
					if land.free_tile(Vector2i((v.pos - push).round())):
						v.pos -= push
		if not buckets.has(cell):
			buckets[cell] = []
		buckets[cell].append(u)


func refund(b):
	if b.kind == "Castle" or not DATA[b.kind].has("radius"):
		return 0
	var d = DATA[b.kind]
	return int(d.cost * 0.8) if b.left > 0 else floori(d.cost * 0.5 * b.hp / d.hp)


func sell(b):
	if b.kind == "Castle" or not DATA[b.kind].has("radius") or not actors.has(b.id):
		return false
	while not b.queue.is_empty():
		cancel(b)
	gold[b.side] += refund(b)
	actors.erase(b.id)
	land.block(Vector2i(b.pos), DATA[b.kind].radius, false)
	return true


func repair(b):
	if b.left > 0 or not DATA[b.kind].has("radius"):
		return
	if b.repairing or b.hp < DATA[b.kind].hp:
		b.repairing = not b.repairing
