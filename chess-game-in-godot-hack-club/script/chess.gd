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

const CAPTURESOUND = preload("uid://dwclbe0b8xsxu")
const CLOCKWARNINGSOUND = preload("uid://sga628rp1mj5")
const MOVESOUND = preload("uid://c1y1k00ygosra")

const END_MENU = preload("uid://jgy7bj4o45ga")
const PAUSE_MENU = preload("uid://d0w8svmbtvrhl")

@onready var pieces: Node2D = $pieces
@onready var dots: Node2D = $dots
@onready var turn: Sprite2D = $turn
@onready var white_pieces: Control = $"../CanvasLayer/white_pieces"
@onready var black_pieces: Control = $"../CanvasLayer/black_pieces"
@onready var whitetimer: Timer = $"../CanvasLayer/Control/whitetimer"
@onready var whitetime: Label = $"../CanvasLayer/Control/whitetime"
@onready var blacktimer: Timer = $"../CanvasLayer/Control/blacktimer"
@onready var blacktime: Label = $"../CanvasLayer/Control/blacktime"
@onready var move_sound: AudioStreamPlayer = $"../move_sound"
@onready var capture_sound: AudioStreamPlayer = $"../capture_sound"
@onready var clock_warning_sound: AudioStreamPlayer = $"../clock_warning_sound"
@onready var canvas_layer: CanvasLayer = $"../CanvasLayer"



var board: Array = []
var white: bool = true
var state: bool = false 
var moves: Array = []
var selected_piece: Vector2 = Vector2.ZERO
var promotion_square = null
var promotion_white = true
var white_king: bool =false
var black_king: bool  = false
var white_rook_left: bool  = false
var white_rook_rigth: bool  = false
var black_rook_left: bool  = false
var black_rook_rigth: bool  = false
var en_passant = null
var white_king_pos = Vector2(0, 4)
var black_king_pos = Vector2(7, 4)
var fifty_move_rule = 0 
var unique_board_moves: Array = []
var amount_of_same: Array = []
var white_time_left = 600
var black_time_left = 600
var game_over = false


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
	var pause_menu = PAUSE_MENU.instantiate()
	pause_menu.name = "PauseMenu"
	canvas_layer.add_child(pause_menu)
	pause_menu.hide()
	
	#print("Children created: ", pieces.get_child_count())
	
	var white_buttons = get_tree().get_nodes_in_group("white_pieces")
	var black_buttons = get_tree().get_nodes_in_group("black_pieces")
	
	for button in white_buttons:
		button.pressed.connect(_on_button_pressed.bind(button))
		
	for button in black_buttons:
		button.pressed.connect(_on_button_pressed.bind(button))
	
	whitetimer.wait_time = 1.0 
	blacktimer.wait_time = 1.0
	
	whitetimer.timeout.connect(_on_white_timer_timeout)
	blacktimer.timeout.connect(_on_black_timer_timeout)
	
	update_timer_display()
	whitetimer.start()
	
	move_sound.stream = MOVESOUND
	capture_sound.stream = CAPTURESOUND
	clock_warning_sound.stream = CLOCKWARNINGSOUND
	
	
	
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
	if game_over:
		return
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
		delete_dots()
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
	
	if (selected_piece.x != var2 || selected_piece.y != var1) and ((white && board[var2][var1] > 0) || (!white && board[var2][var1] < 0)):
		selected_piece = Vector2(var2, var1)
		show_options()
		return
		
	var just_now = false
	for i in moves:
		if i.x == var2 && i.y == var1:
			if board[var2][var1] == 0:
				move_sound.play()
			else:
				capture_sound.play()
			fifty_move_rule += 1
			if is_enemy(Vector2(var2, var1)): 
				fifty_move_rule = 0
			match board[selected_piece.x][selected_piece.y]:
				1:
					fifty_move_rule = 0
					if i.x == 7 : promote(i)
					if i.x == 3 && selected_piece.x == 1:
						en_passant = i 
						just_now = true
					elif en_passant != null:
						if en_passant.y == i.y && selected_piece.y != i.y && en_passant.x == selected_piece.x:
							board[en_passant.x][en_passant.y] = 0
				-1:
					fifty_move_rule = 0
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
					white_king_pos = i
					
				-6:
					if selected_piece.x == 7 && selected_piece.y == 4:
						black_king = true
						if i.y == 2:
							black_rook_left = true
							black_rook_rigth = true
							board[7][0] = 0 
							board[7][3] = -4 
							black_king_pos = i
							
							
						elif i.y == 6:
							black_rook_left = true
							black_rook_rigth = true
							board[7][7] = 0 
							board[7][5] = -4 
					black_king_pos = i 
						
			if !just_now : en_passant =null							
			
			if board[var2][var1] == 4 and var2 == 0 and var1 == 0:
				white_rook_left = true
			elif board[var2][var1] == 4 and var2 == 0 and var1 == 7:
				white_rook_rigth = true
			elif board[var2][var1] == -4 and var2 == 7 and var1 == 0:
				black_rook_left = true
			elif board[var2][var1] == -4 and var2 == 7 and var1 == 7:
				black_rook_rigth = true
			board[var2][var1] = board[selected_piece.x][selected_piece.y]
			board[selected_piece.x][selected_piece.y] = 0 
			white = !white
			if white:
				blacktimer.stop()
				whitetimer.start()
				
			else:
				whitetimer.stop()
				blacktimer.start()
					
			threeflod_postion(board)
			if is_stalemate():
				if white && is_in_check(white_king_pos):
					show_end_menu(false)
					return
				elif !white && is_in_check(black_king_pos):
					show_end_menu(true)
					return
			
				else:
					game_over = true
					whitetimer.stop()
					blacktimer.stop()
					print("STALEMATE")
			display_board()
			break
	delete_dots()
	state = false
	
	if fifty_move_rule >= 100:
		print("DRAW")
	if insuficient_material():
		print("DRAW")
			

