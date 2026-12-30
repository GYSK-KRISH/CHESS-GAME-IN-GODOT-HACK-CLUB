extends Control


@onready var menu_layer: CanvasLayer = $CanvasLayer


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	menu_layer.layer = 10
	hide()
	menu_layer.hide()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if visible:
				close_menu()
			else:
				open_menu()

			get_viewport().set_input_as_handled()
			
			
func open_menu():
	show()
	menu_layer.show()
	get_tree().paused = true

func close_menu():
	get_tree().paused = false
	menu_layer.hide()
	hide()	
	
func _on_button_pressed() -> void:
	close_menu()


func _on_button_2_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_button_3_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
