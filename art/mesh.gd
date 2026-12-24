extends RefCounted
## Small geometry builder for the village, scenic props and articulated figures.
## Parts sharing a material are merged into one draw call per rigid section.
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()
var params := PackedVector2Array()
var frame := Transform3D.IDENTITY
var detail := Vector2.ZERO
var rng := RandomNumberGenerator.new()


func _init(value = 17):
	rng.seed = value


func vertex(p: Vector3, n: Vector3, c: Color):
	vertices.append(frame * p)
	normals.append((frame.basis * n).normalized())
	colors.append(c)
	params.append(detail)


func tri(a: Vector3, b: Vector3, c: Vector3, col: Color):
	var n = (b - a).cross(c - a).normalized()
	if n == Vector3.ZERO:
		return
	var base = vertices.size()
	vertex(a, n, col)
	vertex(b, n, col)
	vertex(c, n, col)
	indices.append_array(PackedInt32Array([base, base + 2, base + 1]))


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, bottom = 1.0):
	var n = (b - a).cross(d - a).normalized()
	var base = vertices.size()
	var low = Color(col.r * bottom, col.g * bottom, col.b * bottom)
	vertex(a, n, low)
	vertex(b, n, low)
	vertex(c, n, col)
	vertex(d, n, col)
	indices.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))


func box(at: Vector3, size: Vector3, col: Color, ao = 0.89, rotation = Basis.IDENTITY):
	var old = frame
	frame = old * Transform3D(rotation, at)
	var x = size.x * 0.5
	var y = size.y * 0.5
	var z = size.z * 0.5
	var a = Vector3(-x, -y, z)
	var b = Vector3(x, -y, z)
	var c = Vector3(x, -y, -z)
	var d = Vector3(-x, -y, -z)
	var e = Vector3.UP * size.y
	quad(a, b, b + e, a + e, col, ao)
	quad(b, c, c + e, b + e, col, ao)
	quad(c, d, d + e, c + e, col, ao)
	quad(d, a, a + e, d + e, col, ao)
	quad(a + e, b + e, c + e, d + e, col)
	quad(d, c, b, a, col.darkened(0.22))
	frame = old


func ray(i, n, phase = 0.0):
	var t = i * TAU / n + phase
	return Vector3(sin(t), 0, cos(t))


func taper(base: Vector3, r0: float, r1: float, h: float, col: Color, n = 12, ao = 0.88, phase = 0.0):
	var top = base + Vector3.UP * h
	for i in n:
		var left = ray(i, n, phase)
		var right = ray(i + 1, n, phase)
		var a = base + left * r0
		var b = base + right * r0
		var c = top + right * r1
		var d = top + left * r1
		if r1 < 0.0001:
			tri(a, b, top, col)
		else:
			quad(a, b, c, d, col, ao)
			tri(top, d, c, col)
		tri(base, b, a, col.darkened(0.18))


func rod(a: Vector3, b: Vector3, r: float, col: Color, n = 7, end_radius = -1.0):
	var old = frame
	var length = a.distance_to(b)
	if length < 0.0001:
		return
	frame = old * Transform3D(Basis(Quaternion(Vector3.UP, (b - a) / length)), a)
	taper(Vector3.ZERO, r, r if end_radius < 0 else end_radius, length, col, n)
	frame = old


func beam(a: Vector3, b: Vector3, w: float, col: Color, depth = 0.0):
	if a.is_equal_approx(b):
		return
	box(
		(a + b) * 0.5,
		Vector3(w, a.distance_to(b), w if depth == 0.0 else depth),
		col,
		0.91,
		Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	)


func oval(
	center: Vector3,
	radii: Vector3,
	col: Color,
	n = 9,
	rows = 6,
	rough = 0.0,
	ao = 0.79,
	rotation = Basis.IDENTITY
):
	# Smooth surface for armor and anatomy, faceted surface for crags and leaves.
	var prev = []
	for j in rows + 1:
		var ring = []
		var t = PI * (float(j) / rows - 0.5)
		var first = vertices.size()
		for i in n:
			var p = ray(i, n, 0.19 * (j % 2)) * cos(t) + Vector3.UP * sin(t)
			if j == 0:
				p = Vector3.DOWN
			if j == rows:
				p = Vector3.UP
			var v = (
				center
				+ (
					rotation
					* (p * radii * (1.0 + rng.randf_range(-rough, rough) if j > 0 and j < rows else 1.0))
				)
			)
			ring.append(v)
			if rough == 0:
				vertex(
					v, rotation * (p / radii).normalized(), col.darkened((1 - ao) * (1.0 - float(j) / rows))
				)
		if j > 0:
			for i in n:
				var k = (i + 1) % n
				if rough > 0:
					var tint = col.darkened(
						(1 - ao) * (1.0 - float(j) / rows) + rng.randf_range(-0.035, 0.055)
					)
					if j > 1:
						tri(prev[i], prev[k], ring[k], tint)
					if j < rows:
						tri(prev[i], ring[k], ring[i], tint)
				else:
					if j > 1:
						indices.append_array(PackedInt32Array([first - n + i, first + k, first - n + k]))
					if j < rows:
						indices.append_array(PackedInt32Array([first - n + i, first + i, first + k]))
		prev = ring


func mesh():
	if vertices.is_empty():
		return null
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_TEX_UV] = params
	var data = ArrayMesh.new()
	data.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return data


func attach(parent, mat, part = "Piece", shadow = true):
	var resource = mesh()
	if resource == null:
		return null
	var inst = MeshInstance3D.new()
	inst.name = part
	inst.mesh = resource
	inst.material_override = mat
	if not shadow:
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
	return inst
