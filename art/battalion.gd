extends RefCounted
## A soldier's joints are real transforms. Draw all matching parts together,
## even when one archer is pulling the string and the next is releasing.
## Only live actors use these batches. A casualty gets its own meshes again
## so detached weapons can keep moving during the independent fall sequence.
var sections = {}
var parent
var material


class Section:
	var gpu = MultiMesh.new()
	var count = 0
	var poses: Array[Transform3D] = []

	func _init(node, mesh, mat):
		gpu.transform_format = MultiMesh.TRANSFORM_3D
		gpu.mesh = mesh
		gpu.instance_count = 4
		gpu.visible_instance_count = 0
		var view = MultiMeshInstance3D.new()
		view.name = "Uniform"
		view.multimesh = gpu
		view.material_override = mat
		node.add_child(view)

	func add(pose: Transform3D):
		if count == poses.size():
			poses.append(pose)
		else:
			poses[count] = pose
		count += 1

	func flush():
		# Collect every pose before growing the draw, so an incoming wave
		# never needs to read a previous buffer back from the graphics card.
		if count > gpu.instance_count:
			gpu.instance_count = nearest_po2(count)
		for i in count:
			gpu.set_instance_transform(i, poses[i])
		if gpu.visible_instance_count != count:
			gpu.visible_instance_count = count
		count = 0


func _init(host, mat):
	parent = host
	material = mat


func enlist(actor, template):
	for part in template:
		var mesh = part[3]
		if not sections.has(mesh):
			sections[mesh] = Section.new(parent, mesh, material)
		actor.sections.append([actor.joints[part[0]], sections[mesh]])


func draw(actor):
	for pair in actor.sections:
		var joint: Node3D = pair[0]
		if joint.is_visible_in_tree():
			pair[1].add(joint.global_transform)


func flush():
	for section in sections.values():
		section.flush()


func detach(actor):
	for pair in actor.sections:
		var view = MeshInstance3D.new()
		view.mesh = pair[1].gpu.mesh
		view.material_override = material
		pair[0].add_child(view)
	actor.sections.clear()
