extends RefCounted
const U = Vector3.UP
const RULES = preload("res://engine/rules.gd").DATA
const FIRE = Color("ff8634")
var fx
var stage
var t: float
var transfers = []
var blend = 1.


func _init(host):
	fx = host
	stage = fx.stage


func plume(at, size, tint, phase):
	for i in 11:
		var age = fposmod(i * .091 + t * .38 + phase, 1.)
		var sway = Vector3(sin(t * 3.5 + i), 0, cos(t * 2.66 + i * .42)) * age * .22
		var p = at + size * (Vector3(age * age * 1.11, age * 1.99, -age * .44) + sway)
		var alpha = (1. - age) * smoothstep(0., .083, age) * tint.a
		fx.mist.puff(p, (.27 + age * 1.33) * size, Color(tint, alpha), 1., age, i * .09)


func flame(at, size, phase):
	var bright = .81 + .13 * sin(phase + t * 7.32) + .06 * sin(t * 18. - phase)
	var a = at + U * size * .36
	fx.glow.puff(a, size * 2.46, Color(FIRE, .66 * bright))
	var basis = stage.cam.basis.scaled_local(Vector3(.7, 1.34 * bright, 1.) * size)
	fx.fire.put(a, basis, Color.WHITE, Color(fposmod(t * .41, 1.), 0, phase))
	for i in 4:
		var f = fposmod(float(i) * .25 + t * .9 + phase, 1.)
		var p = (
			a + Vector3(.28 * f + .21 * sin(phase + i * 6. + f * 4.), f * .96, .19 * cos(i * 1.32)) * size
		)
		fx.glow.streak(p, p + U * .11 * size, .05 * size, Color(fx.FLASH, (1. - f) * .96))


func damaged(u, at, hp):
	var size = 1.44 if u.kind == "Castle" else .53 if u.kind == "Tower" else .82
	var points = [
		Vector3(.67, 1.13, .31),
		Vector3(-.59, 1.01, -.28),
		Vector3(-.29, 1.38, .53),
		Vector3(.56, 1.02, -.44)
	]
	if u.kind == "Castle":
		points = [
			Vector3(1.82, 1.58, 1.82),
			Vector3(-1.02, 2.16, .23),
			Vector3(.41, 3.57, -.5),
			Vector3(-1.85, 1.58, 1.81)
		]
	elif u.kind == "Tower":
		points = [
			Vector3(.16, 1.69, .21),
			Vector3(-.19, 1.79, .13),
			Vector3(.22, 2.17, -.14),
			Vector3(-.21, 1.19, .23)
		]
	for i in 4:
		if hp > .63 - .137 * i:
			break
		var p = at + points[i]
		if hp < .49:
			flame(p, size * 1.24, i * .349)
		plume(p, size, Color("484047b6") if hp < .49 else Color("877f75a8"), i * .147)


func site(u, at, hp, dt):
	if u.left > 0. or u.repairing:
		if fx.rng.randf() < dt * 4.3:
			var width = RULES[u.kind].radius + .39
			var d = fx.drift(width)
			var p = stage.surface.world(u.pos + Vector2(d.x, d.z), .086)
			fx.emit("puff", p, Vector3(.062, .21, 0), .94, .8, Color(fx.DUST, .52))
			if u.repairing:
				fx.emit("glint", p + U * .46, Vector3.ZERO, .232, .64, fx.SPARK)
		if u.left > 0:
			return
	match u.kind:
		"Works":
			if not u.queue.is_empty():
				fx.glow.puff(at + Vector3(.052, .39, 1.04), .364, Color("ff8538aa"))
			plume(at + Vector3(.748, 2.724, -.623), .95, Color("767373b7"), .0)
			plume(at + Vector3(.748, 2.284, .056), .74, Color("ac9c8a90"), .65)
			flame(at + Vector3(.738, .15, .736), .5, .37)
		"Castle":
			for x in [-.51, .51]:
				var p = at + Vector3(x, .9, 2.39)
				flame(p, .24, .5 + x * .9)
				fx.glow.puff(p, .98, Color(FIRE, .49))
		"Depot":
			for x in [-1.14, 1.14]:
				fx.glow.puff(at + Vector3(x, .796, .97), .59, Color(FIRE, .39))
	if hp < .63:
		damaged(u, at, hp)


func load_ore(u, node):
	var cart = node.transform * Vector3(0, .572, -.762)
	var lerp_time = u.loading - .1 * (1. - blend)
	var mine = (
		stage.surface.world(u.mine, .298)
		+ Vector3(0, 0, .288 + .365 * preload("res://art/trades.gd").skip_slide(lerp_time))
	)
	# A succession of ore pieces thrown from the mine to the wagon.
	# The real gold is still credited only after the cart docks at home.
	for i in 8:
		var phase = (lerp_time - .42 * i) / .58
		var bed = cart + node.basis * Vector3((i % 3 - 1) * .144, .036 * (i % 2), .098 * sin(i * 4.2))
		if phase <= 0.:
			continue
		phase = minf(1., phase)
		var point = mine.lerp(bed, phase) + U * (3.38 * phase * (1. - phase))
		fx.ore.put(point, Basis(Vector3(.39, .681, .91).normalized(), phase * 8.7 + i), Color.WHITE)
		if phase < 1.:
			fx.glow.puff(point, .27, Color(fx.FLASH, .47))
		elif i % 3 == 0:
			fx.glow.puff(bed, .19, Color(fx.SPARK, .64 * pow(maxf(0., sin(lerp_time * 6. + i)), 5.)))


