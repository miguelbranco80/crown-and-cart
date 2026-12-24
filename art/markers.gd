extends Node3D
## Ground stencils are actual ribbons with a height lookup in the vertex
## shader. A rear edge is naturally occluded by a wall or a horse's legs.
const Kit = preload("res://art/mesh.gd")
const Batch = preload("res://art/batch.gd")
const Rules = preload("res://engine/rules.gd")
const FRIEND = Color("99ffe2")
const FOE = Color("ff7762")
const GOLD = Color("ffda87cf")
var stage
var rings
var squares


func ribbon(square):
	var kit = Kit.new()
	for i in 129:
		var d = Vector2.from_angle(TAU * i / 128.)
		if square:
			d /= maxf(absf(d.x), absf(d.y))
		for side in [-1, 1]:
			kit.detail = Vector2(side, i / 128.)
			kit.vertex(Vector3(d.x, 0, d.y), Vector3.UP, Color.WHITE)
		if i < 128:
			var k = i * 2
			kit.indices.append_array(PackedInt32Array([k, k + 2, k + 1, k + 1, k + 2, k + 3]))
	return kit.mesh()


func reset(scene):
	stage = scene
	for child in get_children():
		child.free()
	var surface = stage.surface
	var material = ShaderMaterial.new()
	material.shader = preload("res://art/stencil.gdshader")
	material.set_shader_parameter("elevation", surface.ground_texture())
	material.set_shader_parameter("origin", Vector2(surface.MIN))
	material.set_shader_parameter("resolution", float(surface.RES))
	rings = Batch.new(self, material, ribbon(false), 175)
	squares = Batch.new(self, material, ribbon(true), 85)


func mark(batch, p, r, col, width = 2.26, dash = false, offset = 0.):
	var pos = Vector3(p.x, 0, p.y)
	var scale = Basis.from_scale(Vector3(r, 1., r))
	batch.put(pos, scale, col, Color(width / (r * stage.pixels), float(dash), offset))


func refresh(field):
	var ui = field.ui
	rings.begin(stage.cam)
	squares.begin(stage.cam)
	if field.visible and not ui.photo:
		for u in field.game.actors.values():
			if not ui.selected.has(u.id) and ui.hover != u.id:
				continue
			if not field.known(u):
				continue
			var d = Rules.DATA[u.kind]
			var p = field.interpolated(u)
			var r = d.get("radius", -1)
			var tint = FRIEND if u.side == 0 else FOE
			if r >= 0:
				mark(squares, p, r + .532, tint)
				if d.has("damage") and ui.selected.has(u.id):
					mark(rings, p, d.reach, GOLD, 2.04, true)
			else:
				mark(rings, p, .61 if u.kind in ["Ram", "Cart", "Rider", "Onager"] else .37, tint)
				if (
					u.kind == "Onager"
					and ui.selected.has(u.id)
					and (ui.selected.size() == 1 or ui.hover == u.id)
				):
					mark(rings, p, d.reach, GOLD, 1.83, true)
					mark(rings, p, d.minimum, Color("ff936ed4"), 1.68, true)
		if ui.deployment != null:
			for cell in ui.deployment.layout.slots.values():
				mark(rings, Vector2(cell), .301, FRIEND, 2.38)
		if ui.placing != "" and ui.over_field():
			placement(field, ui.cursor_cell())
	rings.end()
	squares.end()


func placement(field, cell):
	var kind = field.ui.placing
	var valid = field.game.placement(0, kind, cell) == ""
	var tint = FRIEND if valid else FOE
	stage.mats.ghost.set_shader_parameter("valid", valid)
	for u in field.game.actors.values():
		if u.side == 0 and u.left <= 0 and Rules.DATA[u.kind].has("radius"):
			mark(rings, u.pos, 8. + Rules.DATA[u.kind].radius, GOLD, 1.42, true)
	for y in range(-3, 4):
		for x in range(-3, 4):
			mark(squares, Vector2(cell) + Vector2(x, y), .5, Color("ffe8af4c"), .84)
	mark(squares, Vector2(cell), Rules.DATA[kind].radius + .5, tint, 3.2, false, .015)
