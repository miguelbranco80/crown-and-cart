extends SceneTree
const Shapes = preload("res://art/mesh.gd")


func _init():
	var b = Shapes.new()
	b.box(Vector3.ZERO, Vector3.ONE, Color.WHITE)
	b.oval(Vector3(1, 2, 3), Vector3(2, 1, 1), Color.RED)
	b.rod(Vector3.ONE, Vector3(10, 1, 1), 0.1, Color.BLUE)
	b.beam(Vector3.ZERO, Vector3(2, 1, 0.2), 0.14, Color.BLACK)
	var m = b.mesh()
	assert(m.get_surface_count() == 1)
	for i in range(0, b.indices.size(), 3):
		var a = b.vertices[b.indices[i]]
		var v = b.vertices[b.indices[i + 1]]
		var w = b.vertices[b.indices[i + 2]]
		assert((w - a).cross(v - a).dot(b.normals[b.indices[i]]) > 0.0)
	print("Geometry faces and normals passed")
	quit()