func get_moves(piece_coords: Vector2) -> Array:
	match abs(board[int(piece_coords.x)][int(piece_coords.y)]):
		1:
			return get_pawn_moves(piece_coords)
		2:
			return get_knight_moves(piece_coords)
		3:
			return get_bishop_moves(piece_coords)
		4:
			return get_rook_moves(piece_coords)
		5:
			return get_queen_moves(piece_coords)
		6:
			return get_king_moves(piece_coords) 

	return []

func get_rook_moves(piece_position : Vector2 ) -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),Vector2(-1, 0)]
	
	for direction in directions:
		var pos = piece_position + direction

		while is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y] = 4 if white else -4 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = 0
				board[piece_position.x][piece_position.y] = 4 if white else -4 
			elif is_enemy(pos):
				var temp = board[pos.x][pos.y]
				board[pos.x][pos.y] = 4 if white else -4 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = temp
				board[piece_position.x][piece_position.y] = 4 if white else -4 
				break
			else:
				break
				
			pos += direction

	return _moves
	
func get_bishop_moves(piece_position : Vector2) -> Array:
	var _moves: Array = []
	var directions = [Vector2(1, 1),Vector2(1, -1),Vector2(-1, 1),Vector2(-1, -1)]
	
	for direction in directions:
		var pos = piece_position + direction

		while is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y] = 3 if white else -3 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = 0
				board[piece_position.x][piece_position.y] = 3 if white else -3
			elif is_enemy(pos):
				var temp = board[pos.x][pos.y]
				board[pos.x][pos.y] = 3 if white else -3 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = temp
				board[piece_position.x][piece_position.y] = 3 if white else -3 
				break
			else:
				break
				
			pos += direction

	return _moves
	
