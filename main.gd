extends Node2D
const Land = preload("res://engine/land.gd")
const Interface = preload("res://view/interface.gd")
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")
const Field = preload("res://view/field.gd")
const Ground = preload("res://view/ground.gd")
const TILE = Ground.TILE
const VIEW = Rect2(0, 50, 1000, 630)
const MAP = Rect2(1020, 66, 240, 160)
var state = "menu"
var map_id = 0
var level = 1
var preview = Land.new(0)
var hud = Interface.new()
var board = Node2D.new()
var ground = Ground.new()
var terrain_cache = SubViewport.new()
var terrain_sprite = Sprite2D.new()
var field = Field.new()
var game
var lord
var accumulator = 0.0
var speed = 1.0
var zoom = 1.0
var camera = Vector2.ZERO
var selected = []
var groups = {}
var hover = 0
var placing = ""
var marching = false
var drag = null
var map_drag = false
var notice = ""
var notice_time = 0.0
var help = false
var tab = "Build"
var sound = preload("res://view/sound.gd").new()
var last_alarm = -100


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		action("quit")
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "battle":
		state = "pause"
		map_drag = false
		drag = null


func _ready():
	get_tree().auto_accept_quit = false
	add_child(sound)
	add_child(board)
	# The terrain never moves within a match. Draw thousands of details once.
	terrain_cache.size = Vector2i(TILE * Vector2(Land.SIZE))
	terrain_cache.disable_3d = true
	terrain_cache.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(terrain_cache)
	terrain_cache.add_child(ground)
	ground.position = TILE / 2
	terrain_sprite.texture = terrain_cache.get_texture()
	terrain_sprite.centered = false
	terrain_sprite.position = -TILE / 2
	board.add_child(terrain_sprite)
	board.add_child(field)
	board.hide()
	field.ui = self
	hud.ui = self
	add_child(hud)


func start():
	state = "battle"
	game = Battle.new(map_id)
	lord = Lord.new(level)
	ground.land = game.land
	ground.queue_redraw()
	terrain_cache.render_target_update_mode = SubViewport.UPDATE_ONCE
	field.game = game
	field.previous.clear()
	field.effects.clear()
	field.explored.clear()
	field.sight()
	board.show()
	zoom = 1.0
	center_base()
	selected = [game.castles[0].id]
	groups.clear()
	drag = null
	map_drag = false
	marching = false
	placing = ""
	hover = 0
	speed = 1.0
	accumulator = 0
	last_alarm = -100
	tab = "Build"
	say("Your cart is collecting gold. Place a Hall to train troops.", 7)


func center_base():
	camera = game.castles[0].pos * TILE + Vector2(92, -15)
	align_camera()


func align_camera():
	var half = VIEW.size / zoom / 2
	camera = camera.clamp(half - TILE / 2, TILE * (Vector2(Land.SIZE) - Vector2.ONE / 2) - half)
	board.position = VIEW.get_center() - camera * zoom
	board.scale = Vector2.ONE * zoom


func over_field():
	return VIEW.has_point(get_global_mouse_position())


func cursor_cell():
	return Vector2i((board.get_local_mouse_position() / TILE).round())


func say(value, duration = 3.0):
	notice = value
	notice_time = duration


func selection():
	var result = []
	for id in selected:
		if game.actors.has(id):
			result.append(game.actors[id])
	return result


func tick_game():
	field.previous.clear()
	for u in game.actors.values():
		field.previous[u.id] = u.pos
	lord.think(game)
	game.step()
	if game.tick % 3 == 0:
		field.sight()
	var played_hit = false
	for e in game.events:
		var u = e[1]
		var p = u.pos * TILE
		if e[0] == "strike":
			if not played_hit and VIEW.has_point(board.to_global(p)) and field.known(u):
				sound.play(
					"arrow" if game.DATA[u.kind].reach > 3 else "clash", -21, 0.86 + 0.05 * (u.id % 7)
				)
				played_hit = true
			if game.DATA[u.kind].reach > 3 and (field.known(u) or field.known(e[2])):
				field.add_effect("arrow", p - Vector2(0, 23), e[2].pos * TILE - Vector2(0, 10))
			if e[2].side == 0 and e[2].kind in ["Castle", "Cart"] and game.tick - last_alarm > 60:
				last_alarm = game.tick
				sound.play("alarm", -11)
				say("Your " + e[2].kind + " is under attack!")
		elif e[0] == "lost":
			selected.erase(u.id)
			if field.known(u):
				field.add_effect("lost", p)
				if VIEW.has_point(board.to_global(p)):
					sound.play("fall")
		elif u.side == 0:
			if e[0] == "ready":
				sound.play("coin", -20, 0.65)
				say(u.kind + " ready", 1.5)
			else:
				field.add_effect("gold", p)
				sound.play("coin", -22)
	if game.winner >= 0:
		state = "over"
		sound.play(74 if game.winner == 0 else 38, -7)
		drag = null


