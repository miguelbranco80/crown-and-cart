extends SceneTree


func _initialize():
	call_deferred("run")


func run():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	for i in preload("res://engine/land.gd").TITLES.size():
		app.action("map" + str(i))
		app.action("start")
		await process_frame
		app.action("army")
		assert(app.selected.size() == 3)
		app.action("march")
		app.issue(Vector2(26, 19))
		for t in 40:
			app.tick_game()
		assert(app.game.find(0, "Pike")[0].pos.x > 14)
		app.action("pause")
		await process_frame
		app.action("menu")
		assert(app.confirm == "menu")
		app.action("accept")
		assert(app.state == "menu")
	await process_frame
	print("Client smoke passed")
	quit()
