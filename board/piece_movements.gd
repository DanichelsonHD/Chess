class_name PieceMovements extends Node2D

var board: Board
var pieces: Dictionary[Vector2i, Piece]
var squares: Dictionary[Vector2i, SelectedSquare]

func initialize(_board: Board) -> void:
	board = _board
	pieces = board.pieces
	squares = board.squares


func get_moves(piece: Piece) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	match piece.type:
		"K": # King
			possible_moves = get_king_moves(piece)
		"N": # Knight
			possible_moves = get_knight_moves(piece)
		"P": # Pawn
			possible_moves = get_pawn_moves(piece)
		_: # Queen, Bishop, Rook
			possible_moves = get_sliding_moves(piece)
	return possible_moves


func verify_move(piece: Piece, candidate: Vector2i) -> int:
	if outside_board_limits(candidate):
		return -1 # OUTSIDE BOARD, CAN'T MOVE
	
	if pieces[candidate] == null:
		return 1 # NO PIECE, CAN MOVE
		
	if is_same_team(piece, pieces[candidate]):
		return -1 # SAME TEAM, CAN'T MOVE
	
	return 0 # CAPTURE ENEMY, USE TO STOP FOR LOOP


func get_king_moves(king: Piece) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	for x in range(-1, 1 + 1, 1):
		for y in range(-1, 1 + 1, 1):
			if x == 0 and y == 0:
				continue
			
			if verify_move(king, king.current_position + Vector2i(x, y)) >= 0:
				possible_moves.append(king.current_position + Vector2i(x, y))
	
	if not king.has_moved:
		var right_rook: Vector2i = king.current_position + Vector2i(3, 0)
		var left_rook: Vector2i = king.current_position + Vector2i(-4, 0)
		
		if verify_castling(king.current_position, right_rook):
			possible_moves.append(king.current_position + Vector2i(2, 0))
		if verify_castling(king.current_position, left_rook):
			possible_moves.append(king.current_position + Vector2i(-2, 0))
		
	return possible_moves


func verify_castling(king: Vector2i, rook: Vector2i) -> bool:
	var rook_piece: Piece = pieces[rook]
	if rook_piece == null:
		return false
	
	if rook_piece.has_moved:
		return false
	
	var direction: int = 1 if king.x < rook.x else -1
	for x in range(king.x + direction, rook.x, direction):
		if pieces[Vector2i(x, king.y)] != null:
			return false
	
	return true

func get_knight_moves(knight: Piece) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	for x in range(-2, 2 + 1, 1):
		for y in range(-2, 2 + 1, 1):
			if x == 0 or y == 0 or abs(x) == abs(y):
				continue
			
			if verify_move(knight, knight.current_position + Vector2i(x, y)) >= 0:
				possible_moves.append(knight.current_position + Vector2i(x, y))
	
	return possible_moves


func get_pawn_moves(pawn: Piece) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	
	var forward: int = 1 if pawn.color == "black" else -1
	
	if verify_move(pawn, pawn.current_position + Vector2i(0, forward)) > 0:
		possible_moves.append(pawn.current_position + Vector2i(0, forward))
	
	if not pawn.has_moved and verify_move(pawn, pawn.current_position + Vector2i(0, forward * 2)) > 0:
		possible_moves.append(pawn.current_position + Vector2i(0, forward * 2))
	
	for x in range(-1, 1 + 1, 2):
		if verify_move(pawn, pawn.current_position + Vector2i(x, forward)) == 0:
			possible_moves.append(pawn.current_position + Vector2i(x, forward))
			
		if verify_move(pawn, pawn.current_position + Vector2i(x, forward)) > 0:
			if board.en_passant != null and board.en_passant == pieces[pawn.current_position + Vector2i(x, 0)]:
				possible_moves.append(pawn.current_position + Vector2i(x, forward))
	
	return possible_moves


func get_sliding_moves(piece: Piece) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	for x in range(-1, 1 + 1, 1):
		for y in range(-1, 1 + 1, 1):
			if x == 0 and y == 0:
				continue
			
			if (x == 0 or y == 0) and piece.type == "B":
				continue
			
			if (x != 0 and y != 0) and piece.type == "R":
				continue
			
			possible_moves += get_moves_line(piece, Vector2i(x, y))
	
	return possible_moves


func get_moves_line(piece: Piece, direction: Vector2i) -> Array[Vector2i]:
	var possible_moves: Array[Vector2i] = []
	for index in range(1, 8, 1):
		var move: Vector2i = piece.current_position + (direction * index)
		var verify: int = verify_move(piece, move)
		if verify >= 0:
			possible_moves.append(squares[move].current_position)
			if verify != 0:
				continue
		break
	
	return possible_moves


func outside_board_limits(position: Vector2i) -> bool:
	return position.x > 7 or position.x < 0 or position.y > 7 or position.y < 0


func is_same_team(current: Piece, target: Piece) -> bool:
	return current.color == target.color
