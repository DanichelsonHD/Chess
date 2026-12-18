class_name Piece extends Node2D

@onready var piece_sprite: Sprite2D = $PieceSprite

@export var current_position: Vector2i = Vector2i(0, 0):
	set(value):
		current_position = value
		position = Vector2(current_position) * Vector2(Globals.SIZE, Globals.SIZE)
@export var color: String = "white":
	set(value):
		if not value in Globals.COLORS:
			return
		color = value
@export var type: String = Globals.PIECE_TYPES.keys()[0]:
	set(value):
		if not value in Globals.PIECE_TYPES:
			return
		type = value

var has_moved: bool = false:
	set(value):
		has_moved = value
		if type == "K":
			can_castle = not value
var can_castle: bool = true

func initialize(_type: String, _color: String, _position: Array[int]) -> void:
	current_position = Vector2i(_position[0], _position[1])
	color = _color
	type = _type
	has_moved = false
	Globals.piece_texture.connect(set_texture)
	set_texture()


func set_texture() -> void:
	var path: String = "res://piece/sprites/%s/%s.svg" % [Globals.piece_set, Globals.COLORS[color] + type]
	piece_sprite.texture = load(path) as Texture2D
