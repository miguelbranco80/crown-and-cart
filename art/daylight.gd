extends Node3D
## All times in seconds of unpaused game time. The sun dips, the sky
## cools and pools of lantern light reveal the roads and castle gates.
const MODES = ["Cycle", "Day", "Dusk"]
const RULES = preload("res://engine/rules.gd").DATA
const U = Vector3.UP
const FIREFLY = Color("ffde76")
var sun: DirectionalLight3D
var ambient: Environment
var base: Color
var energy: float
var sky: Color
var angle: float
var dusk = 0.
var evening = 0.
var mode = 0
var lamps = []
var crossings = []


func begin(stage):
	sun = stage.sun
	ambient = stage.cam.environment
	base = sun.light_color
	energy = sun.light_energy
	sky = ambient.ambient_light_color
	angle = sun.rotation_degrees.x
	crossings.clear()
	if stage.surface.land.index == 0:
		var deck = preload("res://art/crossings.gd").new()
		for z in [6.5, 19.5, 32.5]:
			for i in [-1., 1.]:
				for d in [-1., 1.]:
					var p = deck.deck(i * 2.802, z + d * (1.925 if z == 19.5 else .925))
					crossings.append(p + U * .757)
	if lamps.is_empty():
		for i in 10:
			var lamp = OmniLight3D.new()
			lamp.light_color = Color("ff9c47")
			lamp.light_specular = .36
			lamp.light_bake_mode = Light3D.BAKE_DISABLED
			lamp.shadow_enabled = false
			lamp.omni_attenuation = 1.24
			lamp.hide()
			add_child(lamp)
			lamps.append(lamp)
	for lamp in lamps:
		lamp.hide()
	advance(0.)


func advance(t):
	var hour = fposmod(t, 300.)
	var wave = 0.5 - 0.5 * cos(TAU * hour / 300.)
	var twilight = smoothstep(.45, .78, wave)
	var night = smoothstep(.685, .97, wave)
	if mode == 1:
		twilight = 0.
		night = 0.
		wave = 0.
	elif mode == 2:
		twilight = 1.
		night = 1.
		wave = 1.
	dusk = night
	evening = twilight
	var sunset = base.lerp(Color("ffab6c"), twilight)
	sun.light_color = sunset.lerp(Color("91b5f5"), night)
	sun.light_energy = lerpf(energy, energy * .86, twilight) - night * .215
	var low = lerpf(angle, -23., twilight)
	sun.rotation_degrees = Vector3(lerpf(low, -34., night), -58. + wave * 83., 0.)
	ambient.ambient_light_color = sky.lerp(Color("ceb9ec"), twilight).lerp(Color("809be1"), night)
	ambient.ambient_light_energy = lerpf(.52, .385, night)


func lights(field, fx):
	var stage = fx.stage
	var candidates = []
	if evening > .01:
		var camera = stage.aim
		for u in field.game.actors.values():
			if not RULES[u.kind].has("radius") or u.left > 0:
				continue
			if not field.visible_cells.has(Vector2i(u.pos.round())):
				continue
			var p = stage.surface.world(u.pos)
			if not stage.on_stage(p, 4.):
				continue
			var hp = u.hp / RULES[u.kind].hp
			var at = p + U * .85 + Vector3.BACK * 1.35
			var radius = 2.5
			var scale = .92
			if u.kind == "Castle":
				at = p + Vector3(0, 1.1, 2.83)
				radius = 4.1
				scale = 1.77
			elif u.kind == "Tower":
				at = p + Vector3(0, 1.53, .62)
			elif u.kind == "Works":
				at = p + Vector3(.715, .87, 1.15)
			elif u.kind == "Farm":
				at = p + Vector3(-.44, .85, .56)
			if hp < .49:
				scale *= 1.6
				radius += .92
			var priority = camera.distance_squared_to(u.pos) / scale
			candidates.append([priority, at, radius, scale])
			fx.glow.puff(at + U * .07, 1.22, Color("ff91333d", .26 * evening))
		for p in crossings:
			var tile = Vector2(p.x, p.z)
			if not field.visible_cells.has(Vector2i(tile.round())) or not stage.on_stage(p, 2.):
				continue
			var brightness = .63 + .24 * sin(field.clock * 6. + p.x * 4.)
			fx.glow.puff(p, .92, Color(Color("ffb540"), brightness * evening))
			candidates.append([camera.distance_squared_to(tile), p + U * .094, 2.4, 1.17])
		candidates.sort_custom(func(a, b): return a[0] < b[0])
	var count = mini(candidates.size(), [0, 4, 10][stage.quality])
	for i in lamps.size():
		var lamp = lamps[i]
		lamp.visible = i < count
		if i >= count:
			continue
		var e = candidates[i]
		lamp.position = e[1]
		lamp.omni_range = e[2]
		var flicker = (
			.94
			+ .049 * sin(field.clock * 6.7 + lamp.position.x)
			+ .031 * sin(field.clock * 10.8 + lamp.position.z)
		)
		lamp.light_energy = e[3] * evening * flicker
