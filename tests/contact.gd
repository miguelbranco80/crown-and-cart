extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var c = a.stage.effects.contacts
	a.field.animate(.0)
	var count = c.batch.count
	assert(count > 10)
	a.game.spawn("Rider", 1, Vector2i(47, 12))
	a.field.sight()
	a.field.animate(.01)
	assert(c.batch.count == count)
	var rider = a.game.spawn("Rider", 0, Vector2i(12, 19))
	a.field.animate(.02)
	assert(c.batch.count == count + 5)
	for i in c.batch.count:
		assert(c.batch.gpu.get_instance_transform(i).is_finite())
	a.game.damage(1, rider, 1200)
	a.field.animate(.01)
	assert(c.batch.count == count)
	a.photo_mode(true)
	a.field.animate(.0)
	assert(c.batch.count == count)
	print("Contact shadows follow animated hooves, hide under fog and disappear on death")
	quit()
