extends RefCounted

const SIZE = Vector2i(60, 40)
const AREA = Rect2i(Vector2i.ZERO, SIZE)
const TITLES = ["Three Fords", "The Wolf's Pass", "Ambermere", "The Long March", "Blackwood", "King's Road"]
const NOTES = [
	"Three bridges divide the valley. Guard the crossings.",
	"Break through the ridge or ride around its flanks.",
	"A deep lake divides two rich mining roads.",
	"Open country rewards cavalry and wide formations.",
	"Split your army around the forest to raid the mines.",
	"Hold the arches or sweep around the outer piers."
]
const TIPS = [
	"Hold the bridges to control the valley.",
	"Ride around the ridge to flank enemy archers.",
	"Scout both roads around the lake.",
	"Cavalry can catch a retreating cart.",
	"Patrol both bends. Riders can turn the far corner unseen.",
	"A tower on the central road can cover more than one arch."
]
const PIERS = [6, 12, 17, 22, 27, 33]
const DIRS = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
var terrain := {}
var ruins := []
var occupied := {}
var routes := {}
var mines := {}
var homes := [Vector2i(8, 20), Vector2i(51, 19)]
var index: int


func _init(which: int):
	index = which
	for x in SIZE.x:
		for y in SIZE.y:
			var p = Vector2i(x, y)
			var d = Vector2(p) - Vector2(29.5, 19.5)
			match which:
				0:
					if water_distance(Vector2(p)) < 0:
						terrain[p] = "bridge" if y in [6, 7, 18, 19, 20, 21, 32, 33] else "water"
				1:
					if absf(d.x) < 2.4 + sin(y * 1.5) and absf(d.y) > 2 and absf(d.y) < 16:
						terrain[p] = "rock"
				2:
					if water_distance(Vector2(p)) < 0:
						terrain[p] = "water"
				3:
					if absf(d.x) < 6 and absf(d.y) > 14:
						terrain[p] = "rock"
				4:
					if thicket(p, d):
						terrain[p] = "pine"
				5:
					if x in [29, 30] and y >= PIERS[0] and y <= PIERS[-1]:
						terrain[p] = "pier" if y in PIERS else "arch"
					elif absf(d.x) < 5.5 and absf(d.x) > 2.5 and absf(d.y) < 10. and absf(d.y) > 5.2:
						if absf(d.y - 1.18 * d.x) < 2.66:
							terrain[p] = "rock"
	if which == 3:
		# A broken arch and a half-buried nave on each flank. The two
		# footprints always leave the road and both mining routes open.
		for p in [Vector2i(24, 15), Vector2i(35, 24)]:
			ruins.append(p)
			terrain[p + Vector2i.LEFT] = "ruin"
			terrain[p + Vector2i.RIGHT] = "ruin"
			terrain[p] = "arch"
	var woods = [Vector2i(3, 10), Vector2i(14, 31), Vector2i(20, 14), Vector2i(24, 3), Vector2i(6, 37)]
	if which == 3:
		woods = [Vector2i(12, 4), Vector2i(15, 35), Vector2i(2, 26)]
	if which == 4:
		woods = [Vector2i(4, 7), Vector2i(9, 35), Vector2i(16, 27), Vector2i(19, 4), Vector2i(22, 15)]
	if which == 5:
		woods = [Vector2i(4, 31), Vector2i(13, 4), Vector2i(20, 14), Vector2i(15, 34)]
	for tree in woods:
		for x in range(-3, 4):
			for y in range(-2, 3):
				var p = tree + Vector2i(x, y)
				if x * x + y * y * 2 <= 6 + (x + y * 3) % 4 and AREA.has_point(p) and not terrain.has(p):
					terrain[p] = "pine"
					terrain[mirror(p)] = "pine"
	var veins = [Vector2i(13, 15), Vector2i(7, 28), Vector2i(22, 7), Vector2i(21, 32)]
	if which == 4:
		veins = [Vector2i(13, 15), Vector2i(7, 28), Vector2i(21, 8), Vector2i(24, 29)]
	if which == 5:
		veins = [Vector2i(13, 15), Vector2i(7, 28), Vector2i(25, 6), Vector2i(26, 24)]
	for p in veins:
		mines[p] = 4500
		mines[mirror(p)] = 4500


