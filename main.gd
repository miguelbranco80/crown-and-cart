extends Node2D
const Land = preload("res://engine/land.gd")
const Interface = preload("res://view/interface.gd")
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")
const Field = preload("res://view/field.gd")
const Pointer = preload("res://view/pointer.gd")
const Stage = preload("res://art/stage.gd")
const Surface = preload("res://art/surface.gd")
const VIEW = Rect2(0, 50, 1000, 630)
const MAP = Rect2(1020, 66, 240, 160)
var state = "menu"
var map_id = 0
var level = 1
var preview = Land.new(0)
var hud = Interface.new()
var settings = false
var session = preload("res://view/session.gd").new()
var confirm = ""
var save_feedback = ""
var finale = 0.0
var ruins = Vector2.ZERO
var cover = preload("res://art/cover.gd").new()
var finish = ColorRect.new()
var glaze = ShaderMaterial.new()
var stage = Stage.new()
var surfaces = {}
var field = Field.new()
var pointer = Pointer.new()
var game
var lord
var accumulator = 0.0
var speed = 1.0
var zoom = 1.0
var camera = Vector2.ZERO
var selected = []
var groups = {}
var last_group = -1
var called_at = 0
var distress = null
var hover = 0
var ore = null
var placing = ""
var marching = false
var formation = 0
var deployment = null
var drag = null
var map_drag = false
var notice = ""
var notice_time = 0.0
var help = false
var tab = "Build"
var sound = preload("res://view/sound.gd").new()
var last_alarm = -100
var photo = false
var frozen = false
var loading_text = ""
var arriving = false
const QUALITY = ["Light", "Balanced", "High"]
var light_menu = OS.has_feature("web") or "--poster" in OS.get_cmdline_user_args()
var quality = 0 if OS.has_feature("web") else 2


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		action("quit")
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "battle":
		state = "pause"
		hud.buttons.clear()
		photo_mode(false)
		map_drag = false
		drag = null


func _exit_tree():
	pointer.clear()


func _ready():
	get_tree().auto_accept_quit = false
	add_child(sound)
	session.read_options(self)
	add_child(stage)
	stage.hide()
	add_child(cover)
	if not light_menu:
		cover.create(stage)
	finish.size = Vector2(1280, 720)
	finish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glaze.shader = preload("res://art/finish.gdshader")
	finish.material = glaze
	add_child(finish)
	add_child(field)
	field.stage = stage
	field.hide()
	field.ui = self
	hud.ui = self
	add_child(hud)
	set_quality(quality)


func set_quality(value):
	quality = value
	stage.quality = quality
	if stage.mats.has("water"):
		stage.mats.water.set_shader_parameter("reflections", quality > 0)
	glaze.set_shader_parameter("bloom", quality == 2)
	finish.visible = not light_menu if state == "menu" else quality > 0
	var viewport = get_viewport()
	viewport.msaa_3d = Viewport.MSAA_2X if quality == 2 else Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale = [.82, 1., 1.][quality]
	stage.sun.shadow_enabled = true
	stage.sun.light_angular_distance = 0.0 if quality == 0 else .85
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][quality], quality < 2)


func photo_mode(enabled):
	stage.perspective(false)
	if photo and not enabled:
		zoom = minf(zoom, 2.42)
	hud.buttons.clear()
	deployment = null
	photo = enabled
	frozen = false
	drag = null
	map_drag = false
	placing = ""
	marching = false
	hud.visible = not enabled
	field.visible = not enabled and state != "menu"
	stage.center = Vector2(640, 360) if enabled else Vector2(500, 365)
	align_camera()


# Draw before the synchronous mesh build. On single-threaded WebGL this
# keeps the selected map and a useful tip on screen throughout startup.
func prepare(saved = null):
	if saved:
		map_id = saved.map
		level = saved.level
		preview = Land.new(map_id)
	save_feedback = ""
	if DisplayServer.get_name() == "headless" or not is_processing():
		start(saved)
		return
	state = "loading"
	loading_text = "Preparing the battlefield"
	hud.buttons.clear()
	hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	if not surfaces.has(map_id):
		surfaces[map_id] = Surface.new(Land.new(map_id))
		surfaces[map_id].terrain_tiles()
		loading_text = "Raising the castles"
		hud.queue_redraw()
		await RenderingServer.frame_post_draw
	start(saved)
	arriving = true
	field.queue_redraw()
	hud.queue_redraw()


