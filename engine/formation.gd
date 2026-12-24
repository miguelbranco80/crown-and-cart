extends RefCounted
## The same slots feed the preview and the move order. The simulation only
## needs destination cells, so no persistent formation controller is needed.
const NAMES = ["Ranks", "Spread", "Wedge"]
const PRIORITY = {"Pike": 0, "Rider": 1, "Ram": 2, "Bow": 3, "Onager": 4, "Cart": 5}
const FACING = Vector2.RIGHT


static func plan(land, units, center, shape = 0, facing = Vector2.ZERO, append = false, march = false):
	var team = []
	var centroid = Vector2.ZERO
	for u in units:
		if not PRIORITY.has(u.kind) or (march and u.kind == "Cart"):
			continue
		var start = u.pos
		if append:
			var prior = u.orders.back() if not u.orders.is_empty() else u
			if prior.goal != null:
				start = Vector2(prior.goal)
		centroid += start
		team.append(u)
	if team.is_empty():
		return {}
	centroid /= team.size()
	if facing.length_squared() < .0001:
		facing = centroid.direction_to(Vector2(center))
		if facing == Vector2.ZERO:
			facing = FACING
	facing = facing.normalized()
	var lateral = facing.orthogonal()
	team.sort_custom(
		func(a, b):
			var pa = PRIORITY[a.kind]
			var pb = PRIORITY[b.kind]
			if pa != pb:
				return pa < pb
			var x = a.pos.dot(lateral)
			var y = b.pos.dot(lateral)
			return a.id < b.id if is_equal_approx(x, y) else x < y
	)
	var offsets = []
	var gap = 1.84 if shape == 1 else 1.
	var n = team.size()
	var columns = maxi(1, ceili(sqrt(n * 1.55)))
	if shape != 2 and n > 2:
		columns = mini(columns, ceili(n / 2.))
	var bound = Vector2.ZERO
	var row = 0
	while offsets.size() < n:
		var width = mini(row + 1 if shape == 2 else columns, n - offsets.size())
		for k in width:
			var q = Vector2(k - (width - 1) * .5, -row) * gap
			offsets.append(q)
			bound += q
		row += 1
	bound /= n
	var used = {}
	var slots = {}
	# Mark a connected patch around the destination. A soldier should never
	# stop on the wrong bank just because a slot is close in a straight line.
	var patch = neighborhood(land, center, n, shape)
	for i in n:
		var v = offsets[i] - bound
		var p = Vector2(center) + lateral * v.x + facing * v.y
		var cell = vacancy(p, used, patch, center)
		used[cell] = true
		slots[team[i].id] = cell
	return {slots = slots, facing = facing, center = center}


static func neighborhood(land, center, n, shape):
	var patch = {center: 0}
	if n == 1:
		return patch
	var queue = [center]
	var radius = ceili(sqrt(n) * (.69 if shape == 0 else 1.48 if shape == 1 else 1.19))
	var at = 0
	var desired = mini(land.SIZE.x * land.SIZE.y, n + 4)
	while at < queue.size():
		var tile = queue[at]
		at += 1
		if patch[tile] >= radius and patch.size() >= desired:
			break
		for dir in land.DIRS:
			var neighbor = tile + dir
			if not patch.has(neighbor) and land.free_tile(neighbor):
				patch[neighbor] = patch[tile] + 1
				queue.append(neighbor)
	return patch


static func vacancy(p, used, patch, center):
	var origin = Vector2i(p.round())
	if patch.has(origin) and not used.has(origin):
		return origin
	var best = center
	var score = INF
	for cell in patch:
		if used.has(cell):
			continue
		var delta = Vector2(cell) - p
		var d = delta.length_squared() + .132 * patch[cell] * patch[cell]
		if d < score:
			score = d
			best = cell
	return best
