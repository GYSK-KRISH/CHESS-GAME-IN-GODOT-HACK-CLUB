extends Sprite2D


const BOARD_SIZE = 8
const CELL_WIDTH = 18

const TEXTURE_HOLDER = preload("uid://rdwv1x3dht1y")
const PIECE_MOVE = preload("uid://bnvoihkcvc0h2")


const BLACK_BISHOP = preload("uid://ngenkc6m2adj")
const BLACK_KING = preload("uid://dw1qk55a32ks0")
const BLACK_KNIGHT = preload("uid://hbchjwr3cf42")
const BLACK_PAWN = preload("uid://m76m7cfkgqtm")
const BLACK_QUEEN = preload("uid://cbby4dpaeb3q5")
const BLACK_ROOK = preload("uid://bllkicjhcfi8n")
const WHITE_BISHOP = preload("uid://ccp6ts51j1mif")
const WHITE_KING = preload("uid://chxec7jf8byku")
const WHITE_KNIGHT = preload("uid://c0kt21ggsnxqw")
const WHITE_PAWN = preload("uid://b4e7kthm1bms8")
const WHITE_QUEEN = preload("uid://d1548r6e7nfdk")
const WHITE_ROOK = preload("uid://npl4llxptpnn")

const TURN_BLACK = preload("uid://ccxmg1dkakm7y")
const TURN_WHITE = preload("uid://b3csmyo22xx56")

@onready var pieces: Node2D = $pieces
@onready var dots: Node2D = $dots
@onready var turn: Sprite2D = $turn
@onready var white_pieces: Control = $"../CanvasLayer/white_pieces"
@onready var black_pieces: Control = $"../CanvasLayer/black_pieces"


var board: Array = []
var white: bool = true
var state: bool = false 
var moves: Array = []
var selected_piece: Vector2 = Vector2.ZERO
var promotion_square = null
var white_king: bool =false
var black_king: bool  = false
var white_rook_left: bool  = false
var white_rook_rigth: bool  = false
var black_rook_left: bool  = false
var black_rook_rigth: bool  = false
var en_passant = null

func _ready() -> void:
	board.append([4, 2, 3, 5, 6, 3, 2, 4])
	board.append([1, 1, 1, 1, 1, 1, 1, 1])
	for _i in range(4):
		board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([-1, -1, -1, -1, -1, -1, -1, -1])
	board.append([-4, -2, -3, -5, -6, -3, -2, -4])

	#print("BOARD STARTED")
	#print("Board rows: ", board.size())
	#print("Pieces node: ", pieces)

	display_board()

	#print("Children created: ", pieces.get_child_count())
	
	var white_buttons = get_tree().get_nodes_in_group("white_pieces")
	var black_buttons = get_tree().get_nodes_in_group("black_pieces")
	
	for button in white_buttons:
		button.pressed.connect(self._on_button_pressed.bind(button))
		
	for button in black_buttons:
		button.pressed.connect(self._on_button_pressed.bind(button))
	
	
