extends Control


@onready var black_win: Control = $"CanvasLayer/black win"
@onready var white_win: Control = $"CanvasLayer/white win"
@onready var menu_layer: CanvasLayer = $CanvasLayer


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	black_win.hide()
	white_win.hide()

	if get_tree().has_meta("white_wins"):
		var white_wins = get_tree().get_meta("white_wins")
		get_tree().remove_meta("white_wins")
		show_winner(white_wins)
	
func show_winner(white_wins: bool):
	show()
	menu_layer.show()

	if white_wins:
		white_win.show()
		black_win.hide()
		print("WHITE WON!")
	else:
		black_win.show()
		white_win.hide()
		print("BLACK WON!")

	
func _on_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_button_2_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	

func _on_button_3_pressed() -> void:
	get_tree().quit()
