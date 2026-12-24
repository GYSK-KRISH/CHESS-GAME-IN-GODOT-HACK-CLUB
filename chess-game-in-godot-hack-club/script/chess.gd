extends Sprite2D


const BOARD_SIZE = 8
const CELL_WITDH = 18


const BLACK_BISHOP = preload("uid://cw266vtl452p7")
const BLACK_KING = preload("uid://cht055soyuwc")
const BLACK_KNIGHT = preload("uid://b5lqmscheh1yv")
const BLACK_PAWN = preload("uid://ci4mrhaa3aix3")
const BLACK_QUEEN = preload("uid://c3ggdmmmc2ag6")
const BLACK_ROOK = preload("uid://c386ppyq6k81x")
const WHITE_BISHOP = preload("uid://6kvyngapswbu")
const WHITE_KING = preload("uid://cpxy8hqxkp0ct")
const WHITE_KNIGHT = preload("uid://rx5mvbe4ogy7")
const WHITE_PAWN = preload("uid://b1xydkholn6vn")
const WHITE_QUEEN = preload("uid://drfnayurs416g")
const WHITE_ROOK = preload("uid://b68ns7fdqbt1j")


const TURN_BLACK = preload("uid://ccxmg1dkakm7y")
const TURN_WHITE = preload("uid://b3csmyo22xx56")

@onready var pieces: Node2D = $pieces
@onready var dots: Node2D = $dots
@onready var turn: Sprite2D = $turn


#variable
var board : Array
var white : bool
var stats : bool
var moves = []
var selected_piece :Vector2



func _ready():
	
	board.append([4, 2, 3, 5, 6, 3, 2, 4])
	board.append([1, 1, 1, 1, 1, 1, 1, 1])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([-1, -1, -1, -1, -1, -1, -1, -1])
	board.append([-4, -2, -3, -5, -6, -3, -2, -4])
	display_board() 

func display_board() -> void:
	for child in pieces.get_children():
		child.queue_free()

	for i in BOARD_SIZE:
		for j in BOARD_SIZE:
			var holder = texture_holder.instantiate()
			pieces.add_child(holder)
			holder.global_position = Vector2(
				j * CELL_WIDTH + CELL_WIDTH / 2.0,
				-i * CELL_WIDTH - CELL_WIDTH / 2.0
			)
			match board[i][j]:
				-6: holder.texture = black_king
				-5: holder.texture = black_queen
				-4: holder.texture = black_rook
				-3: holder.texture = black_bishop
				-2: holder.texture = black_knight
				-1: holder.texture = black_pawn
				0:  holder.texture = null
				1:  holder.texture = white_pawn
				2:  holder.texture = white_knight
				3:  holder.texture = white_bishop
				4:  holder.texture = white_rook
				5:  holder.texture = white_queen
				6:  holder.texture = white_king