func start(saved = null):
	state = "battle"
	finale = 0.
	sound.urgency = 0.
	photo_mode(false)
	if saved:
		var match_state = session.Archive.world(saved)
		game = match_state[0]
		lord = match_state[1]
	else:
		game = Battle.new(map_id)
		lord = Lord.new(level)
	if not surfaces.has(map_id):
		surfaces[map_id] = Surface.new(game.land)
	field.clock = 0.
	field.blend = 0.
	arriving = false
	field.game = game
	field.previous.clear()
	field.effects.clear()
	field.explored.clear()
	cover.hide()
	stage.show()
	stage.cam.current = true
	glaze.set_shader_parameter("cover", false)
	finish.visible = quality > 0
	field.show()
	stage.yaw = deg_to_rad(29)
	stage.pitch = deg_to_rad(39)
	zoom = 1.0
	center_base()
	selected = [game.castles[0].id]
	formation = 0
	groups.clear()
	last_group = -1
	distress = null
	drag = null
	map_drag = false
	marching = false
	placing = ""
	hover = 0
	ore = null
	speed = 1.0
	accumulator = 0
	last_alarm = -100
	tab = "Build"
	if saved:
		session.restore(self, saved)
		field.clock = game.tick * Battle.DT
		say("Skirmish restored    •    " + session.caption())
	else:
		say("Your cart is collecting gold. Place a Hall to train troops.", 7)
	field.sight()
	stage.start(surfaces[map_id], field.fog)
	align_camera()
	field.animate(0.)


func center_base():
	camera = game.castles[0].pos + Vector2(1.13, -1.27)
	align_camera()


func align_camera():
	camera = camera.clamp(Vector2.ZERO, Vector2(Land.SIZE) - Vector2.ONE)
	stage.focus(camera, zoom)


func over_field():
	return not photo and VIEW.has_point(get_global_mouse_position())


func cursor_cell():
	return Vector2i(stage.pick_ground(get_global_mouse_position()).round())


func say(value, duration = 3.0):
	notice = value
	notice_time = duration


func selection():
	var result = []
	for id in selected:
		if game.actors.has(id):
			result.append(game.actors[id])
	return result


func warn(u, message):
	if u.side != 0 or game.tick - last_alarm <= 60:
		return
	last_alarm = game.tick
	distress = u.pos
	sound.play("alarm", -11.)
	say(message + "    •    V to view", 4.)


