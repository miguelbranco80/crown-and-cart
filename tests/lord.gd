extends SceneTree
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


# Passive defense leaves the initial pikes, bow and castle firing. The rival
# must overcome them with production, real travel and damage on every map.
func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var previous = 4501
		for difficulty in 3:
			var game = Battle.new(i)
			var lord = Lord.new(difficulty)
			var first_hit = 0
			for n in 4500:
				lord.think(game)
				game.step()
				if first_hit == 0 and game.castles[0].hp < game.DATA.Castle.hp:
					first_hit = game.tick
				if game.winner >= 0:
					break
			print(
				game.land.TITLES[i],
				" difficulty ",
				difficulty,
				" raids ",
				lord.raids,
				" recruits ",
				lord.recruited,
				" first hit ",
				first_hit,
				" end ",
				game.tick
			)
			assert(game.winner == 1 and first_hit > 0 and first_hit < previous)
			assert(lord.recruited > 0 and game.income[1] > 0 and lord.raids >= 1)
			assert(not game.find(1, "Hall").is_empty())
			previous = first_hit
	quit()
