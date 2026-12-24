extends SceneTree
const Stage = preload("res://art/stage.gd")
const Land = preload("res://engine/land.gd")
const Surface = preload("res://art/surface.gd")


func _initialize():
	call_deferred("test")


func test():
	var stage = Stage.new()
	root.add_child(stage)
	stage.surface = Surface.new(Land.new(0))
	for angle in [0.0, 0.5, 1.9, 4.0]:
		for zoom in [0.5, 1.1, 2.6]:
			stage.yaw = angle
			stage.focus(Vector2(9, 20), zoom)
			for p in [Vector2(8, 20), Vector2(4, 17), Vector2(12, 19), Vector2(29, 19)]:
				var pos = stage.surface.world(p)
				var xy = stage.project(pos)
				assert(stage.pick_ground(xy).distance_to(p) < 0.05)
	# At a shallow pitch, the deck can project over the river and the
	# ridge can overlap the road. Round-trip a set of former problem cells.
	for i in Land.TITLES.size():
		if i != 0:
			stage.surface = Surface.new(Land.new(i))
		var points = [
			[Vector2(30, 6), Vector2(30, 32), Vector2(28, 31), Vector2(25, 13)],
			[Vector2(32, 7), Vector2(20, 28)],
			[Vector2(32, 29), Vector2(27, 10), Vector2(25, 7)],
			[Vector2(20, 32), Vector2(47, 32), Vector2(52, 32)],
			[Vector2(25, 11), Vector2(38, 9), Vector2(31, 28)],
			[Vector2(29, 10), Vector2(30, 19), Vector2(29, 25), Vector2(33, 30)]
		][i]
		for pitch in [.49, .68, 1.]:
			for yaw in [.0, .41, .88, 1.45, 2.36, 3.48, 4.15, 5.92]:
				stage.yaw = yaw
				stage.pitch = pitch
				stage.focus(Vector2(29, 19), 1.)
				for p in points:
					var screen = stage.project(stage.surface.world(p))
					assert(stage.pick_ground(screen).distance_to(p) < .005, str(i, yaw, pitch, p))
	print("Projection and ground selection on bridges, shores, hills and ridges passed")
	quit()
