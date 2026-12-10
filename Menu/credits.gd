extends MarginContainer
@onready var exitButton: Button = $VBoxContainer/Quit

func _on_timer_timeout() -> void:
	exitButton.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu/MainMenu.tscn")
