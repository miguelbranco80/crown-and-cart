extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	for i in [0, 1, 2, 3]:
		a.map_id = i
		a.start()
		var birds = a.stage.effects.gulls
		if i in [1, 3]:
			assert(birds == null)
			continue
		assert(birds.body.count == 0)
		for frame in 600:
			var p = birds.route(frame / 20.)
			assert(p.y > 0. and p.distance_to(birds.route(frame / 20. + .05)) < .26)
		var pt = birds.route(0.)
		a.camera = Vector2(pt.x, pt.z)
		a.align_camera()
		a.field.animate(.0)
		assert(birds.body.count == 0)
		for x in 7:
			for y in 7:
				a.field.visible_cells[Vector2i(a.camera.round()) + Vector2i(x - 3, y - 3)] = true
		a.field.animate(.0)
		assert(birds.body.count == 3 and birds.inner.count == 6 and birds.tips.count == 6)
		a.stage.sky.mode = 2
		a.field.animate(.0)
		assert(birds.body.count == 0)
		a.stage.sky.mode = 1
		a.set_quality(0)
		a.field.animate(.0)
		assert(birds.body.count == 0)
		a.set_quality(2)
	print("River and lake gulls have continuous flight, fog, lighting and quality limits")
	quit()