func display_board() -> void:
	for child in pieces.get_children():
		child.queue_free()
		
	for i in range(BOARD_SIZE):
		for j in range(BOARD_SIZE):
			var holder = TEXTURE_HOLDER.instantiate()
			pieces.add_child(holder)

			holder.position = Vector2(
				-BOARD_SIZE * CELL_WIDTH / 2.0 + j * CELL_WIDTH + CELL_WIDTH / 2.0,
				BOARD_SIZE * CELL_WIDTH / 2.0 - i * CELL_WIDTH - CELL_WIDTH / 2.0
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
				
	if white: 
		turn.texture =TURN_WHITE
	else :
		turn.texture = TURN_BLACK
		

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed &&  promotion_square == null:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_mouse_out():
				return

			var mouse_pos := to_local(get_global_mouse_position())
			var var1 := int(floor((mouse_pos.x + BOARD_SIZE * CELL_WIDTH / 2.0) / CELL_WIDTH))
			var var2 := int(floor((BOARD_SIZE * CELL_WIDTH / 2.0 - mouse_pos.y) / CELL_WIDTH))
			
			if var1 < 0 or var1 >= BOARD_SIZE or var2 < 0 or var2 >= BOARD_SIZE:
				return
			
			if not state:
				var piece_value: int = board[var2][var1]
				if (white and piece_value > 0) or (not white and piece_value < 0):
					selected_piece = Vector2(var2, var1)
					state = true
					show_options()
			else:
				set_move(var2,var1)
		


func is_mouse_out() -> bool:
	var pos = to_local(get_global_mouse_position())
	var half_size = BOARD_SIZE * CELL_WIDTH / 2.0
	if pos.x < -half_size or pos.x >= half_size:
		return true

	if pos.y > half_size or pos.y <= -half_size:
		return true
	return false


func show_options() -> void:
	moves = get_moves(selected_piece)
	if moves.is_empty():
		state = false
		return
	show_dots()


func show_dots() -> void:
	for child in dots.get_children():
		child.queue_free()
		
	for move in moves:
		var holder := TEXTURE_HOLDER.instantiate()
		dots.add_child(holder)
		holder.texture = PIECE_MOVE
		holder.position = Vector2(
			-BOARD_SIZE * CELL_WIDTH / 2.0 + move.y * CELL_WIDTH + CELL_WIDTH / 2.0,
			BOARD_SIZE * CELL_WIDTH / 2.0 - move.x * CELL_WIDTH - CELL_WIDTH / 2.0
			)
func delete_dots():
	for child in dots.get_children():
		child.queue_free()


func  set_move(var2, var1):
	var just_now = false
	for i in moves:
		if i.x == var2 && i.y == var1:
			match board[selected_piece.x][selected_piece.y]:
				1:
					if i.x == 7 : promote(i)
					if i.x == 3 && selected_piece.x == 1:
						en_passant = i 
						just_now = true
					elif en_passant != null:
						if en_passant.y == i.y && selected_piece.y != i.y && en_passant.x == selected_piece.x:
							board[en_passant.x][en_passant.y] = 0
				-1:
					if i.x == 0 : promote(i) 
					if i.x == 4 && selected_piece.x == 6:
						en_passant = i 
						just_now = true
					elif en_passant != null:
						if en_passant.y == i.y && selected_piece.y != i.y && en_passant.x == selected_piece.x:
							board[en_passant.x][en_passant.y] = 0
				4:
					if selected_piece.x == 0 && selected_piece.y == 0:
						white_rook_left= true
					elif selected_piece.x == 0 && selected_piece.y == 7:
						white_rook_rigth= true
				-4:
					if selected_piece.x == 7 && selected_piece.y == 0:
						black_rook_left= true
					elif selected_piece.x == 7 && selected_piece.y == 7:
						black_rook_rigth= true
				
				6:
					if selected_piece.x == 0 && selected_piece.y == 4:
						white_king = true
						if i.y == 2:
							white_rook_left = true
							white_rook_rigth = true
							board[0][0] = 0 
							board[0][3] = 4 
							
						elif i.y == 6:
							white_rook_left = true
							white_rook_rigth = true
							board[0][7] = 0 
							board[0][5] = 4 
							
				-6:
					if selected_piece.x == 7 && selected_piece.y == 4:
						black_king = true
						if i.y == 2:
							black_rook_left = true
							black_rook_rigth = true
							board[7][0] = 0 
							board[7][3] = -4 
							
						elif i.y == 6:
							black_rook_left = true
							black_rook_rigth = true
							board[7][7] = 0 
							board[7][5] = -4 
						
			if !just_now : en_passant =null							
			board[var2][var1] = board[selected_piece.x][selected_piece.y]
			board[selected_piece.x][selected_piece.y] = 0 
			white = !white
			
			display_board()
			break
	delete_dots()
	state = false
			

func get_moves(piece_coords: Vector2) -> Array:
	match abs(board[int(piece_coords.x)][int(piece_coords.y)]):
		1:
			return get_pawn_moves()
		2:
			return get_knight_moves()
		3:
			return get_bishop_moves()
		4:
			return get_rook_moves()
		5:
			return get_queen_moves()
		6:
			return get_king_moves() 

	return []

func get_rook_moves() -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),Vector2(-1, 0)]
	
	for direction in directions:
		var pos = selected_piece + direction

		while is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)
				break
			else:
				break
				
			pos += direction

	return _moves
	
func get_bishop_moves() -> Array:
	var _moves: Array = []
	var directions = [Vector2(1, 1),Vector2(1, -1),Vector2(-1, 1),Vector2(-1, -1)]
	
	for direction in directions:
		var pos = selected_piece + direction

		while is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)
				break
			else:
				break
				
			pos += direction

	return _moves
	
