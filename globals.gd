extends Node

const SIZE: int = 36
const LETTERS: Array[String] = [ "a", "b", "c", "d", "e", "f", "g", "h" ]
const COLORS: Dictionary[String, String] = {
	"white": "w",
	"black": "b",
}
const PIECE_TYPES: Dictionary[String, Array] = {
	"K": ["k", "King"],
	"Q": ["q", "Queen"],
	"B": ["b", "Bishop"],
	"N": ["n", "Knight"],
	"R": ["r", "Rook"],
	"P": ["", "Pawn"],
}
const PIECE_SETS: Array[String] = [ "caliente", "rhosgfx", "staunty" ]
const BOARD_SETS: Dictionary[String, String] = {
	"Blue Marble": "blue-marble.jpg",
	"blue-marble.jpg": "leather.jpg",
	"Maple": "maple2.jpg",
	"Newspaper": "newspaper.svg",
	"Purple Diag": "purple-diag.png",
	"Wood": "wood4.jpg",
}

var piece_set: String = PIECE_SETS[0]:
	set(value):
		if not value in PIECE_SETS:
			return
		piece_set = value
		piece_texture.emit()
var board_set: String = BOARD_SETS.keys()[0]:
	set(value):
		if not value in BOARD_SETS:
			return
		board_set = value
		board_texture.emit()

signal piece_texture
signal board_texture
