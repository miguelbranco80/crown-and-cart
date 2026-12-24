extends RefCounted
## Keep a bounded record of visible impacts. Each fragment follows a
## ballistic arc and two short bounces, then rests on the local slope.
## This is presentation only and uses a separate random stream.
const Batch = preload("res://art/batch.gd")
const Kit = preload("res://art/mesh.gd")
const MAX_SITES = 28
const GRAVITY = 9.81
const U = Vector3.UP
var stage
var scars
var rock
var wood
var sites = []
var imprints = []
var rng = RandomNumberGenerator.new()


func _init(host):
	stage = host.stage
	rng.seed = 52789
	var surface = stage.surface
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://art/impact.gdshader")
	mat.set_shader_parameter("grain", stage.grain)
	mat.set_shader_parameter("elevation", surface.ground_texture())
	mat.set_shader_parameter("resolution", float(surface.RES))
	mat.set_shader_parameter("origin", Vector2(surface.MIN))
	mat.render_priority = -8
	var plane = PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.subdivide_width = 14
	plane.subdivide_depth = 14
	scars = Batch.new(host, mat, plane, MAX_SITES)
	scars.gpu.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(66, 10, 46))
	var pebble = Kit.new(115)
	pebble.oval(Vector3.ZERO, Vector3(.63, .47, .58), Color.WHITE, 6, 3, .28)
	rock = Batch.new(host, stage.mats.model, pebble.mesh(), MAX_SITES * 22)
	var timber = Kit.new()
	timber.detail = Vector2(1, 0)
	timber.box(Vector3.ZERO, Vector3(.45, .38, 1.94), Color.WHITE)
	wood = Batch.new(host, stage.mats.model, timber.mesh(), MAX_SITES * 22)


func landing(at, velocity, floor_y):
	return (velocity.y + sqrt(velocity.y * velocity.y + 2. * GRAVITY * maxf(0., at.y - floor_y))) / GRAVITY


func piece(site, index, impact):
	var timber = (site.wreck or site.planks) and index % 3 != 0
	var size = rng.randf_range(.089, .217) * (1.58 if site.wreck else 1.)
	var angle = index * 2.39996 + rng.randf_range(-.41, .41)
	var axis = Vector3(sin(angle), 0., cos(angle))
	var v = axis * rng.randf_range(.46, 1.87) + U * rng.randf_range(.979, 3.03)
	var p = impact + axis * rng.randf_range(.04, .715 if site.wreck else .21)
	var spin = rng.randf_range(4., 14.)
	var basis = Basis(U, rng.randf_range(-PI, PI))
	var tint = Color("87502b") if timber else Color("ac967b") if site.wall else Color("816048")
	tint = tint.lightened(rng.randf_range(-.26, .25))
	var path = []
	var time = 0.
	# Sample the expected landing point twice to account for sloping ground.
	# Store the endpoints once, so a long frame cannot skip an impact.
	for contact in 3:
		var h = stage.surface.height(Vector2(p.x, p.z))
		var relative_height = size * (.135 if timber else .28)
		var dt = landing(p, v, h + relative_height)
		var end = p
		for k in 2:
			end = p + v * dt
			var ground = stage.surface.height(Vector2(end.x, end.z))
			end.y = ground + relative_height
			dt = landing(p, v, end.y)
		path.append([p, end, time, dt])
		time += dt
		v = (axis * .58 * Vector2(v.x, v.z).length() + U * maxf(.08, (GRAVITY * dt - v.y) * .31))
		p = end
	var stop = Vector2(p.x, p.z)
	if not stage.surface.bridge(stop) and stage.surface.signed_water(stop) < .09:
		return
	var dx = stage.surface.height(stop + Vector2(.071, 0)) - stage.surface.height(stop - Vector2(.071, 0))
	var dz = stage.surface.height(stop + Vector2(0, .071)) - stage.surface.height(stop - Vector2(0, .071))
	var normal = Vector3(-dx, .142, -dz).normalized()
	basis = Basis(Quaternion(U, normal)) * basis
	site.pieces.append(
		{
			wood = timber,
			path = path,
			duration = time,
			end = p,
			basis = basis,
			axis = axis,
			spin = spin,
			size = size,
			tint = tint
		}
	)


func strike(point, wall, wreck = false):
	var p = Vector2(point.x, point.z)
	var surface = stage.surface
	var deck = surface.bridge(p)
	if not deck and surface.signed_water(p) < .19:
		return
	if sites.size() >= MAX_SITES:
		sites.pop_front()
	var size = rng.randf_range(1.38, 1.63) * (2.13 if wreck else 1.)
	var basis = Basis(U, rng.randf_range(-PI, PI)).scaled_local(Vector3(size, 1., size * .912))
	var tint = Color("503326") if deck else Color("382820") if wreck else Color("613b24")
	if surface.land.index == 1 and not deck:
		tint = Color("5d514b")
	var site = {
		at = surface.world(p),
		cell = Vector2i(p.round()),
		width = size,
		basis = basis,
		tint = tint,
		wall = wall,
		planks = deck,
		wreck = wreck,
		pieces = [],
		age = 0.,
		life = 34. if wreck else 21.
	}
	for i in 22 if wreck else 13:
		piece(site, i, point)
	sites.append(site)


func position(bit, age):
	if age >= bit.duration:
		return bit.end
	for arc in bit.path:
		if age < arc[2] + arc[3]:
			var t = (age - arc[2]) / arc[3]
			return arc[0].lerp(arc[1], t) + U * (.5 * GRAVITY * arc[3] * arc[3] * t * (1. - t))
	return bit.end


func update(field, dt, contacts):
	for batch in [scars, rock, wood]:
		batch.begin(stage.cam)
	var clearings = []
	for i in range(sites.size() - 1, -1, -1):
		var s = sites[i]
		s.age += dt
		if s.age >= s.life:
			sites.remove_at(i)
			continue
		if not field or not field.visible_cells.has(s.cell):
			continue
		if not s.planks:
			clearings.append([Vector2(s.at.x, s.at.z), s.width])
		if not stage.on_stage(s.at, 4.):
			continue
		var opacity = 1. - smoothstep(s.life * .62, s.life, s.age)
		scars.put(s.at, s.basis, Color(s.tint, opacity), Color(float(s.planks), 0., 0.))
		for bit in s.pieces:
			var p = position(bit, s.age)
			var spin = maxf(bit.duration - s.age, 0.) * bit.spin
			var rotation = Basis(bit.axis, spin) * bit.basis if spin > 0. else bit.basis
			var draw = wood if bit.wood else rock
			draw.put(p, rotation.scaled_local(Vector3.ONE * bit.size * opacity), bit.tint)
			if spin == 0.:
				var scale = bit.size * opacity
				contacts.stamp(
					p,
					rotation.z,
					scale * (1.06 if bit.wood else 2.1),
					scale * (2.94 if bit.wood else 1.93),
					.526 * opacity
				)
	for batch in [scars, rock, wood]:
		batch.end()
	if clearings != imprints and stage.pasture:
		imprints = clearings
		stage.pasture.imprints = clearings
		stage.pasture.refresh()
