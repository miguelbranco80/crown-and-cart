extends SceneTree
const Battle = preload("res://engine/match.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var game = Battle.new(i)
		for cell in [
			Vector2i(15, 10),
			Vector2i(23, 10),
			Vector2i(22, 10),
			Vector2i(23, 11),
			Vector2i(23, 9),
			Vector2i(23, 6),
			Vector2i(22, 9)
		]:
			assert(game.land.free_tile(cell), str(i, cell))
		var shooter = game.spawn("Onager", 0, Vector2i(15, 10))
		var target = game.spawn("Tower", 1, Vector2i(23, 10))
		var ally = game.spawn("Pike", 0, Vector2i(22, 10))
		var straggler = game.spawn("Bow", 1, Vector2i(23, 11))
		var escape = game.spawn("Rider", 1, Vector2i(23, 9))
		game.order([shooter], "attack", null, target.id)
		game.order([escape], "move", Vector2i(23, 6))
		game.order([straggler], "hold")
		game.order([ally], "hold")
		# Suppress other attacks before the first tick. An arrow already
		# in flight still lands when its shooter's cooldown changes.
		for u in [ally, straggler, target, escape]:
			u.cool = 10.
		shooter.cool = 0.
		game.step()
		assert(game.missiles.size() == 1 and target.hp == 550 and game.arrows.is_empty())
		game.damage(1, shooter, 200)
		var old = Vector3(ally.hp, straggler.hp, escape.hp)
		for k in 10:
			game.step()
		assert(target.hp == 550 and not game.missiles.is_empty())
		game.step()
		assert(game.missiles.is_empty())
		assert(target.hp == 468 and straggler.hp < old.y)
		assert(is_equal_approx(ally.hp, old.x) and is_equal_approx(escape.hp, old.z))
		var besieged = game.spawn("Onager", 0, Vector2i(22, 9))
		game.order([besieged], "attack", null, target.id)
		game.step()
		assert(game.missiles.is_empty())
	print("Delayed stone impacts, area damage, minimum range and dodges on all maps passed")
	quit()