func tick_game():
	field.previous.clear()
	for u in game.actors.values():
		field.previous[u.id] = u.pos
	lord.think(game)
	game.step()
	if game.tick % 3 == 0:
		field.sight()
	for e in game.events:
		if e[0] == "pin":
			var shot = e[1]
			var victim = e[2]
			if field.visible_cells.has(Vector2i(shot.aim.round())):
				stage.effects.pin(shot)
			if victim and (victim.kind == "Cart" or game.DATA[victim.kind].has("radius")):
				warn(victim, "Your " + victim.kind + " is under attack!")
			continue
		if e[0] == "impact":
			var aim = e[1].aim
			if field.visible_cells.has(Vector2i(aim.round())):
				stage.effects.impact(e[1])
				if VIEW.has_point(stage.project(stage.surface.world(aim))):
					sound.play("ram", -10., .76)
			continue
		var u = e[1]
		var p = u.pos
		if e[0] == "loose":
			if (
				field.visible_cells.has(Vector2i(p.round()))
				and VIEW.has_point(stage.project(stage.surface.world(p)))
			):
				sound.engage()
				sound.play("arrow", -14., .886 + .037 * (u.id % 7))
			continue
		if e[0] == "launch":
			if field.known(u) and VIEW.has_point(stage.project(stage.surface.world(p))):
				sound.play("build", -12., .57)
				sound.engage()
			continue
		if e[0] == "bombard":
			if game.DATA[u.kind].has("radius") or u.kind == "Cart":
				warn(u, "Stone throwers are shelling your " + u.kind + "!")
			continue
		if e[0] == "strike":
			var heard = (
				field.visible_cells.has(Vector2i(p.round()))
				or field.visible_cells.has(Vector2i(e[2].pos.round()))
			)
			if heard and VIEW.has_point(stage.project(stage.surface.world(p))):
				sound.engage()
				var key = "ram" if u.kind == "Ram" else "clash"
				sound.play(key, -11. if key == "ram" else -14., .886 + .037 * (u.id % 7))
			if field.known(u) or field.known(e[2]):
				stage.effects.strike(u, e[2])
			if e[2].kind == "Cart" or game.DATA[e[2].kind].has("radius"):
				warn(e[2], "Your " + e[2].kind + " is under attack!")
		elif e[0] == "lost":
			if u.kind == "Castle":
				focus_fall(u)
			selected.erase(u.id)
			if deployment != null and deployment.layout.slots.has(u.id):
				deployment.layout.slots.erase(u.id)
				if deployment.layout.slots.is_empty():
					deployment = null
			if field.known(u):
				stage.company.retire(u)
				if VIEW.has_point(stage.project(stage.surface.world(p))):
					sound.play("collapse" if game.DATA[u.kind].has("radius") else "fall", -11.)
		elif e[0] == "gold":
			if field.known(u) and stage.company.actors.has(u.id):
				stage.effects.atmosphere.unload(stage.company.actors[u.id], e[2])
			if u.side == 0:
				field.add_effect("gold", p, e[3])
				sound.play("coin", -17)
		elif u.side == 0:
			if e[0] == "ready":
				if u.kind == "Rider":
					sound.play("horse", -14.)
				else:
					sound.play("build" if game.DATA[u.kind].has("radius") else "click", -14., .74)
				say(u.kind + " ready", 1.5)
	if game.winner >= 0:
		hud.buttons.clear()
		state = "over"
		if finale <= 0.:
			photo_mode(false)
		else:
			# Retire the last actor and align the survivors before effects run.
			field.blend = 1.
			field.animate(0.)
		sound.urgency = 0.
		sound.play("alarm", -6., 1.22 if game.winner == 0 else .74)
		drag = null


func focus_fall(castle):
	finale = 2.66
	hud.buttons.clear()
	photo_mode(true)
	# Show the breached gate whether the player is fighting or at home.
	ruins = castle.pos
	camera = ruins - stage.down * 1.57
	zoom = 1.23
	stage.pitch = .59
	align_camera()
	var keep = stage.company.actors.get(castle.id)
	if keep:
		keep.visible = true


func watch_fall(dt):
	finale = maxf(.0, finale - dt)
	var t = 1. - finale / 2.66
	var eased = smoothstep(0., 1., t)
	stage.yaw += dt * .116
	stage.pitch = .59 + .187 * eased
	zoom = 1.23 - .192 * eased
	camera = ruins - stage.down * lerpf(1.57, .32, eased)
	align_camera()
	field.clock += dt
	stage.time(field.clock)
	stage.effects.update(null, dt)
	if finale <= 0.:
		hud.show()
		hud.queue_redraw()
		photo = false
		field.hide()


func _process(delta):
	if state != "battle" or help or photo:
		pointer.apply(Pointer.POINT)
	sound.paused = state == "pause" or help or frozen or settings
	if state == "menu" and not light_menu:
		cover.advance(delta)
	hud.clock += delta
	hud.queue_redraw()
	if state == "over":
		if finale > 0.:
			watch_fall(minf(delta, .19))
		return
	if state != "battle" or help:
		return
	if arriving:
		# Discard time spent loading. Neither army should get a free turn.
		arriving = false
		return
	var step = 0. if frozen else minf(delta, .25) * speed
	notice_time -= delta
	accumulator += step
	while accumulator >= Battle.DT and state == "battle":
		accumulator -= Battle.DT
		tick_game()
	if state == "over":
		return
	field.blend = accumulator / Battle.DT
	var pan = Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	pan += Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	if Input.is_key_pressed(KEY_Z):
		stage.yaw -= delta * 1.42
	if Input.is_key_pressed(KEY_C):
		stage.yaw += delta * 1.42
	var tilt = int(Input.is_key_pressed(KEY_PAGEUP)) - int(Input.is_key_pressed(KEY_PAGEDOWN))
	if tilt:
		stage.pitch = clampf(stage.pitch + delta * tilt * .71, .065 if stage.lens else .49, 1.1)
	camera += stage.plane_delta(pan.limit_length() * delta * 725)
	align_camera()
	var unit = field.pick(get_global_mouse_position()) if over_field() else null
	hover = unit.id if unit else 0
	ore = field.pick_mine(get_global_mouse_position()) if over_field() and placing == "" else null
	pointer.apply(pointer.which(self, get_global_mouse_position()))
	field.animate(step)
	field.queue_redraw()


