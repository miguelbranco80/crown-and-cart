extends SceneTree


func _initialize():
	call_deferred("run")


func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.start()
	var g = scene.game
	var view = scene.stage.company
	var farm = g.spawn("Farm", 0, Vector2i(4, 17), true)
	var other = g.spawn("Tower", 0, Vector2i(6, 16), true)
	scene.field.animate(.0)
	assert(view.rigs.size() == 2 and not view.actors[farm.id].get_child(0).visible)
	var rig = view.rigs[farm.id]
	var h = rig.masonry.get_shader_parameter("build_to")
	var rope = rig.cord.scale.y
	g.sell(other)
	for i in 10:
		scene.tick_game()
		scene.field.animate(.1)
	assert(view.rigs.size() == 1 and rig.masonry.get_shader_parameter("build_to") > h)
	assert(rope != rig.cord.scale.y)
	for i in 40:
		scene.tick_game()
		scene.field.animate(.1)
	assert(view.rigs.is_empty() and not is_instance_valid(rig))
	assert(view.actors[farm.id].get_child(0).visible)
	assert(view.actors[farm.id].material_override == scene.stage.mats.model)
	print("Scaffolds, hoist, cancellation and windmill commissioning passed")
	quit()
