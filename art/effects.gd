extends Node3D
## The simulation owns archery, artillery and damage. Sample each trajectory
## with the same interpolation fraction as the people and the cart wheels.
const Rules = preload("res://engine/rules.gd")
const Kit = preload("res://art/mesh.gd")
const Batch = preload("res://art/batch.gd")
const Mist = preload("res://art/mist.gdshader")
const Light = preload("res://art/sparks.gdshader")
const U = Vector3.UP
const FLASH = Color("ffca68")
const SPARK = Color("fff7b4")
const DUST = Color("ebd3ae")
const SMOKE = Color("6b6568")
const DETAIL = Rect2(-125, -120, 1540, 965)
var stage
var rng = RandomNumberGenerator.new()
var mist
var glow
var fire
var atmosphere
var tracks
var aftermath
var contacts
var wake
var ore
var leaffall
var gulls
var stones
var shafts
var shards
var projectiles = []
var particles = []
var remains = []
var breach
var batches = []


func reset(world):
	for child in get_children():
		child.free()
	stage = world
	rng.seed = 443
	projectiles.clear()
	particles.clear()
	remains.clear()
	breach = null
	var cloud = ShaderMaterial.new()
	cloud.shader = Mist
	cloud.set_shader_parameter("grain", stage.grain)
	var lights = ShaderMaterial.new()
	lights.shader = Light
	mist = Batch.new(self, cloud, QuadMesh.new(), 1100)
	glow = Batch.new(self, lights, QuadMesh.new(), 900)
	var arrow = Kit.new()
	arrow.rod(Vector3(0, 0, -.43), Vector3.ZERO, .014, Color("8a5630"), 5)
	arrow.rod(Vector3(0, 0, -.07), Vector3(0, 0, .05), .032, Color("d9efff"), 5, .00001)
	for i in 3:
		var d = Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / 3.)
		arrow.quad(
			Vector3(0, 0, -.283),
			Vector3(0, 0, -.416),
			d * .051 + Vector3(0, 0, -.49),
			d * .04 + Vector3(0, 0, -.35),
			Color("fff5da")
		)
	shafts = Batch.new(self, stage.mats.model, arrow.mesh(), 120)
	var box = Kit.new()
	box.box(Vector3.ZERO, Vector3(1, 1, 1), Color.WHITE)
	shards = Batch.new(self, stage.mats.model, box.mesh(), 400)
	var heat = ShaderMaterial.new()
	heat.shader = preload("res://art/fire.gdshader")
	heat.set_shader_parameter("grain", stage.grain)
	fire = Batch.new(self, heat, QuadMesh.new(), 176)
	var rock = Kit.new()
	rock.oval(Vector3.ZERO, Vector3.ONE * .153, Color("67594c"), 9, 6, .16)
	stones = Batch.new(self, stage.mats.model, rock.mesh(), 128)
	var nugget = Kit.new()
	nugget.detail = Vector2(4, 0)
	nugget.oval(Vector3.ZERO, Vector3(.071, .072, .094), Color("ffcc47"), 6, 4, .19)
	ore = Batch.new(self, stage.mats.troops, nugget.mesh(), 120)
	batches = [mist, glow, fire, shafts, shards, stones, ore]
	tracks = preload("res://art/tracks.gd").new(self)
	aftermath = preload("res://art/aftermath.gd").new(self)
	contacts = preload("res://art/contact.gd").new(self)
	wake = preload("res://art/wake.gd").new(stage) if stage.mats.has("leaves") else null
	gulls = preload("res://art/flight.gd").new(self) if stage.surface.land.index in [0, 2] else null
	leaffall = preload("res://art/leaffall.gd").new(self) if stage.surface.land.index == 2 else null
	atmosphere = preload("res://art/atmosphere.gd").new(self)


func drift(speed: float):
	var angle = rng.randf() * TAU
	return Vector3(cos(angle), 0, sin(angle)) * speed


func emit(kind, where, velocity, duration, size, tint, gravity = 0.):
	if particles.size() >= 1500:
		return
	particles.append(
		{
			kind = kind,
			at = where,
			v = velocity,
			span = duration,
			age = 0.,
			size = size,
			color = tint,
			g = gravity,
			seed = rng.randf()
		}
	)


func burst(p, strong = false):
	emit("glint", p, Vector3.ZERO, .185, .97 if strong else .55, FLASH)
	var scale = 1.25 if strong else .74
	for i in 17 if strong else 8:
		var speed = drift(rng.randf_range(.75, 3.35)) + U * rng.randf_range(-.35, 2.85)
		emit(
			"spark",
			p,
			speed * scale,
			rng.randf_range(.12, .34),
			rng.randf_range(.032, .078),
			SPARK.lerp(FLASH, rng.randf()),
			10.
		)
	for i in 8 if strong else 2:
		var velocity = drift(rng.randf_range(.49, 1.17)) + U * rng.randf_range(.24, 1.46)
		if strong:
			emit(
				"chip",
				p,
				velocity * 1.42,
				.46,
				rng.randf_range(.036, .121),
				Color("a4835c").lightened(rng.randf_range(-.12, .32)),
				9.81
			)
		emit(
			"puff",
			p,
			velocity * .42,
			rng.randf_range(.34, .63),
			scale * rng.randf_range(.45, .72),
			Color(DUST, .415)
		)


