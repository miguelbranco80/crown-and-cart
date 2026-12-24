extends RefCounted
const Trees = preload("res://art/foliage.gd")
const RES = 12
var surface
var rng = RandomNumberGenerator.new()
var library = {}
var groups = {}
var wear_map: Image
var wear_texture: ImageTexture
var footprints = {}
var permanent: Image
var season: int
var crowns = []
var imprints = []
var buildings = []


func stamp(img, p, diameter, shadow, dirt, square = false):
	var key = Vector4i(roundi(diameter * RES), roundi(shadow * 100), roundi(dirt * 100), int(square))
	var size = key.x
	if size < 1:
		return
	if not footprints.has(key):
		var tile = Image.create(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var offset = (Vector2(x + .5, y + .5) / size - Vector2.ONE * .5).abs() * 2.
				var t = (
					offset.length()
					if not square
					else lerpf(maxf(offset.x, offset.y), offset.length(), .176)
				)
				var f = 1. - smoothstep(.42 if square else .05, 1., t)
				tile.set_pixel(x, y, Color(shadow, dirt, 1., f))
		footprints[key] = tile
	img.blend_rect(
		footprints[key],
		Rect2i(0, 0, size, size),
		Vector2i(((p + Vector2(.5, .5)) * RES - Vector2.ONE * size * .5).round())
	)


func refresh(actors = null):
	if actors != null:
		buildings = actors
	wear_map = permanent.duplicate()
	for mark in imprints:
		stamp(wear_map, mark[0], mark[1] * 1.38, .26, 1.)
	for u in buildings:
		if u.kind not in ["Hall", "Farm", "Castle", "Stable", "Works", "Tower", "Depot"]:
			continue
		var width = 6.9 if u.kind == "Castle" else 2. if u.kind == "Tower" else 4.38
		stamp(wear_map, u.pos, width, .89, 1.0, true)
	wear_texture.update(wear_map)


func register(name, kind, c, extra = false):
	var mesh = Trees.new(library.size() + 112)
	match kind:
		"fir":
			mesh.fir(c, extra)
		"oak":
			mesh.oak(c)
		"bush":
			mesh.bush(c)
		"rock":
			mesh.crag(c, extra)
		"pebble":
			mesh.pebble(c)
		"grass":
			mesh.blades(c, extra)
		"reeds":
			mesh.reed()
	library[name] = mesh.mesh()


func put(name, p, size, h = 0.0, ao = 0.0, flatten = 1.0):
	var pt = surface.world(p, h)
	var basis = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * flatten, size))
	var key = Vector2i((p / (5. if name in ["spruce", "pine", "oak", "broadleaf"] else 9.)).floor())
	if not groups.has(key):
		groups[key] = {}
	if not groups[key].has(name):
		groups[key][name] = []
	groups[key][name].append(Transform3D(basis, pt))
	if ao > 0:
		stamp(permanent, p, size * ao, .83, .19)


