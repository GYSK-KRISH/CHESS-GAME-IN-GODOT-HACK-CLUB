extends Control

func _ready():
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false

func open_menu():
	visible = true
	get_tree().paused = true
	
	
func _on_button_pressed() -> void:
	get_tree().paused = false
	visible = false


func _on_button_2_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_button_3_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
