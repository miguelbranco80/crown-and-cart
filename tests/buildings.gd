extends SceneTree


func _init():
	var game = preload("res://engine/match.gd").new()
	var p = Vector2i(4, 17)
	assert(not game.sell(game.castles[0]))
	assert(game.build(0, "Hall", p) == "")
	var hall = game.actors[game.serial]
	assert(game.sell(hall))
	assert(game.gold[0] == 798 and game.land.free_tile(p))
	assert(not game.sell(hall))
	assert(game.build(0, "Hall", p) == "")
	for t in 80:
		game.step()
	hall = game.actors[game.serial]
	assert(hall.left == 0)
	var before = game.gold[0]
	hall.hp -= 24
	game.repair(hall)
	for t in 10:
		game.step()
	assert(hall.hp == 680 and not hall.repairing)
	assert(game.train(0, "Bow") == "")
	assert(game.sell(hall))
	assert(game.gold[0] == before - 6 + 130)
	assert(game.population(0) == 4)
	print("Sale, build cancellation and repair passed")
	quit()
