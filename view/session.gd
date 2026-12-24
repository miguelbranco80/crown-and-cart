extends RefCounted
## View state belongs to the player, not the rules. Saves from the simulation
## alone can also be resumed, using default controls and a fresh camera.
const Archive = preload("res://engine/archive.gd")
const Land = preload("res://engine/land.gd")
const SETTINGS = "user://preferences.cfg"
var slot = Archive.SLOT
var preferences = SETTINGS
var stored = null


func read_options(app):
	stored = Archive.read(slot)
	if DisplayServer.get_name() == "headless" or not FileAccess.file_exists(preferences):
		return
	var config = ConfigFile.new()
	if config.load(preferences) != OK:
		return
	var quality = config.get_value("graphics", "quality", app.quality)
	if quality is int and quality in [0, 1, 2]:
		app.quality = quality
	var lighting = config.get_value("graphics", "lighting", 0)
	if lighting is int and lighting in [0, 1, 2]:
		app.stage.sky.mode = lighting
	var weather = config.get_value("graphics", "weather", 0)
	if weather is int and weather in [0, 1, 2]:
		app.stage.climate.mode = weather
	app.sound.music = config.get_value("audio", "music", true) == true
	app.sound.enabled = config.get_value("audio", "effects", true) == true


func write_options(app):
	if DisplayServer.get_name() == "headless":
		return
	var config = ConfigFile.new()
	config.set_value("graphics", "quality", app.quality)
	config.set_value("graphics", "lighting", app.stage.sky.mode)
	config.set_value("graphics", "weather", app.stage.climate.mode)
	config.set_value("audio", "music", app.sound.music)
	config.set_value("audio", "effects", app.sound.enabled)
	config.save(preferences)


func save(app):
	if app.game.winner >= 0:
		return false
	var data = Archive.snapshot(app.game, app.lord)
	data.view = {
		camera = app.camera,
		zoom = app.zoom,
		yaw = app.stage.yaw,
		pitch = app.stage.pitch,
		explored = app.field.explored.keys(),
		selected = app.selected.duplicate(),
		groups = app.groups.duplicate(true),
		speed = app.speed,
		tab = app.tab,
		formation = app.formation
	}
	if not Archive.write(data, slot):
		return false
	stored = data
	return true


func restore(app, save_data):
	var opts = save_data.get("view", {})
	if not opts is Dictionary:
		return
	var camera = opts.get("camera")
	if camera is Vector2 and camera.is_finite():
		app.camera = camera
	if Archive.number(opts.get("zoom")):
		app.zoom = clampf(opts.zoom, .55, 2.42)
	if Archive.number(opts.get("yaw")):
		app.stage.yaw = wrapf(opts.yaw, -PI, PI)
	if Archive.number(opts.get("pitch")):
		app.stage.pitch = clampf(opts.pitch, .49, 1.1)
	if opts.get("formation") is int and opts.formation in [0, 1, 2]:
		app.formation = opts.formation
	if opts.get("speed") in [1., 1.5, 2.]:
		app.speed = opts.speed
	if opts.get("tab") in ["Build", "Train"]:
		app.tab = opts.tab
	if opts.get("explored") is Array:
		for tile in opts.explored:
			if Archive.cell(tile):
				app.field.explored[tile] = true
	if opts.get("selected") is Array:
		app.selected = ours(app.game, opts.selected)
	if opts.get("groups") is Dictionary:
		for num in opts.groups:
			if num is int and num >= KEY_0 and num <= KEY_9 and opts.groups[num] is Array:
				app.groups[num] = ours(app.game, opts.groups[num])
	app.align_camera()


func ours(g, ids):
	var result = []
	for id in ids:
		if id is int and g.actors.has(id) and g.actors[id].side == 0 and id not in result:
			result.append(id)
	return result


func caption():
	if not stored:
		return ""
	return "%s   •   %02d:%02d" % [Land.TITLES[stored.map], stored.tick / 600, (stored.tick / 10) % 60]
