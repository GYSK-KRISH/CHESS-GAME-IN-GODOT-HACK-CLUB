extends Control

@onready var black_win: Control = $"CanvasLayer/black win"
@onready var white_win: Control = $"CanvasLayer/white win"

func show_winner(white_wins: bool):

	if white_wins:
		white_win.visible = true
		black_win.visible = false

	else:
		white_win.visible = false
		black_win.visible = true




func _ready():
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED

	
func _on_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_button_2_pressed() -> void:
	return
	

func _on_button_3_pressed() -> void:
	get_tree().quit()
