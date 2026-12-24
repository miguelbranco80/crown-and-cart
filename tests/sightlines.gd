extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var lines = a.stage.sightlines
	var rider = a.game.spawn("Rider", 0, Vector2i(35, 19))
	a.field.animate(.016)
	var node = a.stage.company.actors[rider.id]
	assert(not node.visible and lines.active)
	var previous = node.gait
	var repaints = lines.redraws
	for i in 25:
		rider.pos.x += .02
		a.field.animate(.016)
	assert(node.gait != previous and repaints == lines.redraws)
	a.camera = rider.pos
	a.align_camera()
	a.field.animate(.016)
	assert(node.visible and lines.redraws > repaints)
	var p = Vector2i((a.stage.project(node.position + Vector3.UP * .69) * .2).round())
	assert(lines.image().get_pixelv(p).g > .99)
	# A faint edge still decodes to the unit depth, not the back plane.
	lines.bitmap = lines.empty.duplicate()
	lines.paint(Vector2i(44, 36), 12, 138)
	var edge = lines.image().get_pixel(53, 36)
	assert(edge.g > .1 and edge.g < .9 and absf(edge.r / edge.g * 255. - 138.) < 1.8)
	a.photo_mode(true)
	a.field.animate(0.)
	assert(not lines.active)
	a.photo_mode(false)
	a.field.animate(0.)
	assert(lines.active)
	print("Offscreen cadence, terrain masks, cache invalidation and photo mode passed")
	quit()