func contact(a, kind, b, arrow):
	var dir = Vector3(b.x - a.x, 0, b.y - a.y).normalized()
	var wall = Rules.DATA[kind].get("radius", -1)
	var depth = wall + .32 if wall >= 0 else .16
	var near_face = depth / maxf(.707, maxf(absf(dir.x), absf(dir.z)))
	var offset = .65 if kind in ["Rider", "Cart"] else .49
	if wall >= 0:
		offset = 1.08 if arrow else .73
	return stage.surface.world(b, offset) - dir * near_face


func strike(u, v):
	var dest = contact(u.pos, v.kind, v.pos, false)
	if not DETAIL.grow(350).has_point(stage.project(dest)):
		return
	projectiles.append(
		{
			finish = dest,
			elapsed = 0.,
			span = .064,
			heavy = u.kind == "Ram" or Rules.DATA[v.kind].has("radius")
		}
	)


func arrow_path(shot):
	var dir = Vector3(shot.aim.x - shot.from.x, 0, shot.aim.y - shot.from.y).normalized()
	var radius = Rules.DATA[shot.kind].get("radius", -1)
	var height = .68 if radius < 0 else (2.84 if radius > 0 else 1.85)
	var start = stage.surface.world(shot.from, height) + dir * (radius + .11 if radius >= 0 else .448)
	var end = contact(shot.from, shot.target_kind, shot.aim, true)
	return {start = start, finish = end, hump = clampf(start.distance_to(end) * .191, .164, 1.31)}


func arc(f, t):
	return f.start.lerp(f.finish, t) + U * (4. * t * (1. - t) * f.hump)


func shaft(shot, t):
	var f = arrow_path(shot)
	var p = arc(f, t)
	if not DETAIL.has_point(stage.project(p)):
		return
	var back = arc(f, maxf(0., t - .044))
	var axis = Basis(Quaternion(Vector3.BACK, (p - back).normalized())) if p != back else Basis.IDENTITY
	shafts.put(p, axis, Color.WHITE)
	for j in 5:
		var tail = arc(f, maxf(0., t - .052 * (j + 1)))
		glow.streak(p, tail, .042, Color(SPARK, .64 - j * .116))
		p = tail


func pin(shot):
	var p = contact(shot.from, shot.target_kind, shot.aim, true)
	if DETAIL.has_point(stage.project(p)):
		burst(p, Rules.DATA[shot.target_kind].has("radius"))


func trajectories(dt):
	for i in range(projectiles.size() - 1, -1, -1):
		var f = projectiles[i]
		f.elapsed += dt
		if f.elapsed >= f.span:
			burst(f.finish, f.heavy)
			projectiles.remove_at(i)


func fall(node, kind):
	var p = node.position
	if not DETAIL.grow(180).has_point(stage.project(p)):
		node.free()
		return
	if kind == "Castle" and node.mesh.has_meta("cuts"):
		breach = preload("res://art/breach.gd").new()
		add_child(breach)
		breach.split(node)
		node.free()
		return
	node.reparent(self)
	var wall = Rules.DATA[kind].get("radius", -1)
	var collapse = wall >= 0
	var h = node.mesh.get_aabb().size.y if collapse else .72
	if collapse:
		aftermath.strike(p + U * minf(h * .42, .93), true, true)
	var hand = -1. if rng.randf() < .5 else 1.
	var fall_pose = null if collapse else preload("res://art/casualty.gd").new(node, hand, self)
	remains.append(
		{
			node = node,
			p = p,
			age = 0.,
			span = 2.4 if collapse else 3.56,
			pose = fall_pose,
			height = h,
			wall = collapse,
			dir = hand,
			size = wall + .56
		}
	)
	var scale = 1. + .43 * wall
	for i in 24 + wall * 15 if collapse else 6:
		var at = p + drift(rng.randf() * scale) + U * rng.randf_range(.07, .4 * scale)
		var d = drift(rng.randf_range(.1, 1.42))
		emit(
			"puff",
			at,
			d * .6 + U * .31,
			rng.randf_range(.84, 2.06),
			scale * rng.randf_range(1.2, 2.35),
			Color(DUST, .71)
		)
		if collapse:
			emit(
				"chip",
				at,
				d * 1.57 + U * rng.randf_range(2.36, 5.74),
				1.26,
				rng.randf_range(.049, .185),
				Color("897463").lightened(rng.randf_range(-.11, .32)),
				9.81
			)