func action(key, batch = false):
	# Hit regions are rebuilt when the new screen is drawn. Invalidate the old
	# regions now so two mouse events in one frame cannot click through a menu.
	if key.begins_with("shape"):
		formation = int(key[-1])
		if deployment != null:
			face_troops(deployment.cursor)
		else:
			say(
				(
					Battle.Formation.NAMES[formation]
					+ "    •    Hold the right mouse button and drag to set facing"
				),
				3.5
			)
		return
	deployment = null
	if key in ["settings", "pause", "help", "photo", "Build", "Train", "start", "load", "accept"]:
		hud.buttons.clear()
		map_drag = false
		drag = null
	sound.play("click")
	if key == "save":
		save_feedback = "Skirmish saved" if session.save(self) else "Save failed. Check disk space."
		say(save_feedback)
	elif key in ["load", "menu", "start"] and state == "pause" and game.tick > 0:
		confirm = key
		hud.buttons.clear()
	elif key == "dismiss":
		confirm = ""
		hud.buttons.clear()
	elif key == "accept":
		var command = confirm
		confirm = ""
		state = "leaving"
		action(command)
	elif key == "load" and session.stored:
		prepare(session.stored)
	elif key == "settings":
		settings = not settings
	elif key.begins_with("weather"):
		stage.climate.mode = int(key[-1])
		if game and state not in ["menu", "loading"]:
			field.animate(.0)
		say("Weather    •    " + stage.climate.KINDS[stage.climate.mode])
	elif key.begins_with("sky"):
		stage.sky.mode = int(key[-1])
		if game and state not in ["menu", "loading"]:
			field.animate(0.)
		say("Lighting    •    " + stage.sky.MODES[stage.sky.mode])
	elif key.begins_with("quality") and key != "quality":
		set_quality(int(key[-1]))
	elif key == "quality":
		set_quality((quality + 1) % QUALITY.size())
		say("Graphics  ·  " + QUALITY[quality])
	elif key == "photo":
		state = "battle"
		photo_mode(true)
	elif key == "music":
		sound.music = not sound.music
	elif key == "sound":
		sound.enabled = not sound.enabled
		if not sound.enabled:
			sound.stop_effects()
	elif key.begins_with("map"):
		map_id = int(key[-1])
		preview = Land.new(map_id)
	elif key.begins_with("level"):
		level = int(key[-1])
	elif key == "quit":
		set_process_input(false)
		set_process(false)
		sound.enabled = false
		sound.silence()
		# Let the audio thread finish releasing the active samples.
		await get_tree().create_timer(0.15).timeout
		get_tree().quit()
	elif key == "help":
		help = not help
		drag = null
	elif key == "start":
		prepare()
	elif key == "menu":
		state = "menu"
		sound.environment(null)
		hud.buttons.clear()
		sound.urgency = 0.
		field.hide()
		stage.hide()
		cover.show()
		if not light_menu:
			cover.camera.current = true
		glaze.set_shader_parameter("cover", true)
		finish.visible = not light_menu
	elif key == "pause":
		save_feedback = ""
		state = "pause" if state == "battle" else "battle"
		drag = null
	elif key == "speed":
		speed = 1.5 if speed == 1 else 2.0 if speed == 1.5 else 1.0
	elif key in ["Build", "Train"]:
		tab = key
		placing = ""
	elif key in Battle.Rules.BUILDINGS:
		var error = game.requirement(0, key)
		if error == "":
			placing = key
			marching = false
		else:
			say(error)
	elif key in Battle.Rules.UNITS:
		var count = 0
		var error = ""
		for i in 5 if batch else 1:
			error = game.train(0, key, selected.front() if selected else 0)
			if error != "":
				break
			count += 1
		say("%d %s queued" % [count, key] if count else error)
	elif key == "sell" and selection():
		if game.sell(selection()[0]):
			selected.clear()
			say("Structure removed. Gold returned.")
	elif key == "repair" and selection():
		game.repair(selection()[0])
	elif key == "cancel" and selection():
		game.cancel(selection()[0])
	elif key == "march":
		placing = ""
		marching = selection().any(func(u): return u.kind in Battle.Rules.FIGHTERS)
		if not marching:
			say("Select fighters to attack-move")
	elif key == "hold":
		marching = false
		game.order(selection(), "hold")
		say("Holding position")
	elif key == "harvest":
		game.order(selection(), "harvest")
	elif key == "home":
		center_base()
	elif key.begins_with("filter_"):
		var kind = key.trim_prefix("filter_")
		var narrowed = selection().filter(func(u): return (u.kind == kind) != batch)
		if not narrowed.is_empty():
			selected = narrowed.map(func(u): return u.id)
			placing = ""
			marching = false
	elif key == "army":
		placing = ""
		marching = false
		selected.clear()
		for u in game.actors.values():
			if u.side == 0 and u.kind in Battle.Rules.FIGHTERS:
				selected.append(u.id)
	if (
		key.begins_with("quality")
		or key.begins_with("sky")
		or key.begins_with("weather")
		or key in ["sound", "music"]
	):
		session.write_options(self)


