extends SceneTree
## Bake the first frame of the perspective menu for the lightweight renderer.
## The UI and input remain live and the match still uses the terrain camera.
const Stage = preload("res://art/stage.gd")
const Cover = preload("res://art/cover.gd")


func _initialize():
	call_deferred("capture")


func capture():
	if DisplayServer.get_name() == "headless":
		printerr("Run the poster tool with a rendering driver.")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1600, 900)
	root.msaa_3d = Viewport.MSAA_4X
	var stage = Stage.new()
	root.add_child(stage)
	stage.hide()
	var valley = Cover.new()
	root.add_child(valley)
	valley.create(stage)
	valley.advance(2.27)
	var grade = ColorRect.new()
	grade.size = Vector2(1600, 900)
	grade.material = ShaderMaterial.new()
	grade.material.shader = preload("res://art/finish.gdshader")
	root.add_child(grade)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	var result = frame.save_webp("res://art/valley.webp", true, .935)
	print("Poster ", frame.get_size(), " ", error_string(result))
	quit(result)
