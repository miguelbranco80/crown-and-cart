extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.map_id = 2
	a.start()
	a.camera = Vector2(20., 14.)
	a.align_camera()
	var fx = a.stage.effects.leaffall
	assert(fx.crowns.size() > 30)
	for b in fx.crowns:
		assert(a.game.land.terrain.get(Vector2i(roundi(b.x), roundi(b.z))) == "pine")
	a.field.visible_cells.clear()
	fx.update(a.field)
	assert(fx.batch.count == 0)
	a.game.spawn("Rider", 0, Vector2i(21, 11))
	a.field.sight()
	a.field.animate(.3)
	assert(fx.batch.count > 8)
	var first = fx.batch.count
	a.field.animate(.0)
	assert(first == fx.batch.count)
	var phases = []
	for j in 16:
		a.field.animate(.23)
		if not phases.has(fx.batch.count):
			phases.append(fx.batch.count)
	assert(phases.size() > 1)
	a.set_quality(0)
	a.field.animate(.1)
	assert(fx.batch.count == 0)
	print("Falling leaves follow the woods, vision and game clock on Ambermere")
	quit()
