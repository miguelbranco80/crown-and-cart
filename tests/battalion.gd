extends SceneTree
## Shared draws must exactly match the original joint transforms. Exercise
## capacity growth, visibility, cargo and loose equipment on the same field.


func _initialize():
	call_deferred("run")


func verify_part(army, id, part):
	var puppet = army.actors[id]
	var joint = puppet.joints[part]
	for pair in puppet.sections:
		if pair[0] == joint:
			var batch = pair[1].gpu
			for i in batch.visible_instance_count:
				var pose = pair[1].poses[i]
				if DisplayServer.get_name() != "headless":
					assert(batch.get_instance_transform(i).is_equal_approx(pose))
				if joint.global_transform.is_equal_approx(pose):
					return batch
	assert(false, "Missing pose for " + str(id) + " · " + part)
	return null


func run():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var game = app.game
	var army = app.stage.company
	var field = app.field
	var pikes = []
	var cavalry = []
	for i in 17:
		pikes.append(game.spawn("Pike", 0, Vector2i(1 + i % 6, 14 + i / 6)))
	for i in 5:
		cavalry.append(game.spawn("Rider", 0, Vector2i(10, 16 + i)))
	var red = game.spawn("Pike", 1, Vector2i(11, 17))
	var cart = game.find(0, "Cart")[0]
	field.sight()
	field.animate(.016)
	var heads = verify_part(army, pikes[0].id, "head")
	assert(heads.visible_instance_count == 19)
	for u in pikes:
		assert(verify_part(army, u.id, "head") == heads)
	assert(verify_part(army, red.id, "head") != heads)
	var coats = {}
	for u in cavalry:
		coats[verify_part(army, u.id, "horse").mesh] = true
	assert(coats.size() == 5)
	cart.cargo = 75
	field.animate(.04)
	var load_mesh = verify_part(army, cart.id, "load")
	assert(load_mesh.visible_instance_count == 1)
	cart.cargo = 0
	red.pos = Vector2(50, 17)
	field.sight()
	field.animate(.04)
	assert(load_mesh.visible_instance_count == 0)
	assert(not army.actors[red.id].visible)
	var casualty = army.actors[pikes[0].id]
	var shield = casualty.joints.shield
	var before = shield.global_transform
	army.retire(pikes[0])
	game.actors.erase(pikes[0].id)
	assert(casualty.sections.is_empty() and shield.top_level)
	assert(shield.get_child(0) is MeshInstance3D and shield.global_transform.is_equal_approx(before))
	field.animate(.14)
	assert(heads.visible_instance_count == 18 and shield.global_position.y > before.origin.y)
	app.camera = Vector2(51., 19.)
	app.align_camera()
	field.animate(.02)
	assert(heads.visible_instance_count == 0)
	app.start()
	assert(not is_instance_valid(shield))
	assert(verify_part(army, app.game.find(0, "Pike")[0].id, "head").visible_instance_count == 2)
	print("Batched poses, color variants, growing ranks, fog, fallen equipment and restart passed")
	quit()