func key_input(e):
	if deployment != null:
		if e.keycode == KEY_ESCAPE:
			deployment = null
			return
		if e.keycode not in [KEY_T, KEY_SHIFT, KEY_CTRL, KEY_ALT]:
			deployment = null
	if confirm != "":
		if e.keycode == KEY_ESCAPE:
			action("dismiss")
		elif e.keycode == KEY_ENTER:
			action("accept")
		return
	if e.keycode == KEY_F11 and not OS.has_feature("web"):
		var full = get_window().mode == Window.MODE_FULLSCREEN
		get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
		return
	if settings:
		if e.keycode in [KEY_ESCAPE, KEY_ENTER]:
			action("settings")
		elif e.keycode == KEY_F3:
			action("quality")
		return
	if help:
		if e.keycode in [KEY_ESCAPE, KEY_F1, KEY_ENTER]:
			action("help")
		return
	if not photo and not OS.has_feature("web") and e.keycode == KEY_F5 and state in ["battle", "pause"]:
		action("save")
	elif not photo and not OS.has_feature("web") and e.keycode == KEY_F9 and session.stored:
		if state == "battle":
			action("pause")
		action("load")
	elif e.keycode == KEY_F3:
		action("quality")
	elif e.keycode == KEY_L and state == "battle":
		action("sky" + str((stage.sky.mode + 1) % 3))
	elif state == "pause" and e.keycode == KEY_F2:
		action("photo")
	elif state == "battle" and e.keycode == KEY_F2:
		photo_mode(not photo)
	elif photo and e.keycode == KEY_P:
		stage.perspective(stage.lens == null)
		align_camera()
		field.animate(0.)
	elif photo and e.keycode in [KEY_ESCAPE, KEY_SPACE]:
		if e.keycode == KEY_SPACE:
			frozen = not frozen
		else:
			photo_mode(false)
	elif photo and e.keycode not in [KEY_R, KEY_HOME, KEY_H]:
		return
	elif e.keycode == KEY_F1:
		action("help")
	elif state == "menu" and e.keycode == KEY_ENTER:
		action("start")
	elif state == "pause" and e.keycode in [KEY_ESCAPE, KEY_SPACE]:
		action("pause")
	elif state == "battle":
		match e.keycode:
			KEY_ESCAPE:
				if placing != "" or marching:
					placing = ""
					marching = false
				else:
					action("pause")
			KEY_R:
				stage.perspective(false)
				stage.yaw = deg_to_rad(29)
				stage.pitch = deg_to_rad(39)
				zoom = 1.
			KEY_SPACE:
				action("pause")
			KEY_H, KEY_HOME:
				action("home")
			KEY_V:
				if distress != null:
					camera = distress
					align_camera()
				else:
					say("No attack reported yet", 1.52)
			KEY_T:
				action("shape" + str((formation + 1) % Battle.Formation.NAMES.size()))
			KEY_Q:
				action("march")
			KEY_X:
				action("hold")
			KEY_F:
				action("army")
			KEY_TAB:
				action("Build" if tab == "Train" else "Train")
			_:
				if e.keycode >= KEY_0 and e.keycode <= KEY_9:
					if e.ctrl_pressed:
						groups[e.keycode] = selected.duplicate()
						say("Group %d assigned" % (e.keycode - KEY_0))
					elif groups.has(e.keycode):
						selected = groups[e.keycode].filter(func(id): return game.actors.has(id))
						var now = Time.get_ticks_msec()
						if last_group == e.keycode and now - called_at < 475 and not selected.is_empty():
							var middle = Vector2.ZERO
							for u in selection():
								middle += u.pos
							camera = middle / selected.size()
							align_camera()
						last_group = e.keycode
						called_at = now


