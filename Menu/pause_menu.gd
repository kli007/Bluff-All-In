extends MarginContainer

func _on_continue_pressed() -> void:
	get_tree().paused = false
	visible = false


func _on_exit_pressed() -> void:
	_on_continue_pressed()
	get_tree().change_scene_to_file("res://Menu/MainMenu.tscn")
