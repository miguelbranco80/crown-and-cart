extends SceneTree
func _initialize():call_deferred("test")

func test():
	var app=load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var g=app.game
	var ram=g.spawn("Ram",0,Vector2i(51,22))
	g.order([ram],"attack",null,g.castles[1].id)
	g.castles[1].hp=10.
	# The keep is off camera before the last blow.
	assert(app.camera.x<12)
	app.tick_game()
	assert(app.state=="over" and g.winner==0 and app.finale>0)
	assert(not app.hud.visible and app.camera.x>45)
	assert(app.stage.effects.remains.size()>0)
	for i in 32:app._process(.1)
	assert(app.hud.visible and app.finale<=0. and g.tick==1)
	assert(app.stage.effects.remains.is_empty())
	app.action("start")
	assert(app.state=="battle" and app.field.visible and app.camera.x<12)
	print("Off-camera castle fall, final score and rematch passed")
	quit()
