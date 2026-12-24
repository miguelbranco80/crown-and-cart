extends RefCounted
## Ground impressions are visual memory only. Add them by distance travelled
## while in sight. Never reconstruct a route from the far side of the fog.
const Batch = preload("res://art/batch.gd")
const LIMIT = 512
const TINT = [
	Color("442d1b"), Color("24334b"), Color("542713"), Color("694019"), Color("2a2117"), Color("532d1c")
]
var prints = []
var origins = {}
var stage
var batch
var snow = false


func _init(host):
	stage = host.stage
	var mat = ShaderMaterial.new()
	var surface = stage.surface
	snow = surface.land.index == 1
	mat.shader = preload("res://art/traces.gdshader")
	mat.set_shader_parameter("elevation", surface.ground_texture())
	mat.set_shader_parameter("origin", Vector2(surface.MIN))
	mat.set_shader_parameter("resolution", float(surface.RES))
	mat.set_shader_parameter("grain", stage.grain)
	batch = Batch.new(host, mat, QuadMesh.new(), LIMIT)
	# A conservative box accounts for ground displacement in the vertex shader.
	batch.gpu.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(64, 9, 44))


func stamp(at, forward, width, length, opacity, kind, t):
	var across = Vector3(forward.y, 0., -forward.x)
	var z = Vector3(forward.x, 0., forward.y)
	var basis = Basis(across * width, z * length, Vector3.UP)
	var axis = Color(float(kind == 2), float(kind == 1), 0.)
	prints.append([at, basis, opacity, axis, t])


func step(actor, p, t):
	var id = actor.id
	var key = origins.get(id)
	if not key or p.distance_squared_to(key.pos) > 1.44:
		origins[id] = {pos = p, side = 1}
		return
	var wheel = actor.kind in ["Onager", "Cart", "Ram"]
	var horse = actor.kind == "Rider"
	var gap = .276 if wheel else .296 if horse else .335
	var distance = key.pos.distance_to(p)
	if distance < gap:
		return
	var dir = key.pos.direction_to(p)
	var side = Vector2(dir.y, -dir.x) * key.side
	while distance >= gap:
		var prev = key.pos
		key.pos += dir * gap
		distance -= gap
		key.side *= -1
		side = -side
		if stage.surface.bridge(key.pos) or stage.surface.signed_water(key.pos) < .035:
			continue
		if wheel:
			var width = 1.39 if actor.kind == "Onager" else 1.16 if actor.kind == "Ram" else 1.01
			stamp(prev.lerp(key.pos, .5), dir, width, gap * 1.29, .35, 2, t)
		elif horse:
			stamp(key.pos + side * .121, dir, .129, .168, .53, 1, t)
		else:
			stamp(key.pos + side * .084, dir, .086, .139, .38, 0, t)


func update(field):
	batch.begin(stage.cam)
	var t = field.clock
	var lifetime = 12. if snow else 7.8
	for id in origins.keys():
		if not field.game.actors.has(id) or not field.known(field.game.actors[id]):
			origins.erase(id)
	for u in field.game.actors.values():
		if not field.known(u) or not u.kind in field.game.Rules.UNITS:
			continue
		var actor = stage.company.actors.get(u.id)
		if not actor or not actor.visible:
			origins.erase(u.id)
			continue
		if stage.quality == 0 and u.kind in ["Bow", "Pike"]:
			continue
		step(u, field.interpolated(u), t)
	while not prints.is_empty() and (prints.size() > LIMIT or t - prints[0][4] > lifetime):
		prints.pop_front()
	for entry in prints:
		var p = entry[0]
		if not field.visible_cells.has(Vector2i(p.round())):
			continue
		var pos = Vector3(p.x, .0, p.y)
		if not stage.on_stage(pos, 1.95):
			continue
		var age = (t - entry[4]) / lifetime
		var alpha = entry[2] * (1. - smoothstep(.34, 1., age))
		var tint = TINT[stage.surface.land.index]
		batch.put(pos, entry[1], Color(tint, alpha), entry[3])
	batch.end()
