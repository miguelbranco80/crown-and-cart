extends RefCounted
## Only plain data crosses the save boundary. Reconstruct castles and solid
## tiles from live actors. Never serialize nodes, physics or routing caches.
const Match = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")
const Land = preload("res://engine/land.gd")
const Rules = preload("res://engine/rules.gd")
const FORMAT = 1
const MAX_BYTES = 8 * 1024 * 1024
const MAGIC = "CCSAVE01"
const SLOT = "user://skirmish.ccsav"
const COUNTERS = ["tick", "serial", "gold", "income", "kills", "actors", "missiles"]
const TACTICS = ["next_wave", "recruited", "raids", "scouts"]
const MODES = ["guard", "harvest", "move", "hold", "march", "attack", "assault"]


static func snapshot(game, lord):
	var data = {version = FORMAT, map = game.land.index, level = lord.level, mines = game.land.mines}
	for key in COUNTERS:
		data[key] = game.get(key)
	data.arrows = game.arrows
	for key in TACTICS:
		data[key] = lord.get(key)
	return data.duplicate(true)


static func world(data):
	if not valid(data):
		return null
	var g = Match.new(data.map)
	var ai = Lord.new(data.level)
	for key in COUNTERS:
		g.set(
			key,
			data[key].duplicate(true) if typeof(data[key]) in [TYPE_ARRAY, TYPE_DICTIONARY] else data[key]
		)
	for key in TACTICS:
		ai.set(key, data[key].duplicate(true) if key == "scouts" else data[key])
	g.arrows = data.get("arrows", []).duplicate(true)
	g.land.mines = data.mines.duplicate()
	g.land.occupied.clear()
	for u in g.actors.values():
		if not u.has("orders"):
			u.orders = []
		if u.kind == "Castle":
			g.castles[u.side] = u
		if Rules.DATA[u.kind].has("radius"):
			g.land.block(Vector2i(u.pos), Rules.DATA[u.kind].radius, true)
	return [g, ai]


static func number(v):
	return (v is int or v is float) and is_finite(v)


static func cell(v):
	return v is Vector2i and Land.AREA.has_point(v)


static func valid_unit(id, u):
	if (
		not u is Dictionary
		or not u.has_all(
			[
				"id",
				"kind",
				"side",
				"pos",
				"hp",
				"left",
				"queue",
				"repairing",
				"work",
				"rally",
				"mode",
				"goal",
				"target",
				"column",
				"mine",
				"cargo",
				"loading",
				"face",
				"walking",
				"hit",
				"cool"
			]
		)
	):
		return false
	if u.id != id or not u.kind is String or not Rules.DATA.has(u.kind):
		return false
	if not u.side is int or u.side not in [0, 1] or not u.pos is Vector2 or not u.pos.is_finite():
		return false
	if not cell(Vector2i(u.pos.round())):
		return false
	if not u.target is int or not u.repairing is bool or not u.walking is bool:
		return false
	for k in ["hp", "left", "work", "cargo", "loading", "face", "hit", "cool"]:
		if not number(u[k]):
			return false
	var d = Rules.DATA[u.kind]
	if u.hp <= 0 or u.hp > d.hp or u.left < 0 or u.left > d.time:
		return false
	if u.has("station") and not cell(u.station):
		return false
	if u.has("heading") and (not u.heading is Vector2 or not u.heading.is_finite()):
		return false
	if u.mode not in MODES or not u.queue is Array or u.queue.size() > 5:
		return false
	if u.mode == "harvest" and u.kind != "Cart":
		return false
	if u.mode in ["move", "march", "assault"] and not cell(u.goal):
		return false
	for k in ["mine", "column", "rally", "goal"]:
		if u[k] != null and not u[k] is Vector2i:
			return false
	var orders = u.get("orders", [])
	if not orders is Array or orders.size() > Match.MAX_ORDERS:
		return false
	for command in orders:
		if not command is Dictionary or not command.has_all(["mode", "target", "column", "goal"]):
			return false
		if command.mode not in ["move", "march", "attack", "harvest"] or not command.target is int:
			return false
		if command.has("facing") and (not command.facing is Vector2 or not command.facing.is_finite()):
			return false
		if command.mode == "harvest" and u.kind != "Cart":
			return false
		if command.mode in ["move", "march"] and not cell(command.goal):
			return false
		for k in ["goal", "column"]:
			if command[k] != null and not command[k] is Vector2i:
				return false
	for name in u.queue:
		if name not in Rules.UNITS or Rules.DATA[name].from != u.kind:
			return false
	return true


