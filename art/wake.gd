extends RefCounted
## An eight-bit field for grass bending around moving units. Mask values
## persist only briefly where a unit was actually seen passing. Avoid a
## CPU texture update while idle. The shader samples once per vertex.
const SCALE = 5
const SIZE = Vector2i(60, 40) * SCALE
var marks = {}
var blank = PackedByteArray()
var brush = []
var surface: ImageTexture
var stage
var values = PackedByteArray()
var active = false
var frame = 0.
var uploads = 0


func _init(world):
	stage = world
	blank.resize(SIZE.x * SIZE.y)
	values = blank.duplicate()
	surface = ImageTexture.create_from_image(image())
	stage.mats.leaves.set_shader_parameter("passage", surface)
	for y in range(-5, 6):
		for x in range(-5, 6):
			var v = 1. - smoothstep(.62, 4.67, sqrt(x * x + y * y))
			if v > 0:
				brush.append(Vector3i(x, y, roundi(v * 255)))


func image():
	return Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_R8, values)


func paint(at: Vector2):
	var point = Vector2i(((at + Vector2(.5, .5)) * SCALE).floor())
	for tip in brush:
		var x = point.x + tip.x
		var y = point.y + tip.y
		if x < 0 or y < 0 or x >= SIZE.x or y >= SIZE.y:
			continue
		var i = y * SIZE.x + x
		if values[i] < tip.z:
			values[i] = tip.z
			marks[i] = true


func update(field, dt):
	frame += dt
	if frame < .063:
		return
	var decrease = maxi(1, roundi(frame * 288))
	frame = 0.
	var moving = false
	if not marks.is_empty():
		for index in marks.keys():
			var attenuated = maxi(0, values[index] - decrease)
			values[index] = attenuated
			if not attenuated:
				marks.erase(index)
		moving = true
	if stage.quality > 0:
		for id in stage.company.actors:
			var u = field.game.actors[id]
			var node = stage.company.actors[id]
			if not node.visible or not u.walking or not field.known(u):
				continue
			var p = field.interpolated(u)
			if not field.visible_cells.has(Vector2i(p.round())):
				continue
			paint(p)
			moving = true
	if not moving:
		return
	surface.update(image())
	uploads += 1
	var bent = not marks.is_empty()
	if active != bent:
		active = bent
		stage.mats.leaves.set_shader_parameter("displace", active)