func select_at(e):
	var area = Rect2(drag, e.position - drag).abs()
	drag = null
	if not e.shift_pressed:
		selected.clear()
	if area.size.length() > 6:
		if selection() and game.DATA[selection()[0].kind].has("radius"):
			selected.clear()
		for u in game.actors.values():
			if (
				u.side == 0
				and u.kind in game.Rules.UNITS
				and area.has_point(field.screen_pos(u))
				and u.id not in selected
			):
				selected.append(u.id)
	else:
		var u = field.pick(e.position)
		if u and u.side == 0:
			if e.double_click and u.kind in Battle.Rules.UNITS:
				selected = selected.filter(
					func(id): return game.actors.has(id) and game.actors[id].kind in Battle.Rules.UNITS
				)
				for other in game.find(0, u.kind):
					if VIEW.has_point(field.screen_pos(other)) and not selected.has(other.id):
						selected.append(other.id)
				return
			if (
				game.DATA[u.kind].has("radius")
				or (selection() and game.DATA[selection()[0].kind].has("radius"))
			):
				selected.clear()
			if u.id in selected:
				selected.erase(u.id)
			else:
				selected.append(u.id)
			if game.DATA[u.kind].has("radius"):
				tab = "Train" if u.kind in ["Hall", "Stable", "Works"] else "Build"


# Right-drag only defers group movement. Minimap orders, rally points,
# explicit attacks, and dispatching carts still act on the initial press.
func begin_deployment(pos, e):
	if selected.size() < 2 or field.pick_mine(e.position) != null:
		return false
	var target = field.pick(e.position)
	if target and target.side == 1:
		return false
	deployment = {pos = pos, anchor = e.position, append = e.shift_pressed}
	face_troops(e.position)
	return deployment != null


func face_troops(cursor):
	deployment.cursor = cursor
	var delta = cursor - deployment.anchor
	var facing = stage.plane_delta(delta) if delta.length() > 14 else Vector2.ZERO
	var tile = Vector2i(deployment.pos.round())
	var plan = game.arrangement(selection(), "move", tile, formation, facing, deployment.append)
	if plan.is_empty():
		deployment = null
	else:
		deployment.layout = plan


func issue(pos, screen = null, via_map = false, append = false, layout = {}):
	var units = selection()
	if units.is_empty():
		say("Select your troops first")
		return
	pos = pos.clamp(Vector2.ZERO, Vector2(Land.SIZE) - Vector2.ONE)
	if screen == null:
		screen = stage.project(stage.surface.world(pos))
	var p = Vector2i(pos.round())
	var unit = field.pick_map(pos) if via_map else field.pick(screen)
	var mine = p if via_map else field.pick_mine(screen)
	var mode = "move"
	var target = 0
	var mark = pos
	if not layout.is_empty():
		mark = Vector2(layout.center)
	elif marching:
		mode = "march"
	elif unit and unit.side == 1:
		mode = "attack"
		target = unit.id
		mark = unit.pos
	elif mine != null and game.land.mines.get(mine, 0) > 0:
		mode = "harvest"
		p = mine
		mark = Vector2(p)
	elif unit and unit.kind == "Cart" and units.size() == 1 and units.front().id == unit.id:
		mode = "harvest"
		p = null
	if mode == "attack" and units.all(func(u): return u.kind == "Cart"):
		say("Carts cannot fight    •    Right-click open ground to move")
		return
	if layout.is_empty() and mode in ["move", "march"]:
		layout = game.arrangement(units, mode, p, formation, Vector2.ZERO, append)
	var accepted = game.order(units, mode, p, target, append, layout)
	if not accepted:
		say("Route full    •    Up to %d queued orders" % Battle.MAX_ORDERS)
	elif append and units.any(func(u): return not u.orders.is_empty()):
		say("Order queued    •    Shift + right-click for another waypoint", 1.58)
	elif units.size() == 1:
		var u = units.front()
		if u.kind == "Castle":
			say(
				(
					"Carts will head to this mine"
					if u.rally != null
					else "New carts will find the nearest mine"
				),
				2.
			)
		elif u.kind in ["Hall", "Works", "Stable"]:
			say("Rally point set", 1.44)
		elif mode == "harvest" and u.kind == "Cart":
			say("Cart assigned", 1.35)
		elif u.kind == "Onager" and mode == "attack" and game.distance(u, unit) < game.DATA.Onager.minimum:
			say("Too close for the onager    •    Back up beyond the red ring")
	sound.play("click", -17, .65)
	var effect = mode
	if game.DATA[units.front().kind].has("radius"):
		effect = "order"
	elif mode == "harvest" and not units.any(func(u): return u.kind == "Cart"):
		effect = "march"
	field.add_effect("order" if effect == "move" else effect, mark)
	marching = false


