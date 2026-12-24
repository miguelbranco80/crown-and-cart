extends Node3D
const Surface = preload("res://art/surface.gd")
const Kit = preload("res://art/mesh.gd")
const Valley = preload("res://art/valley.gdshader")
const Model = preload("res://art/model.gdshader")
const River = preload("res://art/river.gdshader")
var cam = Camera3D.new()
var sky = preload("res://art/daylight.gd").new()
var sun = DirectionalLight3D.new()
var climate = preload("res://art/climate.gd").new()
var surface
var lens
var sightlines
var pasture
var markers = preload("res://art/markers.gd").new()
var effects = preload("res://art/effects.gd").new()
var company = preload("res://art/company.gd").new()
var grain
var mats = {}
var last_focus = []
var groves = []
var fixed = Node3D.new()
var quality = 2
var yaw = deg_to_rad(29)
var pitch = deg_to_rad(39)
var pixels = 66.0
var aim = Vector2.ZERO
var center = Vector2(500, 365)
var right = Vector2.RIGHT
var down = Vector2.DOWN


func _ready():
	add_child(sky)
	add_child(climate)
	add_child(fixed)
	add_child(company)
	add_child(effects)
	add_child(markers)
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.1
	cam.far = 110.0
	cam.current = true
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1b292e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c8d9fb")
	env.ambient_light_energy = 0.52
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	cam.environment = env
	add_child(sun)
	sun.light_color = Color("ffe5be")
	sun.light_energy = 0.85
	sun.rotation_degrees = Vector3(-43, -58, 0)
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.93
	sun.shadow_bias = 0.028
	sun.shadow_normal_bias = 0.78
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 78
	sun.light_angular_distance = 0.85
	var tex = FastNoiseLite.new()
	tex.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	tex.frequency = 0.093
	tex.fractal_octaves = 4
	tex.seed = 911
	var img = tex.get_seamless_image(384, 384)
	img.generate_mipmaps()
	grain = ImageTexture.create_from_image(img)


func start(source, mask):
	for child in fixed.get_children():
		child.free()
	surface = source
	var season = surface.land.index
	sun.light_color = [
		Color("ffe5be"), Color("fbeae4"), Color("ffdfa7"), Color("ffe9b8"), Color("ffe4a3"), Color("fff0ce")
	][season]
	sun.light_energy = [.85, .694, .819, .814, .914, .901][season]
	cam.environment.ambient_light_color = [
		Color("c8d9fb"), Color("bad7fa"), Color("e8d0d6"), Color("c4d7ec"), Color("98bfc7"), Color("ded4e9")
	][season]
	sun.rotation_degrees = Vector3([-43., -34., -31., -52., -32., -47.][season], -58., 0.)
	for pair in [
		["earth", Valley],
		["model", Model],
		["water", River],
		["ghost", preload("res://art/ghost.gdshader")]
	]:
		var mat = ShaderMaterial.new()
		mat.shader = pair[1]
		mat.set_shader_parameter("grain", grain)
		mat.set_shader_parameter("vision", mask)
		mat.set_shader_parameter("season", float(surface.land.index))
		mats[pair[0]] = mat
	mats.water.set_shader_parameter("reflections", quality > 0)
	mats.earth.set_shader_parameter("soil_grain", preload("res://art/soil.png"))
	markers.reset(self)
	for patch in surface.terrain_tiles():
		var earth = MeshInstance3D.new()
		earth.mesh = patch
		earth.material_override = mats.earth
		earth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fixed.add_child(earth)
	if surface.land.index in [0, 2]:
		make_river()
		var wetlands = preload("res://art/wetlands.gd").new(850 + season)
		wetlands.make(surface)
		wetlands.attach(fixed, mats.model, "Water lilies", false)
	pasture = preload("res://art/pasture.gd").new()
	pasture.paint(self)
	preload("res://art/highlands.gd").new(707).install(self)
	preload("res://art/abbey.gd").new(1151).install(self)
	preload("res://art/aqueduct.gd").new(2026).install(self)
	var spans = preload("res://art/crossings.gd").new()
	spans.make(surface)
	spans.attach(fixed, mats.model, "Crossings")
	last_focus.clear()
	groves.clear()
	for b in fixed.get_children():
		if b is MultiMeshInstance3D:
			var box = b.get_aabb()
			groves.append([b, box.get_center(), box.size.length() * .5])
	mats.troops = mats.model.duplicate()
	sightlines = preload("res://art/sightlines.gd").new(self)
	sky.begin(self)
	climate.begin(self)
	company.reset(self)
	effects.reset(self)