func _process(delta):
	hud.clock += delta
	hud.queue_redraw()
	if state != "battle" or help:
		return
	notice_time -= delta
	accumulator += minf(delta, 0.25) * speed
	while accumulator >= Battle.DT and state == "battle":
		accumulator -= Battle.DT
		tick_game()
	field.blend = accumulator / Battle.DT
	field.animate(delta * speed)
	var pan = Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	pan += Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	camera += pan.limit_length() * delta * 740 / zoom
	align_camera()
	var unit = field.pick(board.get_local_mouse_position()) if over_field() else null
	hover = unit.id if unit else 0
	field.queue_redraw()


func action(key, batch = false):
	sound.play("click")
	if key == "music":
		sound.music = not sound.music
	elif key == "sound":
		sound.enabled = not sound.enabled
		if not sound.enabled:
			sound.silence()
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
		start()
	elif key == "menu":
		state = "menu"
		board.hide()
	elif key == "pause":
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
		marching = true
	elif key == "hold":
		marching = false
		game.order(selection(), "hold")
		say("Holding position")
	elif key == "harvest":
		game.order(selection(), "harvest")
	elif key == "home":
		center_base()
	elif key == "army":
		placing = ""
		marching = false
		selected.clear()
		for u in game.actors.values():
			if u.side == 0 and u.kind in ["Pike", "Bow", "Rider", "Ram"]:
				selected.append(u.id)


func key_input(e):
	if e.keycode == KEY_F11 and not OS.has_feature("web"):
		var full = get_window().mode == Window.MODE_FULLSCREEN
		get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
		return
	if help:
		if e.keycode in [KEY_ESCAPE, KEY_F1, KEY_ENTER]:
			action("help")
		return
	if e.keycode == KEY_F1:
		action("help")
	elif state == "menu" and e.keycode == KEY_ENTER:
		start()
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
			KEY_SPACE:
				action("pause")
			KEY_H, KEY_HOME:
				action("home")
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
				and area.has_point(board.to_global(field.screen_pos(u)))
				and u.id not in selected
			):
				selected.append(u.id)
	else:
		var u = field.pick(board.to_local(e.position))
		if u and u.side == 0:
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


func issue(pos):
	var p = Vector2i((pos / TILE).round())
	var unit = field.pick(pos)
	var units = selection()
	if units.is_empty():
		say("Select your troops first")
		return
	if marching:
		game.order(units, "march", p)
	elif unit and unit.side == 1:
		game.order(units, "attack", p, unit.id)
	elif unit and unit.kind == "Cart" and unit.side == 0 and units.size() == 1 and units[0].id == unit.id:
		game.order(units, "harvest")
	elif game.land.mines.get(p, 0) > 0:
		game.order(units, "harvest", p)
	else:
		game.order(units, "move", p)
	sound.play("click", -17, 0.65)
	field.add_effect("order", pos)
	marching = false


func map_pos(pos):
	return ((pos - MAP.position) / 4.0 - Vector2.ONE / 2) * TILE


func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		key_input(e)
		return
	if e is InputEventMouseMotion and state == "battle" and not help:
		if map_drag:
			camera = map_pos(e.position)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			camera -= e.relative / zoom
		return
	if not e is InputEventMouseButton:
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
	if MAP.has_point(e.position):
		if e.button_index == MOUSE_BUTTON_LEFT and marching:
			issue(map_pos(e.position))
		elif e.button_index == MOUSE_BUTTON_LEFT:
			camera = map_pos(e.position)
			map_drag = true
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			issue(map_pos(e.position))
		return
	if not VIEW.has_point(e.position):
		return
	var pos = board.to_local(e.position)
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			zoom = clampf(zoom * (1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.12), 0.62, 1.6)
			camera = pos - (e.position - VIEW.get_center()) / zoom
			align_camera()
		MOUSE_BUTTON_RIGHT:
			issue(pos)
		MOUSE_BUTTON_LEFT:
			if placing != "":
				var p = Vector2i((pos / TILE).round())
				var error = game.build(0, placing, p)
				if error == "":
					sound.play("build")
					selected = [game.serial]
					if not e.shift_pressed:
						placing = ""
				else:
					say(error)
			elif marching:
				issue(pos)
			else:
				drag = e.position
