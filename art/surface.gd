extends RefCounted
## Coordinates are the simulation's east and south axes. Height is shared by the
## landscape, the command cursor, articulated figures and construction sites.
const Kit = preload("res://art/mesh.gd")
const RES = 4
const BANK = -0.22
const MIN = Vector2i(-15, -15)
const MAX = Vector2i(75, 55)
const WIDTH = (MAX.x - MIN.x) * RES + 1
const DEPTH = (MAX.y - MIN.y) * RES + 1
var land
var noise = FastNoiseLite.new()
var roads = []
var heights = PackedFloat32Array()
var paths = PackedFloat32Array()
var patches = []


func _init(map):
	land = map
	noise.seed = 150 + land.index
	noise.frequency = 0.109
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_octaves = 3
	make_roads()
	heights.resize(WIDTH * DEPTH)
	paths.resize(WIDTH * DEPTH)
	for j in DEPTH:
		for i in WIDTH:
			var p = Vector2(MIN) + Vector2(i, j) / RES
			var x = j * WIDTH + i
			heights[x] = altitude(p)
			if p.x >= -1 and p.x < 61 and p.y >= -1 and p.y < 41:
				paths[x] = road(p)


func make_roads():
	for side in 2:
		# The roads leave the gate and rejoin the highway at the east wall.
		add_road(
			[
				Vector2(8, 20),
				Vector2(8, 23),
				Vector2(9.5, 23.6),
				Vector2(11.5, 22),
				Vector2(13, 20),
				Vector2(17, 19.5)
			],
			0.65,
			side
		)
		add_road(
			[Vector2(10, 20), Vector2(11, 20), Vector2(11.4, 17.6), Vector2(12, 16), Vector2(13, 15)],
			0.41,
			side
		)
		add_road([Vector2(8, 23), Vector2(7, 25), Vector2(7, 28)], 0.39, side)
		if land.index == 4:
			var fork = [Vector2(17., 19.5), Vector2(17., 14.), Vector2(19., 10.3)]
			for x in range(20, 41):
				fork.append(Vector2(x, land.woods_road(x)))
			fork.append(Vector2(42., 13.4))
			fork.append(Vector2(42., 19.5))
			add_road(fork, .623, side)
			add_road([Vector2(19., 10.3), Vector2(21., 8.)], .33, side)
		elif land.index == 5:
			add_road([Vector2(17., 19.5), Vector2(24., 19.5), Vector2(30., 19.5)], 1.18, side)
			add_road(
				[Vector2(16., 19.6), Vector2(18., 12.), Vector2(21., 8.7), Vector2(30., 8.7)], .454, side
			)
			add_road([Vector2(21., 8.7), Vector2(25., 6.), Vector2(26., 3.1), Vector2(30., 3.1)], .32, side)
			add_road([Vector2(21., 19.5), Vector2(23., 24.), Vector2(30., 24.)], .49, side)
			add_road([Vector2(21., 19.5), Vector2(22., 15.), Vector2(30., 15.)], .38, side)
		elif land.index == 2:
			for z in [7, 32]:
				add_road(
					[
						Vector2(17, 19.5),
						Vector2(16, lerpf(19.5, z, 0.6)),
						Vector2(19, z),
						Vector2(25, z + 0.4),
						Vector2(31, z)
					],
					0.56,
					side
				)
		else:
			add_road(
				[Vector2(17, 19.5), Vector2(21, 20.1), Vector2(26, 19.5), Vector2(30, 19.5)], 0.65, side
			)
		if land.index == 3:
			add_road(
				[
					Vector2(21, 20),
					Vector2(23.3, 17.8),
					Vector2(24., 16.),
					Vector2(24., 13.8),
					Vector2(22, 7)
				],
				.27,
				side
			)
		if land.index == 0:
			for z in [6.5, 32.5]:
				add_road(
					[
						Vector2(18, 19.5),
						Vector2(16.5, lerpf(19.5, z, 0.46)),
						Vector2(20, z),
						Vector2(30, z)
					],
					0.32,
					side
				)
	# Bounding boxes keep distant segments out of the sampling loop.
	for r in roads:
		r.append(Rect2(r[0], r[1] - r[0]).abs().grow(1.3))


func add_road(points, w, side):
	for i in points.size() - 1:
		var a = points[i]
		var b = points[i + 1]
		if side == 1:
			a = Vector2(59, 39) - a
			b = Vector2(59, 39) - b
		roads.append([a, b, w])


func road(p):
	var best = 0.0
	for r in roads:
		if r[3].has_point(p):
			var d = Geometry2D.get_closest_point_to_segment(p, r[0], r[1]).distance_to(p)
			best = maxf(best, 1.0 - smoothstep(0.06, r[2] + 0.34, d))
	return best


func signed_water(p: Vector2):
	return land.water_distance(p)


func cliff_weight(p):
	var cell = Vector2i(p.floor())
	var f = p - Vector2(cell)
	var a = float(land.terrain.get(cell) == "rock")
	var b = float(land.terrain.get(cell + Vector2i.RIGHT) == "rock")
	var c = float(land.terrain.get(cell + Vector2i.DOWN) == "rock")
	var d = float(land.terrain.get(cell + Vector2i.ONE) == "rock")
	return smoothstep(.39, 1., lerpf(lerpf(a, b, f.x), lerpf(c, d, f.x), f.y))


func bridge(p):
	return (
		land.index == 0
		and (absf(p.y - 6.5) < 1.0 or absf(p.y - 19.5) < 2.0 or absf(p.y - 32.5) < 1.0)
		and signed_water(p) < 0.65
	)


