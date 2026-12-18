class_name SelectedSquare extends Node2D

const COLORS: Dictionary[String, Color] = {
	"hover": Color(1.0, 1.0, 1.0, 0.357),
	"candidate": Color(0.0, 1.0, 1.0, 0.357),
	"check": Color(1.0, 0.154, 0.196, 0.357),
	"select": Color(0.0, 0.902, 0.49, 0.357),
	"": Color(1.0, 1.0, 1.0, 0.0),
}

@onready var sprite_2d = $Sprite2D

@export var current_position: Vector2i = Vector2i(0, 0):
	set(value):
		current_position = value
		position = Vector2(current_position) * Vector2(Globals.SIZE, Globals.SIZE)
@export var color: String = "":
	set(value):
		if not value in COLORS:
			return
		
		color = value
		sprite_2d.modulate = COLORS[value]

var previous_color: String
var selected: bool:
	set(value):
		selected = value
		update_color()
var check: bool:
	set(value):
		check = value
		update_color()
var candidate: bool:
	set(value):
		candidate = value
		update_color()

signal clicked_on


func initialize(_position: Array[int]) -> void:
	color = ""
	selected = false
	check = false
	current_position = Vector2i(_position[0], _position[1])


func update_color() -> void:
	if selected:
		color = "select"
	elif check:
		color = "check"
	elif candidate:
		color = "candidate"
	else:
		color = ""


func mouse_hover(hover: bool) -> void:
	if hover:
		color = "hover"
	else:
		update_color()


func mouse_clicked_event(viewport, event, shape_idx):
	if event.is_action_pressed("leftButton"):
		clicked_on.emit(self)
	if event.is_action_pressed("rightButton"):
		check = not check
