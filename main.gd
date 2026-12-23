extends Node2D
const Land = preload("res://engine/land.gd")
const Interface = preload("res://view/interface.gd")
var state = "menu"
var map_id = 0
var level = 1
var preview = Land.new(0)
var hud = Interface.new()

func _ready():
	hud.ui = self
	add_child(hud)

func _process(delta):
	hud.clock += delta
	hud.queue_redraw()

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for b in hud.buttons:
			if b[0].has_point(event.position):
				action(b[1])
				return

func action(key):
	if key.begins_with("map"):
		map_id = int(key[-1])
		preview = Land.new(map_id)
	elif key.begins_with("level"):
		level = int(key[-1])
	elif key=="quit":
		get_tree().quit()