static func valid(data):
	if not data is Dictionary or data.get("version") != FORMAT:
		return false
	if not data.has_all(["map", "level", "mines"] + COUNTERS + TACTICS):
		return false
	if not data.map is int or data.map < 0 or data.map >= Land.TITLES.size():
		return false
	if not data.level is int or data.level not in [0, 1, 2]:
		return false
	for key in ["tick", "serial", "next_wave", "recruited", "raids"]:
		if not data[key] is int or data[key] < 0:
			return false
	if not data.scouts is Dictionary:
		return false
	for key in ["gold", "income", "kills"]:
		if not data[key] is Array or data[key].size() != 2:
			return false
		for n in data[key]:
			if not n is int or n < 0:
				return false
	var land = Land.new(data.map)
	if not data.mines is Dictionary or data.mines.size() != land.mines.size():
		return false
	for p in land.mines:
		if not data.mines.get(p) is int or data.mines[p] < 0 or data.mines[p] > land.mines[p]:
			return false
	if not data.actors is Dictionary or data.actors.size() > 2600:
		return false
	var forts = [0, 0]
	for id in data.actors:
		if not id is int or id < 1 or id > data.serial:
			return false
		var u = data.actors[id]
		if not valid_unit(id, u):
			return false
		if u.kind == "Castle":
			if u.pos != Vector2(land.homes[u.side]):
				return false
			forts[u.side] += 1
	if forts != [1, 1] or not data.missiles is Array:
		return false
	var arrows = data.get("arrows", [])
	if not arrows is Array or arrows.size() > 2600:
		return false
	for shell in data.missiles:
		if not valid_shot(shell) or shell.kind != "Onager":
			return false
	for shot in arrows:
		if not valid_shot(shot) or shot.kind not in ["Bow", "Tower", "Castle"]:
			return false
		if not shot.get("target") is int or shot.steps < 2 or shot.steps > 5:
			return false
	return true


static func valid_shot(shell):
	if (
		not shell is Dictionary
		or not shell.has_all(["source", "side", "kind", "from", "aim", "target_kind", "start", "steps"])
	):
		return false
	if not shell.source is int or shell.side not in [0, 1] or not Rules.DATA.has(shell.target_kind):
		return false
	if (
		not shell.aim is Vector2
		or not shell.from is Vector2
		or not shell.aim.is_finite()
		or not shell.from.is_finite()
	):
		return false
	if not shell.start is int or not shell.steps is int or shell.steps < 1:
		return false
	return true


static func digest(buffer):
	var h = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(buffer)
	return h.finish()


static func write(data, path = SLOT):
	if not valid(data):
		return false
	var bytes = var_to_bytes(data)
	if bytes.size() >= MAX_BYTES:
		return false
	var scratch = path + ".new"
	var file = FileAccess.open(scratch, FileAccess.WRITE)
	if not file:
		return false
	file.store_buffer(MAGIC.to_ascii_buffer())
	file.store_buffer(digest(bytes))
	file.store_buffer(bytes)
	file.flush()
	var ok = file.get_error() == OK
	file.close()
	if not ok or read(scratch) == null:
		return false
	return DirAccess.rename_absolute(scratch, path) == OK


static func read(path = SLOT):
	if not FileAccess.file_exists(path):
		return null
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return null
	var size = file.get_length() - 40
	if size < 1 or size >= MAX_BYTES or file.get_buffer(8).get_string_from_ascii() != MAGIC:
		return null
	var expected = file.get_buffer(32)
	var payload = file.get_buffer(size)
	if digest(payload) != expected:
		return null
	var data = bytes_to_var(payload)
	return data if valid(data) else null
