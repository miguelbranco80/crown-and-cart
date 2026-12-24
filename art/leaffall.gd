extends RefCounted
## Each crown sheds a small number of leaves. Fall, tumble, then settle on the
## sampled surface. The phase is a pure function of game time, even off camera.
const Kit = preload("res://art/mesh.gd")
const Batch = preload("res://art/batch.gd")
const PALETTE = [Color("f47e18"), Color("ec5625"), Color("ffb82d"), Color("d84418"), Color("ffd14b")]
var stage
var crowns = []
var batch


func _init(fx):
	stage = fx.stage
	var leaf = Kit.new()
	var base = Vector3(.0, .0, -.054)
	var tip = Vector3(.0, .007, .057)
	var rib = Vector3(.0, .014, .001)
	for sign_x in [-1., 1.]:
		var side = Vector3(.039 * sign_x, .0, -.01)
		var point = Vector3(.031 * sign_x, .003, .023)
		leaf.tri(base, rib, side, Color("fff1bd"))
		leaf.tri(side, rib, point, Color.WHITE)
		leaf.tri(point, rib, tip, Color("ffe7bc"))
	leaf.rod(base, base + Vector3(.019, .011, -.04), .004, Color("91501d"), 4)
	batch = Batch.new(fx, stage.mats.troops, leaf.mesh(), 440)
	if stage.pasture:
		crowns = stage.pasture.crowns


func update(field):
	batch.begin(stage.cam)
	if stage.quality > 0:
		var time = field.clock
		var gust = .34 * sin(.67 * time) + .133 * sin(1.21 * time)
		for b in crowns:
			if not stage.on_stage(b, 4.):
				continue
			var origin = Vector2(b.x, b.z)
			if not field.visible_cells.has(Vector2i(origin.round())):
				continue
			for i in 4 if stage.quality == 2 else 2:
				var seed = b.x * 7.46 + b.z * 33.7 + i * 1.74
				var life = fposmod(time * (.132 + .024 * sin(seed * 11.)) + seed, 1.)
				var phase = clampf(life * 1.41, 0., 1.)
				var tilt = sin(phase * 8.41 + seed)
				var swirl = Vector2.from_angle(phase * 7.17 + seed * .481) * (.15 + phase * .32)
				var drift = (
					Vector2(
						1.7 + .7 * sin(seed) + gust * (1. - smoothstep(.53, 1., phase)), -.67 + .46 * tilt
					)
					* phase
				)
				var xy = origin + Vector2.from_angle(seed) * .784 + swirl + drift
				if not field.visible_cells.has(Vector2i(xy.round())):
					continue
				var floor_height = maxf(stage.surface.height(xy), stage.surface.BANK)
				var height = lerpf(b.y, floor_height + .027, phase) + .096 * tilt * sin(PI * phase)
				var p = Vector3(xy.x, height, xy.y)
				var dim = smoothstep(.0, .046, life) * (1. - smoothstep(.831, 1., life))
				var fade = 1. - smoothstep(.83, 1., phase)
				var scale = dim * (.983 + .264 * cos(seed * 4.))
				if scale < .01:
					continue
				var rot = Basis.from_euler(
					Vector3(tilt * 1.16 * fade, phase * 12. + seed, sin(phase * 12. + seed) * fade)
				)
				batch.put(
					p, rot.scaled(Vector3.ONE * scale), PALETTE[int(absf(seed * 61.)) % PALETTE.size()]
				)
	batch.end()
