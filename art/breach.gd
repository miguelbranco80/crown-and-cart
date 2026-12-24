extends Node3D
## Build fragments only after the castle is lost. Pivot each around its
## footing, then topple and bury it under a bed of shattered masonry.
const Kit = preload("res://art/mesh.gd")
const U = Vector3.UP
var pieces = []
var wreck
var material
var elapsed = 0.
var flame_points = []
var lamp
var scatter = RandomNumberGenerator.new()


func split(keep):
	material = keep.material_override
	position = keep.position
	var arrays = keep.mesh.surface_get_arrays(0)
	var cuts = keep.mesh.get_meta("cuts").duplicate()
	cuts.append([arrays[Mesh.ARRAY_VERTEX].size(), arrays[Mesh.ARRAY_INDEX].size()])
	for i in cuts.size() - 1:
		var cut = cuts[i]
		var after = cuts[i + 1]
		var mesh = Kit.new()
		mesh.vertices = arrays[Mesh.ARRAY_VERTEX].slice(cut[0], after[0])
		mesh.normals = arrays[Mesh.ARRAY_NORMAL].slice(cut[0], after[0])
		mesh.colors = arrays[Mesh.ARRAY_COLOR].slice(cut[0], after[0])
		mesh.params = arrays[Mesh.ARRAY_TEX_UV].slice(cut[0], after[0])
		mesh.indices = arrays[Mesh.ARRAY_INDEX].slice(cut[1], after[1])
		for k in mesh.indices.size():
			mesh.indices[k] -= cut[0]
		var part = mesh.attach(self, material, "Masonry")
		if cut[3] > 4.:
			continue
		var pivot = cut[2]
		var axis = U.cross(pivot).normalized()
		if axis == Vector3.ZERO:
			axis = Vector3.RIGHT
		var height = part.mesh.get_aabb().end.y
		pieces.append(
			{
				node = part,
				pivot = pivot,
				axis = axis,
				delay = cut[3],
				tilt = cut[4],
				clearance = height,
				cracked = false
			}
		)
	scatter.seed = 1147
	prepare_rubble()
	lamp = OmniLight3D.new()
	lamp.position = U * 1.57
	lamp.light_color = Color("ff8d37")
	lamp.omni_range = 6.4
	lamp.light_energy = 2.77
	add_child(lamp)


func prepare_rubble():
	var mesh = Kit.new(424)
	for i in 263:
		var x = scatter.randf_range(-2.23, 2.23)
		var z = scatter.randf_range(-2.23, 2.23)
		var d = maxf(absf(x), absf(z))
		var height = .095 + .39 * (1. - smoothstep(.3, 2., d))
		var p = Vector3(x, scatter.randf_range(.121, height + .15), z)
		var rot = Basis.from_euler(
			Vector3(scatter.randf_range(-.81, .8), scatter.randf() * TAU, scatter.randf_range(-.41, .41))
		)
		if i % 13 == 0:
			mesh.detail = Vector2(1, 0)
			mesh.box(p, Vector3(1.21, .083, .106), Color("4c3223"), .77, rot)
		else:
			mesh.detail = Vector2(2, 0)
			var tint = Color("655344").lightened(scatter.randf_range(-.18, .316))
			mesh.box(p, Vector3(.426, .229, .259) * scatter.randf_range(.51, 1.54), tint, .59, rot)
		if i < 15:
			flame_points.append(p + U * .147)
	wreck = mesh.attach(self, material, "Rubble")
	wreck.position.y = -1.


func advance(dt, fx):
	elapsed += dt
	var fall = smoothstep(.1, 1.37, elapsed)
	wreck.position.y = fall - 1.
	var shake = sin(elapsed * 43.) * .014 * (1. - fall)
	for part in pieces:
		var t = elapsed - part.delay
		if t < 0.:
			part.node.position.x = shake
			continue
		var offset = part.pivot
		if not part.cracked:
			part.cracked = true
			var v = position + offset + U * .49
			fx.burst(v, true)
			for j in 7:
				var velocity = fx.drift(scatter.randf_range(.36, 1.386)) + U * scatter.randf_range(1., 3.)
				fx.emit("chip", v, velocity, .816, scatter.randf_range(.09, .217), Color("a39783"), 9.81)
		var tilt = Basis(part.axis, smoothstep(.0, .72, t) * part.tilt + shake)
		var drop = minf(part.clearance + 1.13, 4.9 * t * t)
		part.node.transform = Transform3D(tilt, offset - tilt * offset - U * drop)
		if drop >= part.clearance + .93:
			part.node.hide()
	fx.atmosphere.t = elapsed
	lamp.light_energy = 1.44 + .29 * sin(elapsed * 14.) + (1. - fall) * 2.76
	lamp.position.y = 1.91 - fall * .867
	for i in flame_points.size():
		var p = position + flame_points[i]
		var weight = .47 + .43 * sin(i * 25.7)
		if i % 3 == 0:
			fx.atmosphere.plume(p, 1.12, Color("40343a96"), i * .146)
		fx.atmosphere.flame(p, .39 + .63 * weight + .82 * (1. - fall), i * .174)
