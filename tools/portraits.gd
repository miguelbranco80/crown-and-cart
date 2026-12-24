extends SceneTree
## Regenerate the transparent command portraits with a rendering driver.
## Run godot --audio-driver Dummy --script tools/portraits.gd from the project.
const Stage = preload("res://art/stage.gd")
const Icons = preload("res://view/gilding.gd").ICONS
const CELL = 192
var bounds: Rect2
var first: bool


func _initialize():
	call_deferred("capture")


func measure(node):
	if node is MeshInstance3D and node.visible:
		for p in node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var world = node.global_transform * p
			var xy = Vector2(world.x, world.y)
			if first:
				bounds = Rect2(xy, Vector2.ZERO)
			else:
				bounds = bounds.expand(xy)
			first = false
	for child in node.get_children():
		measure(child)


func capture():
	if DisplayServer.get_name() == "headless":
		printerr("The portrait camera requires a rendering driver.")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(CELL * 4, CELL * 4)
	root.transparent_bg = true
	root.msaa_3d = Viewport.MSAA_4X
	var stage = Stage.new()
	root.add_child(stage)
	var camera = stage.cam
	camera.size = 4.
	camera.position = Vector3(0, 0, 10)
	camera.environment.background_color = Color(0, 0, 0, 0)
	camera.environment.ambient_light_energy = .622
	stage.sun.rotation_degrees = Vector3(-42, -16, 0)
	stage.sun.shadow_enabled = false
	var material = ShaderMaterial.new()
	material.shader = preload("res://art/model.gdshader")
	material.set_shader_parameter("grain", stage.grain)
	material.set_shader_parameter("clear_view", true)
	for i in Icons.size():
		var kind = Icons[i]
		var actor = stage.company.library.piece(kind, 0, material)
		stage.add_child(actor)
		var portrait = kind in ["Pike", "Rider", "Bow"]
		if kind == "Farm":
			actor.get_child(0).rotation.z = .58
		if kind in ["Pike", "Rider", "Bow", "Ram", "Cart", "Onager"]:
			actor.pose(3., .07, .0, 0., .24 if portrait else 0., true)
		var yaw = .96 if kind in ["Cart", "Rider", "Ram", "Onager"] else -.79 if portrait else -.556
		actor.basis = Basis(Vector3.RIGHT, .256 if portrait else .485) * Basis(Vector3.UP, yaw)
		first = true
		measure(actor)
		var ratio = .965 / maxf(bounds.size.x, bounds.size.y)
		actor.scale *= ratio
		var xy = Vector2(i % 4 - 1.5, 1.5 - floorf(i / 4.)) - bounds.get_center() * ratio
		actor.position = Vector3(xy.x, xy.y, 0.)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var out = root.get_texture().get_image()
	var result = out.save_png("res://art/portraits.png")
	print("Captured ", out.get_size(), " portraits. ", error_string(result))
	quit(result)