func unload(node, door):
	if not node.visible:
		return
	var start = node.transform * Vector3(0, .568, -.762)
	var end = stage.surface.world(door, .36)
	transfers.append({start = start, end = end, time = 0.})


func deliveries(dt):
	for i in range(transfers.size() - 1, -1, -1):
		var task = transfers[i]
		task.time += dt
		if task.time > .61:
			transfers.remove_at(i)
			continue
		for k in 7:
			var f = (task.time - .042 * k) / .348
			if f >= 1.:
				continue
			f = maxf(0., f)
			var x = Vector3((k % 3 - 1) * .129, .071 * (k % 2), .121 * sin(k * 3.52))
			var p = (task.start + x).lerp(task.end, f) + U * ((2.28 + .149 * k) * f * (1. - f))
			var s = 1. - smoothstep(.75, 1., f)
			fx.ore.put(p, Basis(Vector3.RIGHT, f * 4. + k).scaled(Vector3.ONE * s), Color.WHITE)
			fx.glow.puff(p, .22, Color(fx.SPARK, .54 * s))
		fx.glow.puff(task.end, .86, Color(fx.FLASH, .61 * sin(PI * task.time / .61)))


func feet(u, node, dt):
	var p = node.position
	var long_body = u.kind in ["Ram", "Cart", "Rider", "Onager"]
	var along = node.basis.z
	if u.kind == "Cart":
		if u.mine != null and u.mode == "harvest" and u.loading > 0. and not u.walking:
			load_ore(u, node)
	if node.pace > .16 and fx.rng.randf() < node.pace * dt * (7.9 if long_body else 4.17):
		var where = p + fx.drift(.12) + U * .087 - along * (.457 if long_body else .13)
		fx.emit(
			"puff",
			where,
			fx.drift(.159) + U * .19,
			.47 if long_body else .37,
			.49 if long_body else .316,
			Color(
				Color("e9f4ff") if stage.surface.land.index == 1 else fx.DUST, .47 - .29 * stage.climate.wet
			)
		)


func drift_field(field):
	var winter = field.game.land.index == 1
	var count = roundi(750 * stage.climate.snow) if winter else roundi(78 * (1. - stage.climate.rain))
	for i in count:
		# A tiled space around the camera avoids both a full-map particle system
		# and particles visibly translating when the camera pans.
		var phase = i * .756
		var x = sin(i * 156.5) * 31. + t * (.37 if winter else .156)
		var z = sin(i * .92) * 53. + .16 * sin(phase + t)
		var y = fposmod(i * 1.507 - t * .67, 6.14) if winter else 1.49 + .96 * sin(phase + t * .78)
		var span = 33.
		var p = (
			stage.aim
			+ (Vector2(x, z) - stage.aim + Vector2.ONE * span * .5).posmod(span)
			- Vector2.ONE * span * .5
		)
		var xyz = Vector3(p.x, y, p.y)
		if not fx.DETAIL.has_point(stage.project(xyz)) or not field.visible_cells.has(Vector2i(p.round())):
			continue
		var brightness = .65 + .31 * sin(phase + t * 2.34)
		if winter:
			fx.mist.puff(xyz, .044 + .021 * sin(phase), Color(Color.WHITE, brightness))
		else:
			var intensity = stage.sky.dusk
			fx.glow.puff(
				xyz,
				.043 + .014 * cos(i) + intensity * .087,
				Color(fx.SPARK.lerp(Color("ffdb5d"), intensity), brightness * (.64 + .36 * intensity))
			)
			if intensity > .07:
				fx.glow.puff(xyz, .381, Color(Color("ffac3b"), brightness * intensity * .418))


func draw(field, dt):
	t = field.clock
	blend = field.blend
	deliveries(dt)
	var g = field.game
	for id in stage.company.actors:
		var node = stage.company.actors[id]
		if not node.visible or not fx.DETAIL.has_point(stage.project(node.position)):
			continue
		var u = g.actors[id]
		if RULES[u.kind].has("radius"):
			if field.visible_cells.has(Vector2i(u.pos.round())):
				site(u, node.position, u.hp / RULES[u.kind].hp, dt)
		else:
			feet(u, node, dt)
	for tile in stage.company.mines:
		if not field.visible_cells.has(tile) or g.land.mines[tile] <= 0:
			continue
		var p = stage.company.mines[tile].position
		var a = t * .83 + tile.x * 1.21 + tile.y * .27
		var flash = pow(maxf(0., sin(a * 2.66)), 9.)
		var pos = Vector3(.47, .28, .494) if sin(a * .62) > 0 else Vector3(-.127, .98, .113)
		fx.glow.puff(p + pos, .57, Color(fx.SPARK, flash), 1.)
		fx.glow.puff(p + Vector3(.269, .56, .49), .51, Color(FIRE, .43))
	stage.sky.lights(field, fx)
	drift_field(field)