func paint(stage):
	surface = stage.surface
	season = surface.land.index
	rng.seed = 731 + season
	permanent = Image.create(60 * RES, 40 * RES, false, Image.FORMAT_RGBA8)
	permanent.fill(Color.BLACK)
	register("pine", "fir", Color("235c40"), season == 1)
	register("spruce", "fir", Color("326449"))
	register(
		"broadleaf",
		"oak",
		[
			Color("759332"),
			Color("486d3a"),
			Color("cd6421"),
			Color("b09b31"),
			Color("598d26"),
			Color("99a142")
		][season]
	)
	register(
		"oak",
		"oak",
		[
			Color("538538"),
			Color("528555"),
			Color("eb9e29"),
			Color("86963a"),
			Color("537228"),
			Color("c9a451")
		][season]
	)
	register(
		"briar",
		"bush",
		Color("6a8d84") if season == 1 else Color("799432") if season != 2 else Color("cd7436")
	)
	register("shrub", "bush", Color("527168") if season == 1 else Color("4d7527"))
	register("shale", "rock", Color("606574") if season == 1 else Color("82664d"), season == 1)
	register("rock", "rock", Color("616a78") if season == 1 else Color("a19582"), season == 1)
	register("pebble", "pebble", Color("a59782"))
	register("grass", "grass", Color("a4bb49") if season != 3 else Color("f1bd51"))
	register("flowers", "grass", Color("7e953e"), true)
	register("reeds", "reeds", Color.WHITE)
	for coord in surface.land.terrain:
		var tile = surface.land.terrain[coord]
		var p = Vector2(coord)
		if tile == "pier":
			stamp(permanent, p, 2.89, .95, .427)
		if tile == "ruin":
			stamp(permanent, p, 2.15, .79, .451)
		if tile == "pine":
			tree(p)
		if tile == "rock":
			if season == 1:
				stamp(permanent, p, 2.14, .78, .054)
				continue
			var ledge = .51 + .55 * surface.noise.get_noise_2d(p.x * 2.31, p.y * 2.76)
			var shoulder = smoothstep(2.1, 5.6, absf(p.y - 19.5))
			put("shale", p, rng.randf_range(.859, 1.37), -.116, 2.4, .86 + ledge * shoulder * 1.885)
			put("rock", p + Vector2(.37, .37), .586, -.091, 1.84)
	for y in range(-7, 47):
		for x in range(-7, 67):
			if x >= 0 and x < 60 and y >= 0 and y < 40:
				continue
			var v = Vector2(x, y)
			if surface.signed_water(v) > 1. and rng.randf() < .61:
				tree(v)
	for p in surface.land.mines:
		stamp(permanent, Vector2(p), 3.37, .88, 1.)
	for i in 23200:
		var p = Vector2(rng.randf() * 60, rng.randf() * 40)
		var tile = surface.land.terrain.get(Vector2i(p.round()), "")
		if tile == "bridge" or surface.bridge(p):
			continue
		var edge = surface.signed_water(p)
		if (
			season == 0
			and edge < 1.11
			and (absf(p.y - 6.5) < 1.24 or absf(p.y - 19.5) < 2.26 or absf(p.y - 32.5) < 1.26)
		):
			continue
		if edge < -.15:
			continue
		if edge < .52:
			if rng.randf() < .32:
				put("reeds", p, rng.randf_range(.65, 1.16))
			elif rng.randf() < .58:
				put("pebble", p, rng.randf_range(.074, .337), -.02, 2.21)
			continue
		var path = surface.sample(p, surface.paths)
		if tile in ["rock", "pier"]:
			continue
		if path > .36:
			if rng.randf() < .39:
				put("pebble", p, rng.randf_range(.034, .107), -.002, .0, .417)
			continue
		var patch = surface.noise.get_noise_2d(p.x * 3.75, p.y * 3.75)
		var c = rng.randf()
		if c < .022 and patch > .11:
			put("briar" if c < .009 else "shrub", p, rng.randf_range(.48, 1.07), -.023, 1.1)
		elif c < .069 and patch < -.12:
			put("pebble", p, rng.randf_range(.077, .286), -.015, 2.08, .79)
		elif c < .24 and patch > .07:
			put("flowers", p, rng.randf_range(.62, 1.03))
		elif patch > -.1 or c < .31:
			put("grass", p, rng.randf_range(.47, 1.137))
	if season == 3:
		cropland()
	if season == 4:
		preload("res://art/woodland.gd").new().plant(self)
	wear_texture = ImageTexture.create_from_image(permanent)
	stage.mats.earth.set_shader_parameter("wear", wear_texture)
	var botanical = Trees.material(stage.grain, stage.mats.model.get_shader_parameter("vision"))
	botanical.set_shader_parameter("wear", wear_texture)
	botanical.set_shader_parameter("season", float(season))
	stage.mats["leaves"] = botanical
	for chunk in groups.values():
		for name in chunk:
			var transforms = chunk[name]
			var batch = MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = library[name]
			batch.instance_count = transforms.size()
			for idx in transforms.size():
				batch.set_instance_transform(idx, transforms[idx])
			var draw = MultiMeshInstance3D.new()
			draw.multimesh = batch
			draw.material_override = botanical
			if name in ["flowers", "grass", "reeds", "pebble", "shrub", "briar", "corn", "oats", "poppy"]:
				draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stage.fixed.add_child(draw)
	groups.clear()


func tree(pos):
	var p = pos + Vector2(rng.randf_range(-.28, .28), rng.randf_range(-.28, .28))
	var scale = rng.randf_range(.68, 1.21)
	var k = rng.randf()
	var palette = ["pine", "spruce", "oak", "broadleaf"]
	if season == 2:
		palette = ["broadleaf", "oak", "broadleaf", "spruce"]
	if season == 4:
		palette = ["spruce", "pine", "oak", "broadleaf"]
		if surface.land.AREA.has_point(Vector2i(p.round())):
			scale *= 1.259
	if season == 1:
		palette = ["pine", "pine", "spruce", "pine"]
	var tree_kind = palette[int(k * 4)]
	if (
		not surface.land.AREA.has_point(Vector2i(p.round()))
		and tree_kind in ["broadleaf", "oak"]
		and k > .71
	):
		tree_kind = "spruce"
	if (
		season == 2
		and tree_kind in ["broadleaf", "oak"]
		and surface.land.AREA.has_point(Vector2i(p.round()))
	):
		crowns.append(surface.world(p, scale * 1.91))
	put(tree_kind, p, scale, -.039, 2.76)
	if rng.randf() < .6:
		put("briar", p + Vector2(.34, .41), .87, -.04, .81)


func cropland():
	var grain = preload("res://art/corn.gd")
	for name in ["corn", "oats", "poppy"]:
		var kit = grain.new(516 + library.size())
		if name == "poppy":
			kit.poppies()
		else:
			kit.tuft(name == "corn")
		library[name] = kit.mesh()
	var wind = FastNoiseLite.new()
	wind.seed = 1653
	wind.frequency = .191
	wind.fractal_octaves = 2
	for j in 14000:
		var p = Vector2(rng.randf() * 60., rng.randf() * 40.)
		var tile = Vector2i(p.round())
		if surface.land.terrain.has(tile) or surface.land.mines.has(tile):
			continue
		if surface.sample(p, surface.paths) > .126:
			continue
		var shade = wind.get_noise_2d(p.x, p.y * .72)
		var swath = .48 * cos(p.y * 1.27 + p.x * .41) + .56 * shade
		var patch = smoothstep(.016, .491, shade + swath * .325)
		if patch < .28:
			continue
		var scale = rng.randf_range(.57, 1.16) * (.39 + patch * .67)
		var scatter = rng.randf()
		var style = "corn" if scatter > .19 else "oats" if scatter > .04 else "poppy"
		put(style, p, scale)
