extends RefCounted
## Soft ambient shade beneath shoes, hooves and undercarriages. A small
## subdivided mesh follows hills and bridge decks. Each instance shares
## the same draw and only visible actors contribute.
const Batch = preload("res://art/batch.gd")
const Rules = preload("res://engine/rules.gd").DATA
const LIMIT = 1400
const WIDTHS = {
	"Castle": 6.39,
	"Tower": 1.894,
	"Hall": 3.417,
	"Farm": 3.14,
	"Stable": 3.493,
	"Works": 3.625,
	"Depot": 3.37
}
var stage
var batch


func _init(host):
	stage = host.stage
	var mat = ShaderMaterial.new()
	var surface = stage.surface
	mat.shader = preload("res://art/contact.gdshader")
	mat.set_shader_parameter("elevation", surface.ground_texture())
	mat.set_shader_parameter("origin", Vector2(surface.MIN))
	mat.set_shader_parameter("resolution", float(surface.RES))
	mat.render_priority = -5
	var mesh = PlaneMesh.new()
	mesh.size = Vector2.ONE
	mesh.subdivide_width = 5
	mesh.subdivide_depth = 5
	batch = Batch.new(host, mat, mesh, LIMIT)
	batch.gpu.custom_aabb = AABB(Vector3(-3, -2, -3), Vector3(66, 9, 46))


func stamp(p, axis, width, length, amount, angular = 0.):
	var normal = Vector3.UP
	var z = Vector3(axis.x, 0., axis.z).normalized()
	batch.put(
		p,
		Basis(normal.cross(z) * width, normal, z * length),
		Color(1., 1., 1., amount),
		Color(angular, 0., 0.)
	)


func update(field):
	batch.begin(stage.cam)
	for id in stage.company.actors:
		var node = stage.company.actors[id]
		if not node.visible:
			continue
		var u = field.game.actors.get(id)
		if not u or not field.known(u):
			continue
		var axis = node.basis.z
		var p = node.position
		var kind = u.kind
		if Rules[kind].has("radius"):
			if not field.visible_cells.has(Vector2i(u.pos.round())):
				continue
			var width = WIDTHS[kind]
			stamp(p, axis, width, width, .299, 0. if kind == "Tower" else .86)
			if kind == "Castle":
				for i in [-1., 1.]:
					for j in [-1., 1.]:
						stamp(p + Vector3(i * 2., 0., j * 2.), axis, 2.12, 2.12, .321)
			continue
		if kind in ["Pike", "Bow"]:
			stamp(p, axis, .91, .96, .376)
			for s in ["boot1", "boot-1"]:
				var sole = node.joints[s].global_transform * Vector3(0., -.203, .022)
				var lift = clampf(sole.y - p.y - .052, .0, .124)
				stamp(sole, axis, .272 + lift, .367 + lift, .459 * (1. - 5.21 * lift))
			continue
		if kind in ["Rider", "Cart"]:
			var at = node.joints.horse.global_position
			stamp(at, axis, 1.19, 1.93, .398)
			for i in 4:
				var foot = node.joints["hoof" + str(i)].global_position
				var lift = clampf(foot.y - p.y - .066, .0, .42)
				stamp(foot, axis, .283 + lift, .352 + lift, .556 * (1. - 2.29 * lift))
		if kind != "Rider":
			stamp(node.joints.wagon.global_position, axis, 1.53, 1.93, .446, .487)
			for i in 4:
				stamp(node.joints["wheel" + str(i)].global_position, axis, .324, .498, .41)
	batch.end()
