extends "res://art/mesh.gd"
## Tufts of ripening barley on the Long March. UV.y is the fraction of
## the stem's height, shared by the leaves, awns and grain at each joint.
const UP = Vector3.UP


func stalk(at: Vector3, size: float, face: Vector3, mature: bool):
	var seed = Color("e7ae46") if mature else Color("b6ae49")
	var straw = seed.lightened(rng.randf_range(.0, .163))
	var h = Vector3.UP * size
	var lean = face * size * .178
	var top = at + h + lean
	var across = face.cross(UP)
	var normal = (across * .19 + UP).normalized()
	var width = across * .016
	var base = vertices.size()
	detail = Vector2(14., 0.)
	vertex(at - width, normal, straw.darkened(.212))
	vertex(at + width, normal, straw.darkened(.212))
	detail = Vector2(14., 1.)
	vertex(top + width * .61, normal, straw)
	vertex(top - width * .61, normal, straw)
	indices.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))
	for sign_x in [-1., 1.]:
		var f = .34 + .12 * sign_x
		var a = at.lerp(top, f)
		base = vertices.size()
		detail = Vector2(14., f)
		var col = straw.lightened(.04) if sign_x < 0 else seed
		vertex(a - face * .018, normal, col.darkened(.22))
		vertex(a + face * .018, normal, col.darkened(.22))
		detail = Vector2(14., f + .23)
		vertex(a + UP * .074 + across * size * sign_x * .36, UP, col)
		indices.append_array(PackedInt32Array([base, base + 2, base + 1]))
	detail = Vector2(14., 1.)
	var tip = top + face * .047 + h * .259
	var wheat = seed.lightened(rng.randf_range(.08, .29))
	var center = top.lerp(tip, .47)
	for side in [across, face]:
		tri(top, center - side * .033, tip, wheat)
		tri(top, tip, center + side * .033, wheat.darkened(.09))
	tri(tip, tip - across * .006, tip + UP * .046 + face * .054, wheat.lightened(.18))


func tuft(mature):
	for i in 11:
		var dir = ray(i, 11, rng.randf_range(-.153, .153))
		var p = dir * rng.randf_range(.036, .259) - UP * .041
		stalk(p, rng.randf_range(.214, .397), dir, mature)


func poppies():
	for i in 6:
		var dir = ray(i, 6, rng.randf_range(-.16, .16))
		var pos = dir * rng.randf_range(.021, .162)
		var stem = pos + UP * rng.randf_range(.145, .27) + dir * .058
		var offset = dir.cross(UP) * .009
		var base = vertices.size()
		detail = Vector2(14., 0.)
		vertex(pos - offset, UP, Color("546031"))
		vertex(pos + offset, UP, Color("546031"))
		detail = Vector2(14., .69)
		vertex(stem, UP, Color("88903c"))
		indices.append_array(PackedInt32Array([base, base + 2, base + 1]))
		for j in 4:
			var a = ray(j, 4, i)
			var b = ray(j + 1, 4, i)
			var c = Color("ef4827") if j % 2 == 0 else Color("ca2d19")
			tri(stem, stem + a * .044 + UP * .013, stem + b * .044 + UP * .013, c)
		tri(
			stem + UP * .009 + Vector3.LEFT * .014,
			stem + UP * .009 + Vector3.RIGHT * .014,
			stem + UP * .009 + dir * .015,
			Color("35191d")
		)