func get_queen_moves(piece_position : Vector2) -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),
	Vector2(-1, 0),Vector2(1, 1),Vector2(1, -1),Vector2(-1, -1),Vector2(-1, 1)]
	
	for direction in directions:
		var pos = piece_position + direction

		while is_valid_position(pos):
			if is_empty(pos):
				board[pos.x][pos.y] = 5 if white else -5 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = 0
				board[piece_position.x][piece_position.y] = 5 if white else -5
			elif is_enemy(pos):
				var temp = board[pos.x][pos.y]
				board[pos.x][pos.y] = 5 if white else -5 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = temp
				board[piece_position.x][piece_position.y] = 5 if white else -5 
				break
			else:
				break
				
			pos += direction

	return _moves
	
	
func get_king_moves(piece_position : Vector2) -> Array:
	var _moves: Array = []
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),Vector2(-1, 0),
	Vector2(1, 1),Vector2(1, -1),Vector2(-1, 1),Vector2(-1, -1)]
	
	if white:
		board[white_king_pos.x][white_king_pos.y] = 0 
	else:
		board[black_king_pos.x][black_king_pos.y] = 0 
		
	
	
	
	
	for direction in directions:
		var pos = piece_position + direction
		
		if is_valid_position(pos):
			if is_empty(pos) or is_enemy(pos):
				var temp =  board[pos.x][pos.y]
				board[pos.x][pos.y] = 6 if white else -6
				
				if !is_in_check(pos):
					_moves.append(pos)
				
				board[pos.x][pos.y] = temp
	
	if white && !white_king:
		if !white_rook_left && board[0][0] == 4 && is_empty(Vector2(0, 1)) && is_empty(Vector2(0, 2)) && !is_in_check(Vector2(0, 2)) &&is_empty(Vector2(0 ,3)) && !is_in_check(Vector2(0, 3))  && !is_in_check(Vector2(0, 4)):
			_moves.append(Vector2(0 , 2))
		if !white_rook_rigth  && !is_in_check(Vector2(0, 4)) && is_empty(Vector2(0, 5))  && !is_in_check(Vector2(0, 5)) && is_empty(Vector2(0, 6))  && !is_in_check(Vector2(0, 6)):
			_moves.append(Vector2(0 , 6))
	if !white && !black_king:
		if !black_rook_left && is_empty(Vector2(7, 1)) && is_empty(Vector2(7, 2))  && !is_in_check(Vector2(7, 2)) && is_empty(Vector2(7 ,3))  && !is_in_check(Vector2(7, 3))  && !is_in_check(Vector2(7, 4)):
			_moves.append(Vector2(7 , 2))
		if !black_rook_rigth && is_empty(Vector2(7, 5)) && !is_in_check(Vector2(7, 4)) && is_empty(Vector2(7, 6))  && !is_in_check(Vector2(7, 5)) && !is_in_check(Vector2(7, 6)):
			_moves.append(Vector2(7 , 6))
			
			
	if white:
		board[white_king_pos.x][white_king_pos.y] = 6 
	else:
		board[black_king_pos.x][black_king_pos.y] = -6
		
		
	return _moves
	
func get_knight_moves(piece_position : Vector2) -> Array:
	var _moves: Array = []
	var directions = [Vector2(2, 1),Vector2(2, -1),Vector2(-2, 1),Vector2(-2, -1),
	Vector2(1, 2),Vector2(1, -2),Vector2(-1, 2),Vector2(-1,-2)]
	
	for direction in directions:
		var pos =  piece_position + direction
		if not is_valid_position(pos):
			continue

		if is_empty(pos):
			
				board[pos.x][pos.y] = 2 if white else -2 
				board[piece_position.x][piece_position.y] = 0 
				if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
					_moves.append(pos)
				board[pos.x][pos.y] = 0
				board[piece_position.x][piece_position.y] = 2 if white else -2
		
		elif is_enemy(pos):
			var temp = board[pos.x][pos.y]
			board[pos.x][pos.y] = 2 if white else -2
			board[piece_position.x][piece_position.y] = 0

			if white and !is_in_check(white_king_pos) or !white and !is_in_check(black_king_pos):
				_moves.append(pos)

			board[pos.x][pos.y] = temp
			board[piece_position.x][piece_position.y] = 2 if white else -2

	return _moves
	