func map_pos(pos):
	return (pos - MAP.position) / 4.0 - Vector2.ONE / 2


func _input(e):
	if state == "loading":
		return
	if finale > 0.:
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
			finale = .001
		return
	if e is InputEventKey and e.pressed and not e.echo:
		key_input(e)
		return
	if e is InputEventMouseMotion and state == "battle" and not help:
		if deployment != null:
			face_troops(e.position)
		elif map_drag:
			camera = map_pos(e.position)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE and e.alt_pressed:
			stage.yaw -= e.relative.x * .008
			stage.pitch = clampf(stage.pitch + e.relative.y * .005, .065 if stage.lens else .49, 1.1)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			camera -= stage.plane_delta(e.relative)
		return
	if not e is InputEventMouseButton:
		return
	if deployment != null:
		if e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			deployment = null
		elif e.button_index == MOUSE_BUTTON_RIGHT and not e.pressed:
			var order = deployment
			deployment = null
			issue(order.pos, order.anchor, false, order.append, order.layout)
		return
	if (
		not photo
		and e.button_index == MOUSE_BUTTON_LEFT
		and e.pressed
		and e.double_click
		and VIEW.has_point(e.position)
		and state == "battle"
		and not help
		and placing == ""
		and not marching
	):
		drag = e.position
		select_at(e)
		return
	if photo and e.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		return
	if e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed:
			map_drag = false
			if drag != null and state == "battle" and not help:
				select_at(e)
			return
		for b in hud.buttons:
			if b[0].has_point(e.position):
				action(b[1], e.shift_pressed)
				return
	if not e.pressed or state != "battle" or help:
		return
	if e.button_index == MOUSE_BUTTON_RIGHT and (placing != "" or marching):
		placing = ""
		marching = false
		return
	if not photo and MAP.has_point(e.position):
		if e.button_index == MOUSE_BUTTON_LEFT and marching:
			issue(map_pos(e.position), null, true, e.shift_pressed)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			camera = map_pos(e.position)
			map_drag = true
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			issue(map_pos(e.position), null, true, e.shift_pressed)
		return
	if not photo and not VIEW.has_point(e.position):
		return
	var pos = Vector2.ZERO if stage.lens else stage.pick_ground(e.position)
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			zoom = clampf(
				zoom * (1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.12),
				0.55,
				3.65 if photo else 2.42
			)
			stage.focus(camera, zoom)
			if not stage.lens:
				camera += pos - stage.pick_ground(e.position)
			align_camera()
		MOUSE_BUTTON_RIGHT:
			if not begin_deployment(pos, e):
				issue(pos, e.position, false, e.shift_pressed)
		MOUSE_BUTTON_LEFT:
			if placing != "":
				var p = Vector2i(pos.round())
				var error = game.build(0, placing, p)
				if error == "":
					sound.play("build")
					selected = [game.serial]
					if not e.shift_pressed:
						placing = ""
				else:
					say(error)
			elif marching:
				issue(pos, e.position, false, e.shift_pressed)
			else:
				drag = e.position
