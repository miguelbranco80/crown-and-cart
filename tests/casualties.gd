extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var fx = app.stage.effects
	var library = app.stage.company.library
	var original = []
	for kind in app.game.Rules.UNITS:
		var actor = library.piece(kind, 0, app.stage.mats.troops)
		app.stage.add_child(actor)
		actor.position = app.stage.surface.world(Vector2(11., 19. + original.size() * .46))
		actor.rotation.y = .83
		actor.pose(.04, .03, .06, .24, .82, true)
		original.append(actor)
		fx.fall(actor, kind)
	assert(fx.remains.size() == 6 and fx.remains[0].pose.pieces.size() == 2)
	var shield = original[0].joints.shield
	var before = shield.global_position
	var rest
	for i in 122:
		fx.update(null, .033)
		if i < 100:
			assert(shield.global_transform.is_finite())
			for actor in original:
				for n in actor.joints.values():
					assert(n.global_transform.is_finite())
		if i == 8:
			assert(shield.global_position.y > before.y)
		if i == 39:
			rest = shield.global_position
			assert(rest.y < before.y)
			assert(shield.global_basis.z.y > .8)
		if i == 58:
			assert(rest.is_equal_approx(shield.global_position))
	assert(fx.remains.is_empty() and not is_instance_valid(shield))
	print("Jointed falls, dropped weapons, landing and cleanup for six unit types passed")
	quit()