# The two road centrelines share one definition with the terrain painter.
# Rotate the upper road by 180 degrees to get the lower one.
static func woods_road(x):
	return 10.4 + 1.56 * sin((x - 24.) * .355)


func thicket(p, d):
	if absf(d.x) > 10.:
		return false
	var t = p if d.x < 0 else mirror(p)
	var upper = absf(p.y - woods_road(p.x))
	var lower = absf(39. - p.y - woods_road(59. - p.x))
	if minf(upper, lower) < 2.17:
		return false
	var edge = .59 * sin(t.y * 1.113) + .86 * cos(t.y * .553)
	if absf(d.y) < 6.1 + edge and absf(d.x) < 6.25 + .95 * cos(t.y * 1.47):
		return true
	if absf(d.y) > 12. and absf(d.y) < 18.7 and absf(d.x) < 4.9 + edge:
		return true
	return absf(d.x) < 9.7 and absf(d.x) > 6.8 and absf(d.y) > 4.8 and absf(d.y) < 6.99 + edge


# Signed distance in grid units, negative inside the water. Both the
# simulation and the mesh generator classify banks with this same function.
func water_distance(p: Vector2) -> float:
	var d = p - Vector2(29.5, 19.5)
	if index == 0:
		return absf(d.x - 2.4 * sin(d.y * .25)) - 2.1
	if index == 2:
		return ((d / Vector2(11., 10.)).length() - 1.) * 10. - .4 * sin(p.x + p.y)
	return 50.


func mirror(p):
	return SIZE - Vector2i.ONE - p


func free_tile(p):
	return (
		AREA.has_point(p)
		and terrain.get(p, "bridge") in ["bridge", "arch"]
		and not occupied.has(p)
		and not mines.has(p)
	)


func footprint(p, radius):
	return Rect2i(p - Vector2i.ONE * radius, Vector2i.ONE * (2 * radius + 1))


func cells(rect):
	var result = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			result.append(Vector2i(x, y))
	return result


func block(p, radius, value):
	for t in cells(footprint(p, radius)):
		if value:
			occupied[t] = true
		else:
			occupied.erase(t)
	routes.clear()


func nearest(p):
	p = p.clamp(Vector2i.ZERO, SIZE - Vector2i.ONE)
	if free_tile(p):
		return p
	for radius in range(1, SIZE.x):
		for t in cells(footprint(p, radius)):
			if free_tile(t):
				return t
	return p


# Shared reverse flood. A building target seeds all open sides of its footprint.
func field(goal: Vector2i, radius: int = -1):
	var key = Vector3i(goal.x, goal.y, radius)
	if routes.has(key):
		return routes[key]
	var queue = []
	var distances = {}
	for p in cells(footprint(goal, radius + 1)):
		if free_tile(p):
			queue.append(p)
			distances[p] = 0
	var i = 0
	while i < queue.size():
		var p = queue[i]
		i += 1
		for dir in DIRS:
			var t = p + dir
			if not distances.has(t) and free_tile(t):
				distances[t] = distances[p] + 1
				queue.append(t)
	if routes.size() >= 64:
		routes.erase(routes.keys()[0])
	routes[key] = distances
	return distances


func next_step(pos: Vector2, goal: Vector2i, radius: int):
	var p = Vector2i(pos.round())
	var dist = field(goal, radius)
	var best = dist.get(p, 9999)
	var step = p
	for dir in DIRS:
		var t = p + dir
		if dist.get(t, 9999) < best:
			step = t
			best = dist[t]
	for x in [-1, 1]:
		for y in [-1, 1]:
			var t = p + Vector2i(x, y)
			if dist.get(t, 9999) < best and free_tile(p + Vector2i(x, 0)) and free_tile(p + Vector2i(0, y)):
				step = t
				best = dist[t]
	return Vector2(step)


# Sample the line including corner crossings before skipping the shared route.
func clear_line(a: Vector2, b: Vector2):
	var n = ceili(a.distance_to(b) * 2.5)
	var prev = Vector2i(a.round())
	for i in range(1, n + 1):
		var p = Vector2i(a.lerp(b, float(i) / n).round())
		if p == prev:
			continue
		if not free_tile(p):
			return false
		if p.x != prev.x and p.y != prev.y:
			if not free_tile(Vector2i(p.x, prev.y)) or not free_tile(Vector2i(prev.x, p.y)):
				return false
		prev = p
	return true
