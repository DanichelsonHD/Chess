class_name Board extends Node2D

@onready var movements: PieceMovements = $PieceMovements

const SQUARE: PackedScene = preload("uid://b1onb0sjwugsn")
var squares: Dictionary[Vector2i, SelectedSquare]

const PIECE: PackedScene = preload("uid://dv3e1y5a0qiaa")
var pieces: Dictionary[Vector2i, Piece]

var turn: String
var last_selected: SelectedSquare
var piece_selected: Piece
var en_passant: Piece
var possible_movements: Array[Vector2i]

func _ready():
	initialize()


func initialize() -> void:
	squares = {}
	pieces = {}
	turn = "white"
	last_selected = null
	piece_selected = null
	en_passant = null
	possible_movements = []
	movements.initialize(self)
	setup_board()


func setup_board() -> void:
	for column in range(Globals.LETTERS.size()):
		for line in range(8):
			create_square(column, line)
			pieces[Vector2i(column, line)] = null
	
	for color in Globals.COLORS:
		for column in Globals.LETTERS:
			create_piece("P", color, Globals.LETTERS.find(column), 1)
		
		for index in range(0, 8, 7): # Starts in 0, Stops in 8, Steps 7 at a time
			var multiplier: int = 1 if index == 0 else -1 # 0 -> 7 | 1 -> 6 | 2 -> 7
			create_piece("R", color, index, 0)
			create_piece("N", color, index + (1 * multiplier), 0)
			create_piece("B", color, index + (2 * multiplier), 0)
		
		create_piece("K", color, 4, 0)
		create_piece("Q", color, 3, 0)


func create_piece(type: String, color: String, x: int, y: int):
	var corrected_y: int = y if color == "black" else 7 - y
	var piece: Piece = PIECE.instantiate()
	add_child(piece)
	piece.initialize(type, color, [x, corrected_y])
	pieces[Vector2i(x, corrected_y)] = piece


func create_square(x: int, y: int):
	var square: SelectedSquare = SQUARE.instantiate()
	add_child(square)
	square.initialize([x, y])
	square.clicked_on.connect(square_clicked)
	squares[Vector2i(x, y)] = square


func square_clicked(square: SelectedSquare) -> void:
	var piece = pieces[square.current_position]
	if piece_selected == null:
		if piece != null and piece.color != turn:
			print("Can't select, %s : %s", [piece.color, turn])
			return
	
	if last_selected == square:
		last_selected.selected = false
		last_selected = null
		piece_selected = null
		clear_movements()
		return
	
	if last_selected != null:
		last_selected.selected = false
	
	if piece != null:
		square.selected = true
		
	last_selected = square
	select_piece(square, piece)


func select_piece(square: SelectedSquare, piece: Piece) -> void:
	if piece != null and piece.color == turn:
		clear_movements()
		piece_selected = piece
		possible_movements = movements.get_moves(piece_selected)
		
		for movement in possible_movements:
			squares[movement].candidate = true
		
		return
	
	if piece_selected == null or not is_legal_move(square):
		return
	
	make_move(piece_selected.current_position, square.current_position, piece_selected)
	next_turn()


func next_turn() -> void:
	turn = "white" if turn == "black" else "black"
	piece_selected = null
	last_selected.selected = false
	last_selected = null


func make_move(from: Vector2i, to: Vector2i, piece: Piece) -> void:
	if piece.type == "P" and pieces[Vector2i(to.x, from.y)] == en_passant:
		delete_piece(pieces[Vector2i(to.x, from.y)])
	
	move_piece(from, to, piece)
	
	if piece.type == "P" and abs(from.y - to.y) == 2:
		en_passant = piece
	
	if piece.type == "K" and abs(from.x - to.x) == 2:
		castle(from, to, piece)
	
	clear_movements()


func move_piece(from: Vector2i, to: Vector2i, piece: Piece) -> void:
	pieces[from] = null
	delete_piece(pieces[to])
	pieces[to] = piece
	piece.current_position = to
	piece.has_moved = true


func castle(from: Vector2i, to: Vector2i, piece: Piece) -> void:
	var rook: Vector2i 
	var direction: Vector2i
	if from.x < to.x:
		rook = Vector2i(from.x + 3, from.y)
		direction = Vector2i(1, 0)
	else:
		rook = Vector2i(from.x - 4, from.y)
		direction = Vector2i(-1, 0)
	
	if pieces[rook] != null:
		move_piece(rook, from + direction, pieces[rook])

func clear_movements() -> void:
	for movement in possible_movements:
		squares[movement].candidate = false
		
	possible_movements.clear()

func delete_piece(piece: Piece) -> void:
	if piece != null:
		piece.queue_free()
		
	en_passant = null


func is_legal_move(square: SelectedSquare) -> bool:
	if square.current_position in possible_movements:
		return true
	
	return false
