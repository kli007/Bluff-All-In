extends MarginContainer

func _on_restart_pressed() -> void:
	Global.load_condition = true
	get_tree().change_scene_to_file("res://main.tscn")
	


func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu/MainMenu.tscn")
