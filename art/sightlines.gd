extends RefCounted
## One small camera-aligned texture records where a soldier would be behind
## scenery. Its red channel stores the soldier's depth and green the strength
## of the cutaway. No hidden actor is included in the mask.
const SIZE = Vector2i(256, 144)
const RULES = preload("res://engine/rules.gd").DATA
var mask: ImageTexture
var stage
var materials = []
var stamps = {}
var empty = PackedByteArray()
var bitmap = PackedByteArray()
var active = false
var previous = PackedInt32Array()
var last_focus = []
var redraws = 0


func _init(scene):
	stage = scene
	empty.resize(SIZE.x * SIZE.y * 2)
	bitmap = empty.duplicate()
	mask = ImageTexture.create_from_image(image())
	for key in ["model", "earth", "leaves"]:
		var material = stage.mats[key]
		material.set_shader_parameter("clearance", mask)
		materials.append(material)


func image():
	return Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_RG8, bitmap)


func disc(radius):
	if stamps.has(radius):
		return stamps[radius]
	var dots = []
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			var d = (x * x * .99 + y * y) / float(radius * radius)
			if d < 1.:
				dots.append(Vector3i(x, y, roundi((1. - smoothstep(.42, .92, d)) * 255.)))
	stamps[radius] = dots
	return dots


func paint(center: Vector2i, r: int, z: int):
	for dot in disc(r):
		var y = dot.y + center.y
		var x = dot.x + center.x
		if x < 0 or y < 0 or x >= SIZE.x or y >= SIZE.y:
			continue
		var k = (x + y * SIZE.x) * 2
		if bitmap[k + 1] < dot.z:
			# Premultiply depth by coverage before bilinear sampling. Otherwise
			# depth is interpolated with zero around each spot, opening tiny holes
			# through unobstructed roads and bridges.
			bitmap[k] = roundi(z * dot.z / 255.)
			bitmap[k + 1] = dot.z


func update(field):
	if not field.visible:
		if active:
			for mat in materials:
				mat.set_shader_parameter("show_soldiers", false)
			active = false
		return
	var focus = stage.cam.position - stage.cam.basis.z * 44.
	var spots = PackedInt32Array()
	for actor in field.game.actors.values():
		if RULES[actor.kind].has("radius") or not field.known(actor):
			continue
		var model = stage.company.actors.get(actor.id)
		if not model or not model.visible:
			continue
		var big = actor.kind in ["Rider", "Cart", "Ram", "Onager"]
		var p = model.position + Vector3.UP * (.69 if big else .49)
		var center = Vector2i((stage.project(p) * .2).round())
		var r = clampi(ceili(stage.pixels * (.186 if big else .126)), 4, 47)
		if not Rect2i(Vector2i.ZERO, SIZE).grow(r).has_point(center):
			continue
		var depth = roundi((p - focus).dot(stage.cam.basis.z) * 4.) + 128
		# Pack quantized mask coordinates. Breath and limb animation should
		# not force a fresh stamp or GPU texture upload every visible frame.
		spots.append((center.x + 64) | ((center.y + 64) << 9) | (r << 17) | (clampi(depth, 1, 255) << 23))
	var any = not spots.is_empty()
	if active != any:
		active = any
		for material in materials:
			material.set_shader_parameter("show_soldiers", active)
	if not active:
		return
	if spots != previous:
		previous = spots
		bitmap = empty.duplicate()
		for s in spots:
			paint(Vector2i((s & 511) - 64, ((s >> 9) & 255) - 64), (s >> 17) & 63, s >> 23)
		mask.update(image())
		redraws += 1
	if last_focus != stage.last_focus:
		last_focus = stage.last_focus.duplicate()
		for material in materials:
			material.set_shader_parameter("focus", focus)
			material.set_shader_parameter("screen_x", stage.cam.basis.x * (stage.pixels / 1280.))
			material.set_shader_parameter("screen_y", -stage.cam.basis.y * (stage.pixels / 720.))
			material.set_shader_parameter("towards", stage.cam.basis.z)