func get_pawn_moves(piece_position : Vector2)-> Array:
	var _moves =[]
	var direction

	#var is_first_move = false
	
	if white: direction = Vector2(1,0)
	else : direction = Vector2(-1,0)
	
#1
	if en_passant != null and ((white and piece_position.x == 4) or (!white and piece_position.x == 3)) and abs(en_passant.y - piece_position.y) == 1:
		@warning_ignore("confusable_local_declaration")
		var pos = en_passant + direction
		var temp = board[en_passant.x][en_passant.y]
#2		
		if is_valid_position(pos) and is_empty(pos):
			board[pos.x][pos.y] = 1 if white else -1
			board[piece_position.x][piece_position.y] = 0
			board[en_passant.x][en_passant.y] = 0
		
#3	
			if (white and !is_in_check(white_king_pos)) or (!white and !is_in_check(black_king_pos)):
				_moves.append(pos)
			board[pos.x][pos.y] = 0
			board[piece_position.x][piece_position.y] = 1 if white else -1
			board[en_passant.x][en_passant.y] = temp
			
	#if white && selected_piece.x == 1 || !white && selected_piece.x == 6 :
		#is_first_move = true
	#3 	
	var pos = piece_position + direction
		#if is_empty(pos): 
			#_moves.append(pos)
		 
		#pos = selected_piece + Vector2(direction.x , 1)
	if is_valid_position(pos) and is_empty(pos):
		board[pos.x][pos.y] = 1 if white else -1 
		board[piece_position.x][piece_position.y] = 0 
		if (white && !is_in_check(white_king_pos)) or (!white && !is_in_check(black_king_pos)):
			_moves.append(pos)
		board[pos.x][pos.y] = 0
		board[piece_position.x][piece_position.y] = 1 if white else -1
			
		if (white and piece_position.x == 1) or (!white and piece_position.x == 6):
			var pos2 = piece_position + direction * 2
				
			if is_valid_position(pos2) and is_empty(pos2):
				board[pos2.x][pos2.y] = 1 if white else -1 
				board[piece_position.x][piece_position.y] = 0 
				if ( white && !is_in_check(white_king_pos)) or ( !white && !is_in_check(black_king_pos)):
						_moves.append(pos2)
				board[pos2.x][pos2.y] = 0
				board[piece_position.x][piece_position.y] = 1 if white else -1 
					
					
	pos = piece_position + Vector2(direction.x, 1)
	if is_valid_position(pos) and is_enemy(pos):
			var temp = board[pos.x][pos.y]
			board[pos.x][pos.y] = 1 if white else -1 
			board[piece_position.x][piece_position.y] = 0 
			if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
				_moves.append(pos)
			board[pos.x][pos.y] = temp
			board[piece_position.x][piece_position.y] = 1 if white else -1 
		
	pos = piece_position + Vector2(direction.x, -1)
	if is_valid_position(pos) and is_enemy(pos):
		var temp = board[pos.x][pos.y]
		board[pos.x][pos.y] = 1 if white else -1 
		board[piece_position.x][piece_position.y] = 0 
		if  white && !is_in_check(white_king_pos) || !white && !is_in_check(black_king_pos):
			_moves.append(pos)
		board[pos.x][pos.y] = temp
		board[piece_position.x][piece_position.y] = 1 if white else -1
	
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
	promotion_white = white
	white_pieces.visible = white
	black_pieces.visible = !white
	
	white_pieces.mouse_filter = Control.MOUSE_FILTER_STOP
	black_pieces.mouse_filter = Control.MOUSE_FILTER_STOP
	
func _on_button_pressed(button):
	
	if promotion_square == null:
		return
	var num_char = int(button.name.substr(0, 1))
	
	if promotion_white:
			board[promotion_square.x][promotion_square.y] = num_char
		
	else :
		board[promotion_square.x][promotion_square.y] = -num_char
	white_pieces.visible = false
	black_pieces.visible = false
	promotion_square = null
	display_board()
	
