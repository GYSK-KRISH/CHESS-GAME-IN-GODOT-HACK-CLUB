extends Sprite2D


const BOARD_SIZE = 8
const CELL_WIDTH = 18

const TEXTURE_HOLDER = preload("uid://rdwv1x3dht1y")
const PIECE_MOVE = preload("uid://bnvoihkcvc0h2")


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


var board: Array = []
var white: bool = true
var state: bool = false 
var moves: Array = []
var selected_piece: Vector2 = Vector2.ZERO


func _ready() -> void:
	board.append([4, 2, 3, 5, 6, 3, 2, 4])
	board.append([1, 1, 1, 1, 1, 1, 1, 1])
	for _i in range(4):
		board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([-1, -1, -1, -1, -1, -1, -1, -1])
	board.append([-4, -2, -3, -5, -6, -3, -2, -4])

	print("BOARD STARTED")
	print("Board rows: ", board.size())
	print("Pieces node: ", pieces)

	display_board()

	print("Children created: ", pieces.get_child_count())


func display_board() -> void:
	for i in range(BOARD_SIZE):
		for j in range(BOARD_SIZE):
			var holder := TEXTURE_HOLDER.instantiate()
			pieces.add_child(holder)
			holder.position = Vector2(
				j * CELL_WIDTH + CELL_WIDTH / 2.0,
				-i * CELL_WIDTH - CELL_WIDTH / 2.0
			)
			print(
	"Position: ", holder.global_position,
	" | Texture: ", holder.texture
)

			match board[i][j]:
				-6: holder.texture = BLACK_KING
				-5: holder.texture = BLACK_QUEEN
				-4: holder.texture = BLACK_ROOK
				-3: holder.texture = BLACK_BISHOP
				-2: holder.texture = BLACK_KNIGHT
				-1: holder.texture = BLACK_PAWN
				0: holder.texture = null
				1: holder.texture = WHITE_PAWN
				2: holder.texture = WHITE_KNIGHT
				3: holder.texture = WHITE_BISHOP
				4: holder.texture = WHITE_ROOK
				5: holder.texture = WHITE_QUEEN
				6: holder.texture = WHITE_KING


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_mouse_out():
				return

			var mouse_pos := get_global_mouse_position()
			var var1 := int(snapped(mouse_pos.x, CELL_WIDTH) / CELL_WIDTH)
			var var2 := int(abs(snapped(mouse_pos.y, CELL_WIDTH) / CELL_WIDTH))

			if not state:
				var piece_value: int = board[var2][var1]
				if (white and piece_value > 0) or (not white and piece_value < 0):
					selected_piece = Vector2(var2, var1)
					state = true
					show_options()


func is_mouse_out() -> bool:
	var pos := get_global_mouse_position()
	var max_bound := BOARD_SIZE * CELL_WIDTH
	if pos.x < 0 or pos.x > max_bound or pos.y > 0 or pos.y < -max_bound:
		return true
	return false


func show_options() -> void:
	moves = get_moves(selected_piece)
	if moves.is_empty():
		state = false
		return
	show_dots()


func show_dots() -> void:
	for move in moves:
		var holder := TEXTURE_HOLDER.instantiate()
		dots.add_child(holder)
		holder.texture = PIECE_MOVE
		holder.global_position = Vector2(
			move.y * CELL_WIDTH + CELL_WIDTH / 2.0,
			-move.x * CELL_WIDTH - CELL_WIDTH / 2.0
		)


func get_moves(_piece_coords: Vector2) -> Array:
	match abs(board[selected_piece.x][selected_piece.y]):
		1:
			print("pawn")
		2:
			print("knight")
		3:
			print("bishop")
		4:
			print("rook")
		5:
			print("queen")
		6:
			print("king")
	return[]
	
func get_rook_moves():
	var _moves = []
	var direction = [Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0)]
	
	for i in direction:
		var pos = selected_piece
		pos += 1
		
		while is_valid_position(pos):
			if is_empty(pos):
				_moves. append (pos)
			elif is_empty(pos):
				_moves. append (pos)
				break
			else: break
			
			pos += i
	return _moves
	
func is_valid_position(pos : Vector2):
	if pos.x >= 0 && pos.x < BOARD_SIZE && pos.y >= 0 && pos.y < BOARD_SIZE: return true
	return false
	
	
	
func is_empty(pos : Vector2):
	if board[pos.x][pos.y] == 0 : return true
	return false

func is_enemy(pos : Vector2):
	if white && board[pos.x][pos.y] < 0 || !white && board[pos.x][pos.y] > 0 : return true
	return false