func make_river():
	var b = Kit.new()
	for j in range(-28, 188):
		for i in range(60, 180):
			var p = Vector2(i, j) / 4.0
			if surface.signed_water(p) > 0.8:
				continue
			var k = b.vertices.size()
			for off in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
				var v = p + off * 0.25
				var bank = 1.0 - smoothstep(0.0, 1.1, -surface.signed_water(v))
				b.vertex(Vector3(v.x, Surface.BANK, v.y), Vector3.UP, Color(bank, 0, 0))
			b.indices.append_array(PackedInt32Array([k, k + 1, k + 2, k + 2, k + 1, k + 3]))
	b.attach(fixed, mats.water, "River", false)


func perspective(enabled):
	if enabled == (lens != null):
		return
	if enabled:
		lens = preload("res://art/lens.gd").new()
		lens.open(self)
	else:
		lens.close(self)
		sun.directional_shadow_max_distance = 78.
		lens = null
	last_focus.clear()


func focus(pos: Vector2, zoom: float):
	var request = [pos, zoom, yaw, pitch, center]
	if last_focus == request:
		return
	last_focus = request
	aim = pos
	pixels = 66.0 * zoom
	right = Vector2(cos(yaw), -sin(yaw))
	down = Vector2(sin(yaw), cos(yaw))
	var mid = pos + plane_delta(Vector2(640, 360) - center)
	cam.size = 720.0 / pixels
	if mats.has("water"):
		mats.water.set_shader_parameter("bearing", down)
		mats.water.set_shader_parameter("water_scale", sin(pitch) / cam.size)
	var dir = Vector3(down.x * cos(pitch), sin(pitch), down.y * cos(pitch))
	if lens:
		lens.aim(self, dir)
		trim()
		return
	cam.position = Vector3(mid.x, 0, mid.y) + dir * 44.0
	cam.look_at(Vector3(mid.x, 0, mid.y), Vector3.UP)
	# Keep the shadow map tight on the board, including elevated scenery
	# above the top edge which can cast a shadow onto the visible ground.
	var depth = clampf(cam.size * .5 / tan(pitch) + 9., 11., 40.)
	cam.near = 44. - depth
	cam.far = 44. + depth
	trim()


func on_stage(world: Vector3, radius: float):
	if lens:
		return lens.visible(cam, world, radius)
	var p = project(world)
	var border = radius * pixels
	return p.x >= -border and p.x <= 1280. + border and p.y >= -border and p.y <= 720. + border


func trim():
	for group in groves:
		group[0].visible = on_stage(group[1], group[2] + 2.8)


func plane_delta(screen: Vector2):
	return (right * screen.x + down * screen.y / sin(pitch)) / pixels


func project(v: Vector3):
	if lens:
		return lens.project(cam, v)
	var delta = Vector2(v.x, v.z) - aim
	return center + Vector2(delta.dot(right), delta.dot(down) * sin(pitch) - v.y * cos(pitch)) * pixels


func pick_ground(screen: Vector2):
	var flat = aim + plane_delta(screen - center)
	var pos = flat
	var ray = down / tan(pitch)
	var wet = surface.land.index in [0, 2]
	# Prefer a projected, walkable cell close to the pointer where a bank
	# overlaps the water or a ridge rises between the camera and the road.
	if (
		(wet and surface.signed_water(flat) < 3.5)
		or (surface.land.index == 1 and absf(flat.x - 29.5) < 4.8)
	):
		var chosen = pick_edge(screen, flat)
		if chosen != null:
			return chosen
	# The cursor can hit a bridge or the water but not the deep river bed.
	# Iterate to a subpixel residual on ordinary slopes.
	for i in 11:
		var height = surface.height(pos)
		if wet and height < Surface.BANK and surface.signed_water(pos) < 0.:
			height = Surface.BANK
		var step = flat + ray * height
		if pos.distance_squared_to(step) < .000001:
			return step
		pos = step
	# A steep bank can make the iteration jump between two sides of a
	# ridge. Bracket the surface along the camera ray instead.
	var high = 2.55
	var low = -.76
	for i in 12:
		var h = (high + low) * .5
		var point = flat + ray * h
		var value = surface.height(point)
		if wet and surface.signed_water(point) < 0.:
			value = maxf(value, Surface.BANK)
		if value > h:
			low = h
		else:
			high = h
	return flat + ray * ((high + low) * .5)


func pick_edge(screen, flat):
	var center_tile = Vector2i(flat.round())
	var best = .165 * pixels * sin(pitch)
	var result = null
	for y in range(-1, 2):
		for x in range(-1, 2):
			var cell = center_tile + Vector2i(x, y)
			if (
				not surface.land.AREA.has_point(cell)
				or surface.land.terrain.get(cell, "") in ["water", "rock", "pine", "ruin", "pier"]
			):
				continue
			var error = project(surface.world(cell)).distance_to(screen)
			if error < best:
				best = error
				result = Vector2(cell)
	return result


func time(t):
	sky.advance(t)
	climate.advance(t)
	if lens:
		lens.refresh(self, t)
	for mat in mats.values():
		mat.set_shader_parameter("seconds", t)
