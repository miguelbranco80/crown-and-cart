extends Node3D
## The title screen is a small perspective scene, using the same model library,
## shaders and articulated skeletons as the overhead view of a skirmish.
const Kit = preload("res://art/mesh.gd")
const Village = preload("res://art/village.gd")
const Foliage = preload("res://art/foliage.gd")
const U = Vector3.UP
var camera: Camera3D
var sunlight: DirectionalLight3D
var models
var mat
var plants
var sky
var grain
var rng = RandomNumberGenerator.new()
var noise = FastNoiseLite.new()
var mill
var movers = []
var t = 0.
var library = {}
var batches = {}


func make_material(shader):
	var m = ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", grain)
	return m


func create(stage):
	camera = Camera3D.new()
	sunlight = DirectionalLight3D.new()
	models = stage.company.library
	rng.seed = 333
	noise.seed = 43
	noise.frequency = .17
	noise.fractal_octaves = 3
	grain = stage.grain
	sky = make_material(preload("res://art/dawn.gdshader"))
	mat = make_material(preload("res://art/model.gdshader"))
	mat.set_shader_parameter("clear_view", true)
	plants = Foliage.material(grain)
	add_child(camera)
	camera.near = .39
	camera.far = 155
	camera.fov = 34.
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("7f91a9")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c3caf2")
	env.ambient_light_energy = .51
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("ffcf9e")
	env.fog_depth_begin = 8.
	env.fog_depth_end = 106.
	env.fog_depth_curve = 1.1
	env.fog_density = .82
	camera.environment = env
	add_child(sunlight)
	sunlight.light_color = Color("ffd59c")
	sunlight.light_energy = 1.04
	sunlight.rotation_degrees = Vector3(-27, 63, 0)
	sunlight.shadow_enabled = true
	sunlight.shadow_bias = .021
	sunlight.shadow_normal_bias = .75
	sunlight.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sunlight.directional_shadow_max_distance = 36.
	sunlight.shadow_opacity = .985
	hills()
	meadow()
	town()
	advance(0.)
	camera.current = true


func hills():
	var horizon = Kit.new()
	horizon.quad(
		Vector3(-105, -79, -94),
		Vector3(105, -79, -94),
		Vector3(105, 79, -94),
		Vector3(-105, 79, -94),
		Color.WHITE
	)
	horizon.attach(self, sky, "Clouds", false)
	var peaks = Kit.new(82)
	for i in 3:
		var back = -68. + i * 15.
		var prev
		var crest
		for j in 241:
			var x = -60. + .5 * j
			var n = noise.get_noise_2d(x * .64, back)
			var h = (
				(9.5 - 1.52 * i)
				+ (noise.get_noise_2d(x * .29, back) - .41) * 3.38
				+ n * 4.7
				+ rng.randf_range(-.43, .43)
			)
			h += maxf(0., 4. - abs(x + 34. - i * 5.) * .82)
			h -= smoothstep(-29., -10., x) * 1.3
			var a = Vector3(x, h, back)
			var snow = Vector3(x, h - .12 - maxf(0, h - 8.3) * .296 * rng.randf_range(.42, 1.27), back)
			if j > 0:
				var col = [Color("504967"), Color("343f53"), Color("243449")][i]
				peaks.quad(Vector3(prev.x, -4., back), Vector3(a.x, -4., back), a, prev, col)
				if h > 8.6:
					peaks.quad(
						crest + Vector3.BACK * .11, snow + Vector3.BACK * .11, a, prev, Color("eadcc9")
					)
			prev = a
			crest = snow
	peaks.attach(self, mat, "Ridges", false)


func road(z):
	return -2.87 + .81 * sin(z * .55) + .098 * z


func altitude(x, z):
	var grade = smoothstep(-4., -10., z) * 1.39
	var rough = noise.get_noise_2d(x, z) * .29 + .061 * sin(x * .85 + z)
	var flank = smoothstep(3.14, 6.9, absf(x - road(z)))
	return grade + (flank * 1.32 + rough) * smoothstep(-10., -4., z)


func at(x, z):
	return Vector3(x, altitude(x, z), z)


