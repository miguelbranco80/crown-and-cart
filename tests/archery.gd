extends SceneTree

const Game = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")
const Archive = preload("res://engine/archive.gd")


func _init():
	for shooter in ["Bow", "Tower", "Castle"]:
		var g = Game.new()
		var u = g.castles[0] if shooter == "Castle" else g.spawn(shooter, 0, Vector2i(18, 20))
		var v = g.spawn(
			"Pike", 1, Vector2i(u.pos) + (Vector2i(-5, 0) if shooter == "Castle" else Vector2i(5, 0))
		)
		var health = v.hp
		g.strike(u, v)
		assert(v.hp == health and g.arrows.size() == 1)
		var shot = g.arrows[0]
		var duration = shot.steps + 1
		if shooter != "Castle":
			g.damage(1, u, 2000)
		g.order([v], "move", Vector2i(v.pos) + Vector2i(0, -3))
		var clone = Archive.world(Archive.snapshot(g, Lord.new()))[0]
		assert(clone.arrows == g.arrows)
		for j in duration - 1:
			g.step()
			clone.step()
			assert(health == v.hp and g.arrows == clone.arrows)
		g.step()
		clone.step()
		assert(g.events.any(func(e): return e[0] == "pin"))
		assert(v.hp == health - g.DATA[shooter].damage and clone.actors[v.id].hp == v.hp)
		var data = Archive.snapshot(g, Lord.new())
		data.erase("arrows")
		assert(Archive.world(data)[0].arrows.is_empty())
		data.arrows = [{"kind": "invalid"}]
		assert(not Archive.valid(data))
	var g = Game.new()
	var archer = g.spawn("Bow", 0, Vector2i(22, 20))
	var ram = g.spawn("Ram", 1, Vector2i(24, 20))
	g.strike(archer, ram)
	for j in 3:
		g.step()
	assert(is_equal_approx(ram.hp, g.DATA.Ram.hp - .35 * g.DATA.Bow.damage))
	g.strike(archer, ram)
	g.damage(0, ram, 2000)
	for j in 5:
		g.step()
	assert(g.arrows.is_empty() and g.kills[0] == 1)
	print("Arrow timing, moving targets, armor, lost targets and saves passed")
	quit()
