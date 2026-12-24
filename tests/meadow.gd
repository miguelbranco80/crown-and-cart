extends SceneTree


func _initialize():
	call_deferred("check")


func check():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.map_id = 3
	app.start()
	var field = app.field
	var stage = app.stage
	var wake = stage.effects.wake
	for kind in ["corn", "oats", "poppy"]:
		assert(stage.pasture.library[kind].get_aabb().size.y > .18)
	var horse = app.game.spawn("Rider", 0, Vector2i(12, 19))
	app.game.order([horse], "move", Vector2i(16, 18))
	app.tick_game()
	field.animate(.1)
	assert(wake.active and not wake.marks.is_empty())
	var used = wake.uploads
	field.animate(.0)
	assert(wake.uploads == used)
	app.set_quality(0)
	field.animate(1.)
	assert(not wake.active and wake.marks.is_empty())
	app.set_quality(2)
	var foe = app.game.find(1, "Pike")[0]
	foe.walking = true
	horse.walking = false
	for unit in app.game.actors.values():
		if unit.side == 0:
			unit.walking = false
	wake.update(field, .08)
	assert(not wake.active and wake.marks.is_empty())
	var edge = Vector2(59.45, 39.32)
	wake.paint(edge)
	assert(wake.marks.size() > 1 and wake.values[-1] > 128)
	print("Ripening fields, local grass movement, pause and recovery verified")
	quit()
