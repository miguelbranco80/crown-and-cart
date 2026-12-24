extends SceneTree
func _initialize():call_deferred("test")
func test():
	var a=load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var g=a.game
	var c=g.find(0,"Cart")[0]
	var cart=a.stage.company.actors[c.id]
	var steps=[]
	var loaded=false
	for tick in 100:
		a.tick_game()
		a.field.blend=1.
		a.field.animate(.1)
		var chunks=a.stage.effects.ore.count
		if chunks and not chunks in steps:steps.append(chunks)
		if c.cargo>0:
			assert(chunks==0 and cart.joints.load.visible and g.income[0]==0)
			loaded=true
		if g.income[0]>0:break
	assert(not cart.joints.load.visible and loaded)
	assert(g.income[0]==75 and steps.size()==8)
	print("Eight loading stages, departure with cargo and deposit only on arrival passed")
	quit()
