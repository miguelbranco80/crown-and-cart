extends RefCounted
## Cosmetic work follows production and visible traffic. Workers are
## children of the building and never appear in selection or pathfinding.
const U = Vector3.UP


static func attach(library, node, kind, side, mat):
	match kind:
		"Stable":
			for i in 2:
				var pony = library.piece("Bay" if i == 0 else "Palomino", side, mat)
				node.add_child(pony)
				pony.position = Vector3(-.72 + i * 1.44, .564, .111)
		"Works":
			var smith = worker(library, node, "Mallet", side, mat)
			smith.position = Vector3(-.066, .056, .774)
			var iron = library.piece("Billet", side, mat)
			node.add_child(iron)
			iron.position = Vector3(.052, .36, 1.04)
			iron.hide()
		"Mine":
			var skip = library.piece("OreSkip", 0, mat)
			node.add_child(skip)
			skip.position = Vector3(0, .008, .41)
			var miner = worker(library, node, "Pick", 0, mat)
			miner.rotation.y = PI + .05
			miner.position = Vector3(.365, .036, .868)
			miner.hide()


static func worker(library, node, tool, side, mat):
	var man = library.piece("Wright", side, mat)
	node.add_child(man)
	var arm = library.piece(tool, side, mat)
	man.add_child(arm)
	arm.position = Vector3(.115, .415, .0)
	return man


static func stable(node, unit, t):
	for i in 2:
		var pony = node.get_child(i)
		var time = t + unit.id * .83 + float(i) * 2.19
		var nod = smoothstep(.53, .96, sin(time * 1.34))
		var watching = .75 if not unit.queue.is_empty() else .23
		pony.rotation.x = .17 * nod + .037 * sin(time * 4.3) - .11 * watching
		pony.rotation.y = sin(time * 1.55) * watching + .079 * cos(time * 4.16)
		pony.rotation.z = .116 * sin(time * 1.78) * nod


static func swing(worker_node, time, dt, fx, point, mining):
	# A long lift, a quick downswing, and one burst at contact even when
	# several frames have elapsed between consecutive animation samples.
	var speed = 1.36 if mining else 1.78
	var phase = fposmod(time * speed, 1.)
	var hit = smoothstep(.48, .753, phase) - .39 * smoothstep(.814, 1., phase)
	var low = 1. - smoothstep(.0, .482, phase)
	var pose = low * .61 + hit
	worker_node.rotation.x = .218 * pose - .071
	worker_node.get_child(0).rotation.x = -2.66 + 2.5 * pose
	if dt <= 0. or floorf(time * speed - .73) == floorf((time - dt) * speed - .73):
		return
	for j in 4:
		var v = fx.drift(.51 + fx.rng.randf() * .534) + U * fx.rng.randf_range(.49, 1.59)
		fx.emit("spark", point, v, .25, .027, fx.SPARK, 6.81)
	fx.emit("glint", point, Vector3.ZERO, .181, .42, fx.FLASH)
	if mining:
		fx.emit("puff", point, U * .276, .41, .375, Color(fx.DUST, .62))


static func forge(node, u, t, dt, fx):
	var smith = node.get_child(0)
	var billet = node.get_child(1)
	billet.visible = not u.queue.is_empty()
	if billet.visible:
		var at = node.position + billet.position + U * .03
		swing(smith, t + u.id * .13, dt, fx, at, false)
	else:
		smith.rotation.x = .036 * sin(t * 2.6 + u.id)
		smith.get_child(0).rotation.x = -.276


static func skip_slide(loading):
	return smoothstep(.0, .57, loading) - smoothstep(3.35, 3.95, loading)


static func mine(node, loading, dt, fx):
	var skip = node.get_child(0)
	var miner = node.get_child(1)
	miner.visible = loading > 0.
	skip.visible = miner.visible
	if not miner.visible:
		return
	var slide = skip_slide(loading)
	skip.position.z = .371 + slide * .476
	var point = node.transform * Vector3(.245, .377, .548)
	swing(miner, loading, dt, fx, point, true)