func get_queen_moves() -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),
	Vector2(-1, 0),Vector2(1, 1),Vector2(1, -1),Vector2(-1, -1),Vector2(-1, 1)]
	
	for direction in directions:
		var pos = selected_piece + direction

		while is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)
				break
			else:
				break
				
			pos += direction

	return _moves
	
	
func get_king_moves() -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),Vector2(-1, 0),
	Vector2(1, 1),Vector2(1, -1),Vector2(-1, 1),Vector2(-1, -1)]
	
	for direction in directions:
		var pos = selected_piece + direction
		
		if is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)
	
	if white && !white_king:
		if !white_rook_left && is_empty(Vector2(0, 1)) && is_empty(Vector2(0, 2)) && is_empty(Vector2(0 ,3)):
			_moves.append(Vector2(0 , 2))
		if !white_rook_rigth && is_empty(Vector2(0, 5)) && is_empty(Vector2(0, 6)):
			_moves.append(Vector2(0 , 6))
	if !white && !black_king:
		if !black_rook_left && is_empty(Vector2(7, 1)) && is_empty(Vector2(7, 2)) && is_empty(Vector2(7 ,3)):
			_moves.append(Vector2(7 , 2))
		if !black_rook_rigth && is_empty(Vector2(7, 5)) && is_empty(Vector2(7, 6)):
			_moves.append(Vector2(7 , 6))
			
	return _moves
	
func get_knight_moves() -> Array:
	var _moves: Array = []
	var directions = [Vector2(2, 1),Vector2(2, -1),Vector2(-2, 1),Vector2(-2, -1),
	Vector2(1, 2),Vector2(1, -2),Vector2(2, -1),Vector2(-1,-2)]
	
	for direction in directions:
		var pos = selected_piece + direction
		
		if is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)

	return _moves
	
func get_pawn_moves():
	var _moves =[]
	var direction
	#var is_first_move = false
	
	if white: direction = Vector2(1,0)
	else : direction = Vector2(-1,0)
	
	if en_passant != null && ((white && selected_piece.x == 4) || (!white && selected_piece.x == 3)) && abs(en_passant.y - selected_piece.y) == 1:
		_moves.append(en_passant + direction)

	#if white && selected_piece.x == 1 || !white && selected_piece.x == 6 :
		#is_first_move = true
		
	var pos = selected_piece + direction
		#if is_empty(pos): 
			#_moves.append(pos)
		 
		#pos = selected_piece + Vector2(direction.x , 1)
	if is_valid_position(pos) and is_empty:
			_moves.append(pos)
			
			if (white and selected_piece.x == 1) or (!white and selected_piece.x == 6):
				var pos2 = selected_piece + direction * 2
				
				if is_valid_position(pos2) and is_empty(pos):
					_moves.append(pos2)
					
					
	pos = selected_piece + Vector2(direction.x, 1)
	if is_valid_position(pos) and is_enemy(pos):
			_moves.append(pos)
		
	pos = selected_piece + Vector2(direction.x, -1)
	if is_valid_position(pos) and is_enemy(pos):
			_moves.append(pos)
	
		#if is_first_move && is_empty(pos) && is_empty(selected_piece + direction):
			#_moves.append(pos)
		
	return  _moves
	

	
func is_valid_position(pos: Vector2) -> bool:
	return (
		pos.x >= 0 and pos.x < BOARD_SIZE
		and pos.y >= 0 and pos.y < BOARD_SIZE
	)


func is_empty(pos: Vector2) -> bool:
	return board[int(pos.x)][int(pos.y)] == 0

func is_enemy(pos: Vector2) -> bool:
	var piece = board[int(pos.x)][int(pos.y)]
	
	return (
		white and piece < 0
		or not white and piece > 0
	)

func promote(_var : Vector2):
	promotion_square = _var
	white_pieces.visible = white
	black_pieces.visible = !white

func _on_button_pressed(button):
	if promotion_square == null:
		return
	var num_char = int(button.name.substr(0, 1))
	board[promotion_square.x][promotion_square.y] = -num_char if white else num_char
	white_pieces.visible = false
	black_pieces.visible = false
	promotion_square = null
	display_board()