# Low knolls run across the open cavalry lanes of the Long March. The
# valley floor remains low and castle courtyards stay level.
func upland(d):
	var wind = d.x * .392 - d.y * .186
	var shoulder = smoothstep(1., 9., absf(d.y))
	var swale = .52 - .42 * cos(d.y * .423 + .73 * sin(d.x * .28))
	return (.66 * swale + shoulder * .31) * (.68 + .36 * cos(wind)) + .149 * cos(d.x * .312 + d.y * .129)


func altitude(p):
	var n = noise.get_noise_2d(p.x, p.y)
	var d = p - Vector2(29.5, 19.5)
	var edge = minf(29.5 - absf(d.x), 19.5 - absf(d.y))
	var h = n * 0.54 + 0.11 * sin(0.6 * p.x) * cos(p.y * 0.69)
	var home = minf(p.distance_to(Vector2(8, 20)), p.distance_to(Vector2(51, 19)))
	if land.index == 4:
		var active = smoothstep(6., 12., home)
		var waves = sin(d.x * .332) * sin(d.y * .28) + .59 * cos(d.x * .203 - d.y * .357)
		h += active * (.33 + .37 * waves)
	elif land.index == 5:
		h = .712 * h + .73 * upland(d) * smoothstep(1.2, 8., absf(d.x))
		h *= smoothstep(.37, 4.76, absf(d.x))
	if land.index == 3:
		h = .82 * h + upland(d) * 1.43
	h *= 0.09 + 0.91 * smoothstep(2.5, 9.5, home)
	if land.index == 3 and home < 6.:
		h *= smoothstep(2.6, 6., home)
	if edge < 0:
		h += smoothstep(0, 8, -edge) * (2.6 + n * 2.8)
	if land.index == 1 and absf(d.x) < 4.5:
		h += cliff_weight(p) * (.21 + .19 * n + .083 * smoothstep(3.6, .9, absf(d.x)))
	if land.index == 3 and absf(d.x) < 7.:
		h += cliff_weight(p) * smoothstep(7, 3, absf(d.x)) * (1.7 + 1.65 * n)
	var bank = signed_water(p)
	if bank < 3:
		var grain = noise.get_noise_2d(p.x * 5, p.y * 5) * 0.129
		h = lerpf(-1.02, 0.092, smoothstep(-.94, .165, bank + grain)) + h * smoothstep(0.55, 2.8, bank)
	return h


func sample(p: Vector2, grid: PackedFloat32Array):
	var loc = (p - Vector2(MIN)) * RES
	var i = clampi(floori(loc.x), 0, WIDTH - 2)
	var j = clampi(floori(loc.y), 0, DEPTH - 2)
	var k = j * WIDTH + i
	var x = clampf(loc.x - i, 0, 1)
	var y = clampf(loc.y - j, 0, 1)
	return lerpf(lerpf(grid[k], grid[k + 1], x), lerpf(grid[k + WIDTH], grid[k + WIDTH + 1], x), y)


func height(p: Vector2):
	if bridge(p):
		return 0.155 + 0.12 * (1.0 - smoothstep(-1.9, 0.65, signed_water(p)))
	return sample(p, heights)


func world(p: Vector2, offset = 0.0):
	return Vector3(p.x, height(p) + offset, p.y)


# Samples at tile edges are taken from the *same* height field on both
# sides. This lets the renderer reject whole patches outside the camera
# without introducing lighting seams or cracks in the road network.
const CHUNK = 10 * RES


func terrain_tiles():
	if not patches.is_empty():
		return patches
	for j in range(0, DEPTH - 1, CHUNK):
		for i in range(0, WIDTH - 1, CHUNK):
			patches.append(make_tile(i, j))
	return patches


func make_tile(left, top):
	var kit = Kit.new()
	for j in range(top, top + CHUNK + 1):
		for i in range(left, left + CHUNK + 1):
			var k = j * WIDTH + i
			var p = Vector2(MIN) + Vector2(i, j) / RES
			var x = heights[k - int(i > 0)] - heights[k + int(i < WIDTH - 1)]
			var z = heights[k - WIDTH * int(j > 0)] - heights[k + WIDTH * int(j < DEPTH - 1)]
			var norm = Vector3(x, 2.0 / RES, z).normalized()
			var mask = minf(minf(p.x + 0.5, 59.5 - p.x), minf(p.y + 0.5, 39.5 - p.y))
			var base = kit.vertices.size()
			kit.vertex(
				Vector3(p.x, heights[k], p.y),
				norm,
				Color(paths[k], 1.0 - smoothstep(0.0, 1.2, signed_water(p)), smoothstep(-2, 0, mask))
			)
			if i < left + CHUNK and j < top + CHUNK:
				var next = base + CHUNK + 1
				kit.indices.append_array(PackedInt32Array([base, base + 1, next, next, base + 1, next + 1]))
	return kit.mesh()


# The overlay follows the planks at a crossing but the riverbed stays submerged.
var elevation: ImageTexture


func ground_texture():
	if not elevation:
		var values = heights.duplicate()
		if land.index == 0:
			for j in range((5 - MIN.y) * RES, (35 - MIN.y) * RES):
				for i in range((23 - MIN.x) * RES, (36 - MIN.x) * RES):
					var p = Vector2(MIN) + Vector2(i, j) / RES
					if bridge(p):
						values[j * WIDTH + i] = height(p)
		var img = Image.create_from_data(WIDTH, DEPTH, false, Image.FORMAT_RF, values.to_byte_array())
		elevation = ImageTexture.create_from_image(img)
	return elevation
