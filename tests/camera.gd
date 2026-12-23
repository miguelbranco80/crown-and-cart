extends SceneTree
const Stage = preload("res://art/stage.gd")
const Land = preload("res://engine/land.gd")
const Surface = preload("res://art/surface.gd")

func _initialize():
	call_deferred("test")

func test():
	var stage=Stage.new()
	root.add_child(stage)
	stage.surface=Surface.new(Land.new(0))
	for angle in [0.0, 0.5, 1.9, 4.0]:
		for zoom in [0.5, 1.1, 2.6]:
			stage.yaw=angle
			stage.focus(Vector2(9,20),zoom)
			for p in [Vector2(8,20),Vector2(4,17),Vector2(12,19),Vector2(29,19)]:
				var pos=stage.surface.world(p)
				var xy=stage.project(pos)
				assert(stage.pick_ground(xy).distance_to(p)<0.05)
	print("Projection and terrain picking passed")
	quit()