func meadow():
	var kit = Kit.new()
	for j in 109:
		var z = -19. + .25 * j
		for i in 101:
			var x = -14. + i * .25
			var k = kit.vertices.size()
			var ax = at(x + .14, z) - at(x - .14, z)
			var az = at(x, z + .14) - at(x, z - .14)
			var r = 1. - smoothstep(.21, 2., absf(x - road(z)))
			kit.vertex(at(x, z), az.cross(ax).normalized(), Color(r, 0, 0))
			if i < 100 and j < 108:
				kit.indices.append_array(PackedInt32Array([k, k + 1, k + 101, k + 101, k + 1, k + 102]))
	kit.attach(self, make_material(preload("res://art/trail.gdshader")), "Approach", false)
	for i in 10:
		var b = Foliage.new(290 + i)
		match i:
			0:
				b.fir(Color("254835"))
			1:
				b.oak(Color("627323"))
			2:
				b.oak(Color("d47524"))
			3:
				b.oak(Color("e5ac2f"))
			4:
				b.blades(Color("90aa40"), true)
			5:
				b.blades(Color("a79b35"), false)
			6:
				b.pebble(Color("a78355"))
			7:
				b.bush(Color("738228"))
			8:
				b.crag(Color("786948"))
			9:
				b.fir(Color("325343"))
		library[i] = b.mesh()
		batches[i] = []
	for i in 3100:
		var z = rng.randf_range(-16., 5.)
		var x = rng.randf_range(-12., 4.)
		var dist = absf(x - road(z))
		if dist > 1.18 + rng.randf() * .33:
			if rng.randf() < .106:
				plant(7, x, z, .9)
			else:
				plant(4 if rng.randf() < .39 else 5, x, z, rng.randf_range(.89, 1.61))
		elif rng.randf() < .67:
			plant(6, x, z, rng.randf_range(.033, .138), .45)
	for i in 185:
		var x = rng.randf_range(-19., 12.)
		var z = rng.randf_range(-18., -4.)
		if -10. < x and x < 3.2 and z > -15.7:
			continue
		plant(0 if i % 4 > 0 else 9, x, z, rng.randf_range(.84, 2.16))
	for p in [
		[-8.2, -8.5, 1, 1.79],
		[-8., -4.1, 3, 1.45],
		[-7., -1.6, 1, 1.49],
		[4., -8., 2, 1.646],
		[1.9, -2.3, 3, .96],
		[-5.7, 3., 1, 1.32],
		[1.6, 3.9, 0, 1.7]
	]:
		plant(p[2], p[0], p[1], p[3])
	for i in 20:
		var x = [-5.3, .06][i % 2] + rng.randf_range(-.5, .61)
		var z = rng.randf_range(.34, 3.9)
		plant(8 if i % 3 == 0 else 7, x, z, rng.randf_range(.45, .97))
	for id in batches:
		var multi = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = library[id]
		multi.instance_count = batches[id].size()
		for j in multi.instance_count:
			multi.set_instance_transform(j, batches[id][j])
		var node = MultiMeshInstance3D.new()
		node.multimesh = multi
		node.material_override = plants
		if id in [4, 5, 6]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	batches.clear()


func plant(id, x, z, size, height = 1.):
	var pos = at(x, z) - U * .028
	var basis = Basis(U, rng.randf() * TAU).scaled(Vector3(size, size * height, size))
	batches[id].append(Transform3D(basis, pos))


func show_piece(kind, x, z, yaw = 0., size = 1.):
	var piece = models.piece(kind, 0, mat, movers.size() + 2)
	add_child(piece)
	piece.position = at(x, z)
	piece.rotation.y = yaw
	piece.scale = Vector3.ONE * size
	if kind in ["Pike", "Bow", "Cart", "Rider"]:
		movers.append(piece)
	return piece


func town():
	show_piece("Castle", -4.5, -12., -.247, 1.109)
	show_piece("Hall", -6.1, -6.3, .436, .91)
	mill = show_piece("Farm", -.36, -6.05, -.43, 1.07)
	show_piece("Tower", -1.13, -12., -.16, .93)
	show_piece("Stable", .64, -11., -.69, .81)
	show_piece("Tower", -8.36, -10.24, .49, .95)
	show_piece("Rider", -3.91, .83, 1.27, 1.43)
	show_piece("Pike", -2.42, -.18, -.49, 1.16)
	show_piece("Bow", -1.51, -.24, -.82, 1.16)
	show_piece("Cart", -2.68, -3.31, .56, 1.06)
	var f = Village.new()
	for x in [-5.45, .16]:
		for j in 4:
			var z = 1. - j * 1.4
			f.fence(at(x, z), at(x, z - 1.4), 2)
	f.attach(self, mat, "Split rails")


func advance(delta):
	t += delta
	camera.position = Vector3(.09 * sin(t * .22), 3.28 + .026 * cos(t * .34), 12. + .10 * cos(t * .26))
	camera.look_at(Vector3(0, 3.24, 0), U)
	mat.set_shader_parameter("seconds", t)
	sky.set_shader_parameter("seconds", t)
	plants.set_shader_parameter("seconds", t)
	mill.get_child(0).rotation.z = -t * .69 - .35
	for u in movers:
		u.pose(t, delta, 0., 0., 0., true)
