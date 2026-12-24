extends SceneTree
const Land = preload("res://engine/land.gd")
const Surface = preload("res://art/surface.gd")
const Stage = preload("res://art/stage.gd")


func _initialize():
	call_deferred("run")


func run():
	var stage = Stage.new()
	root.add_child(stage)
	stage.surface = Surface.new(Land.new(0))
	stage.focus(Vector2(29, 19), 1.)
	stage.mats.model = StandardMaterial3D.new()
	stage.mats.troops = stage.mats.model
	var fx = stage.effects
	fx.reset(stage)
	var a = {kind = "Bow", pos = Vector2(27, 19)}
	var b = {kind = "Pike", pos = Vector2(32, 19)}
	var shot = {kind = a.kind, from = a.pos, aim = b.pos, target_kind = b.kind}
	var path = fx.arrow_path(shot)
	assert(fx.arc(path, .5).y > path.start.y)
	fx.shaft(shot, .37)
	assert(fx.shafts.count == 1 and fx.glow.count > 0)
	fx.pin(shot)
	fx.strike(b, a)
	fx.update(null, .11)
	assert(fx.projectiles.is_empty() and not fx.particles.is_empty())
	fx.update(null, .02)
	assert(fx.mist.count > 0 and fx.glow.count > 0)
	var fort = MeshInstance3D.new()
	fort.mesh = BoxMesh.new()
	stage.add_child(fort)
	fort.position = stage.surface.world(b.pos)
	fx.fall(fort, "Tower")
	fx.update(null, .24)
	assert(fx.shards.count > 0 and fort.position.y < stage.surface.height(b.pos))
	for i in 66:
		fx.update(null, .1)
	assert(not is_instance_valid(fort) and fx.remains.is_empty() and fx.particles.is_empty())
	print("Ballistic tracers, impacts, debris and collapse cleanup passed")
	quit()