func settle(dt):
	for i in range(remains.size() - 1, -1, -1):
		var body = remains[i]
		body.age += dt
		var t = body.age / body.span
		var node = body.node
		if t >= 1.:
			node.free()
			remains.remove_at(i)
			continue
		if body.wall:
			var drop = smoothstep(.01, .71, t)
			node.position = body.p - U * drop * (body.height + .29)
			node.rotation.z = body.dir * (.21 * drop + .021 * sin(t * 51.))
			if t < .61 and rng.randf() < dt * 22.:
				var p = body.p + drift(rng.randf_range(.26, body.size))
				emit("puff", p, drift(.61) + U * rng.randf_range(.32, 1.32), 1.93, 2.2, Color(SMOKE, .55))
		else:
			body.pose.tumble(body.age, t)


# The simulation aims at a footprint. Draw the strike on the wall facing
# the battery, even if the target has since moved or been demolished.
func strike_point(shell):
	var r = Rules.DATA[shell.target_kind].get("radius", -1)
	if r < 0:
		return stage.surface.world(shell.aim, .24)
	var dir = shell.aim.direction_to(shell.from)
	var front = dir * (r + .39) / maxf(.707, maxf(absf(dir.x), absf(dir.y)))
	var pos = stage.surface.world(shell.aim, 1.88 if r == 2 else 1.37 if r == 0 else 1.08)
	return pos + Vector3(front.x, 0., front.y)


func rock_path(shell, t):
	var start = stage.surface.world(shell.from, 1.39)
	var end = strike_point(shell)
	var dir = start.direction_to(end)
	var apex = start.distance_to(end) * .34 + .64
	return (start + dir * .395).lerp(end, t) + U * (4. * t * (1. - t) * apex)


func volleys(field):
	for shot in field.game.arrows:
		var t = (field.game.tick - shot.start - 1 + field.blend) / shot.steps
		if t <= 0.:
			continue
		var pos = shot.from.lerp(shot.aim, t)
		if field.visible_cells.has(Vector2i(pos.round())):
			shaft(shot, t)
	for shell in field.game.missiles:
		var tick = field.game.tick - shell.start + field.blend
		var t = clampf((tick - .92) / (shell.steps - .92), 0., 1.)
		if t <= .0:
			continue
		var p = rock_path(shell, t)
		var cell = Vector2i(roundi(p.x), roundi(p.z))
		if shell.side != 0 and not field.visible_cells.has(cell):
			continue
		stones.put(p, Basis(Vector3(.61, .48, .19).normalized(), t * 15.), Color.WHITE)
		var shadow = stage.surface.world(Vector2(p.x, p.z), .061)
		mist.put(shadow, Basis(Vector3.RIGHT * .66, Vector3.FORWARD * .66, U), Color("1d151485"))
		for j in 8:
			var smoke = rock_path(shell, maxf(0., t - .014 * (j + 1)))
			mist.puff(smoke, .193 + j * .021, Color(DUST, .33 - j * .039), 1., t, j * .117)
		var fringe = rock_path(shell, maxf(.0, t - .094))
		glow.streak(p, fringe, .061, Color("ffcc7977"))


func impact(shell):
	var where = strike_point(shell)
	aftermath.strike(where, Rules.DATA[shell.target_kind].has("radius"))
	if not DETAIL.grow(260).has_point(stage.project(where)):
		return
	burst(where, true)
	for i in 16:
		var v = drift(rng.randf_range(.74, 1.93)) + U * rng.randf_range(.24, 1.5)
		emit("puff", where, v, .94, 1.29, Color(DUST, .84))


func draw_particles(dt):
	for i in range(particles.size() - 1, -1, -1):
		var a = particles[i]
		var t = a.age / a.span
		if t >= 1.:
			particles.remove_at(i)
			continue
		a.age += dt
		a.v.y -= a.g * dt
		a.at += a.v * dt
		var p = a.at
		var col = a.color
		match a.kind:
			"glint":
				glow.puff(p, a.size * (.42 + .84 * t), Color(col, 1. - t), 1.)
			"spark":
				glow.streak(p, p - a.v * .058, a.size, Color(col, 1. - t * t))
				glow.puff(p, a.size * 1.4, Color(col, .68 * (1. - t)))
			"puff":
				mist.puff(p, a.size * (.36 + t), Color(col, col.a * (1. - t)), 1., t, a.seed)
			"chip":
				var s = a.size
				var rot = Basis(Vector3(.3, a.seed, .7).normalized(), a.age * 13.2)
				shards.put(p, rot.scaled_local(Vector3(s, s * .77, s * 1.58)), col)


func update(field, dt):
	for batch in batches:
		batch.begin(stage.cam)
	if field:
		tracks.update(field)
		contacts.draw_actors(field)
		aftermath.update(field, dt, contacts)
		contacts.batch.end()
		if wake:
			wake.update(field, dt)
		if leaffall:
			leaffall.update(field)
		if gulls:
			gulls.update(field)
		atmosphere.draw(field, dt)
		volleys(field)
	if breach:
		breach.advance(dt, self)
	draw_particles(dt)
	trajectories(dt)
	settle(dt)
	for batch in batches:
		batch.end()