func is_in_check(king_pos : Vector2):
	var directions = [Vector2(0, 1),Vector2(0, -1),Vector2(1, 0),Vector2(-1, 0),
	Vector2(1, 1),Vector2(1, -1),Vector2(-1, 1),Vector2(-1, -1)]
	
	var pawn_direction = 1 if white else -1
	var pawn_attacks = [ 
		king_pos + Vector2(pawn_direction , 1),
		king_pos + Vector2(pawn_direction, -1)
	]
	
	for i in pawn_attacks:
		if is_valid_position(i):
			if (white && board[i.x][i.y] == -1 || !white && board[i.x][i.y] == 1): return true
			
	for i  in directions:
		var pos = king_pos + i 
		if is_valid_position(pos):
			if (white && board[pos.x][pos.y] == -6 || !white && board[pos.x][pos.y] == 6): return true
	
	for i in directions:
		var pos = king_pos + i 
		while is_valid_position(pos):
			if !is_empty(pos):
				var piece = board[pos.x][pos.y] 
				if (i.x == 0 || i.y == 0) && (white && piece in [-4, -5] || !white && piece in [4, 5]):
					return true
				elif (i.x != 0 && i.y != 0)  && (white && piece in [-3, -5] || !white && piece in [3, 5]):
					return true
				break
			pos += i 
	
	var knight_directions = [Vector2(2, 1),Vector2(2, -1),Vector2(-2, 1),Vector2(-2, -1),
	Vector2(1, 2),Vector2(1, -2),Vector2(-1, 2),Vector2(-1,-2)]
	
	for i in knight_directions:
		var pos = king_pos + i 
		if is_valid_position(pos):
			if white && board[pos.x][pos.y] == -2 || !white && board[pos.x][pos.y] == 2:
				return true
				
	return false


func is_stalemate():
	if white:
		for i in BOARD_SIZE:
			for j in BOARD_SIZE:
				if board[i][j] > 0:
					if get_moves(Vector2(i, j )) != []:
						return false
						
	else:
		for i in BOARD_SIZE:
			for j in BOARD_SIZE:
				if board[i][j] < 0:
					if get_moves(Vector2(i, j)) != []:
						return false
	return true
	



func insuficient_material():
	var minor_pieces = 0

	for i in BOARD_SIZE:
		for j in BOARD_SIZE:
			match abs(board[i][j]):
				1, 4, 5:
					return false
				2, 3:
					minor_pieces += 1

	return minor_pieces <= 1


func threeflod_postion(var1: Array):
	@warning_ignore("shadowed_variable_base_class")
	var position = var1.duplicate(true)
	position.append(white)

	for i in unique_board_moves.size():
		if position == unique_board_moves[i]:
			amount_of_same[i] += 1

			if amount_of_same[i] >= 3:
				print("DRAW")
			return

	unique_board_moves.append(position)
	amount_of_same.append(1)

func _on_white_timer_timeout():
	white_time_left -= 1
	update_timer_display()
	
	if white_time_left == 60:
		clock_warning_sound.play()
	
	if white_time_left <= 0:
		show_end_menu(false)
		
		
func _on_black_timer_timeout():
	black_time_left -= 1
	update_timer_display()
	
	if black_time_left == 60:
		clock_warning_sound.play()
	
	if black_time_left <= 0:
		show_end_menu(true)
	

func update_timer_display():
	@warning_ignore("integer_division")
	whitetime.text = "%02d:%02d" % [int(white_time_left / 60), white_time_left % 60]
	@warning_ignore("integer_division")
	blacktime.text = "%02d:%02d" % [int(black_time_left / 60), black_time_left % 60]

func show_end_menu(white_wins: bool):
	game_over = true
	whitetimer.stop()
	blacktimer.stop()
	
	var tree = get_tree()
	tree.paused = false
	
	tree.set_meta("white_wins", white_wins)
	tree.change_scene_to_file("res://scenes/end_menu.tscn")


		

	
