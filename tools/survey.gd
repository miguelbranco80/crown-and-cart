extends SceneTree
## Capture each battlefield as a north-up map for the field guide and minimap.
## Run with a graphics driver after changing roads, elevation or land masks.
const Stage = preload("res://art/stage.gd")
const Land = preload("res://engine/land.gd")
const Surface = preload("res://art/surface.gd")


func _initialize():
	call_deferred("survey")


func survey():
	if DisplayServer.get_name() == "headless":
		printerr("The map camera requires a rendering driver.")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(540, 360)
	root.msaa_3d = Viewport.MSAA_2X
	var stage = Stage.new()
	root.add_child(stage)
	var mask = Image.create(60, 40, false, Image.FORMAT_RGBA8)
	mask.fill(Color.TRANSPARENT)
	for i in Land.TITLES.size():
		stage.start(Surface.new(Land.new(i)), ImageTexture.create_from_image(mask))
		stage.mats.water.set_shader_parameter("reflections", false)
		stage.mats.water.set_shader_parameter("bearing", Vector2.DOWN)
		stage.cam.size = 40.
		stage.cam.position = Vector3(29.5, 41., 19.5)
		stage.cam.rotation = Vector3(-PI / 2., 0, 0)
		stage.cam.near = 30.
		stage.cam.far = 49.
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		var err = frame.save_png("res://art/map%d.png" % i)
		print(Land.TITLES[i], " ", error_string(err), " ", Time.get_ticks_msec())
		if err != OK:
			quit(1)
			return
	quit()
