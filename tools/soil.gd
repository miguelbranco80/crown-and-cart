extends SceneTree
## Bake seamless ground grain for the terrain shader. Two scalar height fields
## describe meadow thatch and the small chips in the road, respectively.
## Run with godot --headless --script tools/soil.gd and import the result.
const SIZE = 512
const FILE = "res://art/soil.png"
var rng = RandomNumberGenerator.new()
var img = Image.create(SIZE, SIZE, false, Image.FORMAT_RGB8)


func stone(p, major, width, angle, tint):
	var side = Vector2.from_angle(angle)
	var n = side.orthogonal()
	var radius = ceili(major + 1.)
	var off = side * .176 + n * .317
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			var v = Vector2(x, y)
			var uv = Vector2(v.dot(side) / major, v.dot(n) / width)
			var squared = uv.length_squared()
			if squared > 1.14:
				continue
			var loc = Vector2i((int(p.x) + x) & (SIZE - 1), (int(p.y) + y) & (SIZE - 1))
			var c = img.get_pixelv(loc)
			var fissure = smoothstep(.39, .82, squared)
			var light = clampf(.51 - (uv + off).dot(side) * .51 + tint, .07, .94)
			c.g = lerpf(c.g, lerpf(light, .187, fissure), 1. - smoothstep(.76, 1.14, squared))
			img.set_pixelv(loc, c)


func straw(root, tip, thickness, hue):
	var radius = ceili(thickness + 1.)
	var shaft = tip - root
	var dx = 1. / maxf(.1, shaft.length_squared())
	var lo = Vector2i(root.min(tip)) - Vector2i.ONE * radius
	var hi = Vector2i(root.max(tip)) + Vector2i.ONE * radius
	for y in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var delta = Vector2(x, y) - root
			var at = clampf(delta.dot(shaft) * dx, 0., 1.)
			var r = thickness * (1. - .83 * at)
			var d = (delta - shaft * at).length()
			if d > r + 1.:
				continue
			var loc = Vector2i(x & (SIZE - 1), y & (SIZE - 1))
			var c = img.get_pixelv(loc)
			var alpha = 1. - smoothstep(.26 * r, r + .57, d)
			var value = clampf(hue + at * .44, .17, .97)
			c.r = lerpf(c.r, value, alpha)
			c.b = lerpf(c.b, .49 + .39 * at, alpha)
			img.set_pixelv(loc, c)


func _init():
	rng.seed = 602
	for y in SIZE:
		for x in SIZE:
			var d = rng.randf_range(-.199, .186)
			img.set_pixel(x, y, Color(.429 + d, .51 + d, rng.randf()))
	for i in 9500:
		var root = Vector2(rng.randi() % SIZE, rng.randi() % SIZE)
		var angle = rng.randf() * TAU
		var height = rng.randf_range(3., 10.)
		var tint = rng.randf_range(.19, .53)
		for j in 3:
			var tip = (
				root
				+ (
					Vector2.from_angle(angle + (j - 1) * .81 + rng.randf() * .83)
					* height
					* rng.randf_range(.76, 1.3)
				)
			)
			straw(root, tip, rng.randf_range(.71, 1.58), tint)
	for i in 6700:
		var root = Vector2(rng.randi() % SIZE, rng.randi() % SIZE)
		var size = 1.3 + pow(rng.randf(), 3.) * 4.6
		stone(root, size, size * rng.randf_range(.47, .89), rng.randf() * TAU, rng.randf_range(-.146, .214))
	var err = img.save_png(FILE)
	print("Baked soil texture ", FILE, " ", error_string(err))
	quit(int(err))
