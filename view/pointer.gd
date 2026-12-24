extends RefCounted
## Register a native cursor only when the action changes. A fixed tip
## keeps the click on the same ground pixel while the badge changes.
enum { POINT, MOVE, ATTACK, GOLD, FLAG, MARCH, BLOCKED, SELECT }
const SIZE = 36
const SOURCE = preload("res://view/orders.svg")
var images = []
var previous = -1


func apply(style):
	if previous == style or DisplayServer.get_name() == "headless":
		return
	if images.is_empty():
		var sheet = SOURCE.get_image()
		for i in 8:
			var cell = sheet.get_region(Rect2i(i * SIZE, 0, SIZE, SIZE))
			images.append(ImageTexture.create_from_image(cell))
	Input.set_custom_mouse_cursor(images[style], Input.CURSOR_ARROW, Vector2(2, 2))
	previous = style


func clear():
	if previous >= 0:
		Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
		previous = -1
	images.clear()


func which(app, mouse):
	if (
		app.state != "battle"
		or app.photo
		or app.settings
		or app.help
		or app.confirm
		or app.drag != null
		or app.map_drag
	):
		return POINT
	if app.deployment != null:
		return MOVE
	var map = app.MAP.has_point(mouse)
	if not map and not app.VIEW.has_point(mouse):
		return POINT
	if app.placing != "":
		if map:
			return POINT
		var cell = Vector2i(app.stage.pick_ground(mouse).round())
		return POINT if app.game.placement(0, app.placing, cell) == "" else BLOCKED
	var g = app.game
	var target = g.actors.get(app.hover)
	var mine = app.ore
	if map:
		var pos = app.map_pos(mouse)
		target = app.field.pick_map(pos)
		mine = Vector2i(pos.round())
	var has_gold = mine != null and g.land.mines.get(mine, 0) > 0
	var first = g.actors.get(app.selected.front()) if app.selected else null
	if app.marching:
		return MARCH
	if first and g.DATA[first.kind].has("radius"):
		if first.kind in ["Stable", "Hall", "Works"]:
			return FLAG
		if first.kind == "Castle" and has_gold:
			return GOLD
		return SELECT if target and target.side == 0 else POINT
	if not first:
		return SELECT if target and target.side == 0 else POINT
	var has_troops = first.kind != "Cart"
	var has_cart = first.kind == "Cart"
	for id in app.selected:
		var u = g.actors.get(id)
		if u and u.kind == "Cart":
			has_cart = true
		elif u:
			has_troops = true
		if has_cart and has_troops:
			break
	if target and target.side == 1:
		return ATTACK if has_troops else BLOCKED
	if has_gold:
		return GOLD if has_cart else MARCH
	if target and target.id == first.id and first.kind == "Cart" and app.selected.size() == 1:
		return GOLD
	if target and target.side == 0:
		return SELECT
	return MOVE
