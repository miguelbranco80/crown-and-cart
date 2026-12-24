extends SceneTree
const Batch = preload("res://art/batch.gd")


func _init():
	var parent = Node3D.new()
	var cam = Camera3D.new()
	parent.add_child(cam)
	var batch = Batch.new(parent, null, QuadMesh.new(), 2)
	batch.begin(cam)
	batch.puff(Vector3.ZERO, .1, Color.WHITE)
	batch.streak(Vector3.ZERO, Vector3.RIGHT, .03, Color.WHITE)
	batch.puff(Vector3.ZERO, .1, Color.WHITE)
	batch.end()
	assert(batch.gpu.visible_instance_count == 2)
	batch.begin(cam)
	batch.end()
	assert(batch.gpu.visible_instance_count == 0)
	parent.free()
	print("Transient batch limit and reuse passed")
	quit()
