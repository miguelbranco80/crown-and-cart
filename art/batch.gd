extends RefCounted
## Transient geometry is resubmitted into the same bounded buffers each frame.
## The camera basis makes a plume face the viewer while its position stays in
## world space, giving us correct depth testing against soldiers and buildings.
var gpu = MultiMesh.new()
var count = 0
var facing = Basis.IDENTITY


func _init(parent, material, mesh, capacity: int, shadow = false):
	gpu.transform_format = MultiMesh.TRANSFORM_3D
	gpu.use_colors = true
	gpu.use_custom_data = true
	gpu.mesh = mesh
	gpu.instance_count = capacity
	gpu.visible_instance_count = 0
	var draw = MultiMeshInstance3D.new()
	draw.multimesh = gpu
	draw.material_override = material
	draw.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if shadow
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(draw)


func begin(camera):
	facing = camera.basis
	count = 0


func put(at: Vector3, basis: Basis, col: Color, data = Color.BLACK):
	if count >= gpu.instance_count or col.a <= .001:
		return
	gpu.set_instance_transform(count, Transform3D(basis, at))
	gpu.set_instance_color(count, col)
	gpu.set_instance_custom_data(count, data)
	count += 1


func puff(at: Vector3, diameter: float, color: Color, variant = 0., t = 0., seed_value = 0.):
	put(at, facing.scaled(Vector3.ONE * diameter), color, Color(variant, t, seed_value))


func streak(a: Vector3, b: Vector3, width: float, col: Color):
	var dir = b - a
	var axis = dir.cross(facing.z)
	if axis.length_squared() < .000001:
		return
	put((a + b) * .5, Basis(dir, axis.normalized() * width, facing.z), col)


func end():
	gpu.visible_instance_count = count
